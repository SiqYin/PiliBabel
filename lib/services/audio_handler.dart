import 'dart:io' show File, Platform;
import 'dart:ui' show PlatformDispatcher;

import 'package:get/get.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/controller.dart';
import 'package:PiliPlus/pages/video/introduction/pgc/controller.dart';
import 'package:PiliPlus/pages/video/introduction/local/controller.dart';
import 'package:PiliPlus/pages/audio/controller.dart';

import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/grpc/bilibili/app/listener/v1.pb.dart' show DetailItem;
import 'package:PiliPlus/models_new/download/bili_download_entry_info.dart';
import 'package:PiliPlus/models_new/live/live_room_info_h5/data.dart';
import 'package:PiliPlus/models_new/pgc/pgc_info_model/episode.dart';
import 'package:PiliPlus/models_new/video/video_detail/data.dart';
import 'package:PiliPlus/models_new/video/video_detail/page.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_status.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/android/bindings.g.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_service_mpris/audio_service_mpris.dart';
import 'package:collection/collection.dart';
import 'package:path/path.dart' as path;

Future<VideoPlayerServiceHandler> initAudioService() {
  // Linux 桌面没有系统级媒体控制中心，走 MPRIS 把播放状态暴露给
  // GNOME/KDE 的媒体控件（3.8.14，上游 1edcc4677）。
  if (Platform.isLinux) {
    AudioServiceMpris.init(
      dBusName: 'com.example.piliplus.audio',
      identity: 'Audio Service ${Constants.appName}',
      canGoNext: true,
      canGoPrevious: true,
      canPlay: true,
      canPause: true,
      canControl: true,
    );
  }
  return AudioService.init(
    builder: VideoPlayerServiceHandler.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.example.pilinara.audio',
      androidNotificationChannelName: 'Audio Service ${Constants.appName}',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      fastForwardInterval: Duration(seconds: 10),
      rewindInterval: Duration(seconds: 10),
      androidNotificationChannelDescription: 'Media notification channel',
      androidNotificationIcon: 'drawable/ic_notification_icon',
    ),
  );
}

class VideoPlayerServiceHandler extends BaseAudioHandler with SeekHandler {
  static final List<MediaItem> _item = [];
  bool enableBackgroundPlay = Pref.enableBackgroundPlay;

  Future<void>? Function()? onPlay;
  Future<void>? Function()? onPause;
  Future<void>? Function(Duration position)? onSeek;
  Future<void>? Function()? onSkipToNext;
  Future<void>? Function()? onSkipToPrevious;

  /// 播放页挂上来的「真实是否在播」查询，给 [click] 用，见那里的注释。
  bool Function()? isPlaying;
  String? currentHeroTag;
  double _playbackSpeed = 1.0;

  /// 只读同步查询译文缓存，绝不触发排队或网络请求；
  /// 让系统媒体卡片 / 灵动岛 / Now Bar 在译文已就绪时直接展示译文标题。
  static String _displayLabel(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    try {
      return UiTranslateService.txCachedOnly(trimmed);
    } catch (_) {
      return trimmed;
    }
  }

  /// 同步当前倍速到系统 MediaSession，确保 Now Bar / 灵动岛进度条不漂移。
  void onSpeedChange(double speed) {
    final safeSpeed = speed > 0 ? speed : 1.0;
    if (_playbackSpeed == safeSpeed) return;
    _playbackSpeed = safeSpeed;
    if (!enableBackgroundPlay || _item.isEmpty || !_hasPlaybackSource) {
      return;
    }
    playbackState.add(
      playbackState.value.copyWith(
        speed: playbackState.value.playing ? _playbackSpeed : 0.0,
      ),
    );
  }

  void _clearCallbacks() {
    onPlay = null;
    onPause = null;
    onSeek = null;
    onSkipToNext = null;
    onSkipToPrevious = null;
    isPlaying = null;
  }

  void _emitIdleState() {
    if (playbackState.value.processingState == AudioProcessingState.idle) {
      playbackState.add(
        PlaybackState(
          processingState: AudioProcessingState.completed,
          playing: false,
        ),
      );
    }
    playbackState.add(
      PlaybackState(
        processingState: AudioProcessingState.idle,
        playing: false,
      ),
    );
  }

