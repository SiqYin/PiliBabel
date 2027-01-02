import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'dart:io';
import 'dart:math' as math;

import 'package:PiliPlus/common/widgets/custom_toast.dart';
import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/scale_app.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart'
    show kSpringDescription;
import 'package:PiliPlus/common/widgets/stateful_builder.dart';
import 'package:PiliPlus/models/common/bar_hide_type.dart';
import 'package:PiliPlus/models/common/media_probe_mode.dart';
import 'package:PiliPlus/common/widgets/image_grid/image_grid_view.dart'
    show ImageModel;
import 'package:PiliPlus/services/media/hdr_live_photo_service.dart';
import 'package:PiliPlus/models/common/dynamic/dynamic_badge_mode.dart';
import 'package:PiliPlus/models/common/dynamic/up_panel_position.dart';
import 'package:PiliPlus/models/common/home_tab_type.dart';
import 'package:PiliPlus/models/common/mine_card_type.dart';
import 'package:PiliPlus/models/common/msg/msg_unread_type.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/slide_color_picker.dart';
import 'package:PiliPlus/pages/setting/widgets/dual_slider_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/multi_select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/slider_dialog.dart';
import 'package:PiliPlus/plugin/pl_player/utils/fullscreen.dart';
import 'package:PiliPlus/utils/extension/file_ext.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart' hide StatefulBuilder;
import 'package:path/path.dart' as path;

