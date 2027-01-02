import 'dart:async';

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/mine_card_type.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/models_new/fav/fav_folder/list.dart';
import 'package:PiliPlus/models_new/later/list.dart';
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/login/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/pages/mine/widgets/history_card_item.dart';
import 'package:PiliPlus/pages/mine/widgets/item.dart';
import 'package:PiliPlus/pages/mine/widgets/to_view_card_item.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;
import 'package:PiliPlus/services/ui_translate/prewarm_strings.dart';

class MinePage extends StatefulWidget {
  const MinePage({super.key, this.showBackBtn = false});

  final bool showBackBtn;

  @override
  State<MinePage> createState() => _MediaPageState();
}

class _MediaPageState extends CommonPageState<MinePage>
    with AutomaticKeepAliveClientMixin {

  @override
  void initState() {
    super.initState();
    // 「我的」是另一个枢纽页：收藏/历史/稍后再看/设置等二级界面都从这里进，
    // 那些界面的 ⋮ 菜单与确认框是「点开才渲染」，先预热一遍。
    PrewarmStrings.warmCommon();
  }

  final MineController controller = Get.putOrFind(MineController.new);
  late final MainController _mainController = Get.find<MainController>();
  late final List<MineCardType> _mineCards = _loadMineCards();

  static List<MineCardType> _loadMineCards() {
    final List? cache = GStorage.setting.get(SettingBoxKey.mineCardSort);
    if (cache == null || cache.isEmpty) {
      const defaults = [MineCardType.history, MineCardType.fav];
      GStorage.setting.put(
        SettingBoxKey.mineCardSort,
        defaults.map((e) => e.index).toList(),
      );
      return defaults;
    }
    return cache
        .whereType<int>()
        .where((i) => i < MineCardType.values.length)
        .map((i) => MineCardType.values[i])
        .toList();
  }

  @override
  bool get wantKeepAlive => true;

  bool get checkPage =>
      _mainController.navigationBars[0] != NavigationBarType.mine &&
      _mainController.selectedIndex.value == 0;

  @override
  bool onNotificationType1(UserScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType1(notification);
  }

  @override
  bool onNotificationType2(ScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType2(notification);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.secondary;
    final screenSize = MediaQuery.sizeOf(context);
    final isPhoneLandscape = AppLayoutMetrics.isPhoneLandscape(screenSize);
    final bottomPad = AppLayoutMetrics.bottomFeedPadding(screenSize);
    final isExpressive = AppDesignConfig.isExpressive;
    final headerVertPad = isPhoneLandscape ? 4.0 : 10.0;
    final headerOverlayHeight = (isPhoneLandscape ? 38.0 : 42.0) + headerVertPad * 2;
    final listBody = Material(
      type: .transparency,
      child: refreshIndicator(
        key: controller.refreshKey,
        edgeOffset: isExpressive ? headerOverlayHeight : 0.0,
        onRefresh: controller.onRefresh,
        child: onBuild(
          ListView(
            padding: EdgeInsets.only(
              top: isExpressive ? headerOverlayHeight : 0.0,
              bottom: bottomPad,
            ),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
                    if (isPhoneLandscape)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _buildUserInfo(theme, secondary),
                          ),
                          Expanded(
                            flex: 5,
                            child: _buildActions(secondary),
                          ),
                        ],
                      )
                    else ...[
                      _buildUserInfo(theme, secondary),
                      _buildActions(secondary),
                    ],
                    for (final card in _mineCards)
                      switch (card) {
                        MineCardType.history => Obx(
                          () => controller.historyLoadingState.value is Loading
                              ? const SizedBox.shrink()
                              : _buildHistory(theme, secondary),
                        ),
                        MineCardType.fav => Obx(
                          () => controller.loadingState.value is Loading
                              ? const SizedBox.shrink()
                              : _buildFav(theme, secondary),
                        ),
                        MineCardType.toView => Obx(
                          () => controller.toViewLoadingState.value is Loading
                              ? const SizedBox.shrink()
                              : _buildToView(theme, secondary),
                        ),
                      },
                  ],
          ),
        ),
      ),
    );
    if (!isExpressive) {
      return Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: headerVertPad),
            child: _buildHeaderActions,
          ),
          Expanded(child: listBody),
        ],
      );
    }
    return BackdropGroup(
      child: Stack(
        children: [
          Positioned.fill(child: listBody),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GlassSurface(
              tier: GlassTier.standard,
              compact: isPhoneLandscape,
              borderRadius: BorderRadius.zero,
              padding: EdgeInsets.symmetric(vertical: headerVertPad),
              borderSide: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(
                  alpha: theme.colorScheme.brightness == Brightness.dark
                      ? 0.16
                      : 0.24,
                ),
                width: 0.5,
              ),
              child: _buildHeaderActions,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(Color primary) {
    return Obx(() {
      final isExpressive = AppDesignConfig.isExpressive;
      final expandLabel = Pref.videoTitleFull;
      final items = controller.list;
      if (!isExpressive) {
        return Row(
          mainAxisAlignment: .spaceEvenly,
          children: items
              .map(
                (e) => Flexible(
                  child: InkWell(
                    onTap: e.onTap,
                    borderRadius: Style.mdRadius,
                    child: expandLabel
                        ? ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 84,
                              minHeight: 80,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 4,
                              ),
                              child: Column(
                                spacing: 6,
                                mainAxisSize: .min,
                                mainAxisAlignment: .center,
                                children: [
                                  Icon(e.icon, color: primary),
                                  Obx(
                                    () => Text(
                                      uiTx(e.title),
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 72, maxWidth: 104),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                              child: Column(
                                spacing: 6,
                                mainAxisSize: .min,
                                mainAxisAlignment: .center,
                                children: [
                                  Icon(e.icon, color: primary),
                                  Obx(
                                    () => Text(
                                      uiTx(e.title),
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              )
              .toList(),
        );
      }
      final colorScheme = ColorScheme.of(context);
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: IntrinsicHeight(
          child: Row(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items
                .map(
                  (e) => Expanded(
                    child: PressableScale(
                      pressedScale: 0.92,
                      enableHoverLift: false,
                      child: Material(
                        color: colorScheme.surfaceContainerLow,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppShapes.cardRadius,
                          side: BorderSide(
                            color: colorScheme.outlineVariant.withValues(
                              alpha: 0.2,
                            ),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: e.onTap,
                          borderRadius: AppShapes.cardRadius,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: expandLabel ? 10 : 14,
                              horizontal: 4,
                            ),
                            child: Column(
                              spacing: 6,
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(e.icon, color: primary),
                                Obx(
                                  () => Text(
                                    uiTx(e.title),
                                    maxLines: expandLabel ? 2 : 1,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: expandLabel ? 11.5 : 12.5,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      );
    });
  }

  Widget get _buildHeaderActions {
    const iconSize = 22.0;
    const padding = EdgeInsets.all(8);
    const style = ButtonStyle(tapTargetSize: .shrinkWrap);
    return Row(
      spacing: 5,
      mainAxisAlignment: .end,
      children: [
        if (widget.showBackBtn)
          const Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(left: 8),
                child: BackButton(),
              ),
            ),
          ),
        if (!_mainController.hasHome) ...[
          IconButton(
            iconSize: iconSize,
            padding: padding,
            style: style,
            tooltip: uiTx('搜索'),
            onPressed: () => Get.toNamed('/search'),
            icon: const Icon(Icons.search),
          ),
          msgBadge(_mainController),
        ],
        if (GStorage.reply != null)
          IconButton(
            iconSize: iconSize,
            padding: padding,
            style: style,
            tooltip: uiTx('评论记录'),
            onPressed: () => Get.toNamed('/myReply'),
            icon: const Icon(Icons.message_outlined),
          ),
        Obx(
          () {
            final anonymity = MineController.anonymity.value;
            return IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: anonymity ? uiTx('退出无痕模式') : uiTx('进入无痕模式'),
              onPressed: MineController.onChangeAnonymity,
              icon: anonymity
                  ? const Icon(MdiIcons.incognito)
                  : const Icon(MdiIcons.incognitoOff),
            );
          },
        ),
        IconButton(
          iconSize: iconSize,
          padding: padding,
          style: style,
          tooltip: uiTx('切换账号'),
          onPressed: () => LoginPageController.switchAccountDialog(context),
          icon: const Icon(Icons.switch_account_outlined),
        ),
        Obx(
          () {
            return IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: uiTxP('切换至{0}主题', [uiTx(controller.nextThemeType.label)]),
              onPressed: controller.onChangeTheme,
              icon: controller.themeType.value.icon,
            );
          },
        ),
        IconButton(
          iconSize: iconSize,
          padding: padding,
          style: style,
          tooltip: uiTx('设置'),
          onPressed: () => Get.toNamed('/setting', preventDuplicates: false),
          icon: const Icon(Icons.settings_outlined),
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildUserInfo(ThemeData theme, Color secondary) {
    final style = TextStyle(
      fontSize: theme.textTheme.titleMedium!.fontSize,
      fontWeight: theme.bold,
    );
    final labelStyle = theme.textTheme.labelMedium!.copyWith(
      color: theme.colorScheme.outline,
    );
    final coinLabelStyle = TextStyle(
      fontSize: theme.textTheme.labelMedium!.fontSize,
      color: theme.colorScheme.outline,
    );
    final coinValStyle = TextStyle(
      fontSize: theme.textTheme.labelMedium!.fontSize,
      fontWeight: theme.bold,
      color: secondary,
    );
    return Obx(() {
      final userInfo = controller.userInfo.value;
      final levelInfo = userInfo.levelInfo;
      final hasLevel = levelInfo != null;
      final isVip = userInfo.vipStatus != null && userInfo.vipStatus! > 0;
      final userStat = controller.userStat.value;
      return BubbleSurfaceCard(
        margin: const EdgeInsets.fromLTRB(14, 4, 14, 8),
        padding: const EdgeInsets.symmetric(vertical: 14),
        radius: AppShapes.radiusL,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          GestureDetector(
            behavior: .opaque,
            onTap: controller.onLogin,
            onLongPress: () {
              Feedback.forLongPress(context);
              controller.onLogin(true);
            },
            onSecondaryTap: PlatformUtils.isMobile
                ? null
                : () => controller.onLogin(true),
            child: Row(
              mainAxisSize: .min,
              children: [
                const SizedBox(width: 20),
                userInfo.face != null
                    ? Stack(
                        clipBehavior: .none,
                        children: [
                          NetworkImgLayer(
                            src: userInfo.face,
                            type: .avatar,
                            width: 55,
                            height: 55,
                          ),
                          if (isVip)
                            Positioned(
                              right: -1,
                              bottom: -2,
                              child: SvgPicture.asset(
                                Assets.vipIcon,
                                height: 19,
                                semanticsLabel: uiTx("大会员"),
                              ),
                            ),
                        ],
                      )
                    : ClipOval(
                        child: Image.asset(
                          width: 55,
                          height: 55,
                          cacheHeight: 55.cacheSize(context),
                          Assets.avatarPlaceHolder,
                          semanticLabel: uiTx("默认头像"),
                        ),
                      ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: .min,
                    mainAxisAlignment: .center,
                    crossAxisAlignment: .start,
                    children: [
                      Row(
                        spacing: 6,
                        children: [
                          Flexible(
                            child: Text(
                              userInfo.uname ?? uiTx('点击登录'),
                              style: theme.textTheme.titleMedium!.copyWith(
                                height: 1,
                                color: isVip && userInfo.vipType == 2
                                    ? theme.colorScheme.vipColor
                                    : null,
                              ),
                              maxLines: 1,
                              overflow: .ellipsis,
                            ),
                          ),
                          BiliUtils.levelPicture(
                            levelInfo?.currentLevel ?? 0,
                            isSeniorMember: userInfo.isSeniorMember == 1,
                            height: 10,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: uiTx('硬币 '),
                              style: coinLabelStyle,
                            ),
                            TextSpan(
                              text: userInfo.money?.toString() ?? '-',
                              style: coinValStyle,
                            ),
                            TextSpan(
                              text: uiTx("      经验 "),
                              style: coinLabelStyle,
                            ),
                            TextSpan(
                              text: levelInfo?.currentExp?.toString() ?? '-',
                              style: coinValStyle,
                            ),
                            TextSpan(
                              text: "/${levelInfo?.nextExp ?? '-'}",
                              style: coinLabelStyle,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 225),
                        child: LinearProgressIndicator(
                          minHeight: 2.25,
                          value: hasLevel
                              ? levelInfo.currentExp! / levelInfo.nextExp!
                              : 0,
                          backgroundColor: theme.colorScheme.outline.withValues(
                            alpha: 0.4,
                          ),
                          valueColor: AlwaysStoppedAnimation<Color>(secondary),
                          stopIndicatorColor: Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: .spaceEvenly,
            children: [
              _btn(
                count: userStat.dynamicCount,
                countStyle: style,
                name: '动态',
                labelStyle: labelStyle,
                onTap: () => controller.push('memberDynamics'),
              ),
              _btn(
                count: userStat.following,
                countStyle: style,
                name: '关注',
                labelStyle: labelStyle,
                onTap: () => controller.push('follow'),
              ),
              _btn(
                count: userStat.follower,
                countStyle: style,
                name: '粉丝',
                labelStyle: labelStyle,
                onTap: () => controller.push('fan'),
              ),
            ],
          ),
        ],
        ),
      );
    });
  }

  Widget _btn({
    required int? count,
    required TextStyle countStyle,
    required String name,
    required TextStyle? labelStyle,
    required VoidCallback onTap,
  }) {
    final expandLabel = Pref.videoTitleFull;
    return Flexible(
      child: PressableScale(
        pressedScale: 0.92,
        enableHoverLift: false,
        child: InkWell(
          onTap: onTap,
          borderRadius: Style.mdRadius,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: expandLabel ? 104 : 80,
              minHeight: 72,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Column(
                spacing: 4,
                mainAxisSize: .min,
                mainAxisAlignment: .center,
                children: [
                  Text(
                    count?.toString() ?? '-',
                    style: countStyle,
                  ),
                  Obx(
                    () => Text(
                      uiTx(name),
                      maxLines: expandLabel ? 2 : 1,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: labelStyle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _autoRefresh() => Future.delayed(
    const Duration(milliseconds: 150),
    () => controller.onRefresh(isManual: false),
  );

  Widget _buildToView(ThemeData theme, Color secondary) {
    final header = ListTile(
      onTap: () => Get.toNamed('/later'),
      dense: true,
      title: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: uiTx('稍后再看  '),
                style: TextStyle(
                  fontSize: theme.textTheme.titleMedium!.fontSize,
                  fontWeight: theme.bold,
                ),
              ),
              WidgetSpan(
                child: Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: secondary,
                ),
              ),
            ],
          ),
        ),
      ),
      trailing: IconButton(
        tooltip: uiTx('刷新'),
        onPressed: controller.queryToView,
        icon: const Icon(Icons.refresh, size: 20),
      ),
    );
    final body = _buildToViewBody(
      theme,
      secondary,
      controller.toViewLoadingState.value,
    );
    return Obx(() {
      if (AppDesignConfig.isExpressive) {
        return BubbleSurfaceCard(
          margin: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          padding: const EdgeInsets.only(bottom: 10),
          radius: AppShapes.radiusL,
          child: Column(children: [header, body]),
        );
      }
      return Column(
        children: [
          Divider(
            height: 20,
            color: theme.dividerColor.withValues(alpha: 0.1),
          ),
          header,
          body,
        ],
      );
    });
  }

  Widget _buildToViewBody(
    ThemeData theme,
    Color secondary,
    LoadingState loadingState,
  ) {
    return switch (loadingState) {
      Loading() => const SizedBox.shrink(),
      Success(:final response) => Builder(
        builder: (context) {
          final list = response as List?;
          if (list == null || list.isEmpty) {
            return const SizedBox.shrink();
          }
          return SizedBox(
            height: 173,
            child: ListView.separated(
              padding: const EdgeInsets.only(left: 20, top: 10, right: 20),
              itemCount: list.length + 1,
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                if (index == list.length) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 46),
                    child: Center(
                      child: IconButton(
                        tooltip: uiTx('查看更多'),
                        style: ButtonStyle(
                          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                          backgroundColor: WidgetStatePropertyAll(
                            theme.colorScheme.secondaryContainer.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                        onPressed: () => Get.toNamed('/later'),
                        icon: Icon(
                          Icons.arrow_forward_ios,
                          size: 18,
                          color: secondary,
                        ),
                      ),
                    ),
                  );
                }
                return ToViewCardItem(item: list[index] as LaterItemModel);
              },
              separatorBuilder: (_, _) => const SizedBox(width: 14),
            ),
          );
        },
      ),
      Error(:final errMsg) => SizedBox(
        height: 80,
        child: Center(
          child: Text(
            errMsg ?? '',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    };
  }

  Widget _buildHistory(ThemeData theme, Color secondary) {
    final header = ListTile(
      onTap: () => Get.toNamed('/history'),
      dense: true,
      title: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: uiTx('观看记录  '),
                style: TextStyle(
                  fontSize: theme.textTheme.titleMedium!.fontSize,
                  fontWeight: theme.bold,
                ),
              ),
              WidgetSpan(
                child: Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: secondary,
                ),
              ),
            ],
          ),
        ),
      ),
      trailing: IconButton(
        tooltip: uiTx('刷新'),
        onPressed: controller.queryHistory,
        icon: const Icon(Icons.refresh, size: 20),
      ),
    );
    final body = _buildHistoryBody(
      theme,
      secondary,
      controller.historyLoadingState.value,
    );
    return Obx(() {
      if (AppDesignConfig.isExpressive) {
        return BubbleSurfaceCard(
          margin: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          padding: const EdgeInsets.only(bottom: 10),
          radius: AppShapes.radiusL,
          child: Column(children: [header, body]),
        );
      }
      return Column(
        children: [
          Divider(
            height: 20,
            color: theme.dividerColor.withValues(alpha: 0.1),
          ),
          header,
          body,
        ],
      );
    });
  }

  Widget _buildHistoryBody(
    ThemeData theme,
    Color secondary,
    LoadingState loadingState,
  ) {
    return switch (loadingState) {
      Loading() => const SizedBox.shrink(),
      Success(:final response) => Builder(
        builder: (context) {
          final list = response as List?;
          if (list == null || list.isEmpty) {
            return const SizedBox.shrink();
          }
          return SizedBox(
            height: Pref.videoTitleFull ? 189 : 173,
            child: ListView.separated(
              padding: const EdgeInsets.only(left: 20, top: 10, right: 20),
              itemCount: list.length + 1,
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                if (index == list.length) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 46),
                    child: Center(
                      child: IconButton(
                        tooltip: uiTx('查看更多'),
                        style: ButtonStyle(
                          padding: const WidgetStatePropertyAll(
                            EdgeInsets.zero,
                          ),
                          backgroundColor: WidgetStatePropertyAll(
                            theme.colorScheme.secondaryContainer.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                        onPressed: () => Get.toNamed('/history'),
                        icon: Icon(
                          Icons.arrow_forward_ios,
                          size: 18,
                          color: secondary,
                        ),
                      ),
                    ),
                  );
                }
                return HistoryCardItem(item: list[index]);
              },
              separatorBuilder: (_, _) => const SizedBox(width: 14),
            ),
          );
        },
      ),
      Error(:final errMsg) => SizedBox(
        height: 80,
        child: Center(
          child: Text(
            errMsg ?? '',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    };
  }

  Widget _buildFav(ThemeData theme, Color secondary) {
    final header = ListTile(
      onTap: () => Get.toNamed('/fav')?.whenComplete(_autoRefresh),
      dense: true,
      title: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: uiTx('我的收藏  '),
                style: TextStyle(
                  fontSize: theme.textTheme.titleMedium!.fontSize,
                  fontWeight: theme.bold,
                ),
              ),
              if (controller.favFolderCount != null)
                TextSpan(
                  text: "${controller.favFolderCount}  ",
                  style: TextStyle(
                    fontSize: theme.textTheme.titleSmall!.fontSize,
                    color: secondary,
                  ),
                ),
              WidgetSpan(
                child: Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: secondary,
                ),
              ),
            ],
          ),
        ),
      ),
      trailing: IconButton(
        tooltip: uiTx('刷新'),
        onPressed: controller.onRefresh,
        icon: const Icon(Icons.refresh, size: 20),
      ),
    );
    final body = _buildFavBody(theme, secondary, controller.loadingState.value);
    return Obx(() {
      if (AppDesignConfig.isExpressive) {
        return BubbleSurfaceCard(
          margin: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          padding: const EdgeInsets.only(bottom: 10),
          radius: AppShapes.radiusL,
          child: Column(children: [header, body]),
        );
      }
      return Column(
        children: [
          Divider(
            height: 20,
            color: theme.dividerColor.withValues(alpha: 0.1),
          ),
          header,
          body,
        ],
      );
    });
  }

  Widget _buildFavBody(
    ThemeData theme,
    Color secondary,
    LoadingState loadingState,
  ) {
    return switch (loadingState) {
      Loading() => const SizedBox.shrink(),
      Success(:final response) => Builder(
        builder: (context) {
          List<FavFolderInfo>? favFolderList = response.list;
          if (favFolderList == null || favFolderList.isEmpty) {
            return const SizedBox.shrink();
          }
          bool flag = (controller.favFolderCount ?? 0) > favFolderList.length;
          return SizedBox(
            height: 173,
            child: ListView.separated(
              controller: controller.scrollController,
              padding: const .only(left: 20, top: 10, right: 20),
              itemCount: response.list.length + (flag ? 1 : 0),
              itemBuilder: (context, index) {
                if (flag && index == favFolderList.length) {
                  return Padding(
                    padding: const .only(bottom: 46),
                    child: Center(
                      child: IconButton(
                        tooltip: uiTx('查看更多'),
                        style: ButtonStyle(
                          padding: const WidgetStatePropertyAll(.zero),
                          backgroundColor: WidgetStatePropertyAll(
                            theme.colorScheme.secondaryContainer.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                        onPressed: () =>
                            Get.toNamed('/fav')?.whenComplete(_autoRefresh),
                        icon: Icon(
                          Icons.arrow_forward_ios,
                          size: 18,
                          color: secondary,
                        ),
                      ),
                    ),
                  );
                } else {
                  return FavFolderItem(
                    heroTag: Utils.generateRandomString(8),
                    item: response.list[index],
                    onPop: _autoRefresh,
                  );
                }
              },
              scrollDirection: .horizontal,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
            ),
          );
        },
      ),
      Error(:final errMsg) => SizedBox(
        height: 160,
        child: Center(
          child: Text(
            errMsg ?? '',
            textAlign: .center,
          ),
        ),
      ),
    };
  }
}
