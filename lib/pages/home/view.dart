import 'dart:async' show unawaited;
import 'dart:ui' show lerpDouble;

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/custom_height_widget.dart';
import 'package:PiliPlus/common/widgets/draggable_pop_badge.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/grpc/bilibili/app/im/v1.pb.dart' show SessionPageType;
import 'package:PiliPlus/grpc/im.dart';
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/home/home_preview_scope.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.preview = false});

  final bool preview;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends CommonPageState<HomePage>
    with AutomaticKeepAliveClientMixin {
  late ColorScheme _colorScheme;
  final _homeController = Get.putOrFind(HomeController.new);
  final _mainController = Get.find<MainController>();

  bool get _useWideUnifiedTopBar =>
      AppDesignConfig.isExpressive &&
      _mainController.useBottomNav &&
      MediaQuery.sizeOf(context).width >= 600;

  @override
  bool get needsCorrection =>
      !AppDesignConfig.isExpressive &&
      _homeController.hideTopBar &&
      !_useWideUnifiedTopBar;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = ColorScheme.of(context);
  }

  Widget _buildBubbleTabBar({
    EdgeInsetsGeometry margin = const EdgeInsets.fromLTRB(12, 4, 12, 4),
    double height = 38,
  }) {
    if (_homeController.tabs.length <= 1) {
      return const SizedBox(height: 6);
    }
    return BubbleTabBar(
      controller: _homeController.tabController,
      height: height,
      margin: margin,
      isScrollable: true,
      tabAlignment: TabAlignment.center,
      tabs: _homeController.tabs
          .map(
            (e) => Obx(() {
              UiTranslateService.to.revision.value;
              return Tab(text: UiTranslateService.txTight(e.label));
            }),
          )
          .toList(),
      onTap: (_) {
        feedBack();
        if (!_homeController.tabController.indexIsChanging) {
          if (Pref.enableCurrentPageRefresh) {
            _homeController.toTopAndRefresh();
          } else {
            _homeController.animateToTop();
          }
        }
      },
    );
  }

  Widget _circleBubbleShell({required Widget child, double size = 38}) {
    final isPhoneLandscape = AppLayoutMetrics.isPhoneLandscape(
      MediaQuery.sizeOf(context),
    );
    return PressableScale(
      pressedScale: 0.92,
      enableHoverLift: false,
      child: GlassSurface(
        tier: GlassTier.standard,
        compact: isPhoneLandscape,
        shape: BoxShape.circle,
        width: size,
        height: size,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  Widget _avatarBubbleSlot({required double size}) {
    return Obx(() {
      if (_mainController.accountService.isLogin.value) {
        return PressableScale(
          pressedScale: 0.92,
          enableHoverLift: false,
          child: userAvatar(
            colorScheme: _colorScheme,
            mainController: _mainController,
            compact: true,
            size: size,
          ),
        );
      }
      return _circleBubbleShell(
        size: size,
        child: userAvatar(
          colorScheme: _colorScheme,
          mainController: _mainController,
          compact: true,
          size: size,
        ),
      );
    });
  }

  Widget _msgBubbleSlot({required double size}) {
    final inset = size * 0.285;
    return Obx(() {
      final count = _mainController.msgUnReadCount.value;
      final isNumBadge = _mainController.msgBadgeMode == .number;
      return DraggablePopBadge(
        visible:
            _mainController.accountService.isLogin.value &&
            _mainController.msgBadgeMode != .hidden &&
            count != null,
        label: isNumBadge && count != null ? count : null,
        compact: true,
        alignment: Alignment.topRight,
        offset: Offset(-inset, inset),
        onPopped: () {
          _mainController
            ..clearUnreadMsg()
            ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
          unawaited(
            ImGrpc.clearUnread(
              pageType: SessionPageType.SESSION_PAGE_TYPE_HOME,
            ),
          );
        },
        child: _circleBubbleShell(
          size: size,
          child: IconButton(
            tooltip: uiTx('消息'),
            padding: EdgeInsets.zero,
            constraints: BoxConstraints.tightFor(width: size, height: size),
            style: IconButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size(size, size),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () {
              _mainController
                ..clearUnreadMsg()
                ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
              Get.toNamed('/whisper');
            },
            icon: const Icon(Icons.notifications_none, size: 20),
          ),
        ),
      );
    });
  }

  Widget _wideUnifiedTopRow() {
    final screenSize = MediaQuery.sizeOf(context);
    final screenWidth = screenSize.width;
    final isPhoneLandscape = AppLayoutMetrics.isPhoneLandscape(screenSize);
    final circleSize = isPhoneLandscape ? 36.0 : 38.0;
    final rowPadding = isPhoneLandscape
        ? const EdgeInsets.fromLTRB(16, 4, 16, 2)
        : screenWidth >= 900
        ? const EdgeInsets.fromLTRB(28, 6, 24, 4)
        : const EdgeInsets.fromLTRB(20, 6, 16, 4);
    final useHero =
        !widget.preview &&
        AppDesignConfig.effectiveMotion(context) != AppMotionLevel.off;
    final showCloseBtn = PlatformUtils.isDesktop && !Pref.showWindowTitleBar;
    final btnExtent = isPhoneLandscape ? 34.0 : 36.0;
    final compactBtnStyle = IconButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: Size(btnExtent, btnExtent),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final searchBtn = _circleBubbleShell(
      size: circleSize,
      child: IconButton(
        key: const ValueKey('wide_home_search_button'),
        padding: EdgeInsets.zero,
        constraints: BoxConstraints.tightFor(width: btnExtent, height: btnExtent),
        style: compactBtnStyle,
        tooltip: uiTx('搜索'),
        onPressed: () => Get.toNamed(
          '/search',
          parameters: _homeController.enableSearchWord
              ? {'hintText': _homeController.defaultSearch.value}
              : null,
          arguments: useHero ? const {'heroSearchBar': true} : null,
        ),
        icon: Icon(
          Icons.search_outlined,
          size: isPhoneLandscape ? 19 : 20,
          color: _colorScheme.onSurface,
        ),
      ),
    );

    Widget leftActionButtons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 左側三個獨立圓形氣泡小按鈕：頭像 / 消息 / 搜索
        KeyedSubtree(
          key: const ValueKey('wide_home_avatar_button'),
          child: _avatarBubbleSlot(size: circleSize),
        ),
        Obx(() {
          if (!_mainController.accountService.isLogin.value) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(left: 10),
            child: KeyedSubtree(
              key: const ValueKey('wide_home_msg_button'),
              child: _msgBubbleSlot(size: circleSize),
            ),
          );
        }),
        const SizedBox(width: 10),
        useHero
            ? Hero(
                tag: AppShapes.homeSearchBarHeroTag,
                child: Material(
                  type: MaterialType.transparency,
                  child: searchBtn,
                ),
              )
            : searchBtn,
      ],
    );

    final cachedLeftButtons = RepaintBoundary(child: leftActionButtons);
    final cachedTabBar = RepaintBoundary(
      child: _buildBubbleTabBar(
        margin: EdgeInsets.zero,
        height: circleSize,
      ),
    );
    final cachedCloseBtn = showCloseBtn
        ? _circleBubbleShell(
            size: circleSize,
            child: IconButton(
              key: const ValueKey('wide_home_close_button'),
              padding: EdgeInsets.zero,
              constraints: BoxConstraints.tightFor(
                width: btnExtent,
                height: btnExtent,
              ),
              style: compactBtnStyle,
              tooltip: uiTx('关闭窗口'),
              onPressed: windowManager.close,
              icon: Icon(
                Icons.close_rounded,
                size: 19,
                color: _colorScheme.onSurface,
              ),
            ),
          )
        : null;

    Widget buildWideStack({
      required BuildContext context,
      required double progress,
    }) {
      final frame = FloatingBubbleMotion.evaluateWideTopBar(
        progress,
        fullHeight: circleSize,
        reduced:
            AppDesignConfig.effectiveMotion(context) == AppMotionLevel.reduced,
      );
      return LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          return Obx(() {
            final hasMsgButton = _mainController.accountService.isLogin.value;
            final layout = FloatingBubbleMotion.layoutWideTopBar(
              availableWidth: availableWidth,
              circleSize: circleSize,
              hasMsgButton: hasMsgButton,
              hasCloseButton: showCloseBtn,
              collapseT: frame.collapseT,
            );
            return Stack(
              clipBehavior: Clip.none,
              children: [
                if (showCloseBtn)
                  const Positioned.fill(
                    child: DragToMoveArea(child: SizedBox.expand()),
                  ),
                PositionedDirectional(
                  key: const ValueKey('wide_home_tab_slot'),
                  start: layout.tabStartInset,
                  end: layout.tabEndInset,
                  top: 0,
                  bottom: 0,
                  child: Align(
                    alignment: Alignment.center,
                    child: cachedTabBar,
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  child: Visibility(
                    visible: frame.shellOpacity > 0.001,
                    maintainState: true,
                    maintainAnimation: true,
                    maintainSize: true,
                    child: IgnorePointer(
                      ignoring: frame.ignorePointer,
                      child: Transform.translate(
                        offset: Offset(0, frame.dy),
                        child: Transform.scale(
                          scale: frame.scale,
                          alignment: Alignment.topCenter,
                          child: Opacity(
                            opacity: frame.shellOpacity,
                            child: cachedLeftButtons,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (cachedCloseBtn != null)
                  PositionedDirectional(
                    end: 0,
                    top: 0,
                    bottom: 0,
                    child: cachedCloseBtn,
                  ),
              ],
            );
          });
        },
      );
    }

    final Widget wideBarContent =
        (_mainController.hideBottomBar || _homeController.hideTopBar)
        ? FloatingBubbleHideAnimator(
            barOffset: _mainController.barOffset,
            showBottomBar:
                _mainController.showBottomBar ?? _homeController.showTopBar,
            topBarHeight: Style.topBarHeight,
            collapseDurationFull:
                FloatingBubbleMotion.topBarCollapseDurationFull,
            expandDurationFull: FloatingBubbleMotion.topBarExpandDurationFull,
            collapseDurationReduced:
                FloatingBubbleMotion.topBarCollapseDurationReduced,
            expandDurationReduced:
                FloatingBubbleMotion.topBarExpandDurationReduced,
            classicBuilder: (ctx) => buildWideStack(context: ctx, progress: 0.0),
            builder: (ctx, progress) =>
                buildWideStack(context: ctx, progress: progress),
          )
        : buildWideStack(context: context, progress: 0.0);

    return Padding(
      key: const ValueKey('wide_unified_top_row'),
      padding: rowPadding,
      child: SizedBox(height: circleSize, child: wideBarContent),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return HomePreviewScope(
      enabled: widget.preview,
      child: Obx(() {
        final isExpressive = AppDesignConfig.isExpressive;
        final isWideTop = _useWideUnifiedTopBar;
        final screenSize = MediaQuery.sizeOf(context);
        final isPhoneLandscape = AppLayoutMetrics.isPhoneLandscape(screenSize);
        final double topOverlayHeight;
        if (isWideTop) {
          final circleSize = isPhoneLandscape ? 36.0 : 38.0;
          final verticalPad = isPhoneLandscape ? 6.0 : 10.0;
          topOverlayHeight = circleSize + verticalPad;
        } else {
          topOverlayHeight =
              (_mainController.useBottomNav ? Style.topBarHeight : 0.0) +
              (_homeController.tabs.length > 1 ? 46.0 : 6.0);
        }

        final topBarWidget = isWideTop
            ? _wideUnifiedTopRow()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_mainController.useBottomNav) customAppBar(),
                  _buildBubbleTabBar(),
                ],
              );

        final tabsContent = onBuild(
          tabBarView(
            controller: _homeController.tabController,
            children: _homeController.tabs.map((e) => e.page).toList(),
          ),
        );

        if (!isExpressive) {
          return Column(
            children: [
              topBarWidget,
              Expanded(child: tabsContent),
            ],
          );
        }

        return BackdropGroup(
          child: Stack(
            children: [
              Positioned.fill(
                child: GlassOverlayScope(
                  topInset: topOverlayHeight,
                  child: tabsContent,
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: topBarWidget,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildMorphingTopRow(
    BuildContext context, {
    required FloatingTopBarFrame frame,
    required double circleSize,
    required Widget msgSlotChild,
    required Widget avatarSlotChild,
    required Widget searchIconChild,
    required Widget searchHintChild,
  }) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final hasMsgButton = _mainController.accountService.isLogin.value;
    final useHero =
        AppDesignConfig.isExpressive &&
        !widget.preview &&
        AppDesignConfig.effectiveMotion(context) != AppMotionLevel.off;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width - 28.0;
        final pos = FloatingBubbleMotion.layoutTopBarButtons(
          availableWidth: availableWidth,
          circleSize: circleSize,
          hasMsgButton: hasMsgButton,
          searchShrinkT: frame.searchShrinkT,
          mergeT: frame.mergeT,
          collapseT: frame.collapseT,
          isRtl: isRtl,
        );
        final searchPill = _buildMorphingSearchPill(
          searchWidth: pos.searchWidth,
          searchShrinkT: frame.searchShrinkT,
          contentReveal: frame.contentReveal,
          circleSize: circleSize,
          useHero: useHero,
          iconChild: searchIconChild,
          hintChild: searchHintChild,
        );

        return SizedBox(
          height: circleSize,
          width: availableWidth,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                key: const ValueKey('portrait_home_search_slot'),
                left: pos.searchLeft,
                top: 0,
                width: pos.searchWidth,
                height: circleSize,
                child: searchPill,
              ),
              if (hasMsgButton)
                Positioned(
                  key: const ValueKey('portrait_home_msg_slot'),
                  left: pos.msgLeft,
                  top: 0,
                  width: circleSize,
                  height: circleSize,
                  child: msgSlotChild,
                ),
              Positioned(
                key: const ValueKey('portrait_home_avatar_slot'),
                left: pos.avatarLeft,
                top: 0,
                width: circleSize,
                height: circleSize,
                child: avatarSlotChild,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMorphingSearchPill({
    required double searchWidth,
    required double searchShrinkT,
    required double contentReveal,
    required double circleSize,
    required bool useHero,
    required Widget iconChild,
    required Widget hintChild,
  }) {
    const borderRadius = AppShapes.pillBorderRadius;
    const iconSize = 22.0;
    final leftPad = lerpDouble(
      14.0,
      (circleSize - iconSize) / 2.0,
      searchShrinkT,
    )!;
    final hintShiftX = lerpDouble(0.0, -10.0, 1.0 - contentReveal)!;
    final hintWidth = (searchWidth - 58.0).clamp(0.0, double.infinity);

    final innerStack = Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: borderRadius,
        splashColor: _colorScheme.primaryContainer.withValues(alpha: 0.3),
        onTap: () => Get.toNamed(
          '/search',
          parameters: _homeController.enableSearchWord
              ? {'hintText': _homeController.defaultSearch.value}
              : null,
          arguments: useHero ? const {'heroSearchBar': true} : null,
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              PositionedDirectional(
                start: leftPad,
                top: 0,
                bottom: 0,
                child: Center(child: iconChild),
              ),
              PositionedDirectional(
                start: 46,
                top: 0,
                bottom: 0,
                width: hintWidth,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: contentReveal,
                    child: Transform.translate(
                      offset: Offset(hintShiftX, 0),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: hintChild,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    Widget bar = GlassSurface(
      tier: GlassTier.standard,
      height: circleSize,
      borderRadius: borderRadius,
      child: innerStack,
    );

    bar = PressableScale(
      pressedScale: 0.96,
      enableHoverLift: false,
      child: bar,
    );
    if (useHero) {
      bar = Hero(
        tag: AppShapes.homeSearchBarHeroTag,
        child: Material(type: MaterialType.transparency, child: bar),
      );
    }
    return bar;
  }

  Widget customAppBar() {
    const padding = EdgeInsets.fromLTRB(14, 6, 14, 0);
    const circleSize = 42.0;
    Widget buildRow({double contentReveal = 1.0}) => Row(
      children: [
        searchBar(contentReveal: contentReveal),
        const SizedBox(width: 4),
        PressableScale(
          pressedScale: 0.92,
          enableHoverLift: false,
          child: msgBadge(_mainController),
        ),
        const SizedBox(width: 8),
        PressableScale(
          pressedScale: 0.92,
          enableHoverLift: false,
          child: userAvatar(
            colorScheme: _colorScheme,
            mainController: _mainController,
          ),
        ),
      ],
    );
    Widget classicBar() {
      final child = buildRow();
      if (_homeController.hideTopBar) {
        if (_mainController.barOffset case final barOffset?) {
          return Obx(
            () {
              final offset = barOffset.value;
              return CustomHeightWidget(
                offset: Offset(0, -offset),
                height: Style.topBarHeight - offset,
                child: Padding(
                  padding: padding,
                  child: child,
                ),
              );
            },
          );
        }
        if (_homeController.showTopBar case final showTopBar?) {
          final bar = Container(
            height: Style.topBarHeight,
            padding: padding,
            child: child,
          );
          return Obx(() {
            final showSearchBar = showTopBar.value;
            return AnimatedOpacity(
              opacity: showSearchBar ? 1 : 0,
              duration: const Duration(milliseconds: 300),
              child: ClipRect(
                child: AnimatedAlign(
                  alignment: Alignment.bottomCenter,
                  curve: Curves.easeInOutCubicEmphasized,
                  duration: const Duration(milliseconds: 500),
                  heightFactor: showSearchBar ? 1 : 0,
                  child: bar,
                ),
              ),
            );
          });
        }
      }
      return Container(
        height: Style.topBarHeight,
        padding: padding,
        child: child,
      );
    }

    final msgSlotChild = RepaintBoundary(
      child: _msgBubbleSlot(size: circleSize),
    );
    final avatarSlotChild = RepaintBoundary(
      child: _avatarBubbleSlot(size: circleSize),
    );
    final searchIconChild = RepaintBoundary(
      child: Icon(
        Icons.search_outlined,
        size: 22.0,
        color: _colorScheme.onSecondaryContainer,
        semanticLabel: uiTx('搜索'),
      ),
    );
    final searchHintChild = RepaintBoundary(
      child: Obx(
        () => Text(
          _homeController.defaultSearch.value,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: _colorScheme.outline),
        ),
      ),
    );

    final shouldSyncHide =
        _homeController.hideTopBar || _mainController.hideBottomBar;
    if (shouldSyncHide &&
        (_mainController.barOffset != null ||
            _mainController.showBottomBar != null ||
            _homeController.showTopBar != null)) {
      return FloatingBubbleHideAnimator(
        barOffset: _mainController.barOffset,
        showBottomBar:
            _mainController.showBottomBar ?? _homeController.showTopBar,
        topBarHeight: Style.topBarHeight,
        collapseDurationFull: FloatingBubbleMotion.topBarCollapseDurationFull,
        expandDurationFull: FloatingBubbleMotion.topBarExpandDurationFull,
        collapseDurationReduced:
            FloatingBubbleMotion.topBarCollapseDurationReduced,
        expandDurationReduced:
            FloatingBubbleMotion.topBarExpandDurationReduced,
        classicBuilder: (_) => classicBar(),
        builder: (context, progress) {
          final frame = FloatingBubbleMotion.evaluateTopBar(
            progress,
            fullHeight: Style.topBarHeight,
            reduced:
                AppDesignConfig.effectiveMotion(context) ==
                AppMotionLevel.reduced,
          );
          return SizedBox(
            height: frame.slotHeight,
            child: OverflowBox(
              minHeight: 0,
              maxHeight: Style.topBarHeight,
              alignment: Alignment.topCenter,
              child: Visibility(
                visible: frame.shellOpacity > 0.001,
                maintainState: true,
                maintainAnimation: true,
                maintainSize: false,
                child: IgnorePointer(
                  ignoring: frame.ignorePointer,
                  child: Transform.translate(
                    offset: Offset(0, frame.dy),
                    child: Transform.scale(
                      scale: frame.clusterScale,
                      alignment: Alignment.topCenter,
                      child: Opacity(
                        opacity: frame.shellOpacity,
                        child: Padding(
                          padding: padding,
                          child: Obx(
                            () => _buildMorphingTopRow(
                              context,
                              frame: frame,
                              circleSize: circleSize,
                              msgSlotChild: msgSlotChild,
                              avatarSlotChild: avatarSlotChild,
                              searchIconChild: searchIconChild,
                              searchHintChild: searchHintChild,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }
    if (AppDesignConfig.isExpressive) {
      return Container(
        height: Style.topBarHeight,
        padding: padding,
        alignment: Alignment.center,
        child: Obx(
          () => _buildMorphingTopRow(
            context,
            frame: FloatingBubbleMotion.evaluateTopBar(
              0.0,
              fullHeight: Style.topBarHeight,
            ),
            circleSize: circleSize,
            msgSlotChild: msgSlotChild,
            avatarSlotChild: avatarSlotChild,
            searchIconChild: searchIconChild,
            searchHintChild: searchHintChild,
          ),
        ),
      );
    }
    return classicBar();
  }

  Widget searchBar({double contentReveal = 1.0}) {
    return Expanded(
      child: Obx(() {
        final isExpressive = AppDesignConfig.isExpressive;
        final borderRadius = isExpressive
            ? AppShapes.pillBorderRadius
            : const BorderRadius.all(Radius.circular(25));
        final useHero =
            isExpressive &&
            !widget.preview &&
            AppDesignConfig.effectiveMotion(context) != AppMotionLevel.off;

        final innerRow = Material(
          type: isExpressive ? MaterialType.transparency : MaterialType.canvas,
          borderRadius: isExpressive ? null : borderRadius,
          color: isExpressive
              ? null
              : _colorScheme.onSecondaryContainer.withValues(alpha: 0.05),
          child: InkWell(
            borderRadius: borderRadius,
            splashColor: _colorScheme.primaryContainer.withValues(
              alpha: 0.3,
            ),
            onTap: () => Get.toNamed(
              '/search',
              parameters: _homeController.enableSearchWord
                  ? {'hintText': _homeController.defaultSearch.value}
                  : null,
              arguments: useHero ? const {'heroSearchBar': true} : null,
            ),
            child: Row(
              children: [
                const SizedBox(width: 14),
                Icon(
                  Icons.search_outlined,
                  color: _colorScheme.onSecondaryContainer,
                  semanticLabel: uiTx('搜索'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Opacity(
                    opacity: contentReveal,
                    child: Obx(
                      () => Text(
                        _homeController.defaultSearch.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: _colorScheme.outline),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
              ],
            ),
          ),
        );

        Widget bar = isExpressive
            ? GlassSurface(
                tier: GlassTier.standard,
                height: 42,
                borderRadius: borderRadius,
                child: innerRow,
              )
            : SizedBox(
                height: 44,
                child: innerRow,
              );

        if (isExpressive) {
          bar = PressableScale(
            pressedScale: 0.98,
            enableHoverLift: false,
            child: bar,
          );
        }
        if (useHero) {
          bar = Hero(
            tag: AppShapes.homeSearchBarHeroTag,
            child: Material(type: MaterialType.transparency, child: bar),
          );
        }
        return bar;
      }),
    );
  }
}

Widget userAvatar({
  required ColorScheme colorScheme,
  required MainController mainController,
  bool compact = false,
  double? size,
}) {
  return Semantics(
    label: uiTx('我的'),
    child: Obx(
      () {
        if (mainController.accountService.isLogin.value) {
          final avatarSize = size ?? 34.0;
          return SizedBox(
            width: avatarSize,
            height: avatarSize,
            child: Stack(
              clipBehavior: .none,
              children: [
                NetworkImgLayer(
                  type: .avatar,
                  width: avatarSize,
                  height: avatarSize,
                  src: mainController.accountService.face.value,
                ),
                Positioned.fill(
                  child: Material(
                    type: .transparency,
                    child: InkWell(
                      onTap: mainController.toMinePage,
                      splashColor: colorScheme.primaryContainer.withValues(
                        alpha: 0.3,
                      ),
                      customBorder: const CircleBorder(),
                    ),
                  ),
                ),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Obx(
                    () => MineController.anonymity.value
                        ? IgnorePointer(
                            child: Container(
                              padding: const .all(2),
                              decoration: BoxDecoration(
                                shape: .circle,
                                color: colorScheme.secondaryContainer,
                              ),
                              child: Icon(
                                size: 14,
                                MdiIcons.incognito,
                                color: colorScheme.onSecondaryContainer,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          );
        }
        final btnSize = size ?? (compact ? 36.0 : 38.0);
        return SizedBox(
          width: btnSize,
          height: btnSize,
          child: IconButton(
            tooltip: uiTx('点击登录'),
            padding: compact ? EdgeInsets.zero : null,
            constraints: compact
                ? BoxConstraints.tightFor(width: btnSize, height: btnSize)
                : null,
            style: IconButton.styleFrom(
              padding: .zero,
              minimumSize: compact ? Size(btnSize, btnSize) : null,
              tapTargetSize: compact ? MaterialTapTargetSize.shrinkWrap : null,
              backgroundColor: compact ? null : colorScheme.onInverseSurface,
            ),
            onPressed: mainController.toMinePage,
            icon: Icon(
              Icons.person_rounded,
              size: compact ? 20 : 22,
              color: colorScheme.primary,
            ),
          ),
        );
      },
    ),
  );
}

Widget msgBadge(MainController mainController, {bool compact = false}) {
  return Obx(
    () {
      if (mainController.accountService.isLogin.value) {
        final count = mainController.msgUnReadCount.value;
        final isNumBadge = mainController.msgBadgeMode == .number;
        return DraggablePopBadge(
          visible: mainController.msgBadgeMode != .hidden && count != null,
          label: isNumBadge && count != null ? count : null,
          compact: compact,
          alignment: Alignment.topRight,
          offset: compact ? const Offset(-10, 10) : const Offset(-13, 13),
          onPopped: () {
            mainController
              ..clearUnreadMsg()
              ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
            unawaited(
              ImGrpc.clearUnread(
                pageType: SessionPageType.SESSION_PAGE_TYPE_HOME,
              ),
            );
          },
          child: IconButton(
            tooltip: uiTx('消息'),
            padding: compact ? EdgeInsets.zero : null,
            constraints: compact
                ? const BoxConstraints.tightFor(width: 36, height: 36)
                : null,
            style: compact
                ? IconButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(36, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  )
                : null,
            onPressed: () {
              mainController
                ..clearUnreadMsg()
                ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
              Get.toNamed('/whisper');
            },
            icon: Icon(
              Icons.notifications_none,
              size: compact ? 20 : null,
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    },
  );
}
