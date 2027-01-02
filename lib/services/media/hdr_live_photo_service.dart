import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/models/common/media_probe_mode.dart';
import 'package:PiliPlus/utils/cache_manager.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// 探测到的图片 HDR 与动态照片（Motion Photo）特性信息。
class MediaFeatureInfo {
  const MediaFeatureInfo({
    this.isHdr = false,
    this.hdrFormat,
    this.isMotionPhoto = false,
    this.motionVideoLength,
  });

  final bool isHdr;
  final String? hdrFormat;
  final bool isMotionPhoto;
  final int? motionVideoLength;

  static const MediaFeatureInfo none = MediaFeatureInfo();

  bool get hasAny => isHdr || isMotionPhoto;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaFeatureInfo &&
          isHdr == other.isHdr &&
          hdrFormat == other.hdrFormat &&
          isMotionPhoto == other.isMotionPhoto &&
          motionVideoLength == other.motionVideoLength;

  @override
  int get hashCode =>
      Object.hash(isHdr, hdrFormat, isMotionPhoto, motionVideoLength);
}

/// 纯 Dart 的 HDR 增益图（Ultra HDR / ISO 21496-1 / Apple GainMap / PNG cICP /
/// HEIF-AVIF tmap）与动态照片（Android Motion Photo / MicroVideo）检测、提取与封装服务。
abstract final class HdrLivePhotoService {
  static const int _probeRangeBytes = 65536;
  static const int _maxCacheEntries = 500;
  static const int _maxConcurrentProbes = 2;

  static final Rx<MediaProbeMode> probeMode = _readInitialProbeMode().obs;
  static final RxBool enableHdrRender = _readInitialBool(
    () => Pref.enableHdrImageRender,
    true,
  ).obs;
  static final RxBool livePhotoAutoPlay = _readInitialBool(
    () => Pref.livePhotoAutoPlay,
    false,
  ).obs;
  static final RxBool preserveOriginalUpload = _readInitialBool(
    () => Pref.preserveMediaMetadataOnUpload,
    true,
  ).obs;

  static final RxMap<String, MediaFeatureInfo> _cache =
      <String, MediaFeatureInfo>{}.obs;
  static final Map<String, Future<MediaFeatureInfo>> _inFlight = {};
  static int _activeProbes = 0;
  static final List<Completer<void>> _probeQueue = [];
  static List<ConnectivityResult>? _lastConnectivity;
  // ignore: cancel_subscriptions
  static StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  static MediaProbeMode _readInitialProbeMode() {
    try {
      return Pref.mediaProbeMode;
    } catch (_) {
      return MediaProbeMode.viewerOnly;
    }
  }

  static bool _readInitialBool(bool Function() reader, bool fallback) {
    try {
      return reader();
    } catch (_) {
      return fallback;
    }
  }

  static void _ensureConnectivityListener() {
    if (_connectivitySub != null) return;
    try {
      final connectivity = Connectivity();
      unawaited(
        connectivity.checkConnectivity().then(
          (value) => _lastConnectivity = value,
          onError: (_) {},
        ),
      );
      _connectivitySub = connectivity.onConnectivityChanged.listen(
        (results) => _lastConnectivity = results,
        onError: (_) {},
      );
    } catch (_) {
      // Pure unit-test environments have no platform channel.
    }
  }

  /// 当前是否允许在列表/封面流中主动发起低并发 HDR / 动态照片探测。
  static bool shouldAutoProbeInFeed() {
    final mode = probeMode.value;
    if (mode == MediaProbeMode.allImages) return true;
    if (mode == MediaProbeMode.wifiOnly) {
      _ensureConnectivityListener();
      final results = _lastConnectivity;
      if (results == null) return false;
      return results.contains(ConnectivityResult.wifi) ||
          results.contains(ConnectivityResult.ethernet);
    }
    return false;
  }

  static String _cacheKeyForUrl(String url) => ImageUtils.originImgUrl(url);

  /// 同步读取缓存（零网络开销），顺便触发 Rx 依赖注册。
  static MediaFeatureInfo? peek(String? url) {
    if (url == null || url.isEmpty) return null;
    final key = _cacheKeyForUrl(url);
    return _cache[key];
  }

