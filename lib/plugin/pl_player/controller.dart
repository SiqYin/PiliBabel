import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'dart:async' show Completer, StreamSubscription, Timer, unawaited;
import 'dart:convert' show ascii, utf8;
import 'dart:io' show InternetAddress, Platform;
import 'dart:math' show max, min;
import 'dart:ui' as ui;

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/http/constants.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/common/account_type.dart';
import 'package:PiliPlus/models/common/audio_normalization.dart';
import 'package:PiliPlus/models/common/dm_chart_source.dart';
import 'package:PiliPlus/models/common/super_resolution_type.dart';
import 'package:PiliPlus/models/common/video/video_type.dart';
import 'package:PiliPlus/models/user/danmaku_rule.dart';
import 'package:PiliPlus/models/video/play/url.dart';
import 'package:PiliPlus/models_new/video/video_shot/data.dart';
import 'package:PiliPlus/pages/danmaku/danmaku_model.dart';
import 'package:PiliPlus/pages/setting/models/play_settings.dart'
    show kMaxVolume;
import 'package:PiliPlus/pages/sponsor_block/block_mixin.dart';
import 'package:PiliPlus/plugin/pl_player/models/data_source.dart';
import 'package:PiliPlus/plugin/pl_player/models/data_status.dart';
import 'package:PiliPlus/plugin/pl_player/models/double_tap_type.dart';
import 'package:PiliPlus/plugin/pl_player/models/duration.dart';
import 'package:PiliPlus/plugin/pl_player/models/fullscreen_mode.dart';
import 'package:PiliPlus/plugin/pl_player/models/fullscreen_layout.dart';
import 'package:PiliPlus/plugin/pl_player/models/heart_beat_type.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_repeat.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_status.dart';
import 'package:PiliPlus/plugin/pl_player/models/speed_lock_hint.dart';
import 'package:PiliPlus/plugin/pl_player/models/video_fit_type.dart';
import 'package:PiliPlus/plugin/pl_player/utils/fullscreen.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/quality_downgrade_bubble.dart';
import 'package:PiliPlus/services/live_pip_overlay_service.dart';
import 'package:PiliPlus/services/local_history_service.dart';
import 'package:PiliPlus/services/pip_overlay_service.dart';
import 'package:PiliPlus/services/service_locator.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/android/android_helper.dart';
import 'package:PiliPlus/utils/android/bindings.g.dart';
import 'package:PiliPlus/utils/asset_utils.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/extension/box_ext.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/media_proxy.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:PiliPlus/utils/video_utils.dart';
import 'package:archive/archive.dart' show getCrc32;
import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:dio/dio.dart';
import 'package:easy_debounce/easy_throttle.dart';
import 'package:flutter/foundation.dart'
    show clampDouble, kDebugMode, visibleForTesting;
import 'package:flutter/services.dart' show HapticFeedback, DeviceOrientation;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter_volume_controller/flutter_volume_controller.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:native_device_orientation/native_device_orientation.dart';
import 'package:path/path.dart' as path;
import 'package:screen_brightness_platform_interface/screen_brightness_platform_interface.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:window_manager/window_manager.dart';
import 'package:PiliPlus/plugin/pl_player/models/auto_audio_only_state.dart';
import 'package:PiliPlus/plugin/pl_player/models/playback_resume.dart';
import 'package:PiliPlus/common/design/design.dart';

typedef PlayCallback = Future<void>? Function();
typedef PlayerInitCallback = Future<void> Function();

class PlPlayerController with BlockConfigMixin, AudioNormalizationMixin {
  Player? _videoPlayerController;
  VideoController? _videoController;

  static PlPlayerController? _instance;

  final playerStatus = PlPlayerStatus(.playing);

  final Rx<DataStatus> dataStatus = Rx(.none);

  Duration? seekToPos;
  bool hasToasted = false;
  final RxBool isSeeking = false.obs;

  final RxInt position = RxInt(0);
  final RxInt seekPosition = RxInt(0);
  int get progress => isSeeking.value ? seekPosition.value : position.value;

  int get positionInMilliseconds =>
      videoPlayerController?.state.position.inMilliseconds ?? 0;

  final RxInt buffered = RxInt(0);

  final RxInt duration = RxInt(0);

  int durationInMilliseconds = 0;

  void updateDuration(Duration value) {
    duration.value = value.inSeconds;
    durationInMilliseconds = value.inMilliseconds;
  }

  int _playerCount = 0;

  late double lastPlaybackSpeed = 1.0;
  final RxDouble _playbackSpeed = Pref.playSpeedDefault.obs;

  /// 当前视频轨码率（bit/s），null 表示未知（退回用户设定的固定缓冲）。
  int? _videoBitrate;
  late final RxDouble _longPressSpeed = Pref.longPressSpeedDefault.obs;

  final RxDouble volume = RxDouble(
    PlatformUtils.isDesktop ? Pref.desktopVolume : 1.0,
  );
  final setSystemBrightness = Pref.setSystemBrightness;

  /// 系统音量（仅在应用内音量模式下用于追踪当前系统音量）
  final RxDouble systemVolume = RxDouble(1.0);

  /// duck 相关状态
  bool _isDucked = false;
  double _preDuckVolume = 1.0;
  final RxDouble brightness = (-1.0).obs;

  final RxBool showControls = false.obs;

  final RxBool showBrightnessStatus = false.obs;

  final RxBool longPressStatus = false.obs;

  /// 长按倍速锁定（仅当次播放生效，不持久化）
  bool speedLocked = false;

  /// 长按倍速锁定提示（六态，驱动播放器顶部 toast）
  final Rx<SpeedLockHint> speedLockHint = SpeedLockHint.none.obs;

  /// 长按中滑动越线后的预备态：松手才提交锁定/解锁
  bool _speedLockArmed = false;
  Timer? _speedLockHintTimer;

  final RxBool controlsLock = false.obs;

  final RxBool isFullScreen = false.obs;
  late final Rx<FullscreenLayout> fullscreenLayout = Pref.fullscreenLayout.obs;
  bool editingFullscreenLayout = false;

  bool get usesFullscreenLayout =>
      isFullScreen.value && !isLive && !isPipMode;

  Future<void> saveFullscreenLayout(FullscreenLayout layout) async {
    await Pref.saveFullscreenLayout(layout);
    fullscreenLayout.value = layout;
  }

  /// 任一播放器是否处于全屏（含桌面原生全屏与应用内全屏）。
  ///
  /// 用静态 Rx 而不是 `PlPlayerController.instance`：顶层窗口拖动区在播放器
  /// 尚未创建时也要能安全订阅，否则 Obx 读不到任何 observable 会直接抛错。
  static final RxBool anyFullScreen = false.obs;
  void Function(bool isFullScreen)? onFullScreenChanged;
  // 系统原生 PiP 状态
  final RxBool isNativePip = false.obs;
  bool isLive = false;

  bool _isVertical = false;

  final Rx<VideoFitType> videoFit = Rx(.contain);

  late final RxBool continuePlayInBackground =
      Pref.continuePlayInBackground.obs;

  // _autoPlay removed: passed explicitly into _initializePlayer(autoplay)

  /// 進「聽視頻」頁時置真：抑制正在進行的 setDataSource 於載入完成後自動起播。
  /// 一次性：在自動播放檢查處消費後即重置，避免影響後續的正常起播。
  bool suppressAutoplayOnce = false;

  /// 进入「听视频」页（`/audio`）期间挂起视频播放器单例，禁止看门狗、延迟报错、
  /// 字幕回调、音频焦点或异步 setDataSource 重新拉流/起播。
  bool suspendedForAudio = false;
  int _audioSuspendGen = 0;

  bool get _isAudioBlocked =>
      suspendedForAudio || Get.currentRoute == '/audio';

  void suspendForAudioPage({bool stopMedia = false}) {
    suspendedForAudio = true;
    suppressAutoplayOnce = true;
    _userPaused = true;
    _audioSuspendGen++;
    _switchingLine = false;
    _stallTimer?.cancel();
    _stallTimer = null;
    MediaProxy.cancelScope('video');
    if (_videoPlayerController case final p?) {
      try {
        p.setProperty('pause', 'yes');
      } catch (_) {}
      if (stopMedia) {
        unawaited(p.stop().catchError((_) {}));
      } else {
        unawaited(p.pause().catchError((_) {}));
      }
    }
    playerStatus.value = PlayerStatus.paused;
  }

  bool _hasDataSource = false;

  void resumeFromAudioPage() {
    suspendedForAudio = false;
    suppressAutoplayOnce = false;
    if (_stallTimer == null &&
        !_skipMediaHeader &&
        _hasDataSource &&
        dataSource is NetworkSource &&
        _videoPlayerController != null) {
      _stallTimer = Timer.periodic(
        const Duration(seconds: _stallTickSec),
        (_) => _checkPlaybackStall(),
      );
    }
  }

  // 记录历史记录
  int? _aid;
  String? _bvid;
  int? cid;
  int? roomId;
  int? _epid;
  int? _seasonId;
  int? _pgcType;
  VideoType _videoType = VideoType.ugc;
  int _heartDuration = 0;
  PlaybackResume? _playbackResume;
  bool _skipMediaHeader = false;
  int? width;
  int? height;

  late final tryLook = !Accounts.get(AccountType.video).isLogin && Pref.p1080;

  late DataSource dataSource;

  /// 播放饿死看门狗状态。DASH 的视频流与音频流是两条独立已签名直链，海外被限速时
  /// 常见「音频照常走、画面停住」或「每隔几秒卡一下」：mpv 不会产生任何 error 事件，
  /// 只是一直处于缓冲状态。判据**不能用 position**——音频是 A/V 同步的主时钟，音频还在
  /// 走时 position 照常推进，那正是「画面停住」的形态，用 position 判定等于永远不触发。
  /// 能用的只有缓冲本身：`buffering` 持续为真、或前向缓冲已被抽干 == 视频流跟不上。
  /// 恢复分三级并带冷却：先忍着（短抖动会自愈）→ 换 B 站已下发的另一条线路 →
  /// 重取 playurl；避免「用重开去治卡顿，反而自己制造更多卡顿」。
  Timer? _stallTimer;
  int _stallTicks = 0; // 连续饿死 tick 数（每 tick 2 秒）
  int _healthyTicks = 0; // 连续健康 tick 数，用于解除窗口冷却
  int _recoveriesInWindow = 0; // 当前窗口内已恢复次数
  int _recoverWindowStartMs = 0; // 当前统计窗口起点
  int _lastRecoveryMs = 0; // 上次恢复时刻（单次冷却）
  bool _switchingLine = false;
  int _lineIndex = 0;
  int _startPos = -1; // 本次打开媒体时的起始位置
  bool _startedPlaying = false; // 位置真正推进过才启用判定，避免开播缓冲被误判
  int _effWindowStartMs = 0; // 吞吐统计窗口起点（0 = 下一拍重新起算）
  int _effWindowStartPos = 0; // 窗口起点时的播放位置
  int _effBadWindows = 0; // 连续几个窗口"带不动"
  int _switchesSinceQuality = 0; // 本轮已连续换线几次（决定何时该降码率）
  bool _escalationExhausted = false; // 线路换遍且已到最低画质：不再自动动作

  /// 首次加载超时自愈。
  ///
  /// 与 [_stallTicks] 的饿死判据是**两回事**：那条判据必须"位置真正推进过"
  /// 才启用（[_startedPlaying]，避免把开播时的正常缓冲误判成停摆）。于是
  /// 「首条直链根本不可用（403 / TLS 失败 / 0 吞吐）」这种故障没有任何人管 ——
  /// 用户看到的就是黑屏 + 0% 一直挂着、永远不自动调整。
  ///
  /// 这里专门补上：从开播起计时，超过阈值仍未出画就按「换线（必须探测通过）
  /// → 重取播放地址 → 放弃并切成可点的错误态」三级阶梯自愈，每级之间有
  /// 冷却、总次数封顶，绝不无限重开。
  int _initialLoadTicks = 0;
  int _initialLoadStage = 0; // 0=未动作 1=已换线 2=已重取地址 3=已放弃

  /// 用户**主动**暂停（区别于 mpv 的 cache-pause：后者由缓冲抽干触发，
  /// playerStatus 同样会变成 paused，无法区分）。首次加载自愈据此跳过，
  /// 避免用户暂停在加载中时被后台换线。
  bool _userPaused = false;

  /// 视频+音频合成一条 mpv EDL（与打开时的格式保持一致）
  String dashEdl(String video, String? audio, {required bool fileSource}) {
    if (audio == null || audio.isEmpty) {
      return video;
    }
    if (onlyPlayAudio.value) {
      return audio;
    }
    final vLen = fileSource ? utf8.encode(video).length : video.length;
    final aLen = fileSource ? utf8.encode(audio).length : audio.length;
    return 'edl://'
        '!no_chapters;'
        '%$vLen%$video;'
        '!new_stream;!no_chapters;'
        '%$aLen%$audio';
  }

  Timer? _timer;
  StreamSubscription? _subForSeek;

  Box setting = GStorage.setting;

  // final Durations durations;

  String get bvid => _bvid!;

  bool isCurrentVideoSource({
    required String bvid,
    required int cid,
  }) =>
      dataStatus.value == DataStatus.loaded &&
      _bvid == bvid &&
      this.cid == cid;

  /// 是否仍指向指定视频源（不要求 DataStatus.loaded，用于停播/抢占守卫，
  /// 避免加载或缓冲切换期间漏暂停旧视频）。
  bool matchesVideoSource({
    required String bvid,
    required int cid,
  }) => !isLive && _bvid == bvid && this.cid == cid;

  /// 视频播放速度
  double get playbackSpeed => _playbackSpeed.value;

  // 长按倍速
  double get longPressSpeed => _longPressSpeed.value;

  /// [videoPlayerController] instance of Player
  Player? get videoPlayerController => _videoPlayerController;

  /// [videoController] instance of Player
  VideoController? get videoController => _videoController;

  bool isMuted = false;

  /// 听视频
  late final RxBool onlyPlayAudio = false.obs;

  /// 后台自动只听音频状态机
  AutoAudioOnlyState _autoAudioState = AutoAudioOnlyState.idle;
  Timer? _autoAudioOnlyTimer;
  bool _audioReopened = false;
  AppLifecycleState? _lastAppLifecycleState;
  bool _autoAudioRestoreInProgress = false;
  int _autoAudioRestoreGeneration = 0;
  Timer? _autoAudioRestoreTimer;
  StreamSubscription? _autoAudioRestoreSubscription;
  Completer<bool>? _autoAudioRestoreCompleter;
  final RxBool suppressBufferingIndicator = false.obs;

  /// 自动恢复需要重初始化的回调（视频→playerInit，直播→queryLiveUrl）
  PlayerInitCallback? onNeedsPlayerInit;

  /// 线路吞吐不足以支撑当前码率时的「降一档画质」回调（由视频页实现）。
  /// 返回 true 表示已降档并重新打开媒体。播放器只负责发现"这条线带不动"，
  /// 不关心画质细节。
  /// 参数 ≈ 实测吞吐 ÷ 当前码率，供实现方直接算出目标档位
  Future<bool> Function(double ratio)? onNeedLowerQuality;

  /// 返回**下一档更低画质**的描述（如「720P 高清」），已是最低档时返回 null。
  ///
  /// 降档改成「询问用户」之后，提示语里要写出目标档位，而画质列表只有视频页
  /// 知道，所以由视频页提供这个查询。
  String? Function()? describeNextLowerQuality;

  /// 稳定一段时间后「把画质升回去」的回调（由视频页实现）。
  ///
  /// 降码率是「退一步」，网速恢复了不升回去，用户会一直停在低画质 ——
  /// 官方也是双向的。返回 true 表示已升档并重新打开媒体。
  /// 由实现方保证**一次只升一档**（一上来跳回原档又卡，比不升更糟）。
  Future<bool> Function()? onNeedRestoreQuality;

  /// 镜像
  late final RxBool flipX = false.obs;

  late final RxBool flipY = false.obs;

  final RxBool isBuffering = true.obs;

  /// 下一次 [_recoverPlaybackStall] 是否强制允许换线（只给「画面冻住」那条路用，
  /// 读到即清）。
  bool _forceLineSwitch = false;

  /// 正在重新打开媒体（换线路、点「重新加载」，以及卡顿后的自愈重开）。
  ///
  /// 这段时间 mpv 会先销毁再重建视频输出，画面必然是黑的，而此时
  /// `dataStatus` 仍是 [DataStatus.loaded]、`isBuffering` 也可能为假，
  /// 加载指示器的两个原有条件全都覆盖不到 —— 这正是「点重新加载后长时间黑屏」
  /// 的成因：不是卡住了，是没人告诉用户正在重开。
  final RxBool isReloading = false.obs;

  /// 是否已确认「音频在走、视频不出画」（见 [_checkVideoTrackFrozen]）。
  ///
  /// 加载指示器的三个原有条件（loading / isReloading / isBuffering）**没有一个**
  /// 能反映视频轨有没有出画：`isBuffering` 由 mpv 的 paused-for-cache 推导，音频
  /// 缓冲够了它就是假，而此时视频输出可能一帧都没出（`cache-buffering-state` 到
  /// 100 也只代表缓存填满）。于是出现「加载图标 + 进度条 + 百分比到 100 → 全部
  /// 消失 → 音频在播、画面全黑、零提示」。
  ///
  /// 由看门狗在拿到**肯定证据**（position 在推进 且 `estimated-vf-fps` 读到 0）
  /// 并持续 [_frozenVideoWarnSec] 秒后置真，指示器据此重新顶上并给出可点的提示。
  final RxBool videoStalled = false.obs;

  /// 是否应该显示加载指示器（不含 [suppressBufferingIndicator] 的抑制）。
  ///
  /// 与旧判据的区别有两处：
  /// ① 不再要求 `playerStatus.isPlaying`。mpv 的 cache-pause 会同时把 `pause`
  ///    置真，而 media_kit 的 `playing` 直接由 `pause` 推导，所以真正"在等数据"
  ///    的时候 isPlaying 恰恰是假 —— 旧判据恰好把最该提示的那种卡顿排除掉了。
  /// ② 补上 [isReloading]，覆盖重开媒体这段既不缓冲、也没在加载的空窗。
  bool get showLoadIndicator =>
      dataStatus.loading ||
      isReloading.value ||
      isBuffering.value ||
      // 「音频在走、视频不出画」（见 [videoStalled]）：此时上面三个条件可能全不
      // 成立 —— 缓冲够了 isBuffering 就是假 —— 而画面仍然是黑的。不在这里顶上，
      // 用户就是对着黑屏零提示地干等。
      videoStalled.value ||
      // 加载失败也要保留指示器：否则 error 态下三个条件全不成立，整个画面
      // 纯黑、零反馈，用户分不清「在加载」和「已经死了」。指示器在 error 时
      // 换成错误图标 + 「加载失败，点击重试」（点击即 refreshPlayer 重试）。
      dataStatus.value == DataStatus.error;

  /// 加载指示器上显示的百分比（0~99）；-1 表示当前没有有效值。
  ///
  /// 数据源是 mpv 的 `cache-buffering-state`，但**不能直接拿它当进度条** ——
  /// 它是「当前缓存填充度」，有两个致命性质（实测）：
  /// * **会回落**：播放一边消费一边填，数值会往下掉（11% → 6%），进度条来回跳；
  /// * **到 100 不代表能播**：100 只表示缓存填满，此时画面可能仍未开始，
  ///   于是出现「跳到 100% 然后卡住」。
  ///
  /// 所以这里做两件事：**单调化**（同一轮加载内只增不减）和**封顶 99**
  /// （100% 留给真正开始播放那一刻，而那时指示器本身也就消失了）。
  /// 一轮加载结束（指示器隐藏）时复位，下一轮从 0 重新递增。
  final RxInt cacheFill = (-1).obs;
  Timer? _cacheFillTimer;

  /// 本轮加载里见过的最大填充度，用于单调化显示。
  int _loadPercentPeak = 0;

  void _startCacheFillPolling() {
    _cacheFillTimer ??= Timer.periodic(const Duration(milliseconds: 250), (_) {
      // 指示器没显示 = 本轮加载结束：复位，避免下一轮接着上一轮的峰值继续涨
      if (!showLoadIndicator) {
        if (cacheFill.value != -1) cacheFill.value = -1;
        _loadPercentPeak = 0;
        return;
      }
      final player = _videoPlayerController;
      if (player == null) return;
      try {
        final v = int.tryParse(
          player.getProperty('cache-buffering-state').trim(),
        );
        if (v == null || v < 0 || v > 100) return;
        if (v > _loadPercentPeak) _loadPercentPeak = v;
        // 封顶 99：见上方注释，100 不作为「加载进度」展示
        final shown = _loadPercentPeak > 99 ? 99 : _loadPercentPeak;
        if (shown != cacheFill.value) cacheFill.value = shown;
      } catch (_) {
        // 本地文件 / 属性不可用：保持 -1，界面退回旧的「已缓冲/总时长」算法
      }
    });
  }

