import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

class _UpstreamMeta {
  const _UpstreamMeta({
    required this.total,
    required this.acceptRanges,
    required this.contentType,
  });

  final int total;
  final bool acceptRanges;
  final String contentType;
}

/// E2 媒体层多连接代理（对标官方 ijk 播放栈的多连接分片下载）。
///
/// 播放内核默认用一条 TCP 连接顺序拉流，单连接在高延迟线路上很难吃满带宽，
/// 起播和拖动后重新缓冲都会偏慢。这里在 App 内部起一个只监听本机回环的 HTTP
/// 代理：内核照旧发一个普通 GET（带 Range），代理按固定大小的滑动窗口分片
/// （首片 512KB、稳态每片 2MB、最多并发 N 片）向上游拉取，再按字节顺序回吐给内核。
///
/// 相比早期把整个剩余文件一次性平分成 N 大段的做法：
/// - 首片 512KB、稳态每片 2MB 会立刻读完并释放上游连接回 keep-alive 池，不会出现后半段连接长期
///   无人消费触发 TCP Zero Window 被 CDN 超时断开、导致播到结尾几秒卡顿的问题；
/// - 响应写完后显式调用 `resp.close()`，避免在 `http-persistent=yes` 下结尾挂起；
/// - 透传 mpv 传入的 User-Agent / Referer（兼容 APP 令牌无 Referer 与海外镜像 UA）；
/// - 缓存探测到的文件总长，拖动/重连无需每次重复发 `bytes=0-0`。
class MediaProxy {
  MediaProxy._();

  static HttpServer? _server;
  static String? _token;
  static int _port = 0;
  static Future<void>? _starting;

  /// 每个上游媒体地址当前在飞的主流式请求（拖动时用来终止旧请求）。
  static final Map<String, HttpClient> _active = <String, HttpClient>{};

  /// 上游文件元信息缓存（path -> _UpstreamMeta），避免每次 Range 都多一次 0-0 探测 RTT。
  static final LinkedHashMap<String, _UpstreamMeta> _metaCache =
      LinkedHashMap<String, _UpstreamMeta>();
  static const int _metaCacheMax = 64;

  /// 小于这个长度不值得分片（一次往返就够了）
  static const int _minSplitBytes = 256 * 1024;

  /// 首片大小：512KB，兼顾 206 校验与快速首帧起播。
  static const int _initialChunkSize = 512 * 1024;

  /// 稳态滑动窗口单片大小：2MB。减少高延迟线路下的 Range 往返损耗，同时能在
  /// 1~2 秒内读完归还连接至 keep-alive 池，避免触发 CDN 空闲断流。
  static const int _chunkSize = 2 * 1024 * 1024;

  /// 单片瞬时失败时的最大重试次数
  static const int _chunkMaxRetries = 2;

  static bool get available => _server != null && _token != null;

  /// 生效的连接数：0/1 视为不分片
  static int get connections {
    final n = Pref.mediaProxyConns;
    if (n <= 1) {
      return 1;
    }
    return n >= 4 ? 4 : 2;
  }

  /// 启动代理（幂等）。失败返回 false，调用方照原样直连即可。
  static Future<bool> ensureStarted() async {
    if (available) {
      return true;
    }
    final pending = _starting;
    if (pending != null) {
      await pending;
      return available;
    }
    final completer = Completer<void>();
    _starting = completer.future;
    try {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      _server = server;
      _port = server.port;
      _token = _randomToken();
      server.listen(_handle, onError: (_) {});
    } catch (_) {
      _server = null;
      _token = null;
    } finally {
      completer.complete();
      _starting = null;
    }
    return available;
  }

  static void stop() {
    _server?.close(force: true);
    _server = null;
    _token = null;
    _port = 0;
    _metaCache.clear();
  }

