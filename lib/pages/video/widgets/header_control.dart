import 'dart:async' show StreamSubscription, Timer, unawaited;
import 'dart:convert' show jsonDecode, jsonEncode, utf8;
import 'dart:io' show Platform, File;
import 'dart:typed_data' show Uint8List;

import 'package:PiliPlus/common/widgets/button/icon_button.dart';
import 'package:PiliPlus/common/widgets/custom_icon.dart';
import 'package:PiliPlus/common/widgets/dialog/report.dart';
import 'package:PiliPlus/common/widgets/dialog/simple_dialog_option.dart';
import 'package:PiliPlus/common/widgets/marquee.dart';
import 'package:PiliPlus/http/danmaku.dart';
import 'package:PiliPlus/http/danmaku_block.dart';
import 'package:PiliPlus/http/live.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/common/super_resolution_type.dart';
import 'package:PiliPlus/models/common/video/audio_quality.dart';
import 'package:PiliPlus/models/common/video/video_decode_type.dart';
import 'package:PiliPlus/models/common/video/video_quality.dart';
import 'package:PiliPlus/models/video/play/url.dart';
import 'package:PiliPlus/models_new/video/video_play_info/subtitle.dart';
import 'package:PiliPlus/pages/common/common_intro_controller.dart';
import 'package:PiliPlus/pages/danmaku/danmaku_model.dart';
import 'package:PiliPlus/pages/setting/models/play_settings.dart'
    show showPlayerVolumeDialog;
import 'package:PiliPlus/pages/setting/widgets/cdn_select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/popup_item.dart';
import 'package:PiliPlus/pages/video/controller.dart';
import 'package:PiliPlus/pages/video/introduction/local/controller.dart';
import 'package:PiliPlus/pages/video/introduction/pgc/controller.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/controller.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/action_item.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/menu_row.dart';
import 'package:PiliPlus/pages/video/widgets/header_mixin.dart';
import 'package:PiliPlus/pages/video/widgets/player_info_dialog.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/plugin/pl_player/models/data_source.dart';
import 'package:PiliPlus/plugin/pl_player/models/fullscreen_layout.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_repeat.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/fullscreen_layout_editor.dart';
import 'package:PiliPlus/services/shutdown_timer_service.dart'
    show shutdownTimerService, ShutdownPanel;
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/android/bindings.g.dart';
import 'package:PiliPlus/utils/connectivity_utils.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/storage_utils.dart';
import 'package:PiliPlus/utils/subtitle_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:PiliPlus/utils/video_utils.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:collection/collection.dart';
import 'package:easy_debounce/easy_throttle.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show compute, kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart' hide showBottomSheet;
import 'package:media_kit/media_kit.dart' show NativePlayer;
import 'package:PiliPlus/common/design/design.dart';

class _BatteryInfo {
  const _BatteryInfo({
    required this.level,
    required this.state,
  });

  final int level;
  final BatteryState state;

  IconData? get icon => switch (state) {
    BatteryState.charging => Icons.battery_charging_full,
    BatteryState.connectedNotCharging => Icons.power,
    BatteryState.full => Icons.battery_full,
    _ => null,
  };
}