  void _stopCacheFillPolling() {
    _cacheFillTimer?.cancel();
    _cacheFillTimer = null;
    cacheFill.value = -1;
  }

  /// 已加载百分比（0~100）：加载/缓冲阶段优先用 mpv 的
  /// `cache-buffering-state`（见 [cacheFill]），不可用时退回
  /// 「已缓冲到的最远位置占总时长的比例」。
  ///
  /// 直播没有总时长，返回 null，界面上就只显示动画不显示数字。
  int? get loadedPercent {
    final total = duration.value;
    if (isLive || total <= 0) return null;
    // 加载/卡顿补缓冲阶段：mpv 的 cache-buffering-state 会从 0 涨到 100
    // （OSD 上的「缓冲中… X%」就是它），播放开始那一刻恰好 100 ——
    // 这才是用户预期的「加载进度」。原来的「已缓冲时长/总时长」在长视频上
    // 只有百分之几（readahead 有上限），看起来就是一直 0%、2%、3% 不动。
    final fill = cacheFill.value;
    if (fill > 0) return fill.clamp(0, 100);
    final ahead = position.value + buffered.value;
    if (ahead <= 0) return 0;
    return (ahead * 100 / total).clamp(0, 100).round();
  }

  /// 全屏方向
  // ignore: unnecessary_getters_setters
  bool get isVertical => _isVertical;

  set isVertical(bool value) {
    _isVertical = value;
  }

  /// 弹幕开关
  late final RxBool enableShowDanmaku = Pref.enableShowDanmaku.obs;
  late final RxBool enableShowLiveDanmaku = Pref.enableShowLiveDanmaku.obs;
  RxBool get enableShowDanmakuAdaptive =>
      isLive ? enableShowLiveDanmaku : enableShowDanmaku;

  late final bool autoPiP = Pref.autoPiP;
  bool get isPipMode =>
      isNativePip.value ||
      (Platform.isAndroid && AndroidHelper.isPipMode) ||
      (PlatformUtils.isDesktop && isDesktopPip);
  late bool isDesktopPip = false;

  /// 桌面端「应用内全屏」（右键视频区域进入）。此时窗口本身没有切成原生全屏，
  /// 播放器只是铺满窗口；标题栏被隐藏后窗口无处可拖，需要视频画面本身能拖动窗口。
  bool _inAppFullScreen = false;
  bool get isInAppFullScreen => _inAppFullScreen;

  late Rect _lastWindowBounds;

  late final showWindowTitleBar = Pref.showWindowTitleBar;
  late final RxBool isAlwaysOnTop = false.obs;
  Future<void> setAlwaysOnTop(bool value) {
    isAlwaysOnTop.value = value;
    return windowManager.setAlwaysOnTop(value);
  }

  Future<void> exitDesktopPip() {
    isDesktopPip = false;
    return () async {
      // Clear aspectRatio before restoring minimumSize and bounds so GTK3/Wayland
      // window managers do not constrain the restored bounds to the PiP ratio.
      await windowManager.setAspectRatio(0);
      await Future.wait([
        if (showWindowTitleBar)
          windowManager.setTitleBarStyle(TitleBarStyle.normal),
        windowManager.setMinimumSize(const Size(400, 700)),
        windowManager.setBounds(_lastWindowBounds),
        setAlwaysOnTop(false),
      ]);
    }();
  }

  Future<void> enterDesktopPip() async {
    if (isFullScreen.value) return;

    isDesktopPip = true;

    _lastWindowBounds = await windowManager.getBounds();

    if (showWindowTitleBar) {
      windowManager.setTitleBarStyle(TitleBarStyle.hidden);
    }

    final Size size;
    final state = videoPlayerController!.state;
    int width = state.width;
    int height = state.height;
    if (width == 0) {
      width = this.width ?? 16;
    }
    if (height == 0) {
      height = this.height ?? 9;
    }
    if (height > width) {
      size = Size(280.0, 280.0 * height / width);
    } else {
      size = Size(280.0 * width / height, 280.0);
    }

    await windowManager.setMinimumSize(size);
    setAlwaysOnTop(true);
    windowManager
      ..setSize(size)
      ..setAspectRatio(width / height);
  }

  void toggleDesktopPip() {
    if (isDesktopPip) {
      exitDesktopPip();
    } else {
      enterDesktopPip();
    }
  }

  late bool _isAutoEnterPip = false;
  bool get isAutoEnterPip => _isAutoEnterPip;

  static bool get _isCurrVideoPage {
    final routing = Get.routing;
    if (routing.route is! GetPageRoute) {
      return false;
    }
    return _isVideoPage(routing.current);
  }

  static bool _isVideoPage(String routeName) {
    return routeName == '/videoV' || routeName == '/liveRoom';
  }

  bool get _isInInAppPip {
    return PipOverlayService.isInPipMode || LivePipOverlayService.isInPipMode;
  }

  void enterPip({bool autoEnter = false}) {
    if (videoPlayerController case NativePlayer(:final state)) {
      PageUtils.enterPip(
        autoEnter: autoEnter,
        width: state.width == 0 ? width : state.width,
        height: state.height == 0 ? height : state.height,
        isLive: isLive,
        isPlaying: playerStatus.isPlaying,
      );
    }
  }

  // void _disableAutoEnterPipIfNeeded() {
  //   // 对齐上游逻辑，如果是从视频页返回到非视频页，则切断 Auto-Enter PiP
  //   if (!_isPreviousVideoPage) {
  //     _disableAutoEnterPip();
  //   }
  // }

  void disableAutoEnterPip() => _disableAutoEnterPip();

  void _disableAutoEnterPip() {
    if (_isAutoEnterPip) {
      PiliAndroidHelper.disableAutoEnterPip();
    }
  }

  // 弹幕相关配置
  late final enableTapDm = PlatformUtils.isMobile && Pref.enableTapDm;
  late final enableTwoFingerDoubleTapDm =
      PlatformUtils.isMobile && Pref.enableTwoFingerDoubleTapDm;
  late RuleFilter filters = Pref.danmakuFilterRule;
  // 关联弹幕控制器
  DanmakuController<DanmakuExtra>? danmakuController;
  bool showDanmaku = true;
  Set<int> dmState = <int>{};
  late final mergeDanmaku = Pref.mergeDanmaku;
  late final String midHash = getCrc32(
    ascii.encode(Accounts.main.mid.toString()),
    0,
  ).toRadixString(16);
  late final RxDouble danmakuOpacity = Pref.danmakuOpacity.obs;

  late List<double> speedList = Pref.speedList;
  late bool enableAutoLongPressSpeed = Pref.enableAutoLongPressSpeed;
  late final showControlDuration = Pref.enableLongShowControl
      ? const Duration(seconds: 30)
      : const Duration(seconds: 3);
  // 字幕
  late double subtitleFontScale = Pref.subtitleFontScale;
  late double subtitleFontScaleFS = Pref.subtitleFontScaleFS;
  late int subtitlePaddingH = Pref.subtitlePaddingH;
  late int subtitlePaddingB = Pref.subtitlePaddingB;
  late double subtitleBgOpacity = Pref.subtitleBgOpacity;
  final bool showVipDanmaku = Pref.showVipDanmaku; // loop unswitching
  late double subtitleStrokeWidth = Pref.subtitleStrokeWidth;
  late int subtitleFontWeight = Pref.subtitleFontWeight;
  // 副字幕(位置边距与主字幕共用)
  late double subtitleSecondaryFontScale = Pref.subtitleSecondaryFontScale;
  late double subtitleSecondaryFontScaleFS = Pref.subtitleSecondaryFontScaleFS;
  late double subtitleSecondaryBgOpacity = Pref.subtitleSecondaryBgOpacity;
  late double subtitleSecondaryStrokeWidth = Pref.subtitleSecondaryStrokeWidth;
  late int subtitleSecondaryFontWeight = Pref.subtitleSecondaryFontWeight;
  late double subtitleSecondarySpacing = Pref.subtitleSecondarySpacing;

  // settings
  late final showFSActionItem = Pref.showFSActionItem;
  late final enableShrinkVideoSize = Pref.enableShrinkVideoSize;
  late final enablePinchRotate = Pref.enablePinchRotate;
  late final darkVideoPage = Pref.darkVideoPage;
  late final enableSlideVolumeBrightness = Pref.enableSlideVolumeBrightness;
  late final enableSlideFS = Pref.enableSlideFS;
  late final enableDragSubtitle = Pref.enableDragSubtitle;
  late final fastForBackwardDuration = Duration(
    seconds: Pref.fastForBackwardDuration,
  );

  late final horizontalSeasonPanel = Pref.horizontalSeasonPanel;
  late final preInitPlayer = Pref.preInitPlayer;
  late final showRelatedVideo = Pref.showRelatedVideo;
  late final showVideoReply = Pref.showVideoReply;
  late final showBangumiReply = Pref.showBangumiReply;
  late final reverseFromFirst = Pref.reverseFromFirst;
  late final horizontalPreview = Pref.horizontalPreview;
  DmChartSource get dmChartSource => Pref.dmChartSource;
  bool get showDmChart => dmChartSource.isEnabled;
  late final showViewPoints = Pref.showViewPoints;
  late final showFsScreenshotBtn = Pref.showFsScreenshotBtn;
  late final showFsLockBtn = Pref.showFsLockBtn;
  late final showFsLockBtnRight = Pref.showFsLockBtnRight;
  late final keyboardControl = Pref.keyboardControl;
  late final uiScale = Pref.uiScale;

  late final bool autoEnterFullScreen = Pref.autoEnterFullScreen;
  late final bool autoExitFullscreen = Pref.autoExitFullscreen;
  late final bool autoPlayEnable = Pref.autoPlayEnable;
  late final bool enableVerticalExpand = Pref.enableVerticalExpand;
  late final bool pipNoDanmaku = Pref.pipNoDanmaku;

  late final bool tempPlayerConf = Pref.tempPlayerConf;

  static const int videoPictureParameterMin = -100;
  static const int videoPictureParameterMax = 100;
  static const int audioDelayMin = -1000;
  static const int audioDelayMax = 1000;
  static const int audioDelayStep = 10;
  static const Duration _videoPictureSaveDelay = Duration(milliseconds: 300);

  late final RxInt videoBrightness =
      (tempPlayerConf ? 0 : Pref.videoBrightness).obs;
  late final RxInt videoContrast =
      (tempPlayerConf ? 0 : Pref.videoContrast).obs;
  late final RxInt videoSaturation =
      (tempPlayerConf ? 0 : Pref.videoSaturation).obs;
  late final RxInt videoGamma = (tempPlayerConf ? 0 : Pref.videoGamma).obs;
  late final RxInt videoHue = (tempPlayerConf ? 0 : Pref.videoHue).obs;
  late final RxInt audioDelayMs =
      (tempPlayerConf ? 0 : Pref.audioDelayMs).obs;
  Timer? _videoPictureSaveTimer;

  late int? cacheVideoQa = PlatformUtils.isMobile ? null : Pref.defaultVideoQa;
  late int cacheAudioQa = Pref.defaultAudioQa;
  bool? _enableHeartOverride;
  bool get enableHeart =>
      _enableHeartOverride ??
      (!Pref.historyPause &&
          (Accounts.heartbeat.isLogin || !Accounts.history.isLogin));
  @visibleForTesting
  set enableHeart(bool value) => _enableHeartOverride = value;
  late final String? hwdec = Pref.enableHA ? Pref.hardwareDecoding : null;

  late final progressType = Pref.btmProgressBehavior;
  late final enableQuickDouble = Pref.enableQuickDouble;
  late final fullScreenGestureReverse = Pref.fullScreenGestureReverse;

  late final isRelative = Pref.useRelativeSlide;
  late final offset = isRelative
      ? Pref.sliderDuration / 100
      : Pref.sliderDuration * 1000;

  num get sliderScale => isRelative ? durationInMilliseconds * offset : offset;

  // 播放顺序相关
  late PlayRepeat playRepeat = Pref.playRepeat;

  TextStyle _buildSubtitleStyle({
    required double fontScale,
    required double fontScaleFS,
    required int fontWeight,
    required double bgOpacity,
  }) => TextStyle(
    height: 1.5,
    fontSize: 16 * (isFullScreen.value ? fontScaleFS : fontScale),
    letterSpacing: 0.1,
    wordSpacing: 0.1,
    color: Colors.white,
    fontWeight: FontWeight.values[fontWeight],
    backgroundColor: bgOpacity == 0
        ? null
        : Colors.black.withValues(alpha: bgOpacity),
  );

  TextStyle get subTitleStyle => _buildSubtitleStyle(
    fontScale: subtitleFontScale,
    fontScaleFS: subtitleFontScaleFS,
    fontWeight: subtitleFontWeight,
    bgOpacity: subtitleBgOpacity,
  );

  TextStyle get subTitleSecondaryStyle => _buildSubtitleStyle(
    fontScale: subtitleSecondaryFontScale,
    fontScaleFS: subtitleSecondaryFontScaleFS,
    fontWeight: subtitleSecondaryFontWeight,
    bgOpacity: subtitleSecondaryBgOpacity,
  );

  late final Rx<SubtitleViewConfiguration> subtitleConfig = getSubConfig.obs;
  String? _activeVideoContextKey;

  SubtitleViewConfiguration get getSubConfig {
    final subTitleStyle = this.subTitleStyle;
    final secondaryStyle = subTitleSecondaryStyle;

    // 无背景时用描边保证可读性,主副字幕各自独立
    TextStyle? strokeOf(TextStyle base, double bgOpacity, double strokeWidth) =>
        bgOpacity == 0
        ? base.copyWith(
            color: null,
            background: null,
            backgroundColor: null,
            foreground: Paint()
              ..color = Colors.black
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth,
          )
        : null;

    return SubtitleViewConfiguration(
      style: subTitleStyle,
      strokeStyle: strokeOf(
        subTitleStyle,
        subtitleBgOpacity,
        subtitleStrokeWidth,
      ),
      secondaryStyle: secondaryStyle,
      secondaryStrokeStyle: strokeOf(
        secondaryStyle,
        subtitleSecondaryBgOpacity,
        subtitleSecondaryStrokeWidth,
      ),
      spacing: subtitleSecondarySpacing,
      padding: EdgeInsets.only(
        left: subtitlePaddingH.toDouble(),
        right: subtitlePaddingH.toDouble(),
        bottom: subtitlePaddingB.toDouble(),
      ),
      textScaleFactor: 1,
    );
  }

  void updateSubtitleStyle() {
    subtitleConfig.value = getSubConfig;
  }

  void onUpdatePadding(EdgeInsets padding) {
    subtitlePaddingB = padding.bottom.round().clamp(0, 200);
    putSubtitleSettings();
  }

  static PlPlayerController? get instance => _instance;

  static bool instanceExists() {
    return _instance != null;
  }

  static void setPlayCallBack(
    PlayCallback? playCallBack, {
    String? playOwnerTag,
  }) {
    _playCallBack = playCallBack;
    _playOwnerTag = playCallBack == null ? null : playOwnerTag;
  }

  static void setPlayOwnerTag(String? playOwnerTag) {
    _playOwnerTag = playOwnerTag;
  }

  static String? _playOwnerTag;
  static String? get playOwnerTag => _playOwnerTag;
  static PlayCallback? _playCallBack;

  static Future<void>? playIfExists() {
    if (_instance?._isAudioBlocked == true || Get.currentRoute == '/audio') {
      return null;
    }
    if (_instance != null && !(_instance!.playerStatus.isPlaying)) {
      return _instance!.play();
    }
    return _playCallBack?.call();
  }

  // try to get PlayerStatus
  static PlayerStatus? getPlayerStatusIfExists() {
    return _instance?.playerStatus.value;
  }

  static Future<void> pauseIfExists({
    bool notify = true,
    bool isInterrupt = false,
  }) async {
    if (_instance?.playerStatus.isPlaying ?? false) {
      await _instance?.pause(notify: notify, isInterrupt: isInterrupt);
    }
  }

  static Future<void> seekToIfExists(
    Duration position, {
    bool isSeek = true,
  }) async {
    await _instance?.seekTo(position, isSeek: isSeek);
  }

  static double? getVolumeIfExists() {
    return _instance?.volume.value;
  }

  static Future<void>? setVolumeIfExists(
    double volumeNew, {
    bool showIndicator = true,
  }) {
    return _instance?.setVolume(volumeNew, showIndicator: showIndicator);
  }

  Box video = GStorage.video;

  bool visible = true;

  DeviceOrientation? _orientation;
  late final checkIsAutoRotate = Platform.isAndroid && mode != .gravity;
  StreamSubscription<OrientationParams>? _orientationListener;
  OrientationParams? _pendingLayoutOrientation;

  void finishFullscreenLayoutEditing({required bool applyOrientation}) {
    editingFullscreenLayout = false;
    final pending = _pendingLayoutOrientation;
    _pendingLayoutOrientation = null;
    if (applyOrientation && pending != null) {
      _onOrientationChanged(pending);
    }
  }

  void _stopOrientationListener() {
    _orientationListener?.cancel();
    _orientationListener = null;
  }

  void _onOrientationChanged(OrientationParams param) {
    _orientation = param.orientation;
    if (editingFullscreenLayout) {
      _pendingLayoutOrientation = param;
      return;
    }
    if (Platform.isIOS && !visible) return;
    final orientation = param.orientation;
    final isFullScreen = this.isFullScreen.value;
    if (!shouldPlPlayerHandleOrientation(
      horizontalScreen: horizontalScreen,
      isFullScreen: isFullScreen,
    )) {
      return;
    }
    if (checkIsAutoRotate &&
        param.isAutoRotate != true &&
        (!isFullScreen ||
            _isVertical ||
            orientation == .portraitUp ||
            orientation == .portraitDown)) {
      return;
    }
    switch (orientation) {
      case .portraitUp:
        if (!_isVertical && controlsLock.value) return;
        if (!horizontalScreen && !_isVertical && isFullScreen) {
          if (!isManualFS) {
            triggerFullScreen(status: false, orientation: orientation);
          }
        } else {
          portraitUpMode();
        }
      case .portraitDown:
        if (!horizontalScreen) return;
        if (!_isVertical && controlsLock.value) return;
        portraitDownMode();
      case .landscapeLeft:
        if (_isVertical && controlsLock.value) return;
        if (!horizontalScreen && !isFullScreen) {
          triggerFullScreen(orientation: orientation, isManualFS: false);
        } else {
          landscapeLeftMode();
        }
      case .landscapeRight:
        if (_isVertical && controlsLock.value) return;
        if (!horizontalScreen && !isFullScreen) {
          triggerFullScreen(orientation: orientation, isManualFS: false);
        } else {
          landscapeRightMode();
        }
    }
  }

  @visibleForTesting
  PlPlayerController.forTesting(NativePlayer player, {int playerCount = 1})
    : _videoPlayerController = player {
    _playerCount = playerCount;
    enableHeart = false;
    _skipMediaHeader = true;
    _startListeners(player);
  }

  // 添加一个私有构造函数
  PlPlayerController._() {
    if (PlatformUtils.isMobile) {
      _orientationListener = NativeDeviceOrientationPlatform.instance
          .onOrientationChanged(
            checkIsAutoRotate: checkIsAutoRotate,
            angleDegrees: Platform.isAndroid ? Pref.angleDegrees : null,
          )
          .listen(_onOrientationChanged);
    }

    if (Platform.isAndroid) {
      Utils.channel.setMethodCallHandler((call) async {
        if (call.method == 'onPipChanged') {
          final bool isInPip = call.arguments as bool;
          isNativePip.value = isInPip;
          PipOverlayService.isNativePip = isInPip;
          LivePipOverlayService.isNativePip = isInPip;
          handleAutoAudioOnlyPipChanged(isInPip);
        }
      });

      if (autoPiP) {
        if (DeviceUtils.sdkInt < 31) {
          AndroidHelper$ToDart.onUserLeaveHint = Runnable.implement(
            $Runnable(run: _onUserLeaveHint),
          );
        } else {
          _isAutoEnterPip = true;
        }
      }
    }
  }

  void _onUserLeaveHint() {
    if (_isInInAppPip) {
      enterPip();
      return;
    }
    if (playerStatus.isPlaying && _isCurrVideoPage) {
      enterPip();
    }
  }

  // 获取实例 传参
  static PlPlayerController getInstance({bool isLive = false}) {
    // 如果实例尚未创建，则创建一个新实例
    return (_instance ??= PlPlayerController._())
      ..isLive = isLive
      .._playerCount += 1;
  }

