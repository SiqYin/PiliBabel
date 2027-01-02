import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'dart:io' show Platform;
import 'dart:math' show max;

import 'package:PiliPlus/common/widgets/custom_icon.dart';
import 'package:PiliPlus/common/widgets/dialog/simple_dialog_option.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart'
    show RefreshIndicator, displacement, refreshDragExtent;
import 'package:PiliPlus/common/widgets/gesture/horizontal_drag_gesture_recognizer.dart'
    show deviceTouchSlop, touchSlopH;
import 'package:PiliPlus/common/widgets/image_grid/image_grid_view.dart'
    show ImageGridView, ImageModel;
import 'package:PiliPlus/common/widgets/pendant_avatar.dart';
import 'package:PiliPlus/http/fav.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/audio_normalization.dart';
import 'package:PiliPlus/models/common/dm_chart_source.dart';
import 'package:PiliPlus/models/common/dynamic/dynamics_type.dart';
import 'package:PiliPlus/models/common/member/tab_type.dart';
import 'package:PiliPlus/models/common/reply/reply_sort_type.dart';
import 'package:PiliPlus/models/common/sponsor_block/skip_type.dart';
import 'package:PiliPlus/models/common/super_resolution_type.dart';
import 'package:PiliPlus/models/dynamics/result.dart'
    show DynamicsDataModel, ItemModulesModel;
import 'package:PiliPlus/pages/common/slide/common_slide_page.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/pages/danmaku_merge_setting.dart';
import 'package:PiliPlus/pages/setting/reply_setting.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/slider_dialog.dart';
import 'package:PiliPlus/pages/video/reply/widgets/reply_item_grpc.dart';
import 'package:PiliPlus/services/ai_chat/ai_chat_service.dart';
import 'package:PiliPlus/services/download/download_service.dart';
import 'package:PiliPlus/services/local_history_service.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/android/bindings.g.dart';
import 'package:PiliPlus/utils/cache_manager.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/filtering_text.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/update.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart' hide RefreshIndicator;
import 'package:PiliPlus/common/design/design.dart';

void _onDisableLikeMsgChanged(bool value) {
  if (Get.isRegistered<MainController>()) {
    Get.find<MainController>().disableLikeMsg = value;
  }
}