  void _clearCurrentSession({bool clearItems = true}) {
    if (!mediaItem.isClosed) {
      mediaItem.add(null);
    }
    if (clearItems) {
      _item.clear();
    }
    currentHeroTag = null;
    _clearCallbacks();
    _emitIdleState();
  }

  @override
  Future<void> skipToNext() async {
    if (onSkipToNext != null) {
      await onSkipToNext?.call();
      return;
    }
    if (currentHeroTag == null) return;
    // 优先匹配 AudioController（听视频模式）
    try {
      final ctr = Get.find<AudioController>(tag: currentHeroTag!);
      if (ctr.playNext()) return;
    } catch (_) {}
    // 直接尝试 find，不检查 isRegistered
    try {
      final ctr = Get.find<UgcIntroController>(tag: currentHeroTag!);
      if (ctr.nextPlay()) return;
    } catch (_) {}
    try {
      final ctr = Get.find<PgcIntroController>(tag: currentHeroTag!);
      if (ctr.nextPlay()) return;
    } catch (_) {}
    try {
      final ctr = Get.find<LocalIntroController>(tag: currentHeroTag!);
      if (ctr.nextPlay()) return;
    } catch (_) {}
  }

  @override
  Future<void> skipToPrevious() async {
    if (onSkipToPrevious != null) {
      await onSkipToPrevious?.call();
      return;
    }
    if (currentHeroTag == null) return;
    // 优先匹配 AudioController（听视频模式）
    try {
      final ctr = Get.find<AudioController>(tag: currentHeroTag!);
      if (ctr.playPrev()) return;
    } catch (_) {}
    // 直接尝试 find，不检查 isRegistered
    try {
      final ctr = Get.find<UgcIntroController>(tag: currentHeroTag!);
      if (ctr.prevPlay()) return;
    } catch (_) {}
    try {
      final ctr = Get.find<PgcIntroController>(tag: currentHeroTag!);
      if (ctr.prevPlay()) return;
    } catch (_) {}
    try {
      final ctr = Get.find<LocalIntroController>(tag: currentHeroTag!);
      if (ctr.prevPlay()) return;
    } catch (_) {}
  }

  @override
  Future<void> play() {
    return onPlay?.call() ??
        PlPlayerController.playIfExists() ??
        Future.syncValue(null);
    // player.play();
  }

  @override
  Future<void> pause() {
    return onPause?.call() ?? PlPlayerController.pauseIfExists();
    // player.pause();
  }

  @override
  Future<void> seek(Duration position) {
    playbackState.add(
      playbackState.value.copyWith(
        updatePosition: position,
      ),
    );
    return (onSeek?.call(position) ??
        PlPlayerController.seekToIfExists(position, isSeek: false));
    // await player.seekTo(position);
  }

  /// 耳机 / 车机上那颗「播放-暂停」键的落点。
  ///
  /// `audio_service` 的 Android 侧把 `KEYCODE_MEDIA_PLAY`、`KEYCODE_MEDIA_PAUSE`、
  /// `KEYCODE_MEDIA_PLAY_PAUSE`、`KEYCODE_HEADSETHOOK` **全部**路由到 `click`
  /// （`AudioService.onMediaButtonEvent` → `onClick(eventToButton(event))`，而这几个
  /// 按键都映射成 `MediaButton.media`），所以按键语义永远是「切换」，不是「暂停」。
  /// 而 `BaseAudioHandler` 的默认实现判断依据是 `playbackState.playing` —— 那是我们
  /// **上报给系统**的状态，只有 `setPlaybackState` 通过三道门槛（后台播放开关、
  /// 已注册 mediaItem、`PlPlayerController` 实例存在）时才会被写；「听视频」页用的是
  /// 自己的 media_kit `Player`、没有 `PlPlayerController` 实例，于是上报值永远停在
  /// 初始的 `false` → 每次按键都走 `play()` 分支 → **按得出播放、按不出暂停**。
  ///
  /// 这里改读播放器的真实状态，与「上报」彻底解耦；上报是否准确不再影响按键行为。
  @override
  Future<void> click([MediaButton button = MediaButton.media]) async {
    switch (button) {
      case MediaButton.media:
        if (_isActuallyPlaying()) {
          await pause();
        } else {
          await play();
        }
      case MediaButton.next:
        await skipToNext();
      case MediaButton.previous:
        await skipToPrevious();
    }
  }

