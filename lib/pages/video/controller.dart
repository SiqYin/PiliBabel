import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';

import 'dart:async';
import 'dart:convert' show jsonDecode, utf8;
import 'dart:io';
import 'dart:math' show Random, min;
import 'dart:ui';

import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/pair.dart';
import 'package:PiliPlus/common/widgets/progress_bar/segment_progress_bar.dart';
import 'package:PiliPlus/common/widgets/scaffold/mini_scaffold.dart';
import 'package:PiliPlus/grpc/bilibili/app/listener/v1.pbenum.dart'
    show PlaylistSource;
import 'package:PiliPlus/grpc/dm.dart';
import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/http/fav.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/user.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/common/account_type.dart';
import 'package:PiliPlus/models/common/list_order.dart';
import 'package:PiliPlus/models/common/sponsor_block/action_type.dart';
import 'package:PiliPlus/models/common/sponsor_block/post_segment_model.dart';
import 'package:PiliPlus/models/common/sponsor_block/segment_model.dart';
import 'package:PiliPlus/models/common/sponsor_block/segment_type.dart';
import 'package:PiliPlus/models/common/video/audio_quality.dart';
import 'package:PiliPlus/models/common/video/source_type.dart';
import 'package:PiliPlus/models/common/video/subtitle_pref_type.dart';
import 'package:PiliPlus/models/common/video/video_decode_type.dart';
import 'package:PiliPlus/models/common/video/video_quality.dart';
import 'package:PiliPlus/models/common/video/video_type.dart';
import 'package:PiliPlus/models/video/play/url.dart';
import 'package:PiliPlus/models_new/download/bili_download_entry_info.dart';
import 'package:PiliPlus/models_new/download/download_collection.dart';
import 'package:PiliPlus/models_new/download/playback_meta.dart';
import 'package:PiliPlus/models_new/media_list/media_list.dart';
import 'package:PiliPlus/models_new/pgc/pgc_info_model/result.dart';
import 'package:PiliPlus/models_new/sponsor_block/segment_item.dart';
import 'package:PiliPlus/models_new/video/video_detail/data.dart';
import 'package:PiliPlus/models_new/video/video_detail/episode.dart' as ugc;
import 'package:PiliPlus/models_new/video/video_detail/page.dart';
import 'package:PiliPlus/models_new/video/video_pbp/data.dart';
import 'package:PiliPlus/models_new/video/video_play_info/data.dart';
import 'package:PiliPlus/models_new/video/video_play_info/subtitle.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_translate_service.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_translation_proxy.dart';
import 'package:PiliPlus/models_new/video/video_stein_edgeinfo/data.dart';
import 'package:PiliPlus/pages/ai_chat/controller.dart';
import 'package:PiliPlus/pages/audio/view.dart';
import 'package:PiliPlus/pages/common/publish/publish_route.dart';
import 'package:PiliPlus/pages/search/widgets/search_text.dart';
import 'package:PiliPlus/pages/sponsor_block/block_mixin.dart';
import 'package:PiliPlus/pages/video/download_panel/view.dart';
import 'package:PiliPlus/pages/video/introduction/pgc/controller.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/controller.dart';
import 'package:PiliPlus/pages/video/medialist/view.dart';
import 'package:PiliPlus/pages/video/note/view.dart';
import 'package:PiliPlus/pages/video/post_panel/view.dart';
import 'package:PiliPlus/pages/video/send_danmaku/view.dart';
import 'package:PiliPlus/pages/video/widgets/header_control.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/plugin/pl_player/models/data_source.dart';
import 'package:PiliPlus/plugin/pl_player/models/fullscreen_layout.dart';
import 'package:PiliPlus/plugin/pl_player/models/heart_beat_type.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_status.dart';
import 'package:PiliPlus/plugin/pl_player/models/playback_resume.dart';
import 'package:PiliPlus/services/download/download_collection_service.dart';
import 'package:PiliPlus/services/download/download_service.dart';
import 'package:PiliPlus/services/local_history_service.dart';
import 'package:PiliPlus/services/pip_overlay_service.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_selection.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_playback_track.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_prefetch_policy.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_source_resolver.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_text_quality.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_translation_artifact.dart';
import 'package:PiliPlus/services/ui_translate/danmaku_pretranslate_service.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_translation_background_service.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_translation_coordinator.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_translation_job.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_video_key.dart';
import 'package:PiliPlus/services/ai_chat/ai_chat_service.dart';
import 'package:PiliPlus/utils/extension/iterable_ext.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/connectivity_utils.dart';
import 'package:PiliPlus/utils/danmaku_density_trend.dart';
import 'package:PiliPlus/utils/extension/context_ext.dart';
import 'package:PiliPlus/utils/extension/nested_scroll_ext.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/size_ext.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/play_url_prefetch.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:PiliPlus/utils/video_utils.dart';
import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart' show Options;
import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart'
    show ExtendedNestedScrollViewState;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter_volume_controller/flutter_volume_controller.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart' hide Subtitle;
import 'package:path/path.dart' as path;
import 'package:PiliPlus/pages/download/utils/audio_cache_quality.dart';
import 'package:PiliPlus/services/download/audio_cache_service.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/pages/download/utils/cache_target.dart';
import 'package:PiliPlus/services/download/local_download_service.dart';
import 'package:PiliPlus/common/design/design.dart';

typedef _SubtitlePrefetchTarget = ({
  String bvid,
  String videoKey,
  int cid,
  int? epId,
  int? seasonId,
  String targetLanguage,
  int chunkSize,
  int concurrency,
  int contextOverlap,
  List<SubtitleTranslationProxy> proxies,
});

typedef _SubtitleBufferUpdate = ({
  String trackId,
  int generation,
  bool canBuffer,
  SubtitleTranslationProgress progress,
});