List<SettingsModel> get extraSettings => [
  SwitchModel(
    title: uiTx('评论区默认展开评论'),
      subtitle: uiTx('开启后评论区所有「查看更多」默认就是展开的'),
    leading: const Icon(Icons.unfold_more),
    setKey: SettingBoxKey.replyDefaultExpand,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('动态默认展开'),
    subtitle: uiTx('开启后 UP 主动态的「查看更多」默认就是展开的'),
    leading: const Icon(Icons.expand_more),
    setKey: SettingBoxKey.dynamicDefaultExpand,
    defaultVal: false,
  ),
  if (PlatformUtils.isDesktop) ...[
    SwitchModel(
      title: uiTx('退出时最小化'),
      leading: const Icon(Icons.exit_to_app),
      setKey: SettingBoxKey.minimizeOnExit,
      defaultVal: true,
      onChanged: (value) {
        try {
          Get.find<MainController>().minimizeOnExit = value;
        } catch (_) {}
      },
    ),
    NormalModel(
      title: uiTx('缓存路径'),
      getSubtitle: () => downloadPath,
      leading: const Icon(Icons.storage),
      onTap: _showDownPathDialog,
    ),
    NormalModel(
      title: uiTx('图片缓存路径'),
      getSubtitle: () => Pref.imageCachePath ?? uiTx('默认（应用数据目录内）'),
      leading: const Icon(Icons.image_outlined),
      onTap: _showImageCachePathDialog,
    ),
  ] else if (Platform.isAndroid)
    SwitchModel(
      title: uiTx('允许三方APP访问私有存储'),
      subtitle: uiTx('允许三方APP（例如MT管理器）通过访问外部存储的方式访问私有存储下的文件'),
      leading: const Icon(Icons.storage),
      setKey: SettingBoxKey.enableDocProvider,
      defaultVal: Pref.enableDocProvider,
      onChanged: AndroidHelper.updateDocProvider,
    ),
  NormalModel(
    title: uiTx('下载到本地位置'),
    getSubtitle: () =>
        Pref.downloadLocalPath ?? uiTx('未设置，点击选择一个文件夹'),
    leading: const Icon(Icons.save_alt),
    onTap: _showLocalPathDialog,
  ),
  SplitModel(
    normalModel: NormalModel.split(
      title: uiTx('空降助手'),
      subtitle: uiTx('点击配置'),
      leading: const Icon(CustomIcons.shield_play_arrow),
    ),
    switchModel: SwitchModel.split(
      defaultVal: false,
      setKey: SettingBoxKey.enableSponsorBlock,
      onTap: (context) => Get.toNamed('/sponsorBlock'),
    ),
  ),
  PopupModel<SkipType>(
    title: uiTx('番剧片头/片尾跳过类型'),
    leading: const Icon(MdiIcons.debugStepOver),
    value: () => Pref.pgcSkipType,
    items: SkipType.values,
    onSelected: (value, setState) => GStorage.setting
        .put(SettingBoxKey.pgcSkipType, value.index)
        .whenComplete(setState),
  ),
  NormalModel(
    title: uiTx('AI 视频总结'),
    leading: const Icon(Icons.auto_awesome),
    getSubtitle: () {
      if (!Pref.enableAiChat) return uiTx('已关闭');
      if (AiChatService.isCustomApiConfigured) {
        return uiTx('内置 B 站官方免费总结 · 已配置自定义 AI 接口');
      }
      return uiTx('默认内置 B 站官方免费总结 · 可选配置自定义 AI 接口');
    },
    onTap: (context, _) => Get.toNamed('/aiSetting'),
  ),
  SplitModel(
    normalModel: NormalModel.split(
      title: uiTx('检查未读动态'),
      subtitle: uiTx('点击设置检查周期(min)'),
      leading: const Icon(Icons.notifications_none),
    ),
    switchModel: SwitchModel.split(
      defaultVal: true,
      setKey: SettingBoxKey.checkDynamic,
      onChanged: (value) => Get.find<MainController>().checkDynamic = value,
      onTap: _showDynDialog,
    ),
  ),
  SwitchModel(
    title: uiTx('显示视频分段信息'),
    leading: const Icon(CustomIcons.view_headline_rotate_90),
    setKey: SettingBoxKey.showViewPoints,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('视频页显示相关视频'),
    leading: const Icon(MdiIcons.motionPlayOutline),
    setKey: SettingBoxKey.showRelatedVideo,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('显示视频评论'),
    leading: const Icon(MdiIcons.commentTextOutline),
    setKey: SettingBoxKey.showVideoReply,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('显示番剧评论'),
    leading: const Icon(MdiIcons.commentTextOutline),
    setKey: SettingBoxKey.showBangumiReply,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('默认展开视频简介'),
    leading: const Icon(Icons.expand_more),
    setKey: SettingBoxKey.alwaysExpandIntroPanel,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('横屏自动展开视频简介'),
    leading: const Icon(Icons.expand_more),
    setKey: SettingBoxKey.expandIntroPanelH,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('横屏分P/合集列表显示在Tab栏'),
    leading: const Icon(Icons.format_list_numbered_rtl_sharp),
    setKey: SettingBoxKey.horizontalSeasonPanel,
    defaultVal: Pref.horizontalScreen,
  ),
  SwitchModel(
    title: uiTx('横屏播放页在侧栏打开UP主页'),
    leading: const Icon(Icons.account_circle_outlined),
    setKey: SettingBoxKey.horizontalMemberPage,
    defaultVal: Pref.horizontalScreen,
  ),
  SwitchModel(
    title: uiTx('横屏在侧栏打开图片预览'),
    leading: const Icon(Icons.photo_outlined),
    setKey: SettingBoxKey.horizontalPreview,
    defaultVal: false,
    onChanged: (value) => ImageGridView.horizontalPreview = value,
  ),
  NormalModel(
    title: uiTx('评论折叠行数'),
    subtitle: uiTx('0行为不折叠'),
    leading: const Icon(Icons.compress),
    getTrailing: (theme) => Text(uiTxP('{0}行', [ReplyItemGrpc.replyLengthLimit]),
      style: theme.textTheme.titleSmall,
    ),
    onTap: _showReplyLengthDialog,
  ),
  SwitchModel(
    title: uiTx('动态走 gRPC 接口'),
    subtitle: uiTx('与官方 App 同源的动态接口；遇到暂不支持的内容类型会自动回退到网页接口'),
    setKey: SettingBoxKey.dynUseGrpc,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('DNS 加密兜底解析'),
    subtitle: uiTx('系统解析失败时再用 DNS over HTTPS 试一次；正常解析不受影响'),
    leading: const Icon(Icons.dns),
    setKey: SettingBoxKey.dnsDoh,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('网络直连（关闭后走自解析代理）'),
    subtitle: uiTx('默认直连速度更快；若你的网络下直连不通、只有自解析能访问，可关掉本项改用自解析代理'),
    leading: const Icon(Icons.speed),
    setKey: SettingBoxKey.netDirect,
    defaultVal: true,
    // 切换后立刻重建连接池，不必重启 App 才生效
    onChanged: (_) => Request.resetAdapters(),
  ),
  SwitchModel(
    title: uiTx('评论点赞/点踩按钮交换位置'),
    subtitle: uiTx('交换后：点赞在左，点踩在右（与官方客户端一致）'),
    leading: const Icon(Icons.swap_horiz),
    setKey: SettingBoxKey.swapReplyLikeDislike,
    defaultVal: false,
  ),
  NormalModel(
    title: uiTx('弹幕行高'),
    subtitle: uiTx('默认1.6'),
    leading: const Icon(CustomIcons.dm_settings),
    getTrailing: (theme) => Text(
      Pref.danmakuLineHeight.toString(),
      style: theme.textTheme.titleSmall,
    ),
    onTap: _showDmHeightDialog,
  ),
  SwitchModel(
    title: uiTx('显示视频警告/争议信息'),
    leading: const Icon(Icons.warning_amber_rounded),
    setKey: SettingBoxKey.showArgueMsg,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('显示动态警告/争议信息'),
    leading: const Icon(Icons.warning_amber_rounded),
    setKey: SettingBoxKey.showDynDispute,
    defaultVal: false,
    onChanged: (val) => ItemModulesModel.showDynDispute = val,
  ),
  SwitchModel(
    title: uiTx('分P/合集：倒序播放从首集开始播放'),
    subtitle: uiTx('开启则自动切换为倒序首集，否则保持当前集'),
    leading: const Icon(MdiIcons.sort),
    setKey: SettingBoxKey.reverseFromFirst,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('禁用 SSL 证书验证'),
    subtitle: uiTx('谨慎开启，禁用容易受到中间人攻击'),
    leading: const Icon(Icons.security),
    needReboot: true,
    setKey: SettingBoxKey.badCertificateCallback,
  ),
  SwitchModel(
    title: uiTx('显示继续播放分P提示'),
    leading: const Icon(Icons.local_parking),
    setKey: SettingBoxKey.continuePlayingPart,
    defaultVal: true,
  ),
  NormalModel(
    title: uiTx('评论区过滤设置'),
    leading: const Icon(Icons.comment_outlined),
    getSubtitle: () => uiTx('关键词、用户屏蔽、等级过滤、屏蔽带货评论'),
    onTap: (context, _) => Get.to(() => const ReplySetting()),
  ),
  SwitchModel(
    title: uiTx('使用外部浏览器打开链接'),
    leading: const Icon(Icons.open_in_browser),
    setKey: SettingBoxKey.openInBrowser,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('点击当前页时回顶并刷新'),
    subtitle: uiTx('关闭后保持原有回顶/重复点击刷新行为'),
    leading: const Icon(Icons.vertical_align_top),
    setKey: SettingBoxKey.enableCurrentPageRefresh,
    defaultVal: false,
  ),
  NormalModel(
    title: uiTx('横向滑动阈值'),
    getSubtitle: () => uiTxP('当前:「{0}」，系统默认值: {1}',
        [Pref.touchSlopH, deviceTouchSlop]),
    onTap: _showTouchSlopDialog,
    leading: const Icon(Icons.pan_tool_alt_outlined),
  ),
  NormalModel(
    title: uiTx('刷新指示器高度'),
    leading: const Icon(Icons.height),
    getSubtitle: () =>
        uiTxP('当前指示器高度: {0}, 刷新滑动距离: {1}',
            [Pref.refreshDisplacement, refreshDragExtent]),
    onTap: _showRefreshDialog,
  ),
  SwitchModel(
    title: uiTx('显示会员彩色弹幕'),
    leading: const Icon(MdiIcons.gradientHorizontal),
    setKey: SettingBoxKey.showVipDanmaku,
    defaultVal: true,
  ),
  NormalModel(
    title: uiTx('合并弹幕'),
    getSubtitle: () {
      final enabled = Pref.mergeDanmaku;
      if (!enabled) return uiTx('已关闭');
      final window = Pref.mergeDanmakuWindowSeconds;
      final crossMode = uiTx(Pref.mergeDanmakuCrossMode ? '跨类型' : '同类型');
      final enlarge = Pref.danmakuEnlarge
          ? '放大门槛: ${Pref.danmakuEnlargeThreshold}'
          : '字号放大: 关';
      return '时间窗: ${window}s, $crossMode, $enlarge';
    },
    leading: const Icon(Icons.merge),
    onTap: (context, setState) async {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const DanmakuMergeSettingPage(),
        ),
      );
      setState();
    },
  ),
  SwitchModel(
    title: uiTx('显示热门推荐'),
    subtitle: uiTx('热门页面显示每周必看等推荐内容入口'),
    leading: const Icon(Icons.local_fire_department_outlined),
    setKey: SettingBoxKey.showHotRcmd,
    defaultVal: false,
    needReboot: true,
  ),
  if (kDebugMode || Platform.isAndroid)
    NormalModel(
      title: uiTx('音量均衡'),
      leading: const Icon(Icons.multitrack_audio),
      getSubtitle: () {
        final audioNormalization = AudioNormalization.getTitleFromConfig(
          Pref.audioNormalization,
        );
        String fallback = Pref.fallbackNormalization;
        if (fallback == '0') {
          fallback = '';
        } else {
          fallback =
              '，无参数时:「${AudioNormalization.getTitleFromConfig(fallback)}」';
        }
        return '当前:「$audioNormalization」$fallback';
      },
      onTap: audioNormalization,
    ),
  NormalModel(
    title: uiTx('超分辨率'),
    leading: const Icon(Icons.stay_current_landscape_outlined),
    getSubtitle: () =>
        '当前:「${Pref.superResolutionType.label}」\n默认设置对番剧生效, 其他视频默认关闭\n超分辨率需要启用硬件解码, 若启用硬件解码后仍然不生效, 尝试切换硬件解码器为 auto-copy',
    onTap: _showSuperResolutionDialog,
  ),
  SwitchModel(
    title: uiTx('提前初始化播放器'),
    subtitle: uiTx('相对减少手动播放加载时间'),
    leading: const Icon(Icons.play_circle_outlined),
    setKey: SettingBoxKey.preInitPlayer,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('首页切换页面动画'),
    leading: const Icon(Icons.home_outlined),
    setKey: SettingBoxKey.mainTabBarView,
    defaultVal: false,
    needReboot: true,
  ),
  SwitchModel(
    title: uiTx('搜索建议'),
    leading: const Icon(Icons.search),
    setKey: SettingBoxKey.searchSuggestion,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('记录搜索历史'),
    leading: const Icon(Icons.history),
    setKey: SettingBoxKey.recordSearchHistory,
    defaultVal: true,
  ),
  NormalModel(
    title: uiTx('本地观看记录上限'),
    leading: const Icon(Icons.history_toggle_off),
    getSubtitle: () => uiTxP(
      '未登录时保存在本地的观看记录条数上限，当前：{0} 条',
      [Pref.localHistoryMaxCount],
    ),
    onTap: _showLocalHistoryMaxCountDialog,
  ),
  SwitchModel(
    title: uiTx('展示头像/评论/动态装饰'),
    leading: const Icon(MdiIcons.stickerCircleOutline),
    setKey: SettingBoxKey.showDecorate,
    defaultVal: true,
    onChanged: (value) => PendantAvatar.showDecorate = value,
  ),
  SwitchModel(
    title: uiTx('显示粉丝勋章'),
    leading: const Icon(MdiIcons.medalOutline),
    setKey: SettingBoxKey.showMedal,
    defaultVal: true,
    onChanged: (value) => GlobalData().showMedal = value,
  ),
  SwitchModel(
    title: uiTx('显示缓存按钮'),
    leading: const Icon(Icons.download_outlined),
    setKey: SettingBoxKey.showCacheBtn,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('显示视频推荐理由'),
    subtitle: uiTx('显示首页视频卡片下方的已关注，x万点赞的标签'),
    leading: const Icon(Icons.label_outline),
    setKey: SettingBoxKey.showRcmdReason,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('预览 Live Photo'),
    subtitle: uiTx('开启则以视频形式预览 Live Photo，否则预览静态图片'),
    leading: const Icon(Icons.image_outlined),
    setKey: SettingBoxKey.enableLivePhoto,
    defaultVal: true,
    onChanged: (value) => ImageModel.enableLivePhoto = value,
  ),
  SwitchModel(
    title: uiTx('滑动跳转预览视频缩略图'),
    leading: const Icon(Icons.preview_outlined),
    setKey: SettingBoxKey.showSeekPreview,
    defaultVal: true,
  ),
  NormalModel(
    title: uiTx('高能进度条'),
    leading: const Icon(Icons.show_chart),
    getSubtitle: () =>
        '当前:「${Pref.dmChartSource.label}」\n显示视频弹幕热度趋势；官方无数据时可使用弹幕密度生成',
    onTap: _showDmChartSourceDialog,
  ),
  SwitchModel(
    title: uiTx('记录评论'),
    leading: const Icon(Icons.message_outlined),
    setKey: SettingBoxKey.saveReply,
    defaultVal: true,
    needReboot: true,
  ),
  SwitchModel(
    title: uiTx('发评反诈'),
    subtitle: uiTx('发送评论后检查评论是否可见'),
    leading: const Icon(CustomIcons.shield_reply),
    setKey: SettingBoxKey.enableCommAntifraud,
    defaultVal: false,
  ),
  if (Platform.isAndroid)
    SwitchModel(
      title: uiTx('使用「哔哩发评反诈」检查评论'),
      leading: const Icon(
        FontAwesomeIcons.b,
        size: 22,
      ),
      setKey: SettingBoxKey.biliSendCommAntifraud,
      defaultVal: false,
    ),
  SwitchModel(
    title: uiTx('发布/转发动态反诈'),
    subtitle: uiTx('发布/转发动态后检查动态是否可见'),
    leading: const Icon(CustomIcons.shield_published),
    setKey: SettingBoxKey.enableCreateDynAntifraud,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('屏蔽带货动态'),
    leading: const Icon(CustomIcons.shopping_bag_not_interested),
    setKey: SettingBoxKey.antiGoodsDyn,
    defaultVal: false,
    onChanged: (value) => DynamicsDataModel.antiGoodsDyn = value,
  ),
  SwitchModel(
    title: uiTx('侧滑关闭二级页面'),
    leading: const Icon(CustomIcons.touch_app_rotate_270),
    setKey: SettingBoxKey.slideDismissReplyPage,
    defaultVal: Platform.isIOS,
    onChanged: (value) => CommonSlideMixin.slideDismissReplyPage = value,
  ),
  SwitchModel(
    title: uiTx('启用双指缩小视频'),
    leading: const Icon(Icons.pinch),
    setKey: SettingBoxKey.enableShrinkVideoSize,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('启用双指旋转画面'),
    subtitle: uiTx('双指缩放时可旋转画面，松手自动吸附到直角'),
    leading: const Icon(Icons.rotate_90_degrees_ccw),
    setKey: SettingBoxKey.enablePinchRotate,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('动态/专栏详情页展示底部操作栏'),
    leading: const Icon(Icons.more_horiz),
    setKey: SettingBoxKey.showDynActionBar,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('启用拖拽字幕调整底部边距'),
    leading: const Icon(MdiIcons.dragVariant),
    setKey: SettingBoxKey.enableDragSubtitle,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('展示追番时间表'),
    leading: const Icon(MdiIcons.chartTimelineVariantShimmer),
    setKey: SettingBoxKey.showPgcTimeline,
    defaultVal: true,
    needReboot: true,
  ),
  SwitchModel(
    title: uiTx('静默下载图片'),
    subtitle: uiTx('不显示下载 Loading 弹窗'),
    leading: const Icon(Icons.download_for_offline_outlined),
    setKey: SettingBoxKey.silentDownImg,
    defaultVal: false,
    onChanged: (value) => ImageUtils.silentDownImg = value,
  ),
  SwitchModel(
    title: uiTx('长按/右键显示图片菜单'),
    leading: const Icon(Icons.menu),
    setKey: SettingBoxKey.enableImgMenu,
    defaultVal: false,
    onChanged: (value) => ImageGridView.enableImgMenu = value,
  ),
  SwitchModel(
    setKey: SettingBoxKey.feedBackEnable,
    onChanged: (value) {
      enableFeedback = value;
      feedBack();
    },
    leading: const Icon(Icons.vibration_outlined),
    title: uiTx('震动反馈'),
    subtitle: uiTx('请确定手机设置中已开启震动反馈'),
  ),
  SwitchModel(
    title: uiTx('大家都在搜'),
    subtitle: uiTx('是否展示「大家都在搜」'),
    leading: const Icon(Icons.data_thresholding_outlined),
    setKey: SettingBoxKey.enableHotKey,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('搜索发现'),
    subtitle: uiTx('是否展示「搜索发现」'),
    leading: const Icon(Icons.search_outlined),
    setKey: SettingBoxKey.enableSearchRcmd,
    defaultVal: true,
  ),
  SwitchModel(
    title: uiTx('搜索默认词'),
    subtitle: uiTx('是否展示搜索框默认词'),
    leading: const Icon(Icons.whatshot_outlined),
    setKey: SettingBoxKey.enableSearchWord,
    defaultVal: false,
    onChanged: (val) {
      try {
        final controller = Get.find<HomeController>()..enableSearchWord = val;
        if (val) {
          controller.querySearchDefault();
        } else {
          controller.defaultSearch.value = '';
        }
      } catch (_) {}
    },
  ),
  SwitchModel(
    title: uiTx('快速收藏'),
    subtitle: uiTx('点击设置默认收藏夹\n点按收藏至默认，长按选择文件夹'),
    leading: const Icon(Icons.bookmark_add_outlined),
    setKey: SettingBoxKey.enableQuickFav,
    onTap: _showFavDialog,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('评论区搜索关键词'),
    subtitle: uiTx('展示评论区搜索关键词'),
    leading: const Icon(Icons.search_outlined),
    setKey: SettingBoxKey.enableWordRe,
    defaultVal: false,
    onChanged: (value) => ReplyItemGrpc.enableWordRe = value,
  ),
  SwitchModel(
    title: uiTx('消息页禁用"收到的赞"功能'),
    subtitle: uiTx('禁止打开入口，降低网络社交依赖'),
    leading: const Icon(Icons.beach_access_outlined),
    setKey: SettingBoxKey.disableLikeMsg,
    defaultVal: false,
    onChanged: _onDisableLikeMsgChanged,
  ),
  SwitchModel(
    title: uiTx('默认展示评论区'),
    subtitle: uiTx('在视频详情页默认切换至评论区页（仅Tab型布局）'),
    leading: const Icon(Icons.mode_comment_outlined),
    setKey: SettingBoxKey.defaultShowComment,
    defaultVal: false,
  ),
  SwitchModel(
    title: uiTx('启用HTTP/2'),
    leading: const Icon(Icons.swap_horizontal_circle_outlined),
    setKey: SettingBoxKey.enableHttp2,
    defaultVal: false,
    needReboot: true,
  ),
  NormalModel(
    title: uiTx('连接重试次数'),
    subtitle: uiTx('为0时禁用'),
    leading: const Icon(Icons.repeat),
    onTap: _showReplyCountDialog,
  ),
  NormalModel(
    title: uiTx('连接重试间隔'),
    subtitle: uiTx('实际间隔 = 间隔 * 第x次重试'),
    leading: const Icon(Icons.more_time_outlined),
    onTap: _showReplyDelayDialog,
  ),
  PopupModel(
    title: uiTx('评论展示'),
    leading: const Icon(Icons.whatshot_outlined),
    value: () => Pref.replySortType,
    items: ReplySortType.values.take(2),
    onSelected: (value, setState) => GStorage.setting
        .put(SettingBoxKey.replySortType, value.index)
        .whenComplete(setState),
  ),
  PopupModel(
    title: uiTx('楼中楼评论展示'),
    leading: const Icon(Icons.subdirectory_arrow_right_outlined),
    value: () => Pref.reply2SortType,
    items: ReplySortType.values.take(2),
    onSelected: (value, setState) => GStorage.setting
        .put(SettingBoxKey.reply2SortType, value.index)
        .whenComplete(setState),
  ),
  PopupModel(
    title: uiTx('动态展示'),
    leading: const Icon(Icons.dynamic_feed_rounded),
    value: () => Pref.defaultDynamicType,
    items: DynamicsTabType.values.take(4),
    onSelected: (value, setState) => GStorage.setting
        .put(SettingBoxKey.defaultDynamicType, value.index)
        .whenComplete(setState),
  ),
  SwitchModel(
    title: uiTx('显示动态互动内容'),
    subtitle: uiTx('开启后则在动态卡片底部显示互动内容（如关注的人点赞、热评等）'),
    leading: const Icon(Icons.quickreply_outlined),
    setKey: SettingBoxKey.showDynInteraction,
    defaultVal: true,
    onChanged: (val) => ItemModulesModel.showDynInteraction = val,
  ),
  NormalModel(
    title: uiTx('用户页默认展示TAB'),
    leading: const Icon(Icons.tab),
    getSubtitle: () => '当前优先展示「${Pref.memberTab.title}」',
    onTap: _showMemberTabDialog,
  ),
  SwitchModel(
    title: uiTx('显示UP主页小店TAB'),
    leading: const Icon(Icons.shop_outlined),
    setKey: SettingBoxKey.showMemberShop,
    defaultVal: false,
    onChanged: (value) => MemberTabType.showMemberShop = value,
  ),
  SplitModel(
    normalModel: NormalModel.split(
      title: uiTx('设置代理'),
      subtitle: uiTx('设置代理 host:port'),
      leading: const Icon(Icons.airplane_ticket_outlined),
    ),
    switchModel: const SwitchModel.split(
      defaultVal: false,
      setKey: SettingBoxKey.enableSystemProxy,
      onTap: _showProxyDialog,
    ),
  ),
  NormalModel(
    title: uiTx('最大缓存大小'),
    getSubtitle: () =>
        '当前最大缓存大小: 「${CacheManager.formatSize(Pref.maxCacheSize)}」',
    leading: const Icon(Icons.delete_outlined),
    onTap: _showCacheDialog,
  ),
  SwitchModel(
    title: uiTx('检查更新'),
    subtitle: uiTx('每次启动时检查是否需要更新'),
    leading: const Icon(Icons.system_update_alt),
    setKey: SettingBoxKey.autoUpdate,
    defaultVal: true,
    onChanged: (val) {
      if (val) {
        Update.checkUpdate(false);
      }
    },
  ),
  SwitchModel(
    title: uiTx('检测预发布版本更新'),
    subtitle: uiTx('检查更新时同时包含 pre-release 版本'),
    leading: const Icon(Icons.preview_outlined),
    setKey: SettingBoxKey.preReleaseUpdate,
    defaultVal: false,
  ),
];

