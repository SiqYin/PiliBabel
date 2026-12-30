import 'dart:async';
import 'dart:math' as math;

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/services/ui_translate/onboarding.dart';
import 'package:PiliPlus/services/ui_translate/outage_guard.dart';
import 'package:PiliPlus/grpc/dyn.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/msg.dart';
import 'package:PiliPlus/models/common/dynamic/dynamic_badge_mode.dart';
import 'package:PiliPlus/models/common/home_tab_type.dart';
import 'package:PiliPlus/models/common/msg/msg_unread_type.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/pages/dynamics/controller.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/pages/mine/view.dart';
import 'package:PiliPlus/services/account_service.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/extension/iterable_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/update.dart';
import 'package:collection/collection.dart';
import 'package:easy_debounce/easy_throttle.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MainController extends GetxController
    with GetSingleTickerProviderStateMixin, AccountMixin {
  @override
  final AccountService accountService = Get.find<AccountService>();

  List<NavigationBarType> navigationBars = <NavigationBarType>[];

  RxDouble? barOffset;
  RxBool? showBottomBar;
  late final bool hideBottomBar;
  late final barHideType = Pref.barHideType;
  final RxBool _preferBottomNav = false.obs;
  bool get useBottomNav => !useSideBar && _preferBottomNav.value;
  set useBottomNav(bool value) => _preferBottomNav.value = value;
  late dynamic controller;
  final RxInt selectedIndex = 0.obs;

  final RxInt dynCount = 0.obs;
  late DynamicBadgeMode dynamicBadgeMode;
  late bool checkDynamic = Pref.checkDynamic;
  late int dynamicPeriod = Pref.dynamicPeriod * 60 * 1000;
  late int _lastCheckDynamicAt = 0;
  late bool hasDyn = false;
  late final dynamicController = Get.putOrFind(DynamicsController.new);

  late bool hasHome = false;
  late final homeController = Get.putOrFind(HomeController.new);

  late DynamicBadgeMode msgBadgeMode = Pref.msgBadgeMode;
  late Set<MsgUnReadType> msgUnReadTypes = Pref.msgUnReadTypeV2;
  late final RxnString msgUnReadCount = RxnString(null);
  late int lastCheckUnreadAt = 0;

  final enableMYBar = Pref.enableMYBar;
  final floatingNavBar = Pref.floatingNavBar;
  final useSideBar = Pref.useSideBar;
  final hideSideBarLabel = Pref.hideSideBarLabel;
  final mainTabBarView = Pref.mainTabBarView;
  late final optTabletNav = Pref.optTabletNav;

  late bool directExitOnBack = Pref.directExitOnBack;
  late bool showTrayIcon = Pref.showTrayIcon;
  late bool minimizeOnExit = Pref.minimizeOnExit;
  late bool pauseOnMinimize = Pref.pauseOnMinimize;
  late bool isPlaying = false;

  static const _period = 5 * 60 * 1000;
  late int _lastSelectTime = 0;

  @override
  void onReady() {
    super.onReady();
    // 语言入口：旧版升级提示（一次性）或系统语言同步引导（「选择应用语言」
    // 与系统语言不一致时，跳设置页演一段动画并自动切换）。
    showTranslationOnboardingIfNeeded();
    // 首页首次可见时解释封面左下角那两个按钮。函数自己会等引导弹窗结束、
    // 且当前路由回到首页之后才弹，所以这里不需要再串行 await。
    showCoverButtonsHintIfNeeded();
    showLowSpecMotionDialogIfNeeded();
    checkBuiltinTranslateOutage();
  }

  @override
  void onInit() {
    super.onInit();
    if (Pref.autoUpdate) {
      Update.checkUpdate();
      // 启动瞬间网络/代理/DNS 常未就绪：延迟二次重查（force 绕过节流）。
      // 首次成功后再查到同版本会被 `_lastNotifiedTag` 去重，不会重复弹窗；
      // 两次都失败则触发一次轻提示（失败可见化）。
      Future<void>.delayed(const Duration(seconds: 10), () {
        if (!isClosed) Update.checkUpdate(true, true);
      });
    }

    setNavBarConfig();

    controller = mainTabBarView
        ? TabController(
            vsync: this,
            initialIndex: selectedIndex.value,
            length: navigationBars.length,
          )
        : PageController(initialPage: selectedIndex.value);

    hideBottomBar =
        !useSideBar && navigationBars.length > 1 && Pref.hideBottomBar;
    if (hideBottomBar) {
      switch (barHideType) {
        case .instant:
          showBottomBar = RxBool(true);
        case .sync:
          barOffset ??= RxDouble(0.0);
      }
    }

    dynamicBadgeMode = Pref.dynamicBadgeMode;

    hasDyn = navigationBars.contains(NavigationBarType.dynamics);
    if (dynamicBadgeMode != DynamicBadgeMode.hidden) {
      if (hasDyn && navigationBars[selectedIndex.value] != .dynamics) {
        if (checkDynamic) {
          _lastCheckDynamicAt = DateTime.now().millisecondsSinceEpoch;
        }
        getUnreadDynamic();
      }
    }

    hasHome = navigationBars.contains(NavigationBarType.home);
    if (msgBadgeMode != DynamicBadgeMode.hidden) {
      if (hasHome) {
        lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
        queryUnreadMsg();
      }
    }
  }

  Future<int> _msgUnread() async {
    if (msgUnReadTypes.contains(MsgUnReadType.pm)) {
      final res = await MsgHttp.msgUnread();
      if (res case Success(:final response)) {
        return response.followUnread +
            response.unfollowUnread +
            response.bizMsgFollowUnread +
            response.bizMsgUnfollowUnread +
            response.unfollowPushMsg +
            response.customUnread;
      }
    }
    return 0;
  }

  Future<int> _msgFeedUnread() async {
    int count = 0;
    final remainTypes = Set<MsgUnReadType>.from(msgUnReadTypes)
      ..remove(MsgUnReadType.pm);
    if (remainTypes.isNotEmpty) {
      final res = await MsgHttp.msgFeedUnread();
      if (res case Success(:final response)) {
        for (final item in remainTypes) {
          switch (item) {
            case MsgUnReadType.pm:
              break;
            case MsgUnReadType.reply:
              count += response.reply;
              break;
            case MsgUnReadType.at:
              count += response.at;
              break;
            case MsgUnReadType.like:
              count += response.like;
              break;
            case MsgUnReadType.sysMsg:
              count += response.sysMsg;
              break;
          }
        }
      }
    }
    return count;
  }

  void clearUnreadMsg() {
    msgUnReadCount.value = null;
  }

  Future<void> queryUnreadMsg([bool isChangeType = false]) async {
    if (!accountService.isLogin.value ||
        !hasHome ||
        msgUnReadTypes.isEmpty ||
        msgBadgeMode == DynamicBadgeMode.hidden) {
      clearUnreadMsg();
      return;
    }

    final res = await Future.wait([_msgUnread(), _msgFeedUnread()]);

    final count = res.sum;

    final countStr = count == 0
        ? null
        : count > 99
        ? '99+'
        : count.toString();
    if (msgUnReadCount.value == countStr) {
      if (isChangeType) {
        msgUnReadCount.refresh();
      }
    } else {
      msgUnReadCount.value = countStr;
    }
  }

  void getUnreadDynamic() {
    if (!accountService.isLogin.value || !hasDyn) {
      return;
    }
    DynGrpc.dynRed().then((res) {
      if (res != null) {
        setDynCount(res);
      }
    });
  }

  void setDynCount([int count = 0]) {
    if (!hasDyn) return;
    dynCount.value = count;
  }

  void checkUnreadDynamic() {
    if (!hasDyn ||
        !accountService.isLogin.value ||
        dynamicBadgeMode == DynamicBadgeMode.hidden ||
        !checkDynamic) {
      return;
    }
    int now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastCheckDynamicAt >= dynamicPeriod) {
      _lastCheckDynamicAt = now;
      getUnreadDynamic();
    }
  }

  void setNavBarConfig() {
    List<int>? navBarSort =
        (GStorage.setting.get(SettingBoxKey.navBarSort) as List?)?.fromCast();
    late final List<NavigationBarType> navigationBars;
    if (navBarSort == null || navBarSort.isEmpty) {
      navigationBars = NavigationBarType.values;
    } else {
      navigationBars = navBarSort
          .map(NavigationBarType.values.elementAt)
          .toList();
    }
    this.navigationBars = navigationBars;
    final defPage = Pref.defaultHomePage;
    selectedIndex.value = math.max(0, navigationBars.indexOf(defPage));
  }

  void checkDefaultSearch([bool shouldCheck = false]) {
    if (hasHome && homeController.enableSearchWord) {
      if (shouldCheck &&
          navigationBars[selectedIndex.value] != NavigationBarType.home) {
        return;
      }
      int now = DateTime.now().millisecondsSinceEpoch;
      if (now - homeController.lateCheckSearchAt >= _period) {
        homeController
          ..lateCheckSearchAt = now
          ..querySearchDefault();
      }
    }
  }

  void checkUnread([bool shouldCheck = false]) {
    if (accountService.isLogin.value &&
        hasHome &&
        msgBadgeMode != DynamicBadgeMode.hidden) {
      if (shouldCheck &&
          navigationBars[selectedIndex.value] != NavigationBarType.home) {
        return;
      }
      int now = DateTime.now().millisecondsSinceEpoch;
      if (now - lastCheckUnreadAt >= _period) {
        lastCheckUnreadAt = now;
        queryUnreadMsg();
      }
    }
  }

  int? _mineIndex;
  final RxInt pageJumpTick = 0.obs;
  void toMinePage() {
    _mineIndex ??= navigationBars.indexOf(NavigationBarType.mine);
    if (_mineIndex != -1) {
      setIndex(_mineIndex!);
    } else {
      Get.to(
        const Material(
          child: ViewSafeArea(
            top: true,
            child: MinePage(showBackBtn: true),
          ),
        ),
      );
    }
  }

  static const Duration desktopScrollIdleDuration = Duration(milliseconds: 350);
  Timer? _desktopScrollIdleTimer;

  void _syncTopBarVisibility(bool show) {
    if (hasHome && Get.isRegistered<HomeController>()) {
      homeController.showTopBar?.value = show;
    }
  }

  /// 桌面端滑鼠滾輪活動（上滑或下滑均觸發）：
  /// 立即沿拋物線收起懸浮底欄與頂部動作按鈕，停止滾動 `desktopScrollIdleDuration` 後再沿拋物線展開。
  void onDesktopScrollActivity() {
    if (!hideBottomBar || !useBottomNav) return;
    showBottomBar?.value = false;
    _syncTopBarVisibility(false);
    barOffset?.value = Style.topBarHeight;
    _desktopScrollIdleTimer?.cancel();
    _desktopScrollIdleTimer = Timer(
      desktopScrollIdleDuration,
      _expandBottomBarAfterDesktopIdle,
    );
  }

  void _expandBottomBarAfterDesktopIdle() {
    _desktopScrollIdleTimer = null;
    if (isClosed) return;
    showBottomBar?.value = true;
    _syncTopBarVisibility(true);
    barOffset?.value = 0.0;
  }

  void setIndex(int value) {
    feedBack();
    _desktopScrollIdleTimer?.cancel();
    _desktopScrollIdleTimer = null;
    if (hideBottomBar) {
      showBottomBar?.value = true;
      _syncTopBarVisibility(true);
      barOffset?.value = 0.0;
    }

    final currentNav = navigationBars[value];
    if (value != selectedIndex.value) {
      final prev = selectedIndex.value;
      selectedIndex.value = value;
      final isExpressive = AppDesignConfig.isExpressive;
      final motion = AppDesignConfig.effectiveMotion();
      if (mainTabBarView) {
        if (isExpressive) {
          (controller as TabController).animateTo(
            value,
            duration: AppMotion.duration(AppMotion.short),
            curve: AppMotion.curve(AppMotion.emphasized),
          );
        } else {
          controller.animateTo(value);
        }
      } else if (isExpressive &&
          motion != AppMotionLevel.off &&
          (value - prev).abs() == 1) {
        (controller as PageController).animateToPage(
          value,
          duration: AppMotion.duration(AppMotion.medium),
          curve: AppMotion.curve(AppMotion.emphasized),
        );
      } else {
        controller.jumpToPage(value);
        if (isExpressive && motion != AppMotionLevel.off) {
          pageJumpTick.value++;
        }
      }
      if (currentNav == NavigationBarType.home) {
        checkDefaultSearch();
        checkUnread();
      } else if (currentNav == NavigationBarType.dynamics) {
        setDynCount();
      }
    } else {
      if (Pref.enableCurrentPageRefresh) {
        _refreshCurrentNav(currentNav);
      } else {
        _toTopOrRefreshCurrentNav(currentNav);
      }
    }
  }

  void _toTopOrRefreshCurrentNav(NavigationBarType currentNav) {
    int now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastSelectTime < 500) {
      EasyThrottle.throttle(
        'topOrRefresh',
        const Duration(milliseconds: 500),
        () {
          switch (currentNav) {
            case NavigationBarType.home:
              homeController.onRefresh();
              break;
            case NavigationBarType.dynamics:
              dynamicController.onRefresh();
              break;
            case NavigationBarType.mine:
              Get.putOrFind(MineController.new).onRefresh();
              break;
          }
        },
      );
    } else {
      switch (currentNav) {
        case NavigationBarType.home:
          homeController.toTopOrRefresh();
          break;
        case NavigationBarType.dynamics:
          dynamicController.toTopOrRefresh();
          break;
        case NavigationBarType.mine:
          Get.putOrFind(MineController.new).toTopOrRefresh();
          break;
      }
    }
    _lastSelectTime = now;
  }

  void _refreshCurrentNav(NavigationBarType currentNav) {
    switch (currentNav) {
      case NavigationBarType.home:
        homeController.toTopAndRefresh();
        break;
      case NavigationBarType.dynamics:
        dynamicController.toTopAndRefresh();
        break;
      case NavigationBarType.mine:
        Get.putOrFind(MineController.new).toTopAndRefresh();
        break;
    }
  }

  void setSearchBar() {
    if (hasHome) {
      homeController.showTopBar?.value = true;
    }
  }

  bool refreshRecommendations() {
    if (navigationBars[selectedIndex.value] == NavigationBarType.home &&
        homeController.tabs[homeController.tabController.index] ==
            HomeTabType.rcmd) {
      homeController.onRefresh();
      return true;
    }
    return false;
  }

  @override
  void onClose() {
    _desktopScrollIdleTimer?.cancel();
    _desktopScrollIdleTimer = null;
    barOffset?.close();
    controller.dispose();
    super.onClose();
  }

  @override
  void onChangeAccount(bool isLogin) {
    if (isLogin) {
      queryUnreadMsg();
      getUnreadDynamic();
    } else {
      setDynCount();
    }
  }
}