  /// 是否存在一条可上报的播放链路。
  ///
  /// 视频页有 `PlPlayerController` 实例；「听视频」页用的是自己的 media_kit
  /// `Player`，没有那个实例，只挂了一个 [isPlaying] 回调。原来的门槛只认前者，
  /// 于是听视频页的媒体项根本没被登记、`playbackState` 也从不更新 —— 通知栏 /
  /// 系统媒体面板里的播放-暂停图标永远停在初始值。`_hasEpisodes` 本来就写了
  /// AudioController 分支，说明这里原本就是打算支持听视频页的。
  bool get _hasPlaybackSource =>
      PlPlayerController.instanceExists() || isPlaying != null;

  /// 真实是否在播：先问挂着回调的播放页（听视频页走自己的 media_kit Player），
  /// 再问视频页的 `PlPlayerController`，两者都问不到才退回系统里那份上报值。
  bool _isActuallyPlaying() {
    final callback = isPlaying;
    if (callback != null) {
      return callback();
    }
    final status = PlPlayerController.getPlayerStatusIfExists();
    if (status != null) {
      return status.isPlaying;
    }
    return playbackState.value.playing;
  }

  void setMediaItem(MediaItem newMediaItem) {
    if (!enableBackgroundPlay) return;
    // if (kDebugMode) {
    //   debugPrint("此时调用栈为：");
    //   debugPrint(newMediaItem);
    //   debugPrint(newMediaItem.title);
    //   debugPrint(StackTrace.current.toString());
    // }
    if (!mediaItem.isClosed) mediaItem.add(newMediaItem);
  }

  bool _hasEpisodes() {
    if (currentHeroTag == null) return false;
    // 优先匹配 AudioController（听视频模式）
    try {
      final ctr = Get.find<AudioController>(tag: currentHeroTag!);
      return ctr.playlist != null && ctr.playlist!.isNotEmpty;
    } catch (_) {}
    try {
      final ctr = Get.find<UgcIntroController>(tag: currentHeroTag!);
      final videoDetail = ctr.videoDetail.value;
      final isSeason = videoDetail.ugcSeason != null;
      final isPart = videoDetail.pages != null && videoDetail.pages!.length > 1;
      final isPlayAll = ctr.videoDetailCtr.isPlayAll;
      return isSeason || isPart || isPlayAll;
    } catch (_) {}
    try {
      Get.find<PgcIntroController>(tag: currentHeroTag!);
      return true;
    } catch (_) {}
    try {
      final ctr = Get.find<LocalIntroController>(tag: currentHeroTag!);
      return ctr.list.length > 1;
    } catch (_) {}
    return false;
  }

