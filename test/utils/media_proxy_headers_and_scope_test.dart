import 'dart:async';
import 'dart:io';

import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/utils/media_proxy.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;

  setUpAll(() async {
    directory = await Directory('.dart_tool').createTemp('media-proxy-test-');
    Hive.init(directory.path);
    GStorage.setting = await Hive.openBox('setting');
    GStorage.video = await Hive.openBox('video');
    GStorage.localCache = await Hive.openBox('localCache');
    await GStorage.setting.put(SettingBoxKey.mediaProxyConns, 2);
  });

  tearDownAll(() async {
    MediaProxy.stop();
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('shouldInjectRefererForTesting skips BiliDroid and noReferer APP streams', () {
    // APP UA (BiliDroid) must NEVER get Referer injected on bilivideo hosts
    expect(
      MediaProxy.shouldInjectRefererForTesting(
        userAgent: Constants.userAgent,
        host: 'upos-sz-mirrorcos.bilivideo.com',
      ),
      isFalse,
    );
    expect(
      MediaProxy.shouldInjectRefererForTesting(
        userAgent: Constants.userAgentApp,
        host: 'cn-gdgz-cm-01-01.bilivideo.cn',
      ),
      isFalse,
    );
    // Explicit noReferer=true suppresses Referer even with Web UA
    expect(
      MediaProxy.shouldInjectRefererForTesting(
        userAgent: BrowserUa.pc,
        host: 'upos-sz-mirrorcos.bilivideo.com',
        noReferer: true,
      ),
      isFalse,
    );
    // Web UA on bilivideo without incoming Referer gets Referer injected
    expect(
      MediaProxy.shouldInjectRefererForTesting(
        userAgent: BrowserUa.pc,
        host: 'upos-sz-mirrorcos.bilivideo.com',
      ),
      isTrue,
    );
    // Incoming Referer already present -> no extra injection needed
    expect(
      MediaProxy.shouldInjectRefererForTesting(
        userAgent: BrowserUa.pc,
        host: 'upos-sz-mirrorcos.bilivideo.com',
        incomingReferer: 'https://www.bilibili.com',
      ),
      isFalse,
    );
  });

  test('MediaProxy.wrap encodes scope and nr=1 query params', () async {
    final started = await MediaProxy.ensureStarted();
    expect(started, isTrue);

    const upstream = 'https://upos-sz-mirrorcos.bilivideo.com/upgcxcode/12/audio.m4s?sig=abc';
    final videoWrapped = Uri.parse(
      MediaProxy.wrap(upstream, scope: 'video', noReferer: true),
    );
    final audioWrapped = Uri.parse(
      MediaProxy.wrap(upstream, scope: 'audio', noReferer: false),
    );

    expect(videoWrapped.queryParameters['s'], 'video');
    expect(videoWrapped.queryParameters['nr'], '1');
    expect(audioWrapped.queryParameters['s'], 'audio');
    expect(audioWrapped.queryParameters.containsKey('nr'), isFalse);
  });

  test('video and audio scopes do not evict each other on same path; cancelScope targets only one', () async {
    final prevOverrides = HttpOverrides.current;
    HttpOverrides.global = null;
    try {
      final started = await MediaProxy.ensureStarted();
      expect(started, isTrue);

      final upstreamServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final receivedReferers = <String?>[];
      final videoOpened = Completer<void>();
      final audioOpened = Completer<void>();
      final releaseAudio = Completer<void>();

      upstreamServer.listen((req) async {
        receivedReferers.add(req.headers.value(HttpHeaders.refererHeader));
        final range = req.headers.value(HttpHeaders.rangeHeader);
        if (range == 'bytes=0-0') {
          req.response.statusCode = HttpStatus.partialContent;
          req.response.headers.set(HttpHeaders.contentRangeHeader, 'bytes 0-0/1024');
          req.response.headers.contentLength = 1;
          req.response.add([0]);
          await req.response.close();
          return;
        }
        req.response.bufferOutput = false;
        req.response.statusCode = HttpStatus.ok;
        req.response.headers.contentLength = 512;
        req.response.add(List<int>.filled(256, 1));
        await req.response.flush();
        if (!videoOpened.isCompleted) {
          videoOpened.complete();
        } else if (!audioOpened.isCompleted) {
          audioOpened.complete();
        }
        await releaseAudio.future;
        try {
          req.response.add(List<int>.filled(256, 2));
          await req.response.close();
        } catch (_) {}
      });

      final upstreamUrl = 'http://127.0.0.1:${upstreamServer.port}/same/audio.m4s';
      final videoUrl = MediaProxy.wrap(upstreamUrl, scope: 'video', noReferer: true);
      final audioUrl = MediaProxy.wrap(upstreamUrl, scope: 'audio', noReferer: true);

      final client = HttpClient();
      try {
        // Open video stream first (stays open until cancelled)
        final vReq = await client.getUrl(Uri.parse(videoUrl));
        vReq.headers.set(HttpHeaders.userAgentHeader, Constants.userAgent);
        final vResFuture = vReq.close();
        await videoOpened.future.timeout(const Duration(seconds: 5));

        // Open audio stream on exact SAME path with scope='audio' — must NOT kill video stream
        final aReq = await client.getUrl(Uri.parse(audioUrl));
        aReq.headers.set(HttpHeaders.userAgentHeader, Constants.userAgent);
        final aResFuture = aReq.close();
        await audioOpened.future.timeout(const Duration(seconds: 5));

        // Verify no Referer was leaked to upstream for either noReferer stream
        expect(receivedReferers.every((r) => r == null), isTrue);

        // Cancel only video scope; audio stream should still complete cleanly
        MediaProxy.cancelScope('video');
        releaseAudio.complete();
        final aRes = await aResFuture.timeout(const Duration(seconds: 5));
        final audioBytes = await aRes.fold<int>(0, (sum, chunk) => sum + chunk.length);
        expect(audioBytes, 512);

        try {
          final vRes = await vResFuture;
          await vRes.drain<void>();
        } catch (_) {
          // Expected when video scope is forcefully closed
        }
      } finally {
        if (!releaseAudio.isCompleted) releaseAudio.complete();
        client.close(force: true);
        await upstreamServer.close(force: true);
      }
    } finally {
      HttpOverrides.global = prevOverrides;
    }
  });
}