  static String _randomToken() {
    final r = Random.secure();
    final bytes = Uint8List(16);
    for (var i = 0; i < bytes.length; i++) {
      bytes[i] = r.nextInt(256);
    }
    return base64Url.encode(bytes);
  }

  /// 把上游媒体地址包装成本机代理地址。关闭、只连一条或包装失败时原样返回。
  static String wrap(
    String url, {
    String? scope,
    bool noReferer = false,
  }) {
    if (!available || connections <= 1) {
      return url;
    }
    try {
      final uri = Uri.parse(url);
      if (uri.scheme != 'http' && uri.scheme != 'https') {
        return url;
      }
      final b64 = base64Url.encode(utf8.encode(url));
      final buf = StringBuffer('http://127.0.0.1:$_port/media?t=$_token&u=$b64');
      if (scope != null && scope.isNotEmpty) {
        buf.write('&s=${Uri.encodeQueryComponent(scope)}');
      }
      if (noReferer) {
        buf.write('&nr=1');
      }
      return buf.toString();
    } catch (_) {
      return url;
    }
  }

  /// 强制关闭指定作用域（如 `'video'` / `'audio'`）下所有在飞的上游连接，
  /// 不影响其他播放器的连接。
  static void cancelScope(String scope) {
    final prefix = '$scope:';
    final keys = _active.keys
        .where((k) => k.startsWith(prefix))
        .toList(growable: false);
    for (final k in keys) {
      final c = _active.remove(k);
      if (c != null) {
        try {
          c.close(force: true);
        } catch (_) {}
      }
    }
  }

  static _UpstreamMeta? _getCachedMeta(String path) {
    final meta = _metaCache.remove(path);
    if (meta != null) {
      _metaCache[path] = meta;
    }
    return meta;
  }

  static void _putCachedMeta(String path, _UpstreamMeta meta) {
    _metaCache.remove(path);
    _metaCache[path] = meta;
    while (_metaCache.length > _metaCacheMax) {
      _metaCache.remove(_metaCache.keys.first);
    }
  }

  static Future<void> _handle(HttpRequest request) async {
    final resp = request.response;
    // 每个请求独占一个 HttpClient：拖动时强制关掉它，在飞的上游连接一并断掉。
    //
    // 显式 findProxy=DIRECT：本代理本身就在做「一次 GET → N 段并发上行」，如果它
    // 建的上游连接又被全局 HttpOverrides 指回本机 DnsProxy，就会变成
    // 「N 段并发 × 每条一个 CONNECT 隧道」，把解析代理挤爆、反过来拖死数据请求。
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8)
      ..idleTimeout = const Duration(seconds: 15)
      ..maxConnectionsPerHost = 6
      ..findProxy = ((_) => 'DIRECT');

    var cancelled = false;
    unawaited(
      resp.done.then<void>(
        (_) => cancelled = true,
        onError: (_) => cancelled = true,
      ),
    );