List<SettingsModel> get styleSettings => [
  if (PlatformUtils.isDesktop) ...[
    SwitchModel(
      title: uiTx('显示窗口标题栏'),
      leading: const Icon(Icons.window),
      setKey: SettingBoxKey.showWindowTitleBar,
      defaultVal: true,
      needReboot: true,
    ),
    SwitchModel(
      title: uiTx('显示托盘图标'),
      leading: const Icon(Icons.donut_large_rounded),
      setKey: SettingBoxKey.showTrayIcon,
      defaultVal: true,
      needReboot: true,
    ),
  ],
  if (Platform.isLinux) _useSSDModel(),
  SwitchModel(
    title: uiTx('横屏适配'),
    subtitle: uiTx('启用横屏布局与逻辑，平板与折叠屏默认开启；建议全屏方向设为【不改变当前方向】'),
    leading: const Icon(Icons.phonelink_outlined),
    setKey: SettingBoxKey.horizontalScreen,
    defaultVal: Pref.horizontalScreen,
    onChanged: (value) {
      if (value) {
        fullMode();
      } else {
        defaultBrowseOrientationMode();
      }
    },
  ),
  SwitchModel(
    title: uiTx('改用侧边栏'),
    subtitle: uiTx('开启后底栏与顶栏被替换，且相关设置失效'),
    leading: const Icon(Icons.chrome_reader_mode_outlined),
    setKey: SettingBoxKey.useSideBar,
    defaultVal: false,
    needReboot: true,
  ),
  SwitchModel(
    title: uiTx('隐藏侧边栏标签'),
    subtitle: uiTx('只留图标，侧边栏收窄；关闭则显示文字'),
    leading: const Icon(Icons.label_off_outlined),
    setKey: SettingBoxKey.hideSideBarLabel,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('自动侧边栏切换'),
    subtitle: uiTx('屏幕较宽时（如折叠屏展开）自动改用侧边栏。点击自定义触发宽度。'),
    leading: const Icon(Icons.vertical_split_outlined),
    setKey: SettingBoxKey.autoSideBar,
    defaultVal: false,
    onTap: _showSideBarThresholdDialog,
  ),
  NormalModel(
    title: uiTx('界面缩放'),
    getSubtitle: () => uiTxP('当前缩放比例：{0}', [Pref.uiScale.toStringAsFixed(2)]),
    leading: const Icon(Icons.zoom_in_outlined),
    onTap: _showUiScaleDialog,
  ),
  NormalModel(
    title: uiTx('页面过渡动画'),
    leading: const Icon(Icons.animation),
    getSubtitle: () => uiTxP('当前：{0}', [Pref.pageTransition.name]),
    onTap: _showTransitionDialog,
  ),
  if (Platform.isAndroid)
    SwitchModel(
      title: uiTx('预测性返回动画'),
      subtitle: uiTx('开启后侧滑返回可原生预览上一页及桌面，需将页面过渡动画设为Native'),
      leading: const Icon(Icons.swipe_left_outlined),
      setKey: SettingBoxKey.enablePredictiveBack,
      defaultVal: true,
      needReboot: true,
    ),
  SwitchModel(
    title: uiTx('优化平板导航栏'),
    leading: const Icon(Icons.auto_fix_high),
    setKey: SettingBoxKey.optTabletNav,
    defaultVal: true,
    needReboot: true,
  ),
  SwitchModel(
    title: uiTx('MD3样式底栏'),
    subtitle: uiTx('Material You设计规范底栏，关闭可变窄'),
    leading: const Icon(Icons.design_services_outlined),
    setKey: SettingBoxKey.enableMYBar,
    defaultVal: true,
    needReboot: true,
  ),
  SwitchModel(
    title: uiTx('首页背景渐变'),
    subtitle: uiTx('主框架背景由纯色改为渐变色'),
    leading: const Icon(Icons.gradient_outlined),
    setKey: SettingBoxKey.enableGradientBg,
    defaultVal: false,

  ),
  SwitchModel(
    title: uiTx('悬浮底栏'),
    leading: const Icon(MdiIcons.soundbar),
    setKey: SettingBoxKey.floatingNavBar,
    defaultVal: true,
    needReboot: true,
  ),
  NormalModel(
    leading: const Icon(Icons.calendar_view_week_outlined),
    title: uiTx('列表宽度（dp）限制'),
    getSubtitle: () =>
        '当前: 主页${Pref.recommendCardWidth.toInt()}dp 其他${Pref.smallCardWidth.toInt()}dp，屏幕宽度:${MediaQuery.widthOf(Get.context!).toPrecision(2)}dp。宽度越小列数越多。',
    onTap: _showCardWidthDialog,
  ),
  SwitchModel(
    title: uiTx('播放页移除安全边距'),
    leading: const Icon(Icons.fit_screen_outlined),
    setKey: SettingBoxKey.removeSafeArea,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('视频播放页使用深色主题'),
    leading: const Icon(Icons.dark_mode_outlined),
    setKey: SettingBoxKey.darkVideoPage,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('动态页启用瀑布流'),
    subtitle: uiTx('关闭会显示为单列'),
    leading: const Icon(Icons.view_array_outlined),
    setKey: SettingBoxKey.dynamicsWaterfallFlow,
    defaultVal: Pref.horizontalScreen,
    needReboot: true,
  ),
  PopupModel(
    title: uiTx('动态页UP主显示位置'),
    leading: const Icon(Icons.person_outlined),
    value: () => Pref.upPanelPosition,
    items: UpPanelPosition.values,
    onSelected: (value, setState) {
      GStorage.setting
          .put(SettingBoxKey.upPanelPosition, value.index)
          .whenComplete(setState);
      SmartDialog.showToast(uiTx('重启生效'));
    },
  ),
  SwitchModel(
    title: uiTx('动态页UP主列表显示“我”置顶'),
    subtitle: uiTx('用于快速查看个人的动态'),
    leading: const Icon(Icons.push_pin_outlined),
    setKey: SettingBoxKey.dynamicsShowSelfUp,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('动态页显示所有已关注UP主'),
    leading: const Icon(Icons.people_alt_outlined),
    setKey: SettingBoxKey.dynamicsShowAllFollowedUp,
    defaultVal: false,
    needReboot: true,
  ),
  SwitchModel(
    title: uiTx('动态页展开正在直播UP列表'),
    leading: const Icon(Icons.live_tv),
    setKey: SettingBoxKey.expandDynLivePanel,
    defaultVal: false,
    needReboot: true,
  ),
  PopupModel(
    title: uiTx('动态未读标记'),
    leading: const Icon(Icons.motion_photos_on_outlined),
    value: () => Pref.dynamicBadgeType,
    items: DynamicBadgeMode.values,
    onSelected: _setDynBadge,
  ),
  PopupModel(
    title: uiTx('消息未读标记'),
    leading: const Icon(MdiIcons.bellBadgeOutline),
    value: () => Pref.msgBadgeMode,
    items: DynamicBadgeMode.values,
    onSelected: _setMsgBadge,
  ),
  NormalModel(
    onTap: _showMsgUnReadDialog,
    title: uiTx('消息未读类型'),
    leading: const Icon(MdiIcons.bellCogOutline),
    getSubtitle: () => uiTxP('当前消息类型：{0}', [
      uiListJoin(Pref.msgUnReadTypeV2.map((item) => item.title)),
    ]),
  ),
  PopupModel(
    title: uiTx('顶/底栏收起类型'),
    leading: const Icon(MdiIcons.arrowExpandVertical),
    value: () => Pref.barHideType,
    items: BarHideType.values,
    onSelected: (value, setState) {
      GStorage.setting
          .put(SettingBoxKey.barHideType, value.index)
          .whenComplete(setState);
      SmartDialog.showToast(uiTx('重启生效'));
    },
  ),
  SwitchModel(
    title: uiTx('首页顶栏收起'),
    subtitle: uiTx('首页列表滑动时，收起顶栏'),
    leading: const Icon(Icons.vertical_align_top_outlined),
    setKey: SettingBoxKey.hideTopBar,
    defaultVal: PlatformUtils.isMobile,
    needReboot: true,
  ),
  SwitchModel(
    title: uiTx('首页底栏收起'),
    subtitle: uiTx('首页列表滑动时，收起底栏'),
    leading: const Icon(Icons.vertical_align_bottom_outlined),
    setKey: SettingBoxKey.hideBottomBar,
    defaultVal: PlatformUtils.isMobile,
    needReboot: true,
  ),
  NormalModel(
    onTap: (context, setState) => _showQualityDialog(
      context: context,
      title: Text(uiTx('图片质量')),
      initValue: Pref.picQuality,
      onChanged: (picQuality) async {
        GlobalData().imgQuality = picQuality;
        await GStorage.setting.put(SettingBoxKey.defaultPicQa, picQuality);
        setState();
      },
    ),
    title: uiTx('图片质量'),
    subtitle: uiTx('选择合适的图片清晰度，上限100%'),
    leading: const Icon(Icons.image_outlined),
    getTrailing: (theme) => Text(
      '${Pref.picQuality}%',
      style: theme.textTheme.titleSmall,
    ),
  ),
  NormalModel(
    onTap: (context, setState) => _showQualityDialog(
      context: context,
      title: Text(uiTx('查看大图质量')),
      initValue: Pref.previewQ,
      onChanged: (picQuality) async {
        await GStorage.setting.put(SettingBoxKey.previewQuality, picQuality);
        setState();
      },
    ),
    title: uiTx('查看大图质量'),
    subtitle: uiTx('选择合适的图片清晰度，上限100%'),
    leading: const Icon(Icons.image_outlined),
    getTrailing: (theme) => Text(
      '${Pref.previewQ}%',
      style: theme.textTheme.titleSmall,
    ),
  ),
  PopupModel<MediaProbeMode>(
    title: uiTx('HDR与动态照片自动探测'),
    leading: const Icon(Icons.hdr_auto_outlined),
    value: () => Pref.mediaProbeMode,
    items: MediaProbeMode.values,
    onSelected: (value, setState) {
      HdrLivePhotoService.probeMode.value = value;
      GStorage.setting
          .put(SettingBoxKey.mediaProbeMode, value.index)
          .whenComplete(setState);
    },
  ),
  SwitchModel(
    title: uiTx('启用动态照片'),
    subtitle: uiTx('识别实况与动态照片，点击左上角角标点亮橙色后切换为动态播放'),
    leading: const Icon(Icons.motion_photos_on_outlined),
    setKey: SettingBoxKey.enableLivePhoto,
    defaultVal: true,
    onChanged: (value) => ImageModel.enableLivePhoto = value,
  ),
  SwitchModel(
    title: uiTx('大图自动播放动态照片'),
    subtitle: uiTx('关闭时默认静态显示（灰色角标），点击角标变橙后播放；开启后点开大图自动播放'),
    leading: const Icon(Icons.play_circle_outline),
    setKey: SettingBoxKey.livePhotoAutoPlay,
    defaultVal: false,
    onChanged: (value) => HdrLivePhotoService.livePhotoAutoPlay.value = value,
  ),
  SwitchModel(
    title: uiTx('启用HDR硬件增强显示'),
    subtitle: uiTx('在Android 14+设备查看大图时启用硬件HDR高光增益渲染；其余设备保留角标与原图保存'),
    leading: const Icon(Icons.hdr_on_outlined),
    setKey: SettingBoxKey.enableHdrImageRender,
    defaultVal: true,
    onChanged: (value) => HdrLivePhotoService.enableHdrRender.value = value,
  ),
  SwitchModel(
    title: uiTx('上传保留HDR与动态照片原图'),
    subtitle: uiTx('发布图片时跳过二次压缩，保留Ultra HDR增益图与动态照片原始数据'),
    leading: const Icon(Icons.high_quality_outlined),
    setKey: SettingBoxKey.preserveMediaMetadataOnUpload,
    defaultVal: true,
    onChanged: (value) =>
        HdrLivePhotoService.preserveOriginalUpload.value = value,
  ),
  NormalModel(
    onTap: _showReduceColorDialog,
    title: uiTx('深色下图片颜色叠加'),
    subtitle: uiTx('显示颜色=图片原色x所选颜色，大图查看不受影响'),
    leading: const Icon(Icons.format_color_fill_outlined),
    getTrailing: (theme) => Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: Pref.reduceLuxColor ?? Colors.white,
        shape: BoxShape.circle,
      ),
    ),
  ),
  NormalModel(
    leading: const Icon(Icons.opacity_outlined),
    title: uiTx('气泡提示不透明度'),
    subtitle: uiTx('自定义气泡提示(Toast)不透明度'),
    getTrailing: (theme) => Text(
      CustomToast.toastOpacity.toStringAsFixed(1),
      style: theme.textTheme.titleSmall,
    ),
    onTap: _showToastDialog,
  ),
  SwitchModel(
    leading: const Icon(Icons.invert_colors),
    title: uiTx('纯黑主题'),
    setKey: SettingBoxKey.isPureBlackTheme,
    defaultVal: false,
    onChanged: (value) {
      if (ThemeUtils.isDarkMode || Pref.darkVideoPage) {
        AppTransitionScheduler.scheduleThemeUpdate();
      }
    },
  ),
  PopupModel(
    leading: const Icon(Icons.home_outlined),
    title: uiTx('默认启动页'),
    value: () => Pref.defaultHomePage,
    items: NavigationBarType.values,
    onSelected: (value, setState) {
      GStorage.setting
          .put(SettingBoxKey.defaultHomePage, value.index)
          .whenComplete(setState);
      SmartDialog.showToast(uiTx('重启生效'));
    },
  ),
  NormalModel(
    title: uiTx('滑动动画弹簧参数'),
    leading: const Icon(Icons.chrome_reader_mode_outlined),
    onTap: _showSpringDialog,
  ),
  NormalModel(
    onTap: (context, setState) => Get.toNamed(
      '/barSetting',
      arguments: {
        'key': SettingBoxKey.tabBarSort,
        'defaultBars': HomeTabType.values,
        'title': '首页标签页',
      },
    ),
    title: uiTx('首页标签页'),
    subtitle: uiTx('删除或调换首页标签页'),
    leading: const Icon(Icons.toc_outlined),
  ),
  NormalModel(
    onTap: (context, setState) => Get.toNamed(
      '/barSetting',
      arguments: {
        'key': SettingBoxKey.navBarSort,
        'defaultBars': NavigationBarType.values,
        'title': 'Navbar',
      },
    ),
    title: uiTx('Navbar编辑'),
    subtitle: uiTx('删除或调换Navbar'),
    leading: const Icon(Icons.toc_outlined),
  ),
  NormalModel(
    onTap: (context, setState) => Get.toNamed(
      '/barSetting',
      arguments: {
        'key': SettingBoxKey.mineCardSort,
        'defaultBars': MineCardType.values,
        'title': '我的页卡片',
      },
    ),
    title: uiTx('我的页卡片编辑'),
    subtitle: uiTx('选择并排列「我的」页面显示的卡片板块'),
    leading: const Icon(Icons.person_outline),
  ),
  SwitchModel(
    title: uiTx('查看大图时显示加载进度条'),
    leading: const Icon(Icons.pending_outlined),
    setKey: SettingBoxKey.showImageViewProgress,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('备注替换昵称'),
    subtitle: uiTx('开启后备注首行将替换原昵称，建议首行填写为称呼；余下行仅在主页可见'),
    leading: const Icon(Icons.badge_outlined),
    setKey: SettingBoxKey.remarkReplaceName,
    defaultVal: false,
    onChanged: (value) {
      GlobalData().remarkReplaceName = value;
      GlobalData().remarkVersion.value++;
    },
  ),
  SwitchModel(
    title: uiTx('返回时直接退出'),
    subtitle: uiTx('开启后在主页任意tab按返回键都直接退出，关闭则先回到Navbar的第一个tab'),
    leading: const Icon(Icons.exit_to_app_outlined),
    setKey: SettingBoxKey.directExitOnBack,
    defaultVal: false,
    onChanged: (value) => Get.find<MainController>().directExitOnBack = value,
  ),
  if (Platform.isAndroid)
    NormalModel(
      onTap: (context, setState) => Get.toNamed('/displayModeSetting'),
      title: uiTx('屏幕帧率'),
      leading: const Icon(Icons.autofps_select_outlined),
    ),
];

