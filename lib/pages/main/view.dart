import 'dart:io';
import 'dart:math' as math;

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/draggable_pop_badge.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliPlus/common/widgets/flutter/pop_scope.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/main_frame_background.dart';
import 'package:PiliPlus/common/widgets/main_layout.dart';
import 'package:PiliPlus/common/widgets/route_aware_mixin.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_status.dart';
import 'package:PiliPlus/plugin/pl_player/utils/fullscreen.dart';
import 'package:PiliPlus/pages/setting/ui_translate/transliterator_download_dialog.dart';
import 'package:PiliPlus/services/theme_color_rotation_service.dart';
import 'package:PiliPlus/services/ui_translate/transliterator_pack_manager.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/android/android_helper.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/extension/context_ext.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (PlatformUtils.isMobile && !hasActivePhonePlayerOrientationScope) {
        defaultBrowseOrientationMode(force: true);
      }
      final langCode = Pref.uiTranslateLang;
      final packId = TransliteratorPackManager.packForLanguage(langCode);
      if (packId != null) {
        if (TransliteratorPackManager.isInstalled(packId)) {
          TransliteratorPackManager.ensureLoadedIfInstalled(packId).then((ok) {
            if (!mounted) return;
            if (ok) {
              if (packId == TransliteratorPackId.cyrlToMong) {
                Get.updateMyAppTheme();
              }
            } else {
              // 已安装的包无法加载（例如旧版 en-Shaw 包缺少 ReadLex 数据）：
              // 走无二次确认的平滑下载弹窗重新获取当前版本的转写包。
              ensureTransliteratorPackReady(context, langCode);
            }
          });
        } else {
          ensureTransliteratorPackReady(context, langCode);
        }
      }
    });
  }

  bool _shouldUseBottomNav(Size size) {
    if (_mainController.useSideBar) return false;
    // Plan B：PiliBabel 風格且啟用懸浮底欄時，全平台（手機直/橫屏、平板、Windows/Linux）
    // 統一採用底部居中懸浮氣泡導航，釋放左側欄寬度讓視頻流擴展至 6 列。
    if (AppDesignConfig.isExpressive && _mainController.floatingNavBar) {
      return true;
    }
    if (Pref.autoSideBar) {
      // 竖栏还要求高度放得下：手机横屏常常只有 360~420 逻辑像素高，
      // 一排导航项加头部会直接溢出，此时仍走底部导航。
      final tooShort = PlatformUtils.isMobile && size.height < 480;
      return size.width < Pref.sideBarThreshold || tooShort;
    }
    return size.isPortrait;
  }

  void _syncNavMode(Size size) {
    _mainController.useBottomNav = _shouldUseBottomNav(size);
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
    _syncNavMode(MediaQuery.sizeOf(context));
  }

  @override
  void didPopNext() {
    if (PlatformUtils.isMobile && !hasActivePhonePlayerOrientationScope) {
      defaultBrowseOrientationMode(force: true);
    }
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
      if (PlatformUtils.isMobile && !hasActivePhonePlayerOrientationScope) {
        defaultBrowseOrientationMode(force: true);
      }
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

  /// 导航栏（图标在上、标签在下）总宽：标签宽度 + 内边距，下限保持 Flutter 默认 72。
  double _railWidth(BuildContext context) {
    if (_mainController.hideSideBarLabel) return 56;
    final label = _sideBarLabelWidth(context);
    return (label + 40).clamp(72.0, 148.0);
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
      final showAllLabels =
          (context.isTablet && _mainController.optTabletNav) &&
          !_mainController.hideSideBarLabel;
      return Obx(() {
        final isExpressive = AppDesignConfig.isExpressive;
        return LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: NavigationRail(
                  groupAlignment: 0.5,
                  // 平板回退模式統一改為「圖標在上、文字在下」，並收窄側欄寬度，
                  // 避免翻譯變長（如 トップページ）時氣泡指示框裁切文字。
                  labelType: _mainController.hideSideBarLabel
                      ? .none
                      : (showAllLabels ? .all : .selected),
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
    final screenSize = MediaQuery.sizeOf(context);
    Widget child = Obx(() {
      // 監聽介面風格切換，讓 PiliBabel ↔ PiliPlus 即時切換氣泡底欄 / 側欄。
      AppDesignConfig.style.value;
      final useBottomNav = _shouldUseBottomNav(screenSize);
      if (_mainController.useBottomNav != useBottomNav) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _mainController.useBottomNav = useBottomNav;
          }
        });
      }

      Widget pages;
      if (_mainController.mainTabBarView) {
        pages = TabBarView(
          controller: _mainController.controller,
          physics: const NeverScrollableScrollPhysics(),
          scrollDirection: useBottomNav ? .horizontal : .vertical,
          children: _mainController.navigationBars.map((i) => i.page).toList(),
        );
      } else {
        pages = PageView(
          controller: _mainController.controller,
          physics: const NeverScrollableScrollPhysics(),
          children: _mainController.navigationBars.map((i) => i.page).toList(),
        );
      }

      pages = _MainJumpTransition(
        jumpTick: _mainController.pageJumpTick,
        child: pages,
      );

      Widget? sideBar;
      Widget? bottomNav;
      final EdgeInsets padding;
      if (useBottomNav) {
        bottomNav = _bottomNav;
        if (bottomNav != null) {
          bottomNav = MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: bottomNav,
          );
        }
        final topInset =
            (PlatformUtils.isDesktop && !Pref.showWindowTitleBar)
            ? math.max(_padding.top, 24.0)
            : _padding.top;
        padding = .only(
          top: topInset,
          left: _padding.left,
          right: _padding.right,
        );
      } else {
        final isExpressive = AppDesignConfig.isExpressive;
        if (!isExpressive) {
          sideBar = DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: _colorScheme.outline.withValues(alpha: 0.06),
                ),
              ),
            ),
            child: _sideBar(),
          );
        } else {
          final level = AppDesignConfig.effectiveMotion(context);
          sideBar = Padding(
            padding: EdgeInsets.fromLTRB(
              8 + _padding.left,
              8 + _padding.top,
              4,
              8 + _padding.bottom,
            ),
            child: GlassSurface(
              tier: GlassTier.standard,
              borderRadius: const BorderRadius.all(Radius.circular(24)),
              showShadow: level != AppMotionLevel.off,
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: true,
                removeTop: true,
                removeBottom: true,
                child: _sideBar(),
              ),
            ),
          );
        }
        padding = .only(top: _padding.top, right: _padding.right);
      }

      return MainLayout(
        sideBar: sideBar,
        bottomNav: bottomNav,
        body: Padding(padding: padding, child: pages),
      );
    });
    child = MainFrameBackground(
      backgroundColor: Theme.of(context).canvasColor,
      generation: ThemeColorRotationService.instance.revision.value,
      child: Pref.enableGradientBg
          ? Stack(
              children: [Positioned.fill(child: _gradientBg()), child],
            )
          : child,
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
              return DraggablePopBadge(
                visible: dynCount > 0,
                label: _mainController.dynamicBadgeMode == .number
                    ? dynCount.toString()
                    : null,
                compact: true,
                alignment: Alignment.topRight,
                offset: const Offset(2, -1),
                onPopped: () => _mainController.setDynCount(0),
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