class VideoDetailController extends GetxController
    with GetTickerProviderStateMixin, BlockMixin {
  /// 路由传参
  late final Map args;
  late String bvid;
  late int aid;
  late final RxInt cid;
  int? epId;
  int? seasonId;
  int? pgcType;
  late final String heroTag;
  late final RxString cover;

  // 视频类型 默认投稿视频
  late final VideoType videoType;
  @override
  late final isUgc = videoType == VideoType.ugc;
  VideoType? _actualVideoType;

  // 页面来源 稍后再看 收藏夹
  late bool isPlayAll;
  late SourceType sourceType;
  late BiliDownloadEntryInfo entry;
  late bool isFileSource;
  late ListOrder _listOrder = ListOrder.asc;
  ListOrder get listOrder => _listOrder;
  static final _random = Random();
  List<int> _shuffledPages = [];
  int _shufflePageIdx = 0;
  late final RxList<MediaListItemModel> mediaList = <MediaListItemModel>[].obs;
  late String watchLaterTitle;

  // 是否正在进入应用内小窗
  bool isEnteringPip = false;

  /// tabs相关配置
  late TabController tabCtr;

  // 请求返回的视频信息
  late PlayUrlModel data;
  final RxBool videoState = false.obs;

  /// 播放器配置 画质 音质 解码格式
  final Rxn<VideoQuality> currentVideoQa = Rxn<VideoQuality>();

  /// 当前音频轨音质。
  ///
  /// 3.7.0 的 HiRes 播放栏标识把它写成了**普通字段**却放进 `Obx` 读取：
  /// GetX 的 `Obx` 只要读不到任何 observable 就直接抛
  /// 「improper use of a GetX has been detected」，那个 `Obx` 一构建就抛异常，
  /// 于是 HiRes 标识从头到尾没显示过。改成 `Rxn` 后既能被 `Obx` 正确依赖，
  /// 也能在切轨后自动刷新。
  final Rxn<AudioQuality> currentAudioQa = Rxn<AudioQuality>();

  /// 当前条目可选的全部音频轨（用于判断「本视频是否真的有 HiRes 音轨」）。
  List<AudioItem> get audioTracks => data.dash?.audio ?? const <AudioItem>[];

  /// 本条视频是否有 HiRes 无损音轨。**没有就绝不渲染播放栏那个标识。**
  ///
  /// 必须是 observable。`data` 在换集 / 切相关视频时会被整体替换，而 `data`
  /// 本身不是 Rx：写成读 `data` 的普通 getter 时，`Obx` 只订阅到
  /// `currentAudioQa`，而两条视频的当前音质常常是同一档（值没变 → 不重建），
  /// 标识就一直沿用**上一条视频**的结论：上一条有 HiRes、这一条没有，
  /// 标识赖着不走（3.8.11 用户报的就是这个）。改成 RxBool 并在 `data`
  /// 赋值后立刻刷新，标识与「本条视频的音质列表里有没有 Hi-Res」严格同步。
  final RxBool hasHiResAudioTrack = false.obs;

  /// 按当前 `data` 重新判定一次 HiRes 可用性。**`data` 每次被替换都要调。**
  ///
  /// 用 `maybeFromCode` 而不是 `fromCode`：B 站随时可能下发新的音质 code，
  /// 播放栏构建路径上遇到未知码必须安静跳过，不能整个崩掉。
  void _refreshHiResAvailability() {
    var has = false;
    try {
      has = audioTracks.any(
        (item) => AudioQuality.maybeFromCode(item.id)?.isHiRes == true,
      );
    } catch (_) {
      // `data` 还没准备好（late 未初始化）时按「没有」处理，等下次刷新。
      has = false;
    }
    if (hasHiResAudioTrack.value != has) {
      hasHiResAudioTrack.value = has;
    }
  }

  /// 旋转角度按 90° 累加（桌面端菜单用，上游 9378093b0）。
  int calcRotate(int value) =>
      (plPlayerController.videoRotate.value + value) % 360;
  set rotate(int value) => plPlayerController.setRotate(value);

  /// 切到指定音质：换 audioUrl 并重开播放器，位置保持不变。
  ///
  /// 复用 `updatePlayer()`（它按 `currentAudioQa` 选轨并 `playerInit`），
  /// 所以只需先写好新音质。**不写回设置**：HiRes 开关是「本条视频当场切换」，
  /// 不该把 `defaultAudioQa` 永久改成 HiRes 或永久降档。
  void _applyAudioQuality(AudioQuality qa) {
    if (currentAudioQa.value == qa) return;
    currentAudioQa.value = qa;
    plPlayerController.cacheAudioQa = qa.code;
    updatePlayer();
  }

  /// 播放栏 HiRes 标识的点按行为：亮 ↔ 灭。
  ///
  /// * 当前是 HiRes → 熄灭，落到「HiRes 以下的下一档最高」，弹「HiRes 音质已关闭」；
  /// * 当前不是 HiRes → 点亮，切回 HiRes，弹「HiRes 音质已开启」。
  ///
  /// 两条弹窗文案走 `uiTx`，因此自动进 AI 翻译队列并被预翻译覆盖。
  void toggleHiResAudio() {
    // 点按前再判一次：切集后 `data` 已经换了，别拿上一条视频的结论去切。
    _refreshHiResAvailability();
    if (!hasHiResAudioTrack.value) return;
    final current = currentAudioQa.value;
    if (current?.isHiRes == true) {
      // 降档：优先选“真实存在于本条视频里”的最高非 HiRes 轨。
      final fallback = audioTracks
          .map((item) => AudioQuality.maybeFromCode(item.id))
          .whereType<AudioQuality>()
          .where((qa) => !qa.isHiRes)
          .fold<AudioQuality?>(null, (best, qa) {
            if (best == null || qa.rank > best.rank) return qa;
            return best;
          });
      // 没有别的轨可降时，退回按 rank 推导的下一档（至少不会又是一条 HiRes）。
      _applyAudioQuality(fallback ?? current!.nextLower);
      SmartDialog.showToast(uiTx('HiRes 音质已关闭'));
    } else {
      _applyAudioQuality(AudioQuality.hiRes);
      SmartDialog.showToast(uiTx('HiRes 音质已开启'));
    }
  }

  late VideoDecodeFormatType currentDecodeFormats;

  // 是否开始自动播放 存在多p的情况下，第二p需要为true
  final RxBool _autoPlay = Pref.autoPlayEnable.obs;

  final videoPlayerKey = GlobalKey();
  final childKey = GlobalKey<MiniScaffoldState>();

  PlPlayerController plPlayerController = PlPlayerController.getInstance()
    ..brightness.value = -1;
  bool get setSystemBrightness => plPlayerController.setSystemBrightness;
  bool get removeSafeArea => plPlayerController.removeSafeArea;
  double get uiScale => plPlayerController.uiScale;

  late VideoItem firstVideo;
  String? videoUrl;
  String? audioUrl;

  /// B 站下发的全部已签名候选线路（播放停摆时按序换线；不改写主机）
  List<String> videoUrlCandidates = const [];
  List<String> audioUrlCandidates = const [];
  Duration? defaultST;
  PlaybackResume _playbackResume = PlaybackResume();
  Future<LoadingState<PlayInfoData>>? _playInfoFuture;
  int? _playInfoMid;
  bool _initialProgressSelected = false;
  Duration? playedTime;
  bool _acceptingAudioSync = false;
  Duration? _pendingAudioSyncPosition;

  void syncPositionFromAudio(Duration position) {
    if (!_acceptingAudioSync) return;
    playedTime = position;
    _pendingAudioSyncPosition = position;
    _playbackResume.cancel();
  }

  Duration? consumePendingAudioSyncPosition() {
    _acceptingAudioSync = false;
    final pos = _pendingAudioSyncPosition;
    _pendingAudioSyncPosition = null;
    return pos;
  }
  String get playedTimePos {
    final pos = playedTime?.inMilliseconds;
    return pos == null || pos == 0 ? '' : '?t=${pos / 1000}';
  }

  // 亮度
  double? brightness;

  late final headerCtrKey = GlobalKey<TimeBatteryMixin>();

  Box setting = GStorage.setting;

  // 预设的解码格式
  late List<VideoDecodeFormatType> preferCodecs = Pref.preferCodecs;

  bool get showReply => isFileSource
      ? false
      : isUgc
      ? plPlayerController.showVideoReply
      : plPlayerController.showBangumiReply;

  bool get showRelatedVideo =>
      isFileSource ? false : plPlayerController.showRelatedVideo;

  ScrollController? introScrollCtr;
  ScrollController get effectiveIntroScrollCtr =>
      introScrollCtr ??= ScrollController();

  int? seasonCid;
  late final RxInt seasonIndex = 0.obs;

  PlayerStatus? playerStatus;

  late final scrollKey = GlobalKey<ExtendedNestedScrollViewState>();
  late final RxBool isVertical;
  late final RxDouble scrollRatio = 0.0.obs;

  ScrollController? _scrollCtr;
  ScrollController get scrollCtr => _scrollCtr ??= ScrollController();

  late bool isExpanding = false;
  late bool isCollapsing = false;

  late double minVideoHeight;
  late double maxVideoHeight;
  late double videoHeight;
  late double animHeight;

  AnimationController? animController;
  AnimationController get animationController =>
      animController ??= (AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 200),
      )..addListener(_animListener));

  void refreshPage() {
    scrollKey.currentState?.refresh();
  }

  void _animListener() {
    if (animationController.isForwardOrCompleted) {
      _calcAnimHeight();
      refreshPage();
    }
  }

  void _calcAnimHeight() {
    if (isExpanding) {
      animHeight = clampDouble(
        videoHeight * animationController.value,
        kToolbarHeight,
        videoHeight,
      );
    } else if (isCollapsing) {
      animHeight = clampDouble(
        maxVideoHeight -
            (maxVideoHeight - minVideoHeight) * animationController.value,
        minVideoHeight,
        maxVideoHeight,
      );
    }
  }

  void animToTop() {
    scrollKey.currentState?.animToTop();
  }

  bool _needAnimOnDimensionChanged(bool isVertical) {
    if (isFullScreen) {
      if (PlatformUtils.isMobile) {
        plPlayerController.changeOrientation(isVertical: isVertical);
      }
      return false;
    }
    return true;
  }

  @pragma('vm:notify-debugger-on-exception')
  void _setVideoHeight() {
    try {
      var width = firstVideo.width;
      var height = firstVideo.height;
      if (width == null || height == null) {
        if (isUgc && !isFileSource) {
          final ugcIntroCtr = Get.find<UgcIntroController>(tag: heroTag);
          final cid = this.cid.value;
          final part = ugcIntroCtr.videoDetail.value.pages?.firstWhereOrNull(
            (e) => e.cid == cid,
          );
          if (part != null) {
            final dimension = part.dimension!;
            width = dimension.width!;
            height = dimension.height!;
          } else {
            return;
          }
        } else {
          return;
        }
      }
      final isVertical = height > width;
      if (_scrollCtr?.hasClients != true) {
        videoHeight = isVertical ? maxVideoHeight : minVideoHeight;
        if (this.isVertical.value != isVertical) {
          this.isVertical.value = isVertical;
          _needAnimOnDimensionChanged(isVertical);
        }
        return;
      }
      if (this.isVertical.value != isVertical) {
        this.isVertical.value = isVertical;
        double videoHeight = isVertical ? maxVideoHeight : minVideoHeight;
        if (this.videoHeight != videoHeight) {
          if (videoHeight > this.videoHeight) {
            // current minVideoHeight
            if (_needAnimOnDimensionChanged(isVertical)) {
              isExpanding = true;
              animationController.forward(
                from: (minVideoHeight - scrollCtr.offset) / maxVideoHeight,
              );
            }
            this.videoHeight = maxVideoHeight;
          } else {
            // current maxVideoHeight
            final currentHeight = (maxVideoHeight - scrollCtr.offset)
                .toPrecision(2);
            double minVideoHeightPrecise = minVideoHeight.toPrecision(2);
            if (currentHeight == minVideoHeightPrecise) {
              this.videoHeight = minVideoHeight;
              if (_needAnimOnDimensionChanged(isVertical)) {
                isExpanding = true;
                animationController.forward(from: 1);
              }
            } else if (currentHeight < minVideoHeightPrecise) {
              // expand
              if (_needAnimOnDimensionChanged(isVertical)) {
                isExpanding = true;
                animationController.forward(
                  from: currentHeight / minVideoHeight,
                );
              }
              this.videoHeight = minVideoHeight;
            } else {
              // collapse
              if (_needAnimOnDimensionChanged(isVertical)) {
                isCollapsing = true;
                animationController.forward(
                  from: scrollCtr.offset / (maxVideoHeight - minVideoHeight),
                );
              }
              this.videoHeight = minVideoHeight;
            }
          }
        }
      } else {
        if (scrollCtr.offset != 0) {
          isExpanding = true;
          animationController.forward(from: 1 - scrollCtr.offset / videoHeight);
        }
      }
    } catch (_) {}
  }

  final isLoginVideo = Accounts.get(AccountType.video).isLogin;

  late final watchProgress = GStorage.watchProgress;
  void cacheLocalProgress() {
    final collectionService = Get.find<DownloadCollectionService>();
    if (plPlayerController.playerStatus.isCompleted) {
      unawaited(watchProgress.put(cid.value.toString(), entry.totalTimeMilli));
      unawaited(collectionService.clearLastLocalPlayedIfCid(cid.value));
    } else if (playedTime case final playedTime?) {
      final progressMs = playedTime.inMilliseconds;
      unawaited(watchProgress.put(cid.value.toString(), progressMs));
      unawaited(
        collectionService.updateLastLocalPlayed(
          entry: entry,
          progressMs: progressMs,
          playContext:
              DownloadVideoPlayContext.fromArguments(args) ??
              const DownloadVideoPlayContext.all(),
        ),
      );
    }
  }

  void initFileSource(BiliDownloadEntryInfo entry, {bool isInit = true}) {
    this.entry = entry;
    firstVideo = VideoItem(
      id: entry.preferedVideoQuality,
      quality: VideoQuality.fromCode(entry.preferedVideoQuality),
      width: entry.ep?.width ?? entry.pageData?.width ?? 1,
      height: entry.ep?.height ?? entry.pageData?.height ?? 1,
    );
    if (watchProgress.get(cid.value.toString()) case final int progress?) {
      if (progress <= 0 || progress >= entry.totalTimeMilli - 400) {
        defaultST = null;
      } else {
        defaultST = Duration(milliseconds: progress);
      }
    } else {
      defaultST = null;
    }
    data = PlayUrlModel(timeLength: entry.totalTimeMilli);
    _refreshHiResAvailability();
    _setVideoHeight();
  }

  /// 注册全屏画质切换回调。
  /// 必须在 onInit 和 didPopNext 中调用，因为 PlPlayerController 是单例，
  /// 新视频页面的 onInit 会覆盖回调为新 controller 的闭包，返回后需重新注册。
  void setupFullScreenQualitySwitch() {
    plPlayerController.onFullScreenChanged = (bool fs) async {
      if (!fs || plPlayerController.isLive) return;
      if (isQuerying) return;
      PlayUrlModel data;
      try {
        data = this.data;
      } catch (_) {
        return;
      }
      if (data.dash == null) return;
      final halfScreenQa = Pref.defaultVideoQaHalfScreen;
      if (halfScreenQa == null) return;
      final isWiFi = await ConnectivityUtils.isWiFi;
      final fsQa = isWiFi ? Pref.defaultVideoQa : Pref.defaultVideoQaCellular;
      final curHighestVideoQa = data.dash!.video!.first.quality.code;
      int targetQa = curHighestVideoQa;
      if (data.acceptQuality?.isNotEmpty == true && fsQa <= curHighestVideoQa) {
        targetQa = data.acceptQuality!.findClosestTarget(
          (e) => e <= fsQa,
          (a, b) => a > b ? a : b,
        );
      }
      // 只升不降：目标 ≤ 当前则跳过切换，保留（可能是手动选择的）当前画质，
      // 避免进全屏降档重载闪屏。半屏/全屏预设回落到同一可用画质时也走此分支。
      final curQa = currentVideoQa.value?.code;
      if (curQa != null && targetQa <= curQa) {
        plPlayerController.cacheVideoQa = curQa;
        return;
      }
      plPlayerController.cacheVideoQa = targetQa;
      currentVideoQa.value = VideoQuality.fromCode(targetQa);
      updatePlayer();
    };
  }

  /// 播放器内手动切换画质的持久化路由：在哪个场景改就写哪个场景的设置
  /// （docs/adr/0002）。桌面端无半屏/蜂窝概念，固定写全屏默认画质；
  /// 半屏为「跟随」时与全屏同值，写当前网络的全屏画质。
  Future<void> persistVideoQa(int quality) async {
    if (plPlayerController.tempPlayerConf) {
      return;
    }
    final String key;
    if (!PlatformUtils.isMobile) {
      key = SettingBoxKey.defaultVideoQa;
    } else if (!plPlayerController.isFullScreen.value &&
        Pref.defaultVideoQaHalfScreen != null) {
      key = SettingBoxKey.defaultVideoQaHalfScreen;
    } else {
      key = await ConnectivityUtils.isWiFi
          ? SettingBoxKey.defaultVideoQa
          : SettingBoxKey.defaultVideoQaCellular;
    }
    GStorage.setting.put(key, quality);
  }

  late final PlayerInitCallback _needsPlayerInitCallback =
      _handleNeedsPlayerInit;

  Future<void> _handleNeedsPlayerInit() async {
    if (plPlayerController.isCurrentVideoSource(bvid: bvid, cid: cid.value)) {
      playedTime = plPlayerController.videoPlayerController?.state.position;
    }
    await playerInit();
  }

  /// 绑定或恢复播放器单例的重初始化兜底回调（供自动只听第三层恢复使用）。
  /// PlPlayerController 为全局单例，需在 onInit、从小窗恢复及 didPopNext 时重绑。
  void bindNeedsPlayerInit() {
    plPlayerController.onNeedsPlayerInit = _needsPlayerInitCallback;
  }

  void _unbindNeedsPlayerInitIfOwned() {
    if (identical(
      plPlayerController.onNeedsPlayerInit,
      _needsPlayerInitCallback,
    )) {
      plPlayerController.onNeedsPlayerInit = null;
    }
  }

  @override
  void onInit() {
    super.onInit();
    plPlayerController.resumeFromAudioPage();
    args = Get.arguments;
    bindNeedsPlayerInit();
    plPlayerController.onNeedLowerQuality = tryLowerQuality;
    plPlayerController.onNeedRestoreQuality = tryRestoreQuality;
    plPlayerController.describeNextLowerQuality = _describeNextLowerQuality;

    // 开启新视频时，如果存在前代播放器的应用内小窗，则按播放上下文决定是否重置旧状态
    // 避免不同视频/分P之间 SponsorBlock 片段状态污染，同时保留同上下文无缝恢复能力
    if (PipOverlayService.isInPipMode) {
      if (kDebugMode) {
        debugPrint(
          '[VideoDetailController] Active PiP detected, closing before new video initialization with context-aware reset',
        );
      }
      PipOverlayService.stopPip(
        immediate: true,
        targetContextKey: PipOverlayService.contextKeyFromArgs(args),
      );
      // 同步清理旧视频的 SponsorBlock 状态，避免污染新视频
      // 不能放在 stopPip 里异步执行，否则会与新视频初始化竞态
      resetBlock();
    }

    videoType = args['videoType'];
    if (videoType == VideoType.pgc) {
      if (!isLoginVideo) {
        _actualVideoType = VideoType.ugc;
      }
    } else if (args['pgcApi'] == true) {
      _actualVideoType = VideoType.pgc;
    }

    bvid = args['bvid'];
    aid = args['aid'];
    cid = RxInt(args['cid']);
    epId = args['epId'];
    seasonId = args['seasonId'];
    pgcType = args['pgcType'];
    heroTag = args['heroTag'];
    cover = RxString(args['cover'] ?? '');
    isVertical = RxBool(args['isVertical'] ?? false);

    sourceType = args['sourceType'] ?? SourceType.normal;
    isFileSource = sourceType == SourceType.file;
    isPlayAll = sourceType != SourceType.normal && !isFileSource;
    if (isFileSource) {
      initFileSource(args['entry']);
    } else if (isPlayAll) {
      watchLaterTitle = args['favTitle'];
      _listOrder = args['desc'] == true ? ListOrder.desc : ListOrder.asc;
      getMediaList();
    }

    tabCtr = TabController(
      length: 2,
      vsync: this,
      initialIndex: Pref.defaultShowComment ? 1 : 0,
    );

    // 进入全屏时切换到全屏默认画质
    if (PlatformUtils.isMobile) {
      setupFullScreenQualitySwitch();
    }

    _autoStartSubtitleTranslation();
    _autoStartDanmakuTranslation();
  }

  /// 点开视频就相当于按了一次封面上的「翻译字幕」：视频在加载，字幕在后台先翻。
  ///
  /// 以前只有封面角落那个按钮能启动翻译，用户在播放页只能干等或退出重进。
  /// 这里在拿到 bvid/aid/cid 的那一刻就排队，用户看到画面时译文往往已经就绪。
  ///
  /// * [SubtitleTranslateService.needed] 为 false（没开 AI 翻译，或目标语言就是
  ///   简体中文）时直接返回 —— 没有可翻的东西，不该白跑一趟网络；
  /// * `includeCollection: false`：只翻当前这一集/这一 P。整季批量仍然留给封面
  ///   上那个按钮，避免「随手点开一集」就把整个合集塞进后台队列；
  /// * 服务内部按 `videoKey/cid/语言` 去重，重复进同一个视频不会重复请求。
  /// 字幕状态/产物/缓存共用的视频身份键。
  ///
  /// 以前自动预翻译用 `ep<epId>`，播放页其余 8 处查询、重翻、删除译文、
  /// 产物注册却一律用 `bvid`（番剧是空串），两边对不上：后台翻完了播放页
  /// 还显示没开始，重翻又另起一个任务。全部统一到 [subtitleVideoKeyFor]。
  String get _subtitleVideoKey => subtitleVideoKeyFor(
    bvid: bvid,
    aid: aid > 0 ? aid : null,
    epId: epId,
    seasonId: seasonId,
  );

  /// 点进视频时预计的起播秒数（续播 / 从指定时间戳进入）。
  ///
  /// `args['progress']` 是路由传入的毫秒时间戳，`playedTime` 是上次播放位置。
  /// 播放器真正 seek 发生在取流之后，这里只能读入口参数；拿不到就返回 0，
  /// 与「从头发」完全同义。
  int get _entryStartPositionSeconds {
    final progress = args['progress'];
    final fromArgs = progress is num
        ? progress.toInt()
        : int.tryParse('${progress ?? ''}') ?? 0;
    if (fromArgs > 0) return fromArgs ~/ 1000;
    final fromPlayedTime = playedTime?.inMilliseconds ?? 0;
    return fromPlayedTime > 0 ? fromPlayedTime ~/ 1000 : 0;
  }

  void _autoStartSubtitleTranslation() {
    if (isFileSource || !SubtitleTranslateService.needed) return;
    // 3.8.8：用户可以把「点开视频自动预翻译字幕」关掉（默认开）。
    // 关掉后自动这一层不再启动，手动点封面/播放页的「翻译字幕」照常可用。
    if (!Pref.uiTranslateAutoSubtitle) return;
    final resolvedBvid = bvid.isEmpty ? null : bvid;
    final resolvedAid = aid > 0 ? aid : null;
    final key = _subtitleVideoKey;
    // 四级编号都没有时不要启动：以前会退化成 '$aid'（'0'），让所有这类
    // 视频共用一个状态键，后台任务也必然失败。
    if (key.isEmpty) return;
    unawaited(
      SubtitleTranslationBackgroundService.start(
        videoKey: key,
        bvid: resolvedBvid,
        aid: resolvedAid,
        cid: cid.value > 0 ? cid.value : null,
        epId: epId,
        seasonId: seasonId,
        // 续播 / 指定时间戳进入时按该位置排队；从头发则仍是 0，行为不变。
        startPositionSeconds: _entryStartPositionSeconds,
        // 合集批量留给封面按钮，这里只处理点开的这一集。
        includeCollection: false,
      ),
    );
  }

  /// 点开视频同样自动预翻译弹幕：与字幕同口径（只这一集、按身份键去重）。
  /// 弹幕分段/时长由服务内部自行解析，拿不到就静默放弃，绝不打扰播放。
  void _autoStartDanmakuTranslation() {
    if (isFileSource || !DanmakuPretranslateService.needed) return;
    // 3.8.8：用户可以把「点开视频自动预翻译弹幕」关掉（默认开）。
    // 关掉后自动这一层不再启动；弹幕面板打开时仍会照常翻译（那是弹幕翻译本身）。
    if (!Pref.uiTranslateAutoDanmaku) return;
    final key = _subtitleVideoKey;
    if (key.isEmpty) return;
    DanmakuPretranslateService.start(
      videoKey: key,
      bvid: bvid.isEmpty ? null : bvid,
      aid: aid > 0 ? aid : null,
      cid: cid.value > 0 ? cid.value : null,
      epId: epId,
      seasonId: seasonId,
    );
  }

  Future<void> getMediaList({
    bool isReverse = false,
    bool isLoadPrevious = false,
    int? pn,
  }) async {
    final count = args['count'];
    if (!isReverse && !isLoadPrevious) {
      if (_listOrder.isShuffle && pn == null) {
        // shuffle mode load-more: use next page from shuffled sequence
        pn = _nextShufflePage();
        if (pn == null) return;
      } else if (count != null && mediaList.length >= count) {
        return;
      }
    }
    final isShufflePn = pn != null;
    final res = await UserHttp.getMediaList(
      type: args['mediaType'] ?? sourceType.mediaType,
      bizId: args['mediaId'] ?? -1,
      ps: 20,
      direction: isLoadPrevious ? true : false,
      pn: pn,
      oid: isShufflePn
          ? null
          : isReverse
          ? null
          : mediaList.isEmpty
          ? args['isContinuePlaying'] == true
                ? args['oid']
                : null
          : isLoadPrevious
          ? mediaList.first.aid
          : mediaList.last.aid,
      otype: isShufflePn
          ? null
          : isReverse
          ? null
          : mediaList.isEmpty
          ? null
          : isLoadPrevious
          ? mediaList.first.type
          : mediaList.last.type,
      desc: _listOrder.isDesc,
      sortField: args['sortField'] ?? 1,
      withCurrent: mediaList.isEmpty && args['isContinuePlaying'] == true
          ? true
          : false,
    );
    if (res case Success(:final response)) {
      if (response.mediaList.isNotEmpty) {
        if (isReverse) {
          mediaList.value = response.mediaList;
          if (_listOrder.isShuffle) {
            mediaList.shuffle();
          }
          for (final item in mediaList) {
            if (item.cid != null) {
              try {
                Get.find<UgcIntroController>(
                  tag: heroTag,
                ).onChangeEpisode(item);
              } catch (_) {}
              break;
            }
          }
        } else if (isLoadPrevious) {
          mediaList.insertAll(0, response.mediaList);
        } else if (_listOrder.isShuffle) {
          _shuffleInsert(response.mediaList);
        } else {
          mediaList.addAll(response.mediaList);
        }
      }
    } else {
      res.toast();
    }
  }

  void _shuffleInsert(List<MediaListItemModel> newItems) {
    if (newItems.isEmpty) return;
    final currentIdx = mediaList.indexWhere((e) => e.bvid == bvid);
    final insertStart = currentIdx < 0 ? 0 : currentIdx + 1;
    // Positions: insertStart..mediaList.length (inclusive, "append" is valid)
    final available = mediaList.length - insertStart + 1;
    final pickCount = newItems.length.clamp(0, available);
    final range = List.generate(available, (i) => insertStart + i);
    // Fisher-Yates partial shuffle for unique positions
    for (int i = 0; i < pickCount; i++) {
      final j = i + _random.nextInt(range.length - i);
      final temp = range[i];
      range[i] = range[j];
      range[j] = temp;
    }
    final positions = range.sublist(0, pickCount)..sort();
    // Insert back-to-front to preserve earlier indices
    for (int i = pickCount - 1; i >= 0; i--) {
      mediaList.insert(positions[i], newItems[i]);
    }
  }

  void _initShufflePages() {
    final count = args['count'];
    if (count == null || count <= 0) {
      _shuffledPages = [1];
      _shufflePageIdx = 0;
      return;
    }
    final totalPages = (count / 20).ceil();
    _shuffledPages = List.generate(totalPages, (i) => i + 1);
    _shuffledPages.shuffle(_random);
    // Ensure first page has enough items to trigger load-more
    final firstPageLastItem = count - (totalPages - 1) * 20;
    if (_shuffledPages[0] == totalPages && firstPageLastItem < 2) {
      for (int i = 1; i < _shuffledPages.length; i++) {
        if (_shuffledPages[i] != totalPages) {
          final temp = _shuffledPages[0];
          _shuffledPages[0] = _shuffledPages[i];
          _shuffledPages[i] = temp;
          break;
        }
      }
    }
    _shufflePageIdx = 0;
  }

  int? _nextShufflePage() {
    if (_shufflePageIdx >= _shuffledPages.length) return null;
    return _shuffledPages[_shufflePageIdx++];
  }

  // 稍后再看面板展开
  void showMediaListPanel(BuildContext context) {
    if (mediaList.isNotEmpty) {
      Widget panel() => MediaListPanel(
        mediaList: mediaList,
        onChangeEpisode: (episode, {bool manual = false}) async {
          try {
            return await Get.find<UgcIntroController>(
              tag: heroTag,
            ).onChangeEpisode(episode, manual: manual);
          } catch (_) {}
          return false;
        },
        panelTitle: watchLaterTitle,
        bvid: bvid,
        count: args['count'],
        loadMoreMedia: getMediaList,
        listOrder: _listOrder,
        onReverse: () {
          _listOrder = _listOrder.next;
          if (_listOrder.isShuffle) {
            _initShufflePages();
            final pn = _nextShufflePage();
            getMediaList(isReverse: true, pn: pn);
          } else {
            _shuffledPages = [];
            _shufflePageIdx = 0;
            getMediaList(isReverse: true);
          }
        },
        loadPrevious: args['isContinuePlaying'] == true
            ? () => getMediaList(isLoadPrevious: true)
            : null,
        onDelete:
            sourceType == SourceType.watchLater ||
                (sourceType == SourceType.fav && args['isOwner'] == true)
            ? (item, index) async {
                if (sourceType == SourceType.watchLater) {
                  final res = await UserHttp.toViewDel(
                    aids: item.aid.toString(),
                  );
                  if (res.isSuccess) {
                    mediaList.removeAt(index);
                  }
                } else {
                  final res = await FavHttp.favVideo(
                    resources: '${item.aid}:${item.type}',
                    delIds: '${args['mediaId']}',
                  );
                  if (res.isSuccess) {
                    mediaList.removeAt(index);
                    SmartDialog.showToast(uiTx('取消收藏'));
                  } else {
                    res.toast();
                  }
                }
              }
            : null,
      );
      if (plPlayerController.isFullScreen.value || showVideoSheet) {
        PageUtils.showVideoBottomSheet(
          context,
          child: plPlayerController.darkVideoPage
              ? Theme(data: ThemeUtils.darkTheme, child: panel())
              : panel(),
        );
      } else {
        childKey.currentState?.showBottomSheet(
          constraints: const BoxConstraints(),
          (context) => panel(),
        );
      }
    } else {
      getMediaList();
    }
  }

  bool isPortrait = true;

  bool get horizontalScreen => plPlayerController.horizontalScreen;

  bool get showVideoSheet =>
      (!horizontalScreen && !isPortrait) || plPlayerController.isDesktopPip;

  @override
  late final RxString videoLabel = ''.obs;
  @override
  int? get timeLength => data.timeLength;
  @override
  BlockConfigMixin get blockConfig => plPlayerController;
  @override
  Player? get player => plPlayerController.videoPlayerController;
  @override
  bool get isFullScreen => plPlayerController.isFullScreen.value;
  @override
  bool get autoPlay => _autoPlay.value;
  set autoPlay(bool value) => _autoPlay.value = value;
  @override
  bool get preInitPlayer => plPlayerController.preInitPlayer;
  @override
  int get currPosInMilliseconds =>
      defaultST?.inMilliseconds ?? plPlayerController.positionInMilliseconds;
  @override
  Future<void> seekTo(
    Duration duration, {
    required bool isSeek,
    bool userInitiated = true,
  }) =>
      plPlayerController.seekTo(
        duration,
        isSeek: isSeek,
        userInitiated: userInitiated,
      );

  @override
  bool get canAutoSkip =>
      !plPlayerController.processing && !_playbackResume.hasUserTarget;

  @override
  Widget buildItem(Object item, Animation<double> animation) {
    final theme = ThemeUtils.theme;
    return Align(
      alignment: Alignment.centerLeft,
      child: SlideTransition(
        position: animation.drive(
          Tween<Offset>(
            begin: const Offset(-1.0, 0.0),
            end: Offset.zero,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: GestureDetector(
            onHorizontalDragUpdate: (DragUpdateDetails details) {
              if (details.delta.dx < 0) {
                onRemoveItem(listData.indexOf(item), item);
              }
            },
            child: SearchText(
              bgColor: theme.colorScheme.secondaryContainer.withValues(
                alpha: 0.8,
              ),
              textColor: theme.colorScheme.onSecondaryContainer,
              padding: const .symmetric(horizontal: 8, vertical: 4),
              fontSize: 14,
              text: item is SegmentModel
                  ? uiTxP('跳过: {0}', [item.shortTitle])
                  : uiTxP('上次看到第{0}P，点击跳转', [(item as int) + 1]),
              onTap: (_) {
                if (item is int) {
                  try {
                    UgcIntroController ugcIntroController =
                        Get.find<UgcIntroController>(tag: heroTag);
                    Part part =
                        ugcIntroController.videoDetail.value.pages![item];
                    ugcIntroController.onChangeEpisode(part);
                    SmartDialog.showToast(uiTxP('已跳至第{0}P', [item + 1]));
                  } catch (e) {
                    if (kDebugMode) debugPrint('$e');
                    SmartDialog.showToast(uiTx('跳转失败'));
                  }
                  onRemoveItem(listData.indexOf(item), item);
                } else if (item is SegmentModel) {
                  onSkip(item, isSeek: false);
                  onRemoveItem(listData.indexOf(item), item);
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  ({int mode, int fontSize, Color color})? dmConfig;
  String? savedDanmaku;

  /// 发送弹幕
  Future<void> showShootDanmakuSheet() async {
    if (plPlayerController.dmState.contains(cid.value)) {
      SmartDialog.showToast(uiTx('UP主已关闭弹幕'));
      return;
    }
    final isPlaying =
        _autoPlay.value && plPlayerController.playerStatus.isPlaying;
    if (isPlaying) {
      await plPlayerController.pause();
    }
    await Get.key.currentState!.push(
      PublishRoute(
        pageBuilder: (buildContext, animation, secondaryAnimation) {
          final child = SendDanmakuPanel(
            cid: cid.value,
            bvid: bvid,
            progress: plPlayerController.positionInMilliseconds,
            initialValue: savedDanmaku,
            onSave: (danmaku) => savedDanmaku = danmaku,
            onSuccess: (danmakuModel) {
              savedDanmaku = null;
              plPlayerController.danmakuController?.addDanmaku(danmakuModel);
            },
            dmConfig: dmConfig,
            onSaveDmConfig: (dmConfig) => this.dmConfig = dmConfig,
          );
          if (plPlayerController.darkVideoPage) {
            return Theme(data: ThemeUtils.darkTheme, child: child);
          }
          return child;
        },
      ),
    );
    if (isPlaying) {
      plPlayerController.play();
    }
  }

  /// 直链取用方式。
  ///
  /// 官方 APP 同源直链（gRPC `PlayView`）**不改写主机**——直链签名与主机、请求
  /// 指纹三者绑定，改写主机必被 403（v0.1.8 教训），所以 CDN 设置里的"指定节点"
  /// 对点播直链不生效（仍对直播、下载生效）。
  ///
  /// 但会按**线路地区**在 B 站已下发的候选里挑：海外用户优先挑海外/Akamai 地址。
  /// 这不是改写主机，只是换用列表里另一条 B 站已签好的地址；不这么做的话第一条
  /// 常是大陆镜像，对境外限速严重 —— 表现为视频流被饿死、画面卡住而声音照常。
  /// Web 直链沿用原有的线路挑选逻辑。
  String _pickUrl(Iterable<String> urls, {bool isAudio = false}) {
    return VideoUtils.getCdnUrl(
      urls,
      isAudio: isAudio,
      nativeOrder: data.isAppSource,
      excludeHosts: VideoUtils.badHosts,
    );
  }

  VideoItem findVideoByQa(int qa, {bool setCodecs = false}) {
    /// 根据currentVideoQa和currentDecodeFormats 重新设置videoUrl
    final allVideos = data.dash!.video!;
    final videoList = allVideos.where((i) => i.id == qa).toList();

    if (videoList.isEmpty) {
      final fallback = allVideos.first;
      currentVideoQa.value = VideoQuality.fromCode(fallback.id);
      return fallback;
    }

    final currentCodes = currentDecodeFormats.codes;
    VideoItem? bestVideo;
    int bestIndex = preferCodecs.length;
    for (final video in videoList) {
      final codecs = video.codecs!;
      if (currentCodes.any(codecs.startsWith)) {
        return video;
      }
      for (int i = 0; i < bestIndex; i++) {
        if (preferCodecs[i].codes.any(codecs.startsWith)) {
          bestIndex = i;
          bestVideo = video;
          break;
        }
      }
    }

    if (setCodecs) {
      if (bestIndex < preferCodecs.length) {
        currentDecodeFormats = preferCodecs[bestIndex];
      } else {
        currentDecodeFormats = VideoDecodeFormatType.fromString(
          videoList.first.codecs!,
        );
      }
    }

    return bestVideo ?? videoList.first;
  }

  /// 更新画质、音质
  void updatePlayer() {
    final currentVideoQa = this.currentVideoQa.value;
    if (currentVideoQa == null) return;
    _autoPlay.value = true;
    if (plPlayerController.isCurrentVideoSource(
      bvid: bvid,
      cid: cid.value,
    )) {
      playedTime = plPlayerController.videoPlayerController?.state.position;
    }
    plPlayerController
      ..isBuffering.value = false
      ..buffered.value = 0;

    firstVideo = findVideoByQa(currentVideoQa.code, setCodecs: true);
    videoUrl = _pickUrl(firstVideo.playUrls);
    videoUrlCandidates = firstVideo.playUrls.toList();

    /// 根据currentAudioQa 重新设置audioUrl
    final audioQa = currentAudioQa.value;
    if (audioQa != null) {
      final firstAudio = data.dash!.audio!.firstWhere(
        (i) => i.id == audioQa.code,
        orElse: () => data.dash!.audio!.first,
      );
      audioUrl = _pickUrl(firstAudio.playUrls, isAudio: true);
      audioUrlCandidates = firstAudio.playUrls.toList();
    }

    playerInit();
  }

  /// 网速撑不住当前码率时自动降画质，并从当前进度重新打开。返回 false 表示已是
  /// 最低档，交给播放器走下一级兜底。
  ///
  /// [ratio] ≈ 实测吞吐 ÷ 当前码率（播放器侧按「内容推进 ÷ 实际经过」测得）。
  /// 现在**只用于日志**：降档已经改成逐级降，不再拿它一步算出目标档位。
  ///
  /// **一次只降一档**（用户明确要求：4K 不能一口气拉到 720P）。
  ///
  /// 这里曾经用 ratio 一步跳到「撑得住的最高档」，理由是逐级降要好几轮、每轮还有
  /// 冷却、用户得先卡好几分钟。但那会让画质断崖式下跌，用户也不知道该在哪一档
  /// 叫停。逐级降配合「正在降码率」提示窗和「关闭降码率」按钮，观感可控得多；
  /// 而且播放器侧把**连续降档的冷却从 25s 缩到 10s**，所以逐级降不会拖成好几分钟。
  /// 只降不升。
  Future<bool> tryLowerQuality([double ratio = 1.0]) async {
    if (isFileSource) {
      return false;
    }
    final videos = data.dash?.video;
    final cur = currentVideoQa.value;
    if (videos == null || videos.isEmpty || cur == null) {
      return false;
    }
    // 同一档位可能有多种编码格式（AVC/HEVC/AV1），按该档最大码率估算最坏情况
    final bandwidthOf = <int, int>{};
    for (final v in videos) {
      final bw = v.bandWidth ?? 0;
      if (bw > (bandwidthOf[v.id] ?? 0)) {
        bandwidthOf[v.id] = bw;
      }
    }
    final lowerCodes = bandwidthOf.keys.where((c) => c < cur.code).toList()
      ..sort();
    if (lowerCodes.isEmpty) {
      return false;
    }

    // 升序表的最后一个 = 紧邻当前档位的**下一档**，一次只走一级台阶
    final next = lowerCodes.last;

    // 记住「这次降级之前用的是哪一档」，供网速恢复后升回去。
    // 只在**换到另一个视频**（cid 变了）时才覆盖：逐级降会连续记好几次，
    // 每次都覆盖的话最终只剩倒数第二档，回不到用户原本选的那一档。
    if (_qaBeforeDowngradeCid != cid.value) {
      _qaBeforeDowngrade = cur.code;
      _qaBeforeDowngradeCid = cid.value;
    }

    if (kDebugMode) {
      debugPrint(
        '[VideoDetail] throughput ratio=$ratio -> lower quality '
        '${cur.code} -> $next',
      );
    }
    plPlayerController.cacheVideoQa = next;
    currentVideoQa.value = VideoQuality.fromCode(next);
    updatePlayer();
    return true;
  }

  /// 下一档更低画质的描述（如「720P 高清」）；已是当前列表最低档时返回 null。
  ///
  /// 供播放器在「询问用户是否降档」时展示目标档位 —— 降档改成由用户点选之后，
  /// 提示语必须写明会降到哪一档，而画质列表只有本页知道。
  /// 与 [tryLowerQuality] 用同一套「升序取最后一个」的口径，保证**问的和降的一致**。
  String? _describeNextLowerQuality() {
    final videos = data.dash?.video;
    final cur = currentVideoQa.value;
    if (videos == null || videos.isEmpty || cur == null) {
      return null;
    }
    final lower =
        videos.map((v) => v.id).where((c) => c < cur.code).toSet().toList()
          ..sort();
    if (lower.isEmpty) {
      return null;
    }
    return VideoQuality.fromCode(lower.last).desc;
  }

  /// 降码率之前用的档位。稳定一段时间后按原路一档一档升回去；
  /// null 表示当前没有待恢复的降级。
  int? _qaBeforeDowngrade;

  /// [_qaBeforeDowngrade] 属于哪个 cid。页面在「连播/切分P」时会复用同一个
  /// controller，只比对 cid 才知道记忆是否过期 —— 不清理的话，上一个视频留下的
  /// 目标档位会让新视频第一次降级时**记不进去**（下面只在 cid 变化时才覆盖），
  /// 结果新视频永远升不回自己原本选的画质。
  int? _qaBeforeDowngradeCid;

  /// 网速恢复后把画质升回去（由播放器在「连续稳定足够久」时回调）。
  ///
  /// **一次只升一档**而不是直接跳回原档：直接跳回去，网络若只是短暂好转就会
  /// 立刻又卡，用户看到画质反复横跳，比一直停在低画质更糟。升一档后重新观察，
  /// 够稳就再升下一档，所以最终仍能回到原画质。
  Future<bool> tryRestoreQuality() async {
    if (isFileSource) {
      return false;
    }
    final target = _qaBeforeDowngrade;
    final videos = data.dash?.video;
    final cur = currentVideoQa.value;
    if (target == null || videos == null || videos.isEmpty || cur == null) {
      return false;
    }
    if (cur.code >= target) {
      _qaBeforeDowngrade = null; // 已经回到原档
      return false;
    }
    // 候选：所有高于当前、且不高于原档的档位，取最低的那个 = 上一档
    final higher =
        videos
            .map((v) => v.id)
            .where((c) => c > cur.code && c <= target)
            .toSet()
            .toList()
          ..sort();
    if (higher.isEmpty) {
      _qaBeforeDowngrade = null;
      return false;
    }
    final next = higher.first;
    if (kDebugMode) {
      debugPrint(
        '[VideoDetail] stable -> restore quality ${cur.code} -> $next '
        '(target $target)',
      );
    }
    plPlayerController.cacheVideoQa = next;
    currentVideoQa.value = VideoQuality.fromCode(next);
    updatePlayer();
    if (next >= target) {
      _qaBeforeDowngrade = null; // 已回到原档，收工
    }
    return true;
  }

  Future<void>? _initPlayerIfNeeded(bool autoFullScreenFlag) {
    // 播放器由所有视频页共用，本页已关闭或被其他视频页盖住时不再初始化，
    // 返回本页时由 didPopNext 重新初始化
    final owner = PlPlayerController.playOwnerTag;
    if (isClosed || (owner != null && owner != heroTag)) return null;

    if (_autoPlay.value ||
        (plPlayerController.preInitPlayer && !plPlayerController.processing) &&
            (isFileSource
                ? true
                : videoPlayerKey.currentState?.mounted == true)) {
      return playerInit(
        autoFullScreenFlag: autoFullScreenFlag && _autoPlay.value,
      );
    }
    return null;
  }

  Future<void> playerInit({
    bool? autoplay,
    bool autoFullScreenFlag = false,
  }) async {
    if (_abandonedForAudio || plPlayerController.suspendedForAudio) return;
    // 如果播放器单例已被外部销毁（例如在二级页面关闭了小窗），重新获取一个新实例
    if (plPlayerController.videoPlayerController == null) {
      plPlayerController = PlPlayerController.ensureInstance();
    }
    if (!isFileSource && videoUrl == null) {
      // 还没取到流，或取流已被作废（例如去过一次听视频页）：先把地址取回来，
      // 取到后由 _initPlayerIfNeeded 建播放器。绝不拿空地址去开播放器。
      await queryVideoUrl();
      return;
    }
    if (isFileSource) {
      await _loadLocalPlaybackMeta();
    }
    final seek = _playbackResume.pendingTarget ??
        defaultST ??
        playedTime ??
        getFirstSegment();
    defaultST = null;

    cancelBlockListener();
    await plPlayerController.setDataSource(
      isFileSource
          ? FileSource(
              dir: args['dirPath'],
              typeTag: entry.typeTag!,
              isMp4: entry.mediaType == 1,
              hasDashAudio: entry.hasDashAudio,
            )
          : NetworkSource(
              videoSource: videoUrl!,
              audioSource: audioUrl,
              videoUrls: videoUrlCandidates,
              audioUrls: audioUrlCandidates,
              // 决定媒体请求指纹（UA / Referer），必须与直链令牌的签发方一致
              appSource: data.isAppSource,
            ),
      seekTo: seek,
      playbackResume: _playbackResume,
      duration: data.timeLength == null
          ? null
          : Duration(milliseconds: data.timeLength!),
      isVertical: isVertical.value,
      aid: aid,
      bvid: bvid,
      cid: cid.value,
      autoplay: autoplay ?? _autoPlay.value,
      epid: isUgc ? null : epId,
      seasonId: isUgc ? null : seasonId,
      pgcType: isUgc ? null : pgcType,
      videoType: videoType,
      onInit: () {
        // 已切「聽視頻」頁：本頁這次載入已作廢，絕不能起播（否則與音頻重疊）
        if (_abandonedForAudio) {
          plPlayerController.videoPlayerController?.stop();
          return;
        }
        videoState.value = true;
        setSubtitle(vttSubtitlesIndex.value);
      },
      width: firstVideo.width,
      height: firstVideo.height,
      volume: volume,
      autoFullScreenFlag: autoFullScreenFlag,
      // 当前视频轨码率：播放器据此把前向缓冲放大到「码率 × 20 秒」
      videoBitrate: firstVideo.bandWidth,
    );

    // 检查 controller 是否已关闭，如果已关闭则跳过后续的资源加载操作
    // （播放信息、弹幕趋势、SponsorBlock 等），避免已销毁的 controller
    // 触发不必要的异步操作和 UI 更新
    if (isClosed) {
      if (kDebugMode) {
        debugPrint(
          '[VideoDetail] playerInit: controller is closed, skipping resource loading',
        );
      }
      return;
    }

    // 需要活跃资源的操作
    if (plPlayerController.showDmChart &&
        (dmTrend.value == null || (isFileSource && dmTrend.value is Error))) {
      unawaited(_getDmTrend());
    }

    if (!isFileSource &&
        plPlayerController.usesFullscreenLayout &&
        plPlayerController.fullscreenLayout.value.shows(
          PlayerLayoutControl.dmCount,
        ) &&
        dmCount.value == null) {
      unawaited(_getDmCount());
    }

    if (!isFileSource) {
      if (vttSubtitlesIndex.value == -1) {
        _queryPlayInfo();
      }

      if (plPlayerController.enableBlock) {
        initSkip();
      }
    } else {
      if (vttSubtitlesIndex.value == -1) {
        unawaited(_loadFileSubtitles());
      }
    }

    defaultST = null;
  }

  bool isQuerying = false;

  /// 本次取流的开始时间，配合 [_queryStaleAfter] 判断上一次是否卡死。
  DateTime? _queryStartedAt;

  /// 取流超过这个时长仍未返回，就认为上一次卡死、放行「重载视频」。
  /// 比 playurl 的 receiveTimeout（30s）短，避免用户在这段窗口里点了毫无反应。
  static const Duration _queryStaleAfter = Duration(seconds: 20);

  /// 取流代次：被放行的旧请求不得清掉新请求的 in-flight 标记。
  int _queryGen = 0;

  /// 是否已把本页的加载整条作废（进「听视频」页时置位，见 [abandonForAudioPage]）。
  bool _abandonedForAudio = false;

  /// 进听视频页之前的自动播放意图，返回时原样恢复。
  bool _autoPlayBeforeAudio = true;

  String? _lastQueryBvid;
  int? _lastQueryCid;

  final languages = Rxn<List<LanguageItem>>();
  final currLang = Rxn<String>();

  /// 「声轨跟随界面语言」在本条稿件（cid）上已经试过，不再重复试。
  int? _autoTrackTriedCid;

  /// 用户在本条稿件（cid）上手动选过声轨（含「关闭翻译」），本次不再自动干预。
  int? _trackUserPickedCid;

  /// 按 `cid:目标语言` 记住「这条稿件能切到哪一门外语声轨」（空串 = 没有可切的）。
  ///
  /// 自动切轨原本每次开播都要**多一次串行 playurl**：先取默认声轨拿到语言列表，
  /// 命中再带 `cur_language` 重取。实测只有约 2.7% 的稿件带官方 AI 声轨，也就是
  /// 绝大多数稿件白付这一次请求（首帧多 150~400ms）。记住结果之后，同一条稿件
  /// 再看时直接按已知语言取流，不再多这一次往返。
  ///
  /// **键里带目标语言**：切换界面语言后缓存自动失效，声轨跟随新语言重新选。
  static final Map<String, String> _langPickCache = {};

  void setLanguage(String language) {
    final current = currLang.value ?? '';
    if (current == language) return;
    if (!isLoginVideo) {
      SmartDialog.showToast(uiTx('账号未登录'));
      return;
    }
    _trackUserPickedCid = cid.value;
    final pos = plPlayerController.videoPlayerController?.state.position;
    if (pos != null && pos > Duration.zero) {
      playedTime = pos;
    }
    currLang.value = language;
    final matched = language.isEmpty
        ? null
        : languages.value?.firstWhereOrNull((e) => e.lang == language);
    final label = language.isEmpty
        ? uiTx('原声音轨')
        : uiTx(matched?.title ?? language);
    SmartDialog.showToast('${uiTx('已切换音轨')} · $label');
    queryVideoUrl(fromReset: true);
  }

  Future<LoadingState<PlayUrlModel>> _getVideoUrl(
    int quality, {
    bool allowAutoTrack = true,
  }) async {
    // B1：命中预取就直接用（预取还在飞就等它，不再发第二次请求）。画质、语言、
    // 音量均衡、试看必须完全一致才算命中；预取失败返回 null，照原样走下面的
    // 正式请求，行为与没有预取时完全一致。
    // 唯一会在这之后多加一次请求的是「声轨跟随界面语言」：预取的那份没有语言，
    // 命中后仍要看有没有可切的官方声轨（见下面 allowAutoTrack 分支）。
    final prefetched = PlayUrlPrefetch.take(
      bvid: bvid,
      cid: cid.value,
      qn: quality,
      language: currLang.value,
      voiceBalance: plPlayerController.enableAudioNormalization,
      tryLook: plPlayerController.tryLook,
    );
    LoadingState<PlayUrlModel>? prefetchedResult;
    if (prefetched != null) {
      final cached = await prefetched;
      if (cached != null) {
        // 不直接 return：预取的那份里带着 `language` 元数据（Web 侧搬过来的），
        // 声轨自动切换要靠它判断，所以让预取结果继续往下走同一条判定。
        prefetchedResult = Success(cached);
      }
    }
    // 上一次看这条稿件时已经知道它能切到哪门外语声轨：直接按那门语言取流，
    // 省掉下面「先取默认声轨、再带 cur_language 重取」的那一次往返。
    String? knownLang;
    if (allowAutoTrack &&
        prefetchedResult == null &&
        _autoTrackTriedCid != cid.value &&
        (currLang.value?.isEmpty ?? true) &&
        _trackUserPickedCid != cid.value &&
        Pref.audioTrackFollowUiLang &&
        isLoginVideo) {
      final langKey = '${cid.value}:${Pref.uiTranslateLang}';
      final cached = _langPickCache[langKey];
      if (cached != null && cached.isNotEmpty) {
        knownLang = cached;
        _autoTrackTriedCid = cid.value;
      }
    }
    var result =
        prefetchedResult ??
        await VideoHttp.videoUrl(
          cid: cid.value,
          bvid: bvid,
          qn: quality,
          epid: epId,
          seasonId: seasonId,
          tryLook: plPlayerController.tryLook,
          videoType: _actualVideoType ?? videoType,
          language: knownLang ?? currLang.value,
          voiceBalance: plPlayerController.enableAudioNormalization,
        );
    // 已知语言取流后服务端没回显成那门语言（稿件改过 / 权限变了）→ 按原声播，
    // 并把缓存结果作废，下次重新探测。
    if (knownLang != null) {
      final echoed = switch (result) {
        Success(:final response) => response.curLanguage ?? '',
        _ => '',
      };
      if (echoed == knownLang) {
        final item = switch (result) {
          Success(:final response) =>
            response.language?.items?.firstWhereOrNull(
              (e) => e.lang == knownLang,
            ),
          _ => null,
        };
        if (!isClosed) {
          SmartDialog.showToast(
            '${uiTx('声轨已跟随界面语言')} · ${item?.title ?? knownLang}',
            displayTime: const Duration(seconds: 3),
          );
        }
      } else {
        _langPickCache.remove('${cid.value}:${Pref.uiTranslateLang}');
        _autoTrackTriedCid = null;
      }
    }
    // 「声轨跟随界面语言」：官方 AI 原声翻译声轨要先拿到稿件支持哪些语言才知道能不能切，
    // 所以这里是**先取默认声轨的元数据、再带 cur_language 重取一次**。重取必须在开播前
    // 完成，否则用户会先听到原声再被换成外语。每个 cid 只试一次，切失败（响应里的
    // `cur_language` 没被服务端接受）就照原样播原声。
    if (allowAutoTrack) {
      if (result case Success(:final response)) {
        if (_autoTrackTriedCid != cid.value) {
          _autoTrackTriedCid = cid.value;
          final wanted = _autoTrackLang(response.language?.items);
          _langPickCache['${cid.value}:${Pref.uiTranslateLang}'] = wanted ?? '';
          if (wanted != null) {
            final switched = await VideoHttp.videoUrl(
              cid: cid.value,
              bvid: bvid,
              qn: quality,
              epid: epId,
              seasonId: seasonId,
              tryLook: plPlayerController.tryLook,
              videoType: _actualVideoType ?? videoType,
              language: wanted,
              voiceBalance: plPlayerController.enableAudioNormalization,
            );
            // `:final x` 是「按属性名绑定」，改名要用 `属性: final 新名`，
            // 否则这里会写成读取一个不存在的 `response2`  getter。
            if (switched case Success(response: final switchedModel)
                // 只认服务端的回显：`cur_language` 被换成我们要的语言才算真换成功。
                when (switchedModel.curLanguage ?? '') == wanted) {
              final item = switchedModel.language?.items?.firstWhereOrNull(
                (e) => e.lang == wanted,
              );
              SmartDialog.showToast(
                '${uiTx('声轨已跟随界面语言')} · ${item?.title ?? wanted}',
                displayTime: const Duration(seconds: 3),
              );
              result = switched;
            }
          }
        }
      }
    }
    // A4.3 首帧优先：冷启动时先给候选一个有限预算的探测窗口（与播放器初始化
    // 重叠，不额外拖起播），选流就能直接落到实测最快的那条，少一次失败重试。
    if (result case Success(:final response)) {
      final dash = response.dash;
      if (dash != null) {
        final urls = <String>[
          for (final v in dash.video ?? const []) ...v.playUrls,
          for (final a in dash.audio ?? const []) ...a.playUrls,
        ];
        await VideoUtils.awaitColdProbe(urls);
      }
    }
    return result;
  }

  /// 按界面语言挑一条**官方** AI 原声翻译声轨，返回要请求的 `cur_language`。
  ///
  /// 规则（2026-11-02 与用户确认）：**只有官方下发了与界面语言一致的声轨才切**，
  /// 界面是韩语、官方只有英/日時就**保持原声**，不做「挑一门最接近的」这种兜底，
  /// 也不做本地合成。反过来，外语原稿带中文轨时界面是中文就会切到中文轨。
  ///
  /// 两个门槛：
  /// - **必须已登录**：匿名请求里 `cur_language` 被服务端直接忽略（实测回显恒为空串、
  ///   音频直链一字未变），未登录自动切只会让界面与声音不一致；
  /// - **不覆盖用户的选择**：本条稿件手动选过（包括选「关闭翻译」）就不再自动干预，
  ///   已经处在某条轨上也不动。
  String? _autoTrackLang(List<LanguageItem>? items) {
    if (!Pref.audioTrackFollowUiLang || !isLoginVideo) {
      return null;
    }
    if (items == null || items.isEmpty) {
      return null;
    }
    if (_trackUserPickedCid == cid.value) {
      return null;
    }
    if (currLang.value?.isNotEmpty ?? false) {
      return null;
    }
    // 与字幕同一套语言贴合度；界面翻译关掉时界面就是简体中文，按 zh-CN 算。
    final target = Pref.uiTranslateEnabled ? Pref.uiTranslateLang : 'zh-CN';
    String? best;
    // 起评 1 分：要求「同一门语言」。简繁之别（1 分）对音频毫无意义，
    // 而 2/3 分才是真的同一门话。
    var bestScore = 1;
    for (final item in items) {
      final lang = item.lang;
      if (lang == null || lang.isEmpty) {
        continue;
      }
      final score = Subtitle.langScore(lang, target);
      if (score > bestScore) {
        bestScore = score;
        best = lang;
      }
    }
    return best;
  }

  Future<void> _supplementVideoQualities() async {
    // APP 同源直链绝不能再补 Web 直链：两边令牌要求的请求指纹相反
    // （APP 要「不带 Referer」、Web 要「带 Referer」），混进列表里必然有一半
    // 403。PlayView 本身就会把有权限的档位全部下发，所以这里不需要补。
    if (data.isAppSource) return;
    final quality = data.missingVideoQualityBelowHighest;
    if (quality == -1) return;
    // 补档位不是「重新打开视频」，不要再触发一次声轨自动切换。
    final result = await _getVideoUrl(quality, allowAutoTrack: false);
    if (result case Success(:final response)) {
      data.dash!.video!.merge(response.dash?.video);
    }
  }

  Volume? volume;

  // 视频链接
  /// TODO: merge [DownloadHttp.getVideoUrl].
  Future<void> queryVideoUrl({
    bool fromReset = false,
    bool reinitializePlayer = true,
    bool autoFullScreenFlag = false,
  }) async {
    if (isFileSource) {
      return _initPlayerIfNeeded(autoFullScreenFlag);
    }
    if (isQuerying) {
      // 上一次取流仍在进行（海外拉 playurl 慢，最长可到 30 秒）。此前这里静默
      // return，于是卡顿期间点「重载视频」完全没有反应：没有提示、没有转圈，
      // 用户只能反复点。现在给反馈；若上一次已超过 _queryStaleAfter 仍未回来，
      // 判定为卡死，放行本次重载。
      if (_queryStartedAt != null &&
          DateTime.now().difference(_queryStartedAt!) < _queryStaleAfter) {
        // toast 只渲染一次、不会重建，用 uiTx 拿不到后到的译文，必须等译文到齐。
        SmartDialog.showToast(
          await UiTranslateService.to.txAsync('正在获取播放地址，请稍候'),
        );
        return;
      }
    }
    final gen = ++_queryGen;
    isQuerying = true;
    _queryStartedAt = DateTime.now();
    try {
      if (_lastQueryBvid != bvid || _lastQueryCid != cid.value) {
        // 跨视频/分P时重置画质缓存，确保根据半屏/全屏设置重新选择默认画质。
        // resetTempSettings 在 setDataSource 中执行（HTTP 请求之后），
        // 此处提前重置使得 cacheVideoQa == null 分支能正确初始化。
        if (PlatformUtils.isMobile) {
          plPlayerController.cacheVideoQa = null;
        }
        _lastQueryBvid = bvid;
        _lastQueryCid = cid.value;
      }
      await _queryVideoUrl(fromReset, autoFullScreenFlag, reinitializePlayer);
    } finally {
      // 只有最新一次取流才有资格复位；被判定卡死而放行的旧请求不得清掉新请求的
      // in-flight 标记，否则重载会与旧请求并发取流。
      if (gen == _queryGen) {
        isQuerying = false;
        _queryStartedAt = null;
      }
    }
  }

  @pragma('vm:prefer-inline')
  Future<void> _queryVideoUrl(
    bool fromReset,
    bool autoFullScreenFlag,
    bool reinitializePlayer,
  ) async {
    final gen = _queryGen;
    final requestedBvid = bvid;
    final requestedCid = cid.value;
    final recordingMid = Accounts.get(AccountType.heartbeat).mid;
    final videoMid = Accounts.get(AccountType.video).mid;
    bool isCurrent() =>
        !_abandonedForAudio &&
        !isClosed &&
        gen == _queryGen &&
        requestedBvid == bvid &&
        requestedCid == cid.value &&
        recordingMid == Accounts.get(AccountType.heartbeat).mid &&
        videoMid == Accounts.get(AccountType.video).mid;

    if (plPlayerController.enableSponsorBlock && isBlock && !fromReset) {
      querySponsorBlock(bvid: bvid, cid: cid.value);
    }
    if (plPlayerController.cacheVideoQa == null) {
      final isWiFi = await ConnectivityUtils.isWiFi;
      final fsQa = isWiFi ? Pref.defaultVideoQa : Pref.defaultVideoQaCellular;
      final halfScreenQa = Pref.defaultVideoQaHalfScreen;
      plPlayerController
        // 半屏与蜂窝是两个正交的画质上限，同时命中取较低者（docs/adr/0002）
        ..cacheVideoQa =
            !plPlayerController.isFullScreen.value && halfScreenQa != null
            ? min(halfScreenQa, fsQa)
            : fsQa
        ..cacheAudioQa = isWiFi
            ? Pref.defaultAudioQa
            : Pref.defaultAudioQaCellular;
      preferCodecs = isWiFi ? Pref.preferCodecs : Pref.preferCodecsCellular;
    }

    if (!isCurrent()) return;
    final playInfoFuture = _getPlayInfo();
    final result = await _getVideoUrl(VideoQuality.hdrVivid.code);

    // 进听视频页时整条加载已经作废：在飞的取流结果一律丢弃。
    // 既不能拿它去建播放器、也不能弹失败提示——那会让听视频页背后多一个
    // 正在拉流的 mpv 和一堆字幕任务，把退路堵死。
    if (!isCurrent()) {
      return;
    }

    PlayInfoData? resumeInfo;
    if (result is Success &&
        !_initialProgressSelected &&
        recordingMid != videoMid &&
        defaultST == null &&
        args['progress'] == null &&
        playedTime == null) {
      resumeInfo = (await playInfoFuture).dataOrNull;
      if (!isCurrent()) return;
    }

    if (result case Success(:final response)) {
      data = response;
      // 新的一条 playurl 到手：立刻重算「这条视频有没有 HiRes 音轨」。
      // 漏了这一步，播放栏标识就会一直停在上一条视频的状态上。
      _refreshHiResAvailability();
      if (data.dash != null) await _supplementVideoQualities();
      if (!isCurrent()) return;

      languages.value = data.language?.items;
      currLang.value = data.curLanguage;

      volume = data.volume;

      if (!_initialProgressSelected) {
        final progress = args.remove('progress');
        if (progress != null) {
          defaultST = Duration(milliseconds: progress);
        } else if (defaultST == null && playedTime == null) {
          if (recordingMid == videoMid) {
            defaultST = _resolvePlayUrlStartTime(
              lastPlayTime: data.lastPlayTime,
              lastPlayCid: data.lastPlayCid,
            );
          } else if (resumeInfo != null) {
            defaultST = _resolvePlayUrlStartTime(
              lastPlayTime: resumeInfo.lastPlayTime ?? 0,
              lastPlayCid: resumeInfo.lastPlayCid,
            );
            if (defaultST != null) {
              _playbackResume = PlaybackResume(defaultST!);
            }
          }
          if (defaultST == null && !Accounts.history.isLogin) {
            final localProgressMs = LocalHistoryService.getSavedProgressMs(
              aid: aid,
              bvid: bvid,
              cid: cid.value,
              epid: isUgc ? null : epId,
              seasonId: isUgc ? null : seasonId,
              videoType: videoType,
            );
            if (localProgressMs != null && localProgressMs > 0) {
              defaultST = Duration(milliseconds: localProgressMs);
            }
          }
        }
        _initialProgressSelected = true;
      }

      if (!isUgc && !fromReset && plPlayerController.enablePgcSkip) {
        if (data.clipInfoList case final clipInfoList?) {
          resetBlock();
          handleSBData(clipInfoList);
        }
      }

      if (data.acceptDesc?.contains('试看') == true) {
        SmartDialog.showToast(
          uiTx('该视频为专属视频，仅提供试看'),
          displayTime: const Duration(seconds: 3),
        );
      }
      final dash = data.dash;
      if (dash == null) {
        if (data.durl case final durl?) {
          // it will cause all files to be opened simultaneously
          if (durl.length > 1) {
            // TODO: refa
            final sb = StringBuffer('edl://!no_chapters;');
            for (var i in durl) {
              final video = _pickUrl(i.playUrls);
              sb.write('%${video.length}%$video,length=${i.length! / 1000};');
            }
            videoUrl = sb.toString();
            videoUrlCandidates = const [];
          } else {
            videoUrl = _pickUrl(durl.single.playUrls);
            videoUrlCandidates = durl.single.playUrls.toList();
          }

          audioUrl = '';
          audioUrlCandidates = const [];

          // 实际为FLV/MP4格式，但已被淘汰，这里仅做兜底处理
          final videoQuality = VideoQuality.fromCode(data.quality!);
          firstVideo = VideoItem(
            id: data.quality!,
            baseUrl: videoUrl,
            codecs: 'avc1',
            quality: videoQuality,
          );
          _setVideoHeight();
          currentDecodeFormats = VideoDecodeFormatType.AVC;
          currentVideoQa.value = videoQuality;
          if (reinitializePlayer) {
            await _initPlayerIfNeeded(autoFullScreenFlag);
          } else {
            // 从 PiP 返回时，重新初始化 SponsorBlock
            if (plPlayerController.enableSponsorBlock &&
                segmentList.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                initSkip();
              });
            }
          }
          return;
        } else {
          SmartDialog.showToast(uiTx('视频资源不存在'));
          _autoPlay.value = false;
          videoState.value = false;
          if (plPlayerController.isFullScreen.value) {
            plPlayerController.triggerFullScreen(status: false);
          }
          return;
        }
      }

      final video = dash.video;
      if (video == null || video.isEmpty) {
        Utils.reportError(
          'null or empty dash video:\n'
          'bvid: $bvid, cid: $cid, seasonId: $seasonId, epId: $epId, '
          'videoType: $_actualVideoType',
        );
        return;
      }
      final cacheVideoQa = plPlayerController.cacheVideoQa!;
      final (
        int targetQuality,
        FormatItem targetFormat,
        VideoDecodeFormatType targetDecode,
        VideoItem targetVideo,
      ) = VideoUtils.findTargetVideo(
        video,
        cacheVideoQa,
        response.acceptQuality,
        response.supportFormats!,
        preferCodecs,
      );
      firstVideo = targetVideo;
      currentDecodeFormats = targetDecode;
      currentVideoQa.value = VideoQuality.fromCode(targetQuality);
      _setVideoHeight();

      videoUrl = _pickUrl(firstVideo.playUrls);
      videoUrlCandidates = firstVideo.playUrls.toList();
      AudioItem? firstAudio;
      final audioList = dash.audio;
      if (audioList != null && audioList.isNotEmpty) {
        firstAudio = VideoUtils.findTargetAudio(
          audioList,
          plPlayerController.cacheAudioQa,
        );
        audioUrl = _pickUrl(firstAudio.playUrls, isAudio: true);
        audioUrlCandidates = firstAudio.playUrls.toList();
        currentAudioQa.value = AudioQuality.fromCode(firstAudio.id);
      } else {
        audioUrl = '';
        audioUrlCandidates = const [];
      }
      if (reinitializePlayer) {
        await _initPlayerIfNeeded(autoFullScreenFlag);
      } else {
        // 从 PiP 返回时，播放器已在运行，但需要重新初始化 SponsorBlock 的跳过监听器
        if (plPlayerController.enableSponsorBlock && segmentList.isNotEmpty) {
          // 等待播放器就绪
          WidgetsBinding.instance.addPostFrameCallback((_) {
            initSkip();
          });
        }
      }
    } else {
      _autoPlay.value = false;
      videoState.value = false;
      if (plPlayerController.isFullScreen.value) {
        plPlayerController.triggerFullScreen(status: false);
      }
      result.toast();
    }
  }

  late final List<PostSegmentModel> postList = <PostSegmentModel>[];
  void onBlock(BuildContext context) {
    if (postList.isEmpty) {
      postList.add(
        PostSegmentModel(
          segment: Pair(
            first: 0,
            second: plPlayerController.positionInMilliseconds / 1000,
          ),
          category: SegmentType.sponsor,
          actionType: ActionType.skip,
        ),
      );
    }
    if (plPlayerController.isFullScreen.value || showVideoSheet) {
      final child = PostPanel(
        enableSlide: false,
        videoDetailController: this,
        plPlayerController: plPlayerController,
      );
      PageUtils.showVideoBottomSheet(
        context,
        child: plPlayerController.darkVideoPage
            ? Theme(data: ThemeUtils.darkTheme, child: child)
            : child,
      );
    } else {
      childKey.currentState?.showBottomSheet(
        constraints: const BoxConstraints(),
        (context) => PostPanel(
          videoDetailController: this,
          plPlayerController: plPlayerController,
        ),
      );
    }
  }

  RxList<Subtitle> subtitles = RxList<Subtitle>();
  final RxList<SubtitlePlaybackTrack> subtitlePlaybackTracks =
      <SubtitlePlaybackTrack>[].obs;
  final RxString selectedSubtitleTrackId = SubtitlePlaybackTrack.offId.obs;
  final RxString selectedSecondarySubtitleTrackId =
      SubtitlePlaybackTrack.offId.obs;
  final Map<int, ({bool isData, String id})> vttSubtitles = {};
  late final RxInt vttSubtitlesIndex = (-1).obs;
  final RxString subtitleTranslationStatus = ''.obs;
  final RxDouble subtitleTranslationProgress = 0.0.obs;
  final RxBool subtitleTranslationRunning = false.obs;
  final RxBool subtitleTranslationRetryAvailable = false.obs;
  final Map<int, ({bool isData, String id})> _sourceVttSubtitles = {};
  SubtitleTranslationSubscription? _subtitleSubscription;
  Worker? _subtitlePositionWorker;
  bool _pausedForSubtitleTranslation = false;
  // 当前段已放弃「为字幕暂停」的阻塞（失败/超时降级放行），直到该段译出或会话结束。
  bool _subtitleBufferGiveUp = false;
  DateTime? _subtitlePauseStartedAt;
  int _subtitleErrorNotifiedGeneration = -1;
  int _subtitleGeneration = 0;
  bool _manualSubtitle = false;
  bool _subtitleRefreshBusy = false;
  String? _subtitleRefreshTrackId;
  int? _subtitleRefreshGeneration;
  int? _subtitleRefreshRevision;
  int _lastSubtitleRenderRevision = -1;
  bool _subtitleBufferBusy = false;
  _SubtitleBufferUpdate? _subtitleBufferUpdate;
  DateTime? _lastSubtitleTrackUpdateAt;
  final Set<String> _artifactPromotionInFlight = <String>{};
  int _subtitleRequest = 0;
  Future<void> _subtitleSetTail = Future<void>.value();
  int _subtitleChunkSizeForVideo = Pref.subtitleChunkSize;
  int _subtitleConcurrencyForVideo = Pref.subtitleConcurrency;
  int _subtitleContextOverlapForVideo = Pref.subtitleContextOverlap;
  /// 后台预翻译后续视频的份数。
  ///
  /// 3.8.9：「自动翻译字幕」关掉时，这里必须跟着归零——否则用户关了自动，
  /// 后台照样在悄悄预翻后续 0–5 个视频/分P。
  int _subtitlePrefetchCountForVideo =
      Pref.uiTranslateAutoSubtitle ? Pref.subtitleTranslationPrefetchCount : 0;
  List<SubtitleTranslationProxy> _subtitleProxiesForVideo = const [];
  static final Set<String> _subtitlePrefetchInFlight = <String>{};
  late final RxBool showVP = Pref.showViewPointsOverlay.obs;
  late final RxList<ViewPointSegment> viewPointList = <ViewPointSegment>[].obs;

  ({
    List<SegmentItemModel> items,
    bool useBlockConfig,
    bool isBlockSource,
  })?
  _resolveLocalSkipSegments(DownloadPlaybackMeta meta) {
    final clipInfo = meta.clipInfo;
    if (entry.ep != null &&
        plPlayerController.enablePgcSkip &&
        clipInfo != null &&
        clipInfo.items.isNotEmpty) {
      return (
        items: clipInfo.toSegmentItemModels(),
        useBlockConfig: false,
        isBlockSource: false,
      );
    }
    final sponsorBlock = meta.sponsorBlock;
    if (plPlayerController.enableSponsorBlock &&
        sponsorBlock != null &&
        sponsorBlock.items.isNotEmpty) {
      return (
        items: sponsorBlock.toSegmentItemModels(),
        useBlockConfig: true,
        isBlockSource: true,
      );
    }
    return null;
  }

  Future<void> _loadLocalPlaybackMeta() async {
    volume = entry.volume;
    viewPointList.clear();
    resetBlock();
    final metaFile = File(
      path.join(entry.entryDirPath, PathUtils.playbackMetaName),
    );
    if (!metaFile.existsSync()) {
      return;
    }
    try {
      final meta = DownloadPlaybackMeta.fromJson(
        (jsonDecode(await metaFile.readAsString()) as Map)
            .cast<String, dynamic>(),
      );
      final durationMs = data.timeLength ?? entry.totalTimeMilli;
      final chapters = meta.chapters;
      if (plPlayerController.showViewPoints &&
          durationMs > 0 &&
          chapters != null) {
        viewPointList.assignAll(
          chapters.items.where((item) => item.toMs != null).map((item) {
            final toMs = item.toMs!;
            return ViewPointSegment(
              end: (toMs / durationMs).clamp(0.0, 1.0),
              title: item.content,
              url: item.imgUrl,
              from: item.fromMs == null ? null : item.fromMs! ~/ 1000,
              to: toMs ~/ 1000,
            );
          }).toList(),
        );
      }
      if (_resolveLocalSkipSegments(meta) case final resolved?) {
        await handleSBData(
          resolved.items,
          useBlockConfig: resolved.useBlockConfig,
          isBlockSource: resolved.isBlockSource,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('load local playback meta failed: $e');
      }
    }
  }

  void _rebuildSubtitlePlaybackTracks() {
    final translated = subtitlePlaybackTracks
        .where((track) => track.isTranslated)
        .toList(growable: false);
    final source = <SubtitlePlaybackTrack>[
      for (var index = 0; index < subtitles.length; index++)
        SubtitlePlaybackTrack.bilibili(
          subtitle: subtitles[index],
          sourceIndex: index,
          cid: cid.value,
          targetLanguage: Pref.uiTranslateLang,
        ),
    ];
    subtitlePlaybackTracks.assignAll([...translated, ...source]);
  }

  SubtitlePlaybackTrack? _sourcePlaybackTrack(int sourceIndex) =>
      subtitlePlaybackTracks.firstWhereOrNull(
        (track) => !track.isTranslated && track.sourceIndex == sourceIndex,
      );

  SubtitlePlaybackTrack? get translatedSubtitleTrack =>
      subtitlePlaybackTracks.firstWhereOrNull((track) => track.isTranslated);

  void _upsertTranslatedTrack(SubtitlePlaybackTrack track) {
    final index = subtitlePlaybackTracks.indexWhere(
      (candidate) => candidate.id == track.id,
    );
    if (index < 0) {
      subtitlePlaybackTracks.insert(0, track);
    } else {
      subtitlePlaybackTracks[index] = track;
      subtitlePlaybackTracks.refresh();
    }
  }

  Future<void> setSubtitleById(
    String trackId, {
    bool manual = false,
  }) async {
    if (trackId == SubtitlePlaybackTrack.offId) {
      await setSubtitle(0, manual: manual);
      return;
    }
    final track = subtitlePlaybackTracks.firstWhereOrNull(
      (candidate) => candidate.id == trackId,
    );
    if (track == null) return;
    if (!track.isTranslated) {
      final sourceIndex = track.sourceIndex;
      if (sourceIndex == null) return;
      await setSubtitle(sourceIndex + 1, manual: manual);
      return;
    }
    await _mountTranslatedTrack(track, manual: manual);
  }

  Future<void> _mountTranslatedTrack(
    SubtitlePlaybackTrack track, {
    bool manual = false,
  }) async {
    final vtt = track.vtt;
    if (vtt == null || vtt.isEmpty) return;
    if (manual) _manualSubtitle = true;
    final request = ++_subtitleRequest;
    final generation = _subtitleGeneration;
    final uri = await _persistPlaybackTrackVtt(track.id, vtt);
    if (uri == null ||
        isClosed ||
        request != _subtitleRequest ||
        generation != _subtitleGeneration) {
      return;
    }
    if (selectedSecondarySubtitleTrackId.value == track.id) {
      await setSecondarySubtitleById(SubtitlePlaybackTrack.offId);
    }
    final player = plPlayerController.videoPlayerController;
    await player?.command([
      'sub-add',
      uri,
      'select',
      track.label,
      track.language,
    ]);
    if (!isClosed &&
        request == _subtitleRequest &&
        generation == _subtitleGeneration) {
      selectedSubtitleTrackId.value = track.id;
      vttSubtitlesIndex.value = (track.sourceIndex ?? -1) + 1;
    }
  }

  Future<String?> _persistPlaybackTrackVtt(String trackId, String vtt) async {
    try {
      final directory = Directory(
        path.join(appSupportDirPath, 'subtitle_render_cache'),
      );
      await directory.create(recursive: true);
      final fingerprint = sha256
          .convert(utf8.encode('$trackId\n$vtt'))
          .toString();
      final file = File(path.join(directory.path, '$fingerprint.vtt'));
      if (!file.existsSync()) {
        final temp = File(
          '${file.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
        );
        await temp.writeAsString(vtt, flush: true);
        try {
          await temp.rename(file.path);
        } on FileSystemException {
          if (file.existsSync()) {
            if (temp.existsSync()) await temp.delete();
          } else {
            rethrow;
          }
        }
      }
      return file.path;
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadFileSubtitles() async {
    final generation = _subtitleGeneration;
    // 与 _queryPlayInfo 一致:清理副字幕状态及 mpv secondary-sid 残留
    await setSecondarySubtitle(0);
    final indexFile = File(
      path.join(
        entry.entryDirPath,
        PathUtils.subtitlesDirName,
        PathUtils.subtitleIndexName,
      ),
    );
    if (!indexFile.existsSync()) return;

    List<Subtitle> loaded;
    try {
      final jsonList = (jsonDecode(await indexFile.readAsString()) as List)
          .cast<Map<String, dynamic>>();
      loaded = jsonList.map(Subtitle.fromJson).toList();
    } catch (e) {
      if (kDebugMode) debugPrint('_loadFileSubtitles parse failed: $e');
      return;
    }

    final validSubs = <Subtitle>[];
    final localVtts = <int, ({bool isData, String id})>{};
    final currentTarget = Pref.uiTranslateLang;
    String? translatedVtt;
    var translatedRank = -1;
    for (final sub in loaded) {
      final vttPath = path.join(
        entry.entryDirPath,
        PathUtils.subtitlesDirName,
        PathUtils.subtitleVttName(sub.lan),
      );
      if (File(vttPath).existsSync()) {
        // 下载服务保存译文轨（`...-app-ai`）。以前这里写死越南语
        // `vi-app-ai`，其它语言缓存的译文会被当成普通外挂字幕；
        // 现在按语言精确匹配，多条候选取贴合度最高的那条。
        if (sub.isAppAiTrack) {
          // 旧版主标签命名（zh-app-ai）读取期迁移：从 lanDoc 恢复完整目标
          // 代码，正确的旧译文不再被误杀，字形不符仍拒挂。
          final effectiveLan = legacyAppAiLanFor(sub.lan, sub.lanDoc);
          if (!cachedTranslationLanMatches(effectiveLan, currentTarget)) {
            continue;
          }
          final rank = Subtitle.langScore(effectiveLan, currentTarget);
          if (rank >= translatedRank) {
            translatedRank = rank;
            translatedVtt = await File(vttPath).readAsString();
          }
          continue;
        }
        localVtts[validSubs.length] = (isData: false, id: vttPath);
        validSubs.add(sub);
      }
    }
    if ((validSubs.isEmpty && translatedVtt == null) ||
        isClosed ||
        generation != _subtitleGeneration ||
        _manualSubtitle) {
      return;
    }

    vttSubtitles.addAll(localVtts);
    subtitles.value = validSubs;
    _rebuildSubtitlePlaybackTracks();

    // 离线译文轨要跟着 AI 翻译走（3.8.14）：关掉 AI 翻译、或关掉
    // 「自动翻译字幕」时，缓存里那条 `...-app-ai` 不该被自动挂上去，
    // 否则用户会莫名其妙看到译文而不是原字幕。手动选轨仍可挑到它。
    if (translatedVtt != null &&
        Pref.uiTranslateEnabled &&
        Pref.uiTranslateAutoSubtitle) {
      final identity = sha256
          .convert(utf8.encode('${entry.bvid}/${cid.value}\n$translatedVtt'))
          .toString();
      final target = Pref.uiTranslateLang;
      final track = SubtitlePlaybackTrack(
        id: 'subtitle:translated:$identity',
        label: uiTxP('{0}（AI 译文）', [
          UiTranslateService.to.currentLanguage.name,
        ]),
        language: SubtitleSourceResolver.primaryLanguageTag(target),
        kind: SubtitlePlaybackTrackKind.translated,
        phase: SubtitlePlaybackTrackPhase.ready,
        isComplete: true,
        progress: 1,
        vtt: translatedVtt,
        cacheIdentity: identity,
      );
      _upsertTranslatedTrack(track);
      await _mountTranslatedTrack(track);
      return;
    }

    await _selectPreferredSubtitle();
  }

  // 设定字幕轨道
  Future<void> setSubtitle(
    int index, {
    bool manual = false,
    bool translateManualSource = true,
  }) async {
    final request = ++_subtitleRequest;
    final resumeAfterManualSelection = manual && _pausedForSubtitleTranslation;
    if (manual) {
      _manualSubtitle = true;
      // Manual selection only disables automatic track switching for this
      // part. The shared job and its progress listener keep running.
      _pausedForSubtitleTranslation = false;
    }
    if (index > subtitles.length) return;
    final generation = _subtitleGeneration;
    final sub = index > 0 ? subtitles[index - 1] : null;
    final subUri = index > 0 ? await _resolveVttUri(index - 1) : null;
    if (index > 0 && subUri == null) return;
    final task = _subtitleSetTail.then((_) async {
      if (isClosed ||
          generation != _subtitleGeneration ||
          request != _subtitleRequest) {
        return;
      }
      if (index > 0 && index == vttSecondarySubtitlesIndex.value) {
        await setSecondarySubtitle(0);
      }
      if (isClosed ||
          generation != _subtitleGeneration ||
          request != _subtitleRequest) {
        return;
      }
      final player = plPlayerController.videoPlayerController;
      if (index <= 0) {
        await player?.setSubtitleTrack(.no());
      } else {
        await _setPlayerSubtitleTrack(player, subUri!, sub!);
      }
      if (!isClosed &&
          generation == _subtitleGeneration &&
          request == _subtitleRequest) {
        vttSubtitlesIndex.value = index;
        selectedSubtitleTrackId.value = index <= 0
            ? SubtitlePlaybackTrack.offId
            : _sourcePlaybackTrack(index - 1)?.id ??
                  SubtitlePlaybackTrack.offId;
      }
    });
    _subtitleSetTail = task.catchError((Object _) {});
    await task;
    if (resumeAfterManualSelection &&
        !isClosed &&
        !_abandonedForAudio &&
        !plPlayerController.suspendedForAudio &&
        generation == _subtitleGeneration) {
      await PlPlayerController.playIfExists();
    }
    if (manual &&
        translateManualSource &&
        index > 0 &&
        sub?.isChineseSourceTrack == true &&
        Pref.uiTranslateLang != 'zh-CN' &&
        !isClosed &&
        generation == _subtitleGeneration &&
        vttSubtitlesIndex.value == index) {
      // The user explicitly selected this Chinese/AI transcript. Keep that
      // selection, but restore its cached translation or (when AI Dịch is on)
      // continue translating the same track. This avoids a dead end where
      // selecting "中文 (AI)" permanently leaves only the original subtitles.
      unawaited(
        _startSubtitleTranslation(
          sub!,
          index,
          generation,
          allowNewTranslation: SubtitleTranslateService.needed,
          allowManualCacheRestore: true,
          // 用户自己点的轨 → 手动，无视「自动翻译字幕」开关（3.8.9）
          manual: true,
        ),
      );
    }
  }

  /// media_kit's URI helper uses mpv's `cached` mode. Repeated realtime VTT
  /// refreshes then leave older external tracks around on some Android builds.
  /// `select` makes exactly the new VTT the active primary track.
  Future<void> _setPlayerSubtitleTrack(
    Player? player,
    String uri,
    Subtitle subtitle,
  ) async {
    await player?.command([
      'sub-add',
      uri,
      'select',
      subtitle.lanDoc ?? 'external',
      subtitle.lan,
    ]);
  }

  /// Restores the Vietnamese subtitle generated from the best available
  /// Chinese source. This gives users an explicit way back after manually
  /// choosing the original Bilibili/AI track.
  bool get canRestoreTranslatedSubtitle => translatedSubtitleTrack?.vtt != null;

  /// A deliberate retranslation runs in an isolated checkpoint so the VTT
  /// already mounted in the player remains available until replacement is
  /// complete. The background service promotes the replacement atomically.
  bool get showRetranslateCurrentSubtitle =>
      subtitles.any((subtitle) => subtitle.isChineseSourceTrack);

  bool get canRetranslateCurrentSubtitle =>
      showRetranslateCurrentSubtitle &&
      SubtitleTranslateService.needed &&
      !subtitleTranslationRunning.value &&
      !SubtitleTranslationBackgroundService.stateFor(
        videoKey: _subtitleVideoKey,
        cid: cid.value,
      ).isRunning;

  bool get showRetryCurrentSubtitle =>
      showRetranslateCurrentSubtitle &&
      (subtitleTranslationRetryAvailable.value ||
          (subtitleTranslationRunning.value &&
              translatedSubtitleTrack?.isComplete != true) ||
          SubtitleTranslationBackgroundService.stateFor(
                videoKey: _subtitleVideoKey,
                cid: cid.value,
              ).phase ==
              SubtitleTranslationTaskPhase.failed);

  bool get canRetryCurrentSubtitle =>
      showRetryCurrentSubtitle &&
      SubtitleTranslateService.needed &&
      (_subtitleSubscription != null ||
          !SubtitleTranslationBackgroundService.stateFor(
            videoKey: _subtitleVideoKey,
            cid: cid.value,
          ).isRunning);

  bool get canDeleteTranslatedSubtitle {
    final state = SubtitleTranslationBackgroundService.stateFor(
      videoKey: _subtitleVideoKey,
      cid: cid.value,
    );
    return canRestoreTranslatedSubtitle &&
        !subtitleTranslationRunning.value &&
        !state.isRunning &&
        translatedSubtitleTrack != null;
  }

  Future<void> restoreTranslatedSubtitle() async {
    final track = translatedSubtitleTrack;
    if (track == null || track.vtt == null) return;
    await setSubtitleById(track.id, manual: true);
  }

  Future<void> retryCurrentSubtitle() async {
    if (!canRetryCurrentSubtitle) return;
    subtitleTranslationRetryAvailable.value = false;
    subtitleTranslationRunning.value = true;
    subtitleTranslationStatus.value = uiTx('正在重试出错的字幕分块');
    final subscription = _subtitleSubscription;
    if (subscription != null && !subscription.isCancelled) {
      subscription.retryNow();
      return;
    }

    final translatedSource = translatedSubtitleTrack?.sourceIndex;
    var sourceIndex =
        translatedSource != null &&
            translatedSource >= 0 &&
            translatedSource < subtitles.length &&
            subtitles[translatedSource].isChineseSourceTrack
        ? translatedSource
        : subtitles.indexWhere((subtitle) => subtitle.isChineseSourceTrack);
    if (sourceIndex < 0) {
      // 没有中文字幕轨：重试多少次都不会有结果，别把「重试」按钮摆出来。
      subtitleTranslationRunning.value = false;
      subtitleTranslationRetryAvailable.value = false;
      subtitleTranslationStatus.value = uiTx('这个视频没有可用的中文字幕');
      return;
    }
    await _startSubtitleTranslation(
      subtitles[sourceIndex],
      sourceIndex + 1,
      _subtitleGeneration,
      allowNewTranslation: true,
      allowManualCacheRestore: true,
      // 用户点了「重试」→ 手动，无视「自动翻译字幕」开关（3.8.9）
      manual: true,
    );
  }

  Future<void> retranslateCurrentSubtitle() async {
    if (!canRetranslateCurrentSubtitle) return;
    final generation = _subtitleGeneration;
    final target = Pref.uiTranslateLang;
    subtitleTranslationRunning.value = true;
    subtitleTranslationRetryAvailable.value = false;
    subtitleTranslationProgress.value = 0;
    // 3.8.9：明确告诉用户「会从头开始」——重译会丢掉已有进度，
    // 长视频尤其明显，之前界面上没有任何提示。
    subtitleTranslationStatus.value = uiTx('正在准备重新翻译字幕（将从头开始）');
    await SubtitleTranslationBackgroundService.start(
      videoKey: _subtitleVideoKey,
      bvid: bvid.isEmpty ? null : bvid,
      aid: aid > 0 ? aid : null,
      cid: cid.value,
      epId: epId,
      seasonId: seasonId,
      force: true,
      includeCollection: false,
    );

    // `start` schedules the shared job. Poll its lightweight Rx-backed state
    // so this controller can refresh the player only after promotion finishes.
    while (!isClosed && generation == _subtitleGeneration) {
      final state = SubtitleTranslationBackgroundService.stateFor(
        videoKey: _subtitleVideoKey,
        cid: cid.value,
        language: target,
      );
      subtitleTranslationProgress.value = state.progress;
      subtitleTranslationRunning.value = state.isRunning;
      subtitleTranslationStatus.value = state.message ?? '';
      if (!state.isRunning) {
        subtitleTranslationRetryAvailable.value =
            state.phase == SubtitleTranslationTaskPhase.failed;
        if (state.phase == SubtitleTranslationTaskPhase.complete) {
          await restoreTranslatedSubtitle();
        }
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
  }

  Future<void> deleteCurrentTranslatedSubtitle() async {
    if (!canDeleteTranslatedSubtitle) return;
    final translated = translatedSubtitleTrack;
    final sourceIndex = translated?.sourceIndex;
    if (translated == null || sourceIndex == null) return;
    final index = sourceIndex + 1;
    var source = vttSubtitles[sourceIndex];
    if (source == null) {
      await _resolveVttUri(sourceIndex);
      source = vttSubtitles[sourceIndex];
    }
    if (source == null) return;
    try {
      final sourceVtt = source.isData
          ? source.id
          : await File(source.id).readAsString();
      final cues = SubtitleCues.fromVtt(sourceVtt);
      if (cues.isEmpty) return;
      final target = Pref.uiTranslateLang;
      final sourceLan = subtitles[sourceIndex].lan;
      final cacheKey = '$_subtitleVideoKey/${cid.value}/$sourceLan/$target';
      await SubtitleTranslationBackgroundService.removeCachedTranslation(
        videoKey: _subtitleVideoKey,
        cid: cid.value,
        language: target,
        cacheKey: cacheKey,
        cues: cues,
      );
      if (translated.cacheIdentity case final sourceIdentity?) {
        await SubtitleTranslationArtifactRegistry.shared.removeMatching(
          videoKey: _subtitleVideoKey,
          cid: cid.value,
          targetLanguage: target,
          sourceLan: sourceLan,
          sourceIdentity: sourceIdentity,
        );
      }
      subtitlePlaybackTracks.removeWhere((track) => track.id == translated.id);
      if (selectedSubtitleTrackId.value == translated.id) {
        await setSubtitle(
          index,
          manual: true,
          translateManualSource: false,
        );
      }
      subtitleTranslationProgress.value = 0;
      subtitleTranslationRunning.value = false;
      subtitleTranslationStatus.value = uiTx('已删除译文轨');
    } catch (_) {
      subtitleTranslationStatus.value = uiTx('无法删除译文轨');
    }
  }

  void _resetSubtitleTranslation() {
    _subtitleGeneration++;
    _subtitleRequest++;
    _subtitleChunkSizeForVideo = Pref.subtitleChunkSize;
    _subtitleConcurrencyForVideo = Pref.subtitleConcurrency;
    _subtitleContextOverlapForVideo = Pref.subtitleContextOverlap;
    _subtitlePrefetchCountForVideo =
        Pref.uiTranslateAutoSubtitle
            ? Pref.subtitleTranslationPrefetchCount
            : 0;
    try {
      _subtitleProxiesForVideo = SubtitleTranslationProxy.parseMany(
        Pref.subtitleTranslationProxies,
        defaultType: Pref.subtitleTranslationProxyType == 'socks5'
            ? SubtitleTranslationProxyType.socks5
            : SubtitleTranslationProxyType.http,
      );
    } on FormatException {
      _subtitleProxiesForVideo = const [];
    }
    _subtitleSubscription?.detach();
    _subtitleSubscription = null;
    _pausedForSubtitleTranslation = false;
    _subtitleBufferGiveUp = false;
    _subtitlePauseStartedAt = null;
    _subtitlePositionWorker?.dispose();
    _subtitlePositionWorker = null;
    _subtitleRefreshTrackId = null;
    _subtitleRefreshGeneration = null;
    _subtitleRefreshRevision = null;
    _lastSubtitleRenderRevision = -1;
    _subtitleBufferBusy = false;
    _subtitleBufferUpdate = null;
    _lastSubtitleTrackUpdateAt = null;
    _sourceVttSubtitles.clear();
    subtitlePlaybackTracks.clear();
    selectedSubtitleTrackId.value = SubtitlePlaybackTrack.offId;
    selectedSecondarySubtitleTrackId.value = SubtitlePlaybackTrack.offId;
    _artifactPromotionInFlight.clear();
    _subtitleErrorNotifiedGeneration = -1;
    _manualSubtitle = false;
    subtitleTranslationStatus.value = '';
    subtitleTranslationProgress.value = 0;
    subtitleTranslationRunning.value = false;
    subtitleTranslationRetryAvailable.value = false;
  }

  Future<void> _selectPreferredSubtitle() async {
    if (isClosed || _manualSubtitle || subtitles.isEmpty) return;
    final generation = _subtitleGeneration;

    // 第一层：用户字幕偏好（SubtitlePrefType）。off / withoutAi / auto 是
    // 纯「选不选、选哪条源轨」的决策，完全尊重原逻辑；followLanguage 与
    // 默认（off）+ AI 翻译开启时进入第二层的智能解析。
    final pref = Pref.subtitlePreferenceV2;
    if (pref == SubtitlePrefType.off && !SubtitleTranslateService.needed) {
      await setSubtitle(0);
      return;
    }
    if (pref == SubtitlePrefType.on ||
        pref == SubtitlePrefType.withoutAi ||
        pref == SubtitlePrefType.auto) {
      final muted =
          pref != SubtitlePrefType.auto ||
          (PlatformUtils.isMobile &&
              (await FlutterVolumeController.getVolume() ?? 0.0) <= 0.0);
      final preferAi = pref == SubtitlePrefType.on || !muted;
      int idx = -1;
      if (preferAi) {
        // 3.8.9：**不要写死 idx = 1**。AI 轨未必排在第 2 条，写死会在
        // 「AI 轨不在这个位置」或「压根没有 AI 轨」时切到一条完全不相干的轨
        // （甚至切到别的语种轨）。这里按实际内容找：先找 AI 轨，没有就退回
        // 第一条中文字幕源轨（交给实时翻译）。
        for (var i = 0; i < subtitles.length; i++) {
          final s = subtitles[i];
          if (s.isAi || s.lan.startsWith('ai')) {
            idx = i + 1;
            break;
          }
        }
        if (idx < 0) {
          for (var i = 0; i < subtitles.length; i++) {
            if (subtitles[i].isChineseSourceTrack) {
              idx = i + 1;
              break;
            }
          }
        }
      } else {
        for (var i = 0; i < subtitles.length; i++) {
          if (!subtitles[i].lan.startsWith('ai')) {
            idx = i + 1;
            break;
          }
        }
      }
      await setSubtitle(idx <= 0 ? 0 : idx);
      if (idx > 0 &&
          SubtitleTranslateService.needed &&
          subtitles[idx - 1].isChineseSourceTrack &&
          Pref.uiTranslateLang != 'zh-CN') {
        unawaited(
          _startSubtitleTranslation(
            subtitles[idx - 1],
            idx,
            generation,
            allowNewTranslation: true,
          ),
        );
      }
      return;
    }

    // 第二层：智能解析（pref == followLanguage 或 off+AI 翻译开启）。
    // 优先挑与界面目标语言一致的原生轨（含 B 站官方译文轨），
    // 没有才退回中文源轨 + 后台实时翻译。
    final resolved = await SubtitleSourceResolver.resolve(
      tracks: subtitles,
      targetLanguage: Pref.uiTranslateLang,
      loadCues: (track) async {
        final sourceIndex = subtitles.indexOf(track);
        if (sourceIndex < 0) return const [];
        final uri = await _resolveVttUri(sourceIndex);
        if (uri == null) return const [];
        final source = vttSubtitles[sourceIndex];
        if (source == null) return const [];
        final vtt = source.isData
            ? source.id
            : await File(source.id).readAsString();
        return SubtitleCues.fromVtt(vtt);
      },
    );
    if (resolved != null &&
        !isClosed &&
        generation == _subtitleGeneration &&
        !_manualSubtitle) {
      final index = subtitles.indexOf(resolved.track) + 1;
      if (index > 0) {
        await setSubtitle(index);
        if (resolved.kind == SubtitleSourceKind.chineseTranslation &&
            Pref.uiTranslateLang != 'zh-CN') {
          unawaited(
            _startSubtitleTranslation(
              resolved.track,
              index,
              generation,
              allowNewTranslation: SubtitleTranslateService.needed,
            ),
          );
        }
        return;
      }
    }
    if (pref == SubtitlePrefType.off && !SubtitleTranslateService.needed) {
      await setSubtitle(0);
      return;
    }
    subtitleTranslationStatus.value = uiTx('字幕加载失败');
    subtitleTranslationRunning.value = false;
    _notifySubtitleError(generation, uiTx('字幕加载失败，请稍后重试'));
  }

  void _notifySubtitleError(int generation, String message) {
    if (_subtitleErrorNotifiedGeneration == generation) return;
    _subtitleErrorNotifiedGeneration = generation;
    SmartDialog.showToast(message);
  }

  Future<({int index, Subtitle track})?> _healthyRegularChineseFallback(
    int currentIndex,
  ) async {
    for (var i = 0; i < subtitles.length; i++) {
      final index = i + 1;
      final candidate = subtitles[i];
      final isAi = candidate.isAi || candidate.lan.startsWith('ai-');
      if (index == currentIndex || !candidate.isChineseSourceTrack || isAi) {
        continue;
      }
      final uri = await _resolveVttUri(i);
      if (uri == null || isClosed) continue;
      final source = vttSubtitles[i];
      if (source == null) continue;
      try {
        final vtt = source.isData
            ? source.id
            : await File(source.id).readAsString();
        if (SubtitleCues.hasSafePlaybackTimeline(SubtitleCues.fromVtt(vtt))) {
          return (index: index, track: candidate);
        }
      } catch (_) {
        // Try another Bilibili source track without interrupting playback.
      }
    }
    return null;
  }

  /// 译文轨的菜单标签：跟随当前界面目标语言自称名（如 Tiếng Việt / English）。
  String _translatedTrackLabel(SubtitleTranslationProgress progress) {
    final langName = UiTranslateService.to.currentLanguage.name;
    final percent = (progress.ratio * 100).round();
    if (progress.phase == SubtitleTranslationPhase.verifying) {
      return uiTxP('{0}（校验中）', [langName]);
    }
    if (progress.isComplete) return uiTxP('{0}（正在保存）', [langName]);
    if (progress.failedChunks > 0) {
      return uiTxP('{0}（重试中 {1}%）', [langName, percent]);
    }
    return uiTxP('{0}（翻译中 {1}%）', [langName, percent]);
  }

  Future<void> _promoteCompletedTranslation({
    required String videoKey,
    required int partCid,
    required String sourceLan,
    required String sourceIdentity,
    required String sessionKey,
    required String targetLanguage,
    required List<SubtitleCue> cues,
    required String vtt,
    required int generation,
  }) async {
    if (!_artifactPromotionInFlight.add(sourceIdentity)) return;
    try {
      final uiStillActive = !isClosed && generation == _subtitleGeneration;
      if (!SubtitleTranslationOutput.isCompleteTranslatedVtt(
        cues,
        vtt,
        targetLanguage: targetLanguage,
      )) {
        if (uiStillActive) {
          subtitleTranslationRunning.value = false;
          // 校验失败后必须给重试入口：只把 running 关掉，
          // 菜单会既不显示“重试”也不结束进度条。
          subtitleTranslationRetryAvailable.value = true;
          subtitleTranslationStatus.value = uiTx(
            '译文未完成或仍含中文，将只重试出错分块',
          );
        }
        return;
      }
      final directory = Directory(
        path.join(appSupportDirPath, 'subtitle_translations'),
      );
      await directory.create(recursive: true);
      final vttFile = File(path.join(directory.path, '$sourceIdentity.vtt'));
      final temp = File(
        '${vttFile.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
      );
      await temp.writeAsString(vtt, flush: true);
      try {
        await temp.rename(vttFile.path);
      } on FileSystemException {
        if (vttFile.existsSync()) await vttFile.delete();
        await temp.rename(vttFile.path);
      }
      final artifact = SubtitleTranslationArtifact(
        key: SubtitleTranslationArtifact.makeKey(
          videoKey: videoKey,
          cid: partCid,
          targetLanguage: targetLanguage,
          sourceLan: sourceLan,
          sourceIdentity: sourceIdentity,
        ),
        videoKey: videoKey,
        cid: partCid,
        targetLanguage: targetLanguage,
        sourceLan: sourceLan,
        sourceIdentity: sourceIdentity,
        cueCount: cues.length,
        verifierVersion: SubtitleTextQuality.verifierVersion,
        cacheFilePath: SubtitleTranslationJob.cacheFileFor(
          sessionKey,
          cues,
        ).path,
        vttFilePath: vttFile.path,
        completedAt: DateTime.now(),
      );
      final registered = await SubtitleTranslationArtifactRegistry.shared
          .registerVerified(
            artifact,
            verify: () async {
              if (!vttFile.existsSync()) return false;
              return SubtitleTranslationOutput.isCompleteTranslatedVtt(
                cues,
                await vttFile.readAsString(),
                targetLanguage: targetLanguage,
              );
            },
          );
      if (!registered) {
        if (uiStillActive) {
          subtitleTranslationRunning.value = false;
          subtitleTranslationRetryAvailable.value = true;
          subtitleTranslationStatus.value = uiTx(
            '译文未通过校验或无法保存，点击重试',
          );
        }
        return;
      }
      SubtitleTranslationBackgroundService.markComplete(
        videoKey: videoKey,
        cid: partCid,
        language: targetLanguage,
      );
      if (!uiStillActive) return;
      final current = subtitlePlaybackTracks.firstWhereOrNull(
        (track) => track.id == 'subtitle:translated:$sourceIdentity',
      );
      if (current != null) {
        _upsertTranslatedTrack(
          current.copyWith(
            label: uiTxP('{0}（AI 译文）', [
              UiTranslateService.to.currentLanguage.name,
            ]),
            phase: SubtitlePlaybackTrackPhase.ready,
            isComplete: true,
            progress: 1,
            failedChunks: 0,
            vtt: vtt,
          ),
        );
      }
      subtitleTranslationProgress.value = 1;
      subtitleTranslationRunning.value = false;
      subtitleTranslationStatus.value = uiTx('译文已校验并保存到设备');
    } catch (error) {
      // 这个 future 是 unawaited 挂进事件循环的：不 catch 的话，
      // 磁盘/索引异常会变成未处理异常，UI 却永远停在“正在保存”。
      if (!isClosed && generation == _subtitleGeneration) {
        subtitleTranslationRunning.value = false;
        subtitleTranslationRetryAvailable.value = true;
        subtitleTranslationStatus.value = uiTxP(
          '无法开始翻译字幕，点击重试（{0}）',
          ['${error.runtimeType}'],
        );
      }
    } finally {
      _artifactPromotionInFlight.remove(sourceIdentity);
    }
  }

  Future<void> _startSubtitleTranslation(
    Subtitle track,
    int index,
    int generation, {
    required bool allowNewTranslation,
    bool allowManualCacheRestore = false,
    bool manual = false,
  }) async {
    // 3.8.9：自动与手动分层。
    //
    // 「自动翻译字幕」开关（默认开）只该管**自动**发起的那几条路径
    // （播放页选轨、后台预翻译）；用户自己点「翻译字幕 / 重试 / 选中文(AI)轨」
    // 属于手动，必须无视这个开关，否则开关会把用户自己的操作也一起禁掉。
    final autoAllowed = manual || Pref.uiTranslateAutoSubtitle;
    final canStartTranslation =
        allowNewTranslation && SubtitleTranslateService.needed && autoAllowed;
    if (canStartTranslation) {
      subtitleTranslationStatus.value = uiTx('正在准备实时翻译字幕');
      subtitleTranslationProgress.value = 0;
      subtitleTranslationRunning.value = true;
    } else {
      // Keep the Chinese track visible and explain why no request is sent.
      // A completed local cache can still replace it below.
      subtitleTranslationStatus.value = uiTx(
        !manual && !Pref.uiTranslateAutoSubtitle
            ? '自动翻译字幕已关闭；可手动点击字幕翻译按钮'
            : '正在显示中文字幕；请开启AI翻译以翻译字幕',
      );
      subtitleTranslationProgress.value = 0;
      subtitleTranslationRunning.value = false;
    }
    try {
      List<SubtitleCue> cues;
      // Source VTT is retained separately after translated VTT replaces the
      // active player track. Always build cache identity from the source so a
      // manual return to this track finds the same durable checkpoint.
      final cached = _sourceVttSubtitles[index - 1] ?? vttSubtitles[index - 1];
      if (cached != null) {
        _sourceVttSubtitles.putIfAbsent(index - 1, () => cached);
        cues = SubtitleCues.fromVtt(
          cached.isData ? cached.id : await File(cached.id).readAsString(),
        );
      } else {
        final body = await VideoHttp.fetchSubtitleBodyFor(track);
        if (body == null) throw StateError('No subtitle body');
        cues = SubtitleCues.fromBody(body);
      }
      if (cues.isEmpty) throw StateError('No subtitle cues');
      if (!SubtitleCues.hasSafePlaybackTimeline(cues)) {
        // AI transcripts can contain a run of identical cue ranges. Prefer a
        // regular Chinese source when it has a usable timeline rather than
        // translating a track that mpv would stack or exhaust prematurely.
        final isAi = track.isAi || track.lan.startsWith('ai-');
        final fallback = isAi
            ? await _healthyRegularChineseFallback(index)
            : null;
        if (fallback != null &&
            !isClosed &&
            generation == _subtitleGeneration &&
            (!_manualSubtitle || allowManualCacheRestore)) {
          await setSubtitle(fallback.index);
          if (!isClosed &&
              generation == _subtitleGeneration &&
              vttSubtitlesIndex.value == fallback.index) {
            return await _startSubtitleTranslation(
              fallback.track,
              fallback.index,
              generation,
              allowNewTranslation: allowNewTranslation,
              allowManualCacheRestore: allowManualCacheRestore,
              manual: manual,
            );
          }
          return;
        }
        subtitleTranslationRunning.value = false;
        subtitleTranslationStatus.value = uiTx('源字幕时间轴异常，已保留原字幕');
        return;
      }
      if (isClosed || generation != _subtitleGeneration) {
        return;
      }
      final target = Pref.uiTranslateLang;
      if (canStartTranslation) {
        subtitleTranslationStatus.value = uiTxP(
          '正在实时翻译字幕：{0}/{1}句（{2}%）',
          [0, cues.length, 0],
        );
      }
      final proxyPool = SubtitleTranslationProxyPool.shared(
        _subtitleProxiesForVideo,
        directWorkers: _subtitleConcurrencyForVideo,
      );
      final videoKey = _subtitleVideoKey;
      final partCid = cid.value;
      final sessionKey = '$videoKey/$partCid/${track.lan}/$target';
      final sourceIdentity = SubtitleTranslationJob.cacheIdentity(
        sessionKey,
        cues,
      );
      final translatedTrackId = 'subtitle:translated:$sourceIdentity';
      // Capture the current part's settings. Changes apply from the next part
      // and cannot silently resize an already-running background job.
      final prefetchTargets = _capturePlaylistSubtitleTargets(
        _subtitlePrefetchCountForVideo,
      );
      // 协调器主动放弃（连续 3 轮无进展）时 whenComplete 会完成，但最后一次
      // onUpdate 仍可能带着 failedChunks、running=true。以前这里只清理监听，
      // 播放页底部的字幕进度条就永远停在“翻译中”。
      SubtitleTranslationProgress? latestProgress;
      final subscription = SubtitleTranslationCoordinator.attach(
        key: sourceIdentity,
        allowNewTranslation: canStartTranslation,
        priority: SubtitleTranslationPriority.playback,
        createJob: (onUpdate, priority) => SubtitleTranslationJob(
          cues: cues,
          chunkSize: _subtitleChunkSizeForVideo,
          initialChunkSize: 8,
          concurrency: proxyPool.workerCount,
          contextOverlap: _subtitleContextOverlapForVideo,
          targetLanguage: target,
          resumeAheadSeconds:
              Pref.subtitleTranslationResumeAheadSeconds.toDouble(),
          // 播放页：单块超时收紧到 15s、最多重试 1 次（快速失败 → 当前块判失败后
          // 由 shouldBlockPlayback 降级放行，不再长时间卡住播放）。后台预翻译仍用默认 60s。
          attemptTimeout: const Duration(seconds: 15),
          maxRetries: 1,
          translate: (lines) async {
            if (Pref.uiTranslateLang != target) {
              throw StateError('Subtitle language changed');
            }
            final isPlayback =
                priority.value == SubtitleTranslationPriority.playback;
            final isMicroFirst = isPlayback && lines.length <= 8;
            final translated = await SubtitleTranslateService.translateChunk(
              lines,
              contextHint: _currentVideoTitle(),
              fastLane: isPlayback,
              pool: isMicroFirst
                  ? AiStreamPool.interactive
                  : AiStreamPool.background,
              receiveTimeout: isMicroFirst
                  ? const Duration(seconds: 12)
                  : const Duration(seconds: 15),
            );
            if (Pref.uiTranslateLang != target) {
              throw StateError('Subtitle language changed');
            }
            return translated;
          },
          translateWithContext: (lines, context) async {
            if (Pref.uiTranslateLang != target) {
              throw StateError('Subtitle language changed');
            }
            final isPlayback =
                priority.value == SubtitleTranslationPriority.playback;
            final isMicroFirst = isPlayback && lines.length <= 8;
            final translated = await proxyPool.run(
              (proxy) async {
                try {
                  return await SubtitleTranslateService.translateChunk(
                    lines,
                    contextLines: context,
                    contextHint: _currentVideoTitle(),
                    proxy: proxy,
                    fastLane: isPlayback,
                    pool: isMicroFirst
                        ? AiStreamPool.interactive
                        : AiStreamPool.background,
                    receiveTimeout: isMicroFirst
                        ? const Duration(seconds: 12)
                        : const Duration(seconds: 15),
                  );
                } on AiApiException catch (error) {
                  if (proxy != null &&
                      SubtitleTranslationProxyPool.shouldCooldownStatus(
                        error.statusCode,
                      )) {
                    proxyPool.markUnavailable(proxy);
                  }
                  rethrow;
                }
              },
              priorityHandle: priority,
            );
            if (Pref.uiTranslateLang != target) {
              throw StateError('Subtitle language changed');
            }
            return translated;
          },
          cacheKey: sessionKey,
          positionSeconds: plPlayerController.position.value,
          onUpdate: onUpdate,
        ),
        onUpdate: (vtt, progress) {
          if (isClosed || generation != _subtitleGeneration) return;
          latestProgress = progress;
          final timelineValid = progress.isComplete
              ? SubtitleCues.hasSameTimeline(cues, vtt)
              : SubtitleCues.hasTimelineSubset(cues, vtt);
          // 「译文含汉字」只在目标语言本身不使用汉字时才是错误。
          // 繁體中文/粵語/吳語/閩南語/日語/韓語的译文本来就带汉字，
          // 以前这里无条件拒收，导致这些语言永远挂不上译文轨、
          // 状态一直停在「译文仍含中文，正在重试出错分块」。
          final translatedCues = SubtitleCues.fromVtt(vtt);
          final containsHan =
              !SubtitleTranslationOutput.targetUsesHan(target) &&
              translatedCues.any(
                (cue) => SubtitleTextQuality.containsHan(cue.text),
              );
          final hasDegenerate = translatedCues.any(
            (cue) => SubtitleTextQuality.looksDegenerateText(cue.text),
          );
          if (!timelineValid || containsHan || hasDegenerate) {
            subtitleTranslationRunning.value = false;
            subtitleTranslationRetryAvailable.value = true;
            subtitleTranslationStatus.value = uiTx(
              hasDegenerate
                  ? '译文出现异常重复，正在重试出错分块'
                  : containsHan
                  ? '译文仍含中文，正在重试出错分块'
                  : '译文时间轴异常，正在重试出错分块',
            );
            return;
          }
          final percent = (progress.ratio * 100).round();
          subtitleTranslationProgress.value = progress.ratio;
          subtitleTranslationRetryAvailable.value = progress.failedChunks > 0;
          subtitleTranslationRunning.value =
              canStartTranslation && !progress.isComplete;
          subtitleTranslationStatus.value =
              !canStartTranslation && !progress.isComplete
              ? uiTx('正在显示中文字幕；请开启AI翻译以翻译字幕')
              : progress.phase == SubtitleTranslationPhase.verifying
              ? uiTxP('正在校验字幕译文：{0}/{1} 句', [
                  progress.verifiedCues,
                  progress.totalCues,
                ])
              : progress.failedChunks > 0
              ? uiTxP(
                  '字幕翻译将在后台重试：已处理{0}/{1}句（{2}%），'
                  '已翻译{3}句，{4}个分块待重试',
                  [
                    progress.processedCues,
                    progress.totalCues,
                    percent,
                    progress.translatedCues,
                    progress.failedChunks,
                  ],
                )
              : progress.isComplete
              ? uiTx('正在保存已校验的字幕译文')
              : SubtitleRealtimeBufferPolicy.canStart(
                  progress,
                  Pref.subtitleTranslationResumeAheadSeconds.toDouble(),
                )
              ? uiTxP('可以开始观看：已翻译 {0}/{1} 句（{2}%）', [
                  progress.translatedCues,
                  progress.totalCues,
                  percent,
                ])
              : uiTxP(
                  '正在实时翻译字幕：{0}/{1}句（{2}%）',
                  [
                    progress.processedCues,
                    progress.totalCues,
                    percent,
                  ],
                );
          final translatedTrack = SubtitlePlaybackTrack(
            id: translatedTrackId,
            label: _translatedTrackLabel(progress),
            language: SubtitleSourceResolver.primaryLanguageTag(target),
            kind: SubtitlePlaybackTrackKind.translated,
            phase:
                progress.isComplete ||
                    progress.phase == SubtitleTranslationPhase.verifying
                ? SubtitlePlaybackTrackPhase.verifying
                : progress.failedChunks > 0
                ? SubtitlePlaybackTrackPhase.retrying
                : SubtitlePlaybackTrackPhase.translating,
            sourceIndex: index - 1,
            sourceLan: track.lan,
            isComplete: false,
            progress: progress.ratio,
            translatedCues: progress.translatedCues,
            verifiedCues: progress.verifiedCues,
            totalCues: progress.totalCues,
            failedChunks: progress.failedChunks,
            vtt: vtt,
            cacheIdentity: sourceIdentity,
          );
          _upsertTranslatedTrack(translatedTrack);
          if (progress.isComplete) {
            unawaited(
              _promoteCompletedTranslation(
                videoKey: videoKey,
                partCid: partCid,
                sourceLan: track.lan,
                sourceIdentity: sourceIdentity,
                sessionKey: sessionKey,
                targetLanguage: target,
                cues: cues,
                vtt: vtt,
                generation: generation,
              ),
            );
          }
          _scheduleSubtitleBufferUpdate(
            translatedTrackId,
            generation,
            canStartTranslation,
            progress,
          );
        },
      );
      if (canStartTranslation) {
        for (final prefetchTarget in prefetchTargets) {
          unawaited(_prefetchPlaylistSubtitle(prefetchTarget));
        }
      }
      _subtitleSubscription?.detach();
      _subtitleSubscription = subscription;
      if (isClosed || generation != _subtitleGeneration) {
        subscription.detach();
        if (identical(_subtitleSubscription, subscription)) {
          _subtitleSubscription = null;
        }
        return;
      }
      _subtitlePositionWorker?.dispose();
      // 起播定位必须在挂监听之前先写进去。
      //
      // `_autoStartSubtitleTranslation`（onInit）已经用「位置 0」建好了同一个
      // 缓存身份键的会话；这里的 attach 命中同一个键，协调器只会复用会话、
      // **不会**再调 createJob，上面那个 `positionSeconds:` 参数因此被丢弃。
      // 后果：`_nearestPending` 永远按位置 0 排序，从 30:00 续播也要先把前
      // 30 分钟逐块翻完才轮到正在看的那一段——这就是「从中间点进去要等很久」。
      //
      // 先写真实位置，再挂 ever 监听；位置本来就是 0（从头看）时是空操作，
      // 原有行为完全不变。
      subscription.primePosition(plPlayerController.position.value);
      _subtitlePositionWorker = ever<int>(
        plPlayerController.position,
        subscription.setPosition,
      );
      unawaited(
        subscription.whenComplete.then((_) async {
          if (identical(_subtitleSubscription, subscription)) {
            _subtitlePositionWorker?.dispose();
            _subtitlePositionWorker = null;
            _subtitleSubscription = null;
          }
          if (isClosed ||
              generation != _subtitleGeneration ||
              !canStartTranslation) {
            return;
          }
          final progress = latestProgress;
          if (progress != null && progress.isComplete) return;
          // 会话已经结束但译文没有完成：必须在这里落成“失败/可重试”，
          // 否则播放页的 LinearProgressIndicator 会永远转下去。
          subtitleTranslationRunning.value = false;
          subtitleTranslationRetryAvailable.value = true;
          subtitleTranslationProgress.value = progress?.ratio ?? 0;
          // 会话已经放弃（连续无进展收尾）或失败结束：还停在「为翻译暂停」
          // 就永远等不到恢复条件——这里直接恢复播放，重试交给手动入口。
          if (_pausedForSubtitleTranslation) {
            _pausedForSubtitleTranslation = false;
            if (!_abandonedForAudio && !plPlayerController.suspendedForAudio) {
              await PlPlayerController.playIfExists();
            }
          }
          final failedChunks = progress?.failedChunks ?? 0;
          final cause = subscription.lastError;
          subtitleTranslationStatus.value = progress == null
              ? uiTx('字幕翻译没有开始，点击重试')
              : failedChunks > 0
              ? (cause == null
                    ? uiTxP('还有 {0} 个分块出错，点击重试', [failedChunks])
                    : uiTxP('还有 {0} 个分块出错（{1}），点击重试', [
                        failedChunks,
                        '${cause.runtimeType}',
                      ]))
              : uiTx('字幕翻译没有开始，点击重试');
        }),
      );
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('subtitle translation setup failed: $error\n$stackTrace');
      }
      if (!isClosed && generation == _subtitleGeneration && !_manualSubtitle) {
        subtitleTranslationStatus.value = uiTx('字幕翻译启动失败，正在保留原字幕');
        subtitleTranslationRunning.value = false;
        subtitleTranslationRetryAvailable.value = true;
        _notifySubtitleError(generation, uiTx('字幕翻译启动失败，正在保留原字幕'));
      }
    }
  }

  void _scheduleSubtitleBufferUpdate(
    String trackId,
    int generation,
    bool canBuffer,
    SubtitleTranslationProgress progress,
  ) {
    _subtitleBufferUpdate = (
      trackId: trackId,
      generation: generation,
      canBuffer: canBuffer,
      progress: progress,
    );
    if (_subtitleBufferBusy) return;
    _subtitleBufferBusy = true;
    unawaited(_drainSubtitleBufferUpdates());
  }

  Future<void> _drainSubtitleBufferUpdates() async {
    try {
      while (_subtitleBufferUpdate != null) {
        final update = _subtitleBufferUpdate!;
        _subtitleBufferUpdate = null;
        await _applySubtitleBufferUpdate(update);
      }
    } finally {
      _subtitleBufferBusy = false;
      if (_subtitleBufferUpdate != null && !isClosed) {
        _scheduleSubtitleBufferUpdate(
          _subtitleBufferUpdate!.trackId,
          _subtitleBufferUpdate!.generation,
          _subtitleBufferUpdate!.canBuffer,
          _subtitleBufferUpdate!.progress,
        );
      }
    }
  }

  Future<void> _applySubtitleBufferUpdate(
    _SubtitleBufferUpdate update,
  ) async {
    if (isClosed || update.generation != _subtitleGeneration) return;
    final progress = update.progress;
    if (!update.canBuffer && !progress.isComplete) return;
    final selectedTrack = selectedSubtitleTrackId.value;
    final translatedSelected = selectedTrack == update.trackId;
    // Manual Chinese/off selection owns the current part. A manually selected
    // Vietnamese track still receives realtime refreshes and buffering.
    if (_manualSubtitle && !translatedSelected) return;

    final waitForComplete = Pref.subtitleTranslationWaitForComplete;
    final autoPauseForBuffer = Pref.subtitleTranslationAutoPauseForBuffer;
    // 之前因缓冲不足被暂停、而当前设置已不再要求暂停：先恢复播放，
    // 再走下面的常规判定（他的方案里 retryExhausted 也会触发恢复；
    // 我们这边会话放弃统一在 whenComplete 处理）。
    if (_pausedForSubtitleTranslation && !waitForComplete && !autoPauseForBuffer) {
      _pausedForSubtitleTranslation = false;
      _subtitlePauseStartedAt = null;
      if (!_abandonedForAudio && !plPlayerController.suspendedForAudio) {
        await PlPlayerController.playIfExists();
      }
    }
    final realtimeReady = progress.isComplete || progress.currentPositionCovered;
    final mustWait = SubtitleRealtimeBufferPolicy.shouldBlockPlayback(
      progress,
      waitForComplete: waitForComplete,
      autoPauseForBuffer: autoPauseForBuffer,
      translatedTrackSelected: translatedSelected,
      resumeAheadSeconds:
          Pref.subtitleTranslationResumeAheadSeconds.toDouble(),
    );

    if (mustWait) {
      if (!_manualSubtitle &&
          selectedTrack != SubtitlePlaybackTrack.offId &&
          !translatedSelected) {
        await setSubtitle(0);
      }
      // 降级放行只作用于「实时缓冲自动暂停」路径；用户显式勾选「等翻译完成再播放」时
      // 仍保持等待，其失败兜底交给协调器收尾（whenComplete）恢复。
      if (!waitForComplete) {
        // P1：已为字幕暂停，但用户手动把播放点开了（暂停标记还在而播放器在放）：
        // 尊重用户意图，进入「本段降级放行」，本次不再自动暂停。
        if (_pausedForSubtitleTranslation &&
            plPlayerController.playerStatus.isPlaying) {
          _pausedForSubtitleTranslation = false;
          _subtitleBufferGiveUp = true;
        }
        // P3：为等当前块译出而暂停已超过宽限（上游慢/挂），放弃阻塞、放行原文继续播；
        // 后台协调器仍会在后续轮次重试该块，用户也可点击重试。
        if (!_subtitleBufferGiveUp &&
            _pausedForSubtitleTranslation &&
            _subtitlePauseStartedAt != null &&
            DateTime.now().difference(_subtitlePauseStartedAt!) >=
                const Duration(seconds: 12)) {
          _subtitleBufferGiveUp = true;
        }
        if (_subtitleBufferGiveUp) {
          _pausedForSubtitleTranslation = false;
          _subtitlePauseStartedAt = null;
          if (!plPlayerController.playerStatus.isPlaying &&
              !_abandonedForAudio &&
              !plPlayerController.suspendedForAudio) {
            await PlPlayerController.playIfExists();
          }
          subtitleTranslationStatus.value = progress.failedChunks > 0
              ? uiTxP(
                  '本段暂无译文，正在后台重试（{0} 个分块出错，可点重试）',
                  [progress.failedChunks],
                )
              : uiTx('本段暂无译文，正在后台翻译，已继续播放');
          return;
        }
      }
      if (plPlayerController.playerStatus.isPlaying) {
        _pausedForSubtitleTranslation = true;
        _subtitlePauseStartedAt ??= DateTime.now();
        await PlPlayerController.pauseIfExists();
      }
      if (waitForComplete) {
        subtitleTranslationStatus.value = uiTxP(
          '正在等待字幕翻译完成：{0}/{1} 句',
          [progress.translatedCues, progress.totalCues],
        );
      } else if (!progress.currentPositionCovered) {
        subtitleTranslationStatus.value = uiTx('正在翻译当前播放段');
      } else {
        subtitleTranslationStatus.value = uiTxP(
          '正在缓冲字幕译文：{0}/60 秒',
          [progress.coverageAheadSeconds.floor().clamp(0, 60)],
        );
      }
      return;
    }

    // 不再阻塞：清除降级/计时状态，恢复正常放行。
    _subtitleBufferGiveUp = false;
    _subtitlePauseStartedAt = null;

    final now = DateTime.now();
    final renderChanged = progress.renderRevision > _lastSubtitleRenderRevision;
    final refreshDue =
        progress.isComplete ||
        !translatedSelected ||
        _lastSubtitleTrackUpdateAt == null ||
        now.difference(_lastSubtitleTrackUpdateAt!) >=
            const Duration(milliseconds: 1200);
    if (renderChanged && refreshDue) {
      _lastSubtitleTrackUpdateAt = now;
      await _refreshTranslatedSubtitle(
        update.trackId,
        update.generation,
        progress.renderRevision,
      );
    }
    if (_pausedForSubtitleTranslation &&
        selectedSubtitleTrackId.value == update.trackId &&
        (progress.isComplete || realtimeReady)) {
      _pausedForSubtitleTranslation = false;
      _subtitlePauseStartedAt = null;
      if (!_abandonedForAudio && !plPlayerController.suspendedForAudio) {
        await PlPlayerController.playIfExists();
      }
    }
  }

  Future<void> _refreshTranslatedSubtitle(
    String trackId,
    int generation,
    int renderRevision,
  ) async {
    _subtitleRefreshTrackId = trackId;
    _subtitleRefreshGeneration = generation;
    _subtitleRefreshRevision = renderRevision;
    if (_subtitleRefreshBusy) return;
    _subtitleRefreshBusy = true;
    try {
      while (_subtitleRefreshTrackId != null) {
        final next = _subtitleRefreshTrackId!;
        final nextGeneration = _subtitleRefreshGeneration;
        final nextRevision = _subtitleRefreshRevision;
        _subtitleRefreshTrackId = null;
        _subtitleRefreshGeneration = null;
        _subtitleRefreshRevision = null;
        if (!isClosed &&
            nextGeneration == _subtitleGeneration &&
            (!_manualSubtitle || selectedSubtitleTrackId.value == next)) {
          try {
            await setSubtitleById(next);
            if (selectedSubtitleTrackId.value == next &&
                nextRevision != null &&
                nextRevision > _lastSubtitleRenderRevision) {
              _lastSubtitleRenderRevision = nextRevision;
            }
          } catch (error, stackTrace) {
            if (kDebugMode) {
              debugPrint(
                'translated subtitle track refresh failed: '
                '$error\n$stackTrace',
              );
            }
            subtitleTranslationStatus.value = uiTx('译文已保存，但播放器暂时无法挂载译文轨');
          }
        }
      }
    } finally {
      _subtitleRefreshBusy = false;
    }
  }

  List<_SubtitlePrefetchTarget> _capturePlaylistSubtitleTargets(int count) {
    if (count <= 0) return const [];
    try {
      List<dynamic>? entries;
      if (isPlayAll && mediaList.isNotEmpty) {
        entries = mediaList;
      }
      if (entries == null &&
          isUgc &&
          Get.isRegistered<UgcIntroController>(tag: heroTag)) {
        final pages = Get.find<UgcIntroController>(tag: heroTag)
            .videoDetail
            .value
            .pages;
        if (pages != null && pages.length > 1) entries = pages;
      }
      if (entries == null &&
          Get.isRegistered<PgcIntroController>(tag: heroTag)) {
        final episodes = Get.find<PgcIntroController>(tag: heroTag)
            .pgcItem
            .episodes;
        if (episodes != null && episodes.length > 1) entries = episodes;
      }
      if (entries == null) return const [];
      final selected = selectSubtitlePrefetchEntries<dynamic>(
        entries: entries,
        currentCid: cid.value,
        count: count,
        cidOf: (entry) => entry?.cid as int?,
        identityOf: (entry) {
          final entryCid = entry?.cid as int?;
          final entryBvid = (entry?.bvid as String?) ?? bvid;
          return '$entryBvid/$entryCid';
        },
      );
      final targets = <_SubtitlePrefetchTarget>[];
      for (final entry in selected) {
        final nextCid = entry?.cid as int?;
        if (nextCid == null) continue;
        final nextBvid = (entry?.bvid as String?) ?? bvid;
        final rawEpId = entry?.epId ?? entry?.id;
        targets.add((
          bvid: nextBvid,
          videoKey: subtitleVideoKeyFor(
            bvid: nextBvid,
            epId: rawEpId is int ? rawEpId : null,
            seasonId: seasonId,
          ),
          cid: nextCid,
          epId: rawEpId is int ? rawEpId : null,
          // seasonId 与这一集有没有 epId 无关：以前被写成同一个条件，
          // 只有 epId 为空但 seasonId 有效的剧集会把 seasonId 丢掉。
          seasonId: seasonId,
          targetLanguage: Pref.uiTranslateLang,
          chunkSize: _subtitleChunkSizeForVideo,
          concurrency: _subtitleConcurrencyForVideo,
          contextOverlap: _subtitleContextOverlapForVideo,
          proxies: List<SubtitleTranslationProxy>.of(
            _subtitleProxiesForVideo,
          ),
        ));
      }
      return targets;
    } catch (_) {
      // The current video can still play if its optional playlist is malformed.
      return const [];
    }
  }

  static Future<void> _prefetchPlaylistSubtitle(
    _SubtitlePrefetchTarget target,
  ) async {
    final videoKey = target.videoKey;
    if (videoKey.isEmpty) return;
    final prefetchKey = '$videoKey/${target.cid}/${target.targetLanguage}';
    if (!_subtitlePrefetchInFlight.add(prefetchKey)) return;
    try {
      final playInfo = await VideoHttp.playInfo(
        bvid: target.bvid.isEmpty ? null : target.bvid,
        cid: target.cid,
        seasonId: target.seasonId,
        epId: target.epId,
      );
      if (Pref.uiTranslateLang != target.targetLanguage) return;
      if (playInfo case Success(:final response)) {
        final tracks = response.subtitle?.subtitles;
        if (tracks == null || tracks.isEmpty) return;
        final choices = List<Subtitle>.of(tracks);
        Subtitle? sourceTrack;
        List<SubtitleCue>? cues;
        while (choices.isNotEmpty &&
            Pref.uiTranslateLang == target.targetLanguage) {
          final selection = SubtitleSelectionPolicy.choose(
            choices,
            target.targetLanguage,
            canTranslate: SubtitleTranslateService.needed,
          );
          if (selection.index == 0) return;
          final candidate = choices[selection.index - 1];
          final body = await VideoHttp.fetchSubtitleBodyFor(candidate);
          final parsed = body == null
              ? const <SubtitleCue>[]
              : SubtitleCues.fromBody(body);
          final usable =
              parsed.isNotEmpty && SubtitleCues.hasSafePlaybackTimeline(parsed);
          if (!selection.translate) {
            // B 站偶尔会列出一条下载即 404 / 空 body 的目标语言轨。
            // 主链路 SubtitleSourceResolver 会验证后回退中文源；预取以前
            // 看到「有现成译文」就直接 return，于是这一集永远没有译文。
            if (usable) return;
            choices.remove(candidate);
            continue;
          }
          if (usable) {
            sourceTrack = candidate;
            cues = parsed;
            break;
          }
          choices.remove(candidate);
        }
        if (sourceTrack == null || cues == null) return;
        final selectedSourceTrack = sourceTrack;
        final selectedCues = cues;
        final targetLanguage = target.targetLanguage;
        final cacheKey =
            '$videoKey/${target.cid}/${selectedSourceTrack.lan}/$targetLanguage';
        final proxyPool = SubtitleTranslationProxyPool.shared(
          target.proxies,
          directWorkers: target.concurrency,
        );
        final sourceIdentity = SubtitleTranslationJob.cacheIdentity(
          cacheKey,
          selectedCues,
        );
        final existing = await SubtitleTranslationArtifactRegistry.shared.find(
          videoKey: videoKey,
          cid: target.cid,
          targetLanguage: targetLanguage,
          sourceLan: selectedSourceTrack.lan,
          sourceIdentity: sourceIdentity,
        );
        if (existing != null &&
            existing.verifierVersion == SubtitleTextQuality.verifierVersion) {
          try {
            final file = File(existing.vttFilePath);
            if (file.existsSync() &&
                SubtitleTranslationOutput.isCompleteTranslatedVtt(
                  selectedCues,
                  await file.readAsString(),
                  targetLanguage: targetLanguage,
                )) {
              return;
            }
          } catch (_) {
            // Fall through and repair only the incomplete checkpoint chunks.
          }
        }
        String? readyVtt;
        final subscription = SubtitleTranslationCoordinator.attach(
          key: sourceIdentity,
          allowNewTranslation: true,
          priority: SubtitleTranslationPriority.playlistPrefetch,
          createJob: (onUpdate, priority) => SubtitleTranslationJob(
            cues: selectedCues,
            chunkSize: target.chunkSize,
            concurrency: proxyPool.workerCount,
            contextOverlap: target.contextOverlap,
            targetLanguage: targetLanguage,
            resumeAheadSeconds:
                Pref.subtitleTranslationResumeAheadSeconds.toDouble(),
            cacheKey: cacheKey,
            onUpdate: onUpdate,
            translate: SubtitleTranslateService.translateChunk,
            translateWithContext: (lines, context) => proxyPool.run(
              (proxy) async {
                try {
                  return await SubtitleTranslateService.translateChunk(
                    lines,
                    contextLines: context,
                    proxy: proxy,
                  );
                } on AiApiException catch (error) {
                  if (proxy != null &&
                      SubtitleTranslationProxyPool.shouldCooldownStatus(
                        error.statusCode,
                      )) {
                    proxyPool.markUnavailable(proxy);
                  }
                  rethrow;
                }
              },
              priorityHandle: priority,
            ),
          ),
          onUpdate: (vtt, progress) {
            if (progress.isComplete) readyVtt = vtt;
          },
        );
        try {
          await subscription.whenComplete;
        } finally {
          subscription.detach();
        }
        final vtt = readyVtt;
        if (vtt != null) {
          final registered =
              await SubtitleTranslationBackgroundService.registerCompletedArtifact(
                videoKey: videoKey,
                cid: target.cid,
                targetLanguage: targetLanguage,
                sourceLan: selectedSourceTrack.lan,
                sourceIdentity: sourceIdentity,
                cacheKey: cacheKey,
                cues: selectedCues,
                vtt: vtt,
              );
          if (registered) {
            SubtitleTranslationBackgroundService.markComplete(
              videoKey: videoKey,
              cid: target.cid,
              language: targetLanguage,
            );
          }
        }
      }
    } on FormatException {
      // Invalid optional proxy input must never interrupt playback.
    } catch (_) {
      // Prefetch is best effort; the next video will still translate on open.
    } finally {
      _subtitlePrefetchInFlight.remove(prefetchKey);
    }
  }

  // 副字幕(双语字幕):0 表示关闭,>0 对应 subtitles[index - 1]
  late final RxInt vttSecondarySubtitlesIndex = 0.obs;

  Future<void> setSecondarySubtitleById(String trackId) async {
    final player = plPlayerController.videoPlayerController;
    if (trackId == SubtitlePlaybackTrack.offId ||
        trackId == selectedSubtitleTrackId.value) {
      selectedSecondarySubtitleTrackId.value = SubtitlePlaybackTrack.offId;
      vttSecondarySubtitlesIndex.value = 0;
      await player?.setSecondarySubtitleTrack(.no());
      return;
    }
    if (player == null) return;
    final track = subtitlePlaybackTracks.firstWhereOrNull(
      (candidate) => candidate.id == trackId,
    );
    if (track == null) return;
    String? uri;
    if (track.isTranslated) {
      final vtt = track.vtt;
      if (vtt == null) return;
      uri = await _persistPlaybackTrackVtt(track.id, vtt);
    } else if (track.sourceIndex case final sourceIndex?) {
      uri = await _resolveVttUri(sourceIndex);
    }
    if (isClosed || uri == null) return;
    await player.setSecondarySubtitleTrack(
      SubtitleTrack(uri, track.label, track.language, uri: true),
    );
    selectedSecondarySubtitleTrackId.value = track.id;
    vttSecondarySubtitlesIndex.value = (track.sourceIndex ?? -1) + 1;
  }

  Future<void> setSecondarySubtitle(int index) async {
    final player = plPlayerController.videoPlayerController;

    // index == 主字幕轨为防御性兜底(UI 已置灰该项),与 setSubtitle 的
    // 守卫同规则:冲突时副字幕让位,即视为关闭副字幕。
    if (index <= 0 || index == vttSubtitlesIndex.value) {
      vttSecondarySubtitlesIndex.value = 0;
      selectedSecondarySubtitleTrackId.value = SubtitlePlaybackTrack.offId;
      await player?.setSecondarySubtitleTrack(.no());
      return;
    }

    if (player == null) return;

    final subUri = await _resolveVttUri(index - 1);
    if (isClosed || subUri == null) return;
    final sub = subtitles[index - 1];
    await player.setSecondarySubtitleTrack(
      SubtitleTrack(subUri, sub.lanDoc, sub.lan, uri: true),
    );
    vttSecondarySubtitlesIndex.value = index;
    selectedSecondarySubtitleTrackId.value =
        _sourcePlaybackTrack(index - 1)?.id ?? SubtitlePlaybackTrack.offId;
  }

  /// Returns a player-readable VTT path. Inline VTT used to be passed as a
  /// `memory://` URI, which mpv can accept intermittently but cannot reopen
  /// reliably after subtitle changes. Materializing it to app storage makes
  /// both original and translated tracks stable across reselects.
  Future<String?> _resolveVttUri(int subIdx) async {
    if (subIdx < 0 || subIdx >= subtitles.length) return null;
    final generation = _subtitleGeneration;
    final track = subtitles[subIdx];
    ({bool isData, String id})? subtitle = vttSubtitles[subIdx];
    if (subtitle == null) {
      if (track.subtitleUrlCandidates.isEmpty) return null;
      String? result;
      try {
        result = await VideoHttp.getSubtitlesFor(track);
      } catch (_) {
        return null;
      }
      if (result == null ||
          isClosed ||
          generation != _subtitleGeneration ||
          subIdx >= subtitles.length ||
          !identical(subtitles[subIdx], track)) {
        return null;
      }
      subtitle = (isData: true, id: result);
      vttSubtitles[subIdx] = subtitle;
    }
    if (!subtitle.isData) return subtitle.id;
    // A storage failure must not turn a valid subtitle selection into an
    // invisible track. The memory URI remains a last-resort fallback; normal
    // playback uses the stable local VTT file above.
    return await _persistInlineVtt(subIdx, subtitle.id) ??
        'memory://${subtitle.id}';
  }

  Future<String?> _persistInlineVtt(int subIdx, String vtt) async {
    try {
      final directory = Directory(
        path.join(appSupportDirPath, 'subtitle_render_cache'),
      );
      await directory.create(recursive: true);
      // Content identity makes a translated update a new file, so the player
      // never reads a VTT while it is being overwritten.
      final fingerprint = sha256
          .convert(utf8.encode('$bvid/${cid.value}/$subIdx\n$vtt'))
          .toString();
      final file = File(path.join(directory.path, '$fingerprint.vtt'));
      if (!file.existsSync()) {
        final temp = File(
          '${file.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
        );
        await temp.writeAsBytes(utf8.encode(vtt), flush: true);
        if (file.existsSync()) {
          await temp.delete();
          return file.path;
        }
        try {
          await temp.rename(file.path);
        } on FileSystemException {
          // Two subtitle refreshes may materialize the same VTT together. The
          // first writer owns the content-addressed file; the second can use
          // it instead of reporting a false subtitle-load failure.
          if (file.existsSync()) {
            if (temp.existsSync()) await temp.delete();
            return file.path;
          }
          rethrow;
        }
      }
      return file.path;
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('persist inline subtitle failed: $error\n$stackTrace');
      }
      return null;
    }
  }

  // interactive video
  int? graphVersion;
  EdgeInfoData? steinEdgeInfo;
  late final RxBool showSteinEdgeInfo = false.obs;

  Future<void> getSteinEdgeInfo([int? edgeId]) async {
    steinEdgeInfo = null;
    try {
      final res = await Request().get(
        '/x/stein/edgeinfo_v2',
        queryParameters: {
          'bvid': bvid,
          'graph_version': graphVersion,
          'edge_id': ?edgeId,
        },
      );
      if (res.data['code'] == 0) {
        steinEdgeInfo = EdgeInfoData.fromJson(res.data['data']);
      } else {
        if (kDebugMode) {
          debugPrint('getSteinEdgeInfo error: ${res.data['message']}');
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('getSteinEdgeInfo: $e');
    }
  }

  late bool continuePlayingPart = Pref.continuePlayingPart;

  Duration? _resolvePlayUrlStartTime({
    required int lastPlayTime,
    required int? lastPlayCid,
  }) {
    return lastPlayTime > 0 && _canUseLastPlayTime(lastPlayCid)
        ? Duration(milliseconds: lastPlayTime)
        : null;
  }

  bool _canUseLastPlayTime(int? lastPlayCid) {
    if (lastPlayCid != null && lastPlayCid != 0) {
      return lastPlayCid == cid.value;
    }
    // PGC/PUGV progress can come from watch_progress without last_play_cid.
    return (_actualVideoType ?? videoType) != VideoType.ugc;
  }

  Future<LoadingState<PlayInfoData>> _getPlayInfo() {
    final mid = Accounts.get(AccountType.heartbeat).mid;
    if (_playInfoMid != mid) _playInfoFuture = null;
    _playInfoMid = mid;
    return _playInfoFuture ??= VideoHttp.playInfo(
      bvid: bvid,
      cid: cid.value,
      seasonId: seasonId,
      epId: epId,
    ).catchError((Object e) => Error(e.toString()));
  }

  Future<void> _queryPlayInfo() async {
    _resetSubtitleTranslation();
    final generation = _subtitleGeneration;
    final recordingMid = Accounts.get(AccountType.heartbeat).mid;
    final res = await _getPlayInfo();
    if (isClosed ||
        generation != _subtitleGeneration ||
        recordingMid != Accounts.get(AccountType.heartbeat).mid) {
      return;
    }
    vttSubtitles.clear();
    vttSubtitlesIndex.value = 0;
    // 副字幕不跨 P/视频保留;同时清掉 mpv 的 secondary-sid 选项,
    // 避免残留选项与下个视频 sub-add 产生的轨道 id 冲突
    await setSecondarySubtitle(0);
    if (isClosed || generation != _subtitleGeneration) return;
    if (plPlayerController.showViewPoints) {
      viewPointList.clear();
    }
    if (res case Success(:final response)) {

      // interactive video
      late final introCtr = Get.find<UgcIntroController>(tag: heroTag);
      if (isUgc && graphVersion == null) {
        try {
          if (introCtr.videoDetail.value.rights?.isSteinGate == 1) {
            graphVersion = response.interaction?.graphVersion;
            getSteinEdgeInfo();
          }
        } catch (e) {
          if (kDebugMode) debugPrint('handle stein: $e');
        }
      }

      if (isUgc && continuePlayingPart) {
        continuePlayingPart = false;
        final lastCid = response.lastPlayCid;
        if (lastCid != null && lastCid != 0 && lastCid != cid.value) {
          try {
            final pages = introCtr.videoDetail.value.pages;
            if (pages != null && pages.length > 1) {
              final index = pages.indexWhere((item) => item.cid == lastCid);
              if (index != -1) {
                onAddItem(index);
              }
            }
          } catch (_) {}
        }
      }

      if (plPlayerController.showViewPoints &&
          response.viewPoints?.firstOrNull?.type == 2) {
        try {
          viewPointList.value = response.viewPoints!.map((item) {
            final end = (item.to! / (data.timeLength! / 1000)).clamp(0.0, 1.0);
            return ViewPointSegment(
              end: end,
              title: item.content,
              url: item.imgUrl,
              from: item.from,
              to: item.to,
            );
          }).toList();
        } catch (_) {}
      }

      if (response.subtitle?.subtitles case final sub? when (sub.isNotEmpty)) {
        await _setSubtitle(sub, generation);
      } else if (!Accounts.heartbeat.isLogin) {
        final res = await DmGrpc.dmView(aid, cid.value);
        if (isClosed || generation != _subtitleGeneration) return;
        if (res case Success(:final response)) {
          if (response.hasSubtitle() &&
              response.subtitle.subtitles.isNotEmpty) {
            await _setSubtitle(
              response.subtitle.subtitles
                  .map(
                    (i) => Subtitle(
                      lan: i.lan,
                      lanDoc: i.lanDoc,
                      subtitleUrl: i.subtitleUrl.replaceFirst(
                        RegExp('^https?:'),
                        '',
                      ),
                      isAi: i.type == .AI,
                    ),
                  )
                  .toList()
                ..sort(),
              generation,
            );
          }
        } else {
          res.toast();
        }
      }
    }
  }

  Future<void> _setSubtitle(List<Subtitle> sub, int generation) async {
    if (isClosed || _manualSubtitle || generation != _subtitleGeneration) {
      return;
    }
    subtitles.value = sub;
    _rebuildSubtitlePlaybackTracks();
    await _selectPreferredSubtitle();
  }

  void updateMediaListHistory(int aid) {
    if (args['sortField'] != null) {
      VideoHttp.medialistHistory(
        desc: _listOrder.isDesc ? 1 : 0,
        oid: aid,
        upperMid: args['mediaId'],
      );
    }
  }

  void makeHeartBeat() {
    if (plPlayerController.enableHeart &&
        !plPlayerController.playerStatus.isCompleted &&
        playedTime != null) {
      try {
        plPlayerController.makeHeartBeat(
          data.timeLength != null
              ? (data.timeLength! - playedTime!.inMilliseconds).abs() <= 1000
                    ? -1
                    : playedTime!.inSeconds
              : playedTime!.inSeconds,
          type: HeartBeatType.completed,
          isManual: true,
          playbackResume: _playbackResume,
          aid: aid,
          bvid: bvid,
          cid: cid.value,
          epid: isUgc ? null : epId,
          seasonId: isUgc ? null : seasonId,
          pgcType: isUgc ? null : pgcType,
          videoType: videoType,
        );
      } catch (_) {}
    }
  }

  bool _resourcesDisposed = false;
  int _pendingStaleRouteDeletes = 0;

  /// Pop 收起动画未结束即被新页面复用时，标记即将到达的旧路由延迟删除，
  /// 防止旧路由 dispose 误关闭已复用的活跃 controller。
  void expectStaleRouteDelete() {
    _pendingStaleRouteDeletes++;
  }

  void _disposeOwnedResources() {
    _resetSubtitleTranslation();
    cancelBlockListener();
    stopSkipTimer();
    _dmTrendTaskId++;
    _dmFetchTaskId++;
    cid.close();
    introScrollCtr?.dispose();
    introScrollCtr = null;
    if (tabCtr.animation != null) {
      tabCtr.dispose();
    }
    _scrollCtr?.dispose();
    _scrollCtr = null;
    animController
      ?..removeListener(_animListener)
      ..dispose();
    animController = null;
    subtitles.clear();
    subtitlePlaybackTracks.clear();
    selectedSubtitleTrackId.value = SubtitlePlaybackTrack.offId;
    selectedSecondarySubtitleTrackId.value = SubtitlePlaybackTrack.offId;
    vttSubtitles.clear();
    _acceptingAudioSync = false;
    _pendingAudioSyncPosition = null;
    Get.delete<AiChatController>(tag: heroTag);
  }

  /// 退休小窗保活的旧视频详情 controller：路由 pop 时 onClose 因 isEnteringPip
  /// 跳过了清理，小窗关闭或被抢占后在 overlay 移除且脱离 build 阶段后调用。
  /// 仅当单例仍绑定本实例回调时才解绑 onNeedsPlayerInit，且不 pause，避免误伤新视频。
  void disposeAfterPip() {
    isEnteringPip = false;
    _pendingStaleRouteDeletes = 0;
    _unbindNeedsPlayerInitIfOwned();
    if (_resourcesDisposed) return;
    _resourcesDisposed = true;
    _disposeOwnedResources();
    super.onClose();
  }

  @override
  void onClose() {
    if (_pendingStaleRouteDeletes > 0) {
      _pendingStaleRouteDeletes--;
      $reopenLifeCycle();
      return;
    }
    if (isEnteringPip) {
      // 正在进入小窗，保留资源与 onNeedsPlayerInit 回调
      return;
    }
    _unbindNeedsPlayerInitIfOwned();
    if (_resourcesDisposed) return;
    _resourcesDisposed = true;
    plPlayerController.onNeedLowerQuality = null;
    plPlayerController.onNeedRestoreQuality = null;
    plPlayerController.describeNextLowerQuality = null;
    // 页面 pop 后 GetX 才延迟触发 onClose，此时播放器单例可能已被下层视频页
    // 重新接管（didPopNext -> playerInit 恢复播放）；仅当单例仍持有本页内容时
    // 才暂停，否则会与下层页面的恢复播放竞速
    if (plPlayerController.isCurrentVideoSource(bvid: bvid, cid: cid.value)) {
      plPlayerController.pause();
    }
    if (isFileSource) {
      cacheLocalProgress();
    }
    _disposeOwnedResources();
    super.onClose();
  }

  void onReset({bool isStein = false}) {
    _resetSubtitleTranslation();
    if (isFileSource) {
      cacheLocalProgress();
    }

    playedTime = null;
    _acceptingAudioSync = false;
    _pendingAudioSyncPosition = null;
    _playInfoFuture = null;
    _initialProgressSelected = false;
    _playbackResume = PlaybackResume();
    _dmTrendTaskId++;
    _dmFetchTaskId++;
    _dmElemsFuture = null;
    _dmElemsCid = null;
    dmCount.value = null;
    defaultST = null;
    videoUrl = null;
    audioUrl = null;

    // danmaku
    savedDanmaku = null;

    // subtitle
    subtitles.clear();
    subtitlePlaybackTracks.clear();
    selectedSubtitleTrackId.value = SubtitlePlaybackTrack.offId;
    selectedSecondarySubtitleTrackId.value = SubtitlePlaybackTrack.offId;
    vttSubtitlesIndex.value = -1;
    vttSubtitles.clear();

    if (plPlayerController.showViewPoints) {
      viewPointList.clear();
    }
    if (!PipOverlayService.isInPipMode) {
      resetBlock();
    }

    if (!isFileSource) {
      // language
      languages.value = null;
      currLang.value = null;
      _autoTrackTriedCid = null;
      _trackUserPickedCid = null;

      // dm trend
      if (plPlayerController.showDmChart) {
        dmTrend.value = null;
      }

      // interactive video
      if (!isStein) {
        graphVersion = null;
      }
      steinEdgeInfo = null;
      showSteinEdgeInfo.value = false;
    }
  }

  late final Rx<LoadingState<List<double>>?> dmTrend =
      Rx<LoadingState<List<double>>?>(null);
  late final RxBool showDmTrendChart = true.obs;
  int _dmTrendTaskId = 0;

  /// 当前分P弹幕数（null 表示尚未就绪）
  late final Rx<int?> dmCount = Rx<int?>(null);
  int _dmFetchTaskId = 0;
  int? _dmElemsCid;
  Future<List<dynamic>?>? _dmElemsFuture;

  /// 拉取当前分P的全量弹幕并统计条数；同一分P内共享进行中的请求，避免重复下载。
  Future<List<dynamic>?> _fetchAllDanmaku() {
    final cid = this.cid.value;
    final cached = _dmElemsFuture;
    if (_dmElemsCid == cid && cached != null) {
      return cached;
    }
    final taskId = ++_dmFetchTaskId;
    bool shouldCancel() => taskId != _dmFetchTaskId || isClosed;
    final durationMs =
        data.timeLength ?? plPlayerController.durationInMilliseconds;
    final future = DanmakuDensityTrend.fetchAll(
      cid: cid,
      durationMs: durationMs,
      shouldCancel: shouldCancel,
    ).then((elems) {
      // 失败不留缓存，同一分P内下次触发可重试；被更新的任务顶掉时不动缓存
      if (elems == null && taskId == _dmFetchTaskId) {
        _dmElemsCid = null;
        _dmElemsFuture = null;
      }
      return elems;
    });
    _dmElemsCid = cid;
    _dmElemsFuture = future;
    return future;
  }

  Future<void> _getDmCount() async {
    if (isFileSource) return;
    final requestCid = cid.value;
    final elems = await _fetchAllDanmaku();
    if (elems == null || isClosed || cid.value != requestCid) return;
    dmCount.value = elems.length;
  }

  Future<void> ensureDmCount() async {
    if (!isClosed && !isFileSource && dmCount.value == null && videoState.value) {
      await _getDmCount();
    }
  }

  Future<void> _getDmTrend() async {
    final source = plPlayerController.dmChartSource;
    if (!source.isEnabled || (isFileSource && !source.enableLocalDensity)) {
      dmTrend.value = null;
      return;
    }

    final taskId = ++_dmTrendTaskId;
    bool shouldCancel() => taskId != _dmTrendTaskId || isClosed;

    dmTrend.value = LoadingState<List<double>>.loading();

    if (isFileSource) {
      final durationMs = entry.totalTimeMilli > 0
          ? entry.totalTimeMilli
          : plPlayerController.durationInMilliseconds;
      final local = await DanmakuDensityTrend.buildFromFile(
        filePath: path.join(entry.entryDirPath, PathUtils.danmakuName),
        cid: cid.value,
        durationMs: durationMs,
        shouldCancel: shouldCancel,
      );
      if (shouldCancel()) return;
      dmTrend.value = local?.isNotEmpty == true
          ? Success(local!)
          : const Error(null);
      return;
    }

    if (source.enableOfficial) {
      final official = await _tryGetOfficialDmTrend();
      if (shouldCancel()) return;
      if (official?.isNotEmpty == true) {
        dmTrend.value = Success(official!);
        return;
      }
      if (!source.enableLocalDensity) {
        dmTrend.value = const Error(null);
        return;
      }
    }

    if (source.enableLocalDensity) {
      final local = await _tryBuildLocalDmTrend(shouldCancel);
      if (shouldCancel()) return;
      if (local?.isNotEmpty == true) {
        dmTrend.value = Success(local!);
        return;
      }
    }

    dmTrend.value = const Error(null);
  }

  Future<List<double>?> _tryGetOfficialDmTrend() async {
    try {
      final res = await Request().get(
        'https://bvc.bilivideo.com/pbp/data',
        queryParameters: {
          'aid': aid,
          'bvid': bvid,
          'cid': cid.value,
          'r': 'loader',
        },
        options: Options(
          headers: {
            'user-agent': BrowserUa.pc,
            'origin': 'https://www.bilibili.com',
            'referer': 'https://www.bilibili.com/video/$bvid',
          },
        ),
      );
      dynamic json;
      try {
        json = (res.data['modules'] as List).first['params']['data'];
      } catch (_) {
        json = res.data;
      }
      final data = PbpData.fromJson(json);
      final stepSec = data.stepSec ?? 0;
      if (stepSec != 0 && data.events?.eDefault?.isNotEmpty == true) {
        return data.events!.eDefault!;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('_tryGetOfficialDmTrend: $e');
    }
    return null;
  }

  Future<List<double>?> _tryBuildLocalDmTrend(
    bool Function() shouldCancel,
  ) async {
    try {
      final durationMs =
          data.timeLength ?? plPlayerController.durationInMilliseconds;
      return await DanmakuDensityTrend.build(
        cid: cid.value,
        durationMs: durationMs,
        shouldCancel: shouldCancel,
      );
    } catch (e, s) {
      if (kDebugMode) debugPrint('_tryBuildLocalDmTrend: $e');
      Utils.reportError(e, s);
      return null;
    }
  }

  void showNoteList(BuildContext context) {
    String? title;
    try {
      title = Get.find<UgcIntroController>(
        tag: heroTag,
      ).videoDetail.value.title;
    } catch (_) {}
    if (plPlayerController.isFullScreen.value || showVideoSheet) {
      final child = NoteListPage(
        oid: aid,
        enableSlide: false,
        heroTag: heroTag,
        isStein: graphVersion != null,
        title: title,
      );
      PageUtils.showVideoBottomSheet(
        context,
        child: plPlayerController.darkVideoPage
            ? Theme(data: ThemeUtils.darkTheme, child: child)
            : child,
      );
    } else {
      childKey.currentState?.showBottomSheet(
        constraints: const BoxConstraints(),
        (context) => NoteListPage(
          oid: aid,
          heroTag: heroTag,
          isStein: graphVersion != null,
          title: title,
        ),
      );
    }
  }

  @pragma('vm:notify-debugger-on-exception')
  bool onSkipSegment() {
    try {
      if (plPlayerController.enableBlock) {
        if (listData.lastOrNull case final SegmentModel item) {
          onSkip(item, isSeek: false);
          onRemoveItem(listData.indexOf(item), item);
          return true;
        }
      }
    } catch (e, s) {
      Utils.reportError(e, s);
    }
    return false;
  }

  /// 进入「听视频」页（`/audio`）之前调用：把本页正在进行的加载**整条作废**。
  ///
  /// 听视频很多时候本来就是「视频加载不出来、退而求其次」的选项。以前这里的做法是
  /// 把当前 `audioUrl` 递给听视频页、其余什么都不管：视频那边还在飞的取流、还在
  /// 重连的 mpv、还要跑的字幕任务全都继续占着线路，退路于是也一起卡死——表现出来
  /// 就是「视频放不出来，点进听视频也放不出来」。所以进页面前先把视频这一侧停干净：
  ///
  /// 1. 在飞的取流结果作废（[_queryGen] 换代 + [_abandonedForAudio] 丢弃），
  ///    回来时再重新取一次，不拿被作废的中间态去建播放器；
  /// 2. 字幕任务全部停掉（听视频页没有字幕，没必要替它加载）；
  /// 3. 还没起来的播放器**卸载掉当前媒体**——卡在「正在加载」的 mpv 会一直重连、
  ///    一直占着连接，只 pause 是停不下来的。这里用 `stop()`（只清播放列表、不释放
  ///    内核）而不是 `dispose()`：`dispose()` 会把单例连同 `_playerCount` 一起归零，
  ///    之后 `setDataSource` 会因为 `_playerCount == 0` 直接中止，返回视频页就再也
  ///    建不出播放器了。
  ///
  /// 视频本来就已经起播（有媒体、有时长）时不走这套：那边没有任何「加载」可作废，
  /// 只暂停，回来瞬间续上，字幕也不用重挂。
  void abandonForAudioPage() {
    final p = plPlayerController;
    final videoPlayer = p.videoPlayerController;
    final ready =
        !isQuerying &&
        !p.processing &&
        videoPlayer != null &&
        videoPlayer.state.duration > Duration.zero &&
        videoUrl != null &&
        p.isCurrentVideoSource(bvid: bvid, cid: cid.value);
    if (ready) {
      p.suspendForAudioPage(stopMedia: false);
      return;
    }
    _autoPlayBeforeAudio = _autoPlay.value;
    _abandonedForAudio = true;
    _queryGen++;
    isQuerying = false;
    _queryStartedAt = null;
    _playInfoFuture = null;
    _dmTrendTaskId++;
    _resetSubtitleTranslation();
    // 字幕索引一并复位：返回时要让 playerInit 重新拉一次 playinfo，
    // 按偏好记忆把字幕/译文轨挂回去，而不是留下一个已清空的空轨列表。
    vttSubtitlesIndex.value = -1;
    vttSubtitles.clear();
    // 卸载当前媒体（只清播放列表、不释放播放器本体），并挂起看门狗与延迟报错，把线路让给听视频页
    p.suspendForAudioPage(stopMedia: !PipOverlayService.isInPipMode);
    videoState.value = false;
  }

  /// 从听视频页返回时调用。返回 true 表示「刚才那条加载被作废了，必须重新取流」。
  bool resumeFromAudioPage() {
    plPlayerController.resumeFromAudioPage();
    if (!_abandonedForAudio) {
      return false;
    }
    _abandonedForAudio = false;
    _autoPlay.value = _autoPlayBeforeAudio;
    return true;
  }

  void toAudioPage() {
    if (isFileSource) {
      final ds = plPlayerController.dataSource;
      String? localAudioPath;
      if (ds is FileSource) {
        final audioSrc = ds.audioSource;
        if (audioSrc != null && File(audioSrc).existsSync()) {
          localAudioPath = audioSrc;
        } else if (File(ds.videoSource).existsSync()) {
          localAudioPath = ds.videoSource;
        }
      }
      if (localAudioPath == null) {
        final typeTag = entry.typeTag;
        if (typeTag != null && typeTag.isNotEmpty) {
          final mediaDir = path.join(entry.entryDirPath, typeTag);
          final dashAudio = path.join(mediaDir, PathUtils.audioNameType2);
          final muxedVideo = path.join(mediaDir, PathUtils.videoNameType1);
          if (File(dashAudio).existsSync()) {
            localAudioPath = dashAudio;
          } else if (File(muxedVideo).existsSync()) {
            localAudioPath = muxedVideo;
          }
        }
      }
      if (localAudioPath == null) {
        SmartDialog.showToast(uiTx('未找到本地离线音轨'));
        return;
      }
      final coverFile = File(path.join(entry.entryDirPath, PathUtils.coverName));
      final offlineCover = coverFile.existsSync()
          ? Uri.file(coverFile.path).toString()
          : entry.cover;
      final qaCode = entry.preferedAudioQuality;
      final audioQa = AudioQuality.values.firstWhere(
        (e) => e.code == qaCode,
        orElse: () => Pref.defaultAudioQuality,
      );
      _pendingAudioSyncPosition = null;
      _acceptingAudioSync = _autoPlay.value;
      AudioPage.toAudioPage(
        itemType: 1,
        oid: aid,
        subId: [cid.value],
        from: PlaylistSource.UP_ARCHIVE,
        heroTag: _autoPlay.value ? heroTag : null,
        start: playedTime,
        audioUrl: Uri.file(localAudioPath).toString(),
        audioQa: audioQa,
        offlineTitle: entry.showTitle,
        offlineCover: offlineCover,
        offlineOwnerName: entry.ownerName,
        offlineDurationSec: entry.totalTimeMilli ~/ 1000,
      );
      abandonForAudioPage();
      return;
    }

    int? id;
    int? extraId;
    PlaylistSource from = PlaylistSource.UP_ARCHIVE;
    if (isPlayAll) {
      id = args['mediaId'];
      extraId = sourceType.extraId;
      from = sourceType.playlistSource!;
    } else if (isUgc) {
      try {
        final ctr = Get.find<UgcIntroController>(tag: heroTag);
        id = ctr.videoDetail.value.ugcSeason?.id;
        if (id != null) {
          extraId = 8;
          from = PlaylistSource.MEDIA_LIST;
        }
      } catch (_) {}
    }
    _pendingAudioSyncPosition = null;
    _acceptingAudioSync = _autoPlay.value;
    AudioPage.toAudioPage(
      itemType: 1,
      id: id,
      oid: aid,
      subId: [cid.value],
      from: from,
      heroTag: _autoPlay.value ? heroTag : null,
      start: playedTime,
      extraId: extraId,
      // 刻意不传 audioUrl：听视频页自己取流（它可能正是视频加载不出来时的退路，
      // 继承这边那次取流的结果等于把视频的卡死照搬过去）。
    );
    // 页面推上去之后再动手：didPushNext 里还要读播放器的播放状态来决定暂停/
    // 是否进小窗，提前把实例拆掉会让它拿到一个已经销毁的对象。
    abandonForAudioPage();
  }

  /// 当前视频详情（拿不到时返回 null，不抛异常）。
  VideoDetailData? _videoDetailOrNull() {
    try {
      return Get.find<UgcIntroController>(tag: heroTag).videoDetail.value;
    } catch (e, s) {
      if (kDebugMode) {
        debugPrint('video detail: $e\n\n$s');
      }
      return null;
    }
  }

  /// 下载到本地：先选下载视频还是下载音频，再选画质/音质，落到用户选定的文件夹。
  Future<void> onDownloadLocal(BuildContext context) async {
    final target = await showLocalDownloadTargetPicker(context);
    if (target == null) {
      return;
    }
    if (!await ensureLocalDownloadPath()) {
      return;
    }
    if (!context.mounted) {
      return;
    }
    final title = _currentVideoTitle();
    if (title == null || title.isEmpty) {
      SmartDialog.showToast(uiTx('视频信息还没加载好，稍后再试'));
      return;
    }
    final service = Get.find<LocalDownloadService>();
    if (target == LocalDownloadTarget.video) {
      final quality = await showLocalVideoQualityPicker(context);
      if (quality == null) {
        return;
      }
      // UP 主与封面随档案一起落盘，「下载情况」里才看得见是谁发的、封面是什么。
      final detail = _videoDetailOrNull();
      await service.downloadVideo(
        avid: detail?.aid ?? aid,
        bvid: detail?.bvid ?? bvid,
        // 必须用**当前正在播放**的 cid。seasonCid 是「合集内选中集」，
        // 它与 cid.value 不同步时（例如刚切换分 P / 合集条目），
        // 用 seasonCid 取流会与 bvid 不匹配，服务端直接返回 -400 请求错误。
        cid: detail?.cid ?? cid.value,
        title: title,
        qn: quality.code,
        ownerName: detail?.owner?.name,
        cover: detail?.pic,
        collectionName: _collectionFolderName(),
        seasonId: isUgc ? null : seasonId,
        epId: isUgc ? null : epId,
      );
    } else {
      if (!isUgc) {
        SmartDialog.showToast(uiTx('该视频暂不支持下载音频'));
        return;
      }
      final quality = await showAudioCacheQualityPicker(context);
      if (quality == null) {
        return;
      }
      final detail = _videoDetailOrNull();
      await service.downloadAudio(
        avid: detail?.aid ?? aid,
        bvid: detail?.bvid ?? bvid,
        cid: detail?.cid ?? cid.value,
        title: title,
        quality: quality,
        ownerName: detail?.owner?.name,
        cover: detail?.pic,
        collectionName: _collectionFolderName(),
        seasonId: isUgc ? null : seasonId,
        epId: isUgc ? null : epId,
      );
    }
  }

  /// 当前视频所属「合集 / 多 P」的名字，用于在下载目录下建同名子文件夹。
  ///
  /// 合集（ugc_season）优先用合集标题；普通多 P 视频退而用视频标题，
  /// 这样同一视频的各分 P 会落进同一个文件夹。都不是则返回 null（直接放所选目录）。
  String? _collectionFolderName() {
    if (!isUgc) {
      return null;
    }
    final detail = _videoDetailOrNull();
    if (detail == null) {
      return null;
    }
    final seasonTitle = detail.ugcSeason?.title;
    if (seasonTitle != null && seasonTitle.trim().isNotEmpty) {
      return seasonTitle;
    }
    final pages = detail.pages;
    if (pages != null && pages.length > 1) {
      return detail.title;
    }
    return null;
  }

  /// 取当前视频的标题：UGC 用视频详情，PGC 用番剧信息。
  String? _currentVideoTitle() {
    if (isUgc) {
      return _videoDetailOrNull()?.title;
    }
    try {
      return Get.find<PgcIntroController>(tag: heroTag).pgcItem.title;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('local download title: $e');
      }
      return null;
    }
  }

  /// 缓存音频：按用户选的音质档位，把音轨单独存成原格式音频文件。
  /// 缓存音频：与「缓存视频」共用同一个面板，只是默认落到音频档位。
  ///
  /// 这样面板里的「查看缓存」能带着「这是音频」的上下文跳过去，
  /// 缓存界面打开时直接停在「缓存音频」模块，而不是上次停留的模块。
  Future<void> onDownloadAudio(BuildContext context) =>
      onDownload(context, isAudio: true);

  Future<void> onDownloadAudioLegacy(BuildContext context) async {
    VideoDetailData? videoDetail;
    try {
      videoDetail = Get.find<UgcIntroController>(
        tag: heroTag,
      ).videoDetail.value;
    } catch (e, s) {
      if (kDebugMode) {
        debugPrint('download audio: $e\n\n$s');
      }
    }
    final title = videoDetail?.title;
    if (videoDetail == null || title == null || title.isEmpty) {
      SmartDialog.showToast(uiTx('视频信息还没加载好，稍后再试'));
      return;
    }
    final quality = await showAudioCacheQualityPicker(context);
    if (quality == null) {
      return;
    }
    await Get.find<AudioCacheService>().download(
      avid: videoDetail.aid ?? aid,
      bvid: videoDetail.bvid ?? IdUtils.av2bv(aid),
      cid: videoDetail.cid ?? cid.value,
      title: title,
      cover: cover.value,
      durationMs: (videoDetail.duration ?? 0) * 1000,
      quality: quality,
    );
  }

  /// 缓存视频 / 缓存音频共用的面板入口。
  ///
  /// [isAudio] 决定面板里默认选中音频档位，也决定面板内「查看缓存」跳到
  /// 缓存界面的哪个模块（缓存视频 / 缓存音频）。
  Future<void> onDownload(BuildContext context, {bool isAudio = false}) async {
    VideoDetailData? videoDetail;
    List<ugc.BaseEpisodeItem>? episodes;
    UgcIntroController? ugcIntroController;
    PgcInfoModel? pgcItem;
    if (isUgc) {
      try {
        ugcIntroController = Get.find<UgcIntroController>(tag: heroTag);
        videoDetail = ugcIntroController.videoDetail.value;
        if (videoDetail.ugcSeason?.sections case final sections?) {
          episodes = <ugc.BaseEpisodeItem>[];
          for (final i in sections) {
            if (i.episodes case final e?) {
              episodes.addAll(e);
            }
          }
        } else {
          episodes = videoDetail.pages;
        }
      } catch (e, s) {
        if (kDebugMode) {
          debugPrint('download ugc: $e\n\n$s');
        }
      }
    } else {
      try {
        pgcItem = Get.find<PgcIntroController>(tag: heroTag).pgcItem;
        episodes = pgcItem.episodes;
      } catch (e, s) {
        if (kDebugMode) {
          debugPrint('download pgc: $e\n\n$s');
        }
      }
    }
    if (episodes != null && episodes.isNotEmpty) {
      final downloadService = Get.find<DownloadService>();
      await downloadService.waitForInitialization;
      if (!context.mounted) {
        return;
      }
      final Set<int> cidSet = downloadService.downloadList
          .followedBy(downloadService.waitDownloadQueue)
          .map((e) => e.cid)
          .toSet();
      final targetCid = isUgc && videoDetail?.ugcSeason != null
          ? seasonCid ?? cid.value
          : cid.value;
      final index = episodes.indexWhere((e) => e.cid == targetCid);

      showModalBottomSheet(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        constraints: BoxConstraints(
          maxWidth: min(640, context.mediaQueryShortestSide),
        ),
        builder: (context) {
          final maxChildSize =
              PlatformUtils.isMobile && !context.mediaQuerySize.isPortrait
              ? 1.0
              : 0.7;
          return DraggableScrollableSheet(
            snap: true,
            expand: false,
            minChildSize: 0,
            snapSizes: [maxChildSize],
            maxChildSize: maxChildSize,
            initialChildSize: maxChildSize,
            builder: (context, scrollController) => DownloadPanel(
              index: index,
              videoDetail: videoDetail,
              pgcItem: pgcItem,
              episodes: episodes!,
              scrollController: scrollController,
              videoDetailController: this,
              heroTag: heroTag,
              ugcIntroController: ugcIntroController,
              cidSet: cidSet,
              isAudio: isAudio,
            ),
          );
        },
      ).whenComplete(() {
        if (isClosed || _abandonedForAudio) return;
        if (_autoPlay.value || plPlayerController.preInitPlayer) {
          if (PlPlayerController.playOwnerTag != heroTag) {
            PlPlayerController.setPlayOwnerTag(heroTag);
            _initPlayerIfNeeded(false);
          }
        }
      });
    }
  }

  void editPlayUrl() {
    String videoUrl = this.videoUrl ?? '';
    String audioUrl = this.audioUrl ?? '';
    Widget textField({
      required String label,
      required String initialValue,
      required ValueChanged<String> onChanged,
    }) => TextFormField(
      minLines: 1,
      maxLines: 3,
      onChanged: onChanged,
      initialValue: initialValue,
      decoration: InputDecoration(
        label: Text(label),
        border: const OutlineInputBorder(),
      ),
    );
    showExpressiveDialog(
      context: Get.context!,
      builder: (context) => AlertDialog(
        constraints: Style.dialogFixedConstraints,
        title: Text(uiTx('播放地址')),
        content: Column(
          spacing: 20,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            textField(
              label: 'Video Url',
              initialValue: videoUrl,
              onChanged: (value) => videoUrl = value,
            ),
            textField(
              label: 'Audio Url',
              initialValue: audioUrl,
              onChanged: (value) => audioUrl = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              this.videoUrl = videoUrl;
              this.audioUrl = audioUrl;
              playerInit();
            },
            child: Text(uiTx('确定')),
          ),
        ],
      ),
    );
  }

  ThemeData get theme => ThemeUtils.theme;

  @pragma('vm:notify-debugger-on-exception')
  Future<void> onCast() async {
    SmartDialog.showLoading();
    final res = await VideoHttp.tvPlayUrl(
      cid: cid.value,
      objectId: epId ?? aid,
      playurlType: epId != null ? 2 : 1,
      qn: currentVideoQa.value?.code,
    );
    SmartDialog.dismiss();
    if (res case Success(:final response)) {
      final first = response.durl?.firstOrNull;
      if (first == null || first.playUrls.isEmpty) {
        SmartDialog.showToast(uiTx('不支持投屏'));
        return;
      }
      final url = VideoUtils.getCdnUrl(first.playUrls);

      String? title;
      try {
        if (isUgc) {
          title = Get.find<UgcIntroController>(
            tag: heroTag,
          ).videoDetail.value.title;
        } else {
          title = Get.find<PgcIntroController>(
            tag: heroTag,
          ).videoDetail.value.title;
        }
      } catch (_) {}
      if (kDebugMode) {
        debugPrint(title);
      }
      Get.toNamed(
        '/dlna',
        parameters: {
          'url': url,
          'title': ?title,
        },
      );
    } else {
      res.toast();
    }
  }
}
