import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'dart:io' show Platform;

import 'package:PiliPlus/common/widgets/custom_icon.dart';
import 'package:PiliPlus/models/common/super_chat_time_type.dart';
import 'package:PiliPlus/models/common/super_chat_type.dart';
import 'package:PiliPlus/models/common/video/subtitle_pref_type.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/pages/fullscreen_sc_size.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/pages/setting/widgets/slider_dialog.dart';
import 'package:PiliPlus/plugin/pl_player/models/bottom_progress_behavior.dart';
import 'package:PiliPlus/plugin/pl_player/models/fullscreen_mode.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_repeat.dart';
import 'package:PiliPlus/services/service_locator.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:PiliPlus/common/design/design.dart';

List<SettingsModel> get playSettings => [
  SwitchModel(
    title: uiTx('弹幕开关'),
    subtitle: uiTx('是否展示弹幕'),
    leading: const Icon(CustomIcons.dm_settings),
    setKey: SettingBoxKey.enableShowDanmaku,
    defaultVal: true,
  ),
  if (PlatformUtils.isMobile) ...[
    SwitchModel(
      title: uiTx('启用点击弹幕'),
      subtitle: uiTx('点击弹幕悬停，支持点赞、复制、举报操作'),
      leading: const Icon(Icons.touch_app_outlined),
      setKey: SettingBoxKey.enableTapDm,
      defaultVal: true,
    ),
    SwitchModel(
      title: uiTx('双指双击开关弹幕'),
      subtitle: uiTx('播放页双指双击屏幕快捷开启或关闭弹幕'),
      leading: const Icon(CustomIcons.dm_settings),
      setKey: SettingBoxKey.enableTwoFingerDoubleTapDm,
      defaultVal: true,
    ),
  ],
  NormalModel(
    onTap: (context, setState) => Get.toNamed('/playSpeedSet'),
    leading: const Icon(Icons.speed_outlined),
    title: uiTx('倍速设置'),
    subtitle: uiTx('设置视频播放速度'),
  ),
  if (Platform.isAndroid)
    NormalModel(
      onTap: _showAngleDegreesDialog,
      leading: const Icon(MdiIcons.angleAcute),
      title: uiTx('倾斜角度阈值'),
      getSubtitle: () => '当前:「${Pref.angleDegrees}°」',
    ),
  SwitchModel(
    title: uiTx('自动播放'),
    subtitle: uiTx('进入详情页自动播放'),
    leading: const Icon(Icons.motion_photos_auto_outlined),
    setKey: SettingBoxKey.autoPlayEnable,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx(Pref.hasFullscreenLayout ? '直播及小窗显示锁定按钮' : '全屏显示锁定按钮'),
    subtitle: Pref.hasFullscreenLayout
        ? uiTx('视频全屏请通过三点菜单编辑播放器布局')
        : null,
    leading: const Icon(Icons.lock_outline),
    setKey: SettingBoxKey.showFsLockBtn,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('锁定按钮显示在右侧'),
    subtitle: Pref.hasFullscreenLayout
        ? uiTx('用于直播及小窗；视频全屏请通过三点菜单编辑播放器布局')
        : uiTx('开启后锁定按钮移至右侧，与截图按钮一同垂直居中排列'),
    leading: const Icon(Icons.keyboard_double_arrow_right),
    setKey: SettingBoxKey.showFsLockBtnRight,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx(Pref.hasFullscreenLayout ? '直播及小窗显示截图按钮' : '全屏显示截图按钮'),
    subtitle: Pref.hasFullscreenLayout
        ? uiTx('视频全屏请通过三点菜单编辑播放器布局')
        : null,
    leading: const Icon(Icons.photo_camera_outlined),
    setKey: SettingBoxKey.showFsScreenshotBtn,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx(Pref.hasFullscreenLayout ? '其他播放界面显示电池电量' : '全屏显示电池电量'),
    subtitle: Pref.hasFullscreenLayout
        ? uiTx('视频全屏请通过三点菜单编辑播放器布局')
        : null,
    leading: const Icon(Icons.battery_3_bar),
    setKey: SettingBoxKey.showBatteryLevel,
    defaultVal: PlatformUtils.isMobile,
  ),
  SwitchModel(
    title: uiTx('双击快退/快进'),
    subtitle: uiTx('左侧双击快退/右侧双击快进，关闭则双击均为暂停/播放'),
    leading: const Icon(Icons.touch_app_outlined),
    setKey: SettingBoxKey.enableQuickDouble,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('左右侧滑动调节亮度/音量'),
    leading: const Icon(MdiIcons.tuneVerticalVariant),
    setKey: SettingBoxKey.enableSlideVolumeBrightness,
    defaultVal: true,
  ),
  const SwitchModel(
    title: '滚轮调节音量',
    leading: Icon(Icons.mouse_outlined),
    setKey: SettingBoxKey.enableScrollVolume,
    defaultVal: true,
  ),
  if (Platform.isAndroid)
    SwitchModel(
      title: uiTx('调节系统亮度'),
      leading: const Icon(Icons.brightness_6_outlined),
      setKey: SettingBoxKey.setSystemBrightness,
      defaultVal: false,
    ),
  if (PlatformUtils.isMobile)
    SwitchModel(
      title: uiTx('应用内音量'),
      subtitle: uiTx('开启后在应用内调节音量不会改变系统音量'),
      leading: const Icon(Icons.volume_up_outlined),
      setKey: SettingBoxKey.enableAppVolume,
      defaultVal: false,
      onChanged: (value) async {
        await PlPlayerController.instance?.onAppVolumeSettingChanged();
      },
    ),
  if (PlatformUtils.isMobile && Pref.enableAppVolume)
    SwitchModel(
      title: uiTx('音量增强'),
      subtitle: uiTx('在应用内音量模式下允许放大至 200%'),
      leading: const Icon(Icons.volume_up_outlined),
      setKey: SettingBoxKey.enableVolumeBoost,
      defaultVal: false,
    ),
  if (PlatformUtils.isMobile)
    NormalModel(
      title: uiTx('播放器音量'),
      leading: const Icon(Icons.volume_up),
      getSubtitle: () =>
          '当前:「${Pref.playerVolume.toStringAsFixed(0)}%」\n'
          '在系统音量基础上增益；开启应用内音量后不生效',
      onTap: showPlayerVolumeDialog,
    )
  else
    NormalModel(
      title: uiTx('最高音量'),
      leading: const Icon(Icons.volume_up),
      getSubtitle: () => '当前:「${(Pref.maxVolume * 100).toStringAsFixed(0)}%」',
      onTap: _showMaxVolumeDialog,
    ),
  SwitchModel(
    title: uiTx('中间滑动进入/退出全屏'),
    leading: const Icon(MdiIcons.panVertical),
    setKey: SettingBoxKey.enableSlideFS,
    defaultVal: true,
  ),
  getVideoFilterSelectModel(
    title: uiTx('双击快进/快退时长'),
    suffix: 's',
    key: SettingBoxKey.fastForBackwardDuration,
    values: [5, 10, 15],
    defaultValue: 10,
    isFilter: false,
  ),
  SwitchModel(
    title: uiTx('滑动快进/快退使用相对时长'),
    leading: const Icon(Icons.swap_horiz_outlined),
    setKey: SettingBoxKey.useRelativeSlide,
    defaultVal: false,
  ),
  getVideoFilterSelectModel(
    title: uiTx('滑动快进/快退时长'),
    subtitle: uiTx('从播放器一端滑到另一端的快进/快退时长'),
    suffix: Pref.useRelativeSlide ? '%' : 's',
    key: SettingBoxKey.sliderDuration,
    values: [25, 50, 90, 100],
    defaultValue: 90,
    isFilter: false,
  ),
  NormalModel(
    title: uiTx('自动启用字幕'),
    leading: const Icon(Icons.closed_caption_outlined),
    getSubtitle: () => '当前选择偏好：${Pref.subtitlePreferenceV2.desc}',
    onTap: _showSubtitleDialog,
  ),
  if (PlatformUtils.isDesktop)
    SwitchModel(
      title: uiTx('最小化时暂停/还原时播放'),
      leading: const Icon(Icons.pause_circle_outline),
      setKey: SettingBoxKey.pauseOnMinimize,
      defaultVal: false,
      onChanged: (value) {
        try {
          Get.find<MainController>().pauseOnMinimize = value;
        } catch (_) {}
      },
    ),
  SwitchModel(
    title: uiTx('启用键盘控制'),
    leading: const Icon(Icons.keyboard_alt_outlined),
    setKey: SettingBoxKey.keyboardControl,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('自动佩戴直播间粉丝牌'),
    leading: const Icon(Icons.military_tech_outlined),
    setKey: SettingBoxKey.autoWearMedal,
    defaultVal: false,
  ),
  PopupModel(
    title: uiTx('SuperChat (醒目留言) 显示类型'),
    leading: const Icon(Icons.live_tv),
    value: () => Pref.superChatType,
    items: SuperChatType.values,
    onSelected: (value, setState) => GStorage.setting
        .put(SettingBoxKey.superChatType, value.index)
        .whenComplete(setState),
  ),
  NormalModel(
    title: uiTx('SuperChat 发送时间显示'),
    leading: const Icon(Icons.access_time_outlined),
    getSubtitle: () => '当前:「${Pref.superChatTimeType.title}」',
    onTap: _showSuperChatTimeDialog,
  ),
  NormalModel(
    title: uiTx('全屏 SC 大小'),
    subtitle: uiTx('SuperChat (醒目留言) 大小设置'),
    leading: const Icon(Icons.open_in_full),
    onTap: (_, _) => Get.to(const FullScreenScSize()),
  ),
  SwitchModel(
    title: uiTx('竖屏扩大展示'),
    subtitle: uiTx('小屏竖屏视频宽高比由16:9扩大至1:1（不支持收起）；横屏适配时，扩大至9:16'),
    leading: const Icon(Icons.expand_outlined),
    setKey: SettingBoxKey.enableVerticalExpand,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('自动全屏'),
    subtitle: uiTx('视频开始播放时进入全屏'),
    leading: const Icon(Icons.fullscreen_outlined),
    setKey: SettingBoxKey.enableAutoEnter,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('自动退出全屏'),
    subtitle: uiTx('视频结束播放时退出全屏'),
    leading: const Icon(Icons.fullscreen_exit_outlined),
    setKey: SettingBoxKey.enableAutoExit,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('延长播放控件显示时间'),
    subtitle: uiTx('开启后延长至30秒，便于屏幕阅读器滑动切换控件焦点'),
    leading: const Icon(Icons.timer_outlined),
    setKey: SettingBoxKey.enableLongShowControl,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('手动切集后显示播放控件'),
    subtitle: uiTx('点击上一集、下一集或分集列表切换后保持控件显示'),
    leading: const Icon(Icons.touch_app_outlined),
    setKey: SettingBoxKey.showControlsOnManualEpisodeChange,
    defaultVal: false,
  ),
  if (PlatformUtils.isMobile)
    SwitchModel(
      title: uiTx('后台播放'),
      subtitle: uiTx('进入后台时继续播放'),
      leading: const Icon(Icons.motion_photos_pause_outlined),
      setKey: SettingBoxKey.continuePlayInBackground,
      defaultVal: false,
      onChanged: (value) {
        if (!value) {
          PlPlayerController.instance?.onAutoAudioOnlySettingChanged();
        }
      },
    ),
  if (PlatformUtils.isMobile)
    SwitchModel(
      title: uiTx('后台只听音频（实验性）'),
      subtitle: uiTx('需开启「后台播放」后才生效\n进入后台或息屏一段时间后停止视频流，只保留声音；回到前台恢复画面'),
      leading: const Icon(Icons.headphones_outlined),
      setKey: SettingBoxKey.autoAudioOnlyInBackground,
      defaultVal: false,
      onChanged: (value) {
        PlPlayerController.instance?.onAutoAudioOnlySettingChanged();
      },
    ),
  SwitchModel(
    title: uiTx('应用内画中画'),
    subtitle: uiTx('支持在应用内以小窗形式播放视频'),
    leading: const Icon(Icons.picture_in_picture_alt_outlined),
    setKey: SettingBoxKey.enableInAppPip,
    defaultVal: true,
  ),
  if (Platform.isAndroid) ...[
    SwitchModel(
      title: uiTx('后台画中画'),
      subtitle: uiTx('进入后台时以小窗形式（PiP）播放'),
      leading: const Icon(Icons.picture_in_picture_outlined),
      setKey: SettingBoxKey.autoPiP,
      defaultVal: false,
      onChanged: (val) {
        if (val && !videoPlayerServiceHandler!.enableBackgroundPlay) {
          SmartDialog.showToast(uiTx('建议开启后台音频服务'));
        }
      },
    ),
    SwitchModel(
      title: uiTx('应用内小窗转后台画中画（实验性）'),
      subtitle: uiTx('实验性功能：应用内小窗存在时，退到后台自动切换为系统 PiP；可能因系统差异出现异常'),
      leading: const Icon(Icons.science_outlined),
      setKey: SettingBoxKey.enableInAppPipToSystemPip,
      defaultVal: true,
    ),
    SwitchModel(
      title: uiTx('画中画不加载弹幕'),
      subtitle: uiTx('当弹幕开关开启时，小窗屏蔽弹幕以获得较好的体验'),
      leading: const Icon(CustomIcons.dm_off),
      setKey: SettingBoxKey.pipNoDanmaku,
      defaultVal: false,
    ),
  ],
  SwitchModel(
    title: uiTx('全屏手势反向'),
    subtitle: uiTx('默认播放器中部向上滑动进入全屏，向下退出\n开启后向下全屏，向上退出'),
    leading: const Icon(Icons.swap_vert),
    setKey: SettingBoxKey.fullScreenGestureReverse,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx(
      Pref.hasFullscreenLayout
          ? '桌面小窗展示点赞/投币/收藏等操作按钮'
          : '全屏展示点赞/投币/收藏等操作按钮',
    ),
    subtitle: Pref.hasFullscreenLayout
        ? uiTx('视频全屏请通过三点菜单编辑播放器布局')
        : null,
    leading: const Icon(MdiIcons.dotsHorizontalCircleOutline),
    setKey: SettingBoxKey.showFSActionItem,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('观看人数'),
    subtitle: Pref.hasFullscreenLayout
        ? uiTx('视频全屏的显示由播放器布局独立控制')
        : uiTx('展示同时在看人数'),
    leading: const Icon(Icons.people_outlined),
    setKey: SettingBoxKey.enableOnlineTotal,
    defaultVal: false,
  ),
  NormalModel(
    title: uiTx('默认全屏方向'),
    leading: const Icon(Icons.open_with_outlined),
    getSubtitle: () => '当前全屏方向：${Pref.fullScreenMode.desc}',
    onTap: _showFullScreenModeDialog,
  ),
  PopupModel(
    title: uiTx('底部进度条展示'),
    leading: const Icon(Icons.border_bottom_outlined),
    value: () => Pref.btmProgressBehavior,
    items: BtmProgressBehavior.values,
    onSelected: (value, setState) => GStorage.setting
        .put(SettingBoxKey.btmProgressBehavior, value.index)
        .whenComplete(setState),
  ),
  if (PlatformUtils.isMobile)
    SwitchModel(
      title: uiTx('后台音频服务'),
      subtitle: uiTx('避免画中画没有播放暂停功能'),
      leading: const Icon(Icons.volume_up_outlined),
      setKey: SettingBoxKey.enableBackgroundPlay,
      defaultVal: true,
      onChanged: (value) =>
          videoPlayerServiceHandler!.enableBackgroundPlay = value,
    ),
  PopupModel(
    title: uiTx('播放顺序'),
    leading: const Icon(Icons.repeat),
    value: () => Pref.playRepeat,
    items: PlayRepeat.values,
    onSelected: (value, setState) => GStorage.video
        .put(VideoBoxKey.playRepeat, value.index)
        .whenComplete(setState),
  ),
  SwitchModel(
    title: uiTx('带宽不足时询问是否降画质'),
    subtitle: uiTx(
      '默认开启，且**只询问、不强制降**：按"内容实际推进秒数 ÷ 经过秒数"判断'
      '网速够不够，连续两个 10 秒窗口都低于 60%（"播 1~2 秒、卡 3~4 秒"那种循环）'
      '时，先换线路；线路都带不动才弹一个提示问你「是否降到 720P 高清」，'
      '你点了才会降，不点就保持当前画质。与 B 站网页端的行为一致',
    ),
    leading: const Icon(Icons.speed_outlined),
    setKey: SettingBoxKey.autoLowerQuality,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('卡顿时自动换线路'),
    subtitle: uiTx(
      '默认开启。带宽不足时先换用 B 站下发的其它线路（可换两遍），'
      '都不行才去问你是否降画质；换线前会先探测目标地址能否取到数据，'
      '并且切过去之后若确认不出画会把这条线拉黑，避免在同一条坏线上反复黑屏',
    ),
    leading: const Icon(Icons.autorenew),
    setKey: SettingBoxKey.autoPlayAdjust,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('播放器设置仅对当前生效'),
    subtitle: uiTx('弹幕、字幕及部分设置中没有的设置除外'),
    leading: const Icon(Icons.video_settings_outlined),
    setKey: SettingBoxKey.tempPlayerConf,
    defaultVal: false,
  ),
];

