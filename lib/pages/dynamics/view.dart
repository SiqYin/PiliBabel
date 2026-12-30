import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/dynamic/dynamics_type.dart';
import 'package:PiliPlus/models/common/dynamic/up_panel_position.dart';
import 'package:PiliPlus/models/dynamics/up.dart';
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/dynamics/controller.dart';
import 'package:PiliPlus/pages/dynamics/widgets/up_panel.dart';
import 'package:PiliPlus/pages/dynamics_create/view.dart';
import 'package:PiliPlus/pages/dynamics_tab/view.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide DraggableScrollableSheet;

class DynamicsPage extends StatefulWidget {
  const DynamicsPage({super.key});

  @override
  State<DynamicsPage> createState() => _DynamicsPageState();
}

class _DynamicsPageState extends CommonPageState<DynamicsPage>
    with AutomaticKeepAliveClientMixin {
  final _dynamicsController = Get.putOrFind(DynamicsController.new);
  UpPanelPosition get upPanelPosition => _dynamicsController.upPanelPosition;
  late final MainController _mainController = Get.find<MainController>();

  @override
  bool get wantKeepAlive => true;

  Widget _createDynamicBtn(ColorScheme colorScheme, {bool isRight = true}) =>
      Container(
        width: 34,
        height: 34,
        margin: isRight ? const .only(right: 16) : const .only(left: 16),
        child: IconButton(
          tooltip: uiTx('发布动态'),
          style: ButtonStyle(
            padding: const WidgetStatePropertyAll(EdgeInsets.zero),
            backgroundColor: WidgetStatePropertyAll(
              colorScheme.secondaryContainer,
            ),
          ),
          onPressed: () => CreateDynPanel.onCreateDyn(context),
          icon: Icon(
            Icons.add,
            size: 18,
            color: colorScheme.onSecondaryContainer,
          ),
        ),
      );

  Widget upPanelPart(ColorScheme colorScheme) {
    final isTop = upPanelPosition == .top;
    final needBg = upPanelPosition.index > 2;
    return Material(
      type: needBg ? .canvas : .transparency,
      color: needBg ? colorScheme.surface : null,
      child: SizedBox(
        width: isTop ? null : 64,
        height: isTop ? 76 : null,
        child: NotificationListener<ScrollEndNotification>(
          onNotification: (notification) {
            final metrics = notification.metrics;
            if (metrics.pixels >= metrics.maxScrollExtent - 300) {
              _dynamicsController.onLoadMore();
            }
            return false;
          },
          child: Obx(
            () => _buildUpPanel(_dynamicsController.loadingState.value),
          ),
        ),
      ),
    );
  }

  Widget _buildUpPanel(LoadingState<FollowUpModel> upState) {
    return switch (upState) {
      Loading() => const SizedBox.shrink(),
      Success(:final response) => UpPanel(
        upData: response,
        dynamicsController: _dynamicsController,
      ),
      Error() => Center(
        child: IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _dynamicsController.onReload,
        ),
      ),
    };
  }

  bool get checkPage =>
      _mainController.navigationBars[0] != .dynamics &&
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
    final colorScheme = ColorScheme.of(context);
    final isPhoneLandscape = AppLayoutMetrics.isPhoneLandscape(
      MediaQuery.sizeOf(context),
    );
    final effectiveUpPos =
        (isPhoneLandscape && upPanelPosition == UpPanelPosition.top)
        ? UpPanelPosition.leftFixed
        : upPanelPosition;

    Widget? drawer;
    Widget? endDrawer;

    Widget? leading;
    Widget actions;

    Widget child = tabBarView(
      controller: _dynamicsController.tabController,
      children: DynamicsTabType.values
          .map((e) => DynamicsTabPage(dynamicsType: e))
          .toList(),
    );

    switch (effectiveUpPos) {
      case .top:
        child = Column(
          children: [
            upPanelPart(colorScheme),
            Expanded(child: child),
          ],
        );
        actions = _createDynamicBtn(colorScheme);
      case .leftFixed:
        child = Row(
          children: [
            upPanelPart(colorScheme),
            Expanded(child: child),
          ],
        );
        actions = _createDynamicBtn(colorScheme);
      case .rightFixed:
        child = Row(
          children: [
            Expanded(child: child),
            upPanelPart(colorScheme),
          ],
        );
        actions = _createDynamicBtn(colorScheme);
      case .leftDrawer:
        drawer = upPanelPart(colorScheme);
        actions = _createDynamicBtn(colorScheme);
        leading = const DrawerButton();
      case .rightDrawer:
        endDrawer = upPanelPart(colorScheme);
        leading = _createDynamicBtn(colorScheme, isRight: false);
        actions = const EndDrawerButton();
    }

    final topBarHeight = isPhoneLandscape ? 44.0 : 50.0;
    final topBarRow = Row(
      children: [
        ?leading,
        Expanded(
          child: BubbleTabBar(
            isScrollable: true,
            tabAlignment: .start,
            compact: true,
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            controller: _dynamicsController.tabController,
            labelStyle:
                TabBarTheme.of(context).labelStyle
                    ?.copyWith(fontSize: 13) ??
                const TextStyle(fontSize: 13),
            tabs: DynamicsTabType.values
                .map(
                  (e) => Obx(() {
                    UiTranslateService.to.revision.value;
                    return Tab(text: uiTxTight(e.label));
                  }),
                )
                .toList(),
            onTap: (index) {
              if (!_dynamicsController.tabController.indexIsChanging) {
                if (Pref.enableCurrentPageRefresh) {
                  _dynamicsController.toTopAndRefresh();
                } else {
                  _dynamicsController.animateToTop();
                }
              }
            },
            classicTabBarBuilder: (_) => TabBar(
              dividerHeight: 0,
              isScrollable: true,
              tabAlignment: .start,
              dividerColor: Colors.transparent,
              labelColor: colorScheme.primary,
              indicatorColor: colorScheme.primary,
              controller: _dynamicsController.tabController,
              unselectedLabelColor: colorScheme.onSurface,
              labelStyle:
                  TabBarTheme.of(context).labelStyle
                      ?.copyWith(fontSize: 13) ??
                  const TextStyle(fontSize: 13),
              tabs: DynamicsTabType.values
                  .map(
                    (e) => Obx(() {
                      UiTranslateService.to.revision.value;
                      return Tab(text: uiTxTight(e.label));
                    }),
                  )
                  .toList(),
              onTap: (index) {
                if (!_dynamicsController.tabController.indexIsChanging) {
                  if (Pref.enableCurrentPageRefresh) {
                    _dynamicsController.toTopAndRefresh();
                  } else {
                    _dynamicsController.animateToTop();
                  }
                }
              },
            ),
          ),
        ),
        actions,
      ],
    );

    final isExpressive = AppDesignConfig.isExpressive;
    final bodyChild = onBuild(child);
    if (!isExpressive) {
      return Scaffold(
        primary: false,
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.transparent,
        appBar: PreferredSize(
          preferredSize: .fromHeight(topBarHeight),
          child: topBarRow,
        ),
        drawer: drawer,
        endDrawer: endDrawer,
        body: bodyChild,
      );
    }

    final useOverlayTopInset = effectiveUpPos != .top;
    return Scaffold(
      primary: false,
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      drawer: drawer,
      endDrawer: endDrawer,
      body: BackdropGroup(
        child: Stack(
          children: [
            Positioned.fill(
              child: useOverlayTopInset
                  ? GlassOverlayScope(topInset: topBarHeight, child: bodyChild)
                  : Padding(
                      padding: EdgeInsets.only(top: topBarHeight),
                      child: bodyChild,
                    ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: topBarHeight,
              child: GlassSurface(
                tier: GlassTier.standard,
                compact: isPhoneLandscape,
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(
                  color: colorScheme.outlineVariant.withValues(
                    alpha: colorScheme.brightness == Brightness.dark
                        ? 0.16
                        : 0.24,
                  ),
                  width: 0.5,
                ),
                child: topBarRow,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
