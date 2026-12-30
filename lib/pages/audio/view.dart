import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/services/ui_translate/prewarm_strings.dart';
import 'package:PiliPlus/common/widgets/cover_translate_button.dart';
import 'dart:math' show min;
import 'dart:ui' show ImageFilter;
import 'package:cached_network_image_ce/cached_network_image.dart';

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/button/icon_button.dart';
import 'package:PiliPlus/common/widgets/flutter/popup_menu.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/gesture/tap_gesture_recognizer.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/image_viewer/hero.dart';
import 'package:PiliPlus/common/widgets/progress_bar/audio_video_progress_bar.dart';
import 'package:PiliPlus/common/widgets/progress_bar/segment_progress_bar.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart'
    show platformClampingPhysics;
import 'package:PiliPlus/common/widgets/selection_text.dart';
import 'package:PiliPlus/grpc/bilibili/app/listener/v1.pb.dart';
import 'package:PiliPlus/models/common/image_preview_type.dart';
import 'package:PiliPlus/models/common/image_type.dart';
import 'package:PiliPlus/models/common/video/audio_quality.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/pages/audio/controller.dart';
import 'package:PiliPlus/pages/audio/volume_button.dart';
import 'package:PiliPlus/pages/live_room/controller.dart';
import 'package:PiliPlus/pages/setting/models/play_settings.dart'
    show showPlayerVolumeDialog;
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/action_item.dart';
import 'package:PiliPlus/pages/video/widgets/header_control.dart'
    show HeaderControlState;
import 'package:PiliPlus/plugin/pl_player/models/play_repeat.dart';
import 'package:PiliPlus/services/shutdown_timer_service.dart';
import 'package:PiliPlus/services/pip_overlay_service.dart';
import 'package:PiliPlus/services/live_pip_overlay_service.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/extension/context_ext.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/size_ext.dart';
import 'package:PiliPlus/utils/extension/string_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart' hide DraggableScrollableSheet;

class AudioPage extends StatefulWidget {
  const AudioPage({super.key});

  @override
  State<AudioPage> createState() => _AudioPageState();

  static Future<void>? toAudioPage({
    int? id,
    required int oid,
    List<int>? subId,
    required int itemType,
    required PlaylistSource from,
    String? heroTag,
    Duration? start,
    /// 只有**本地缓存音频**（`file://` 直链）才从外面传进来。
    ///
    /// 网络源一律由听视频页自己取流：视频页那一次取流的结果可能根本不存在，
    /// 也可能是一张在当前线路上拉不动的直链，继承它等于把视频的卡死照搬过来。
    String? audioUrl,
    int? extraId,
    /// 只有本地缓存音频用得上：本地文件没有取流过程，音质只能从参数带过来。
    /// 网络源一律以听视频页自己取到的轨道为准，这个值不会被采用。
    AudioQuality? audioQa,
  }) {
    heroTag ??= Utils.makeHeroTag(oid);
    return Get.toNamed(
      '/audio',
      arguments: {
        'id': ?id,
        'oid': oid,
        'subId': ?subId,
        'from': from,
        'itemType': itemType,
        'heroTag': heroTag,
        'start': ?start,
        'audioUrl': ?audioUrl,
        'extraId': ?extraId,
        'audioQa': ?audioQa?.code,
      },
    );
  }
}

extension _ListOrderExt on ListOrder {
  String get title => const ['无序', '正序', '倒序', '随机'][value];
}

class _AudioPageState extends State<AudioPage> {
  late final _controller = Get.put(
    AudioController(),
    tag: Get.arguments['heroTag'] ?? Utils.generateRandomString(8),
  );