  static void _storeCache(String key, MediaFeatureInfo info) {
    if (_cache.length >= _maxCacheEntries && !_cache.containsKey(key)) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = info;
  }

  @visibleForTesting
  static void clearCacheForTest() {
    _cache.clear();
  }

  /// 通过 HTTP `Range: bytes=0-65535` 低流量探测原图头部元数据。
  static Future<MediaFeatureInfo> probeUrl(
    String url, {
    bool force = false,
  }) async {
    if (url.isEmpty) return MediaFeatureInfo.none;
    if (!force && probeMode.value == MediaProbeMode.off) {
      return MediaFeatureInfo.none;
    }
    final originUrl = _cacheKeyForUrl(url);
    if (!force && _cache.containsKey(originUrl)) {
      return _cache[originUrl]!;
    }
    final existing = _inFlight[originUrl];
    if (existing != null) return existing;

    final future = _probeUrlInternal(originUrl);
    _inFlight[originUrl] = future;
    try {
      final info = await future;
      _storeCache(originUrl, info);
      return info;
    } finally {
      _inFlight.remove(originUrl);
    }
  }

  static Future<void> _acquireProbeSlot() async {
    if (_activeProbes < _maxConcurrentProbes) {
      _activeProbes++;
      return;
    }
    final completer = Completer<void>();
    _probeQueue.add(completer);
    await completer.future;
  }

  static void _releaseProbeSlot() {
    if (_probeQueue.isNotEmpty) {
      final next = _probeQueue.removeAt(0);
      if (!next.isCompleted) next.complete();
    } else if (_activeProbes > 0) {
      _activeProbes--;
    }
  }