  void setPlaybackState(
    PlayerStatus status,
    bool isBuffering,
    bool isLive,
  ) {
    if (!enableBackgroundPlay || _item.isEmpty || !_hasPlaybackSource) {
      return;
    }

    final AudioProcessingState processingState;
    if (status.isCompleted) {
      processingState = AudioProcessingState.completed;
    } else if (isBuffering) {
      processingState = AudioProcessingState.buffering;
    } else {
      processingState = AudioProcessingState.ready;
    }

    final playing = status.isPlaying;

    final hasEpisodes = _hasEpisodes();

    final controls = <MediaControl>[
      if (!isLive && hasEpisodes)
        MediaControl.skipToPrevious.copyWith(
          androidIcon: 'drawable/ic_player_skip_previous',
        ),
      MediaControl.rewind.copyWith(
        androidIcon: 'drawable/ic_player_rewind_10s',
      ),
      if (playing)
        MediaControl.pause.copyWith(
          androidIcon: 'drawable/ic_player_pause',
        )
      else
        MediaControl.play.copyWith(
          androidIcon: 'drawable/ic_player_play',
        ),
      MediaControl.fastForward.copyWith(
        androidIcon: 'drawable/ic_player_fast_forward_10s',
      ),
      if (!isLive && hasEpisodes)
        MediaControl.skipToNext.copyWith(
          androidIcon: 'drawable/ic_player_skip_next',
        ),
    ];

    int playPauseIndex = controls.indexWhere(
      (c) => c.action == MediaAction.play || c.action == MediaAction.pause,
    );
    List<int> compactIndices;
    if (controls.length >= 3) {
      if (playPauseIndex > 0 && playPauseIndex < controls.length - 1) {
        compactIndices = [
          playPauseIndex - 1,
          playPauseIndex,
          playPauseIndex + 1,
        ];
      } else {
        compactIndices = [0, 1, 2];
      }
    } else {
      compactIndices = List.generate(controls.length, (i) => i);
    }

    playbackState.add(
      playbackState.value.copyWith(
        processingState: isBuffering
            ? AudioProcessingState.buffering
            : processingState,
        controls: controls,
        androidCompactActionIndices: compactIndices,
        playing: playing,
        speed: playing ? _playbackSpeed : 0.0,
        systemActions: {
          MediaAction.seek,
          if (!isLive && hasEpisodes) MediaAction.skipToPrevious,
          MediaAction.rewind,
          MediaAction.fastForward,
          if (!isLive && hasEpisodes) MediaAction.skipToNext,
        },
      ),
    );
    if (Platform.isAndroid &&
        (AndroidHelper.isPipMode ||
            PlPlayerController.instance?.isAutoEnterPip == true)) {
      AndroidHelper.updatePipActions(
        PlatformDispatcher.instance.engineId!,
        isLive,
        playing,
      );
    }
  }

  void onStatusChange(PlayerStatus status, bool isBuffering, isLive) {
    if (!enableBackgroundPlay) return;

    if (_item.isEmpty) return;
    setPlaybackState(status, isBuffering, isLive);
  }

