import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/custom_height_widget.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/home/home_preview_scope.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/extension/size_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';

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

  @override
  bool get needsCorrection => _homeController.hideTopBar;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = ColorScheme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    Widget tabBar;
    if (_homeController.tabs.length > 1) {
      tabBar = BubbleTabBar(
        controller: _homeController.tabController,
        height: 38,
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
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
    } else {
      tabBar = const SizedBox(height: 6);
    }
    return HomePreviewScope(
      enabled: widget.preview,
      child: Column(
        children: [
          if (!_mainController.useSideBar &&
              MediaQuery.sizeOf(context).isPortrait)
            customAppBar(),
          tabBar,
          Expanded(
            child: onBuild(
              tabBarView(
                controller: _homeController.tabController,
                children: _homeController.tabs.map((e) => e.page).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget customAppBar() {
    const padding = EdgeInsets.fromLTRB(14, 6, 14, 0);
    final child = Row(
      children: [
        searchBar(),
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

  Widget searchBar() {
    return Expanded(
      child: Obx(() {
        final isExpressive = AppDesignConfig.isExpressive;
        final isDark = _colorScheme.brightness == Brightness.dark;
        final borderRadius = isExpressive
            ? AppShapes.pillBorderRadius
            : const BorderRadius.all(Radius.circular(25));
        final useHero =
            isExpressive &&
            !widget.preview &&
            AppDesignConfig.effectiveMotion(context) != AppMotionLevel.off;

        Widget bar = SizedBox(
          height: isExpressive ? 42 : 44,
          child: Material(
            borderRadius: isExpressive ? null : borderRadius,
            color: isExpressive
                ? _colorScheme.surfaceContainerHigh
                : _colorScheme.onSecondaryContainer.withValues(alpha: 0.05),
            shape: isExpressive
                ? RoundedRectangleBorder(
                    borderRadius: borderRadius,
                    side: BorderSide(
                      color: _colorScheme.outlineVariant.withValues(
                        alpha: isDark ? 0.24 : 0.36,
                      ),
                    ),
                  )
                : null,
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
                    child: Obx(
                      () => Text(
                        _homeController.defaultSearch.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: _colorScheme.outline),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                ],
              ),
            ),
          ),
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
}) {
  return Semantics(
    label: "我的",
    child: Obx(
      () {
        if (mainController.accountService.isLogin.value) {
          return Stack(
            clipBehavior: .none,
            children: [
              NetworkImgLayer(
                type: .avatar,
                width: 34,
                height: 34,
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
          );
        }
        return SizedBox(
          width: 38,
          height: 38,
          child: IconButton(
            tooltip: uiTx('点击登录'),
            style: IconButton.styleFrom(
              padding: .zero,
              backgroundColor: colorScheme.onInverseSurface,
            ),
            onPressed: mainController.toMinePage,
            icon: Icon(
              Icons.person_rounded,
              size: 22,
              color: colorScheme.primary,
            ),
          ),
        );
      },
    ),
  );
}

Widget msgBadge(MainController mainController) {
  return Obx(
    () {
      if (mainController.accountService.isLogin.value) {
        final count = mainController.msgUnReadCount.value;
        final isNumBadge = mainController.msgBadgeMode == .number;
        return IconButton(
          tooltip: uiTx('消息'),
          onPressed: () {
            mainController
              ..clearUnreadMsg()
              ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
            Get.toNamed('/whisper');
          },
          icon: Badge(
            isLabelVisible:
                mainController.msgBadgeMode != .hidden && count != null,
            alignment: isNumBadge
                ? const Alignment(0.0, -0.85)
                : const Alignment(1.0, -0.85),
            label: isNumBadge && count != null ? Text(count) : null,
            child: const Icon(Icons.notifications_none),
          ),
        );
      }
      return const SizedBox.shrink();
    },
  );
}