mixin TimeBatteryMixin<T extends StatefulWidget> on State<T> {
  PlPlayerController get plPlayerController;
  late final titleKey = GlobalKey();
  ContextSingleTicker? provider;
  ContextSingleTicker get effectiveProvider => provider ??= ContextSingleTicker(
    context,
    autoStart: () =>
        plPlayerController.showControls.value &&
        !plPlayerController.controlsLock.value,
  );

  bool get isPortrait;
  bool get isFullScreen;
  bool get horizontalScreen;

  Timer? _clock;
  RxString now = ''.obs;

  static final _format = DateFormat('HH:mm');

  @override
  void dispose() {
    stopBatteryInfoListener();
    stopClock();
    super.dispose();
  }

  void startClock() {
    if (!_showCurrTime) return;
    if (_clock == null) {
      now.value = _format.format(DateTime.now());
      _clock ??= Timer.periodic(const Duration(seconds: 1), (Timer t) {
        if (!mounted) {
          stopClock();
          return;
        }
        now.value = _format.format(DateTime.now());
      });
    }
  }

  void stopClock() {
    _clock?.cancel();
    _clock = null;
  }

  bool _showCurrTime = false;
  void showCurrTimeIfNeeded(bool isFullScreen) {
    _showCurrTime = !isPortrait && (isFullScreen || !horizontalScreen);
    if (!_showCurrTime) {
      stopClock();
      stopBatteryInfoListener();
    }
  }

  late final _battery = Battery();
  late final Rxn<_BatteryInfo> _batteryInfo = Rxn<_BatteryInfo>();
  StreamSubscription<BatteryState>? _batterySubscription;
  late final _showBatteryLevel = Pref.showBatteryLevel;

  Future<void> _updateBatteryInfo([BatteryState? state]) async {
    try {
      final batteryState = state ?? await _battery.batteryState;
      final batteryLevel = await _battery.batteryLevel;
      if (mounted && _showCurrTime && _showBatteryLevel) {
        _batteryInfo.value = _BatteryInfo(
          level: batteryLevel,
          state: batteryState,
        );
      }
    } catch (_) {}
  }

  bool _startBatteryInfoListenerIfNeeded() {
    if (!_showCurrTime || !_showBatteryLevel) {
      stopBatteryInfoListener();
      return false;
    }
    if (_batterySubscription != null) return false;
    _batterySubscription = _battery.onBatteryStateChanged.listen(
      (state) {
        if (mounted) {
          _updateBatteryInfo(state);
        }
      },
      onError: (_) {},
    );
    _updateBatteryInfo();
    return true;
  }

  void stopBatteryInfoListener() {
    _batterySubscription?.cancel();
    _batterySubscription = null;
  }

  void updateBatteryInfoIfNeeded() {
    if (!_showCurrTime || !_showBatteryLevel) {
      stopBatteryInfoListener();
      return;
    }
    if (_startBatteryInfoListenerIfNeeded()) return;
    if (_batteryInfo.value == null) {
      _updateBatteryInfo();
      return;
    }
    EasyThrottle.throttle(
      'updateBatteryInfo$hashCode',
      const Duration(seconds: 30),
      _updateBatteryInfo,
    );
  }

  Widget _batteryStatusIcon(_BatteryInfo batteryInfo) {
    final icon = batteryInfo.icon;
    if (icon == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(right: 3),
      child: Icon(
        icon,
        color: Colors.white,
        size: 13,
      ),
    );
  }

  List<Widget>? timeBatteryWidgets({
    bool showClock = true,
    bool showBattery = true,
  }) {
    if (_showCurrTime) {
      return [
        if (showBattery && _showBatteryLevel) ...[
          Obx(
            () {
              final batteryInfo = _batteryInfo.value;
              if (batteryInfo == null) {
                return const SizedBox.shrink();
              }
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _batteryStatusIcon(batteryInfo),
                  Text(
                    '${batteryInfo.level}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 10),
        ],
        if (showClock)
          Obx(
            () => Text(
              now.value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
              ),
            ),
          ),
      ];
    }
    return null;
  }
}

class HeaderControl extends StatefulWidget {
  const HeaderControl({
    required this.isPortrait,
    required this.controller,
    required this.videoDetailCtr,
    required this.heroTag,
    this.canAdjustPageRatio,
    this.onAdjustPageRatio,
    super.key,
  });

  final bool isPortrait;
  final PlPlayerController controller;
  final VideoDetailController videoDetailCtr;
  final String heroTag;
  final bool Function()? canAdjustPageRatio;
  final VoidCallback? onAdjustPageRatio;

  @override
  State<HeaderControl> createState() => HeaderControlState();

  static Future<bool> likeDanmaku(VideoDanmaku extra, int cid) async {
    if (!Accounts.main.isLogin) {
      SmartDialog.showToast(uiTx('请先登录'));
      return false;
    }
    final isLike = !extra.isLike;
    final res = await DanmakuHttp.danmakuLike(
      isLike: isLike,
      cid: cid,
      id: extra.id,
    );
    if (res.isSuccess) {
      extra.isLike = isLike;
      if (isLike) {
        extra.like++;
      } else {
        extra.like--;
      }
      SmartDialog.showToast(isLike ? uiTx('点赞成功') : uiTx('取消点赞成功'));
      return true;
    } else {
      res.toast();
      if (res case Error(:final code)) {
        if (code == 65006) {
          extra.isLike = true;
          return true;
        }
        if (code == 65004) {
          extra.isLike = false;
          return true;
        }
      }
      return false;
    }
  }

  static Future<bool> deleteDanmaku(int id, int cid) async {
    final res = await DanmakuHttp.danmakuRecall(
      cid: cid,
      id: id,
    );
    if (res.isSuccess) {
      SmartDialog.showToast(uiTx('删除成功'));
      return true;
    } else {
      res.toast();
      return false;
    }
  }

  static Future<void> reportDanmaku(
    BuildContext context, {
    required VideoDanmaku extra,
    required PlPlayerController ctr,
  }) {
    if (Accounts.main.isLogin) {
      return autoWrapReportDialog(
        context,
        ReportOptions.danmakuReport,
        withContent: ReportOptions.danmakuReportCheck,
        contentRequired: ReportOptions.danmakuReportCheck,
        (reasonType, reasonDesc, banUid) {
          if (banUid) {
            final filter = ctr.filters;
            if (filter.addUid(extra.mid)) {
              GStorage.localCache.put(LocalCacheKey.danmakuFilterRules, filter);
            }
            DanmakuFilterHttp.danmakuFilterAdd(filter: extra.mid, type: 2);
          }
          return DanmakuHttp.danmakuReport(
            reason: reasonType,
            cid: ctr.cid!,
            id: extra.id,
            content: reasonDesc,
          );
        },
      );
    } else {
      return SmartDialog.showToast(uiTx('请先登录'));
    }
  }

  static Future<void> reportLiveDanmaku(
    BuildContext context, {
    required int roomId,
    required String msg,
    required LiveDanmaku extra,
  }) {
    if (Accounts.main.isLogin) {
      return autoWrapReportDialog(
        context,
        ban: false,
        ReportOptions.liveDanmakuReport,
        withContent: ReportOptions.liveDanmakuReportCheck,
        contentRequired: ReportOptions.liveDanmakuReportCheck,
        (reasonType, reasonDesc, banUid) {
          // if (banUid) {
          //   final filter = ctr.filters;
          //   if (filter.dmUid.add(extra.mid)) {
          //     filter.count++;
          //     GStorage.localCache.put(
          //       LocalCacheKey.danmakuFilterRules,
          //       filter,
          //     );
          //   }
          //   DanmakuFilterHttp.danmakuFilterAdd(
          //     filter: extra.mid,
          //     type: 2,
          //   );
          // }
          return LiveHttp.liveDmReport(
            roomId: roomId,
            mid: extra.mid,
            msg: msg,
            reason: ReportOptions.liveDanmakuReport['']![reasonType]!,
            reasonId: reasonType,
            dmType: extra.dmType,
            idStr: extra.id,
            ts: extra.ts,
            sign: extra.ct,
          );
        },
      );
    } else {
      return SmartDialog.showToast(uiTx('请先登录'));
    }
  }
}

class HeaderControlState extends State<HeaderControl>
    with HeaderMixin, TimeBatteryMixin {
  @override
  late final PlPlayerController plPlayerController = widget.controller;
  late final VideoDetailController videoDetailCtr = widget.videoDetailCtr;
  late final PlayUrlModel videoInfo = videoDetailCtr.data;
  static const TextStyle subTitleStyle = TextStyle(fontSize: 12);
  static const TextStyle titleStyle = TextStyle(fontSize: 14);

  String get heroTag => widget.heroTag;
  late final UgcIntroController ugcIntroController;
  late final PgcIntroController pgcIntroController;
  late final LocalIntroController localIntroController;
  late CommonIntroController introController = isFileSource
      ? localIntroController
      : videoDetailCtr.isUgc
      ? ugcIntroController
      : pgcIntroController;

  @override
  bool get isPortrait => widget.isPortrait;
  @override
  late final horizontalScreen = videoDetailCtr.horizontalScreen;

  Box setting = GStorage.setting;

  @override
  void initState() {
    super.initState();
    if (isFileSource) {
      introController = Get.find<LocalIntroController>(tag: heroTag);
    } else if (videoDetailCtr.isUgc) {
      introController = Get.find<UgcIntroController>(tag: heroTag);
    } else {
      introController = Get.find<PgcIntroController>(tag: heroTag);
    }
  }

  Future<void> _editFullscreenLayout() async {
    final controller = plPlayerController;
    if (!controller.usesFullscreenLayout ||
        controller.editingFullscreenLayout) {
      return;
    }
    final player = controller.videoPlayerController;
    final source = controller.dataSource;
    final resume = controller.playerStatus.value.isPlaying;
    controller.editingFullscreenLayout = true;
    try {
      if (resume) await controller.pause();
      if (!mounted) return;
      await showGeneralDialog<void>(
        context: context,
        requestFocus: true,
        transitionDuration: const Duration(milliseconds: 150),
        pageBuilder: (context, animation, secondaryAnimation) =>
            FullscreenLayoutEditor(
              initial: controller.fullscreenLayout.value,
              title: introController.videoDetail.value.title ?? uiTx('视频标题'),
              removeSafeArea: controller.removeSafeArea,
              isMobile: PlatformUtils.isMobile,
              supportsPip:
                  (Platform.isAndroid && AndroidHelper.isPipAvailable) ||
                  PlatformUtils.isDesktop,
              onSave: controller.saveFullscreenLayout,
            ),
      );
    } finally {
      final sameSession = mounted && !videoDetailCtr.isClosed &&
          identical(player, controller.videoPlayerController) &&
          identical(source, controller.dataSource);
      final isResumed =
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
      controller.finishFullscreenLayoutEditing(
        applyOrientation: sameSession &&
            isResumed &&
            controller.usesFullscreenLayout &&
            !controller.isNativePip.value,
      );
      if (!videoDetailCtr.isClosed &&
          controller.usesFullscreenLayout &&
          controller.fullscreenLayout.value.shows(
            PlayerLayoutControl.dmCount,
          )) {
        unawaited(videoDetailCtr.ensureDmCount());
      }
      if (sameSession) {
        controller.controls = true;
        if (resume && isResumed) {
          await controller.play(hideControls: false);
        }
      }
    }
  }

  /// 设置面板
  void showSettingSheet() {
    showBottomSheet(
      (context, setState) {
        final theme = Theme.of(context);

        return Padding(
          padding: const EdgeInsets.all(12),
          child: Material(
            clipBehavior: Clip.antiAlias,
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 14),
              children: [
                if (widget.canAdjustPageRatio?.call() ?? false)
                  ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.vertical_split_outlined,
                      size: 20,
                    ),
                    title: Text(uiTx('页面比例'), style: titleStyle),
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onAdjustPageRatio?.call();
                    },
                  ),
                if (plPlayerController.usesFullscreenLayout)
                  ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.dashboard_customize_outlined,
                      size: 20,
                    ),
                    title: Text(uiTx('编辑播放器布局'), style: titleStyle),
                    onTap: () {
                      Navigator.of(context).pop();
                      _editFullscreenLayout();
                    },
                  ),
                ListTile(
                  dense: true,
                  onTap: () {
                    Get.back();
                    introController.viewLater();
                  },
                  leading: const Icon(Icons.watch_later_outlined, size: 20),
                  title: Text(uiTx('添加至「稍后再看」'), style: titleStyle),
                ),
                if (videoDetailCtr.epId == null)
                  ListTile(
                    dense: true,
                    onTap: () {
                      Get.back();
                      videoDetailCtr.showNoteList(context);
                    },
                    leading: const Icon(Icons.note_alt_outlined, size: 20),
                    title: Text(uiTx('查看笔记'), style: titleStyle),
                  ),
                if (!isFileSource)
                  ListTile(
                    dense: true,
                    onTap: () {
                      Get.back();
                      videoDetailCtr.onDownload(this.context);
                    },
                    leading: const Icon(
                      MdiIcons.folderDownloadOutline,
                      size: 20,
                    ),
                    title: Text(uiTx('视频缓存'), style: titleStyle),
                  ),
                if (!isFileSource && videoDetailCtr.isUgc)
                  ListTile(
                    dense: true,
                    onTap: () {
                      Get.back();
                      videoDetailCtr.onDownloadAudio(this.context);
                    },
                    leading: const Icon(Icons.music_note_outlined, size: 20),
                    title: Text(uiTx('音频缓存'), style: titleStyle),
                  ),
                if (!isFileSource)
                  ListTile(
                    dense: true,
                    onTap: () {
                      Get.back();
                      videoDetailCtr.onDownloadLocal(this.context);
                    },
                    leading: const Icon(Icons.save_alt, size: 20),
                    title: Text(uiTx('下载到本地'), style: titleStyle),
                  ),
                if (widget.videoDetailCtr.cover.value.isNotEmpty)
                  ListTile(
                    dense: true,
                    onTap: () {
                      Get.back();
                      ImageUtils.downloadImg([
                        widget.videoDetailCtr.cover.value,
                      ]);
                    },
                    leading: const Icon(Icons.image_outlined, size: 20),
                    title: Text(uiTx('保存封面'), style: titleStyle),
                  ),
                ListTile(
                  dense: true,
                  onTap: () {
                    Get.back();
                    shutdownTimerService.showScheduleExitDialog(
                      this.context,
                      isFullScreen: isFullScreen,
                    );
                  },
                  leading: const Icon(Icons.hourglass_top_outlined, size: 20),
                  title: Text(uiTx('定时关闭'), style: titleStyle),
                  subtitle: shutdownTimerService.isActive
                      ? ShutdownPanel(
                          buildCountdownText: (text) => Text(
                            text == null
                                ? uiTx('已结束')
                                : uiTxP('剩余 {0}', [text]),
                          ),
                          builder: (
                            context,
                            countdown,
                            onCountdown,
                            setState,
                          ) => countdown,
                        )
                      : null,
                ),
                if (!isFileSource) ...[
                  ListTile(
                    dense: true,
                    onTap: () {
                      Get.back();
                      videoDetailCtr.editPlayUrl();
                    },
                    leading: const Icon(
                      Icons.link,
                      size: 20,
                    ),
                    title: Text(uiTx('播放地址'), style: titleStyle),
                  ),
                  ListTile(
                    dense: true,
                    onTap: () {
                      Get.back();
                      videoDetailCtr.queryVideoUrl(fromReset: true);
                    },
                    leading: const Icon(Icons.refresh_outlined, size: 20),
                    title: Text(uiTx('重载视频'), style: titleStyle),
                  ),
                ],
                PopupListTile<SuperResolutionType>(
                  dense: true,
                  leading: const Icon(
                    Icons.stay_current_landscape_outlined,
                    size: 20,
                  ),
                  title: Text(uiTx('超分辨率'), style: titleStyle),
                  titleStyle: theme.textTheme.bodyLarge,
                  value: () {
                    final value = plPlayerController.superResolutionType.value;
                    return (value, value.label);
                  },
                  itemBuilder: (_) => enumItemBuilder(
                    SuperResolutionType.values,
                  ),
                  onSelected: (value, setState) {
                    plPlayerController.setShader(value);
                    setState();
                  },
                  descPosType: .subtitle,
                  descStyle: subTitleStyle,
                ),
                if (PlatformUtils.isMobile)
                  if (plPlayerController.videoPlayerController
                      case final player?)
                    Builder(
                      builder: (context) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.volume_up, size: 20),
                        title: Text(uiTx('播放器音量')),
                        subtitle: Text(
                          Pref.enableAppVolume
                              ? uiTx('应用内音量开启时不生效')
                              : uiTxP('当前: {0}%', [
                                  Pref.playerVolume.toStringAsFixed(0),
                                ]),
                        ),
                        onTap: () => showPlayerVolumeDialog(
                          context,
                          () => (context as Element).markNeedsBuild(),
                          onChanged: (value) =>
                              plPlayerController.setVolumeCapped(
                                player,
                                value / 100,
                              ),
                        ),
                      ),
                    ),
                if (!isFileSource)
                  ListTile(
                    dense: true,
                    title: Text(uiTx('CDN 设置'), style: titleStyle),
                    leading: const Icon(MdiIcons.cloudPlusOutline, size: 20),
                    subtitle: Text(
                      uiTxP('当前：{0}，无法播放请切换', [uiTx(VideoUtils.effectiveCdnDesc())]),
                      style: subTitleStyle,
                    ),
                    onTap: () async {
                      Get.back();
                      final result = await showExpressiveDialog<CdnSelectResult>(
                        context: context,
                        builder: (context) => CdnSelectDialog(
                          // APP 同源直链的签名绑定主机且不带 Referer，无法改写主机做
                          // 测速（改写必 403）。此时不传样本，让测速自行获取 Web 样本，
                          // 否则整张 CDN 列表都会显示「此视频可能无法替换为该CDN」。
                          sample: videoInfo.isAppSource
                              ? null
                              : videoInfo.dash?.video?.firstOrNull,
                        ),
                      );
                      if (result != null) {
                        await applyCdnSelectResult(
                          result,
                          toastSuffix: uiTx('，正在重载视频'),
                        );
                        videoDetailCtr.queryVideoUrl(fromReset: true);
                      }
                    },
                  ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    spacing: 10,
                    children: [
                      if (PlatformUtils.isDesktop) ...[
                        ActionRowLineItem(
                          iconData: Icons.rotate_left,
                          onTap: () => videoDetailCtr.rotate =
                              videoDetailCtr.calcRotate(-90),
                          text: uiTx('向左旋转'),
                          selectStatus: false,
                        ),
                        ActionRowLineItem(
                          iconData: Icons.rotate_right,
                          onTap: () => videoDetailCtr.rotate =
                              videoDetailCtr.calcRotate(90),
                          text: uiTx('向右旋转'),
                          selectStatus: false,
                        ),
                      ],
                      Obx(
                        () {
                          final flipX = plPlayerController.flipX.value;
                          return ActionRowLineItem(
                            iconData: Icons.flip,
                            onTap: () =>
                                plPlayerController.flipX.value = !flipX,
                            text: uiTx('左右翻转'),
                            selectStatus: flipX,
                          );
                        },
                      ),
                      Obx(
                        () {
                          final flipY = plPlayerController.flipY.value;
                          return ActionRowLineItem(
                            icon: Icon(
                              CustomIcons.flip_rotate_90,
                              size: 13,
                              color: flipY
                                  ? theme.colorScheme.onSecondaryContainer
                                  : theme.colorScheme.outline,
                            ),
                            onTap: () {
                              plPlayerController.flipY.value = !flipY;
                            },
                            text: uiTx('上下翻转'),
                            selectStatus: flipY,
                          );
                        },
                      ),
                      if ((isFileSource &&
                              !(plPlayerController.dataSource as FileSource)
                                  .isMp4) ||
                          (!isFileSource &&
                              videoDetailCtr.audioUrl?.isNotEmpty == true))
                        Obx(
                          () {
                            final onlyPlayAudio =
                                plPlayerController.onlyPlayAudio.value;
                            return ActionRowLineItem(
                              iconData: Icons.headphones,
                              onTap: () {
                                plPlayerController.onlyPlayAudio.value =
                                    !onlyPlayAudio;
                                plPlayerController.markManualOnlyPlayAudio(
                                  !onlyPlayAudio,
                                );
                                final player =
                                    plPlayerController.videoPlayerController!;
                                if (onlyPlayAudio &&
                                    player.state.tracks.video.length <= 2) {
                                  videoDetailCtr.playerInit();
                                } else {
                                  player.setProperty(
                                    'file-local-options/vid',
                                    onlyPlayAudio ? 'auto' : 'no',
                                  );
                                }
                              },
                              text: uiTx('听视频'),
                              selectStatus: onlyPlayAudio,
                            );
                          },
                        ),
                      if (PlatformUtils.isMobile)
                        Obx(
                          () => ActionRowLineItem(
                            iconData: Icons.play_circle_outline,
                            onTap:
                                plPlayerController.setContinuePlayInBackground,
                            text: uiTx('后台播放'),
                            selectStatus: plPlayerController
                                .continuePlayInBackground
                                .value,
                          ),
                        ),
                    ],
                  ),
                ),
                if (!isFileSource) ...[
                  ListTile(
                    dense: true,
                    onTap: () {
                      Get.back();
                      showSetVideoQa();
                    },
                    leading: const Icon(Icons.play_circle_outline, size: 20),
                    title: Text(uiTx('选择画质'), style: titleStyle),
                    subtitle: Text(
                      uiTxP('当前画质 {0}', [uiTx(videoDetailCtr.currentVideoQa.value?.desc ?? '')]),
                      style: subTitleStyle,
                    ),
                  ),
                  if (videoDetailCtr.currentAudioQa.value != null)
                    ListTile(
                      dense: true,
                      onTap: () {
                        Get.back();
                        showSetAudioQa();
                      },
                      leading: const Icon(Icons.album_outlined, size: 20),
                      title: Text(uiTx('选择音质'), style: titleStyle),
                      subtitle: Text(
                        uiTxP('当前音质 {0}', [uiTx(videoDetailCtr.currentAudioQa.value!.desc)]),
                        style: subTitleStyle,
                      ),
                    ),
                  ListTile(
                    dense: true,
                    onTap: () {
                      Get.back();
                      showSetDecodeFormats();
                    },
                    leading: const Icon(Icons.av_timer_outlined, size: 20),
                    title: Text(uiTx('解码格式'), style: titleStyle),
                    subtitle: Text(
                      uiTxP(
                        '当前解码格式 {0}',
                        [videoDetailCtr.currentDecodeFormats.description],
                      ),
                      style: subTitleStyle,
                    ),
                  ),
                ],
                PopupListTile(
                  dense: true,
                  leading: const Icon(Icons.repeat, size: 20),
                  title: Text(uiTx('播放顺序'), style: titleStyle),
                  titleStyle: theme.textTheme.bodyLarge,
                  value: () {
                    final value = plPlayerController.playRepeat;
                    return (value, value.label);
                  },
                  itemBuilder: (_) => enumItemBuilder(PlayRepeat.values),
                  onSelected: (value, setState) {
                    plPlayerController.setPlayRepeat(value);
                    setState();
                  },
                  descPosType: .subtitle,
                  descStyle: subTitleStyle,
                ),
                ListTile(
                  dense: true,
                  onTap: () {
                    Get.back();
                    showDanmakuPool();
                  },
                  leading: const Icon(CustomIcons.dm_on, size: 20),
                  title: Text(uiTx('弹幕列表'), style: titleStyle),
                ),
                ListTile(
                  dense: true,
                  onTap: () {
                    Get.back();
                    showSetDanmaku();
                  },
                  leading: const Icon(CustomIcons.dm_settings, size: 20),
                  title: Text(uiTx('弹幕设置'), style: titleStyle),
                ),
                ListTile(
                  dense: true,
                  onTap: () {
                    Get.back();
                    showSetSubtitle();
                  },
                  leading: const Icon(Icons.subtitles_outlined, size: 20),
                  title: Text(uiTx('字幕设置'), style: titleStyle),
                ),
                ListTile(
                  dense: true,
                  onTap: () async {
                    Get.back();
                    try {
                      final result = await FilePicker.pickFile(
                        type: .custom,
                        allowedExtensions: const [
                          'json',
                          'vtt',
                          'srt',
                          'ass',
                          'bcc',
                        ],
                      );
                      if (result != null) {
                        final file = result.xFile;
                        final path = file.path;
                        final name = file.name;
                        final length = videoDetailCtr.subtitles.length;
                        if (name.endsWith('.json') || name.endsWith('.bcc')) {
                          final file = File(path);
                          final stream = file.openRead().transform(
                            utf8.decoder,
                          );
                          final buffer = StringBuffer();
                          await for (final chunk in stream) {
                            if (!mounted) return;
                            buffer.write(chunk);
                          }
                          if (!mounted) return;
                          String sub = buffer.toString();
                          sub = await compute<List, String>(
                            SubtitleUtils.json2Vtt,
                            jsonDecode(sub)['body'],
                          );
                          if (!mounted) return;
                          // 全部条目都被时间轴清洗掉时 json2Vtt 返回空串。
                          // 以前照样挂一条「空字幕」，用户看到的是加载成功但一个字都没有。
                          if (sub.trim().isEmpty) {
                            SmartDialog.showToast(
                              uiTx('字幕文件里没有可用的字幕条目'),
                            );
                            return;
                          }
                          videoDetailCtr.vttSubtitles[length] = (
                            isData: true,
                            id: sub,
                          );
                        } else {
                          videoDetailCtr.vttSubtitles[length] = (
                            isData: false,
                            id: path,
                          );
                        }
                        videoDetailCtr.subtitles.add(
                          Subtitle(
                            lan: '',
                            lanDoc: name.split('.').firstOrNull ?? name,
                          ),
                        );
                        await videoDetailCtr.setSubtitle(
                          length + 1,
                          manual: true,
                        );
                      }
                    } catch (e) {
                      SmartDialog.showToast(uiTxP('加载失败: {0}', [e]));
                    }
                  },
                  leading: const Icon(Icons.file_open_outlined, size: 20),
                  title: Text(uiTx('加载字幕'), style: titleStyle),
                ),
                if (!videoDetailCtr.isFileSource &&
                    videoDetailCtr.subtitles.isNotEmpty)
                  ListTile(
                    dense: true,
                    onTap: () {
                      Get.back();
                      onExportSubtitle();
                    },
                    leading: const Icon(Icons.download_outlined, size: 20),
                    title: Text(uiTx('保存字幕'), style: titleStyle),
                  ),
                if (plPlayerController.videoPlayerController != null &&
                    !plPlayerController.onlyPlayAudio.value)
                  ListTile(
                    dense: true,
                    title: Text(uiTx('视频参数'), style: titleStyle),
                    leading: const Icon(Icons.tune, size: 20),
                    onTap: () {
                      Get.back();
                      showVideoPictureParameters();
                    },
                  ),
                if (plPlayerController.videoPlayerController case final player?)
                  ListTile(
                    dense: true,
                    title: Text(uiTx('播放信息'), style: titleStyle),
                    leading: const Icon(Icons.info_outline, size: 20),
                    onTap: () => showPlayerInfo(context, player: player),
                  ),
                ListTile(
                  dense: true,
                  onTap: () {
                    if (!Accounts.main.isLogin) {
                      SmartDialog.showToast(uiTx('账号未登录'));
                      return;
                    }
                    Get.back();
                    PageUtils.reportVideo(videoDetailCtr.aid);
                  },
                  leading: const Icon(Icons.error_outline, size: 20),
                  title: Text(uiTx('举报'), style: titleStyle),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static void showPlayerInfo(
    BuildContext context, {
    required NativePlayer player,
  }) {
    // 诊断面板本体拆到 player_info_dialog.dart：它需要自己的 State 承载
    // 1s 刷新定时器，并要在关闭时 cancel。三个调用方（视频页 / 听视频 / 直播）
    // 共用这一个入口，签名不变。
    showExpressiveDialog(
      context: context,
      builder: (_) => PlayerInfoDialog(player: player),
    );
  }

  /// 选择画质
  void showSetVideoQa() {
    if (videoInfo.dash == null) {
      SmartDialog.showToast(uiTx('当前视频不支持选择画质'));
      return;
    }
    final VideoQuality? currentVideoQa = videoDetailCtr.currentVideoQa.value;
    if (currentVideoQa == null) return;

    final List<FormatItem> videoFormat = videoInfo.supportFormats!;
    final availableQa = videoInfo.dash!.video!.availableVideoQualities;

    showBottomSheet(
      (context, setState) {
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Material(
            clipBehavior: Clip.hardEdge,
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 45,
                    child: GestureDetector(
                      onTap: () => SmartDialog.showToast(
                        uiTx('标灰画质需要bilibili会员（已是会员？请关闭无痕模式）；4k和杜比视界播放效果可能不佳'),
                      ),
                      child: Row(
                        spacing: 8,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(uiTx('选择画质'), style: titleStyle),
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: theme.colorScheme.outline,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverList.builder(
                  itemCount: videoFormat.length,
                  itemBuilder: (context, index) {
                    final item = videoFormat[index];
                    final isCurr = currentVideoQa.code == item.quality;
                    return ListTile(
                      dense: true,
                      onTap: () {
                        if (isCurr) {
                          return;
                        }
                        Get.back();
                        final int quality = item.quality!;
                        final newQa = VideoQuality.fromCode(quality);
                        videoDetailCtr
                          ..plPlayerController.cacheVideoQa = newQa.code
                          ..currentVideoQa.value = newQa
                          ..updatePlayer();

                        SmartDialog.showToast(uiTxP('画质已变为：{0}', [uiTx(newQa.desc)]));

                        // update
                        videoDetailCtr.persistVideoQa(quality);
                      },
                      // 可能包含会员解锁画质
                      enabled: availableQa.contains(item.quality),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                      title: Text(item.newDesc!),
                      trailing: isCurr
                          ? Icon(
                              Icons.done,
                              color: theme.colorScheme.primary,
                            )
                          : Text(
                              item.format!,
                              style: subTitleStyle,
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 选择音质
  void showSetAudioQa() {
    final AudioQuality currentAudioQa = videoDetailCtr.currentAudioQa.value!;
    final List<AudioItem> audio = videoInfo.dash!.audio!;
    showBottomSheet(
      (context, setState) {
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Material(
            clipBehavior: Clip.hardEdge,
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 45,
                    child: Center(
                      child: Text(uiTx('选择音质'), style: titleStyle),
                    ),
                  ),
                ),
                SliverList.builder(
                  itemCount: audio.length,
                  itemBuilder: (context, index) {
                    final item = audio[index];
                    final isCurr = currentAudioQa.code == item.id;
                    return ListTile(
                      dense: true,
                      onTap: () async {
                        if (isCurr) {
                          return;
                        }
                        Get.back();
                        final int quality = item.id;
                        final newQa = AudioQuality.fromCode(quality);
                        videoDetailCtr
                          ..plPlayerController.cacheAudioQa = newQa.code
                          ..currentAudioQa.value = newQa
                          ..updatePlayer();

                        SmartDialog.showToast(uiTxP('音质已变为：{0}', [uiTx(newQa.desc)]));

                        // update
                        if (!plPlayerController.tempPlayerConf) {
                          setting.put(
                            await ConnectivityUtils.isWiFi
                                ? SettingBoxKey.defaultAudioQa
                                : SettingBoxKey.defaultAudioQaCellular,
                            quality,
                          );
                        }
                      },
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                      title: Text(item.quality),
                      subtitle: item.codecs == null
                          ? null
                          : Text(
                              item.codecs!,
                              style: subTitleStyle,
                            ),
                      trailing: isCurr
                          ? Icon(
                              Icons.done,
                              color: theme.colorScheme.primary,
                            )
                          : null,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 选择解码格式
  void showSetDecodeFormats() {
    final firstCode = videoDetailCtr.firstVideo.quality.code;
    // 当前视频可用的解码格式
    final videoFormat = videoInfo.supportFormats!;

    final list = videoFormat.firstWhere((e) => e.quality == firstCode).codecs;
    if (list == null) {
      SmartDialog.showToast(uiTx('当前视频不支持选择解码格式'));
      return;
    }

    // 当前选中的解码格式
    final curCodecs = videoDetailCtr.currentDecodeFormats.codes;
    showBottomSheet(
      (context, setState) {
        final colorScheme = ColorScheme.of(context);
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Material(
            clipBehavior: Clip.hardEdge,
            color: colorScheme.surface,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            child: Column(
              children: [
                SizedBox(
                  height: 45,
                  child: Center(
                    child: Text(uiTx('选择解码格式'), style: titleStyle),
                  ),
                ),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverList.builder(
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final item = list[index];
                          final format = VideoDecodeFormatType.fromString(item);
                          final isCurr = curCodecs.any(item.startsWith);
                          return ListTile(
                            dense: true,
                            onTap: () {
                              if (isCurr) return;
                              Get.back();
                              videoDetailCtr
                                ..currentDecodeFormats = format
                                ..updatePlayer();
                              SmartDialog.showToast(
                                uiTxP('解码已变为：{0}', [format.name]),
                              );
                            },
                            contentPadding: const .symmetric(horizontal: 20),
                            title: Text(uiTx(format.description)),
                            subtitle: Text(item, style: subTitleStyle),
                            trailing: isCurr
                                ? Icon(Icons.done, color: colorScheme.primary)
                                : null,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<Uint8List?> _loadSubtitleJsonBytes(Subtitle item) async {
    // 只下发 subtitle_url_v2 的轨也要能导出：走统一的候选地址解析。
    final body = await VideoHttp.fetchSubtitleBodyFor(item);
    if (body == null || body.isEmpty) return null;
    return Uint8List.fromList(
      utf8.encode(jsonEncode({'body': body})),
    );
  }

  Future<Uint8List?> _loadSubtitleVttBytes(int index, Subtitle item) async {
    var subtitle = videoDetailCtr.vttSubtitles[index];
    if (subtitle == null) {
      final res = await VideoHttp.getSubtitlesFor(item);
      if (res == null) return null;
      subtitle = (isData: true, id: res);
      videoDetailCtr.vttSubtitles[index] = subtitle;
    }
    if (subtitle.isData) {
      return Uint8List.fromList(utf8.encode(subtitle.id));
    }
    return File(subtitle.id).readAsBytes();
  }

  void onExportSubtitle() {
    showExpressiveDialog(
      context: context,
      builder: (context) {
        SubtitleFormat format = .vtt;
        final subtitles = videoDetailCtr.subtitles;
        final secondary = ColorScheme.of(context).secondary;
        return SimpleDialog(
          clipBehavior: .hardEdge,
          contentPadding: const .only(bottom: 12),
          titlePadding: const .fromLTRB(20, 20, 20, 12),
          title: Row(
            children: [
              Expanded(child: Text(uiTx('保存字幕'))),
              Text(uiTx('格式: '), style: const TextStyle(fontSize: 14)),
              Builder(
                builder: (context) => PopupMenuButton<SubtitleFormat>(
                  tooltip: '',
                  initialValue: format,
                  onSelected: (value) {
                    format = value;
                    (context as Element).markNeedsBuild();
                  },
                  itemBuilder: (_) => SubtitleFormat.values
                      .map(
                        (e) => PopupMenuItem(
                          value: e,
                          height: 35,
                          child: Text(uiTx(e.label)),
                        ),
                      )
                      .toList(),
                  child: Padding(
                    padding: const .symmetric(horizontal: 2, vertical: 5),
                    child: Text.rich(
                      style: .new(fontSize: 14, color: secondary),
                      TextSpan(
                        children: [
                          TextSpan(text: format.label),
                          WidgetSpan(
                            alignment: .middle,
                            child: Icon(
                              size: 14,
                              MdiIcons.unfoldMoreHorizontal,
                              color: secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          children: List.generate(subtitles.length, (i) {
            final item = subtitles[i];
            return DialogOption(
              onPressed: () async {
                Get.back();
                try {
                  Uint8List? bytes;
                  switch (format) {
                    case .vtt:
                      bytes = await _loadSubtitleVttBytes(i, item);
                    case .srt:
                      final subtitle = await VideoHttp.getSubtitlesFor(
                        item,
                        format: .srt,
                      );
                      if (subtitle == null) return;
                      bytes = Uint8List.fromList(utf8.encode(subtitle));
                    case .json:
                      bytes = await _loadSubtitleJsonBytes(item);
                  }
                  if (bytes == null) return;
                  final videoDetail = introController.videoDetail.value;
                  final name =
                      '${videoDetail.title}-${videoDetail.owner?.name}(${videoDetail.owner?.mid})-${videoDetailCtr.bvid}-${videoDetailCtr.cid.value}-${item.lanDoc}.${format.name}'
                          .replaceAll(
                            Platform.isWindows ? RegExp(r'[<>:/\\|?*"]') : '/',
                            '_',
                          );
                  // Reserved characters may not be used in file names. See: https://docs.microsoft.com/en-us/windows/win32/fileio/naming-a-file#naming-conventions
                  StorageUtils.saveBytes2File(
                    name: name,
                    bytes: bytes,
                    allowedExtensions: [format.name],
                  );
                } catch (e, s) {
                  Utils.reportError(e, s);
                  SmartDialog.showToast(e.toString());
                }
              },
              child: Text(item.lanDoc ?? item.lan),
            );
          }),
        );
      },
    );
  }

  double get subtitleFontScale => plPlayerController.subtitleFontScale;
  double get subtitleFontScaleFS => plPlayerController.subtitleFontScaleFS;
  int get subtitlePaddingH => plPlayerController.subtitlePaddingH;
  int get subtitlePaddingB => plPlayerController.subtitlePaddingB;
  double get subtitleBgOpacity => plPlayerController.subtitleBgOpacity;
  double get subtitleStrokeWidth => plPlayerController.subtitleStrokeWidth;
  int get subtitleFontWeight => plPlayerController.subtitleFontWeight;

  /// 字幕设置
  void showSetSubtitle() {
    // 0 = 主字幕, 1 = 副字幕。字号/字重/描边/背景独立,位置边距共用(仅主字幕页显示)
    int segment = 0;
    showBottomSheet(
      padding: () => isFullScreen ? const .only(bottom: 70) : .zero,
      (context, setState) {
        final theme = Theme.of(context);

        const EdgeInsets sliderPadding = .symmetric(vertical: 16);

        final sliderTheme = SliderThemeData(
          trackHeight: 10,
          padding: const .symmetric(horizontal: 6),
          trackShape: const MSliderTrackShape(),
          thumbColor: theme.colorScheme.primary,
          activeTrackColor: theme.colorScheme.primary,
          inactiveTrackColor: theme.colorScheme.onInverseSurface,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
        );

        final isPrimary = segment == 0;

        void update(VoidCallback apply) {
          apply();
          plPlayerController.updateSubtitleStyle();
          setState(() {});
        }

        final fontScale = isPrimary
            ? subtitleFontScale
            : plPlayerController.subtitleSecondaryFontScale;
        final fontScaleFS = isPrimary
            ? subtitleFontScaleFS
            : plPlayerController.subtitleSecondaryFontScaleFS;
        final fontWeight = isPrimary
            ? subtitleFontWeight
            : plPlayerController.subtitleSecondaryFontWeight;
        final strokeWidth = isPrimary
            ? subtitleStrokeWidth
            : plPlayerController.subtitleSecondaryStrokeWidth;
        final bgOpacity = isPrimary
            ? subtitleBgOpacity
            : plPlayerController.subtitleSecondaryBgOpacity;

        void updateFontScale(double val) => update(() {
          val = val.toPrecision(2);
          if (isPrimary) {
            plPlayerController.subtitleFontScale = val;
          } else {
            plPlayerController.subtitleSecondaryFontScale = val;
          }
        });

        void updateFontScaleFS(double val) => update(() {
          val = val.toPrecision(2);
          if (isPrimary) {
            plPlayerController.subtitleFontScaleFS = val;
          } else {
            plPlayerController.subtitleSecondaryFontScaleFS = val;
          }
        });

        void updateFontWeight(double val) => update(() {
          if (isPrimary) {
            plPlayerController.subtitleFontWeight = val.toInt();
          } else {
            plPlayerController.subtitleSecondaryFontWeight = val.toInt();
          }
        });

        void updateStrokeWidth(double val) => update(() {
          if (isPrimary) {
            plPlayerController.subtitleStrokeWidth = val;
          } else {
            plPlayerController.subtitleSecondaryStrokeWidth = val;
          }
        });

        void updateOpacity(double val) => update(() {
          if (isPrimary) {
            plPlayerController.subtitleBgOpacity = val.toPrecision(2);
          } else {
            plPlayerController.subtitleSecondaryBgOpacity = val.toPrecision(2);
          }
        });

        void updateBottomPadding(double val) => update(() {
          plPlayerController.subtitlePaddingB = val.round();
        });

        void updateHorizontalPadding(double val) => update(() {
          plPlayerController.subtitlePaddingH = val.round();
        });

        void updateSecondarySpacing(double val) => update(() {
          plPlayerController.subtitleSecondarySpacing = val;
        });

        List<Widget> sliderRow({
          required String title,
          required Widget reset,
          required double min,
          required double max,
          int? divisions,
          required double value,
          String? label,
          required ValueChanged<double> onChanged,
        }) => [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(uiTx(title)),
              reset,
            ],
          ),
          Padding(
            padding: sliderPadding,
            child: SliderTheme(
              data: sliderTheme,
              child: Slider(
                min: min,
                max: max,
                value: value,
                divisions: divisions,
                label: label,
                onChanged: onChanged,
              ),
            ),
          ),
        ];

        return Padding(
          padding: const EdgeInsets.all(12),
          child: Material(
            clipBehavior: Clip.hardEdge,
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  SizedBox(
                    height: 45,
                    child: Center(child: Text(uiTx('字幕设置'), style: titleStyle)),
                  ),
                  Center(
                    child: SegmentedButton<int>(
                      showSelectedIcon: false,
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                      ),
                      segments: [
                        ButtonSegment(
                          value: 0,
                          label: Text(
                            uiTx('主字幕'),
                            maxLines: Pref.videoTitleFull ? 2 : 1,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ButtonSegment(
                          value: 1,
                          label: Text(
                            uiTx('副字幕'),
                            maxLines: Pref.videoTitleFull ? 2 : 1,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      selected: {segment},
                      onSelectionChanged: (val) =>
                          setState(() => segment = val.first),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...sliderRow(
                    title: uiTxP('字体大小 {0}%', [
                      (fontScale * 100).toStringAsFixed(1),
                    ]),
                    reset: isPrimary
                        ? resetBtn(theme, '100.0%', () => updateFontScale(1.0))
                        : resetBtn(theme, '80.0%', () => updateFontScale(0.8)),
                    min: 0.5,
                    max: 2.5,
                    divisions: 200,
                    value: fontScale,
                    label: '${(fontScale * 100).toStringAsFixed(1)}%',
                    onChanged: updateFontScale,
                  ),
                  ...sliderRow(
                    title: uiTxP('全屏字体大小 {0}%', [
                      (fontScaleFS * 100).toStringAsFixed(1),
                    ]),
                    reset: isPrimary
                        ? resetBtn(
                            theme,
                            '150.0%',
                            () => updateFontScaleFS(1.5),
                          )
                        : resetBtn(
                            theme,
                            '120.0%',
                            () => updateFontScaleFS(1.2),
                          ),
                    min: 0.5,
                    max: 2.5,
                    divisions: 200,
                    value: fontScaleFS,
                    label: '${(fontScaleFS * 100).toStringAsFixed(1)}%',
                    onChanged: updateFontScaleFS,
                  ),
                  ...sliderRow(
                    title: uiTxP('字体粗细 {0}（可能无法精确调节）', [fontWeight + 1]),
                    reset: resetBtn(theme, 6, () => updateFontWeight(5)),
                    min: 0,
                    max: 8,
                    divisions: 8,
                    value: fontWeight.toDouble(),
                    label: '${fontWeight + 1}',
                    onChanged: updateFontWeight,
                  ),
                  ...sliderRow(
                    title: uiTxP('描边粗细 {0}', [strokeWidth]),
                    reset: resetBtn(theme, 2.0, () => updateStrokeWidth(2.0)),
                    min: 0,
                    max: 5,
                    divisions: 10,
                    value: strokeWidth,
                    label: '$strokeWidth',
                    onChanged: updateStrokeWidth,
                  ),
                  if (isPrimary) ...[
                    ...sliderRow(
                      title: uiTxP('左右边距 {0}', [subtitlePaddingH]),
                      reset: resetBtn(
                        theme,
                        24,
                        () => updateHorizontalPadding(24),
                      ),
                      min: 0,
                      max: 100,
                      divisions: 100,
                      value: subtitlePaddingH.toDouble(),
                      label: '$subtitlePaddingH',
                      onChanged: updateHorizontalPadding,
                    ),
                    ...sliderRow(
                      title: uiTxP('底部边距 {0}', [subtitlePaddingB]),
                      reset: resetBtn(theme, 24, () => updateBottomPadding(24)),
                      min: 0,
                      max: 200,
                      divisions: 200,
                      value: subtitlePaddingB.toDouble(),
                      label: '$subtitlePaddingB',
                      onChanged: updateBottomPadding,
                    ),
                  ] else
                    ...sliderRow(
                      title: uiTxP('与主字幕间距 {0}', [
                        plPlayerController.subtitleSecondarySpacing
                            .toStringAsFixed(1),
                      ]),
                      reset: resetBtn(
                        theme,
                        4.0,
                        () => updateSecondarySpacing(4.0),
                      ),
                      min: 0,
                      max: 40,
                      divisions: 40,
                      value: plPlayerController.subtitleSecondarySpacing,
                      label: plPlayerController.subtitleSecondarySpacing
                          .toStringAsFixed(1),
                      onChanged: updateSecondarySpacing,
                    ),
                  ...sliderRow(
                    title: uiTxP('背景不透明度 {0}%', [
                      (bgOpacity * 100).toStringAsFixed(1),
                    ]),
                    reset: resetBtn(theme, '67%', () => updateOpacity(0.67)),
                    min: 0,
                    max: 1,
                    divisions: 100,
                    value: bgOpacity,
                    onChanged: updateOpacity,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    )?.whenComplete(plPlayerController.putSubtitleSettings);
  }

  void showDanmakuPool() {
    final ctr = plPlayerController.danmakuController;
    if (ctr == null) return;
    showBottomSheet((context, setState) {
      final theme = Theme.of(context);
      return Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        child: Column(
          children: [
            Container(
              height: 45,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.1),
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(uiTx('弹幕列表')),
                  iconButton(
                    onPressed: () => setState(() {}),
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Material(
                type: .transparency,
                clipBehavior: .hardEdge,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(12),
                ),
                child: CustomScrollView(
                  slivers: [
                    ?_buildDanmakuList(ctr.staticDanmaku.nonNulls.toList()),
                    ?_buildDanmakuList(
                      ctr.scrollDanmaku.expand((e) => e).toList(),
                    ),
                    ?_buildDanmakuList(ctr.specialDanmaku.toList()),
                    const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget? _buildDanmakuList(List<DanmakuItem<DanmakuExtra>> list) {
    if (list.isEmpty) return null;

    return SliverList.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        final extra = item.content.extra! as VideoDanmaku;
        return ListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          // 复制口径与展示一致（3.10.32）：列表展示走 uiTx，复制也取同一译文。
          onLongPress: () => Utils.copyText(uiTx(item.content.text)),
          title: Text(
            uiTx(item.content.text),
            style: const TextStyle(fontSize: 14),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Builder(
                builder: (context) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    iconButton(
                      onPressed: () async {
                        if (await HeaderControl.likeDanmaku(
                              extra,
                              plPlayerController.cid!,
                            ) &&
                            context.mounted) {
                          (context as Element).markNeedsBuild();
                        }
                      },
                      icon: extra.isLike
                          ? const Icon(CustomIcons.player_dm_tip_like_solid)
                          : const Icon(CustomIcons.player_dm_tip_like),
                    ),
                    if (extra.like > 0)
                      Positioned(
                        left: 24.5,
                        top: 1.5,
                        child: Text(
                          extra.like.toString(),
                          style: const TextStyle(
                            fontSize: 10.5,
                            letterSpacing: 0,
                            // fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (item.content.selfSend)
                iconButton(
                  onPressed: () => HeaderControl.deleteDanmaku(
                    extra.id,
                    plPlayerController.cid!,
                  ).then((_) => item.expired = true),
                  icon: const Icon(CustomIcons.player_dm_tip_recall),
                )
              else
                iconButton(
                  onPressed: () => HeaderControl.reportDanmaku(
                    context,
                    extra: extra,
                    ctr: plPlayerController,
                  ),
                  icon: const Icon(CustomIcons.player_dm_tip_back),
                ),
            ],
          ),
        );
      },
    );
  }

  late final isFileSource = videoDetailCtr.isFileSource;

  @override
  Widget build(BuildContext context) {
    final isFullScreen = this.isFullScreen;
    final isFSOrPip = isFullScreen || plPlayerController.isDesktopPip;
    final layout = plPlayerController.usesFullscreenLayout
        ? plPlayerController.fullscreenLayout.value
        : null;
    final showFSActionItem = !isFileSource &&
        isFSOrPip &&
        (layout != null || plPlayerController.showFSActionItem);
    final showOnline = !isFileSource &&
        (layout?.shows(PlayerLayoutControl.online) ??
            introController.isShowOnlineTotal);
    final showDmCount =
        !isFileSource && (layout?.shows(PlayerLayoutControl.dmCount) ?? false);
    showCurrTimeIfNeeded(isFullScreen);
    Widget title;
    if (introController.videoDetail.value.title != null &&
        (isFullScreen ||
            ((!horizontalScreen || plPlayerController.isDesktopPip) &&
                !isPortrait))) {
      title = Expanded(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              key: titleKey,
              padding: isPortrait
                  ? EdgeInsets.zero
                  : const EdgeInsets.only(right: 10),
              child: Obx(
                () {
                  final videoDetail = introController.videoDetail.value;
                  final String title;
                  if (isFileSource || videoDetail.videos == 1) {
                    title = videoDetail.title!;
                  } else {
                    title =
                        videoDetail.pages
                            ?.firstWhereOrNull(
                              (e) => e.cid == videoDetailCtr.cid.value,
                            )
                            ?.part ??
                        videoDetail.title!;
                  }
                  return MarqueeText(
                    title,
                    spacing: 30,
                    velocity: 30,
                    strutStyle: const StrutStyle(fontSize: 16, leading: 0),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    provider: effectiveProvider,
                  );
                },
              ),
            ),
            if (showOnline || showDmCount)
              Positioned(
                left: 0,
                bottom: 0,
                child: FractionalTranslation(
                  translation: const Offset(0, 1),
                  child: Obx(() {
                    final parts = <String>[
                      if (showOnline)
                        uiTxP('{0}人正在看', [introController.total.value]),
                      if (showDmCount && videoDetailCtr.dmCount.value != null)
                        uiTxP('{0}条弹幕', [videoDetailCtr.dmCount.value]),
                    ];
                    return Text(
                      parts.join('  '),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    );
                  }),
                ),
              ),
          ],
        ),
      );
    } else {
      title = const Spacer();
    }

    const btnWidth = 42.0;
    const btnHeight = 34.0;
    const btnStyle = ButtonStyle(padding: WidgetStatePropertyAll(.zero));

    final actionWidgets = <PlayerLayoutControl, Widget>{
      PlayerLayoutControl.like: SizedBox(
        width: btnWidth,
        height: btnHeight,
        child: Obx(
          () => ActionItem(
            expand: false,
            icon: const Icon(
              FontAwesomeIcons.thumbsUp,
              color: Colors.white,
            ),
            selectIcon: const Icon(FontAwesomeIcons.solidThumbsUp),
            selectStatus: introController.hasLike.value,
            semanticsLabel: uiTx('点赞'),
            animation: introController.tripleAnimation,
            onStartTriple: () {
              plPlayerController.tripling = true;
              introController.onStartTriple();
            },
            onCancelTriple: ([bool isTapUp = false]) {
              plPlayerController
                ..tripling = false
                ..hideTaskControls();
              introController.onCancelTriple(isTapUp);
            },
          ),
        ),
      ),
      PlayerLayoutControl.coin: SizedBox(
        width: btnWidth,
        height: btnHeight,
        child: Obx(
          () => ActionItem(
            expand: false,
            animation: introController.tripleAnimation,
            icon: const Icon(FontAwesomeIcons.b, color: Colors.white),
            selectIcon: const Icon(FontAwesomeIcons.b),
            onTap: introController.actionCoinVideo,
            selectStatus: introController.hasCoin,
            semanticsLabel: uiTx('投币'),
          ),
        ),
      ),
      PlayerLayoutControl.favorite: SizedBox(
        width: btnWidth,
        height: btnHeight,
        child: Obx(
          () => ActionItem(
            expand: false,
            animation: introController.tripleAnimation,
            icon: const Icon(FontAwesomeIcons.star, color: Colors.white),
            selectIcon: const Icon(FontAwesomeIcons.solidStar),
            onTap: () => introController.showFavBottomSheet(context),
            onLongPress: () => introController.showFavBottomSheet(
              context,
              isLongPress: true,
            ),
            selectStatus: introController.hasFav.value,
            semanticsLabel: uiTx('收藏'),
          ),
        ),
      ),
      PlayerLayoutControl.download: SizedBox(
        width: btnWidth,
        height: btnHeight,
        child: ActionItem(
          expand: false,
          icon: const Icon(CustomIcons.download, color: Colors.white),
          onTap: () => videoDetailCtr.onDownload(context),
          semanticsLabel: uiTx('缓存'),
        ),
      ),
      PlayerLayoutControl.share: SizedBox(
        width: btnWidth,
        height: btnHeight,
        child: ActionItem(
          expand: false,
          icon: const Icon(
            FontAwesomeIcons.shareFromSquare,
            color: Colors.white,
          ),
          onTap: () => introController.actionShareVideo(context),
          semanticsLabel: uiTx('分享'),
        ),
      ),
    };

    final headerWidgets = <PlayerLayoutControl, Widget>{
      if (PlatformUtils.isDesktop && !plPlayerController.isDesktopPip)
        PlayerLayoutControl.pin: Obx(() {
          final isAlwaysOnTop = plPlayerController.isAlwaysOnTop.value;
          return SizedBox(
            width: btnWidth,
            height: btnHeight,
            child: IconButton(
              style: btnStyle,
              tooltip: uiTxP('{0}置顶', [isAlwaysOnTop ? uiTx('取消') : '']),
              onPressed: () =>
                  plPlayerController.setAlwaysOnTop(!isAlwaysOnTop),
              icon: isAlwaysOnTop
                  ? const Icon(
                      size: 19,
                      Icons.push_pin,
                      color: Colors.white,
                    )
                  : const Icon(
                      size: 19,
                      Icons.push_pin_outlined,
                      color: Colors.white,
                    ),
            ),
          );
        }),
      if (!isFileSource &&
          (kDebugMode || plPlayerController.enableSponsorBlock))
        PlayerLayoutControl.sponsorSubmit: SizedBox(
          width: btnWidth,
          height: btnHeight,
          child: IconButton(
            tooltip: uiTx('提交片段'),
            style: btnStyle,
            onPressed: () => videoDetailCtr.onBlock(context),
            icon: const Icon(
              CustomIcons.shield_play_arrow,
              size: 20,
              color: Colors.white,
            ),
          ),
        ),
      if (plPlayerController.enableBlock)
        PlayerLayoutControl.sponsorInfo: Obx(
          () => videoDetailCtr.segmentProgressList.isNotEmpty
              ? SizedBox(
                  width: btnWidth,
                  height: btnHeight,
                  child: IconButton(
                    tooltip: uiTx('片段信息'),
                    style: btnStyle,
                    onPressed: videoDetailCtr.showSBDetail,
                    icon: const Icon(
                      MdiIcons.advertisements,
                      size: 19,
                      color: Colors.white,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      if (Platform.isAndroid ||
          (PlatformUtils.isDesktop && !isFullScreen))
        PlayerLayoutControl.pip: SizedBox(
          width: btnWidth,
          height: btnHeight,
          child: IconButton(
            tooltip: uiTx('画中画'),
            style: btnStyle,
            onPressed: () {
              if (PlatformUtils.isDesktop) {
                plPlayerController.toggleDesktopPip();
                return;
              }
              if (AndroidHelper.isPipAvailable) {
                plPlayerController.enterPip();
              }
            },
            icon: const Icon(
              Icons.picture_in_picture_outlined,
              size: 19,
              color: Colors.white,
            ),
          ),
        ),
    };

    Iterable<Widget> headerControls(
      Iterable<PlayerLayoutControl> items,
    ) sync* {
      for (final item in items) {
        if (layout!.shows(item)) {
          if (headerWidgets[item] case final child?) yield child;
        }
      }
    }

    return Column(
      mainAxisSize: .min,
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            SizedBox(
              width: btnWidth,
              height: btnHeight,
              child: IconButton(
                tooltip: uiTx('返回'),
                style: btnStyle,
                icon: const Icon(
                  FontAwesomeIcons.arrowLeft,
                  size: 15,
                  color: Colors.white,
                ),
                onPressed: () =>
                    plPlayerController.onPopInvokedWithResult(false, null),
              ),
            ),
            if (!plPlayerController.isDesktopPip &&
                (!isFullScreen || !isPortrait))
              SizedBox(
                width: btnWidth,
                height: btnHeight,
                child: IconButton(
                  tooltip: uiTx('返回主页'),
                  style: btnStyle,
                  icon: const Icon(
                    FontAwesomeIcons.house,
                    size: 15,
                    color: Colors.white,
                  ),
                  onPressed: plPlayerController.onCloseAll,
                ),
              ),
            title,
            // show current datetime
            ...?timeBatteryWidgets(
              showClock: layout?.shows(PlayerLayoutControl.clock) ?? true,
              showBattery: layout?.shows(PlayerLayoutControl.battery) ?? true,
            ),
            if (layout != null)
              ...headerControls(
                layout.items(PlayerLayoutRegion.header).take(3),
              ),
            if (layout == null &&
                PlatformUtils.isDesktop &&
                !plPlayerController.isDesktopPip)
              Obx(() {
                final isAlwaysOnTop = plPlayerController.isAlwaysOnTop.value;
                return SizedBox(
                  width: btnWidth,
                  height: btnHeight,
                  child: IconButton(
                    style: btnStyle,
                    tooltip: uiTxP('{0}置顶', [isAlwaysOnTop ? uiTx('取消') : '']),
                    onPressed: () =>
                        plPlayerController.setAlwaysOnTop(!isAlwaysOnTop),
                    icon: isAlwaysOnTop
                        ? const Icon(
                            size: 19,
                            Icons.push_pin,
                            color: Colors.white,
                          )
                        : const Icon(
                            size: 19,
                            Icons.push_pin_outlined,
                            color: Colors.white,
                          ),
                  ),
                );
              }),
            if (isFileSource && !plPlayerController.isDesktopPip)
              SizedBox(
                width: btnWidth,
                height: btnHeight,
                child: IconButton(
                  tooltip: uiTx('听视频'),
                  style: btnStyle,
                  onPressed: videoDetailCtr.toAudioPage,
                  icon: const Icon(
                    Icons.headphones_outlined,
                    size: 19,
                    color: Colors.white,
                  ),
                ),
              ),
            if (!isFileSource) ...[
              if (!isFSOrPip) ...[
                if (videoDetailCtr.isUgc)
                  SizedBox(
                    width: btnWidth,
                    height: btnHeight,
                    child: IconButton(
                      tooltip: uiTx('听音频'),
                      style: btnStyle,
                      onPressed: videoDetailCtr.toAudioPage,
                      icon: const Icon(
                        Icons.headphones_outlined,
                        size: 19,
                        color: Colors.white,
                      ),
                    ),
                  ),
                SizedBox(
                  width: btnWidth,
                  height: btnHeight,
                  child: IconButton(
                    tooltip: uiTx('投屏'),
                    style: btnStyle,
                    onPressed: videoDetailCtr.onCast,
                    icon: const Icon(
                      Icons.cast,
                      size: 19,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
              if (layout == null &&
                  (kDebugMode || plPlayerController.enableSponsorBlock))
                SizedBox(
                  width: btnWidth,
                  height: btnHeight,
                  child: IconButton(
                    tooltip: uiTx('提交片段'),
                    style: btnStyle,
                    onPressed: () => videoDetailCtr.onBlock(context),
                    icon: const Icon(
                      CustomIcons.shield_play_arrow,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
            if (layout == null)
              Obx(
                () => videoDetailCtr.segmentProgressList.isNotEmpty
                  ? SizedBox(
                      width: btnWidth,
                      height: btnHeight,
                      child: IconButton(
                        tooltip: uiTx('片段信息'),
                        style: btnStyle,
                        onPressed: videoDetailCtr.showSBDetail,
                        icon: const Icon(
                          MdiIcons.advertisements,
                          size: 19,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            if (!isPortrait || isFullScreen || PlatformUtils.isDesktop) ...[
              SizedBox(
                width: btnWidth,
                height: btnHeight,
                child: IconButton(
                  tooltip: uiTx('发弹幕'),
                  style: btnStyle,
                  onPressed: videoDetailCtr.showShootDanmakuSheet,
                  icon: const Icon(
                    Icons.comment_outlined,
                    size: 19,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(
                width: btnWidth,
                height: btnHeight,
                child: Obx(
                  () {
                    final enableShowDanmaku =
                        plPlayerController.enableShowDanmaku.value;
                    return IconButton(
                      tooltip: enableShowDanmaku ? uiTx('关闭弹幕') : uiTx('开启弹幕'),
                      style: btnStyle,
                      onPressed: () {
                        final newVal = !enableShowDanmaku;
                        plPlayerController.enableShowDanmaku.value = newVal;
                        if (!plPlayerController.tempPlayerConf) {
                          setting.put(SettingBoxKey.enableShowDanmaku, newVal);
                        }
                      },
                      icon: enableShowDanmaku
                          ? const Icon(
                              size: 20,
                              CustomIcons.dm_on,
                              color: Colors.white,
                            )
                          : const Icon(
                              size: 20,
                              CustomIcons.dm_off,
                              color: Colors.white,
                            ),
                    );
                  },
                ),
              ),
            ],
            SizedBox(
              width: btnWidth,
              height: btnHeight,
              child: IconButton(
                tooltip: uiTx('弹幕设置'),
                style: btnStyle,
                onPressed: showSetDanmaku,
                icon: const Icon(
                  size: 20,
                  CustomIcons.dm_settings,
                  color: Colors.white,
                ),
              ),
            ),
            // 只有目标语言是原文语言（简体中文）时 `_tx` 才不调我们的 API，
            // 那种情况下弹幕翻译没有任何可用通道——直接不显示这个按钮，免得按了
            // 没反应。繁体中文/粤语/吴语/闽南语等仍要翻译，按钮照常显示。
            if (UiTranslateService.to.canTranslate &&
                !UiTranslateService.to.isSourceLanguage)
              SizedBox(
                width: btnWidth,
                height: btnHeight,
                child: Obx(() {
                  // 内置官方模型不弹确认（见 onPressed），只有自备 API 会消耗
                  // 用户自己的 token，才需要预热确认弹窗的译文
                  if (!UiTranslateService.usingBuiltinTranslate) {
                    uiTx(UiTranslateService.danmakuTranslateWarning);
                    uiTx('取消');
                    uiTx('确定');
                  }
                  final on = UiTranslateService.to.danmakuTranslate.value;
                  return IconButton(
                    tooltip: uiTx('弹幕翻译'),
                    style: btnStyle,
                    onPressed: () {
                      if (on) {
                        UiTranslateService.to.danmakuTranslate.value = false;
                        return;
                      }
                      // 内置官方模型免费、不消耗用户配额：直接开，不弹确认
                      if (UiTranslateService.usingBuiltinTranslate) {
                        UiTranslateService.to.danmakuTranslate.value = true;
                        return;
                      }
                      // 自备 API 要烧用户自己的 token，首次开启先确认。
                      // 两处刻意为之：
                      // ① 弹窗外面包 Obx——弹窗是一次性构建的，译文晚到时没有
                      //    响应式依赖就不会重建，用户会一直看到源文案。包上之后
                      //    译文一到就换成目标语言。
                      // ② 用 showGeneralDialog 而不是 showDialog——默认弹窗是
                      //    "啪"地直接出现，这里给 220ms 淡入 + 轻微上浮 + 放大。
                      showGeneralDialog(
                        context: context,
                        barrierDismissible: true,
                        barrierLabel: 'dismiss',
                        barrierColor: Colors.black54,
                        transitionDuration: const Duration(milliseconds: 220),
                        pageBuilder: (ctx, _, _) => Obx(
                          () => AlertDialog(
                            content: Text(
                              uiTx(UiTranslateService.danmakuTranslateWarning),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text(uiTx('取消')),
                              ),
                              TextButton(
                                onPressed: () {
                                  UiTranslateService.to.danmakuTranslate.value =
                                      true;
                                  Navigator.pop(ctx);
                                },
                                child: Text(uiTx('确定')),
                              ),
                            ],
                          ),
                        ),
                        transitionBuilder: (ctx, animation, _, child) {
                          final curved = CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                            reverseCurve: Curves.easeInCubic,
                          );
                          // 淡入 + 轻微上浮 + 从 0.94 放大到 1.0，出场不再突兀
                          return FadeTransition(
                            opacity: curved,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.04),
                                end: Offset.zero,
                              ).animate(curved),
                              child: ScaleTransition(
                                scale: Tween<double>(
                                  begin: 0.94,
                                  end: 1.0,
                                ).animate(curved),
                                child: child,
                              ),
                            ),
                          );
                        },
                      );
                    },
                    icon: Icon(
                      Icons.translate,
                      size: 20,
                      color: on ? Colors.amberAccent : Colors.white,
                    ),
                  );
                }),
              ),
            if (layout != null)
              ...headerControls(
                layout.items(PlayerLayoutRegion.header).skip(3),
              ),
            if (layout == null &&
                (Platform.isAndroid ||
                    (PlatformUtils.isDesktop && !isFullScreen)))
              SizedBox(
                width: btnWidth,
                height: btnHeight,
                child: IconButton(
                  tooltip: uiTx('画中画'),
                  style: btnStyle,
                  onPressed: () {
                    if (PlatformUtils.isDesktop) {
                      plPlayerController.toggleDesktopPip();
                      return;
                    }
                    if (AndroidHelper.isPipAvailable) {
                      plPlayerController.enterPip();
                    }
                  },
                  icon: const Icon(
                    Icons.picture_in_picture_outlined,
                    size: 19,
                    color: Colors.white,
                  ),
                ),
              ),
            SizedBox(
              width: btnWidth,
              height: btnHeight,
              child: IconButton(
                tooltip: uiTx("更多设置"),
                style: btnStyle,
                onPressed: showSettingSheet,
                icon: const Icon(
                  Icons.more_vert_outlined,
                  size: 19,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        if (showFSActionItem)
          Row(
            mainAxisAlignment: .end,
            crossAxisAlignment: .start,
            children: [
              for (final item
                  in layout?.items(PlayerLayoutRegion.actions) ??
                      const [
                        PlayerLayoutControl.like,
                        PlayerLayoutControl.coin,
                        PlayerLayoutControl.favorite,
                        PlayerLayoutControl.download,
                        PlayerLayoutControl.share,
                      ])
                if (layout?.shows(item) ?? true)
                  ?actionWidgets[item],
              if (introController case final UgcIntroController ugc)
                SizedBox(
                  width: btnWidth,
                  height: btnHeight,
                  child: Obx(
                    () => ActionItem(
                      expand: false,
                      icon: const Icon(
                        FontAwesomeIcons.thumbsDown,
                        color: Colors.white,
                      ),
                      selectIcon: const Icon(
                        FontAwesomeIcons.solidThumbsDown,
                      ),
                      onTap: () => ugc.handleAction(ugc.actionDislikeVideo),
                      selectStatus: ugc.hasDislike.value,
                      semanticsLabel: uiTx('点踩'),
                    ),
                  ),
                ),
            ],
          ),
        // 计入人数行的高度，收起顶部控制栏时避免溢出内容残留。
        if (showOnline)
          Visibility(
            visible: false,
            maintainAnimation: true,
            maintainState: true,
            maintainSize: true,
            child: Text(
              uiTx('0人正在看'),
              maxLines: 1,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
              ),
            ),
          ),
      ],
    );
  }
}