  void onVideoDetailChange(
    dynamic data,
    int cid,
    String herotag, {
    String? artist,
    String? cover,
  }) {
    if (!enableBackgroundPlay) return;
    currentHeroTag = herotag;
    // if (kDebugMode) {
    //   debugPrint('当前调用栈为：');
    //   debugPrint(StackTrace.current);
    // }
    if (!_hasPlaybackSource) return;
    if (data == null) return;

    // Windows SMTC 弹窗与部分 Android OEM 胶囊/锁屏解码器对 WebP 支持不佳，
    // 将图床处理参数的 .webp 后缀换为 .jpg（由图床转码），其他平台维持原状。
    Uri? getUri(String? cover) {
      if (cover == null || cover.trim().isEmpty) return null;
      String url = ImageUtils.safeThumbnailUrl(cover);
      if (url.isEmpty) return null;
      if ((Platform.isWindows || Platform.isAndroid) &&
          url.contains('@') &&
          url.endsWith('.webp')) {
        url = '${url.substring(0, url.length - '.webp'.length)}.jpg';
      }
      return Uri.tryParse(url);
    }

    late final id = '$cid$herotag';
    final MediaItem mediaItem;
    switch (data) {
      case VideoDetailData(:final pages):
        if (pages != null && pages.length > 1) {
          final current = pages.firstWhereOrNull((e) => e.cid == cid);
          final title = _displayLabel(
            (current?.part?.isNotEmpty == true) ? current!.part : data.title,
          );
          final owner = _displayLabel(data.owner?.name);
          final album = _displayLabel(data.title);
          mediaItem = MediaItem(
            id: id,
            title: title,
            artist: owner.isNotEmpty ? owner : null,
            album: album.isNotEmpty ? album : Constants.appName,
            displayTitle: title,
            displaySubtitle: owner.isNotEmpty
                ? owner
                : (album.isNotEmpty ? album : Constants.appName),
            duration: Duration(seconds: current?.duration ?? 0),
            artUri: getUri(data.pic),
          );
        } else {
          final title = _displayLabel(data.title);
          final owner = _displayLabel(data.owner?.name);
          mediaItem = MediaItem(
            id: id,
            title: title,
            artist: owner.isNotEmpty ? owner : null,
            album: Constants.appName,
            displayTitle: title,
            displaySubtitle: owner.isNotEmpty ? owner : Constants.appName,
            duration: Duration(seconds: data.duration ?? 0),
            artUri: getUri(data.pic),
          );
        }
      case EpisodeItem():
        final title = _displayLabel(
          data.showTitle ?? data.longTitle ?? data.title,
        );
        final owner = _displayLabel(artist);
        mediaItem = MediaItem(
          id: id,
          title: title,
          artist: owner.isNotEmpty ? owner : null,
          album: Constants.appName,
          displayTitle: title,
          displaySubtitle: owner.isNotEmpty ? owner : Constants.appName,
          duration: data.from == 'pugv'
              ? Duration(seconds: data.duration ?? 0)
              : Duration(milliseconds: data.duration ?? 0),
          artUri: getUri(data.cover),
        );
      case RoomInfoH5Data():
        final title = _displayLabel(data.roomInfo?.title);
        final owner = _displayLabel(data.anchorInfo?.baseInfo?.uname);
        mediaItem = MediaItem(
          id: id,
          title: title,
          artist: owner.isNotEmpty ? owner : null,
          album: Constants.appName,
          displayTitle: title,
          displaySubtitle: owner.isNotEmpty ? owner : Constants.appName,
          artUri: getUri(data.roomInfo?.cover),
          isLive: true,
        );
      case Part():
        final title = _displayLabel(data.part);
        final owner = _displayLabel(artist);
        mediaItem = MediaItem(
          id: id,
          title: title,
          artist: owner.isNotEmpty ? owner : null,
          album: Constants.appName,
          displayTitle: title,
          displaySubtitle: owner.isNotEmpty ? owner : Constants.appName,
          duration: Duration(seconds: data.duration ?? 0),
          artUri: getUri(cover),
        );
      case DetailItem(:final arc):
        final title = _displayLabel(arc.title);
        final owner = _displayLabel(data.owner.name);
        mediaItem = MediaItem(
          id: id,
          title: title,
          artist: owner.isNotEmpty ? owner : null,
          album: Constants.appName,
          displayTitle: title,
          displaySubtitle: owner.isNotEmpty ? owner : Constants.appName,
          duration: Duration(seconds: arc.duration.toInt()),
          artUri: getUri(arc.cover),
        );
      case BiliDownloadEntryInfo():
        final coverFile = File(
          path.join(data.entryDirPath, PathUtils.coverName),
        );
        final uri = coverFile.existsSync()
            ? coverFile.absolute.uri
            : getUri(data.cover);
        final title = _displayLabel(data.showTitle);
        final owner = _displayLabel(data.ownerName);
        mediaItem = MediaItem(
          id: id,
          title: title,
          artist: owner.isNotEmpty ? owner : null,
          album: Constants.appName,
          displayTitle: title,
          displaySubtitle: owner.isNotEmpty ? owner : Constants.appName,
          duration: Duration(milliseconds: data.totalTimeMilli),
          artUri: uri,
        );
      default:
        return;
    }
    // if (kDebugMode) debugPrint("exist: ${PlPlayerController.instanceExists()}");
    if (!_hasPlaybackSource) return;
    _item
      ..removeWhere((item) => item.id == id || item.id.endsWith(herotag))
      ..add(mediaItem);
    setMediaItem(mediaItem);
  }

  void onVideoDetailDispose(String herotag) {
    _item.removeWhere((item) => item.id.endsWith(herotag));
    if (currentHeroTag != herotag) {
      return;
    }
    if (_item.isEmpty) {
      // No page owns the media session anymore. Clear it even if background
      // play was toggled off after the notification appeared.
      _clearCurrentSession();
    } else {
      _clearCurrentSession(clearItems: false);
    }
  }

  void clear() {
    _clearCurrentSession();
  }

  void onPositionChange(Duration position) {
    if (!enableBackgroundPlay || _item.isEmpty || !_hasPlaybackSource) {
      return;
    }

    playbackState.add(
      playbackState.value.copyWith(
        updatePosition: position,
      ),
    );
  }
}