    String? activeKey;
    var registeredAsActive = false;
    try {
      final q = request.uri.queryParameters;
      if (_token == null || q['t'] != _token) {
        resp.statusCode = HttpStatus.forbidden;
        await resp.close();
        return;
      }
      final raw = q['u'];
      if (raw == null || raw.isEmpty) {
        resp.statusCode = HttpStatus.badRequest;
        await resp.close();
        return;
      }
      final scope = q['s'];
      final noReferer = q['nr'] == '1';
      final upstreamUri = Uri.parse(utf8.decode(base64Url.decode(raw)));
      activeKey = (scope != null && scope.isNotEmpty)
          ? '$scope:${upstreamUri.path}'
          : upstreamUri.path;

      final (start, end) = _parseRange(
        request.headers.value(HttpHeaders.rangeHeader),
      );
      final isSmallBoundedProbe =
          end != null && end >= start && (end - start + 1) <= _minSplitBytes;

      // 只有主流式请求才抢占 _active 并终止同作用域内旧请求；
      // 避免视频页与听视频页播放同一条音频路径时互相强杀连接。
      if (!isSmallBoundedProbe) {
        final previous = _active[activeKey];
        _active[activeKey] = client;
        registeredAsActive = true;
        if (previous != null && !identical(previous, client)) {
          try {
            previous.close(force: true);
          } catch (_) {}
        }
      }

      final incomingHeaders = request.headers;
      _UpstreamMeta? meta = _getCachedMeta(upstreamUri.path);
      if (meta == null) {
        // 先探一次拿总长度（bytes=0-0 很便宜），顺便确认上游支不支持 Range
        final probe = await _open(
          client,
          upstreamUri,
          'bytes=0-0',
          incomingHeaders,
          noReferer: noReferer,
        );
        if (probe != null) {
          final total = _totalOf(probe);
          final acceptRanges =
              probe.statusCode == HttpStatus.partialContent ||
              (probe.headers
                      .value(HttpHeaders.acceptRangesHeader)
                      ?.contains('bytes') ??
                  false);
          final contentType =
              probe.headers.contentType?.toString() ??
              'application/octet-stream';
          await probe.drain<void>();
          if (total != null && total > 0) {
            meta = _UpstreamMeta(
              total: total,
              acceptRanges: acceptRanges,
              contentType: contentType,
            );
            _putCachedMeta(upstreamUri.path, meta);
          }
        }
      }

      if (cancelled) {
        return;
      }

      final total = meta?.total;
      final acceptRanges = meta?.acceptRanges ?? false;
      final contentType = meta?.contentType ?? 'application/octet-stream';

      if (total != null && start >= total) {
        resp.statusCode = HttpStatus.requestedRangeNotSatisfiable;
        resp.headers.set(HttpHeaders.contentRangeHeader, 'bytes */$total');
        await resp.close();
        return;
      }

      final last = total == null
          ? null
          : (end == null ? total - 1 : min(end, total - 1));
      final length = last == null ? null : last - start + 1;

      if (total == null ||
          !acceptRanges ||
          connections <= 1 ||
          length == null ||
          length <= _minSplitBytes) {
        // 不分片：整体回源（保持内核原本的单连接行为）
        await _pipeSingle(
          resp,
          client,
          upstreamUri,
          start,
          end,
          contentType,
          incomingHeaders,
          noReferer: noReferer,
        );
        return;
      }

      final n = connections;
      final int lastByte = last!;

      // 构造阶梯大小的分片列表（首片 512KB 加速起播，后续 2MB 降低往返损耗），
      // 避免把几十 MB 的剩余文件一次性拆成超大长连接。
      final ranges = <(int, int)>[];
      var cursor = start;
      var isFirst = true;
      while (cursor <= lastByte) {
        final size = isFirst ? _initialChunkSize : _chunkSize;
        isFirst = false;
        final chunkEnd = min(lastByte, cursor + size - 1);
        ranges.add((cursor, chunkEnd));
        cursor = chunkEnd + 1;
      }

      var chunkCancelled = false;
      Future<Uint8List?> fetchChunk(int s, int e) async {
        final expected = e - s + 1;
        for (var attempt = 0; attempt <= _chunkMaxRetries; attempt++) {
          if (cancelled || chunkCancelled) {
            return null;
          }
          final r = await _open(
            client,
            upstreamUri,
            'bytes=$s-$e',
            incomingHeaders,
            noReferer: noReferer,
          );
          if (r == null) {
            continue;
          }
          // 关键校验：分段请求必须真的拿到 206 + 对应长度。
          // B 站 CDN 偶尔对带 Range 的请求回 200 全量（等于忽略 Range），
          // 若不加校验就会把整个文件塞进其中一段导致内核解析失败。
          if (r.statusCode != HttpStatus.partialContent) {
            unawaited(r.drain<void>().catchError((_) {}));
            return null;
          }
          try {
            final builder = BytesBuilder(copy: false);
            await for (final data in r) {
              if (cancelled || chunkCancelled) {
                return null;
              }
              builder.add(data);
              if (builder.length > expected) {
                return null;
              }
            }
            if (builder.length == expected) {
              return builder.takeBytes();
            }
          } catch (_) {
            // 上游中途断流：由外层重试当前分片
          }
        }
        return null;
      }

      // 先拉取首片，确保上游真的返回有效 206 数据后再下发响应头；
      // 若首片拿不到 206，立刻退回单连接直透，不破坏流状态。
      final inFlight = <int, Future<Uint8List?>>{};
      final initialWindow = min(n, ranges.length);
      for (var i = 0; i < initialWindow; i++) {
        final (s, e) = ranges[i];
        inFlight[i] = fetchChunk(s, e);
      }

      final firstBytes = await inFlight.remove(0);
      if (cancelled) {
        return;
      }
      if (firstBytes == null) {
        chunkCancelled = true;
        await _pipeSingle(
          resp,
          client,
          upstreamUri,
          start,
          end,
          contentType,
          incomingHeaders,
          noReferer: noReferer,
        );
        return;
      }

      resp.statusCode = HttpStatus.partialContent;
      resp.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
      resp.headers.set(HttpHeaders.contentTypeHeader, contentType);
      resp.headers.set(
        HttpHeaders.contentRangeHeader,
        'bytes $start-$lastByte/$total',
      );
      resp.headers.contentLength = length;

      // 输出首片并继续按滑动窗口预取后续分片（同时在飞不超过 n 片 = 2~4MB）
      resp.add(firstBytes);
      await resp.flush();

      var nextToLaunch = initialWindow;
      for (var i = 1; i < ranges.length; i++) {
        if (cancelled) {
          return;
        }
        while (nextToLaunch < ranges.length &&
            inFlight.length < n &&
            nextToLaunch < i + n) {
          final (s, e) = ranges[nextToLaunch];
          inFlight[nextToLaunch] = fetchChunk(s, e);
          nextToLaunch++;
        }
        final chunkBytes = await inFlight.remove(i);
        if (cancelled || chunkBytes == null) {
          try {
            await resp.close();
          } catch (_) {}
          return;
        }
        resp.add(chunkBytes);
        await resp.flush();
      }

      // 显式关闭响应：确保 http-persistent=yes 下 mpv 在结尾立刻收到干净的流结束信号。
      await resp.close();
    } catch (_) {
      // 客户端拖动/断开、上游中断：能关就关，什么都不用做
      try {
        await resp.close();
      } catch (_) {}
    } finally {
      cancelled = true;
      // 只有仍是最新一个请求时才摘掉登记，避免把后到的请求误删
      if (registeredAsActive &&
          activeKey != null &&
          identical(_active[activeKey], client)) {
        _active.remove(activeKey);
      }
      client.close(force: true);
    }
  }

  static Future<void> _pipeSingle(
    HttpResponse resp,
    HttpClient client,
    Uri upstream,
    int start,
    int? end,
    String contentType,
    HttpHeaders incomingHeaders, {
    bool noReferer = false,
  }) async {
    final range = (start > 0 || end != null)
        ? 'bytes=$start-${end ?? ''}'
        : null;
    final res = await _open(
      client,
      upstream,
      range,
      incomingHeaders,
      noReferer: noReferer,
    );
    if (res == null) {
      await _redirect(resp, upstream);
      return;
    }
    final status = res.statusCode;
    final cr = res.headers.value(HttpHeaders.contentRangeHeader);
    resp.statusCode = status == HttpStatus.partialContent
        ? HttpStatus.partialContent
        : HttpStatus.ok;
    resp.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
    resp.headers.set(
      HttpHeaders.contentTypeHeader,
      res.headers.contentType?.toString() ?? contentType,
    );
    if (cr != null) {
      resp.headers.set(HttpHeaders.contentRangeHeader, cr);
    }
    final len = res.contentLength;
    if (len >= 0) {
      resp.headers.contentLength = len;
    }
    await resp.addStream(res);
    await resp.close();
  }

  static Future<void> _redirect(HttpResponse resp, Uri upstream) async {
    resp.statusCode = HttpStatus.found;
    resp.headers.set(HttpHeaders.locationHeader, upstream.toString());
    await resp.close();
  }

  @visibleForTesting
  static bool shouldInjectRefererForTesting({
    required String userAgent,
    required String host,
    String? incomingReferer,
    bool noReferer = false,
  }) {
    if (noReferer) return false;
    if (incomingReferer != null && incomingReferer.isNotEmpty) return false;
    if (userAgent.contains('BiliDroid') || userAgent.contains('Bilibili')) {
      return false;
    }
    return host.endsWith('bilivideo.com') ||
        host.endsWith('bilivideo.cn') ||
        host.endsWith('bilibili.com');
  }

  /// 透传 mpv 传入的 User-Agent / Referer，保证与直链签发方指纹一致：
  /// - Web 令牌（含海外 mirror*ov）：mpv 已设置 Safari UA + Referer；
  /// - APP 令牌（gRPC PlayView / Listener/PlayURL）：noReferer=true 或 UA 含 BiliDroid，
  ///   绝不能注入 Referer（否则 CDN 403）。
  static void _applyHeaders(
    HttpClientRequest req,
    Uri uri,
    HttpHeaders incomingHeaders, {
    bool noReferer = false,
  }) {
    final incomingUa = incomingHeaders.value(HttpHeaders.userAgentHeader);
    final ua = (incomingUa != null && incomingUa.isNotEmpty)
        ? incomingUa
        : BrowserUa.pc;
    req.headers.set(HttpHeaders.userAgentHeader, ua);

    if (noReferer) {
      return;
    }
    final incomingReferer = incomingHeaders.value(HttpHeaders.refererHeader);
    if (incomingReferer != null && incomingReferer.isNotEmpty) {
      req.headers.set(HttpHeaders.refererHeader, incomingReferer);
    } else if (shouldInjectRefererForTesting(
      userAgent: ua,
      host: uri.host,
      incomingReferer: incomingReferer,
      noReferer: noReferer,
    )) {
      req.headers.set(HttpHeaders.refererHeader, 'https://www.bilibili.com');
    }
  }

  static Future<HttpClientResponse?> _open(
    HttpClient client,
    Uri uri,
    String? range,
    HttpHeaders incomingHeaders, {
    bool noReferer = false,
  }) async {
    try {
      final req = await client.getUrl(uri);
      _applyHeaders(req, uri, incomingHeaders, noReferer: noReferer);
      if (range != null) {
        req.headers.set(HttpHeaders.rangeHeader, range);
      }
      final res = await req.close();
      if (res.statusCode >= 400) {
        await res.drain<void>();
        return null;
      }
      return res;
    } catch (_) {
      return null;
    }
  }

  static int? _totalOf(HttpClientResponse res) {
    final cr = res.headers.value(HttpHeaders.contentRangeHeader);
    if (cr != null) {
      final m = RegExp(r'/(\d+)\s*$').firstMatch(cr);
      final v = m == null ? null : int.tryParse(m.group(1)!);
      if (v != null && v > 0) {
        return v;
      }
    }
    final len = res.contentLength;
    if (len > 0 && res.statusCode == HttpStatus.ok) {
      return len;
    }
    return null;
  }

  static (int, int?) _parseRange(String? range) {
    if (range == null) {
      return (0, null);
    }
    final m = RegExp(r'bytes=(\d+)-(\d*)').firstMatch(range);
    if (m == null) {
      return (0, null);
    }
    final start = int.tryParse(m.group(1)!) ?? 0;
    final endStr = m.group(2);
    final end = (endStr == null || endStr.isEmpty) ? null : int.tryParse(endStr);
    return (start, end);
  }
}