  static PlPlayerController ensureInstance({bool isLive = false}) {
    return (_instance ??= PlPlayerController._())..isLive = isLive;
  }

  static bool _isAnimPgcType(int? pgcType) => pgcType == 1 || pgcType == 4;

  void resetTempSettings({int? nextPgcType}) {
    if (!tempPlayerConf) {
      return;
    }

    if (kDebugMode) {
      debugPrint(
        '[PlPlayer] resetTempSettings (currentContext: $_activeVideoContextKey, nextPgcType: $nextPgcType)',
      );
    }

    enableShowDanmaku.value = Pref.enableShowDanmaku;
    enableShowLiveDanmaku.value = Pref.enableShowLiveDanmaku;
    videoPlayerServiceHandler?.enableBackgroundPlay = Pref.enableBackgroundPlay;
    continuePlayInBackground.value = Pref.continuePlayInBackground;
    playRepeat = Pref.playRepeat;
    cacheVideoQa = PlatformUtils.isMobile ? null : Pref.defaultVideoQa;
    cacheAudioQa = Pref.defaultAudioQa;
    if (_playbackSpeed.value != playSpeedDefault) {
      unawaited(setPlaybackSpeed(playSpeedDefault));
    }

    final defaultSuperResolutionType = _isAnimPgcType(nextPgcType)
        ? Pref.superResolutionType
        : SuperResolutionType.disable;
    superResolutionType.value = defaultSuperResolutionType;
    if (_videoPlayerController != null) {
      unawaited(
        setShader(defaultSuperResolutionType, _videoPlayerController!),
      );
    }

    resetAllVideoPictureParameters(persist: false);
  }

  int _normalizeVideoPictureParameter(num value) =>
      value.round().clamp(
        videoPictureParameterMin,
        videoPictureParameterMax,
      ).toInt();

  RxInt? _videoPictureParameterState(String property) => switch (property) {
    'brightness' => videoBrightness,
    'contrast' => videoContrast,
    'saturation' => videoSaturation,
    'gamma' => videoGamma,
    'hue' => videoHue,
    _ => null,
  };

  void setVideoPictureParameter(String property, num value) {
    final state = _videoPictureParameterState(property);
    if (state == null) return;

    final normalized = _normalizeVideoPictureParameter(value);
    state.value = normalized;
    _applyVideoPictureProperty(property, normalized);
    _scheduleVideoPictureSettingsSave();
  }

  void resetVideoPictureParameter(String property) {
    setVideoPictureParameter(property, 0);
  }

  void setAudioDelay(int value) {
    audioDelayMs.value = value.clamp(audioDelayMin, audioDelayMax).toInt();
    _applyAudioDelay();
    _scheduleVideoPictureSettingsSave();
  }

  void resetAudioDelay() => setAudioDelay(0);

  void _applyAudioDelay() {
    final player = _videoPlayerController;
    if (player == null || onlyPlayAudio.value) return;
    try {
      player.setProperty('audio-delay', (audioDelayMs.value / 1000).toString());
    } catch (_) {}
  }

  void resetAllVideoPictureParameters({bool persist = true}) {
    videoBrightness.value = 0;
    videoContrast.value = 0;
    videoSaturation.value = 0;
    videoGamma.value = 0;
    videoHue.value = 0;
    audioDelayMs.value = 0;
    applyVideoPictureParameters();
    if (persist) {
      _scheduleVideoPictureSettingsSave();
    }
  }

  /// 画面旋转角度（0/90/180/270）。桌面端菜单里的旋转按钮改它。
  final RxInt videoRotate = 0.obs;

  /// 设置旋转角度并立刻下发到播放器；重开播放器时由
  /// [applyVideoPictureParameters] 重新套用，不会丢。
  void setRotate(int value) {
    final v = value % 360;
    videoRotate.value = v;
    _applyVideoPictureProperty('video-rotate', v);
  }

  void _applyVideoPictureProperty(String property, int value) {
    final player = _videoPlayerController;
    if (player == null || onlyPlayAudio.value) return;
    try {
      player.setProperty(property, value.toString());
    } catch (_) {}
  }

  void applyVideoPictureParameters([Player? target]) {
    final player = target ?? _videoPlayerController;
    if (player == null || onlyPlayAudio.value) return;
    try {
      player
        ..setProperty('brightness', videoBrightness.value.toString())
        ..setProperty('contrast', videoContrast.value.toString())
        ..setProperty('saturation', videoSaturation.value.toString())
        ..setProperty('gamma', videoGamma.value.toString())
        ..setProperty('hue', videoHue.value.toString())
        ..setProperty('video-rotate', videoRotate.value.toString())
        ..setProperty('audio-delay', (audioDelayMs.value / 1000).toString());
    } catch (_) {}
  }

  void _scheduleVideoPictureSettingsSave() {
    if (tempPlayerConf) return;
    _videoPictureSaveTimer?.cancel();
    _videoPictureSaveTimer = Timer(
      _videoPictureSaveDelay,
      persistVideoPictureSettings,
    );
  }

  void persistVideoPictureSettings() {
    _videoPictureSaveTimer?.cancel();
    _videoPictureSaveTimer = null;
    if (tempPlayerConf) return;
    setting.putAllNE({
      SettingBoxKey.videoBrightness: videoBrightness.value,
      SettingBoxKey.videoContrast: videoContrast.value,
      SettingBoxKey.videoSaturation: videoSaturation.value,
      SettingBoxKey.videoGamma: videoGamma.value,
      SettingBoxKey.videoHue: videoHue.value,
      SettingBoxKey.audioDelayMs: audioDelayMs.value,
    });
  }

  bool _processing = false;
  bool get processing => _processing;

  // offline
  bool get isFileSource => dataSource is FileSource;

  // 初始化资源
  Future<void> setDataSource(
    DataSource dataSource, {
    bool isLive = false,
    bool autoplay = true,
    // 初始化播放位置
    Duration? seekTo,
    PlaybackResume? playbackResume,
    // 初始化播放速度
    double speed = 1.0,
    int? width,
    int? height,
    Duration? duration,
    // 方向
    bool? isVertical,
    // 记录历史记录
    int? aid,
    String? bvid,
    int? cid,
    int? roomId,
    int? epid,
    int? seasonId,
    int? pgcType,
    VideoType? videoType,
    VoidCallback? onInit,
    Volume? volume,
    bool autoFullScreenFlag = false,
    // 当前视频轨码率（bit/s）：用于按码率自适应前向缓冲
    int? videoBitrate,
  }) async {
    final suspendGen = _audioSuspendGen;
    try {
      _processing = true;
      _playbackResume = playbackResume;
      // 换视频/换P：解除倍速锁定并恢复锁定前速度。
      // 必须先于临时配置重置执行，否则 lastPlaybackSpeed 会被先行覆盖
      await releaseSpeedLock();
      final nextVideoContextKey = PipOverlayService.buildVideoContextKey(
        videoType: videoType ?? VideoType.ugc,
        bvid: bvid,
        cid: cid,
        epId: epid,
        seasonId: seasonId,
      );
      final shouldResetTempSettings =
          tempPlayerConf &&
          _activeVideoContextKey != null &&
          nextVideoContextKey != null &&
          nextVideoContextKey != _activeVideoContextKey;
      if (shouldResetTempSettings) {
        resetTempSettings(nextPgcType: pgcType);
      }
      _activeVideoContextKey = nextVideoContextKey;

      // 换源时取消自动只听定时器；点播内部换源保留音频状态。
      _cancelAutoAudioOnlyTimer();
      final wasRestoring = _autoAudioRestoreInProgress;
      _interruptAutoAudioRestore();
      if (wasRestoring &&
          _autoAudioState == AutoAudioOnlyState.autoAudioOnly &&
          !onlyPlayAudio.value) {
        _completeAutoAudioRestore();
      }
      // setDataSource 会提前改写 isLive，旧 roomId 才能识别直播到点播的换源。
      if (this.roomId != null && !isLive) {
        onlyPlayAudio.value = false;
        _autoAudioState = AutoAudioOnlyState.idle;
        _audioReopened = false;
      } else if (_autoAudioState == AutoAudioOnlyState.autoAudioOnly) {
        _audioReopened = true;
      }
      this.isLive = isLive;
      _videoType = videoType ?? VideoType.ugc;
      this.width = width;
      this.height = height;
      this.dataSource = dataSource;
      _hasDataSource = true;
      _videoBitrate = videoBitrate;
      if (dataSource is NetworkSource) {
        _prewarmMediaHosts(dataSource);
        // E2 媒体层多连接代理：只在用户开启时才起本机代理（默认关；起不来就直连）
        if (!_skipMediaHeader && Pref.mediaProxyConns > 1) {
          MediaProxy.ensureStarted().ignore();
        }
      }
      // 初始化视频倍速
      // _playbackSpeed.value = speed;
      // 初始化数据加载状态
      dataStatus.value = DataStatus.loading;
      // 轮询 mpv 的缓冲填充进度，供加载指示器的百分比使用
      if (!_skipMediaHeader) {
        _startCacheFillPolling();
      }
      isReloading.value = false;
      // 初始化全屏方向
      _isVertical = isVertical ?? false;
      _aid = aid;
      _bvid = bvid;
      this.cid = cid;
      this.roomId = roomId;
      _epid = epid;
      _seasonId = seasonId;
      _pgcType = pgcType;

      if (showSeekPreview) {
        _clearPreview();
      }
      hideDesktopProgressPreview();
      cancelLongPressTimer();
      if (_videoPlayerController != null &&
          _videoPlayerController!.state.playing) {
        await pause(notify: false);
      }

      if (_playerCount == 0) {
        if (kDebugMode) {
          debugPrint(
            '[PlPlayer] setDataSource aborted: _playerCount == 0 before init',
          );
        }
        return;
      }
      if (suspendedForAudio || suspendGen != _audioSuspendGen) {
        return;
      }
      // 配置Player 音轨、字幕等等
      await _createVideoController(dataSource, seekTo, volume);

      if (_playerCount == 0) {
        if (kDebugMode) {
          debugPrint(
            '[PlPlayer] setDataSource aborted: _playerCount == 0 after createVideoController',
          );
        }
        _removeListeners();
        _videoPlayerController?.dispose();
        _videoPlayerController = null;
        _videoController = null;
        return;
      }
      if (suspendedForAudio || suspendGen != _audioSuspendGen) {
        if (_videoPlayerController case final p?) {
          try {
            p.setProperty('pause', 'yes');
          } catch (_) {}
          unawaited(p.stop().catchError((_) {}));
        }
        playerStatus.value = PlayerStatus.paused;
        return;
      }

      updateDuration(duration ?? _videoPlayerController!.state.duration);
      position.value = buffered.value = seekTo?.inSeconds ?? 0;

      dataStatus.value = .loaded;
      if (_canUseSeekPreview) {
        unawaited(ensureVideoShot());
      }

      if (autoFullScreenFlag && autoEnterFullScreen) {
        triggerFullScreen(status: true);
      }

      if (suspendedForAudio || suspendGen != _audioSuspendGen) {
        return;
      }
      await _initializePlayer(autoplay);
      onInit?.call();
    } catch (err, stackTrace) {
      if (suspendedForAudio || suspendGen != _audioSuspendGen) {
        return;
      }
      if (kDebugMode) {
        debugPrint(stackTrace.toString());
        debugPrint('plPlayer err:  $err');
      }
      // 起播失败先别急着报错：官方播放器这时会直接换下一条线路重试。
      // _switchToNextLine 自带可用性预检（只切到真的能拿到 200/206 的那条），
      // 且候选地址数量有限，所以是有界重试、不会无限循环；一条都探不通就落到
      // 下面的 error 分支，由指示器显示「加载失败，点击重试」。
      if (Pref.autoPlayAdjust &&
          await _switchToNextLine(
            toast: uiTx('当前线路不可用，已切换到备用线路'),
            requireProbe: true,
          )) {
        dataStatus.value = DataStatus.loaded;
        onInit?.call();
        _processing = false;
        return;
      }
      dataStatus.value = DataStatus.error;
    } finally {
      _processing = false;
      await _updatePlaybackResume();
    }
  }

  String? shadersDirPath;
  Future<String> get copyShadersToExternalDirectory async {
    if (shadersDirPath != null) {
      return shadersDirPath!;
    }

    return shadersDirPath = await AssetUtils.getOrCopy(
      'assets/shaders',
      Assets.mpvAnime4KShaders.followedBy(Assets.mpvAnime4KShadersLite),
      path.join(appSupportDirPath, 'anime_shaders'),
    );
  }

  late final isAnim = _pgcType == 1 || _pgcType == 4;
  late final Rx<SuperResolutionType> superResolutionType =
      (isAnim ? Pref.superResolutionType : SuperResolutionType.disable).obs;
  Future<void> setShader([SuperResolutionType? type, NativePlayer? pp]) async {
    if (type == null) {
      type = superResolutionType.value;
    } else {
      superResolutionType.value = type;
      if (isAnim && !tempPlayerConf) {
        setting.put(SettingBoxKey.superResolutionType, type.index);
      }
    }
    pp ??= _videoPlayerController!;
    switch (type) {
      case SuperResolutionType.disable:
        return pp.command(const ['change-list', 'glsl-shaders', 'clr', '']);
      case SuperResolutionType.efficiency:
        return pp.command([
          'change-list',
          'glsl-shaders',
          'set',
          PathUtils.buildShadersAbsolutePath(
            await copyShadersToExternalDirectory,
            Assets.mpvAnime4KShadersLite,
          ),
        ]);
      case SuperResolutionType.quality:
        return pp.command([
          'change-list',
          'glsl-shaders',
          'set',
          PathUtils.buildShadersAbsolutePath(
            await copyShadersToExternalDirectory,
            Assets.mpvAnime4KShaders,
          ),
        ]);
    }
  }

  Future<Player> _initPlayer() async {
    assert(_videoPlayerController == null);
    if (PlatformUtils.isMobile && Pref.enableAppVolume) {
      // 移动平台应用内音量模式：初始化系统音量
      systemVolume.value = (await FlutterVolumeController.getVolume()) ?? 1.0;
      // 从持久化存储读取应用内音量
      volume.value = Pref.appVolume.clamp(0.0, maxVolume).toDouble();
      volumeBoostUnlocked = Pref.enableVolumeBoost && volume.value > 1.0;
    }
    final initialVolume = PlatformUtils.isMobile
        ? (Pref.enableAppVolume ? volume.value : Pref.playerVolume / 100)
        : volume.value;
    final opt = {
      'video-sync': Pref.videoSync,
      if (Platform.isAndroid) 'ao': Pref.audioOutput,
      'volume': (initialVolume <= 1.0 ? initialVolume * 100 : 100.0).toString(),
      'volume-max': kMaxVolume.toString(),
    };
    final autosync = Pref.autosync;
    if (autosync != '0') {
      opt['autosync'] = autosync;
    }

    final player = await Player.create(
      configuration: PlayerConfiguration(
        logLevel: kDebugMode ? .warn : .error,
        options: opt,
      ),
    );
    if (initialVolume > 1.0) {
      await setVolumeCapped(player, initialVolume);
    }

    assert(_videoController == null);

    // 这里**不要**再传 androidAttachSurfaceAfterVideoParameters: false。
    //
    // media_kit 的 AndroidVideoController 对该参数的默认值是
    // `configuration.androidAttachSurfaceAfterVideoParameters ?? vo == 'gpu'`，
    // 本项目没有自定义 vo（走默认的 vo=gpu），所以默认就是 true —— 也就是
    // 「等解码器报出 videoParams、先 SurfaceTexture.setDefaultBufferSize(w,h)
    // 与 --android-surface-size 之后，再挂 --wid / --vo」。
    //
    // 传 false 会走它 `onLoadHooks` 里的早 attach 分支，而那一段的原注释写得很
    // 明确（media_kit issue #339）：
    //   "By default, android.view.Surface has a size of 1x1. If we assign --wid
    //    here, libmpv will internally start rendering & the first frame will be
    //    drawn as a solid color."
    // 即首帧被画成一块纯色（黑屏），要等 videoParams 事件到达、surface 被改成
    // 真实尺寸后才重新出画 —— 表现就是「刚进视频卡住不动 + 黑屏，过一会儿才
    // 正常播」，且这次重建落在首帧之前就看不见、落在之后就变成一段黑屏，
    // 所以「不是所有视频都这样」。
    //
    // 另外 mpv 侧 `vo` / `wid` 带 UPDATE_VO 标志，改动它们会走
    //   uninit_video_out() → reinit_video_chain() → queue_seek(0)
    // 也就是整个视频输出链销毁重建外加一次主动 seek；早 attach 相当于白多做
    // 一轮。（同值重复赋值不会触发：m_config 用 m_option_equal 比对，值没变就
    // 不回调，所以 media_kit 那个 videoParams 监听器本身是幂等安全的。）
    //
    // 该行自 9744ec88a（2023-10-21，提交信息是 "mod: CDN优化 issues #70"）起
    // 就是 false，看不出与 CDN 有关联，判定为顺手留下的实验值，恢复默认。
    _videoController = await VideoController.create(
      player,
      configuration: VideoControllerConfiguration(
        enableHardwareAcceleration: hwdec != null,
        hwdec: hwdec,
      ),
    );

    // 默认（Web 令牌）的指纹，随每次 open 按数据源再校正一次，见 _applyMediaHeader
    _applyMediaHeader(player, null);

    _startListeners(player);

    return player;
  }

  /// 媒体请求指纹必须与直链令牌的签发方一致，否则 CDN 直接 403（实测）：
  ///
  /// * Web 令牌（`/x/player/wbi/playurl`）：要 `Referer: https://www.bilibili.com`；
  ///   且 `upos-*-mirror*ov` 这类海外主机只接受 Safari/macOS 的 UA（Chrome/APP
  ///   UA 都 403）。
  /// * APP 令牌（gRPC `PlayView`）：要**不带** Referer（带非空 Referer 必 403），
  ///   UA 不限。所以这里用官方 APP 的 UA，并把 referrer 置空（等于 mpv 的默认
  ///   「不发送 Referer」）。
  static void _applyMediaHeader(Player player, DataSource? dataSource) {
    if (dataSource case NetworkSource(appSource: true)) {
      player.setMediaHeader(userAgent: Constants.userAgent, referer: '');
    } else {
      player.setMediaHeader(
        userAgent: BrowserUa.pc,
        referer: HttpString.baseUrl,
      );
    }
  }

  /// lavf（ffmpeg 的 http 协议）侧的媒体流参数。
  ///
  /// * `reconnect*`：断流自动重连，海外抖动必备。
  /// * `reconnect_delay_max=2`：重连等待上限压到 2 秒。原来是 10 秒——一旦断流
  ///   就干等最多 10 秒，表现就是「卡一下被进度条追上」，和官方几乎无感的差距来源。
  /// * `multiple_requests=1`：允许在**同一条**连接上发多次 Range 请求，
  ///   换线/重开时不必重新握手（此前只开单次请求，重连等于重来一遍）。
  static const String _lavfReconnect =
      'reconnect=1,reconnect_streamed=1,reconnect_delay_max=2,'
      'multiple_requests=1';

  /// 已经做过 DNS 预热的媒体域名（同一域名只解析一次）。
  static final Set<String> _warmedHosts = <String>{};

  /// 媒体域名 DNS 预热。
  ///
  /// 视频与音频直链常落在不同域名（甚至不同 CDN），提前把两个域名的解析做掉，
  /// mpv 建连时就不用再等一次 DNS 往返——海外这一步往往几十到上百毫秒。
  /// 只做解析、不发请求，既不与取流抢带宽，也不影响直链签名。
  static void _prewarmMediaHosts(NetworkSource src) {
    final urls = <String?>[
      src.videoSource,
      src.audioSource,
      ...src.videoUrls,
      ...src.audioUrls,
    ];
    for (final url in urls) {
      if (url == null || url.isEmpty) {
        continue;
      }
      final host = Uri.tryParse(url)?.host;
      if (host == null || host.isEmpty || !_warmedHosts.add(host)) {
        continue;
      }
      unawaited(() async {
        try {
          await InternetAddress.lookup(host);
        } catch (_) {}
      }());
    }
  }

  /// 前向缓冲：按当前视频轨码率自适应，所以每次打开媒体都要重算 —— 不能再
  /// 缓存（`late final`），否则同一个播放器实例换到 4K 视频时还在用 360P 的
  /// 缓冲大小。
  Map<String, String> get buffer =>
      Pref.initBuffer(_playbackSpeed.value, _videoBitrate);
  late final liveBuffer = Pref.initLiveBuffer();

