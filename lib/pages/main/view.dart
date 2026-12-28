import 'dart:io';

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliPlus/common/widgets/flutter/pop_scope.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/main_layout.dart';
import 'package:PiliPlus/common/widgets/route_aware_mixin.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_status.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/android/android_helper.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/extension/context_ext.dart';
import 'package:PiliPlus/utils/update.dart';
import 'package:PiliPlus/utils/extension/size_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/mobile_observer.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:win32/win32.dart' as kernel32;
import 'package:window_manager/window_manager.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends PopScopeState<MainApp>
    with
        RouteAware,
        RouteAwareMixin,
        WidgetsBindingObserver,
        WindowListener,
        TrayListener {
  final _mainController = Get.put(MainController());
  late final _setting = GStorage.setting;
  late EdgeInsets _padding;
  late ColorScheme _colorScheme;
  Brightness? _brightness;

  @override
  bool get initCanPop => false;

  @override
  void initState() {
    super.initState();
    addObserverMobile(this);
    if (Platform.isMacOS) {
      HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    }
    if (PlatformUtils.isDesktop) {
      windowManager
        ..addListener(this)
        ..setPreventClose(true);
      if (_mainController.showTrayIcon) {
        trayManager.addListener(this);
        _handleTray();
      }
    } else {
      // FlutterSmartDialog throws
      PiliScheme.init();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.viewPaddingOf(context);
    _colorScheme = ColorScheme.of(context);
    final brightness = _colorScheme.brightness;
    NetworkImgLayer.reduce =
        NetworkImgLayer.reduceLuxColor != null && brightness.isDark;
    if (PlatformUtils.isDesktop) {
      if (_brightness != brightness) {
        _brightness = brightness;
        windowManager.setBrightness(brightness);
      }
    }
    if (!_mainController.useSideBar) {
      final size = MediaQuery.sizeOf(context);
      if (Pref.autoSideBar) {
        // 竖栏还要求高度放得下：手机横屏常常只有 360~420 逻辑像素高，
        // 一排导航项加头部会直接溢出，此时仍走底部导航。
        final tooShort = PlatformUtils.isMobile && size.height < 480;
        _mainController.useBottomNav =
            size.width < Pref.sideBarThreshold || tooShort;
      } else {
        _mainController.useBottomNav = size.isPortrait;
      }
    }
  }

  @override
  void didPopNext() {
    addObserverMobile(this);
    _mainController
      ..checkUnreadDynamic()
      ..checkDefaultSearch(true)
      ..checkUnread(_mainController.useBottomNav);
    super.didPopNext();
  }

  @override
  void didPushNext() {
    removeObserverMobile(this);
    super.didPushNext();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _mainController
        ..checkUnreadDynamic()
        ..checkDefaultSearch(true)
        ..checkUnread(_mainController.useBottomNav);
      // 回前台再检查更新（update.dart 内 30 分钟节流 + 同版本去重），
      // 解决「常驻不重启就一直收不到新版本推送」。
      Update.checkUpdate();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      if (Get.isRegistered<UiTranslateService>()) {
        UiTranslateService.to.flushPersistIfDirty();
      }
    }
  }

  @override
  void dispose() {
    if (Platform.isMacOS) {
      HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    }
    if (PlatformUtils.isDesktop) {
      trayManager.removeListener(this);
      windowManager.removeListener(this);
    }
    removeObserverMobile(this);
    PiliScheme.listener?.cancel();
    GStorage.close();
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    return event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.keyR &&
        HardwareKeyboard.instance.isMetaPressed &&
        _mainController.refreshRecommendations();
  }

  @override
  void onWindowMaximize() {
    _setting.put(SettingBoxKey.isWindowMaximized, true);
  }

  @override
  void onWindowUnmaximize() {
    _setting.put(SettingBoxKey.isWindowMaximized, false);
  }

  @override
  Future<void> onWindowMoved() async {
    if (PlPlayerController.instance?.isDesktopPip ?? false) {
      return;
    }
    if (await windowManager.isFullScreen() ||
        await windowManager.isMaximized()) {
      return;
    }
    final Offset offset = await windowManager.getPosition();
    _setting.put(SettingBoxKey.windowPosition, [offset.dx, offset.dy]);
  }

  @override
  Future<void> onWindowResized() async {
    if (PlPlayerController.instance?.isDesktopPip ?? false) {
      return;
    }
    if (await windowManager.isFullScreen() ||
        await windowManager.isMaximized()) {
      return;
    }
    final Rect bounds = await windowManager.getBounds();
    _setting.putAll({
      SettingBoxKey.windowSize: [bounds.width, bounds.height],
      SettingBoxKey.windowPosition: [bounds.left, bounds.top],
    });
  }

  @override
  void onWindowClose() {
    if (_mainController.showTrayIcon && _mainController.minimizeOnExit) {
      _hide();
      _onHideWindow();
    } else {
      _onClose();
    }
  }

  Future<void> _onClose() async {
    await GStorage.compact();
    await GStorage.close();
    await trayManager.destroy();
    if (Platform.isWindows) {
      // flutter_inappwebview
      // 6.2.0-beta.2+ https://github.com/pichillilorenzo/flutter_inappwebview/issues/2482
      // 6.1.5 https://github.com/pichillilorenzo/flutter_inappwebview/issues/2512#issuecomment-3031039587
      final hProcess = kernel32.GetCurrentProcess();
      kernel32.TerminateProcess(hProcess, 0);
    } else {
      exit(0);
    }
  }

  @override
  void onWindowMinimize() {
    _onHideWindow();
  }

  @override
  void onWindowRestore() {
    _onShowWindow();
  }

  void _onHideWindow() {
    if (_mainController.pauseOnMinimize) {
      if (PlPlayerController.instance case final player?) {
        if (_mainController.isPlaying = player.playerStatus.isPlaying) {
          player.pause();
        }
      } else {
        _mainController.isPlaying = false;
      }
    }
  }

  void _onShowWindow() {
    if (_mainController.pauseOnMinimize && _mainController.isPlaying) {
      PlPlayerController.instance?.play();
    }
  }

  double? _opacity;

  Future<void>? _setOpacity(double opacity) {
    if (Platform.isWindows && _opacity != opacity) {
      _opacity = opacity;
      return windowManager.setOpacity(opacity);
    }
    return null;
  }

  @override
  Future<void>? onWindowFocus() {
    return _setOpacity(1.0);
  }

  /// https://github.com/leanflutter/window_manager/issues/571
  Future<void> _hide() async {
    await _setOpacity(0.0);
    await windowManager.hide();
  }

  Future<void> _show() {
    return windowManager.show();
  }

  @override
  Future<void> onTrayIconMouseDown() async {
    if (await windowManager.isVisible()) {
      _onHideWindow();
      _hide();
    } else {
      _onShowWindow();
      _show();
    }
  }

  @override
  Future<void> onTrayIconRightMouseDown() async {
    // ignore: deprecated_member_use
    trayManager.popUpContextMenu(bringAppToFront: true);
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'show':
        _show();
      case 'exit':
        _onClose();
    }
  }

  Future<void> _handleTray() async {
    if (Platform.isWindows) {
      await trayManager.setIcon(Assets.logoIco);
    } else {
      await trayManager.setIcon(Assets.logoLarge);
    }
    if (!Platform.isLinux) {
      await trayManager.setToolTip(Constants.appName);
    }

    Menu trayMenu = Menu(
      items: [
        MenuItem(key: 'show', label: uiTx('显示窗口')),
        MenuItem.separator(),
        MenuItem(key: 'exit', label: uiTxP('退出 {0}', [Constants.appName])),
      ],
    );
    await trayManager.setContextMenu(trayMenu);
  }

  @pragma('vm:prefer-inline')
  static void _onBack() {
    if (Platform.isAndroid) {
      PiliAndroidHelper.back();
    }
  }

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (_mainController.directExitOnBack) {
      _onBack();
    } else {
      if (_mainController.selectedIndex.value != 0) {
        _mainController
          ..setIndex(0)
          ..barOffset?.value = 0.0
          ..showBottomBar?.value = true
          ..setSearchBar();
      } else {
        _onBack();
      }
    }
  }

  Widget? get _bottomNav {
    Widget? bottomNav;
    if (_mainController.navigationBars.length > 1) {
      if (_mainController.floatingNavBar) {
        Widget buildFloatingNav(double collapseProgress) => Obx(
          () => FloatingNavigationBar(
            onDestinationSelected: _mainController.setIndex,
            selectedIndex: _mainController.selectedIndex.value,
            collapseProgress: collapseProgress,
            destinations: _mainController.navigationBars
                .map(
                  (e) => FloatingNavigationDestination(
                    label: UiTranslateService.txTight(e.label),
                    icon: _buildIcon(type: e),
                    selectedIcon: _buildIcon(type: e, selected: true),
                  ),
                )
                .toList(),
          ),
        );
        if (_mainController.hideBottomBar) {
          return FloatingBubbleHideAnimator(
            barOffset: _mainController.barOffset,
            showBottomBar: _mainController.showBottomBar,
            topBarHeight: Style.topBarHeight,
            builder: (context, progress) => buildFloatingNav(progress),
            classicBuilder: (context) {
              final classicBar = buildFloatingNav(0.0);
              if (_mainController.barOffset case final barOffset?) {
                return Obx(
                  () => FractionalTranslation(
                    translation: Offset(
                      0.0,
                      barOffset.value / Style.topBarHeight,
                    ),
                    child: classicBar,
                  ),
                );
              }
              if (_mainController.showBottomBar case final showBottomBar?) {
                return Obx(
                  () => AnimatedSlide(
                    curve: Curves.easeInOutCubicEmphasized,
                    duration: const Duration(milliseconds: 500),
                    offset: Offset(0, showBottomBar.value ? 0 : 1),
                    child: classicBar,
                  ),
                );
              }
              return classicBar;
            },
          );
        }
        return buildFloatingNav(0.0);
      } else if (_mainController.enableMYBar) {
        bottomNav = Obx(
          () => NavigationBar(
            maintainBottomViewPadding: true,
            onDestinationSelected: _mainController.setIndex,
            selectedIndex: _mainController.selectedIndex.value,
            destinations: _mainController.navigationBars
                .map(
                  (e) => NavigationDestination(
                    label: UiTranslateService.txTight(e.label),
                    icon: _buildIcon(type: e),
                    selectedIcon: _buildIcon(type: e, selected: true),
                  ),
                )
                .toList(),
          ),
        );
      } else {
        bottomNav = Obx(
          () => BottomNavigationBar(
            currentIndex: _mainController.selectedIndex.value,
            onTap: _mainController.setIndex,
            iconSize: 16,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            type: .fixed,
            items: _mainController.navigationBars
                .map(
                  (e) => BottomNavigationBarItem(
                    label: UiTranslateService.txTight(e.label),
                    icon: _buildIcon(type: e),
                    activeIcon: _buildIcon(type: e, selected: true),
                  ),
                )
                .toList(),
          ),
        );
      }

      if (_mainController.hideBottomBar) {
        if (_mainController.barOffset case final barOffset?) {
          return Obx(
            () => FractionalTranslation(
              translation: Offset(
                0.0,
                barOffset.value / Style.topBarHeight,
              ),
              child: bottomNav,
            ),
          );
        }
        if (_mainController.showBottomBar case final showBottomBar?) {
          return Obx(
            () => AnimatedSlide(
              curve: Curves.easeInOutCubicEmphasized,
              duration: const Duration(milliseconds: 500),
              offset: Offset(0, showBottomBar.value ? 0 : 1),
              child: bottomNav,
            ),
          );
        }
      }
    }

    return bottomNav;
  }

  /// 当前语言下最长的导航标签宽度（逻辑像素）。
  ///
  /// 侧栏宽度此前是写死的：平板抽屉固定 130，导航栏用 Flutter 默认的 minWidth 72。
  /// 中文标签两三个字放得下，换成英/德/俄等语言后长词必然被裁掉——这就是
  /// 「外语翻译时最左侧那一列选项名字显示不全」。改成按实际标签量出来再定宽度，
  /// 任何语言都能显示完整。
  double _sideBarLabelWidth(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;
    var maxWidth = 0.0;
    for (final e in _mainController.navigationBars) {
      final painter = TextPainter(
        text: TextSpan(
          text: UiTranslateService.txTight(e.label),
          style: style,
        ),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout();
      if (painter.width > maxWidth) maxWidth = painter.width;
    }
    return maxWidth;
  }

  /// 抽屉总宽：图标 24 + 两侧内边距 + 标签，再留一点余量；上限取屏宽的 45%，
  /// 免得超长语种把内容区挤没。
  double _drawerWidth(BuildContext context) {
    final leftPad = AppDesignConfig.isExpressive ? 0.0 : _padding.left;
    if (_mainController.hideSideBarLabel) {
      return (80 + leftPad).clamp(80.0, 120.0);
    }
    final label = _sideBarLabelWidth(context);
    final screen = MediaQuery.sizeOf(context).width;
    return (label + 72 + leftPad).clamp(130.0, screen * 0.45);
  }

  /// 导航栏（图标在上、标签在下）总宽：标签宽度 + 内边距，下限保持 Flutter 默认 72。
  double _railWidth(BuildContext context) {
    if (_mainController.hideSideBarLabel) return 56;
    final label = _sideBarLabelWidth(context);
    return (label + 40).clamp(72.0, 220.0);
  }

  /// 隐藏系统标题栏后，左侧导航栏底部提供一个「关闭窗口」按钮（issue #13）。
  Widget? _sideBarCloseButton() {
    if (!PlatformUtils.isDesktop || Pref.showWindowTitleBar) return null;
    return IconButton(
      tooltip: uiTx('关闭窗口'),
      icon: const Icon(Icons.power_settings_new),
      onPressed: windowManager.close,
    );
  }

  Widget _sideBar() {
    if (_mainController.navigationBars.length > 1) {
      if (context.isTablet && _mainController.optTabletNav) {
        // 宽度必须随翻译到货重算（3.8.0）：_drawerWidth 依赖 txTight 的译文，
        // 首帧只有中文原文、量出来偏窄；译文落到缓存 bump revision 后，
        // 外层 Obx 重建才会把抽屉/指示框撑到译文的实际宽度。
        // 以前宽度在 Obx 外算死，译文比原文长时标签会溢出指示框（平板横屏）。
        return Obx(() {
          final isExpressive = AppDesignConfig.isExpressive;
          return Padding(
            padding: EdgeInsets.only(top: isExpressive ? 8 : 25),
            child: MediaQuery.removePadding(
              context: context,
              removeLeft: isExpressive,
              removeRight: true,
              removeTop: isExpressive,
              removeBottom: isExpressive,
              child: DrawerTheme(
                data: DrawerThemeData(width: _drawerWidth(context)),
                child: NavigationDrawer(
                  /// apply `lib/scripts/navigation_drawer.patch`
                  flex: 5,
                  backgroundColor: Colors.transparent,
                  indicatorColor: isExpressive
                      ? _colorScheme.secondaryContainer
                      : null,
                  onDestinationSelected: _mainController.setIndex,
                  selectedIndex: _mainController.selectedIndex.value,
                  header: Expanded(
                    flex: 4,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: userAndSearchVertical(),
                    ),
                  ),
                  tilePadding: const .symmetric(vertical: 5, horizontal: 12),
                  indicatorShape: isExpressive
                      ? const StadiumBorder()
                      : RoundedRectangleBorder(
                          borderRadius: .all(
                            .circular(
                              _mainController.hideSideBarLabel ? 12 : 16,
                            ),
                          ),
                        ),
                  children: _mainController.navigationBars
                      .map(
                        (e) => NavigationDrawerDestination(
                          label: Text(
                            UiTranslateService.txTight(e.label),
                            maxLines: 1,
                            overflow: .ellipsis,
                          ),
                          icon: _buildIcon(type: e),
                          selectedIcon: _buildIcon(
                            type: e,
                            selected: true,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          );
        });
      }
      return Obx(() {
        final isExpressive = AppDesignConfig.isExpressive;
        return LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: NavigationRail(
                  groupAlignment: 0.5,
                  labelType: .selected,
                  // 默认 minWidth 只有 72，标签会被裁；按当前语言的标签宽度放开
                  minWidth: _railWidth(context),
                  minExtendedWidth: _railWidth(context),
                  leading: userAndSearchVertical(),
                  backgroundColor: Colors.transparent,
                  indicatorColor: isExpressive
                      ? _colorScheme.secondaryContainer
                      : null,
                  indicatorShape: isExpressive ? const StadiumBorder() : null,
                  onDestinationSelected: _mainController.setIndex,
                  selectedIndex: _mainController.selectedIndex.value,
                  trailing: _sideBarCloseButton(),
                  destinations: _mainController.navigationBars
                      .map(
                        (e) => NavigationRailDestination(
                          label: Text(
                            UiTranslateService.txTight(e.label),
                            maxLines: 1,
                            overflow: .ellipsis,
                          ),
                          icon: _buildIcon(type: e),
                          selectedIcon: _buildIcon(type: e, selected: true),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        );
      });
    }
    return Container(
      width: 80,
      margin: AppDesignConfig.isExpressive
          ? const EdgeInsets.only(top: 12)
          : .only(top: 12 + _padding.top, left: _padding.left),
      child: Column(
        children: [
          Expanded(child: userAndSearchVertical()),
          if (_sideBarCloseButton() case final close?)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: close,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (_mainController.mainTabBarView) {
      child = TabBarView(
        controller: _mainController.controller,
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: _mainController.useBottomNav ? .horizontal : .vertical,
        children: _mainController.navigationBars.map((i) => i.page).toList(),
      );
    } else {
      child = PageView(
        controller: _mainController.controller,
        physics: const NeverScrollableScrollPhysics(),
        children: _mainController.navigationBars.map((i) => i.page).toList(),
      );
    }

    child = _MainJumpTransition(
      jumpTick: _mainController.pageJumpTick,
      child: child,
    );

    Widget? sideBar;
    Widget? bottomNav;
    final EdgeInsets padding;
    if (_mainController.useBottomNav) {
      bottomNav = _bottomNav;
      if (bottomNav != null) {
        bottomNav = MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: bottomNav,
        );
      }
      padding = .only(
        top: _padding.top,
        left: _padding.left,
        right: _padding.right,
      );
    } else {
      sideBar = Obx(() {
        final isExpressive = AppDesignConfig.isExpressive;
        if (!isExpressive) {
          return DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: _colorScheme.outline.withValues(alpha: 0.06),
                ),
              ),
            ),
            child: _sideBar(),
          );
        }
        final isDark = _colorScheme.brightness == Brightness.dark;
        final level = AppDesignConfig.effectiveMotion(context);
        return Padding(
          padding: EdgeInsets.fromLTRB(
            8 + _padding.left,
            8 + _padding.top,
            4,
            8 + _padding.bottom,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _colorScheme.surfaceContainerLow,
              borderRadius: const BorderRadius.all(Radius.circular(24)),
              border: Border.all(
                color: _colorScheme.outlineVariant.withValues(
                  alpha: isDark ? 0.22 : 0.34,
                ),
              ),
              boxShadow: level == AppMotionLevel.off
                  ? null
                  : [
                      BoxShadow(
                        color: _colorScheme.shadow.withValues(
                          alpha: isDark ? 0.24 : 0.08,
                        ),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(24)),
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: true,
                removeTop: true,
                removeBottom: true,
                child: _sideBar(),
              ),
            ),
          ),
        );
      });
      padding = .only(top: _padding.top, right: _padding.right);
    }

    final mainLayout = MainLayout(
      sideBar: sideBar,
      bottomNav: bottomNav,
      body: Padding(padding: padding, child: child),
    );
    child = Material(
      child: Pref.enableGradientBg
          ? Stack(
              children: [Positioned.fill(child: _gradientBg()), mainLayout],
            )
          : mainLayout,
    );

    if (PlatformUtils.isMobile) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: _colorScheme.brightness,
          statusBarIconBrightness: _colorScheme.brightness.reverse,
          systemStatusBarContrastEnforced: false,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: _colorScheme.brightness.reverse,
        ),
        child: child,
      );
    }

    return child;
  }

  Widget _gradientBg() {
    return Opacity(
      opacity: .6,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _colorScheme.primary.withValues(alpha: .6),
              _colorScheme.primaryContainer.withValues(alpha: .6),
              _colorScheme.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [.1, .4, .7],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon({required NavigationBarType type, bool selected = false}) {
    final icon = selected ? type.selectIcon : type.icon;
    return type == .dynamics
        ? Obx(
            () {
              final dynCount = _mainController.dynCount.value;
              return Badge(
                isLabelVisible: dynCount > 0,
                label: _mainController.dynamicBadgeMode == .number
                    ? Text(dynCount.toString())
                    : null,
                padding: const .symmetric(horizontal: 6),
                child: icon,
              );
            },
          )
        : icon;
  }

  Widget userAndSearchVertical() {
    return Column(
      children: [
        PressableScale(
          pressedScale: 0.92,
          enableHoverLift: false,
          child: userAvatar(
            colorScheme: _colorScheme,
            mainController: _mainController,
          ),
        ),
        const SizedBox(height: 8),
        PressableScale(
          pressedScale: 0.92,
          enableHoverLift: false,
          child: msgBadge(_mainController),
        ),
        PressableScale(
          pressedScale: 0.92,
          enableHoverLift: false,
          child: IconButton(
            tooltip: uiTx('搜索'),
            icon: Icon(
              Icons.search_outlined,
              semanticLabel: uiTx('搜索'),
            ),
            onPressed: () => Get.toNamed('/search'),
          ),
        ),
      ],
    );
  }
}

/// 非相邻底栏跳转时，为目标页提供轻柔淡入 + 微缩放过渡，避免中间页闪过。
class _MainJumpTransition extends StatefulWidget {
  const _MainJumpTransition({required this.jumpTick, required this.child});

  final RxInt jumpTick;
  final Widget child;

  @override
  State<_MainJumpTransition> createState() => _MainJumpTransitionState();
}

class _MainJumpTransitionState extends State<_MainJumpTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.short,
    value: 1.0,
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.86,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.emphasized));
  late final Animation<double> _scale = Tween<double>(
    begin: 0.988,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.emphasized));
  Worker? _worker;

  @override
  void initState() {
    super.initState();
    _worker = ever<int>(widget.jumpTick, (_) {
      if (!mounted) return;
      final duration = AppMotion.duration(AppMotion.short, context);
      if (duration == Duration.zero) {
        _controller.value = 1.0;
        return;
      }
      _controller
        ..duration = duration
        ..forward(from: 0.0);
    });
  }

  @override
  void dispose() {
    _worker?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