void _showQualityDialog({
  required BuildContext context,
  required Widget title,
  required int initValue,
  required ValueChanged<int> onChanged,
}) {
  showExpressiveDialog<double>(
    context: context,
    builder: (context) => SliderDialog(
      value: initValue.toDouble(),
      title: title,
      min: 10,
      max: 100,
      divisions: 9,
      suffix: '%',
      precise: 0,
    ),
  ).then((result) {
    if (result != null) {
      SmartDialog.showToast(uiTx('设置成功'));
      onChanged(result.toInt());
    }
  });
}

void _showUiScaleDialog(
  BuildContext context,
  VoidCallback setState,
) {
  const minUiScale = 0.5;
  const maxUiScale = 2.0;

  double uiScale = Pref.uiScale;
  final textController = TextEditingController(
    text: uiScale.toStringAsFixed(2),
  );

  showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(uiTx('界面缩放')),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      content: StatefulBuilder(
        onDispose: textController.dispose,
        builder: (context, setDialogState) => Column(
          spacing: 20,
          mainAxisSize: MainAxisSize.min,
          children: [
            Slider(
              padding: .zero,
              value: uiScale,
              min: minUiScale,
              max: maxUiScale,
              secondaryTrackValue: 1.0,
              divisions: ((maxUiScale - minUiScale) * 20).toInt(),
              label: textController.text,
              onChanged: (value) => setDialogState(() {
                uiScale = value.toPrecision(2);
                textController.text = uiScale.toStringAsFixed(2);
              }),
            ),
            TextFormField(
              controller: textController,
              keyboardType: const .numberWithOptions(decimal: true),
              inputFormatters: [
                LengthLimitingTextInputFormatter(4),
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]+')),
              ],
              decoration: InputDecoration(
                labelText: uiTx('缩放比例'),
                hintText: '0.50 - 2.00',
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                final parsed = double.tryParse(value);
                if (parsed != null &&
                    parsed >= minUiScale &&
                    parsed <= maxUiScale) {
                  setDialogState(() {
                    uiScale = parsed;
                  });
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            GStorage.setting.delete(SettingBoxKey.uiScale).whenComplete(() {
              setState();
              Get.appUpdate();
              ScaledWidgetsFlutterBinding.instance.scaleFactor = 1.0;
            });
          },
          child: Text(uiTx('重置')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(uiTx('取消'),
            style: TextStyle(color: ColorScheme.of(context).outline),
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            GStorage.setting.put(SettingBoxKey.uiScale, uiScale).whenComplete(
              () {
                setState();
                Get.appUpdate();
                ScaledWidgetsFlutterBinding.instance.scaleFactor = uiScale;
              },
            );
          },
          child: Text(uiTx('确定')),
        ),
      ],
    ),
  );
}

void _showSpringDialog(BuildContext context, _) {
  final List<String> springDescription = Pref.springDescription
      .map((i) => i.toString())
      .toList(growable: false);
  bool physicalMode = true;

  void physical2Duration() {
    final mass = double.parse(springDescription[0]);
    final stiffness = double.parse(springDescription[1]);
    final damping = double.parse(springDescription[2]);

    final duration = math.sqrt(4 * math.pi * math.pi * mass / stiffness);
    final dampingRatio = damping / (2.0 * math.sqrt(mass * stiffness));
    final bounce = dampingRatio < 1.0
        ? 1.0 - dampingRatio
        : 1.0 / dampingRatio - 1;

    springDescription[0] = duration.toString();
    springDescription[1] = bounce.toString();
  }

  /// from [SpringDescription.withDurationAndBounce] but with higher precision
  void duration2Physical() {
    final duration = double.parse(springDescription[0]);
    final bounce = double.parse(springDescription[1]).clamp(-1.0, 1.0);

    final stiffness = 4 * math.pi * math.pi / math.pow(duration, 2);
    final dampingRatio = bounce > 0 ? 1.0 - bounce : 1.0 / (bounce + 1);
    final damping = 2 * math.sqrt(stiffness) * dampingRatio;

    springDescription[0] = '1';
    springDescription[1] = stiffness.toString();
    springDescription[2] = damping.toString();
  }

  showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Text(uiTx('弹簧参数')),
          TextButton(
            style: TextButton.styleFrom(
              visualDensity: .compact,
              tapTargetSize: .shrinkWrap,
            ),
            onPressed: () {
              try {
                if (physicalMode) {
                  physical2Duration();
                } else {
                  duration2Physical();
                }
                physicalMode = !physicalMode;
                (context as Element).markNeedsBuild();
              } catch (e) {
                SmartDialog.showToast(e.toString());
              }
            },
            child: Text(physicalMode ? uiTx('滑动时间') : uiTx('物理参数')),
          ),
        ],
      ),
      content: Column(
        key: ValueKey(physicalMode),
        mainAxisSize: .min,
        children: List.generate(
          physicalMode ? 3 : 2,
          (index) => TextFormField(
            autofocus: index == 0,
            initialValue: springDescription[index],
            keyboardType: .numberWithOptions(
              signed: !physicalMode && index == 1,
              decimal: true,
            ),
            onChanged: (value) => springDescription[index] = value,
            inputFormatters: [
              !physicalMode && index == 1
                  ? FilteringTextInputFormatter.allow(RegExp(r'[-\d\.]+'))
                  : FilteringTextInputFormatter.allow(RegExp(r'[\d\.]+')),
            ],
            decoration: InputDecoration(
              labelText: (physicalMode
                  ? const ['mass', 'stiffness', 'damping']
                  : const ['duration', 'bounce'])[index],
              suffixText: !physicalMode && index == 0 ? 's' : null,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Get.back();
            GStorage.setting.delete(SettingBoxKey.springDescription);
            SmartDialog.showToast(uiTx('重置成功，重启生效'));
          },
          child: Text(uiTx('重置')),
        ),
        TextButton(
          onPressed: Get.back,
          child: Text(uiTx('取消'),
            style: TextStyle(color: ColorScheme.of(context).outline),
          ),
        ),
        TextButton(
          onPressed: () {
            try {
              if (!physicalMode) {
                duration2Physical();
              }
              final res = springDescription.map(double.parse).toList();
              Get.back();
              GStorage.setting.put(SettingBoxKey.springDescription, res);
              kSpringDescription = SpringDescription(
                mass: res[0],
                stiffness: res[1],
                damping: res[2],
              );
              SmartDialog.showToast(uiTx('设置成功'));
            } catch (e) {
              SmartDialog.showToast(e.toString());
            }
          },
          child: Text(uiTx('确定')),
        ),
      ],
    ),
  );
}