  static Future<MediaFeatureInfo> _probeUrlInternal(String originUrl) async {
    await _acquireProbeSlot();
    try {
      final res = await Request.dio.get<List<int>>(
        originUrl,
        options: Options(
          responseType: ResponseType.bytes,
          headers: const {'Range': 'bytes=0-${_probeRangeBytes - 1}'},
          sendTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 8),
          validateStatus: (s) => s != null && s >= 200 && s < 400,
        ),
      );
      final data = res.data;
      if (data == null || data.isEmpty) return MediaFeatureInfo.none;
      final bytes = data is Uint8List ? data : Uint8List.fromList(data);
      return inspectBytes(bytes);
    } catch (_) {
      return MediaFeatureInfo.none;
    } finally {
      _releaseProbeSlot();
    }
  }

  /// 探测本地文件头部元数据（读取前 64KB；若文件本身小于 64KB 则直接全量读取）。
  static Future<MediaFeatureInfo> probeFile(String filePath) async {
    if (filePath.isEmpty) return MediaFeatureInfo.none;
    if (_cache.containsKey(filePath)) return _cache[filePath]!;
    try {
      final file = File(filePath);
      if (!file.existsSync()) return MediaFeatureInfo.none;
      final raf = await file.open();
      try {
        final len = await raf.length();
        final toRead = len < _probeRangeBytes ? len : _probeRangeBytes;
        final bytes = await raf.read(toRead);
        var info = inspectBytes(bytes);
        if (info.isMotionPhoto && info.motionVideoLength == null && len > toRead) {
          final full = await file.readAsBytes();
          info = inspectBytes(full);
        }
        _storeCache(filePath, info);
        return info;
      } finally {
        await raf.close();
      }
    } catch (_) {
      return MediaFeatureInfo.none;
    }
  }

  /// 从网络原图或本地 Motion Photo 文件中提取内嵌 MP4 到临时目录，返回本地路径。
  static Future<String?> resolveMotionVideoFile(
    String urlOrPath,
    MediaFeatureInfo info, {
    bool isLocalFile = false,
  }) async {
    try {
      final Uint8List fullBytes;
      if (isLocalFile) {
        final f = File(urlOrPath);
        if (!f.existsSync()) return null;
        fullBytes = await f.readAsBytes();
      } else {
        final origin = _cacheKeyForUrl(urlOrPath);
        final file = await CacheManager.manager.getSingleFile(origin);
        fullBytes = await file.readAsBytes();
      }
      final parsed = info.motionVideoLength != null ? info : inspectBytes(fullBytes);
      final mp4 = extractMotionVideoBytes(fullBytes, parsed);
      if (mp4 == null || mp4.isEmpty) return null;
      final hash = sha256.convert(utf8.encode(urlOrPath)).toString().substring(0, 16);
      final outFile = File('$tmpDirPath/motion_$hash.mp4');
      await outFile.parent.create(recursive: true);
      await outFile.writeAsBytes(mp4, flush: true);
      return outFile.path;
    } catch (_) {
      return null;
    }
  }

  /// 解析 JPEG / PNG / ISOBMFF (AVIF/HEIF) 字节流中的 HDR 与 Motion Photo 标识。
  @visibleForTesting
  static MediaFeatureInfo inspectBytes(Uint8List bytes) {
    if (bytes.length < 12) return MediaFeatureInfo.none;
    // JPEG: FF D8
    if (bytes[0] == 0xFF && bytes[1] == 0xD8) {
      return _inspectJpeg(bytes);
    }
    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return _inspectPng(bytes);
    }
    // ISOBMFF: bytes[4..8] == 'ftyp'
    if (bytes[4] == 0x66 &&
        bytes[5] == 0x74 &&
        bytes[6] == 0x79 &&
        bytes[7] == 0x70) {
      return _inspectIsobmff(bytes);
    }
    return MediaFeatureInfo.none;
  }

  static final RegExp _motionPhotoFlagRe = RegExp(
    r'(?:GCamera:)?(?:MotionPhoto|MicroVideo)\s*=\s*["\x27]1["\x27]',
  );
  static final RegExp _microVideoOffsetRe = RegExp(
    r'(?:GCamera:)?MicroVideoOffset\s*=\s*["\x27](\d+)["\x27]',
  );
  static final RegExp _itemLengthRe = RegExp(
    r'Item:Mime\s*=\s*["\x27]video/(?:mp4|quicktime)["\x27][^>]{0,200}?Item:Length\s*=\s*["\x27](\d+)["\x27]'
    r'|Item:Length\s*=\s*["\x27](\d+)["\x27][^>]{0,200}?Item:Mime\s*=\s*["\x27]video/(?:mp4|quicktime)["\x27]',
    dotAll: true,
  );
  static final RegExp _hdrgmRe = RegExp(
    r'hdrgm:Version|ns\.adobe\.com/hdr-gain-map|urn:iso:std:iso:ts:21496:-1',
  );
  static final RegExp _appleHdrRe = RegExp(
    r'HDRGainMapVersion|ns\.apple\.com/HDRGainMap',
  );

  static MediaFeatureInfo _inspectJpeg(Uint8List bytes) {
    var isHdr = false;
    String? hdrFormat;
    var isMotionPhoto = false;
    int? motionVideoLength;
    var eoiEnd = -1;

    var offset = 2;
    while (offset + 4 <= bytes.length) {
      if (bytes[offset] != 0xFF) {
        offset++;
        continue;
      }
      while (offset < bytes.length && bytes[offset] == 0xFF) {
        offset++;
      }
      if (offset >= bytes.length) break;
      final marker = bytes[offset++];
      // EOI
      if (marker == 0xD9) {
        eoiEnd = offset;
        break;
      }
      // SOS (image scan data begins)
      if (marker == 0xDA) {
        break;
      }
      // Standalone markers (RST0..RST7, SOI, TEM)
      if (marker == 0x01 || marker == 0xD8 || (marker >= 0xD0 && marker <= 0xD7)) {
        continue;
      }
      if (offset + 2 > bytes.length) break;
      final segLen = (bytes[offset] << 8) | bytes[offset + 1];
      if (segLen < 2) break;
      final payloadStart = offset + 2;
      final segEnd = offset + segLen;
      if (segEnd > bytes.length) {
        // Truncated segment (e.g. Range fetch cut inside large XMP/APP1)
        if (marker == 0xE1) {
          final partial = _decodeAsciiSafe(bytes, payloadStart, bytes.length);
          final parsed = _parseXmpPayload(partial);
          if (parsed.isHdr) {
            isHdr = true;
            hdrFormat ??= parsed.hdrFormat;
          }
          if (parsed.isMotionPhoto) {
            isMotionPhoto = true;
            motionVideoLength ??= parsed.motionVideoLength;
          }
        }
        break;
      }
      if (marker == 0xE1) {
        final xmp = _decodeAsciiSafe(bytes, payloadStart, segEnd);
        if (xmp.contains('http://ns.adobe.com/xap/1.0/') ||
            xmp.contains('xmpmeta') ||
            xmp.contains('hdrgm:') ||
            xmp.contains('HDRGainMap') ||
            xmp.contains('MotionPhoto') ||
            xmp.contains('MicroVideo')) {
          final parsed = _parseXmpPayload(xmp);
          if (parsed.isHdr) {
            isHdr = true;
            hdrFormat ??= parsed.hdrFormat;
          }
          if (parsed.isMotionPhoto) {
            isMotionPhoto = true;
            motionVideoLength ??= parsed.motionVideoLength;
          }
        }
      } else if (marker == 0xEB) {
        // APP11 (ISO 21496-1 / JUMBF gain map metadata)
        final raw = _decodeAsciiSafe(bytes, payloadStart, segEnd);
        if (raw.contains('21496') || raw.contains('tmap')) {
          isHdr = true;
          hdrFormat ??= 'UltraHDR';
        }
      }
      offset = segEnd;
    }

    if (isMotionPhoto && motionVideoLength == null) {
      final tailMp4 = _findAppendedMp4Offset(bytes, startFrom: eoiEnd > 0 ? eoiEnd : 0);
      if (tailMp4 != null) {
        motionVideoLength = bytes.length - tailMp4;
      }
    }

    if (!isHdr && !isMotionPhoto) return MediaFeatureInfo.none;
    return MediaFeatureInfo(
      isHdr: isHdr,
      hdrFormat: hdrFormat,
      isMotionPhoto: isMotionPhoto,
      motionVideoLength: motionVideoLength,
    );
  }

  static ({bool isHdr, String? hdrFormat, bool isMotionPhoto, int? motionVideoLength})
      _parseXmpPayload(String xmp) {
    var isHdr = false;
    String? hdrFormat;
    if (_hdrgmRe.hasMatch(xmp)) {
      isHdr = true;
      hdrFormat = 'UltraHDR';
    } else if (_appleHdrRe.hasMatch(xmp)) {
      isHdr = true;
      hdrFormat = 'Apple GainMap';
    }
    var isMotionPhoto = _motionPhotoFlagRe.hasMatch(xmp);
    int? motionVideoLength;
    final mvMatch = _microVideoOffsetRe.firstMatch(xmp);
    if (mvMatch != null) {
      final v = int.tryParse(mvMatch.group(1)!);
      if (v != null && v > 0) {
        motionVideoLength = v;
        isMotionPhoto = true;
      }
    }
    if (motionVideoLength == null) {
      final itemMatch = _itemLengthRe.firstMatch(xmp);
      if (itemMatch != null) {
        final rawLen = itemMatch.group(1) ?? itemMatch.group(2);
        final v = rawLen != null ? int.tryParse(rawLen) : null;
        if (v != null && v > 0) {
          motionVideoLength = v;
          isMotionPhoto = true;
        }
      }
    }
    return (
      isHdr: isHdr,
      hdrFormat: hdrFormat,
      isMotionPhoto: isMotionPhoto,
      motionVideoLength: motionVideoLength,
    );
  }

  static MediaFeatureInfo _inspectPng(Uint8List bytes) {
    var offset = 8;
    while (offset + 12 <= bytes.length) {
      final len = _readUint32BE(bytes, offset);
      final type = String.fromCharCodes(bytes.sublist(offset + 4, offset + 8));
      final dataStart = offset + 8;
      final dataEnd = dataStart + len;
      if (len < 0 || dataEnd + 4 > bytes.length) break;
      if (type == 'cICP' && len >= 4) {
        final transfer = bytes[dataStart + 1];
        if (transfer == 16 || transfer == 18) {
          return const MediaFeatureInfo(isHdr: true, hdrFormat: 'PNG HDR');
        }
      }
      if (type == 'IDAT' || type == 'IEND') break;
      offset = dataEnd + 4;
    }
    return MediaFeatureInfo.none;
  }

  static MediaFeatureInfo _inspectIsobmff(Uint8List bytes) {
    if (bytes.length < 16) return MediaFeatureInfo.none;
    final majorBrand = String.fromCharCodes(bytes.sublist(8, 12)).toLowerCase();
    final isImageContainer =
        majorBrand == 'avif' ||
        majorBrand == 'avis' ||
        majorBrand == 'heic' ||
        majorBrand == 'heix' ||
        majorBrand == 'mif1' ||
        majorBrand == 'miaf';
    if (!isImageContainer) return MediaFeatureInfo.none;
    // Scan bytes for 'tmap' (ISO 21496-1 tone-map item) or 'hdrg'.
    for (var i = 12; i + 4 <= bytes.length; i++) {
      if (bytes[i] == 0x74 &&
          bytes[i + 1] == 0x6D &&
          bytes[i + 2] == 0x61 &&
          bytes[i + 3] == 0x70) {
        return const MediaFeatureInfo(isHdr: true, hdrFormat: 'HEIF/AVIF HDR');
      }
    }
    return MediaFeatureInfo.none;
  }

  static int _readUint32BE(Uint8List b, int offset) =>
      ((b[offset] & 0xFF) << 24) |
      ((b[offset + 1] & 0xFF) << 16) |
      ((b[offset + 2] & 0xFF) << 8) |
      (b[offset + 3] & 0xFF);

  static String _decodeAsciiSafe(Uint8List bytes, int start, int end) {
    final slice = bytes.sublist(start, end);
    return latin1.decode(slice, allowInvalid: true);
  }

  static int? _findAppendedMp4Offset(Uint8List bytes, {int startFrom = 0}) {
    var searchStart = startFrom;
    if (searchStart <= 0) {
      // Find last JPEG EOI (FF D9) before scanning tail.
      for (var i = 2; i + 1 < bytes.length; i++) {
        if (bytes[i] == 0xFF && bytes[i + 1] == 0xD9) {
          searchStart = i + 2;
        }
      }
    }
    if (searchStart < 0 || searchStart + 8 > bytes.length) return null;
    for (var i = searchStart; i + 8 <= bytes.length; i++) {
      if (bytes[i + 4] == 0x66 &&
          bytes[i + 5] == 0x74 &&
          bytes[i + 6] == 0x79 &&
          bytes[i + 7] == 0x70) {
        final boxSize = _readUint32BE(bytes, i);
        if (boxSize >= 8 && boxSize <= bytes.length - i) {
          return i;
        }
      }
    }
    return null;
  }

  /// 从完整 Motion Photo JPEG 字节中提取内嵌 MP4 片段。
  @visibleForTesting
  static Uint8List? extractMotionVideoBytes(
    Uint8List fullJpegBytes,
    MediaFeatureInfo info,
  ) {
    if (info.motionVideoLength != null &&
        info.motionVideoLength! >= 16 &&
        info.motionVideoLength! < fullJpegBytes.length) {
      final start = fullJpegBytes.length - info.motionVideoLength!;
      if (start + 8 <= fullJpegBytes.length &&
          fullJpegBytes[start + 4] == 0x66 &&
          fullJpegBytes[start + 5] == 0x74 &&
          fullJpegBytes[start + 6] == 0x79 &&
          fullJpegBytes[start + 7] == 0x70) {
        return Uint8List.sublistView(fullJpegBytes, start);
      }
    }
    final fallbackStart = _findAppendedMp4Offset(fullJpegBytes);
    if (fallbackStart != null) {
      return Uint8List.sublistView(fullJpegBytes, fallbackStart);
    }
    return null;
  }

  /// 将静态 JPEG 封面与 MP4 片段封装为标准 Android Motion Photo JPEG。
  static Uint8List? buildMotionPhotoJpeg(
    Uint8List jpegBytes,
    Uint8List mp4Bytes,
  ) {
    if (jpegBytes.length < 4 ||
        jpegBytes[0] != 0xFF ||
        jpegBytes[1] != 0xD8 ||
        mp4Bytes.length < 8) {
      return null;
    }
    const header = 'http://ns.adobe.com/xap/1.0/\x00';
    final xmpBody =
        '<x:xmpmeta xmlns:x="adobe:ns:meta/">'
        '<rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">'
        '<rdf:Description '
        'xmlns:GCamera="http://ns.google.com/photos/1.0/camera/" '
        'xmlns:Container="http://ns.google.com/photos/1.0/container/" '
        'xmlns:Item="http://ns.google.com/photos/1.0/container/item/" '
        'GCamera:MotionPhoto="1" '
        'GCamera:MotionPhotoVersion="1" '
        'GCamera:MicroVideoOffset="${mp4Bytes.length}">'
        '<Container:Directory>'
        '<rdf:Seq>'
        '<rdf:li rdf:parseType="Resource">'
        '<Container:Item Item:Semantic="Primary" Item:Mime="image/jpeg"/>'
        '</rdf:li>'
        '<rdf:li rdf:parseType="Resource">'
        '<Container:Item Item:Semantic="MotionPhoto" Item:Mime="video/mp4" Item:Length="${mp4Bytes.length}"/>'
        '</rdf:li>'
        '</rdf:Seq>'
        '</Container:Directory>'
        '</rdf:Description>'
        '</rdf:RDF>'
        '</x:xmpmeta>';
    final payload = utf8.encode('$header$xmpBody');
    final segLen = payload.length + 2;
    if (segLen > 0xFFFF) return null;

    final out = BytesBuilder(copy: false)
      ..add(const [0xFF, 0xD8, 0xFF, 0xE1])
      ..add([(segLen >> 8) & 0xFF, segLen & 0xFF])
      ..add(payload)
      ..add(Uint8List.sublistView(jpegBytes, 2))
      ..add(mp4Bytes);
    return out.toBytes();
  }
}