Future<void> audioNormalization(
  BuildContext context,
  VoidCallback setState, {
  bool fallback = false,
}) async {
  final key = fallback
      ? SettingBoxKey.fallbackNormalization
      : SettingBoxKey.audioNormalization;
  final res = await showExpressiveDialog<String>(
    context: context,
    builder: (context) {
      String audioNormalization = fallback
          ? Pref.fallbackNormalization
          : Pref.audioNormalization;
      Set<String> values = {
        '0',
        '1',
        if (!fallback) '2',
        audioNormalization,
        '3',
      };
      return SelectDialog<String>(
        title: fallback ? uiTx('服务器无loudnorm配置时使用') : uiTx('音量均衡'),
        toggleable: true,
        value: audioNormalization,
        values: values
            .map(
              (e) => (
                e,
                switch (e) {
                  '0' => AudioNormalization.disable.title,
                  '1' => AudioNormalization.dynaudnorm.title,
                  '2' => AudioNormalization.loudnorm.title,
                  '3' => AudioNormalization.custom.title,
                  _ => e,
                },
              ),
            )
            .toList(),
      );
    },
  );
  if (res != null && context.mounted) {
    if (res == '3') {
      String param = '';
      await showExpressiveDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(uiTx('自定义参数')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Text(uiTx('等同于 --lavfi-complex="[aid1] 参数 [ao]"')),
              TextField(
                autofocus: true,
                onChanged: (value) => param = value,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: Get.back,
              child: Text(uiTx('取消'),
                style: TextStyle(color: ColorScheme.of(context).outline),
              ),
            ),
            TextButton(
              onPressed: () {
                Get.back();
                GStorage.setting.put(key, param);
                if (!fallback &&
                    AudioNormalization.loudnormRegExp.hasMatch(param)) {
                  audioNormalization(context, setState, fallback: true);
                }
                setState();
              },
              child: Text(uiTx('确定')),
            ),
          ],
        ),
      );
    } else {
      GStorage.setting.put(key, res);
      if (res == '2') {
        audioNormalization(context, setState, fallback: true);
      }
      setState();
    }
  }
}