  // 配置播放器
  Future<void> _createVideoController(
    DataSource dataSource,
    Duration? seekTo,
    Volume? volume,
  ) async {
    isBuffering.value = false;
    _heartDuration = 0;
    position.value = seekTo?.inSeconds ?? 0;
    buffered.value = 0;
    danmakuController?.clear();

    var player = _videoPlayerController;

    if (player == null) {
      player = await _initPlayer();
      if (_playerCount == 0) {
        _removeListeners();
        player.dispose();
        player = null;
        _videoController = null;
        return;
      }
      _videoPlayerController = player;
      if (isAnim && superResolutionType.value != .disable) {
        await setShader();
      }
    }

    final Map<String, String> extras = {
      if (dataSource is FileSource)
        'cache': 'no'
      else if (isLive)
        ...liveBuffer
      else
        ...buffer,
      // 直播返回的流可能仍包含视频轨，按当前音频模式选择文件级视频轨。
      'vid': onlyPlayAudio.value ? 'no' : 'auto',
    };

    if (dataSource case NetworkSource(:final videoUrls) when videoUrls.length > 1) {
      _lineIndex = videoUrls.indexOf(dataSource.videoSource);
      if (_lineIndex < 0) {
        _lineIndex = 0;
      }
    } else {
      _lineIndex = 0;
    }
    if (!_skipMediaHeader) {
      _startStallWatchdog();
    }

    // E2 媒体层多连接代理：视频轨与音频轨都过代理（DASH 双轨分别包），
    // 关闭或代理不可用时 MediaProxy.wrap 原样返回；按 scope='video' 隔离避免
    // 与听视频页同路径流互相强杀。
    final noReferer = dataSource is NetworkSource && dataSource.appSource;
    String video = _skipMediaHeader
        ? dataSource.videoSource
        : MediaProxy.wrap(
            dataSource.videoSource,
            scope: 'video',
            noReferer: noReferer,
          );
    if (dataSource.audioSource case final audio? when (audio.isNotEmpty)) {
      video = dashEdl(
        video,
        _skipMediaHeader
            ? audio
            : MediaProxy.wrap(
                audio,
                scope: 'video',
                noReferer: noReferer,
              ),
        fileSource: isFileSource,
      );
      audioFilterExtras(volume, map: extras);
    }

    // stream-lavf-o 含多个逗号分隔项，不能放进 Media.extras（media_kit 会按逗号拆分
    // 导致 libmpv 解析选项报错），改在 open 前通过 setProperty 下发。
    if (dataSource is NetworkSource) {
      final lavfOpt = !isLive &&
              VideoUtils.needsAkamaiBoundedRange(
                dataSource.videoSource,
                dataSource.audioSource,
                onlyAudio: onlyPlayAudio.value,
              )
          ? '$_lavfReconnect,request_size=4194304'
          : _lavfReconnect;
      try {
        player
          ..setProperty('stream-lavf-o', lavfOpt)
          // keep-alive：同一域名复用 TCP/TLS 连接，重开/换线不再重新握手
          ..setProperty('http-persistent', 'yes');
      } catch (_) {}
    } else {
      try {
        player.setProperty('stream-lavf-o', '');
      } catch (_) {}
    }

    // 直播/本地文件沿用原指纹，只有点播的 APP 同源直链需要换（见 _applyMediaHeader）
    if (!_skipMediaHeader) {
      _applyMediaHeader(player, dataSource);
    }

    assert(!isLive || seekTo == null);
    await player.open(
      Media(
        video,
        start: _playbackResume?.pendingTarget ?? seekTo,
        extras: extras.isEmpty ? null : extras,
      ),
      play: false,
    );
    applyVideoPictureParameters(player);
  }

  /// 看门狗轮询间隔
  static const int _stallTickSec = 2;

  /// 连续饿死多少秒才动手恢复：2~5 秒的短抖动交给缓冲自己缓过来（旧版本"卡一下
  /// 就好了"的正常表现），重开只会把它放大成一次真正的卡顿。
  static const int _recoverAfterSec = 12;

  /// 吞吐自检窗口：窗口内「内容推进秒数 / 实际经过秒数」低于 [_effBadRatio] 即判
  /// 这条线带不动（带宽 < 码率）。连续 [_effBadWindowsLimit] 个窗口不行才动手。
  /// "播 1~2 秒、卡好几秒"这种断续抖动只能靠吞吐比识别——连续饿死计数每播 2 秒
  /// 就被清零，永远攒不满。
  /// 向官方口径靠拢时收紧过：窗口 15s→10s（更快拿到判断依据），
  /// 硬停摆等待 20s→12s。但**保留「连续两个坏窗口」**这个判据不变 ——
  /// 改成单窗口会让开播时的正常缓冲（首帧慢几秒）被算进比值而误判降码率。
  static const int _effWindowSec = 10;
  static const int _effBadWindowsLimit = 2;
  static const double _effBadRatio = 0.6;
  static const double _effGoodRatio = 0.9;

  /// 两次自动动作之间的单次冷却，以及窗口内总次数上限。动作是"换线 / 降一档画质"
  /// 这种分级手段（而不是无脑重开），所以间距可以比纯重开短；梯子用尽后会置
  /// [_escalationExhausted] 彻底停下，不会无限循环。
  /// 冷却 60s→25s、窗口内上限 4→8：官方卡顿时切换得比这快得多，而我们此前
  /// 60 秒才允许动一次，用户早就手动退出了。上限仍在，且梯子用尽后会置
  /// [_escalationExhausted] 彻底停手，不会无限重开。
  /// 「画面冻住但音频照走」持续多久才动手（秒）。给足 10 秒：个别拍子采不到
  /// 新帧是正常的，不宜立刻动作；而真死掉时用户等 10 秒就会看到自愈。
  static const int _frozenVideoAfterSec = 10;

  /// 「音频在走、视频不出画」持续多久就把加载指示器重新顶上来（秒）。比
  /// [_frozenVideoAfterSec] 早，先给用户一个看得见的状态，再等自愈动作。
  static const int _frozenVideoWarnSec = 6;

  /// 本视频内已做过几次「无损重开」（同线路、同画质、回到当前位置）。
  int _losslessVideoReopens = 0;

  /// 稳定多久才尝试把画质升回去（秒）。太短会在「降→升→又卡→再降」之间来回抖，
  /// 所以给足 2 分钟：能撑住 2 分钟才认为网速是真的恢复了。
  static const int _restoreAfterSec = 120;

  static const int _recoverCooldownSec = 25;
  static const int _recoverWindowSec = 600;

  /// 首次加载超时阶梯：首次等待 [_initialLoadTimeoutSec]，之后每级再等
  /// [_initialLoadRetrySec]。三级都失败即切成可点的错误态（不再无限重开）。
  /// 首次给 14 秒是刻意留宽容度：海外弱网的首帧本来就可能慢，太急会误伤。
  static const int _initialLoadTimeoutSec = 14;
  static const int _initialLoadRetrySec = 16;
  static const int _initialLoadStageMax = 3;

  /// 窗口内自动动作次数上限。降档改成**逐级**之后需要的动作变多
  /// （4K→720P 是 4 级台阶，前面还可能先换几次线），8 次会在降到目标前就被
  /// 卡住，所以放宽到 14；梯子用尽仍会置 [_escalationExhausted] 彻底停手。
  static const int _recoverWindowMax = 14;

  /// **连续降档**之间的冷却（秒），比通用冷却 25s 短得多。
  ///
  /// 用户要求「一层一层往下降」，而通用冷却会让 4K→720P 的四级台阶拖两分钟，
  /// 那比一次性跳下去还难受。上一动作是降档时改用这个更短的间隔。
  static const int _downgradeStepCooldownSec = 10;

  /// 稳定计时（秒）：只有持续不卡才累加，一卡就清零。
  int _restoreTicks = 0;

  /// 是否处于「降过码率、正等网速恢复后升回去」的状态。
  /// 没降过就不该去升，避免把用户手动选的档位也擅自改动。
  bool _restorePending = false;

  /// 上一次自动动作是不是「降档」。决定下一次动作用长冷却还是短冷却。
  bool _lastActionWasDowngrade = false;

  /// 上一次采样到的播放位置（**整秒**，因为 [position] 是 `RxInt` 而非 Duration），
  /// 用于判断「位置是否仍在推进」（即音频是否还活着）。
  int _livenessPos = 0;

  /// 连续检测到「位置在走、但不出画」的拍数。
  int _frozenVideoTicks = 0;

  /// 本视频内已弹出过几次「是否降画质」询问。上限 2 次 —— 用户拒绝了就别反复
  /// 骚扰；接受后清零（说明愿意配合）。换视频时重置。
  int _lowerPromptCount = 0;
  static const int _lowerPromptMax = 2;

  /// 已确认「不可用」的候选线路下标。
  ///
  /// 两种来源：探测没通过（探不通）、以及**切过去之后确实不出画**（视频轨死掉，
  /// 表现就是切完直接黑屏）。换线时跳过它们，避免在同一条坏线上来回打转 ——
  /// 这正是「切到备用线路然后直接黑屏」这个现象的护栏。
  /// 全部候选都在黑名单里时清空重来（网络可能只是临时抽风）。
  final Set<int> _badLineIndexes = <int>{};

  String? get _currentVideoUrl {
    final src = dataSource;
    if (src is! NetworkSource) {
      return null;
    }
    final urls = src.videoUrls;
    if (urls.isEmpty) {
      return null;
    }
    final idx = _lineIndex;
    if (idx < 0 || idx >= urls.length) {
      return null;
    }
    return urls[idx];
  }

  static bool _isStreamTruncated(String event) {
    if (event.contains('Stream ends prematurely') ||
        event.contains('Error reading HTTP response')) {
      return true;
    }
    const marker = ', size ';
    if (event.startsWith('Seek failed (to ') && event.contains(marker)) {
      final tail = event.substring(event.lastIndexOf(marker) + marker.length);
      final cut = tail.indexOf(')');
      final size = int.tryParse(cut < 0 ? tail.trim() : tail.substring(0, cut));
      return size != null && size > 0 && size < 4096;
    }
    return false;
  }

  void _startStallWatchdog() {
    _stallTimer?.cancel();
    _stallTicks = 0;
    _healthyTicks = 0;
    _startedPlaying = false;
    _effWindowStartMs = 0;
    _effBadWindows = 0;
    _lastEffRatio = 1.0;
    _switchesSinceQuality = 0;
    _escalationExhausted = false;
    _restoreTicks = 0;
    _restorePending = false;
    _lastActionWasDowngrade = false;
    _frozenVideoTicks = 0;
    _losslessVideoReopens = 0;
    _frozenAudioTicks = 0;
    _losslessAudioReopens = 0;
    _lastAudioCheckPos = 0;
    videoStalled.value = false;
    // 换视频就换了候选列表，下标不再对应：黑名单必须清空
    _badLineIndexes.clear();
    VideoUtils.clearBadHosts();
    _lowerPromptCount = 0;
    _livenessPos = position.value;
    _startPos = position.value; // 开播前先记下起始位置
    _initialLoadTicks = 0;
    _initialLoadStage = 0;
    _stallTimer = Timer.periodic(
      const Duration(seconds: _stallTickSec),
      (_) => _checkPlaybackStall(),
    );
  }