Future<void> _showSubtitleDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<SubtitlePrefType>(
    context: context,
    builder: (context) => SelectDialog<SubtitlePrefType>(
      title: uiTx('字幕选择偏好'),
      value: Pref.subtitlePreferenceV2,
      values: SubtitlePrefType.values.map((e) => (e, e.desc)).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(
      SettingBoxKey.subtitlePreferenceV2,
      res.index,
    );
    setState();
  }
}

Future<void> _showSuperChatTimeDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<SuperChatTimeType>(
    context: context,
    builder: (context) => SelectDialog<SuperChatTimeType>(
      title: uiTx('SuperChat 发送时间显示'),
      value: Pref.superChatTimeType,
      values: SuperChatTimeType.values.map((e) => (e, e.title)).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.superChatTimeType, res.index);
    setState();
  }
}

Future<void> _showFullScreenModeDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<FullScreenMode>(
    context: context,
    builder: (context) => SelectDialog<FullScreenMode>(
      title: uiTx('默认全屏方向'),
      value: Pref.fullScreenMode,
      values: FullScreenMode.values.map((e) => (e, e.desc)).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.fullScreenMode, res.index);
    setState();
  }
}

Future<void> _showAngleDegreesDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<double>(
    context: context,
    builder: (context) => SliderDialog(
      title: Text(uiTx('倾斜角度阈值')),
      min: 10.0,
      max: 90.0,
      divisions: 90,
      precise: 0,
      value: Pref.angleDegrees.toDouble(),
      suffix: '°',
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.angleDegrees, res.toInt());
    setState();
  }
}