Future<void> _showTransitionDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<Transition>(
    context: context,
    builder: (context) => SelectDialog<Transition>(
      title: uiTx('页面过渡动画'),
      value: Pref.pageTransition,
      values: Transition.values.map((e) => (e, e.name)).toList(),
    ),
  );
  if (res != null) {
    Get.rootController.defaultTransition = res;
    await GStorage.setting.put(SettingBoxKey.pageTransition, res.index);
    setState();
  }
}

Future<void> _showCardWidthDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<(double, double)>(
    context: context,
    builder: (context) => DualSliderDialog(
      title: Text(uiTx('列表最大列宽度（默认240dp）')),
      value1: Pref.recommendCardWidth,
      value2: Pref.smallCardWidth,
      description1: Text(uiTx('主页推荐流')),
      description2: Text(uiTx('其他')),
      min: 150.0,
      max: 500.0,
      divisions: 35,
      suffix: 'dp',
    ),
  );
  if (res != null) {
    await GStorage.setting.putAll({
      SettingBoxKey.recommendCardWidth: res.$1,
      SettingBoxKey.smallCardWidth: res.$2,
    });
    SmartDialog.showToast(uiTx('重启生效'));
    setState();
  }
}

void _showSideBarThresholdDialog(BuildContext context) {
  double threshold = Pref.sideBarThreshold;
  showExpressiveDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(uiTx('自定义侧边栏触发宽度')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(uiTxP('当前屏幕宽度: {0}dp', [MediaQuery.sizeOf(context).width.toStringAsFixed(1)]),
            ),
            const SizedBox(height: 8),
            Text(uiTx('当屏幕宽度大于该阈值时，会自动切换为侧边栏。')),
            Slider(
              value: threshold,
              min: 400,
              max: 1000,
              divisions: 60,
              label: '${threshold.toStringAsFixed(1)}dp',
              onChanged: (value) => setState(() => threshold = value),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => threshold = 600),
            child: Text(uiTx('恢复默认')),
          ),
          TextButton(
            onPressed: () async {
              await GStorage.setting.put(
                SettingBoxKey.sideBarThreshold,
                threshold,
              );
              Get.back();
            },
            child: Text(uiTx('确定')),
          ),
        ],
      ),
    ),
  );
}