  /// 是否到了可以动手恢复的时机（单次冷却 + 窗口上限）
  bool _canRecoverNow() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_recoverWindowStartMs == 0 ||
        now - _recoverWindowStartMs > _recoverWindowSec * 1000) {
      _recoverWindowStartMs = now;
      _recoveriesInWindow = 0;
    }
    if (_recoveriesInWindow >= _recoverWindowMax) {
      return false;
    }
    // 上一动作是降档 → 走更短的冷却，让逐级降能较快走完，不至于拖成好几分钟
    final cooldownSec = _lastActionWasDowngrade
        ? _downgradeStepCooldownSec
        : _recoverCooldownSec;
    return now - _lastRecoveryMs >= cooldownSec * 1000;
  }

  void _checkPlaybackStall() {
    if (_isAudioBlocked) {
      return;
    }
    // ⓪ 首次加载超时自愈：必须放在最前面。
    //
    // 下面的饿死判据要「位置推进过」才启用（[_startedPlaying]），而这里要治的
    // 恰恰是「位置从来没有推进」——黑屏 + 0% 一直挂着那种。两个开关都关掉的
    // 分支也会提前 return，所以这条检查必须在分支之前，且**不受那两个开关约束**：
    // 「永远加载不出来」是故障自愈，不是替用户决定画质或线路偏好。
    _checkInitialLoadHang();
    // 两件事分开控制，且**都默认关闭**（改画质/换线路都由用户自己决定）：
    //  * 「带宽不足时自动降画质」——"播 1~2 秒卡 3~4 秒"（吞吐 < 码率）的真正解法；
    //  * 「卡顿时自动换线」（实验）——历史上"视频轨死掉 + 重载黑屏"就是盲目换线
    //    换到一条被 403 的地址，所以单独放一个开关，且与降画质互不影响。
    // 两项都在 我的 → 设置 → 播放器设置。
    if (!Pref.autoLowerQuality && !Pref.autoPlayAdjust) {
      _stallTicks = 0;
      _healthyTicks = 0;
      _effWindowStartMs = 0;
      _effBadWindows = 0;
      // 两个自动动作都关掉了，但「音频在走、视频不出画」的**检测**以及随后的
      // **无损重开**既不降画质也不换线路，属于故障自愈、不是替用户做决定，所以
      // 不受这两个开关约束，单独保留。
      if (!isLive &&
          !onlyPlayAudio.value &&
          !isSeeking.value &&
          dataSource is NetworkSource &&
          _videoPlayerController != null &&
          !_switchingLine) {
        _checkVideoTrackFrozen();
        _checkAudioTrackLost();
      }
      return;
    }
    final player = _videoPlayerController;
    if (player == null || _switchingLine) {
      _effWindowStartMs = 0; // 自动动作进行中：不计吞吐，重启窗口
      return;
    }
    if (isLive ||
        onlyPlayAudio.value ||
        isSeeking.value ||
        dataSource is! NetworkSource) {
      _stallTicks = 0;
      _healthyTicks = 0;
      _effWindowStartMs = 0; // 直播/拖动期间不计吞吐，避免被算成"线路慢"
      return;
    }
    // mpv 的 cache-pause 在缓存被抽干时会把 `pause` 置真，media_kit 的 `playing`
    // 直接由 `pause` 推导 → 此刻 playing=false，而 `buffering`（paused-for-cache）
    // 同时为真。**这正是要测的"播 2 秒卡 4 秒"，绝不能因此重置窗口**：一重置，
    // 每个 15 秒窗口都会被切碎，吞吐比永远算不出来，自动降画质永远不触发
    // （v0.2.12 起那套自愈一直不生效，根因就在这里）。
    // 判据只认 mpv 的 paused-for-cache（media_kit 把它喂给 `isBuffering`）：用户
    // 主动暂停不会置这一位，所以不会把"暂停"误当成"线路慢"。反过来若用户关掉了
    // cache-pause，饿死时 playing 仍为 true，上面的分支也不会拦。
    if (!playerStatus.value.isPlaying && !isBuffering.value) {
      _stallTicks = 0;
      _healthyTicks = 0;
      _effWindowStartMs = 0;
      return;
    }
    // 只有位置真正推进过（即确实开始播了）才启用判定：开播时的首次缓冲不是饿死，
    // 否则一进视频就会被误判成停摆、白白重开一次。
    if (!_startedPlaying && position.value > _startPos) {
      _startedPlaying = true;
    }
    if (!_startedPlaying) {
      return;
    }
    // 临近视频结尾（最后 3 秒内）不再触发换线/重取地址等卡顿恢复，避免收尾阶段被误判饿死而重连。
    if (duration.value > 0 && duration.value - position.value <= 3) {
      _stallTicks = 0;
      _effWindowStartMs = 0;
      return;
    }
    // ①「这条线带得动吗」：断续抖动（播 1~2 秒卡好几秒）只能靠吞吐比识别
    _checkLineThroughput();
    // ①b 视频轨「假活」。**必须单独一条判据**：下面那条 starving 判据结构上
    // 覆盖不到它 —— 音频还在走时 paused-for-cache 为假、前向缓冲也正常，
    // 于是「画面冻住、声音照走、完全没有提示」会一直持续下去。
    if (_checkVideoTrackFrozen()) {
      return; // 已触发恢复
    }
    // ② 连续饿死判据：mpv 报缓冲中，或前向缓冲已被抽干。position 不作判据——音频还在走时
    // position 照常推进，那恰恰是"画面停住、音频继续"的形态。
    final starving = isBuffering.value || buffered.value <= 0;
    if (!starving) {
      _stallTicks = 0;
      // 稳定时长累计 → 够久就把画质升回去（只对「降过码率」的情况做，
      // 不会去动用户手动选的档位）。升完清除挂起状态；若因此又卡，
      // 卡顿阶梯会重新降档并再次挂起，形成有节制的双向调节。
      if (_restorePending) {
        if (++_restoreTicks * _stallTickSec >= _restoreAfterSec) {
          _restoreTicks = 0;
          _restorePending = false;
          final restore = onNeedRestoreQuality;
          if (restore != null) {
            unawaited(restore());
          }
        }
      }
      if (++_healthyTicks >= 30) {
        _healthyTicks = 0;
        _recoveriesInWindow = 0; // 已稳定 60 秒：之后的新问题可以重新处理
      }
      return;
    }
    _healthyTicks = 0;
    _restoreTicks = 0; // 一卡就清零：必须「连续稳定」才算网速恢复
    _stallTicks++;
    if (_stallTicks * _stallTickSec < _recoverAfterSec) {
      return; // 前 20 秒只等不重开
    }
    if (!_canRecoverNow()) {
      return;
    }
    unawaited(_recoverPlaybackStall(_lastEffRatio));
  }

  /// 最近一个吞吐窗口测得的「内容推进 ÷ 实际经过」，1.0 = 完全跟得上。
  /// 硬饿死分支没有自己的窗口数据，就用这个最近值来算目标档位。
  double _lastEffRatio = 1.0;

  /// 「一直没有开播」的看门狗：黑屏 + 0% 时按三级阶梯自愈。
  ///
  /// 只统计「确实在等数据」的拍子：数据源必须是网络流、不是直播/纯音频、
  /// 没有在拖进度、用户没有主动暂停、当前不在其它自动动作里。判定用的是
  /// [_startedPlaying]（位置从未推进），一旦出画就永久退出这条路径。
  void _checkInitialLoadHang() {
    if (_startedPlaying ||
        _initialLoadStage >= _initialLoadStageMax ||
        _switchingLine ||
        _userPaused ||
        isLive ||
        onlyPlayAudio.value ||
        isSeeking.value ||
        dataSource is! NetworkSource ||
        _videoPlayerController == null) {
      _initialLoadTicks = 0;
      return;
    }
    // 仍在加载：mpv 报缓冲中，或数据层还在 loading。两者都不成立说明
    // 播放器处于别的不明状态，交给下方原有逻辑。
    if (!isBuffering.value && dataStatus.value != DataStatus.loading) {
      _initialLoadTicks = 0;
      return;
    }
    _initialLoadTicks++;
    final needSec = _initialLoadStage == 0
        ? _initialLoadTimeoutSec
        : _initialLoadRetrySec;
    if (_initialLoadTicks * _stallTickSec < needSec) {
      return;
    }
    _initialLoadTicks = 0;
    _initialLoadStage++;
    unawaited(_recoverInitialLoadHang());
  }

  /// 首载超时的三级恢复：换线（须探测通过）→ 重取播放地址 → 切成可点重试的错误态。
  Future<void> _recoverInitialLoadHang() async {
    if (_isAudioBlocked || _switchingLine) {
      return;
    }
    _switchingLine = true;
    try {
      if (_initialLoadStage == 1) {
        // 换一条**探得通**的候选：首载失败时盲目切到另一条死线等于继续黑屏。
        if (await _switchToNextLine(
          toast: uiTx('加载超时，已切换到备用线路'),
          requireProbe: true,
        )) {
          return;
        }
        // 候选全不可用：直接进入下一级（重取地址），不必再等一个周期
        _initialLoadStage = 2;
      }
      if (_initialLoadStage == 2) {
        SmartDialog.showToast(uiTx('加载超时，正在重新获取播放地址'));
        await onNeedsPlayerInit?.call();
        return;
      }
      // 三级阶梯用尽：明确切成错误态。指示器会显示「加载失败，点击重试」，
      // 用户至少有一个可点的出口，而不是对着 0% 无限干等。
      dataStatus.value = DataStatus.error;
    } catch (_) {
      // 自愈动作失败不向外抛（本方法由 unawaited 调用）
    } finally {
      // 留出重新建连/缓冲的窗口，期间不再判定，避免连环重开
      await Future.delayed(const Duration(seconds: 8));
      _switchingLine = false;
      _initialLoadTicks = 0;
    }
  }

  /// 视频轨「假活」检测：位置在推进（音频正常）但不再输出新画面。
  ///
  /// 返回 true 表示已触发恢复。
  ///
  /// **与「缓冲饿死」是不同的故障**：音频分片和视频分片是两条独立的请求，
  /// 视频那条被拒（403 / 分片损坏）时音频完全不受影响 —— 于是
  /// `paused-for-cache` 为假、`buffered` 正常、`position` 照常前进，
  /// 上面那条 starving 判据一个都不成立，看门狗永远不动作。用户看到的就是
  /// 「画面卡死、声音照走、进度条还能拖、全程没有任何提示」。
  ///
  /// 判据用 mpv 的 `estimated-vf-fps`（**实测输出帧率**，真在出画时约等于
  /// container-fps，画面冻住时为 0）。拿不到这个属性时不做判定，宁可漏报也
  /// 不误报 —— 误报会去换线/降码率，代价比漏报大。
  /// 音频轨丢失检测：视频在播但音频静默 → 无损重开。
  ///
  /// DASH EDL 把视频/音频合成一条源，音频分片单独失败时 video 照走、声音消失。
  /// 用 mpv 的 `audio-params` 判断音频是否还在输出：空 = 音频轨没了。
  /// 连续 [_frozenVideoAfterSec] 秒（复用视频冻结阈值）判丢失，先无损重开一次。
  int _frozenAudioTicks = 0;
  int _losslessAudioReopens = 0;
  int _lastAudioCheckPos = 0;

  bool _checkAudioTrackLost() {
    if (onlyPlayAudio.value || isSeeking.value || isLive) {
      _frozenAudioTicks = 0;
      return false;
    }
    final pos = position.value;
    if (pos <= _lastAudioCheckPos) {
      _frozenAudioTicks = 0;
      _lastAudioCheckPos = pos;
      return false;
    }
    _lastAudioCheckPos = pos;
    String? audioParams;
    try {
      audioParams = _videoPlayerController
          ?.getProperty('audio-params')
          .trim();
    } catch (_) {
      audioParams = null;
    }
    // audio-params 非空 = 音频在正常输出；null = 属性不可用，不判定
    if (audioParams == null || audioParams.isNotEmpty) {
      _frozenAudioTicks = 0;
      return false;
    }
    _frozenAudioTicks++;
    final frozenSec = _frozenAudioTicks * _stallTickSec;
    if (frozenSec < _frozenVideoAfterSec) {
      return false;
    }
    _frozenAudioTicks = 0;
    // 同一条源重开一次：音频分片失败多半是这一次没挂上，重开同一条源就能恢复
    if (_losslessAudioReopens < 1) {
      final reopened = refreshPlayer();
      if (reopened != null) {
        _losslessAudioReopens++;
        if (kDebugMode) {
          debugPrint(
            '[plPlayer] 音频轨丢失：position 在推进但 audio-params 为空，'
            '无损重开一次（线路 $_lineIndex）',
          );
        }
        return true;
      }
    }
    return false;
  }

  bool _checkVideoTrackFrozen() {
    if (onlyPlayAudio.value) {
      _frozenVideoTicks = 0;
      videoStalled.value = false;
      return false;
    }
    final pos = position.value;
    // position 是整秒，所以「推进」就是本拍比上拍大。看门狗每 _stallTickSec(2s)
    // 跑一次，正常播放时每拍应 +2 左右。
    final advanced = pos > _livenessPos;
    _livenessPos = pos;
    if (!advanced) {
      // 位置没动：音频也停了，那是缓冲/暂停一类的问题，交给既有判据
      _frozenVideoTicks = 0;
      // 暂停时 position 不推进，此时不该让「画面加载中」一直挂着
      videoStalled.value = false;
      return false;
    }
    double vfps = -1;
    try {
      final raw = _videoPlayerController
          ?.getProperty('estimated-vf-fps')
          .trim();
      if (raw != null && raw.isNotEmpty) {
        vfps = double.tryParse(raw) ?? -1;
      }
    } catch (_) {
      vfps = -1;
    }
    if (vfps < 0) {
      _frozenVideoTicks = 0; // 属性不可用：不判定
      return false;
    }
    if (vfps > 0.5) {
      _frozenVideoTicks = 0; // 在出画，正常
      videoStalled.value = false;
      return false;
    }
    _frozenVideoTicks++;
    final frozenSec = _frozenVideoTicks * _stallTickSec;
    // 先让用户看见状态：指示器在缓冲结束时就已经收起，而「视频轨没出画」它一无所知
    // —— 这段黑屏此前是完全静默的。
    if (frozenSec >= _frozenVideoWarnSec) {
      videoStalled.value = true;
    }
    if (frozenSec < _frozenVideoAfterSec) {
      return false;
    }
    _frozenVideoTicks = 0;
    // 第一次先做**无损重开**：同一条线路、同一档画质、回到当前位置。视频一帧不出
    // 多半是视频输出链这一次没挂上，重开同一条源就能恢复；直接拉黑线路去换线会把
    // 一条好线误判成坏线，坏情况下还会在候选之间反复重开。重开一次仍不出画，才进
    // 下面的换线 / 降档阶梯。
    if (_losslessVideoReopens < 1) {
      final reopened = refreshPlayer();
      if (reopened != null) {
        _losslessVideoReopens++;
        if (kDebugMode) {
          debugPrint(
            '[plPlayer] 视频轨假活：position 在推进但 estimated-vf-fps=$vfps，'
            '先无损重开一次（线路 $_lineIndex）',
          );
        }
        return true;
      }
    }
    // 当前这条线极可能就是罪魁（视频分片被拒、音频分片正常）：先拉黑，
    // 这样接下来的换线不会再切回它 —— 否则会在同一条坏线上反复黑屏。
    _badLineIndexes.add(_lineIndex);
    VideoUtils.markBadHost(_currentVideoUrl);
    if (kDebugMode) {
      debugPrint(
        '[plPlayer] 视频轨假活：position 仍在推进但 estimated-vf-fps=$vfps，'
        '线路 $_lineIndex 记入黑名单，按播放受阻处理',
      );
    }
    if (!_canRecoverNow()) {
      return false;
    }
    // 画面冻住不是带宽问题：同一条源重开一次仍不出画，就换线路 —— 这是唯一解，
    // 所以不受「卡顿时自动换线」开关约束（换线自带可用性预检）。
    _forceLineSwitch = true;
    unawaited(_recoverPlaybackStall(_lastEffRatio));
    return true;
  }

  /// 线路吞吐自检：窗口内「内容推进秒数 / 实际经过秒数」过低 = 这条线的带宽低于
  /// 码率，表现就是"播 1~2 秒、卡好几秒"并循环。连续两个窗口都不行才动手。
  void _checkLineThroughput() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_effWindowStartMs == 0) {
      _effWindowStartMs = now;
      _effWindowStartPos = position.value;
      return;
    }
    final elapsedMs = now - _effWindowStartMs;
    if (elapsedMs < _effWindowSec * 1000) {
      return;
    }
    final played = position.value - _effWindowStartPos;
    _effWindowStartMs = now;
    _effWindowStartPos = position.value;
    if (played < 0) {
      return; // 往回跳了，重新起算
    }
    // 归一到 1 倍速：0.5 倍速时内容天然只推进一半，别把它误判成线路慢
    final speed = playbackSpeed <= 0 ? 1.0 : playbackSpeed;
    final ratio = played / (elapsedMs / 1000.0 * speed);
    _lastEffRatio = ratio;
    if (ratio >= _effGoodRatio) {
      // 线路恢复正常：清空连续计数，允许之后重新尝试换线
      _effBadWindows = 0;
      _switchesSinceQuality = 0;
      return;
    }
    if (ratio >= _effBadRatio) {
      return; // 偏慢但还能看，不折腾
    }
    _effBadWindows++;
    if (_effBadWindows < _effBadWindowsLimit) {
      return;
    }
    _effBadWindows = 0;
    if (!_canRecoverNow()) {
      return;
    }
    // ratio ≈ 实测吞吐 ÷ 当前码率，正是"该降到哪一档"的依据
    unawaited(_recoverPlaybackStall(ratio));
  }

  /// 分级自救：
  /// ① （仅实验开关打开时）换 B 站已下发的下一条线路；
  /// ② 把画质**逐级降一档**（真正解决"带宽 < 码率"；用户要求一层一层降，
  ///    不再一步跳到目标档），连续降档之间用更短的冷却；
  /// ③ 已到最低档时重取一次 playurl，然后彻底停止自动动作。
  ///
  /// [ratio] ≈ 实测吞吐 ÷ 当前码率，用来直接算出目标档位；缺省 1.0（退化成降一档）。
  /// [allowLineSwitchWhenDisabled] 为真时，即使「卡顿时自动换线」开关没开也允许换
  /// 线路。只给「画面冻住但音频照走」这一条路用：那不是带宽问题，换线是唯一解，
  /// 而用户默认设置下这个开关是关的，会出现「画面一直不动、用户只能手动退」。
  /// 这种情况下的换线强制带可用性预检（只切到真能拿到 200/206 的那条），避免
  /// 历史上「盲目换线换到 403 地址 → 视频轨死掉 + 重载黑屏」的老问题。
  Future<void> _recoverPlaybackStall([double ratio = 1.0]) async {
    if (_isAudioBlocked || _escalationExhausted) {
      return;
    }
    // 「画面冻住但音频照走」那条路会先把 _forceLineSwitch 置真再调进来：那不是
    // 带宽问题，换线是唯一解，所以即使「卡顿时自动换线」开关没开也要换。
    final allowLineSwitchWhenDisabled = _forceLineSwitch;
    _forceLineSwitch = false;
    _lastRecoveryMs = DateTime.now().millisecondsSinceEpoch;
    _recoveriesInWindow++;
    _stallTicks = 0;
    _effBadWindows = 0;
    _switchingLine = true;
    try {
      // ① 先换线路（换遍为止）——只在实验开关打开时做
      final src = dataSource;
      final candidates = src is NetworkSource ? src.videoUrls.length : 0;
      // 换**两遍**候选线路之后才考虑降码率：用户明确要求「优先改线路、
      // 多改几条、确定都不行再降画质」。只换一遍时，某条线可能只是临时抽风，
      // 而降到低画质是不可逆的（回复要等稳定 2 分钟）。
      if ((Pref.autoPlayAdjust || allowLineSwitchWhenDisabled) &&
          candidates > 1 &&
          _switchesSinceQuality < (candidates - 1) * 2) {
        if (await _switchToNextLine(
          toast: uiTx('当前线路过慢，已切换到备用线路'),
          requireProbe: allowLineSwitchWhenDisabled,
        )) {
          _switchesSinceQuality++;
          _lastActionWasDowngrade = false;
          return;
        }
      }
      // ② 线路都带不动 → **询问用户**是否降画质，不强制降。
      //
      // 官方网页端的做法就是提示「是否降到 720P 高清」，用户点了才降；我们原来
      // 是直接降，属于替用户做了不可逆的决定（降到低画质后要等稳定 2 分钟才回升）。
      // 改成只提示、由用户决定：不点（或点「暂不」）就保持当前画质。
      _lastActionWasDowngrade = false; // 本次没降档，下次仍走通用冷却
      // 受设置项控制：关掉「询问是否降画质」就完全不打扰用户（纯手动）
      final nextDesc = Pref.autoLowerQuality
          ? describeNextLowerQuality?.call()
          : null;
      if (nextDesc != null && _lowerPromptCount < _lowerPromptMax) {
        _lowerPromptCount++;
        _showLowerQualityPrompt(ratio, nextDesc);
        return;
      }
      // ③ 无可降档位（已是最高可用）/ 询问已达上限 / 无询问能力：
      //    重取一次 playurl（可能拿到另一批地址）后停手
      SmartDialog.showToast(uiTx('视频缓冲中断，正在重新获取播放地址'));
      _lastActionWasDowngrade = false;
      await onNeedsPlayerInit?.call();
      _escalationExhausted = true;
    } catch (_) {
      // 自动恢复失败不向外抛：本方法由 unawaited 调用，抛出会变成未捕获异步异常
    } finally {
      // 给新连接 10 秒预热：这段时间不再判定，避免刚重开就被再次判饿死而连环重开。
      await Future.delayed(const Duration(seconds: 10));
      _switchingLine = false;
      _stallTicks = 0;
      _startedPlaying = true;
      _effWindowStartMs = 0;
    }
  }

  /// 询问用户「是否降到 <下一档>」。
  ///
  /// **不强制降画质**：官方网页端就是提示一句「是否降到 720P 高清」，用户点了才降。
  /// 我们原来直接降，等于替用户做了不可逆的决定（降到低画质后要等稳定 2 分钟
  /// 才会自动升回去）。现在只提示、由用户定：不点或点「暂不」就保持当前画质。
  ///
  /// 两个细节：
  /// * 停留 10 秒后自动消失（等同于「暂不」，即不降画质）；`usePenetrate` 让点击
  ///   穿透，不挡播放器的手势与控件；
  /// * 文案用 `uiTxP` 而不是先拼字符串再 `uiTx` —— 后者会让每个不同的清晰度名
  ///   变成一个新 key，翻译缓存永远命不中；内容再包一层 `Obx`，弹窗只构建一次，
  ///   译文晚到时没有响应式依赖就不会重建（弹幕那个弹窗踩过同样的坑）。
  static const String _lowerQualityPromptTag = 'lower_quality_prompt';

  void _showLowerQualityPrompt(double ratio, String nextDesc) {
    SmartDialog.dismiss(tag: _lowerQualityPromptTag);
    SmartDialog.show(
      tag: _lowerQualityPromptTag,
      usePenetrate: true,
      clickMaskDismiss: false,
      maskColor: Colors.transparent,
      animationTime: Duration.zero,
      alignment: Alignment.bottomCenter,
      builder: (context) => QualityDowngradeBubble(
        nextDesc: nextDesc,
        onAccept: () {
          SmartDialog.dismiss(tag: _lowerQualityPromptTag);
          // 用户同意降档：才真正执行（一次只降一档，见 tryLowerQuality）
          _lowerPromptCount = 0; // 愿意配合，不再限制询问次数
          unawaited(_applyLowerQuality(ratio));
        },
        onDismiss: () {
          SmartDialog.dismiss(tag: _lowerQualityPromptTag);
        },
      ),
    );
  }

  /// 用户点了「降到 xxx」之后真正执行降档，并记下状态供之后自动升回去。
  Future<void> _applyLowerQuality(double ratio) async {
    final lower = onNeedLowerQuality;
    if (lower == null) return;
    if (!await lower(ratio)) return;
    _switchesSinceQuality = 0;
    // 记下「降过码率」：之后稳定够久就尝试升回去
    _restorePending = true;
    _restoreTicks = 0;
    // 下一次自动动作走**短冷却**：逐级降要连续走好几级台阶
    _lastActionWasDowngrade = true;
  }

  /// 换线前的可用性预检：对候选直链发一次 Range 探测，只取 1 字节。
  ///
  /// **请求指纹必须与播放时完全一致**，否则探测结果不代表真实可播性 ——
  /// CDN 会按直链令牌的签发方校验指纹，指纹不对一律 403（见 [_applyMediaHeader]）：
  /// * APP 令牌（gRPC `PlayView`）：官方 APP UA + **不发** Referer；
  /// * Web 令牌（`/x/player/wbi/playurl`）：Safari UA + B 站 Referer。
  ///
  /// 200/206 视为可用；其余（403/404/超时）都当不可用。超时压到 5 秒，
  /// 避免一条死线把换线拖太久。
  Future<bool> _probeLine(String url) async {
    try {
      final res = await _probeClient
          .get<List<int>>(
            url,
            options: Options(
              responseType: ResponseType.bytes,
              followRedirects: true,
              validateStatus: (_) => true,
              headers: {'range': 'bytes=0-0'},
            ),
          )
          .timeout(const Duration(seconds: 5));
      final code = res.statusCode ?? 0;
      return code == 200 || code == 206;
    } catch (_) {
      return false;
    }
  }

  Dio? _probeDio;

  /// 探测专用客户端：headers 在每次请求前按当前 [dataSource] 的类型重建，
  /// 因为同一个播放器可能在 APP 源与 Web 源之间切换。
  Dio get _probeClient {
    final appSource = dataSource is NetworkSource
        ? (dataSource as NetworkSource).appSource
        : false;
    final headers = appSource
        ? {'user-agent': Constants.userAgent}
        : {'user-agent': BrowserUa.pc, 'referer': HttpString.baseUrl};
    _probeDio ??= Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
        followRedirects: true,
      ),
    );
    _probeDio!.options.headers = headers;
    return _probeDio!;
  }

  /// 换到 B 站已下发的另一条已签名线路，从当前位置继续播
  /// [requireProbe] 为真时**必须**有候选探测通过才切（用于「起播失败」那条路径：
  /// 那里盲切可能连环失败）；为假（播放中卡顿）时探测只是「优先挑好的」。
  Future<bool> _switchToNextLine({String? toast, bool requireProbe = false}) async {
    if (_isAudioBlocked) {
      return false;
    }
    final src = dataSource;
    if (src is! NetworkSource) {
      return false;
    }
    final lines = src.videoUrls;
    if (lines.length < 2) {
      return false;
    }
    final player = _videoPlayerController;
    if (player == null) {
      return false;
    }
    // 依次探测候选线路，用**第一条真的能拿到数据**的地址。
    //
    // 为什么必须先探：直链签名与主机绑定，某条候选可能已经失效（或与当前请求
    // 指纹不匹配）而被 403。历史上「盲目换线」换到一条 403 地址，表现是
    // **视频轨死掉 + 重载黑屏** —— 换线本身成了新的故障源。宁可多花一次
    // Range 探测（只取 1 字节），也不要切到一条死的线。
    //
    // 探测失败**不推进 _lineIndex**：这条线这次不通，不代表下次也不通，
    // 保持索引语义简单（永远是"当前正在用的那条"）。
    // 候选全在黑名单里 → 清空重来（网络可能只是临时抽风）
    if (_badLineIndexes.length >= lines.length) {
      _badLineIndexes.clear();
    }
    if (VideoUtils.badHosts.length >= lines.length) {
      VideoUtils.clearBadHosts();
    }
    int? chosen;
    for (var i = 1; i < lines.length; i++) {
      final idx = (_lineIndex + i) % lines.length;
      if (_badLineIndexes.contains(idx)) {
        continue; // 已知不可用：别再切过去（切过去就是黑屏）
      }
      if (VideoUtils.badHosts.contains(VideoUtils.hostOf(lines[idx]))) {
        continue; // 同一台坏主机在别的下标上：换过去等于没换
      }
      if (await _probeLine(lines[idx])) {
        chosen = idx;
        break;
      }
      _badLineIndexes.add(idx); // 探不通也记下来，本轮不再重试
    }
    // 一条都探不通时**仍然按顺序切下一条**（除非调用方要求必须探测通过）。
    //
    // 探测是「优先挑一条好的」，不是「禁止切换」：候选直链本来就是 B 站针对本机
    // 分别签发的，换用其中一条不会让签名失效（真正危险的是改写主机，我们不那么做）。
    // 若把探测当成硬门禁，一次探测误判（超时、Range 被拒）就会让流程直接跳到
    // 「降码率」—— 而用户的明确要求是**先把线路换遍、都不行才降画质**。
    if (chosen == null) {
      if (requireProbe) {
        return false;
      }
      // 兜底：找一个不在黑名单里的候选
      int? fallback;
      for (var i = 1; i < lines.length; i++) {
        final idx = (_lineIndex + i) % lines.length;
        if (!_badLineIndexes.contains(idx) &&
            !VideoUtils.badHosts.contains(VideoUtils.hostOf(lines[idx]))) {
          fallback = idx;
          break;
        }
      }
      if (fallback == null) {
        return false; // 全不可用：交给上层阶梯（降码率 / 重取地址）
      }
      chosen = fallback;
    }
    final next = chosen;
    _lineIndex = next;
    final audio = src.audioSource;
    final newAudio = (src.audioUrls.length > 1 &&
            audio != null &&
            audio.isNotEmpty)
        ? src.audioUrls[next % src.audioUrls.length]
        : audio;
    final at = player.state.position;
    try {
      await player.open(
        Media(
          dashEdl(lines[next], newAudio, fileSource: false),
          start: at,
          extras: buffer.isEmpty ? null : buffer,
        ),
        play: true,
      );
      // 重开等于新建一次播放会话：亮度/对比度/音画延迟等要重新下发，
      // 否则会出现「换了线路但画面参数丢失」的观感问题。
      applyVideoPictureParameters(player);
      SmartDialog.showToast(uiTx(toast ?? '视频缓冲中断，已切换到备用线路'));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void>? refreshPlayer() {
    if (_isAudioBlocked) {
      return null;
    }
    if (dataSource is FileSource) {
      return null;
    }
    if (_videoPlayerController case final ctr? when (ctr.current.isNotEmpty)) {
      var media = ctr.current.last;
      if (!isLive) {
        media = media.copyWith(
          start: _playbackResume?.pendingTarget ?? ctr.state.position,
        );
      }
      // 重开期间画面必然是黑的，得让加载指示器顶上，否则只剩一片黑屏
      isReloading.value = true;
      return ctr
          .open(media, play: true)
          .whenComplete(() => isReloading.value = false);
    }
    return null;
  }

  // 开始播放
  Future<void> _initializePlayer(bool autoplay) async {
    if (_instance == null || _isAudioBlocked) return;
    // 设置倍速
    if (isLive) {
      await setPlaybackSpeed(1.0);
    } else {
      if (_videoPlayerController?.state.rate != _playbackSpeed.value) {
        await setPlaybackSpeed(_playbackSpeed.value);
      }
    }
    _initVideoFit();
    // if (_looping) {
    //   await setLooping(_looping);
    // }

    // 跳转播放
    // if (seekTo != Duration.zero) {
    //   await this.seekTo(seekTo);
    // }

    // 自动播放（進「聽視頻」頁時 suppressAutoplayOnce 抑制本次起播，一次性）
    if (autoplay && !suppressAutoplayOnce) {
      playIfExists();
      // await play(duration: duration);
    }
    suppressAutoplayOnce = false;
  }

  List<StreamSubscription>? _subscriptions;
  final Set<ValueChanged<Duration>> _positionListeners = {};
  final Set<ValueChanged<PlayerStatus>> _statusListeners = {};

  /// 播放事件监听
  void _startListeners(NativePlayer player) {
    assert(_subscriptions == null);
    final stream = player.stream;
    _subscriptions = [
      /// playing
      stream.playing.listen((bool playing) {
        WakelockPlus.toggle(enable: playing);
        if (playing) {
          if (_isAutoEnterPip &&
              _autoAudioState != AutoAudioOnlyState.autoAudioOnly) {
            if (_isCurrVideoPage || _isInInAppPip) {
              enterPip(autoEnter: true);
            } else {
              _disableAutoEnterPip();
            }
          }
          playerStatus.value = .playing;
        } else {
          _disableAutoEnterPip();
          playerStatus.value = .paused;
        }

        videoPlayerServiceHandler?.onStatusChange(
          playerStatus.value,
          isBuffering.value,
          isLive,
        );

        for (final element in _statusListeners) {
          element(playing ? .playing : .paused);
        }

        final seconds = videoPlayerController!.state.position.inSeconds;
        if (seconds != 0) {
          makeHeartBeat(seconds, type: .status);
        }
      }),

      ///completed
      stream.completed.listen((bool completed) {
        if (completed && !isSeeking.value) {
          playerStatus.value = .completed;

          for (final element in _statusListeners) {
            element(.completed);
          }

          makeHeartBeat(-1, type: .completed);
        }
      }),

      /// position
      stream.position.listen((Duration position) {
        final posInSeconds = position.inSeconds;

        unawaited(_updatePlaybackResume());
        // seek 期间不更新 position：progress getter 用 seekPosition 显示，
        // 避免 stream 的 position 与 seekPosition 交替导致进度条屏闪。
        if (!isSeeking.value && posInSeconds != this.position.value) {
          this.position.value = posInSeconds;

          videoPlayerServiceHandler?.onPositionChange(position);

          makeHeartBeat(posInSeconds);
        }

        if (!isSeeking.value) {
          for (final element in _positionListeners) {
            element(position);
          }
        }
      }),
      stream.duration.listen(updateDuration),
      stream.buffer.listen((Duration buffer) {
        buffered.value = buffer.inSeconds;
      }),
      stream.buffering.listen((bool buffering) {
        isBuffering.value = buffering;
        videoPlayerServiceHandler?.onStatusChange(
          playerStatus.value,
          buffering,
          isLive,
        );
      }),
      if (kDebugMode)
        stream.log.listen(((PlayerLog log) {
          if (log.level == 'error' || log.level == 'fatal') {
            Utils.reportError(
              '${log.level}: ${log.prefix}: ${log.text}\n${player.state.playlist}',
              null,
            );
          } else {
            debugPrint(log.toString());
          }
        })),
      stream.error.listen((String event) {
        if (_isAudioBlocked) {
          return;
        }
        if (dataSource is FileSource &&
            event.startsWith("Failed to open file")) {
          return;
        }
        if (isLive) {
          if (event.startsWith('tcp: ffurl_read returned ') ||
              event.startsWith("Failed to open https://") ||
              event.startsWith("Can not open external file https://")) {
            Future.delayed(const Duration(milliseconds: 3000), refreshPlayer);
          }
          return;
        }
        if (event.startsWith("Failed to open https://") ||
            event.startsWith("Can not open external file https://") ||
            //tcp: ffurl_read returned 0xdfb9b0bb
            //tcp: ffurl_read returned 0xffffff99
            event.startsWith('tcp: ffurl_read returned ')) {
          EasyThrottle.throttle(
            'controllerStream.error.listen',
            const Duration(milliseconds: 10000),
            () {
              Future.delayed(const Duration(milliseconds: 3000), () {
                if (_isAudioBlocked) return;
                // if (kDebugMode) {
                //   debugPrint("isBuffering.value: ${isBuffering.value}");
                // }
                // if (kDebugMode) {
                //   debugPrint("_buffered.value: ${_buffered.value}");
                // }
                if (isBuffering.value && buffered.value == 0) {
                  final (message, displayTime) = VideoUtils.openFailureHint();
                  SmartDialog.showToast(
                    message,
                    displayTime: displayTime,
                  );
                  refreshPlayer();
                }
              });
            },
          );
        } else if (_isStreamTruncated(event)) {
          EasyThrottle.throttle(
            'controllerStreamTruncated',
            const Duration(seconds: 10),
            () {
              if (_isAudioBlocked) return;
              VideoUtils.markBadHost(_currentVideoUrl);
              if (_canRecoverNow()) {
                unawaited(_recoverPlaybackStall(_lastEffRatio));
              }
            },
          );
        } else if (event.startsWith('Could not open codec')) {
          SmartDialog.showToast(uiTxP('无法加载解码器, {0}，可能会切换至软解', [event]));
        } else if (!onlyPlayAudio.value) {
          if (event.startsWith("error running") ||
              event.startsWith("Failed to open .") ||
              event.startsWith("Cannot open") ||
              event.startsWith("Can not open")) {
            return;
          }
          if (!kDebugMode) {
            Utils.reportError('$event\n${player.state.playlist}');
          }
          // SmartDialog.showToast(uiTx('视频加载错误, $event'));
        }
      }),
    ];
  }

  /// 移除事件监听
  void _removeListeners() {
    _stallTimer?.cancel();
    _stallTimer = null;
    _subscriptions?.forEach((e) => e.cancel());
    _subscriptions?.clear();
    _subscriptions = null;
  }

  void _cancelSubForSeek() {
    if (_subForSeek != null) {
      _subForSeek!.cancel();
      _subForSeek = null;
    }
  }

  /// 跳转至指定位置
  Future<void> seekTo(
    Duration position, {
    bool isSeek = true,
    bool userInitiated = true,
  }) async {
    if (_playerCount == 0) {
      return;
    }
    if (position < Duration.zero) {
      position = Duration.zero;
    }
    if (userInitiated) {
      if (_processing ||
          _nativePosition == null ||
          _playbackResume?.hasUserTarget == true) {
        (_playbackResume ??= PlaybackResume()).selectByUser(position);
        await _updatePlaybackResume();
        return;
      }
      _playbackResume?.cancel();
    } else if (_processing || _playbackResume?.hasUserTarget == true) {
      return;
    }
    await _seekPlayer(position, isSeek: isSeek);
  }

  Future<void> _seekPlayer(Duration position, {bool isSeek = true}) async {
    _heartDuration = position.inSeconds;
    if (isSeek &&
        !isLive &&
        !Accounts.history.isLogin &&
        !Pref.historyPause &&
        !isFileSource &&
        dataStatus.value == DataStatus.loaded) {
      unawaited(
        LocalHistoryService.updateProgress(
          aid: _aid,
          bvid: _bvid,
          cid: cid,
          epid: _epid,
          seasonId: _seasonId,
          videoType: _videoType,
          progress: position.inSeconds,
        ),
      );
    }

    Future<void> seek() async {
      if (isSeek && !_skipMediaHeader) {
        /// 拖动进度条调节时，不等待第一帧，防止抖动。
        ///
        /// 但这个等待必须有上限：拖动到未缓存位置时，缓冲事件可能长时间不来
        /// （界面就是卡在「99%」或黑屏），原来无超时的 await 会让 seek 永远不
        /// 执行，用户看到的正是「拖过去以后一直不动」。给 600ms 上限，
        /// 到点照样执行 seek，由内核自己去取新位置的数据。
        await _videoPlayerController?.stream.buffer.first.timeout(
          const Duration(milliseconds: 600),
          onTimeout: () => Duration.zero,
        );
      }
      danmakuController?.clear();
      try {
        await _videoPlayerController?.seek(position);
      } catch (e) {
        if (kDebugMode) debugPrint('seek failed: $e');
      }
    }

    if (duration.value != 0) {
      await seek();
    } else {
      // if (kDebugMode) debugPrint('seek duration else');
      _subForSeek?.cancel();
      _subForSeek = duration.listen((_) {
        seek();
        _cancelSubForSeek();
      });
    }
  }

  Duration? get _nativePosition {
    final player = _videoPlayerController;
    if (player == null) return null;
    try {
      final seconds = double.tryParse(player.getProperty('time-pos'));
      if (seconds == null || !seconds.isFinite || seconds < 0) return null;
      return Duration(
        microseconds: (seconds * Duration.microsecondsPerSecond).round(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void>? _updatePlaybackResume() {
    final resume = _playbackResume;
    if (_processing ||
        _playerCount == 0 ||
        dataStatus.value != DataStatus.loaded ||
        resume?.pendingTarget == null) {
      return null;
    }
    // 应用的 loaded 和 open Future 均早于原生就绪，不能用界面的预设位置确认。
    final position = _nativePosition;
    if (position == null) return null;
    if (resume!.takeUserSeek() case final target?) {
      return _seekPlayer(target, isSeek: false);
    }
    final userSelected = resume.hasUserTarget;
    if (resume.confirm(position)) {
      _heartDuration = position.inSeconds;
      if (!userSelected) SmartDialog.showToast(uiTx('已跳转至上次观看位置'));
    }
    return null;
  }

  /// 设置倍速
  Future<void> setPlaybackSpeed(double speed) async {
    lastPlaybackSpeed = playbackSpeed;

    if (speed == _videoPlayerController?.state.rate) {
      return;
    }

    await _videoPlayerController?.setRate(speed);
    _playbackSpeed.value = speed;
    videoPlayerServiceHandler?.onSpeedChange(speed);
    if (danmakuController != null) {
      try {
        DanmakuOption currentOption = danmakuController!.option;
        double defaultDuration = currentOption.duration * lastPlaybackSpeed;
        double defaultStaticDuration =
            currentOption.staticDuration * lastPlaybackSpeed;
        DanmakuOption updatedOption = currentOption.copyWith(
          duration: defaultDuration / speed,
          staticDuration: defaultStaticDuration / speed,
        );
        danmakuController!.updateOption(updatedOption);
      } catch (_) {}
    }
  }

  // 还原默认速度
  double playSpeedDefault = Pref.playSpeedDefault;
  Future<void> setDefaultSpeed() async {
    await _videoPlayerController?.setRate(playSpeedDefault);
    _playbackSpeed.value = playSpeedDefault;
    videoPlayerServiceHandler?.onSpeedChange(playSpeedDefault);
  }

  bool _showControlsOnNextPlay = false;

  void markManualEpisodeChange() {
    if (Pref.showControlsOnManualEpisodeChange) {
      _showControlsOnNextPlay = true;
    }
  }

  bool _consumeShowControlsOnNextPlay() {
    final showControls = _showControlsOnNextPlay;
    _showControlsOnNextPlay = false;
    return showControls;
  }

  /// 底层播放：申请音频焦点 + 启动播放，不含 UI 副作用
  Future<void> _rawPlay() async {
    if (_isAudioBlocked) return;
    await _videoPlayerController?.play();
    audioSessionHandler?.setActive(true);
    playerStatus.value = PlayerStatus.playing;
  }

  /// 播放视频
  Future<void> play({
    bool repeat = false,
    bool hideControls = true,
    bool userInitiated = false,
  }) async {
    if (_playerCount == 0 || _isAudioBlocked) return;
    _userPaused = false;
    // 播放时自动隐藏控制条
    final showControlsOnNextPlay = _consumeShowControlsOnNextPlay();
    controls = !hideControls || showControlsOnNextPlay;
    // repeat为true，将从头播放
    if (repeat) {
      // 不能"先 seek 再 play"：seek 会清掉 media_kit 的 state.completed，随后
      // play() 就不再走完成态重播（seek(0) + playlist-pos=0 + 取消暂停），只剩
      // 把 pause 置 false 的空操作——EOF 时 mpv 本就停在非暂停的 idle 上，于是
      // 停在片尾不动、UI 却显示正在播放（与音频页单曲循环同一个根因）。
      // 先 play() 让库自己回到片头；250ms 后没真的从片头播起来（例如"下一集"
      // 是手动点的、还没到完成态），再退回显式 seek 到 0（先 pause 保证随后的
      // play() 一定有实际动作）。
      await _rawPlay();
      await Future.delayed(const Duration(milliseconds: 250));
      final ctr = _videoPlayerController;
      if (ctr != null &&
          ctr.state.playing &&
          ctr.state.position <= const Duration(milliseconds: 800)) {
        return; // 已经从片头播起来了
      }
      await ctr?.pause();
      await seekTo(
        Duration.zero,
        isSeek: false,
        userInitiated: userInitiated,
      );
      await _rawPlay();
      return;
    }

    await _rawPlay();
    // screenManager.setOverlays(false);
  }

  /// 暂停播放
  Future<void> pause({bool notify = true, bool isInterrupt = false}) async {
    await _videoPlayerController?.pause();
    playerStatus.value = PlayerStatus.paused;
    // 记「用户主动暂停」：首载超时自愈据此跳过，避免用户暂停在加载中时被后台换线。
    // 系统级打断（音频焦点等）不算用户意图。
    if (!isInterrupt) {
      _userPaused = true;
    }

    // 主动暂停时让出音频焦点
    if (!isInterrupt) {
      audioSessionHandler?.setActive(false);
    }
  }

  bool tripling = false;

  /// 隐藏控制条
  void hideTaskControls() {
    _timer?.cancel();
    _timer = Timer(showControlDuration, () {
      if (!isSeeking.value && !tripling) {
        controls = false;
      }
      _timer = null;
    });
  }

  void onSeekStart(int seekFrom) {
    seekPosition.value = seekFrom;
    isSeeking.value = true;
  }

  void onSeekEnd() {
    if (seekToPos != null) {
      feedBack();
    }
    if (showSeekPreview) {
      showPreview.value = false;
    }
    hasToasted = false;
    isSeeking.value = false;
    if (PlatformUtils.isDesktop) {
      requireDesktopProgressHoverReenter = _desktopProgressPointerInside;
      hideDesktopProgressPreview();
    }
    hideTaskControls();
  }

  final RxBool volumeIndicator = false.obs;
  Timer? volumeTimer;
  bool volumeInterceptEventStream = false;

  double get maxVolume => PlatformUtils.isDesktop
      ? Pref.maxVolume
      : (Pref.enableAppVolume && Pref.enableVolumeBoost ? 2.0 : 1.0);

  // 音量增强二次确认：是否已解锁突破 100%（松手后重置）
  bool volumeBoostUnlocked = false;

  // 已处于 >100% 增强区间时视为已解锁，避免重进应用后首次拖动被强行拉回 100%
  bool get isVolumeBoostUnlocked =>
      volumeBoostUnlocked || volume.value > 1.0;

  // 手势滑动时的音量上限：未解锁时最大 1.0，解锁后最大 2.0
  double get gestureVolumeMax {
    if (Pref.enableAppVolume && Pref.enableVolumeBoost) {
      return isVolumeBoostUnlocked ? 2.0 : 1.0;
    }
    return maxVolume;
  }

  // 松手时重置解锁状态
  void onVolumeGestureEnd() {
    if (Pref.enableAppVolume && Pref.enableVolumeBoost) {
      volumeBoostUnlocked = false;
    }
  }

  Future<void> setVolume(double volume, {bool showIndicator = true}) async {
    if (this.volume.value != volume) {
      this.volume.value = volume;
      try {
        if (PlatformUtils.isDesktop) {
          await setVolumeCapped(_videoPlayerController, volume);
        } else {
          // 移动平台：根据设置选择音量控制方式
          if (Pref.enableAppVolume) {
            // 应用内音量模式：使用 media_kit 控制应用内音量
            setVolumeCapped(_videoPlayerController, volume);
          } else {
            // 默认模式：控制系统音量
            FlutterVolumeController.updateShowSystemUI(false);
            await FlutterVolumeController.setVolume(volume);
          }
        }
      } catch (err) {
        if (kDebugMode) debugPrint(err.toString());
      }
    }
    if (showIndicator) {
      volumeIndicator.value = true;
    }
    volumeInterceptEventStream = true;
    volumeTimer?.cancel();
    volumeTimer = Timer(const Duration(milliseconds: 200), () {
      volumeIndicator.value = false;
      volumeInterceptEventStream = false;
      if (PlatformUtils.isDesktop) {
        setting.put(SettingBoxKey.desktopVolume, volume.toPrecision(3));
      } else if (Pref.enableAppVolume) {
        // 移动平台应用内音量模式：保存音量到持久化存储
        // duck 期间不保存，避免保存临时的减半音量
        if (!_isDucked) {
          Pref.appVolume = volume;
        }
      }
    });
  }

  /// 处理应用内音量设置变更
  Future<void> onAppVolumeSettingChanged() async {
    if (!PlatformUtils.isMobile) return;

    // 如果播放器未初始化，直接返回（设置已保存，下次播放器初始化时生效）
    if (_videoPlayerController == null) return;

    if (Pref.enableAppVolume) {
      // 切换到应用内音量模式
      // 获取当前系统音量
      final currentSystemVolume =
          (await FlutterVolumeController.getVolume()) ?? 1.0;
      systemVolume.value = currentSystemVolume;

      final appVolume = (Pref.playerVolume / 100)
          .clamp(0.0, maxVolume)
          .toDouble();
      volume.value = appVolume;
      Pref.appVolume = appVolume;
      volumeBoostUnlocked = false;

      // 关闭上游固定增益，避免和应用内音量叠加
      setVolumeCapped(_videoPlayerController, appVolume);

      // 显示提示
      SmartDialog.showToast(uiTx('已切换到应用内音量模式'));
    } else {
      // 切换到同步系统音量模式
      // 恢复上游播放器音量设置，并按增益折算系统音量
      final currentSystemVolume =
          (await FlutterVolumeController.getVolume()) ?? 1.0;
      final playerGain = max(Pref.playerVolume / 100, 0.01);
      final newSystemVolume = (currentSystemVolume * volume.value / playerGain)
          .clamp(0.0, 1.0)
          .toDouble();

      await FlutterVolumeController.updateShowSystemUI(false);
      await FlutterVolumeController.setVolume(newSystemVolume);
      await setVolumeCapped(_videoPlayerController, Pref.playerVolume / 100);
      volumeBoostUnlocked = false;

      // 更新状态
      systemVolume.value = newSystemVolume;
      volume.value = newSystemVolume;

      SmartDialog.showToast(uiTx('已切换到同步系统音量模式'));
    }
  }

  /// duck 事件处理（由 audio_session.dart 调用）
  Future<void> handleDuck(bool begin) async {
    if (!PlatformUtils.isMobile) return;

    if (Pref.enableAppVolume) {
      // 应用内音量模式：使用临时音量，不影响持久化值
      if (begin) {
        _isDucked = true;
        _preDuckVolume = volume.value;
        volume.value = volume.value * 0.5;
        setVolumeCapped(_videoPlayerController, volume.value);
      } else {
        _isDucked = false;
        volume.value = _preDuckVolume;
        setVolumeCapped(_videoPlayerController, volume.value);
      }
    }
    // 同步模式：使用原有逻辑，直接调用 setVolume 即可
  }

  /// Toggle Change the videofit accordingly
  void toggleVideoFit(VideoFitType value) {
    _prefFit = videoFit.value = value;
    video.put(VideoBoxKey.cacheVideoFit, value.index);
  }

  /// 读取fit
  var _prefFit = VideoFitType.values[Pref.cacheVideoFit];
  void _initVideoFit() {
    if (_prefFit == .fill && _isVertical) {
      videoFit.value = .contain;
    } else {
      videoFit.value = _prefFit;
    }
  }

  /// 设置后台播放
  void setBackgroundPlay(bool val) {
    videoPlayerServiceHandler?.enableBackgroundPlay = val;
    if (!tempPlayerConf) {
      setting.put(SettingBoxKey.enableBackgroundPlay, val);
    }
  }

  set controls(bool visible) {
    if (!visible && PlatformUtils.isDesktop) {
      hideDesktopProgressPreview();
    }
    showControls.value = visible;
    _timer?.cancel();
    if (visible) {
      hideTaskControls();
    }
  }

  Timer? longPressTimer;
  void cancelLongPressTimer() {
    longPressTimer?.cancel();
    longPressTimer = null;
  }

  /// 设置长按倍速状态 live模式下禁用
  Future<void> setLongPressStatus(bool val, {bool isCancel = false}) async {
    if (isLive) {
      return;
    }
    if (controlsLock.value) {
      return;
    }
    if (longPressStatus.value == val) {
      return;
    }
    if (val) {
      if (playerStatus.isPlaying) {
        _speedLockArmed = false;
        _cancelSpeedLockHintTimer();
        longPressStatus.value = val;
        HapticFeedback.lightImpact();
        if (speedLocked) {
          // 锁定态：速度已固化为锁定值，不得再调速——setPlaybackSpeed 会
          // 覆盖 lastPlaybackSpeed（锁定前速度），动态倍速下还会二次翻倍
          speedLockHint.value = SpeedLockHint.swipeDownToUnlock;
        } else {
          await setPlaybackSpeed(
            enableAutoLongPressSpeed ? playbackSpeed * 2 : longPressSpeed,
          );
          if (longPressStatus.value) {
            speedLockHint.value = Pref.enableLongPressSpeedLock
                ? SpeedLockHint.swipeUpToLock
                : SpeedLockHint.none;
          }
        }
      }
    } else {
      // 预备态在松手时提交；系统打断（cancel）一律不提交
      final bool commit =
          _speedLockArmed &&
          !isCancel &&
          (speedLocked || Pref.enableLongPressSpeedLock);
      _speedLockArmed = false;
      longPressStatus.value = val;
      if (speedLocked) {
        if (commit) {
          speedLocked = false;
          HapticFeedback.mediumImpact();
          await setPlaybackSpeed(lastPlaybackSpeed);
          _showTransientSpeedLockHint(SpeedLockHint.unlockedConfirm);
        } else {
          speedLockHint.value = SpeedLockHint.none;
        }
      } else {
        if (commit) {
          speedLocked = true;
          HapticFeedback.mediumImpact();
          _showTransientSpeedLockHint(SpeedLockHint.lockedConfirm);
        } else {
          speedLockHint.value = SpeedLockHint.none;
          await setPlaybackSpeed(lastPlaybackSpeed);
        }
      }
    }
  }

  // 长按倍速锁定：预备阈值 = 播放器实高 × 比例，clamp 到人体工学区间。
  // 比例由实测锚点反推（横屏半屏 48/231≈0.21、横屏全屏 96/411≈0.23），
  // 下限保小窗/小播放器手感，上限≈2.7cm 为拇指第一指节舒适推程封顶
  static const double _speedLockThresholdRatio = 0.22;
  static const double _speedLockThresholdMin = 48;
  static const double _speedLockThresholdMax = 112;
  static const double _speedLockHysteresis = 10;

  /// 长按中手指移动，dy 为相对长按起点的纵向偏移（上滑为负），
  /// [playerHeight] 为播放器组件实高（决定阈值）。
  /// 越线进入预备态、滑回取消预备，均可反复，提交只发生在松手
  void onLongPressMove(double dy, double playerHeight) {
    if (!longPressStatus.value ||
        (!speedLocked && !Pref.enableLongPressSpeedLock)) {
      return;
    }
    final double threshold = clampDouble(
      playerHeight * _speedLockThresholdRatio,
      _speedLockThresholdMin,
      _speedLockThresholdMax,
    );
    if (speedLocked) {
      // 下滑预备退出
      if (!_speedLockArmed && dy >= threshold) {
        _speedLockArmed = true;
        HapticFeedback.lightImpact();
        speedLockHint.value = SpeedLockHint.releaseToUnlock;
      } else if (_speedLockArmed && dy <= threshold - _speedLockHysteresis) {
        _speedLockArmed = false;
        HapticFeedback.lightImpact();
        speedLockHint.value = SpeedLockHint.swipeDownToUnlock;
      }
    } else {
      // 上滑预备锁定
      if (!_speedLockArmed && dy <= -threshold) {
        _speedLockArmed = true;
        HapticFeedback.lightImpact();
        speedLockHint.value = SpeedLockHint.releaseToLock;
      } else if (_speedLockArmed && dy >= -(threshold - _speedLockHysteresis)) {
        _speedLockArmed = false;
        HapticFeedback.lightImpact();
        speedLockHint.value = SpeedLockHint.swipeUpToLock;
      }
    }
  }

  /// 手动调速（倍速菜单/快捷键）：锁定态下先解除锁定再应用所选速度
  Future<void> setManualPlaybackSpeed(double speed) async {
    if (speedLocked) {
      await releaseSpeedLock(restoreSpeed: false);
    }
    await setPlaybackSpeed(speed);
  }

  /// 解除倍速锁定；[restoreSpeed] 为 true 时恢复锁定前速度
  Future<void> releaseSpeedLock({bool restoreSpeed = true}) async {
    if (!speedLocked) {
      return;
    }
    speedLocked = false;
    _speedLockArmed = false;
    _cancelSpeedLockHintTimer();
    speedLockHint.value = SpeedLockHint.none;
    if (restoreSpeed) {
      await setPlaybackSpeed(lastPlaybackSpeed);
    }
  }

  void _showTransientSpeedLockHint(SpeedLockHint hint) {
    speedLockHint.value = hint;
    _speedLockHintTimer?.cancel();
    _speedLockHintTimer = Timer(const Duration(seconds: 2), () {
      if (speedLockHint.value == hint) {
        speedLockHint.value = SpeedLockHint.none;
      }
    });
  }

  void _cancelSpeedLockHintTimer() {
    _speedLockHintTimer?.cancel();
    _speedLockHintTimer = null;
  }

  bool get isCompleted {
    // The overlay can rebuild before the native player exists or after disposal.
    final player = _videoPlayerController;
    if (player == null || player.disposed) return false;
    return player.state.completed ||
        (durationInMilliseconds > 0 &&
            durationInMilliseconds - player.state.position.inMilliseconds <=
                50);
  }

  void toggleDanmaku({bool showToast = false}) {
    final newVal = !enableShowDanmakuAdaptive.value;
    enableShowDanmakuAdaptive.value = newVal;
    if (!tempPlayerConf) {
      setting.put(
        isLive
            ? SettingBoxKey.enableShowLiveDanmaku
            : SettingBoxKey.enableShowDanmaku,
        newVal,
      );
    }
    if (showToast) {
      SmartDialog.showToast(uiTx(newVal ? '已开启弹幕' : '已关闭弹幕'));
    }
  }

  // 双击播放、暂停
  Future<void> onDoubleTapCenter() async {
    final player = _videoPlayerController;
    if (player == null || player.disposed) return;
    if (!isLive && isCompleted) {
      await seekTo(Duration.zero, isSeek: false);
      if (_videoPlayerController != player || player.disposed) return;
      await _rawPlay();
    } else if (player.state.playing) {
      await pause();
    } else {
      await _rawPlay();
    }
  }

  final RxBool mountSeekBackwardButton = false.obs;
  final RxBool mountSeekForwardButton = false.obs;

  void onDoubleTapSeekBackward() {
    mountSeekBackwardButton.value = true;
  }

  void onDoubleTapSeekForward() {
    mountSeekForwardButton.value = true;
  }

  void onForward(Duration duration) {
    onForwardBackward(videoPlayerController!.state.position + duration);
  }

  /// 长按 ← 连续后退：按下开始累加，松开时一次性 seek（上游 d680e3f95）。
  void multiBackwardStart([_]) {
    isSeeking.value = true;
    seekPosition.value = max(
      0,
      seekPosition.value - fastForBackwardDuration.inSeconds,
    );
  }

  void multiBackwardEnd() {
    if (isSeeking.value) {
      isSeeking.value = false;
      onForwardBackward(Duration(seconds: seekPosition.value));
    } else {
      onBackward(fastForBackwardDuration);
    }
  }

  void onBackward(Duration duration) {
    onForwardBackward(videoPlayerController!.state.position - duration);
  }

  void onForwardBackward(Duration duration) {
    seekTo(
      duration.clamp(Duration.zero, videoPlayerController!.state.duration),
      isSeek: false,
    ).whenComplete(play);
  }

  void doubleTapFuc(DoubleTapType type) {
    if (!enableQuickDouble) {
      onDoubleTapCenter();
      return;
    }
    switch (type) {
      case DoubleTapType.left:
        // 双击左边区域 👈
        onDoubleTapSeekBackward();
        break;
      case DoubleTapType.center:
        onDoubleTapCenter();
        break;
      case DoubleTapType.right:
        // 双击右边区域 👈
        onDoubleTapSeekForward();
        break;
    }
  }

  /// 关闭控制栏
  void onLockControl(bool val) {
    feedBack();
    controlsLock.value = val;
    if (val) {
      hideDesktopProgressPreview();
    }
    if (!val && showControls.value) {
      showControls.refresh();
    }
    controls = !val;
  }

  void _setFullScreen(bool val) {
    isFullScreen.value = val;
    anyFullScreen.value = val;
    updateSubtitleStyle();
    onFullScreenChanged?.call(val);
  }

  double screenRatio = 0.0;
  bool isManualFS = true;
  late final FullScreenMode mode = Pref.fullScreenMode;
  late final horizontalScreen = Pref.horizontalScreen;
  late final removeSafeArea = Pref.removeSafeArea;

  Future<void>? changeOrientation({
    required bool isVertical,
    DeviceOrientation? orientation,
  }) {
    if (orientation == null && (mode == .none || mode == .gravity)) {
      return null;
    }
    if (orientation == null &&
        (mode == .vertical ||
            (mode == .auto && isVertical) ||
            (mode == .ratio && (isVertical || screenRatio < kScreenRatio)))) {
      return portraitUpMode();
    } else {
      // https://github.com/flutter/flutter/issues/73651
      // https://github.com/flutter/flutter/issues/183708
      if (Platform.isAndroid) {
        if ((orientation ?? _orientation) == .landscapeRight) {
          return landscapeRightMode();
        } else {
          return landscapeLeftMode();
        }
      } else {
        if (orientation == .landscapeLeft) {
          return landscapeLeftMode();
        } else {
          return landscapeRightMode();
        }
      }
    }
  }

  // 全屏
  bool _fsProcessing = false;
  Future<void> triggerFullScreen({
    bool status = true,
    bool inAppFullScreen = false,
    DeviceOrientation? orientation,
    bool isManualFS = true,
  }) async {
    if (isDesktopPip) return;
    if (isFullScreen.value == status) return;

    if (_fsProcessing) return;
    _fsProcessing = true;
    this.isManualFS = isManualFS;
    try {
      _inAppFullScreen = status && inAppFullScreen;
      if (status) {
        if (PlatformUtils.isMobile) {
          hideSystemBar();
          await changeOrientation(
            isVertical: isVertical,
            orientation: orientation,
          );
        } else {
          await enterDesktopFullScreen(inAppFullScreen: inAppFullScreen);
        }
      } else {
        if (PlatformUtils.isMobile) {
          if (!removeSafeArea) {
            showSystemBar();
          }
          if (orientation == null && mode == .none) {
            return;
          }
          await resetScreenRotation();
        } else {
          await exitDesktopFullScreen();
        }
      }
    } finally {
      _setFullScreen(status);
      _fsProcessing = false;
    }
  }

  void addPositionListener(ValueChanged<Duration> listener) {
    if (_playerCount == 0) return;
    _positionListeners.add(listener);
  }

  void removePositionListener(ValueChanged<Duration> listener) =>
      _positionListeners.remove(listener);

  void addStatusLister(ValueChanged<PlayerStatus> listener) {
    if (_playerCount == 0) return;
    _statusListeners.add(listener);
  }

  void removeStatusLister(ValueChanged<PlayerStatus> listener) =>
      _statusListeners.remove(listener);

  // 记录播放记录
  Future<void>? makeHeartBeat(
    int progress, {
    HeartBeatType type = .playing,
    bool isManual = false,
    PlaybackResume? playbackResume,
    dynamic aid,
    dynamic bvid,
    dynamic cid,
    dynamic epid,
    dynamic seasonId,
    dynamic pgcType,
    VideoType? videoType,
  }) {
    // 旧页面退出时播放器可能已换源，指定视频的上报只读取该页的状态。
    final resume =
        bvid != null || cid != null ? playbackResume : _playbackResume;
    if (resume?.pendingTarget != null) {
      return null;
    }
    if (!isManual && dataStatus.value != DataStatus.loaded) {
      return null;
    }
    if (isLive ||
        !enableHeart ||
        progress == 0 ||
        (playerStatus.isPaused && !isManual)) {
      return null;
    }

    Future<void> send() {
      if (Accounts.heartbeat.isLogin) {
        return VideoHttp.heartBeat(
          aid: aid ?? _aid,
          bvid: bvid ?? _bvid,
          cid: cid ?? this.cid,
          progress: progress,
          epid: epid ?? _epid,
          seasonId: seasonId ?? _seasonId,
          subType: pgcType ?? _pgcType,
          videoType: videoType ?? _videoType,
        );
      }
      if (!Accounts.history.isLogin && dataSource is! FileSource) {
        return LocalHistoryService.updateProgress(
          aid: aid ?? _aid,
          bvid: bvid ?? _bvid,
          cid: cid ?? this.cid,
          epid: epid ?? _epid,
          seasonId: seasonId ?? _seasonId,
          videoType: videoType ?? _videoType,
          progress: progress,
        );
      }
      return Future.value();
    }

    switch (type) {
      case .playing:
        if ((progress - _heartDuration).abs() >= 5) {
          _heartDuration = progress;
          return send();
        }
      case .status:
        if ((progress - _heartDuration).abs() >= 2) {
          _heartDuration = progress;
          return send();
        }
      case .completed:
        if (playerStatus.isCompleted &&
            (durationInMilliseconds - positionInMilliseconds) <= 1000) {
          progress = -1;
        }
        return send();
    }
    return null;
  }

  void setPlayRepeat(PlayRepeat type) {
    playRepeat = type;
    if (!tempPlayerConf) video.put(VideoBoxKey.playRepeat, type.index);
  }

  void putSubtitleSettings() {
    setting.putAllNE({
      SettingBoxKey.subtitleFontScale: subtitleFontScale,
      SettingBoxKey.subtitleFontScaleFS: subtitleFontScaleFS,
      SettingBoxKey.subtitlePaddingH: subtitlePaddingH,
      SettingBoxKey.subtitlePaddingB: subtitlePaddingB,
      SettingBoxKey.subtitleBgOpacity: subtitleBgOpacity,
      SettingBoxKey.subtitleStrokeWidth: subtitleStrokeWidth,
      SettingBoxKey.subtitleFontWeight: subtitleFontWeight,
      SettingBoxKey.subtitleSecondaryFontScale: subtitleSecondaryFontScale,
      SettingBoxKey.subtitleSecondaryFontScaleFS: subtitleSecondaryFontScaleFS,
      SettingBoxKey.subtitleSecondaryBgOpacity: subtitleSecondaryBgOpacity,
      SettingBoxKey.subtitleSecondaryStrokeWidth: subtitleSecondaryStrokeWidth,
      SettingBoxKey.subtitleSecondaryFontWeight: subtitleSecondaryFontWeight,
      SettingBoxKey.subtitleSecondarySpacing: subtitleSecondarySpacing,
    });
  }

  bool _isCloseAll = false;
  bool get isCloseAll => _isCloseAll;

  Future<void>? resetScreenRotation() {
    if (horizontalScreen) {
      return fullMode();
    } else if (Platform.isAndroid && !hasActivePhonePlayerOrientationScope) {
      return defaultBrowseOrientationMode(force: true);
    } else {
      return portraitUpMode();
    }
  }

  void onCloseAll() {
    _isCloseAll = true;
    if (PlatformUtils.isDesktop) {
      if (isDesktopPip) {
        exitDesktopPip();
      }
      exitDesktopFullScreen();
    }
    if (isFullScreen.value) {
      isFullScreen.value = false;
    }
    if (PipOverlayService.isInPipMode) {
      PipOverlayService.stopPip(
        callOnClose: false,
        immediate: true,
        resetState: true,
        releaseSavedOwner: true,
        disposeSavedOwnerPlayer: false,
      );
    }
    if (LivePipOverlayService.isInPipMode) {
      LivePipOverlayService.stopLivePip(
        callOnClose: false,
        immediate: true,
      );
    }
    Get.until((route) => route.isFirst);
    dispose();
  }

  // ──────────────────────────────────────────────
  // 后台自动只听音频 — 状态机
  // ──────────────────────────────────────────────

  /// 手动听视频/仅播放音频标记，由三点菜单或直播按钮调用
  void markManualOnlyPlayAudio(bool enabled) {
    _interruptAutoAudioRestore();
    if (enabled) {
      _cancelAutoAudioOnlyTimer();
      _autoAudioState = AutoAudioOnlyState.manualAudioOnly;
    } else {
      if (_autoAudioState == AutoAudioOnlyState.manualAudioOnly ||
          _autoAudioState == AutoAudioOnlyState.autoAudioOnly) {
        _autoAudioState = AutoAudioOnlyState.idle;
      }
    }
  }

  /// 设置项变更时调用
  void onAutoAudioOnlySettingChanged() {
    if (!Pref.autoAudioOnlyInBackground || !continuePlayInBackground.value) {
      if (_autoAudioState == AutoAudioOnlyState.arm ||
          _autoAudioState == AutoAudioOnlyState.pipHold) {
        _cancelAutoAudioOnlyTimer();
        _autoAudioState = AutoAudioOnlyState.idle;
      } else if (_autoAudioState == AutoAudioOnlyState.autoAudioOnly) {
        _cancelAutoAudioOnlyTimer();
        unawaited(restoreFromAutoAudioOnly());
      }
    }
  }

  void _cancelAutoAudioOnlyTimer() {
    _autoAudioOnlyTimer?.cancel();
    _autoAudioOnlyTimer = null;
  }

  bool _armAutoAudioOnly() {
    if (!_canEnterAutoAudioOnly()) return false;
    _cancelAutoAudioOnlyTimer();
    _autoAudioOnlyTimer = Timer(
      const Duration(seconds: 10),
      applyAutoAudioOnly,
    );
    _autoAudioState = AutoAudioOnlyState.arm;
    return true;
  }

  /// 自动只听准入检查
  bool _canEnterAutoAudioOnly() {
    if (!PlatformUtils.isMobile) return false;
    if (!Pref.autoAudioOnlyInBackground) return false;
    if (!continuePlayInBackground.value) return false;
    if (_videoPlayerController == null) return false;
    if (!playerStatus.isPlaying) return false;
    if (isPipMode) return false;
    if (_autoAudioState == AutoAudioOnlyState.manualAudioOnly) return false;
    if (_autoAudioState == AutoAudioOnlyState.autoAudioOnly) return false;
    if (Get.currentRoute == '/audio') return false;
    // 点播有独立音轨才可切；直播没有音轨限制
    if (!isLive && !_hasIndependentAudioTrack) return false;
    return true;
  }

  bool get _hasIndependentAudioTrack {
    if (dataSource is FileSource) {
      return !(dataSource as FileSource).isMp4;
    }
    return dataSource.audioSource?.isNotEmpty == true;
  }

  /// 后台 10 秒到点，切到只听
  Future<void> applyAutoAudioOnly() async {
    if (!_canEnterAutoAudioOnly()) {
      _autoAudioState = AutoAudioOnlyState.idle;
      return;
    }

    onlyPlayAudio.value = true;

    if (isLive) {
      // 直播：重拉 only_audio=1
      _autoAudioState = AutoAudioOnlyState.autoAudioOnly;
      await onNeedsPlayerInit?.call();
    } else {
      // 点播：vid=no
      try {
        _videoPlayerController?.setProperty(
          'file-local-options/vid',
          'no',
        );
      } catch (_) {
        onlyPlayAudio.value = false;
        _autoAudioState = AutoAudioOnlyState.idle;
        return;
      }
      _audioReopened = false;
      _autoAudioState = AutoAudioOnlyState.autoAudioOnly;
    }
  }

  /// 回到前台，恢复画面
  Future<void> restoreFromAutoAudioOnly() async {
    if (_autoAudioState != AutoAudioOnlyState.autoAudioOnly) return;
    if (_autoAudioRestoreInProgress) return;

    _cancelAutoAudioOnlyTimer();
    _autoAudioRestoreInProgress = true;
    final restoreGeneration = ++_autoAudioRestoreGeneration;
    suppressBufferingIndicator.value = !isLive && !_audioReopened;

    try {
      // 直播，以及自动只听期间已经重开过纯音频 Media 的点播，
      // 都没有可供 vid=auto 复用的视频输入，直接走页面级恢复。
      if (isLive || _audioReopened) {
        await _fullRestore();
        return;
      }

      final player = _videoPlayerController;
      if (player == null || player.current.isEmpty) {
        await _fullRestore();
        return;
      }

      onlyPlayAudio.value = false;

      // 第一层：在当前 EDL Media 上重新选择视频轨，不重开 Media。
      try {
        player.setProperty('file-local-options/vid', 'auto');
      } catch (_) {
        await _fullRestore();
        return;
      }
      applyVideoPictureParameters();

      final restoredByTrackSwitch = await _waitForVideoOutput(
        restoreGeneration,
        checkCurrentState: false,
      );
      if (!_isAutoAudioRestoreCurrent(restoreGeneration)) {
        return;
      }

      if (restoredByTrackSwitch) {
        _completeAutoAudioRestore();
        return;
      }

      if (!_canUseAutoAudioRestoreFallback(player)) {
        _completeAutoAudioRestore();
        return;
      }

      // 第二层：当前 EDL 仍可复用时，只重开这一个 Media。
      if (await _reopenCurrentMedia(restoreGeneration)) {
        _completeAutoAudioRestore();
        return;
      }

      if (_isAutoAudioRestoreCurrent(restoreGeneration) &&
          _canUseAutoAudioRestoreFallback(player)) {
        // 第三层：当前 Media 也无法恢复时，交给页面重新初始化资源。
        await _fullRestore();
      } else if (_isAutoAudioRestoreCurrent(restoreGeneration)) {
        _completeAutoAudioRestore();
      }
    } finally {
      if (restoreGeneration == _autoAudioRestoreGeneration) {
        _autoAudioRestoreInProgress = false;
        suppressBufferingIndicator.value = false;
      }
    }
  }

  /// 等待当前 Media 恢复真实视频输出。
  Future<bool> _waitForVideoOutput(
    int restoreGeneration, {
    bool checkCurrentState = true,
  }) {
    final player = _videoPlayerController;
    if (player == null) return Future.value(false);
    if (checkCurrentState && _hasVideoOutput(player)) {
      return Future.value(true);
    }

    final completer = _autoAudioRestoreCompleter = Completer<bool>();
    // 该订阅由 _finishAutoAudioRestoreWait 统一 cancel。
    _autoAudioRestoreSubscription = player.stream.videoParams.listen((_) {
      if (!_isAutoAudioRestoreCurrent(restoreGeneration)) {
        _finishAutoAudioRestoreWait(false);
      } else if (_hasVideoOutput(player)) {
        _finishAutoAudioRestoreWait(true);
      }
    });
    _autoAudioRestoreTimer = Timer(
      const Duration(seconds: 4),
      () => _finishAutoAudioRestoreWait(false),
    );
    return completer.future;
  }

  bool _hasVideoOutput(Player player) {
    final state = player.state;
    if (state.track.video.id == 'no') return false;
    final params = state.videoParams;
    final width = params.dw ?? params.w ?? 0;
    final height = params.dh ?? params.h ?? 0;
    return width > 0 && height > 0;
  }

  bool _canUseAutoAudioRestoreFallback(Player player) =>
      playerStatus.isPlaying || player.state.buffering;

  bool _isAutoAudioRestoreCurrent(int restoreGeneration) =>
      restoreGeneration == _autoAudioRestoreGeneration &&
      _autoAudioState == AutoAudioOnlyState.autoAudioOnly &&
      _lastAppLifecycleState != AppLifecycleState.hidden &&
      _lastAppLifecycleState != AppLifecycleState.paused &&
      _lastAppLifecycleState != AppLifecycleState.detached &&
      !isPipMode;

  void _completeAutoAudioRestore() {
    _autoAudioState = AutoAudioOnlyState.idle;
    _audioReopened = false;
  }

  void _finishAutoAudioRestoreWait(bool result) {
    final completer = _autoAudioRestoreCompleter;
    if (completer == null || completer.isCompleted) return;
    _autoAudioRestoreTimer?.cancel();
    _autoAudioRestoreTimer = null;
    unawaited(_autoAudioRestoreSubscription?.cancel());
    _autoAudioRestoreSubscription = null;
    _autoAudioRestoreCompleter = null;
    completer.complete(result);
  }

  void _interruptAutoAudioRestore() {
    if (!_autoAudioRestoreInProgress &&
        _autoAudioRestoreCompleter == null) {
      return;
    }
    _autoAudioRestoreGeneration++;
    _autoAudioRestoreInProgress = false;
    suppressBufferingIndicator.value = false;
    _finishAutoAudioRestoreWait(false);
  }

  void _interruptAutoAudioRestoreForBackground() {
    _interruptAutoAudioRestore();
    if (_autoAudioState != AutoAudioOnlyState.autoAudioOnly) return;
    final player = _videoPlayerController;
    // 进入 PiP 或画面已恢复时，退出自动只听并交给后续生命周期按常规处理。
    if (isPipMode || player == null || _hasVideoOutput(player)) {
      _completeAutoAudioRestore();
      return;
    }
    // 尚未出画便再次退后台：撤回进行中的 vid=auto，避免状态机与播放器脱节。
    onlyPlayAudio.value = true;
    try {
      player.setProperty('file-local-options/vid', 'no');
    } catch (_) {
      onlyPlayAudio.value = false;
      _completeAutoAudioRestore();
    }
  }

  /// 第二层：重开当前 Media，避免立即进入页面级 playerInit 的加载状态。
  Future<bool> _reopenCurrentMedia(int restoreGeneration) async {
    final player = _videoPlayerController;
    if (player == null || player.current.isEmpty) return false;
    if (!_isAutoAudioRestoreCurrent(restoreGeneration)) return false;

    try {
      final shouldResumePlayback = player.state.playing;
      await player.open(
        player.current.last.copyWith(
          start: _playbackResume?.pendingTarget ?? player.state.position,
        ),
        play: shouldResumePlayback,
      );
      if (!_isAutoAudioRestoreCurrent(restoreGeneration)) {
        if (_autoAudioState == AutoAudioOnlyState.autoAudioOnly &&
            onlyPlayAudio.value) {
          try {
            player.setProperty('file-local-options/vid', 'no');
          } catch (_) {}
        }
        return false;
      }
      applyVideoPictureParameters(player);
    } catch (_) {
      return false;
    }

    return _waitForVideoOutput(restoreGeneration);
  }

  /// 第三层：点播 playerInit，直播 queryLiveUrl。
  Future<void> _fullRestore() async {
    suppressBufferingIndicator.value = false;
    onlyPlayAudio.value = false;
    _completeAutoAudioRestore();
    await onNeedsPlayerInit?.call();
  }

  /// 生命周期变化 — 由 view 转发
  void handleAutoAudioOnlyLifecycle(AppLifecycleState state) {
    _lastAppLifecycleState = state;

    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _cancelAutoAudioOnlyTimer();
        if (_autoAudioRestoreInProgress) {
          _interruptAutoAudioRestoreForBackground();
        }
        // 已在只听/手动听视频时，保持状态不退出
        if (_autoAudioState == AutoAudioOnlyState.autoAudioOnly ||
            _autoAudioState == AutoAudioOnlyState.manualAudioOnly) {
          break;
        }
        if (isPipMode) {
          _autoAudioState = AutoAudioOnlyState.pipHold;
        } else {
          _armAutoAudioOnly();
        }
        break;
      case AppLifecycleState.resumed:
        _cancelAutoAudioOnlyTimer();
        if (_autoAudioState == AutoAudioOnlyState.autoAudioOnly) {
          if (!_autoAudioRestoreInProgress) {
            unawaited(restoreFromAutoAudioOnly());
          }
        } else if (_autoAudioState == AutoAudioOnlyState.arm ||
            _autoAudioState == AutoAudioOnlyState.pipHold) {
          _autoAudioState = AutoAudioOnlyState.idle;
        }
        // manualAudioOnly / pipHold / arm / idle：保持状态不重置
        break;
      case AppLifecycleState.inactive:
        // 过渡状态，忽略
        break;
      case AppLifecycleState.detached:
        _cancelAutoAudioOnlyTimer();
        _interruptAutoAudioRestore();
        break;
    }
  }

  /// 系统 PiP 变化时由 onPipChanged 调用
  void handleAutoAudioOnlyPipChanged(bool isInPip) {
    if (isInPip) {
      _cancelAutoAudioOnlyTimer();
      if (_autoAudioRestoreInProgress) {
        _interruptAutoAudioRestore();
        if (_autoAudioState == AutoAudioOnlyState.autoAudioOnly &&
            !onlyPlayAudio.value) {
          _completeAutoAudioRestore();
        }
        if (_autoAudioState == AutoAudioOnlyState.idle) {
          _autoAudioState = AutoAudioOnlyState.pipHold;
        }
      } else if (_autoAudioState == AutoAudioOnlyState.arm) {
        _autoAudioState = AutoAudioOnlyState.pipHold;
      }
    } else {
      // PiP 关闭
      _cancelAutoAudioOnlyTimer();
      if (_lastAppLifecycleState == AppLifecycleState.resumed) {
        if (_autoAudioState == AutoAudioOnlyState.autoAudioOnly) {
          unawaited(restoreFromAutoAudioOnly());
        } else if (_autoAudioState == AutoAudioOnlyState.arm ||
            _autoAudioState == AutoAudioOnlyState.pipHold) {
          _autoAudioState = AutoAudioOnlyState.idle;
        }
        // manualAudioOnly 保持不动
      } else if (_lastAppLifecycleState == AppLifecycleState.detached) {
        if (_autoAudioState == AutoAudioOnlyState.arm ||
            _autoAudioState == AutoAudioOnlyState.pipHold) {
          _autoAudioState = AutoAudioOnlyState.idle;
        }
      } else {
        // 仍在后台：仅当不在只听/手动听时重新 arm
        if (_autoAudioState == AutoAudioOnlyState.autoAudioOnly ||
            _autoAudioState == AutoAudioOnlyState.manualAudioOnly) {
          return;
        }
        if (!_armAutoAudioOnly() &&
            (_autoAudioState == AutoAudioOnlyState.arm ||
                _autoAudioState == AutoAudioOnlyState.pipHold)) {
          _autoAudioState = AutoAudioOnlyState.idle;
        }
      }
    }
  }

  void dispose() {
    _stopCacheFillPolling();
    _probeDio?.close(force: true); // 换线预检用的客户端，随播放器一起回收
    _probeDio = null;
    _cancelAutoAudioOnlyTimer();
    _interruptAutoAudioRestore();
    _autoAudioState = AutoAudioOnlyState.idle;
    _audioReopened = false;
    _lastAppLifecycleState = null;
    // 每次减1，最后销毁
    resetScreenRotation();
    cancelLongPressTimer();
    _cancelSpeedLockHintTimer();
    speedLocked = false;
    _speedLockArmed = false;
    speedLockHint.value = SpeedLockHint.none;
    _cancelSubForSeek();
    if (!_isCloseAll && _playerCount > 1) {
      _playerCount -= 1;
      _heartDuration = 0;
      return;
    }

    _playerCount = 0;
    if (removeSafeArea) {
      showSystemBar();
    }
    danmakuController = null;
    _stopOrientationListener();
    _disableAutoEnterPip();
    setPlayCallBack(null);
    dmState.clear();
    hideDesktopProgressPreview();
    if (showSeekPreview) {
      _clearPreview();
    }
    if (Platform.isAndroid) {
      AndroidHelper$ToDart.onUserLeaveHint?.release();
      AndroidHelper$ToDart.onUserLeaveHint = null;
    }
    _timer?.cancel();
    persistVideoPictureSettings();
    // _position.close();
    // _playerEventSubs?.cancel();
    // _sliderPosition.close();
    // _sliderTempPosition.close();
    // _isSliderMoving.close();
    // _duration.close();
    // _buffered.close();
    // _showControls.close();
    // _controlsLock.close();

    // playerStatus.close();
    // dataStatus.close();

    if (PlatformUtils.isDesktop && isAlwaysOnTop.value) {
      windowManager.setAlwaysOnTop(false);
    }

    _removeListeners();
    _positionListeners.clear();
    _statusListeners.clear();
    if (playerStatus.isPlaying) {
      WakelockPlus.disable();
    }
    if (kDebugMode) {
      debugPrint('dispose player');
    }
    _videoPlayerController?.dispose();
    _videoPlayerController = null;
    _videoController = null;
    _activeVideoContextKey = null;
    _instance = null;
    videoPlayerServiceHandler?.clear();
  }

  static void updatePlayCount() {
    if (_instance == null) return;
    if (_instance!._playerCount <= 1) {
      _instance!.dispose();
    } else {
      _instance!._playerCount -= 1;
    }
  }

  void setContinuePlayInBackground() {
    continuePlayInBackground.toggle();
    if (!tempPlayerConf) {
      setting.put(
        SettingBoxKey.continuePlayInBackground,
        continuePlayInBackground.value,
      );
    }
    // 关掉后台播放时，停止自动只听状态机
    if (!continuePlayInBackground.value) {
      onAutoAudioOnlySettingChanged();
    }
  }

  late final Map<String, ui.Image?> previewCache = {};
  LoadingState<VideoShotData>? videoShot;
  late final RxBool showPreview = false.obs;
  late final showSeekPreview = Pref.showSeekPreview;
  late final previewIndex = RxnInt();
  final RxBool showDesktopProgressFeedback = false.obs;
  final Rx<double?> desktopProgressHoverValue = Rx<double?>(null);
  final Rx<double?> desktopProgressPreviewValue = Rx<double?>(null);
  final RxInt progressPreviewSeconds = 0.obs;
  final RxInt desktopProgressPreviewLayoutVersion = 0.obs;
  bool _desktopProgressPointerInside = false;
  bool requireDesktopProgressHoverReenter = false;

  bool get _canUseSeekPreview =>
      !isFileSource && showSeekPreview && cid != null;

  void refreshDesktopProgressPreviewLayout() {
    desktopProgressPreviewLayoutVersion.value++;
  }

  double _progressValueFromDuration(Duration value) {
    if (durationInMilliseconds <= 0) {
      return 0.0;
    }
    return (value.inMilliseconds / durationInMilliseconds).clamp(0.0, 1.0);
  }

  void _setDesktopProgressPreviewState(Duration value) {
    final progressValue = _progressValueFromDuration(value);
    progressPreviewSeconds.value = value.inSeconds;
    desktopProgressHoverValue.value = progressValue;
    desktopProgressPreviewValue.value = progressValue;
  }

  void updateDesktopProgressPreviewFromDrag(Duration value) {
    if (!PlatformUtils.isDesktop) {
      return;
    }
    _setDesktopProgressPreviewState(value);
    showDesktopProgressFeedback.value = true;
    if (!isFileSource && showSeekPreview) {
      updatePreviewIndex(value.inSeconds);
    }
  }

  void onDesktopProgressDragStart(Duration value) {
    _desktopProgressPointerInside = true;
    requireDesktopProgressHoverReenter = false;
    updateDesktopProgressPreviewFromDrag(value);
  }

  void onDesktopProgressHoverStart(Duration value) {
    _desktopProgressPointerInside = true;
    if (controlsLock.value || isSeeking.value) {
      return;
    }
    if (requireDesktopProgressHoverReenter) {
      return;
    }
    _setDesktopProgressPreviewState(value);
    showDesktopProgressFeedback.value = true;
    if (!isFileSource && showSeekPreview) {
      updatePreviewIndex(value.inSeconds);
    }
  }

  void onDesktopProgressHoverUpdate(Duration value) {
    _desktopProgressPointerInside = true;
    if (controlsLock.value || isSeeking.value) {
      return;
    }
    if (requireDesktopProgressHoverReenter) {
      return;
    }
    _setDesktopProgressPreviewState(value);
    showDesktopProgressFeedback.value = true;
    if (!isFileSource && showSeekPreview) {
      updatePreviewIndex(value.inSeconds);
    }
  }

  void onDesktopProgressHoverEnd() {
    _desktopProgressPointerInside = false;
    requireDesktopProgressHoverReenter = false;
    if (!isSeeking.value) {
      hideDesktopProgressPreview();
    }
  }

  void hideDesktopProgressPreview() {
    showDesktopProgressFeedback.value = false;
    desktopProgressHoverValue.value = null;
    desktopProgressPreviewValue.value = null;
    if (showSeekPreview) {
      showPreview.value = false;
    }
  }

  void _setPreviewIndexFromShot(int seconds) {
    final shot = videoShot;
    if (shot case Success(:final response)) {
      previewIndex.value = max(
        0,
        (response.index.where((item) => item <= seconds).length - 2),
      );
    }
  }

  Future<void> ensureVideoShot() async {
    if (!_canUseSeekPreview) {
      return;
    }
    if (videoShot is Loading) {
      return;
    }
    if (videoShot case Success()) {
      return;
    }

    final requestBvid = bvid;
    final requestCid = cid!;
    videoShot = LoadingState.loading();
    final response = await VideoHttp.videoshot(
      bvid: requestBvid,
      cid: requestCid,
    );
    if (requestBvid != _bvid || requestCid != cid) {
      return;
    }

    videoShot = response;
    if (!showPreview.value) {
      return;
    }
    if (response case Success()) {
      _setPreviewIndexFromShot(progressPreviewSeconds.value);
    } else {
      showPreview.value = false;
      previewIndex.value = null;
    }
  }

  void updatePreviewIndex(int seconds) {
    if (!_canUseSeekPreview) {
      return;
    }
    showPreview.value = true;
    if (videoShot == null) {
      previewIndex.value = null;
      unawaited(ensureVideoShot());
      return;
    }
    if (videoShot is Loading) {
      previewIndex.value = null;
      return;
    }
    if (videoShot case Success()) {
      _setPreviewIndexFromShot(seconds);
    } else {
      showPreview.value = false;
      previewIndex.value = null;
    }
  }

  void _clearPreview() {
    showPreview.value = false;
    previewIndex.value = null;
    videoShot = null;
    for (final i in previewCache.values) {
      i?.dispose();
    }
    previewCache.clear();
  }

  Future<void> takeScreenshot() async {
    SmartDialog.showToast(uiTx('截图中'));
    final image = await videoPlayerController?.screenshot();
    if (image != null) {
      SmartDialog.showToast(uiTx('点击弹窗保存截图'));
      showExpressiveDialog(
        context: Get.context!,
        builder: (context) => GestureDetector(
          onTap: () async {
            final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
            if (bytes != null) {
              final time = DurationUtils.formatDuration(
                positionInMilliseconds / 1000,
              ).replaceAll(':', '-');
              ImageUtils.saveByteImg(
                bytes: bytes.buffer.asUint8List(),
                fileName: 'screenshot_${cid}_$time',
              );
            } else {
              SmartDialog.showToast(uiTx('保存失败'));
            }
            Get.back();
          },
          child: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: min(MediaQuery.widthOf(context) / 3, 350),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      width: 5,
                      color: ColorScheme.of(context).surface,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: RawImage(image: image),
                  ),
                ),
              ),
            ),
          ),
        ),
      ).whenComplete(image.dispose);
    } else {
      SmartDialog.showToast(uiTx('截图失败'));
    }
  }

  void onPopInvokedWithResult(
    bool didPop,
    Object? result, {
    bool pauseOnPop = true,
  }) {
    if (didPop) {
      if (pauseOnPop && playerStatus.isPlaying) {
        pause();
      }

      setPlayCallBack(null);

      if (Platform.isAndroid && _playerCount <= 1) {
        _disableAutoEnterPip();
        if (!setSystemBrightness) {
          ScreenBrightnessPlatform.instance.resetApplicationScreenBrightness();
        }
      }

      return;
    }

    if (controlsLock.value) {
      onLockControl(false);
      return;
    }
    if (isDesktopPip) {
      exitDesktopPip();
      return;
    }
    if (isFullScreen.value) {
      triggerFullScreen(status: false);
      return;
    }
    Get.back();
  }
}