Future<void> showPlayerVolumeDialog(
  BuildContext context,
  VoidCallback setState, {
  ValueChanged<double>? onChanged,
}) {
  if (Pref.enableAppVolume) {
    SmartDialog.showToast(uiTx('应用内音量开启时，播放器音量设置不生效'));
    return Future.value();
  }
  return showVolumeDialog(
    context,
    title: Text(uiTx('播放器音量')),
    value: Pref.playerVolume,
    onChanged: (value) => GStorage.setting
        .put(SettingBoxKey.playerVolume, value)
        .whenComplete(() {
          setState();
          onChanged?.call(value);
        }),
  );
}

Future<void> _showMaxVolumeDialog(
  BuildContext context,
  VoidCallback setState,
) {
  return showVolumeDialog(
    context,
    title: Text(uiTx('最高音量')),
    value: Pref.maxVolume * 100,
    onChanged: (rawValue) {
      final maxVolume = (rawValue / 100).toPrecision(2);
      if (Pref.desktopVolume > maxVolume) {
        GStorage.setting.put(SettingBoxKey.desktopVolume, maxVolume);
      }
      GStorage.setting
          .put(SettingBoxKey.maxVolume, maxVolume)
          .whenComplete(setState);
    },
  );
}

const kMinVolume = 100.0;
const kMaxVolume = 300.0;

Future<void> showVolumeDialog(
  BuildContext context, {
  required Widget title,
  required double value,
  required ValueChanged<double> onChanged,
}) async {
  final res = await showExpressiveDialog<double>(
    context: context,
    builder: (context) => SliderDialog(
      title: title,
      min: kMinVolume,
      max: kMaxVolume,
      divisions: 40,
      precise: 0,
      value: value,
      suffix: '%',
    ),
  );
  if (res != null) {
    onChanged(res);
  }
}