void _showLocalPathDialog(BuildContext context, VoidCallback setState) {
  showExpressiveDialog(
    context: context,
    builder: (context) => SimpleDialog(
      clipBehavior: Clip.hardEdge,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        DialogOption(
          onPressed: () async {
            Get.back();
            final path = await FilePicker.getDirectoryPath();
            if (path == null || path.isEmpty) {
              return;
            }
            await Pref.setDownloadLocalPath(path);
            setState();
            SmartDialog.showToast(uiTx('已设置下载到本地位置'));
          },
          child: Text(uiTx('选择文件夹'), style: const TextStyle(fontSize: 14)),
        ),
        if (Pref.downloadLocalPath != null)
          DialogOption(
            onPressed: () async {
              Get.back();
              await Pref.setDownloadLocalPath(null);
              setState();
            },
            child: Text(uiTx('清除'), style: const TextStyle(fontSize: 14)),
          ),
      ],
    ),
  );
}

void _showDownPathDialog(BuildContext context, VoidCallback setState) {
  showExpressiveDialog(
    context: context,
    builder: (context) => SimpleDialog(
      clipBehavior: Clip.hardEdge,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        DialogOption(
          onPressed: () {
            Get.back();
            Utils.copyText(downloadPath);
          },
          child: Text(uiTx('复制'), style: const TextStyle(fontSize: 14)),
        ),
        DialogOption(
          onPressed: () {
            Get.back();
            final defPath = defDownloadPath;
            if (downloadPath == defPath) return;
            downloadPath = defPath;
            setState();
            Get.find<DownloadService>().initDownloadList();
            GStorage.setting.delete(SettingBoxKey.downloadPath);
          },
          child: Text(uiTx('重置'), style: const TextStyle(fontSize: 14)),
        ),
        DialogOption(
          onPressed: () async {
            Get.back();
            final path = await FilePicker.getDirectoryPath();
            if (path == null || path == downloadPath) return;
            downloadPath = path;
            setState();
            Get.find<DownloadService>().initDownloadList();
            GStorage.setting.put(SettingBoxKey.downloadPath, path);
          },
          child: Text(uiTx('设置新路径'), style: const TextStyle(fontSize: 14)),
        ),
      ],
    ),
  );
}