  @override
  void initState() {
    super.initState();
    // 预翻译：本页 ⋮ 菜单/确认框是「点开才渲染」，提前排队。
    PrewarmStrings.warmVideo();
    // 进入听视频界面时，确保关闭所有应用内小窗
    if (PipOverlayService.isInPipMode) {
      PipOverlayService.stopPip(
        callOnClose: false,
        immediate: true,
        releaseSavedOwner: true,
        // 仅 Pop 收起时小窗独立持有播放器计数；Push 收起时原页仍在栈内，只暂停不 dispose
        disposeSavedOwnerPlayer: PipOverlayService.isFromPop,
      );
    }
    if (LivePipOverlayService.isInPipMode) {
      final savedLive =
          LivePipOverlayService.getSavedController<LiveRoomController>();
      final liveFromPop = LivePipOverlayService.consumeFromPop();
      // 旧直播 controller 就此退休，关闭其弹幕流/计时器/通知条目防泄漏
      LivePipOverlayService.cleanupSavedController();
      LivePipOverlayService.stopLivePip(callOnClose: false, immediate: true);
      final savedPlayer = savedLive?.plPlayerController;
      if (savedPlayer != null) {
        if (liveFromPop) {
          savedPlayer.dispose();
          if (savedPlayer.videoPlayerController != null && savedPlayer.isLive) {
            savedPlayer.pause();
          }
        } else if (savedPlayer.isLive) {
          savedPlayer.pause();
        }
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.didChangeDependencies(context);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final isDark = colorScheme.brightness == Brightness.dark;
    final isPortrait = MediaQuery.sizeOf(context).isPortrait;
    final padding = MediaQuery.viewPaddingOf(context);
    final isExpressive = AppDesignConfig.isExpressive;
    final topGlassInset = isExpressive ? kToolbarHeight + padding.top : 0.0;

    final controlsWidget = isExpressive
        ? GlassSurface(
            tier: GlassTier.standard,
            borderRadius: const BorderRadius.all(Radius.circular(28)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _buildControls(),
          )
        : _buildControls();

    final bodyContent = Padding(
      padding: EdgeInsets.only(
        top: topGlassInset,
        left: 20 + padding.left,
        right: 20 + padding.right,
        bottom: 30 + padding.bottom,
      ),
      child: isPortrait
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildInfo(colorScheme, isPortrait)),
                const SizedBox(height: 25),
                _buildProgressBar(colorScheme),
                _buildDuration(colorScheme),
                controlsWidget,
              ],
            )
          : Row(
              spacing: 12,
              children: [
                Expanded(
                  child: _buildInfo(colorScheme, isPortrait),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() {
                        final audioItem = _controller.audioItem.value;
                        if (audioItem != null) {
                          return _buildActions(audioItem);
                        }
                        return const SizedBox.shrink();
                      }),
                      const SizedBox(height: 25),
                      _buildProgressBar(colorScheme),
                      _buildDuration(colorScheme),
                      controlsWidget,
                    ],
                  ),
                ),
              ],
            ),
    );

    final scaffold = SimpleScaffold(
      extendBodyBehindAppBar: isExpressive,
      backgroundColor: isExpressive ? Colors.transparent : null,
      appBar: GlassAppBar(
        actions: [
          if (_controller.isUgc && _controller.enableSponsorBlock)
            Obx(() {
              UiTranslateService.to.revision.value;
              if (_controller.segmentProgressList.isNotEmpty) {
                return IconButton(
                  tooltip: uiTx('片段信息'),
                  onPressed: _controller.showSBDetail,
                  icon: const Icon(MdiIcons.advertisements, size: 22),
                );
              }
              return const SizedBox.shrink();
            }),
          if (_controller.isUgc)
            Obx(() {
              // 播放的已是缓存音频的本地文件：不再提供下载入口，避免重复落盘
              if (_controller.isFileSource.value) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: uiTx('下载音频到本地'),
                onPressed: () => _controller.onDownloadAudioLocal(context),
                icon: const Icon(Icons.download_outlined, size: 22),
              );
            }),
          Obx(() {
            UiTranslateService.to.revision.value;
              return StaticPopupMenuButton<ListOrder>(
                tooltip: uiTx('排序'),
                icon: const Icon(Icons.sort, size: 22),
                initialValue: _controller.order,
                onSelected: (value) {
                  _controller.onChangeOrder(value);
                  (context as Element).markNeedsBuild();
                },
                itemBuilder: (context) => ListOrder.values
                    .map((e) => PopupMenuItem(value: e, child: Text(uiTx(e.title))))
                    .toList(),
              );
            },
          ),
          IconButton(
            tooltip: uiTx('定时关闭'),
            onPressed: () => shutdownTimerService
              ..onPause ??= _controller.onPause
              ..isPlaying ??= _controller.isPlaying
              ..showScheduleExitDialog(
                context,
                isFullScreen: false,
              ),
            icon: const Icon(Icons.schedule, size: 22),
          ),
          if (_controller.isUgc)
            IconButton(
              tooltip: uiTx('更多'),
              onPressed: _showMore,
              icon: const Icon(Icons.more_vert, size: 22),
            ),
          const SizedBox(width: 5),
        ],
      ),
      body: bodyContent,
    );

    if (!isExpressive) return scaffold;

    return BackdropGroup(
      child: Material(
        color: colorScheme.surface,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Obx(() {
              final cover = _controller.audioItem.value?.arc.cover.http2https;
              final useBlur = AppDesignConfig.useBlur(context);
              if (cover == null || cover.isEmpty || !useBlur) {
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colorScheme.primaryContainer.withValues(
                          alpha: isDark ? 0.32 : 0.45,
                        ),
                        colorScheme.surface,
                      ],
                    ),
                  ),
                );
              }
              return Stack(
                fit: StackFit.expand,
                children: [
                  ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 36, sigmaY: 36),
                    child: CachedNetworkImage(
                      imageUrl: cover,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  ColoredBox(
                    color: colorScheme.surface.withValues(
                      alpha: isDark ? 0.64 : 0.76,
                    ),
                  ),
                ],
              );
            }),
            scaffold,
          ],
        ),
      ),
    );
  }

  void _showPlaylist() {
    if (_controller.playlist case final playlist?) {
      final initialScrollOffset = 45.0 * _controller.index!;
      final scrollController = ScrollController(
        initialScrollOffset: initialScrollOffset,
      );
      showExpressiveBottomSheet(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        constraints: BoxConstraints(
          maxWidth: min(640, context.mediaQueryShortestSide),
        ),
        builder: (context) {
          final colorScheme = ColorScheme.of(context);
          Widget child = CustomScrollView(
            controller: scrollController,
            physics: _controller.reachStart
                ? null
                : const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom + 100,
                ),
                sliver: SliverList.builder(
                  itemCount: playlist.length,
                  itemBuilder: (_, index) {
                    if (index == playlist.length - 1) {
                      _controller.loadNext(context);
                    }
                    final isCurr = index == _controller.index;
                    final item = playlist[index];
                    if (item.parts.length > 1) {
                      final subId = _controller.subId.firstOrNull;
                      return ExpansionTile(
                        dense: true,
                        minTileHeight: 45,
                        initiallyExpanded: isCurr,
                        collapsedIconColor: isCurr ? colorScheme.primary : null,
                        iconColor: isCurr ? null : colorScheme.onSurfaceVariant,
                        title: Obx(() {
                          UiTranslateService.to.revision.value;
                          return Text(
                            uiTxTight(item.arc.title),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: isCurr
                                ? TextStyle(
                                    fontSize: 14,
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  )
                                : const TextStyle(fontSize: 14),
                          );
                        }),
                        trailing: isCurr
                            ? null
                            : iconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  if (index < _controller.index!) {
                                    _controller.index -= 1;
                                  }
                                  playlist.removeAt(index);
                                  (context as Element).markNeedsBuild();
                                },
                                iconColor: colorScheme.outline,
                                size: 28,
                                iconSize: 18,
                              ),
                        children: item.parts.map((e) {
                          final isCurr = e.subId == subId;
                          return ListTile(
                            dense: true,
                            minTileHeight: 45,
                            contentPadding: const EdgeInsetsDirectional.only(
                              start: 56.0,
                              end: 24.0,
                            ),
                            onTap: () {
                              Get.back();
                              if (!isCurr) {
                                _controller.playIndex(
                                  index,
                                  subId: [e.subId],
                                );
                              }
                            },
                            title: Text.rich(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: isCurr
                                  ? TextStyle(
                                      fontSize: 14,
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    )
                                  : TextStyle(
                                      fontSize: 14,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              TextSpan(
                                children: [
                                  if (isCurr) ...[
                                    WidgetSpan(
                                      alignment: .bottom,
                                      child: Image.asset(
                                        Assets.livingChart,
                                        width: 16,
                                        height: 16,
                                        cacheWidth: 16.cacheSize(
                                          context,
                                        ),
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                    const TextSpan(text: '  '),
                                  ],
                                  TextSpan(text: uiTx(e.title)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    }
                    return ListTile(
                      dense: true,
                      minTileHeight: 45,
                      onTap: () {
                        Get.back();
                        if (!isCurr) {
                          _controller.playIndex(index);
                        }
                      },
                      title: Obx(() {
                        UiTranslateService.to.revision.value;
                        return Text.rich(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: isCurr
                              ? TextStyle(
                                  fontSize: 14,
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                )
                              : const TextStyle(fontSize: 14),
                          TextSpan(
                            children: [
                              if (isCurr) ...[
                                WidgetSpan(
                                  alignment: .bottom,
                                  child: Image.asset(
                                    Assets.livingChart,
                                    width: 16,
                                    height: 16,
                                    cacheWidth: 16.cacheSize(
                                      context,
                                    ),
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const TextSpan(text: '  '),
                              ],
                              TextSpan(
                                text: uiTxTight(item.arc.title),
                              ),
                            ],
                          ),
                        );
                      }),
                      trailing: isCurr
                          ? null
                          : iconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                if (index < _controller.index!) {
                                  _controller.index -= 1;
                                }
                                playlist.removeAt(index);
                                (context as Element).markNeedsBuild();
                              },
                              iconColor: colorScheme.outline,
                              size: 28,
                              iconSize: 18,
                            ),
                    );
                  },
                ),
              ),
            ],
          );
          if (!_controller.reachStart) {
            child = refreshIndicator(
              onRefresh: () => _controller.loadPrev(context),
              isClampingScrollPhysics: true,
              child: child,
            );
          }
          return FractionallySizedBox(
            heightFactor:
                PlatformUtils.isMobile && !context.mediaQuerySize.isPortrait
                ? 1.0
                : 0.7,
            alignment: Alignment.bottomCenter,
            child: Column(
              children: [
                InkWell(
                  onTap: Get.back,
                  borderRadius: Style.bottomSheetRadius,
                  child: SizedBox(
                    height: 35,
                    child: Center(
                      child: Container(
                        width: 32,
                        height: 3,
                        decoration: BoxDecoration(
                          color: colorScheme.outline,
                          borderRadius: const .all(.circular(3)),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Material(
                    type: .transparency,
                    child: child,
                  ),
                ),
                Divider(
                  height: 1,
                  color: colorScheme.outline.withValues(alpha: 0.1),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  child: InkWell(
                    onTap: Get.back,
                    child: SizedBox(
                      height: 45,
                      child: Center(
                        child: Text(uiTx('关闭'),
                          style: TextStyle(color: colorScheme.outline),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ).whenComplete(scrollController.dispose);
    }
  }

  /// 音质选择弹窗。用项目既有的 [SelectDialog]，与设置页的音质选择同一套交互。
  ///
  /// 只列出**本次取流真实含有**的档位——服务端没下发的档位选了也播不了，
  /// 官方同样只显示可选项。切换只换 DASH 轨道，不重新取流。
  Future<void> _showAudioQaDialog() async {
    final qualities = _controller.availableAudioQualities;
    // 只有一档时没什么可选的，直接按项目惯用的 toast 提示当前档位。
    if (qualities.length < 2) {
      SmartDialog.showToast(
        '${uiTx('当前音质')}：${uiTx(_controller.currentAudioQa.value.desc)}',
      );
      return;
    }
    final res = await showExpressiveDialog<int>(
      context: context,
      builder: (context) => SelectDialog<int>(
        // SelectDialog 内部会对 title 再做一次 uiTx，这里传原文即可。
        title: uiTx('音质'),
        value: _controller.currentAudioQa.value.code,
        values: qualities.map((e) => (e.code, e.desc)).toList(),
      ),
    );
    if (res != null) {
      final target = qualities.where((e) => e.code == res).firstOrNull;
      if (target != null) {
        await _controller.setAudioQa(target);
      }
    }
  }

  void _showPlaySettings() {
    showExpressiveBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxWidth: min(640, context.mediaQueryShortestSide),
      ),
      builder: (context) {
        final colorScheme = ColorScheme.of(context);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: Get.back,
              borderRadius: Style.bottomSheetRadius,
              child: SizedBox(
                height: 35,
                child: Center(
                  child: Container(
                    width: 32,
                    height: 3,
                    decoration: BoxDecoration(
                      color: colorScheme.outline,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                top: 12,
                left: 20,
                right: 20,
                bottom: MediaQuery.viewPaddingOf(context).bottom + 20,
              ),
              child: Column(
                spacing: 12,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Builder(
                    builder: (context) => Column(
                      spacing: 12,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(uiTxP('播放倍速({0})', [_controller.speed])),
                        Slider(
                          padding: EdgeInsets.zero,
                          min: 0.5,
                          max: 2.0,
                          divisions: 15,
                          value: _controller.speed,
                          onChanged: (value) {
                            _controller.speed = value.toPrecision(1);
                            (context as Element).markNeedsBuild();
                          },
                          onChangeEnd: (_) =>
                              _controller.setSpeed(_controller.speed),
                        ),
                      ],
                    ),
                  ),
                  Text(uiTx('播放模式')),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: PlayRepeat.values
                        .take(4)
                        .map(
                          (e) => _playModeWidget(
                            colorScheme: colorScheme,
                            playMode: e,
                          ),
                        )
                        .toList(),
                  ),
                  // 音质选择：与官方听视频一致，切音质只换 DASH 轨道、不重新
                  // 取流，并保留当前播放进度。用项目既有的 SelectDialog
                  // （单选 + 滚动），与设置页的音质选择同一套交互。
                  Obx(() {
                    final canSwitch =
                        _controller.availableAudioQualities.length > 1;
                    return ListTile(
                      leading: const Icon(Icons.music_video_outlined),
                      title: Text(uiTx('音质')),
                      subtitle: Text(
                        uiTx(_controller.currentAudioQa.value.desc),
                      ),
                      trailing: canSwitch
                          ? const Icon(Icons.arrow_forward_ios)
                          : null,
                      onTap: _showAudioQaDialog,
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _playModeWidget({
    required ColorScheme colorScheme,
    required PlayRepeat playMode,
  }) {
    final isCurr = playMode == _controller.playMode.value;
    final color = isCurr ? colorScheme.primary : colorScheme.outline;
    return PressableScale(
      pressedScale: 0.92,
      enableHoverLift: false,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Get.back();
          if (!isCurr) {
            _controller.playMode.value = playMode;
            GStorage.setting.put(SettingBoxKey.audioPlayMode, playMode.index);
          }
        },
        child: Column(
          spacing: 6,
          children: [
            Obx(
              () => AnimatedContainer(
                duration: AppDesignConfig.isExpressive
                    ? AppMotion.duration(AppMotion.short, context)
                    : Duration.zero,
                curve: AppMotion.curve(AppMotion.soft, context),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCurr
                      ? colorScheme.primary.withValues(alpha: 0.15)
                      : colorScheme.onInverseSurface.withValues(alpha: 0.8),
                ),
                child: Icon(
                  size: 26,
                  playMode.icon,
                  color: color,
                ),
              ),
            ),
            Text(uiTx(playMode.label),
              style: TextStyle(fontSize: 13, color: color),
            ),
          ],
        ),
      ),
    );
  }

  void _showMore() {
    showExpressiveBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxWidth: min(640, context.mediaQueryShortestSide),
      ),
      builder: (context) {
        final colorScheme = ColorScheme.of(context);
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewPaddingOf(context).bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: Get.back,
                borderRadius: Style.bottomSheetRadius,
                child: SizedBox(
                  height: 35,
                  child: Center(
                    child: Container(
                      width: 32,
                      height: 3,
                      decoration: BoxDecoration(
                        color: colorScheme.outline,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (_controller.isUgc && !_controller.isFileSource.value) ...[
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.audiotrack, size: 20),
                  title: Text(uiTx('缓存音频'), style: const TextStyle(fontSize: 14)),
                  subtitle: Text(
                    uiTx('存进 App 的缓存区，可在「离线缓存」里查看'),
                    style: const TextStyle(fontSize: 12),
                  ),
                  onTap: () {
                    Get.back();
                    _controller.onDownloadAudio(context);
                  },
                ),
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.save_alt, size: 20),
                  title: Text(
                    uiTx('下载音频到本地'),
                    style: const TextStyle(fontSize: 14),
                  ),
                  subtitle: Text(
                    uiTx('存成文件放进你选的文件夹，可在「下载音频」里查看'),
                    style: const TextStyle(fontSize: 12),
                  ),
                  onTap: () {
                    Get.back();
                    _controller.onDownloadAudioLocal(context);
                  },
                ),
              ],
              ListTile(
                dense: true,
                leading: const Icon(Icons.warning_amber_rounded, size: 20),
                title: Text(uiTx('举报'), style: const TextStyle(fontSize: 14)),
                onTap: () {
                  Get.back();
                  PageUtils.reportVideo(_controller.oid.toInt());
                },
              ),
              if (_controller.player case final player?) ...[
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.info_outline, size: 20),
                  title: Text(uiTx('播放信息'), style: const TextStyle(fontSize: 14)),
                  onTap: () {
                    Get.back();
                    HeaderControlState.showPlayerInfo(context, player: player);
                  },
                ),
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.memory, size: 20),
                  title: Text(uiTx('缓存统计'), style: const TextStyle(fontSize: 14)),
                  onTap: () {
                    Get.back();
                    // C1.2：暴露已缓存时长与占全长的比例。
                    // 官方用的是 ijk 的缓存字节统计，字节数需要内核侧支持，
                    // 这里先给播放器实际缓冲到的时间（音质档位决定了它对应多少字节）。
                    // media_kit 的缓冲时长在 player.state.buffer（不是 pl_player
                    // 控制器的 buffered），单位 Duration。
                    final bufferedSec =
                        ((_controller.player?.state.buffer.inMilliseconds ?? 0) /
                                1000)
                            .round();
                    final total = _controller.duration.value;
                    final percent = total <= 0
                        ? 0
                        : (bufferedSec * 100 / total).clamp(0, 100).round();
                    SmartDialog.showToast(
                      uiTxP('已缓存 {0}，占全长 {1}%', [
                        DurationUtils.formatDuration(bufferedSec),
                        '$percent',
                      ]),
                    );
                  },
                ),
                if (PlatformUtils.isMobile)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.volume_up, size: 20),
                    title: Text(
                      Pref.enableAppVolume
                          ? uiTx('应用内音量开启时不生效')
                          : uiTxP(
                              '播放器音量: {0}%',
                              [Pref.playerVolume.toStringAsFixed(0)],
                            ),
                      style: const TextStyle(fontSize: 14),
                    ),
                    onTap: () {
                      Get.back();
                      showPlayerVolumeDialog(
                        context,
                        () {},
                        onChanged: (value) => _controller.setVolumeCapped(
                          player,
                          value / 100,
                        ),
                      );
                    },
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildActions(DetailItem audioItem) {
    return SizedBox(
      height: Pref.videoTitleFull ? 58 : 48,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(
            () => ActionItem(
              animation: _controller.tripleAnimation,
              icon: const Icon(FontAwesomeIcons.thumbsUp),
              selectIcon: const Icon(
                FontAwesomeIcons.solidThumbsUp,
              ),
              selectStatus: _controller.hasLike.value,
              semanticsLabel: uiTx('点赞'),
              text: NumUtils.numFormat(audioItem.stat.like),
              onStartTriple: _controller.onStartTriple,
              onCancelTriple: _controller.onCancelTriple,
            ),
          ),
          Obx(
            () => ActionItem(
              animation: _controller.tripleAnimation,
              icon: const Icon(FontAwesomeIcons.b),
              selectIcon: const Icon(FontAwesomeIcons.b),
              onTap: _controller.actionCoinVideo,
              selectStatus: _controller.hasCoin,
              semanticsLabel: uiTx('投币'),
              text: NumUtils.numFormat(
                audioItem.stat.coin,
              ),
            ),
          ),
          Obx(
            () => ActionItem(
              animation: _controller.tripleAnimation,
              icon: const Icon(FontAwesomeIcons.star),
              selectIcon: const Icon(
                FontAwesomeIcons.solidStar,
              ),
              onTap: () => _controller.showFavBottomSheet(context),
              onLongPress: () => _controller.showFavBottomSheet(
                context,
                isLongPress: true,
              ),
              selectStatus: _controller.hasFav.value,
              semanticsLabel: uiTx('收藏'),
              text: NumUtils.numFormat(
                audioItem.stat.favourite,
              ),
            ),
          ),
          ActionItem(
            icon: const Icon(FontAwesomeIcons.comment),
            onTap: _controller.showReply,
            semanticsLabel: uiTx('评论'),
            text: NumUtils.numFormat(
              audioItem.stat.reply,
            ),
          ),
          ActionItem(
            icon: const Icon(
              FontAwesomeIcons.shareFromSquare,
            ),
            onTap: () => _controller.actionShareVideo(context),
            selectStatus: false,
            semanticsLabel: uiTx('分享'),
            text: NumUtils.numFormat(
              audioItem.stat.share,
            ),
          ),
          if (audioItem.associatedItem.hasOid() &&
              audioItem.associatedItem.subId.isNotEmpty)
            ActionItem(
              icon: const Icon(FontAwesomeIcons.circlePlay),
              onTap: () {
                _controller.player?.pause();
                PageUtils.toVideoPage(
                  cid: audioItem.associatedItem.subId.first.toInt(),
                  aid: audioItem.associatedItem.oid.toInt(),
                );
              },
              selectStatus: false,
              semanticsLabel: uiTx('看MV'),
              text: uiTx('看MV'),
            ),
        ],
      ),
    );
  }

  void _onDragStart(ThumbDragDetails details) {
    _controller
      ..position.value = details.seconds
      ..isDragging = true;
  }

  void _onDragUpdate(ThumbDragDetails details) {
    _controller.position.value = details.seconds;
  }

  void _onSeek(int milliseconds) {
    _controller
      ..isDragging = false
      ..player?.seek(Duration(milliseconds: milliseconds));
  }

  Widget _buildProgressBar(ColorScheme colorScheme) {
    final primary = colorScheme.primary;
    final thumbGlowColor = primary.withAlpha(80);
    final baseBarColor = colorScheme.isDark
        ? const Color(0x33FFFFFF)
        : const Color(0x33999999);
    Widget child = Obx(
      () => ProgressBar(
        progress: _controller.position.value,
        total: _controller.duration.value,
        // C1.2：把播放器已经缓冲到的位置画成已缓存段（此前音频页没传 buffered）。
        buffered:
            _controller.player?.state.buffer.inMilliseconds ?? 0,
        baseBarColor: baseBarColor,
        progressBarColor: primary,
        // C1.2 暴露缓存统计：把已缓存的那一段画出来，用户能直接看出「够不够播」
        bufferedBarColor: primary.withAlpha(90),
        thumbColor: primary,
        thumbGlowColor: thumbGlowColor,
        thumbGlowRadius: 0,
        thumbRadius: 6,
        onDragStart: _onDragStart,
        onDragUpdate: _onDragUpdate,
        onSeek: _onSeek,
      ),
    );
    if (_controller.isUgc && _controller.enableSponsorBlock) {
      child = Stack(
        children: [
          child,
          Positioned(
            left: 0,
            right: 0,
            bottom: 3.5,
            child: Obx(
              () {
                if (_controller.segmentProgressList.isNotEmpty) {
                  return SegmentProgressBar(
                    height: 5,
                    segments: _controller.segmentProgressList,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      );
    }
    if (kDebugMode || PlatformUtils.isDesktop) {
      child = Row(
        spacing: 10,
        children: [
          Expanded(child: child),
          VolumeButton(controller: _controller),
        ],
      );
    }
    return child;
  }

  Widget _buildDuration(ColorScheme colorScheme) {
    return SizedBox(
      height: 30,
      child: DefaultTextStyle(
        style: TextStyle(fontSize: 13, color: colorScheme.outline),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Obx(() {
                UiTranslateService.to.revision.value;
                final hint = _controller.loadHint.value;
                if (hint != null) {
                  // 加载/换线/重新取流时把话说出来：以前这里只有两个 00:00，
                  // 网络差的时候用户根本分不清是在加载还是已经废了。
                  return Text(
                    uiTx(hint),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  );
                }
                final position = _controller.position.value;
                if (_controller.player != null) {
                  return Text(
                    DurationUtils.formatDuration(position),
                  );
                }
                return const SizedBox.shrink();
              }),
            ),
            Obx(() {
              final duration = _controller.duration.value;
              if (_controller.player != null) {
                return Text(
                  DurationUtils.formatDuration(duration),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        PressableScale(
          pressedScale: 0.88,
          enableHoverLift: false,
          child: Obx(
            () => IconButton(
              onPressed: _showPlaySettings,
              icon: Icon(
                size: 26,
                _controller.playMode.value.icon,
              ),
            ),
          ),
        ),
        PressableScale(
          pressedScale: 0.88,
          enableHoverLift: false,
          child: IconButton(
            onPressed: _controller.playPrev,
            icon: const Icon(
              size: 40,
              Icons.skip_previous_rounded,
            ),
          ),
        ),
        PressableScale(
          pressedScale: 0.88,
          enableHoverLift: false,
          child: Obx(() {
            final isExpressive = AppDesignConfig.isExpressive;
            final btn = IconButton(
              onPressed: _controller.playOrPause,
              color: isExpressive
                  ? ColorScheme.of(context).onPrimaryContainer
                  : null,
              icon: AnimatedIcon(
                size: 40,
                icon: AnimatedIcons.play_pause,
                progress: _controller.animController,
              ),
            );
            if (!isExpressive) return btn;
            return DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ColorScheme.of(context).primaryContainer,
              ),
              child: btn,
            );
          }),
        ),
        PressableScale(
          pressedScale: 0.88,
          enableHoverLift: false,
          child: IconButton(
            onPressed: _controller.playNext,
            icon: const Icon(
              size: 40,
              Icons.skip_next_rounded,
            ),
          ),
        ),
        PressableScale(
          pressedScale: 0.88,
          enableHoverLift: false,
          child: IconButton(
            onPressed: _showPlaylist,
            icon: const Icon(
              size: 26,
              Icons.menu_rounded,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfo(ColorScheme colorScheme, bool isPortrait) {
    return Obx(() {
      // 读一次 revision：译文到位后信息区整块重建
      UiTranslateService.to.revision.value;
      final audioItem = _controller.audioItem.value;
      if (audioItem != null) {
        final cover = audioItem.arc.cover.http2https;
        return Column(
          children: [
            Expanded(
              child: Center(
                child: ListView(
                  padding: .zero,
                  shrinkWrap: true,
                  physics: platformClampingPhysics,
                  key: const PageStorageKey(_AudioPageState),
                  children: [
                    Obx(() {
                      final coverWidget = Center(
                        key: ValueKey(cover),
                        child: GestureDetector(
                          onTap: () => PageUtils.imageView(
                            imgList: [SourceModel(url: cover)],
                          ),
                          child: fromHero(
                            tag: cover,
                            child: Stack(
                              children: [
                                NetworkImgLayer(
                                  src: cover,
                                  width: 170,
                                  height: 170,
                                  cacheWidth: false,
                                ),
                                CoverTranslateButton(cover: cover),
                              ],
                            ),
                          ),
                        ),
                      );
                      if (!AppDesignConfig.isExpressive) return coverWidget;
                      return AnimatedSwitcher(
                        duration: AppMotion.duration(AppMotion.medium, context),
                        switchInCurve: AppMotion.curve(
                          AppMotion.emphasized,
                          context,
                        ),
                        child: coverWidget,
                      );
                    }),
                    const SizedBox(height: 12),
                    SelectionText(
                      uiTxTight(audioItem.arc.title),
                      style: const TextStyle(height: 1.7, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    if (audioItem.owner.hasName()) ...[
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          _controller.player?.pause();
                          Get.toNamed('/member?mid=${audioItem.owner.mid}');
                        },
                        child: Row(
                          spacing: 6,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (audioItem.owner.hasAvatar())
                              NetworkImgLayer(
                                src: audioItem.owner.avatar,
                                width: 22,
                                height: 22,
                                type: ImageType.avatar,
                              ),
                            Text(
                              uiTx(
                                remarkedName(
                                  audioItem.owner.mid.toInt(),
                                  audioItem.owner.name,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      children: [
                        Icon(
                          size: 14,
                          Icons.headphones_outlined,
                          color: colorScheme.outline,
                        ),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    ' ${NumUtils.numFormat(audioItem.stat.view)}   '
                                    '${DateFormatUtils.dateFormat(audioItem.arc.publish.toInt(), long: DateFormatUtils.longFormatD)}   ',
                              ),
                              TextSpan(
                                text: audioItem.arc.displayedOid,
                                style: TextStyle(color: colorScheme.secondary),
                                recognizer: NoDeadlineTapGestureRecognizer()
                                  ..onTap = () => Utils.copyText(
                                    audioItem.arc.displayedOid,
                                  ),
                              ),
                            ],
                          ),
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                    if (audioItem.arc.hasDesc()) ...[
                      const SizedBox(height: 10),
                      SelectionText(uiTx(audioItem.arc.desc)),
                    ],
                  ],
                ),
              ),
            ),
            if (isPortrait) ...[
              const SizedBox(height: 10),
              _buildActions(audioItem),
            ],
          ],
        );
      }
      return const SizedBox.shrink();
    });
  }
}

extension _PlayReatExt on PlayRepeat {
  IconData get icon => switch (this) {
    PlayRepeat.pause => Icons.pause_rounded,
    PlayRepeat.listOrder => Icons.keyboard_double_arrow_right_rounded,
    PlayRepeat.singleCycle => Icons.play_circle_outline_rounded,
    PlayRepeat.listCycle => Icons.sync_rounded,
    PlayRepeat.autoPlayRelated => throw UnimplementedError(),
  };
}