/// 列表/网格内就地播放动态照片的全局单实例控制器（保证同一时刻最多播放 1 张）。
class InlineLivePhotoController {
  InlineLivePhotoController._();

  static final RxnString activeKey = RxnString();
  static final RxBool isLoading = false.obs;
  static Player? _player;
  static VideoController? _videoController;
  static int _gen = 0;

  static VideoController? get videoController => _videoController;

  static Future<void> toggle(
    String key, {
    String? liveUrl,
    String? imageUrl,
    MediaFeatureInfo? info,
  }) async {
    if (activeKey.value == key) {
      await stopAll();
      return;
    }
    await stopAll();
    final myGen = ++_gen;
    activeKey.value = key;
    isLoading.value = true;
    try {
      String? mediaSource = liveUrl;
      if ((mediaSource == null || mediaSource.isEmpty) &&
          imageUrl != null &&
          info != null &&
          info.isMotionPhoto) {
        mediaSource = await HdrLivePhotoService.resolveMotionVideoFile(
          imageUrl,
          info,
        );
      }
      if (myGen != _gen || mediaSource == null || mediaSource.isEmpty) {
        if (myGen == _gen) {
          activeKey.value = null;
          isLoading.value = false;
        }
        return;
      }
      _player ??= await Player.create();
      _videoController ??= await VideoController.create(_player!);
      if (myGen != _gen) return;
      await _player!.setPlaylistMode(PlaylistMode.loop);
      await _player!.open(Media(mediaSource));
      isLoading.value = false;
    } catch (_) {
      if (myGen == _gen) {
        activeKey.value = null;
        isLoading.value = false;
      }
    }
  }

  static Future<void> stopAll() async {
    _gen++;
    activeKey.value = null;
    isLoading.value = false;
    try {
      await _player?.pause();
    } catch (_) {}
  }

  static void dispose() {
    _gen++;
    activeKey.value = null;
    isLoading.value = false;
    final p = _player;
    _player = null;
    _videoController = null;
    p?.dispose();
  }
}