void _showImageCachePathDialog(BuildContext context, VoidCallback setState) {
  showExpressiveDialog(
    context: context,
    builder: (context) => SimpleDialog(
      clipBehavior: Clip.hardEdge,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        if (Pref.imageCachePath != null)
          DialogOption(
            onPressed: () {
              Get.back();
              Utils.copyText(Pref.imageCachePath!);
            },
            child: Text(uiTx('复制'), style: const TextStyle(fontSize: 14)),
          ),
        DialogOption(
          onPressed: () async {
            Get.back();
            await Pref.setImageCachePath(null);
            setState();
            SmartDialog.showToast(uiTx('已重置，重启应用后生效'));
          },
          child: Text(uiTx('重置为默认'), style: const TextStyle(fontSize: 14)),
        ),
        DialogOption(
          onPressed: () async {
            Get.back();
            final path = await FilePicker.getDirectoryPath();
            if (path == null || path.isEmpty) return;
            await Pref.setImageCachePath(path);
            setState();
            SmartDialog.showToast(uiTx('已设置，重启应用后生效'));
          },
          child: Text(uiTx('设置新路径'), style: const TextStyle(fontSize: 14)),
        ),
      ],
    ),
  );
}

void _showDynDialog(BuildContext context) {
  String dynamicPeriod = Pref.dynamicPeriod.toString();
  showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(uiTx('检查周期')),
      content: TextFormField(
        autofocus: true,
        initialValue: dynamicPeriod,
        keyboardType: TextInputType.number,
        onChanged: (value) => dynamicPeriod = value,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(suffixText: 'min'),
      ),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(uiTx('取消'),
            style: TextStyle(color: ColorScheme.of(context).outline),
          ),
        ),
        TextButton(
          onPressed: () {
            try {
              final val = int.parse(dynamicPeriod);
              Get.back();
              GStorage.setting.put(SettingBoxKey.dynamicPeriod, val);
              Get.find<MainController>().dynamicPeriod = val * 60 * 1000;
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

void _showReplyLengthDialog(BuildContext context, VoidCallback setState) {
  String replyLengthLimit = ReplyItemGrpc.replyLengthLimit.toString();
  showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(uiTx('评论折叠行数')),
      content: TextFormField(
        autofocus: true,
        initialValue: replyLengthLimit,
        keyboardType: TextInputType.number,
        onChanged: (value) => replyLengthLimit = value,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(suffixText: '行'),
      ),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(uiTx('取消'),
            style: TextStyle(color: ColorScheme.of(context).outline),
          ),
        ),
        TextButton(
          onPressed: () async {
            try {
              final val = int.parse(replyLengthLimit);
              Get.back();
              ReplyItemGrpc.replyLengthLimit = val == 0 ? null : val;
              await GStorage.setting.put(SettingBoxKey.replyLengthLimit, val);
              setState();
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

void _showDmHeightDialog(BuildContext context, VoidCallback setState) {
  String danmakuLineHeight = Pref.danmakuLineHeight.toString();
  showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(uiTx('弹幕行高')),
      content: TextFormField(
        autofocus: true,
        initialValue: danmakuLineHeight,
        keyboardType: const .numberWithOptions(decimal: true),
        onChanged: (value) => danmakuLineHeight = value,
        inputFormatters: FilteringText.decimal,
      ),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(uiTx('取消'),
            style: TextStyle(color: ColorScheme.of(context).outline),
          ),
        ),
        TextButton(
          onPressed: () async {
            try {
              final val = max(
                1.0,
                double.parse(danmakuLineHeight).toPrecision(1),
              );
              Get.back();
              await GStorage.setting.put(SettingBoxKey.danmakuLineHeight, val);
              setState();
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

void _showTouchSlopDialog(BuildContext context, VoidCallback setState) {
  String initialValue = Pref.touchSlopH.toString();
  showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(uiTx('横向滑动阈值')),
      content: TextFormField(
        autofocus: true,
        initialValue: initialValue,
        keyboardType: const .numberWithOptions(decimal: true),
        onChanged: (value) => initialValue = value,
        inputFormatters: FilteringText.decimal,
      ),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(uiTx('取消'),
            style: TextStyle(color: ColorScheme.of(context).outline),
          ),
        ),
        TextButton(
          onPressed: () async {
            try {
              final val = double.parse(initialValue);
              Get.back();
              touchSlopH = val;
              await GStorage.setting.put(SettingBoxKey.touchSlopH, val);
              setState();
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

Future<void> _showRefreshDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<double>(
    context: context,
    builder: (context) => SliderDialog(
      title: Text(uiTx('刷新指示器高度')),
      min: 10.0,
      max: 100.0,
      divisions: 9,
      value: Pref.refreshDisplacement,
    ),
  );
  if (res != null) {
    displacement = res;
    await GStorage.setting.put(SettingBoxKey.refreshDisplacement, res);
    if (WidgetsBinding.instance.rootElement case final context?) {
      context.visitChildElements(_visitor);
    }
    setState();
  }
}

void _visitor(Element context) {
  if (!context.mounted) return;
  if (context.widget is RefreshIndicator) {
    context.markNeedsBuild();
  } else {
    context.visitChildren(_visitor);
  }
}

Future<void> _showSuperResolutionDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<SuperResolutionType>(
    context: context,
    builder: (context) => SelectDialog<SuperResolutionType>(
      title: uiTx('超分辨率'),
      value: Pref.superResolutionType,
      values: SuperResolutionType.values.map((e) => (e, e.label)).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(
      SettingBoxKey.superResolutionType,
      res.index,
    );
    setState();
  }
}

Future<void> _showDmChartSourceDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<DmChartSource>(
    context: context,
    builder: (context) => SelectDialog<DmChartSource>(
      title: uiTx('高能进度条'),
      value: Pref.dmChartSource,
      values: DmChartSource.values.map((e) => (e, e.label)).toList(),
      subtitleBuilder: (context, index) => Text(
        DmChartSource.values[index].desc,
        style: TextTheme.of(context).bodySmall,
      ),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.dmChartSource, res.index);
    setState();
  }
}

Future<void> _showFavDialog(BuildContext context) async {
  if (Accounts.main.isLogin) {
    final res = await FavHttp.allFavFolders(Accounts.main.mid);
    if (res case Success(:final response)) {
      final list = response.list;
      if (list == null || list.isEmpty) {
        return;
      }
      final quickFavId = Pref.quickFavId;
      if (!context.mounted) return;
      showExpressiveDialog(
        context: context,
        builder: (context) => AlertDialog(
          clipBehavior: Clip.hardEdge,
          title: Text(uiTx('选择默认收藏夹')),
          contentPadding: const EdgeInsets.only(top: 5, bottom: 18),
          content: SingleChildScrollView(
            child: RadioGroup(
              onChanged: (value) {
                Get.back();
                GStorage.setting.put(SettingBoxKey.quickFavId, value);
                SmartDialog.showToast(uiTx('设置成功'));
              },
              groupValue: quickFavId,
              child: Column(
                children: list
                    .map(
                      (item) => RadioListTile(
                        toggleable: true,
                        dense: true,
                        title: Text(uiTx(item.title)),
                        value: item.id,
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ),
      );
    } else {
      res.toast();
    }
  }
}

Future<void> _showReplyCountDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<double>(
    context: context,
    builder: (context) => SliderDialog(
      title: Text(uiTx('连接重试次数')),
      min: 0,
      max: 8,
      divisions: 8,
      precise: 0,
      value: Pref.retryCount.toDouble(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.retryCount, res.toInt());
    setState();
    SmartDialog.showToast(uiTx('重启生效'));
  }
}

Future<void> _showReplyDelayDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<double>(
    context: context,
    builder: (context) => SliderDialog(
      title: Text(uiTx('连接重试间隔')),
      min: 0,
      max: 1000,
      divisions: 10,
      precise: 0,
      value: Pref.retryDelay.toDouble(),
      suffix: 'ms',
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.retryDelay, res.toInt());
    setState();
    SmartDialog.showToast(uiTx('重启生效'));
  }
}

Future<void> _showMemberTabDialog(
  BuildContext context,
  VoidCallback setState,
) async {
  final res = await showExpressiveDialog<MemberTabType>(
    context: context,
    builder: (context) => SelectDialog<MemberTabType>(
      title: uiTx('用户页默认展示TAB'),
      value: Pref.memberTab,
      values: MemberTabType.values.map((e) => (e, e.title)).toList(),
    ),
  );
  if (res != null) {
    await GStorage.setting.put(SettingBoxKey.memberTab, res.index);
    setState();
  }
}

void _showProxyDialog(BuildContext context) {
  String systemProxyHost = Pref.systemProxyHost;
  String systemProxyPort = Pref.systemProxyPort;

  showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(uiTx('设置代理')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 6),
          TextFormField(
            initialValue: systemProxyHost,
            decoration: InputDecoration(
              isDense: true,
              labelText: uiTx('请输入Host，使用 . 分割'),
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(6)),
              ),
            ),
            onChanged: (e) => systemProxyHost = e,
          ),
          const SizedBox(height: 10),
          TextFormField(
            initialValue: systemProxyPort,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              isDense: true,
              labelText: uiTx('请输入Port'),
              border: const OutlineInputBorder(borderRadius: .all(.circular(6))),
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (e) => systemProxyPort = e,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(uiTx('取消'),
            style: TextStyle(color: ColorScheme.of(context).outline),
          ),
        ),
        TextButton(
          onPressed: () {
            Get.back();
            GStorage.setting.put(
              SettingBoxKey.systemProxyHost,
              systemProxyHost,
            );
            GStorage.setting.put(
              SettingBoxKey.systemProxyPort,
              systemProxyPort,
            );
          },
          child: Text(uiTx('确认')),
        ),
      ],
    ),
  );
}

void _showCacheDialog(BuildContext context, VoidCallback setState) {
  String valueStr = '';
  showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(uiTx('最大缓存大小')),
      content: TextField(
        autofocus: true,
        onChanged: (value) => valueStr = value,
        keyboardType: TextInputType.number,
        inputFormatters: FilteringText.decimal,
        decoration: const InputDecoration(suffixText: 'MB'),
      ),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(uiTx('取消'),
            style: TextStyle(color: ColorScheme.of(context).outline),
          ),
        ),
        TextButton(
          onPressed: () async {
            try {
              final val = num.parse(valueStr);
              Get.back();
              await GStorage.setting.put(
                SettingBoxKey.maxCacheSize,
                val * 1024 * 1024,
              );
              setState();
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

void _showLocalHistoryMaxCountDialog(
  BuildContext context,
  VoidCallback setState,
) {
  String valueStr = Pref.localHistoryMaxCount.toString();
  showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(uiTx('本地观看记录上限')),
      content: TextFormField(
        autofocus: true,
        initialValue: valueStr,
        onChanged: (value) => valueStr = value,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          suffixText: uiTx('条'),
          helperText: uiTxP(
            '默认 {0} 条，调小后会自动清理超出上限的旧记录',
            [Pref.defaultLocalHistoryMaxCount],
          ),
          helperMaxLines: 2,
        ),
      ),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(
            uiTx('取消'),
            style: TextStyle(color: ColorScheme.of(context).outline),
          ),
        ),
        TextButton(
          onPressed: () async {
            final val = int.tryParse(valueStr.trim());
            if (val == null || val <= 0) {
              SmartDialog.showToast(uiTx('请输入大于 0 的整数'));
              return;
            }
            Get.back();
            await GStorage.setting.put(
              SettingBoxKey.localHistoryMaxCount,
              val,
            );
            await LocalHistoryService.trimToLimit(val);
            setState();
          },
          child: Text(uiTx('确定')),
        ),
      ],
    ),
  );
}