void _setDynBadge(DynamicBadgeMode value, VoidCallback setState) {
  final mainController = Get.find<MainController>()..dynamicBadgeMode = value;
  if (value != DynamicBadgeMode.hidden) mainController.getUnreadDynamic();
  GStorage.setting
      .put(SettingBoxKey.dynamicBadgeMode, value.index)
      .whenComplete(setState);
}

Future<void> _setMsgBadge(DynamicBadgeMode value, VoidCallback setState) async {
  final mainController = Get.find<MainController>()..msgBadgeMode = value;
  if (value != DynamicBadgeMode.hidden) {
    mainController.queryUnreadMsg(true);
  } else {
    mainController.clearUnreadMsg();
  }
  GStorage.setting
      .put(SettingBoxKey.msgBadgeMode, value.index)
      .whenComplete(setState);
}

Future<void> _showMsgUnReadDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<Set<MsgUnReadType>>(
    context: context,
    builder: (context) => MultiSelectDialog<MsgUnReadType>(
      title: uiTx('消息未读类型'),
      initValues: Pref.msgUnReadTypeV2,
      values: {for (final i in MsgUnReadType.values) i: i.title},
    ),
  );
  if (res != null) {
    final mainController = Get.find<MainController>()..msgUnReadTypes = res;
    if (mainController.msgBadgeMode != DynamicBadgeMode.hidden) {
      mainController.queryUnreadMsg();
    }
    await GStorage.setting.put(
      SettingBoxKey.msgUnReadTypeV2,
      res.map((item) => item.index).toList()..sort(),
    );
    SmartDialog.showToast(uiTx('设置成功'));
    setState();
  }
}

