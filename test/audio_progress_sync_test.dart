import 'dart:async';
import 'dart:io';

import 'package:PiliPlus/grpc/bilibili/app/listener/v1.pb.dart'
    show PlaylistSource;
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/models/common/video/video_quality.dart';
import 'package:PiliPlus/models/common/video/video_type.dart';
import 'package:PiliPlus/models/video/play/url.dart';
import 'package:PiliPlus/pages/audio/controller.dart';
import 'package:PiliPlus/pages/video/controller.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/plugin/pl_player/models/data_source.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_status.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

class _FakePlayer extends Fake implements NativePlayer {
  @override
  final state = PlayerState();
  final openedMedia = <Media>[];
  final seeks = <Duration>[];
  final positions = StreamController<Duration>.broadcast(sync: true);
  final durations = StreamController<Duration>.broadcast(sync: true);
  final playings = StreamController<bool>.broadcast(sync: true);
  final bufferings = StreamController<bool>.broadcast(sync: true);
  final completeds = StreamController<bool>.broadcast(sync: true);
  final errors = StreamController<String>.broadcast(sync: true);
  final setProperties = <(String, String)>[];
  Future<void> Function()? onPlayOrPause;
  Future<void> Function()? onPlay;
  Future<void> Function()? onPause;
  int playCalls = 0;
  int pauseCalls = 0;
  Duration? nativePosition;

  @override
  late final stream = PlayerStream(
    const Stream.empty(),
    playings.stream,
    completeds.stream,
    positions.stream,
    durations.stream,
    bufferings.stream,
    const Stream.empty(),
    const Stream.empty(),
    const Stream.empty(),
    const Stream.empty(),
    const Stream.empty(),
    const Stream.empty(),
    const Stream.empty(),
    const Stream.empty(),
    errors.stream,
  );

  @override
  Future<void> open(
    Playable playable, {
    bool play = true,
    bool synchronized = true,
  }) async {
    openedMedia.add(playable as Media);
    state.duration = const Duration(minutes: 10);
    state.position = Duration.zero;
    nativePosition = Duration.zero;
  }

  @override
  String getProperty(String property) => property == 'time-pos'
      ? nativePosition == null
            ? ''
            : '${nativePosition!.inMilliseconds / 1000}'
      : '';

  @override
  void setProperty(String property, String value) {
    setProperties.add((property, value));
  }

  @override
  Future<void> playOrPause({bool notify = true, bool synchronized = true}) {
    if (onPlayOrPause != null) return onPlayOrPause!();
    state.playing = !state.playing;
    playings.add(state.playing);
    return Future.value();
  }

  @override
  Future<void> seek(Duration position, {bool synchronized = true}) async {
    seeks.add(position);
    nativePosition = state.position = position;
  }

  @override
  void setMediaHeader({
    String? userAgent,
    String? referer,
    Map<String, String>? headers,
  }) {}

  @override
  Future<void> play({bool synchronized = true}) {
    playCalls++;
    if (onPlay != null) return onPlay!();
    state.playing = true;
    playings.add(true);
    return Future.value();
  }

  @override
  Future<void> pause({bool synchronized = true}) {
    pauseCalls++;
    if (onPause != null) return onPause!();
    state.playing = false;
    playings.add(false);
    return Future.value();
  }

  @override
  Future<void> stop({bool open = false, bool synchronized = true}) async {}

  @override
  Future<void> dispose() async {
    await positions.close();
    await durations.close();
    await playings.close();
    await bufferings.close();
    await completeds.close();
    await errors.close();
  }

  void emitPosition(Duration position) {
    nativePosition = state.position = position;
    positions.add(position);
  }

