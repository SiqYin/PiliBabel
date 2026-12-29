import 'dart:async' show Timer;

import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:flutter/foundation.dart' show VoidCallback, visibleForTesting;
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:get/get.dart';

/// 統一延遲排程器：將全域主題重建、主題模式切換與強制整樹刷新推遲到
/// 局部開關／展開／滑動氣泡動畫（約 160–300ms）結束之後再執行，
/// 避免「單次點擊同時觸發兩處以上動畫 + 全站重建」造成掉幀卡頓。
abstract final class AppTransitionScheduler {
  static Timer? _themeTimer;
  static bool _pendingTheme = false;

  static Timer? _themeModeTimer;
  static ThemeMode? _pendingThemeMode;

  static Timer? _appUpdateTimer;
  static bool _pendingAppUpdate = false;
  static VoidCallback? _pendingBeforeAppUpdate;

  static void scheduleThemeUpdate({
    Duration delay = const Duration(milliseconds: 260),
  }) {
    _themeTimer?.cancel();
    _pendingTheme = true;
    _themeTimer = Timer(delay, flushThemeUpdate);
  }

  static void flushThemeUpdate() {
    _themeTimer?.cancel();
    _themeTimer = null;
    if (!_pendingTheme) return;
    _pendingTheme = false;
    try {
      Get.updateMyAppTheme();
    } catch (_) {
      // 在無完整 GetMaterialApp 根樹的單元測試環境中靜默跳過。
    }
  }

  static void scheduleThemeModeUpdate(
    ThemeMode mode, {
    Duration delay = const Duration(milliseconds: 160),
  }) {
    _themeModeTimer?.cancel();
    _pendingThemeMode = mode;
    _themeModeTimer = Timer(delay, flushThemeModeUpdate);
  }

  static void flushThemeModeUpdate() {
    _themeModeTimer?.cancel();
    _themeModeTimer = null;
    final mode = _pendingThemeMode;
    if (mode == null) return;
    _pendingThemeMode = null;
    try {
      Get.changeThemeMode(ThemeUtils.themeMode = mode);
    } catch (_) {}
  }

  static void scheduleAppUpdate({
    Duration delay = const Duration(milliseconds: 260),
    VoidCallback? beforeUpdate,
  }) {
    _appUpdateTimer?.cancel();
    _pendingAppUpdate = true;
    if (beforeUpdate != null) {
      _pendingBeforeAppUpdate = beforeUpdate;
    }
    _appUpdateTimer = Timer(delay, flushAppUpdate);
  }

  static void flushAppUpdate() {
    _appUpdateTimer?.cancel();
    _appUpdateTimer = null;
    if (!_pendingAppUpdate) return;
    _pendingAppUpdate = false;
    final before = _pendingBeforeAppUpdate;
    _pendingBeforeAppUpdate = null;
    before?.call();
    try {
      Get.forceAppUpdate();
    } catch (_) {}
  }

  static void flushAll() {
    flushThemeUpdate();
    flushThemeModeUpdate();
    flushAppUpdate();
  }

  @visibleForTesting
  static bool get hasPendingUpdates =>
      _pendingTheme || _pendingThemeMode != null || _pendingAppUpdate;

  @visibleForTesting
  static void resetForTest() {
    _themeTimer?.cancel();
    _themeTimer = null;
    _pendingTheme = false;
    _themeModeTimer?.cancel();
    _themeModeTimer = null;
    _pendingThemeMode = null;
    _appUpdateTimer?.cancel();
    _appUpdateTimer = null;
    _pendingAppUpdate = false;
    _pendingBeforeAppUpdate = null;
  }
}