void _showReduceColorDialog(
  BuildContext context,
  VoidCallback setState,
) {
  final reduceLuxColor = Pref.reduceLuxColor;
  showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      clipBehavior: Clip.hardEdge,
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      title: const Text('Color Picker'),
      content: SlideColorPicker(
        color: reduceLuxColor ?? Colors.white,
        onChanged: (Color? color) {
          if (color != null && color != reduceLuxColor) {
            if (color == Colors.white) {
              NetworkImgLayer.reduceLuxColor = null;
              GStorage.setting.delete(SettingBoxKey.reduceLuxColor);
              SmartDialog.showToast(uiTx('设置成功'));
              setState();
            } else {
              void onConfirm() {
                NetworkImgLayer.reduceLuxColor = color;
                GStorage.setting.put(
                  SettingBoxKey.reduceLuxColor,
                  color.toARGB32(),
                );
                SmartDialog.showToast(uiTx('设置成功'));
                setState();
              }

              if (color.computeLuminance() < 0.2) {
                showConfirmDialog(
                  context: context,
                  title: Text(uiTxP('确认使用#{0}？', [(color.toARGB32() & 0xFFFFFF).toRadixString(16).toUpperCase().padLeft(6)]),
                  ),
                  content: Text(uiTx('所选颜色过于昏暗，可能会影响图片观看')),
                  onConfirm: onConfirm,
                );
              } else {
                onConfirm();
              }
            }
          }
        },
      ),
    ),
  );
}

Future<void> _showToastDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<double>(
    context: context,
    builder: (context) => SliderDialog(
      title: Text(uiTx('Toast不透明度')),
      value: CustomToast.toastOpacity,
      min: 0.0,
      max: 1.0,
      divisions: 10,
    ),
  );
  if (res != null) {
    CustomToast.toastOpacity = res;
    await GStorage.setting.put(SettingBoxKey.defaultToastOp, res);
    SmartDialog.showToast(uiTx('设置成功'));
    setState();
  }
}

NormalModel _useSSDModel() {
  final file = File(path.join(appSupportDirPath, 'use_ssd'));
  void onChanged(BuildContext context, VoidCallback setState) {
    (file.existsSync() ? file.tryDel() : file.create()).whenComplete(setState);
  }

  return NormalModel(
    title: uiTx('使用SSD（Server-Side Decoration）'),
    leading: const Icon(Icons.web_asset),
    onTap: onChanged,
    getTrailing: (theme) => Builder(
      builder: (context) => Transform.scale(
        scale: 0.8,
        alignment: .centerRight,
        child: Switch(
          value: file.existsSync(),
          onChanged: (_) =>
              onChanged(context, (context as Element).markNeedsBuild),
        ),
      ),
    ),
  );
}