  void emitCompleted(bool completed) {
    state.completed = completed;
    completeds.add(completed);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;

  setUpAll(() async {
    directory = await Directory('.dart_tool').createTemp('audio-sync-');
    Hive.init(directory.path);
    GStorage.setting = await Hive.openBox('setting');
    GStorage.video = await Hive.openBox('video');
    GStorage.localCache = await Hive.openBox('localCache');
    await GStorage.setting.put(SettingBoxKey.showSeekPreview, false);
    await GStorage.setting.put(
      SettingBoxKey.subtitleTranslationPrefetchCount,
      0,
    );
    await GStorage.localCache.put(LocalCacheKey.buvid, 'XYtestbuvid');
    Request();
    Request.dio.interceptors
      ..clear()
      ..add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: const {'code': 0, 'data': {'b_3': 'test', 'b_4': 'test'}},
            ),
          ),
        ),
      );
  });

  tearDownAll(() async {
    Request.dio.close(force: true);
    await Hive.close();
    await directory.delete(recursive: true);
  });

  tearDown(Get.reset);

  VideoDetailController makeVideoController({
    required PlPlayerController plPlayerController,
    required String heroTag,
    bool autoPlay = true,
  }) {
    final controller = VideoDetailController()
      ..args = {}
      ..bvid = 'BV1audioSync'
      ..aid = 12345
      ..cid = 67890.obs
      ..heroTag = heroTag
      ..videoType = VideoType.ugc
      ..isPlayAll = false
      ..isFileSource = false
      ..isVertical = false.obs
      ..minVideoHeight = 360
      ..maxVideoHeight = 720
      ..plPlayerController = plPlayerController
      ..autoPlay = autoPlay
      ..videoUrl = 'https://test.invalid/video'
      ..audioUrl = 'https://test.invalid/audio'
      ..data = PlayUrlModel(timeLength: 600000)
      ..firstVideo = VideoItem(
        id: 64,
        quality: VideoQuality.high720,
        width: 1280,
        height: 720,
      );
    PlPlayerController.setPlayCallBack(null);
    return controller;
  }

  Future<void> mountApp(WidgetTester tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: '/',
        getPages: [
          GetPage(name: '/', page: () => const Scaffold(body: SizedBox())),
          GetPage(name: '/audio', page: () => const Scaffold(body: SizedBox())),
        ],
      ),
    );
  }

  testWidgets(
    'syncs position from audio seek, stream ticks, and completion; rejects late ticks after consume',
    (tester) async {
      await mountApp(tester);
      final player = _FakePlayer();
      final plController = PlPlayerController.forTesting(player);
      const heroTag = 'video-audio-sync-1';
      final videoController = makeVideoController(
        plPlayerController: plController,
        heroTag: heroTag,
      )
        ..playedTime = const Duration(seconds: 15)
        // 未进入听视频页时，忽略同步写入
        ..syncPositionFromAudio(const Duration(seconds: 99));
      expect(videoController.playedTime, const Duration(seconds: 15));
      expect(videoController.consumePendingAudioSyncPosition(), isNull);

      videoController.toAudioPage();
      await tester.pumpAndSettle();
      expect(Get.currentRoute, '/audio');
      expect(Get.arguments['heroTag'], heroTag);
      expect(Get.arguments['from'], PlaylistSource.UP_ARCHIVE);
      expect(Get.arguments['start'], const Duration(seconds: 15));

      final audioPlayer = _FakePlayer()
        ..state.duration = const Duration(minutes: 10);
      final audioController = AudioController()
        ..attachForTesting(
          testPlayer: audioPlayer,
          videoDetailController: videoController,
        );

      // completed=false 不得将进度误写为视频总时长
      audioPlayer.emitCompleted(false);
      expect(videoController.playedTime, const Duration(seconds: 15));

      // 模拟拖动进度条后立即 seek 并退出（position.value 已在拖动中置为 125，
      // 不依赖后续秒级 position tick）
      audioController
        ..position.value = 125
        ..isDragging = false;
      await audioController.onSeek(const Duration(seconds: 125));
      expect(audioPlayer.seeks, [const Duration(seconds: 125)]);
      expect(videoController.playedTime, const Duration(seconds: 125));

      // 正常播放位置推进也会同步
      audioPlayer.emitPosition(const Duration(seconds: 130));
      expect(videoController.playedTime, const Duration(seconds: 130));

      // 播完时同步到总时长
      audioPlayer.emitCompleted(true);
      expect(videoController.playedTime, const Duration(minutes: 10));

      // 返回视频页消费待同步进度后，退场动画期间的迟到 tick 不得污染后续状态
      final synced = videoController.consumePendingAudioSyncPosition();
      expect(synced, const Duration(minutes: 10));
      expect(videoController.consumePendingAudioSyncPosition(), isNull);

      audioPlayer.emitPosition(const Duration(seconds: 131));
      expect(videoController.playedTime, const Duration(minutes: 10));
      expect(videoController.consumePendingAudioSyncPosition(), isNull);

      audioController.onClose();
      await player.dispose();
    },
  );

  testWidgets(
    'autoPlay=false does not accept audio progress writeback and onReset clears pending sync',
    (tester) async {
      await mountApp(tester);
      final player = _FakePlayer();
      final plController = PlPlayerController.forTesting(player);

      final pausedController = makeVideoController(
        plPlayerController: plController,
        heroTag: 'video-no-autoplay',
        autoPlay: false,
      )..toAudioPage();
      await tester.pump();
      pausedController.syncPositionFromAudio(const Duration(seconds: 40));
      expect(pausedController.playedTime, isNull);
      expect(pausedController.consumePendingAudioSyncPosition(), isNull);

      Get.back();
      await tester.pumpAndSettle();

      final activeController = makeVideoController(
        plPlayerController: plController,
        heroTag: 'video-reset-test',
        autoPlay: true,
      )
        ..playedTime = const Duration(seconds: 10)
        ..toAudioPage();
      await tester.pump();
      activeController
        ..syncPositionFromAudio(const Duration(seconds: 80))
        ..onReset();
      expect(activeController.playedTime, isNull);
      expect(activeController.consumePendingAudioSyncPosition(), isNull);

      await player.dispose();
    },
  );

  testWidgets(
    'audio sync seeks existing PlPlayerController directly without re-opening media',
    (tester) async {
      await mountApp(tester);
      final player = _FakePlayer();
      final plController = PlPlayerController.forTesting(player);
      await plController.setDataSource(
        NetworkSource(
          videoSource: 'https://test.invalid/video',
          audioSource: null,
        ),
        autoplay: false,
        bvid: 'BV1audioSync',
        cid: 67890,
        duration: const Duration(minutes: 10),
      );
      plController.playerStatus.value = PlayerStatus.completed;
      player.nativePosition = const Duration(minutes: 10);
      player.seeks.clear();

      const heroTag = 'video-seek-existing';
      final videoController = makeVideoController(
        plPlayerController: plController,
        heroTag: heroTag,
      )
        ..playedTime = const Duration(minutes: 10)
        ..toAudioPage();
      await tester.pumpAndSettle();

      const target = Duration(minutes: 2, seconds: 5);
      videoController.syncPositionFromAudio(target);
      final audioSyncPos = videoController.consumePendingAudioSyncPosition();
      expect(audioSyncPos, target);

      plController.position.value = audioSyncPos!.inSeconds;
      if (plController.playerStatus.isCompleted &&
          plController.durationInMilliseconds > 0 &&
          plController.durationInMilliseconds - audioSyncPos.inMilliseconds >
              1000) {
        plController.playerStatus.value = PlayerStatus.paused;
      }
      await plController.seekTo(audioSyncPos, isSeek: false, userInitiated: true);

      expect(player.openedMedia, hasLength(1));
      expect(player.seeks, [target]);
      expect(plController.position.value, target.inSeconds);
      expect(plController.playerStatus.value, PlayerStatus.paused);

      await player.dispose();
    },
  );

  testWidgets(
    'duration readout reacts to duration > 0 before playerReady and stays visible when stream emits same value',
    (tester) async {
      final audioController = AudioController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Obx(() {
              final d = audioController.duration.value;
              final ready = audioController.playerReady.value;
              if (d > 0 || ready) {
                final m = (d ~/ 60).toString().padLeft(2, '0');
                final s = (d % 60).toString().padLeft(2, '0');
                return Text('$m:$s');
              }
              return const SizedBox.shrink();
            }),
          ),
        ),
      );
      expect(find.text('04:05'), findsNothing);

      // playDash.duration arrives before Player.create() finishes
      audioController.duration.value = 245;
      await tester.pump();
      expect(find.text('04:05'), findsOneWidget);

      // Player attaches and emits exact same duration (245s) — readout stays visible
      final audioPlayer = _FakePlayer()
        ..state.duration = const Duration(seconds: 245);
      audioController.attachForTesting(testPlayer: audioPlayer);
      audioPlayer.durations.add(const Duration(seconds: 245));
      await tester.pump();
      expect(find.text('04:05'), findsOneWidget);

      audioController.onClose();
    },
  );

  testWidgets(
    'synthetic playing=true does not cancel watchdog until real media tick; playOrPause falls back on timeout',
    (tester) async {
      final audioPlayer = _FakePlayer();
      final audioController = AudioController()
        ..attachForTesting(testPlayer: audioPlayer)
        ..armWatchdogForTesting();

      // Synthetic playing=true emitted by media_kit during open() must NOT mark started
      audioPlayer.playings.add(true);
      expect(audioController.hasStartedForTesting, isFalse);
      expect(audioController.loadHint.value, isNotNull);

      // Real position > 0 marks started and clears loading hint
      audioPlayer.emitPosition(const Duration(seconds: 1));
      expect(audioController.hasStartedForTesting, isTrue);
      expect(audioController.loadHint.value, isNull);

      // Simulate wedged media_kit lock on explicit pause() -> falls back to direct FFI setProperty('pause', 'yes')
      // and late pause() resolution must NOT reverse state back to playing (unlike cycle pause).
      final hung = Completer<void>();
      audioPlayer
        ..state.playing = true
        ..onPause = () => hung.future;
      final call = audioController.playOrPause();
      await tester.pump(const Duration(seconds: 2, milliseconds: 100));
      await call;
      expect(audioPlayer.pauseCalls, 1);
      expect(audioPlayer.playCalls, 0);
      expect(audioPlayer.setProperties, contains(('pause', 'yes')));
      hung.complete();
      await tester.pump();
      expect(audioPlayer.setProperties.where((e) => e == ('pause', 'no')), isEmpty);

      audioController.onClose();
    },
  );

  testWidgets(
    'abandonForAudioPage while video is loading suspends PlPlayerController and blocks play/refresh/errors',
    (tester) async {
      await mountApp(tester);
      final player = _FakePlayer();
      final plController = PlPlayerController.forTesting(player);
      await plController.setDataSource(
        NetworkSource(
          videoSource: 'https://test.invalid/video',
          audioSource: 'https://test.invalid/audio',
        ),
        autoplay: false,
        bvid: 'BV1audioSync',
        cid: 67890,
        duration: Duration.zero,
      );
      // Loading state: isQuerying=true, duration=0
      final videoController = makeVideoController(
        plPlayerController: plController,
        heroTag: 'video-loading-abandon',
      )..isQuerying = true;

      videoController.abandonForAudioPage();
      expect(plController.suspendedForAudio, isTrue);

      final openCountBefore = player.openedMedia.length;
      final playCallsBefore = player.playCalls;

      // All playback/refresh/error wakeups must be blocked while suspended
      await PlPlayerController.playIfExists();
      await plController.play();
      await plController.refreshPlayer();
      player.errors
        ..add('Error reading HTTP response')
        ..add('Stream ends prematurely');
      await tester.pump(const Duration(seconds: 4));

      expect(player.playCalls, playCallsBefore);
      expect(player.openedMedia.length, openCountBefore);

      // Resuming re-enables PlPlayerController
      videoController.resumeFromAudioPage();
      expect(plController.suspendedForAudio, isFalse);

      await player.dispose();
    },
  );

  test('AudioController.isFatalOpenError filters option-parse noise and catches network errors', () {
    expect(
      AudioController.isFatalOpenError(
        'Error parsing option reconnect_streamed (option not found)',
      ),
      isFalse,
    );
    expect(
      AudioController.isFatalOpenError('error setting option stream-lavf-o'),
      isFalse,
    );
    expect(
      AudioController.isFatalOpenError('Could not open codec aac'),
      isFalse,
    );
    expect(
      AudioController.isFatalOpenError('Failed to open https://upos-hz.bilivideo.com/a.m4s'),
      isTrue,
    );
    expect(
      AudioController.isFatalOpenError('HTTP error 403 Forbidden'),
      isTrue,
    );
    expect(
      AudioController.isFatalOpenError('tcp: ffurl_read returned 0xdfb9b0bb'),
      isTrue,
    );
  });

  test(
    'AudioController sets stream-lavf-o via setProperty (including Akamai request_size) without commas in Media.extras',
    () async {
      await GStorage.setting.put(SettingBoxKey.mediaProxyConns, 1);
      final audioPlayer = _FakePlayer();
      final audioController = AudioController()
        ..attachForTesting(testPlayer: audioPlayer);

      await audioController.openMediaForTesting(
        'https://upos-hz-mirrorakam.akamaized.net/upgcxcode/01/audio.m4s?x=1',
      );
      expect(
        audioPlayer.setProperties.any(
          (e) =>
              e.$1 == 'stream-lavf-o' &&
              e.$2.contains('reconnect_streamed=1') &&
              e.$2.contains('request_size=4194304'),
        ),
        isTrue,
      );
      expect(audioPlayer.openedMedia, hasLength(1));
      final extras = audioPlayer.openedMedia.first.extras;
      expect(extras?.containsKey('stream-lavf-o') ?? false, isFalse);
      expect(extras?.containsKey('http-persistent') ?? false, isFalse);

      audioController.onClose();
      await GStorage.setting.put(SettingBoxKey.mediaProxyConns, 2);
    },
  );
}
