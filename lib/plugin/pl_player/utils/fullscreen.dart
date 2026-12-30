import 'dart:async';
import 'dart:io' show Platform;

import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/foundation.dart' show VoidCallback, visibleForTesting;
import 'package:flutter/services.dart'
    show SystemChrome, MethodChannel, SystemUiOverlay, DeviceOrientation;

bool _isDesktopFullScreen = false;

@pragma('vm:notify-debugger-on-exception')
Future<void> enterDesktopFullScreen({bool inAppFullScreen = false}) async {
  if (!inAppFullScreen && !_isDesktopFullScreen) {
    _isDesktopFullScreen = true;
    try {
      await const MethodChannel(
        'com.alexmercerind/media_kit_video',
      ).invokeMethod('Utils.EnterNativeFullscreen');
    } catch (_) {}
  }
}

@pragma('vm:notify-debugger-on-exception')
Future<void> exitDesktopFullScreen() async {
  if (_isDesktopFullScreen) {
    _isDesktopFullScreen = false;
    try {
      await const MethodChannel(
        'com.alexmercerind/media_kit_video',
      ).invokeMethod('Utils.ExitNativeFullscreen');
    } catch (_) {}
  }
}

List<DeviceOrientation>? _lastOrientation;
Future<void>? _setPreferredOrientations(
  List<DeviceOrientation> orientations, {
  bool force = false,
}) {
  if (!force && _lastOrientation == orientations) {
    return null;
  }
  _lastOrientation = orientations;
  return SystemChrome.setPreferredOrientations(orientations);
}

Future<void>? portraitUpMode({bool force = false}) {
  return _setPreferredOrientations(const [.portraitUp], force: force);
}

Future<void>? portraitDownMode() {
  return _setPreferredOrientations(const [.portraitDown]);
}

Future<void>? landscapeLeftMode() {
  return _setPreferredOrientations(const [.landscapeLeft]);
}

Future<void>? landscapeRightMode() {
  return _setPreferredOrientations(const [.landscapeRight]);
}

Future<void>? fullMode({bool force = false}) {
  return _setPreferredOrientations(
    const [.portraitUp, .portraitDown, .landscapeLeft, .landscapeRight],
    force: force,
  );
}

/// Android 手機瀏覽頁（首頁/動態/我的等原版僅支援豎屏的頁面）允許自由旋轉。
bool get allowBrowsePhoneLandscape =>
    Platform.isAndroid && !Pref.horizontalScreen;

/// 瀏覽頁預設螢幕方向：Android（不論手機或平板）與已開啟橫屏適配的裝置一律允許旋轉；其餘維持豎屏。
Future<void>? defaultBrowseOrientationMode({bool force = false}) {
  if (Platform.isAndroid || Pref.horizontalScreen) {
    return fullMode(force: force);
  }
  return portraitUpMode(force: force);
}

int _phonePlayerOrientationScopeCount = 0;

bool get hasActivePhonePlayerOrientationScope =>
    _phonePlayerOrientationScopeCount > 0;

/// 在 Android 非平板橫屏模式下，僅當影片/直播詳情頁位於前台作用域或正在全屏時，
/// 才允許播放器感測器接管系統方向（避免應用內小窗駐留首頁時把首頁鎖回豎屏）。
bool shouldPlPlayerHandleOrientation({
  required bool horizontalScreen,
  required bool isFullScreen,
  bool? isAndroidOverride,
}) {
  final isAndroid = isAndroidOverride ?? Platform.isAndroid;
  if (isAndroid &&
      !horizontalScreen &&
      !hasActivePhonePlayerOrientationScope &&
      !isFullScreen) {
    return false;
  }
  return true;
}

/// 進入原版已有手機橫屏邏輯的媒體播放頁（影片詳情/直播間）時呼叫：
/// 在 Android 手機非平板模式下暫時恢復原版 `portraitUpMode()`，交由播放器感測器接管橫置自動全屏。
bool enterPhonePlayerOrientationScope({
  required bool horizontalScreen,
  required bool isFullScreen,
  bool? isAndroidOverride,
  bool? isTabletOverride,
  VoidCallback? onLockPortrait,
}) {
  final isAndroid = isAndroidOverride ?? Platform.isAndroid;
  final isTablet = isTabletOverride ?? DeviceUtils.isTablet;
  if (!isAndroid || isTablet || horizontalScreen) {
    return false;
  }
  _phonePlayerOrientationScopeCount += 1;
  if (!isFullScreen) {
    if (onLockPortrait != null) {
      onLockPortrait();
    } else {
      portraitUpMode();
    }
  }
  return true;
}

/// 從子頁返回影片/直播頁 (`didPopNext`) 時，如仍處於非全屏則確保恢復原版豎屏鎖定。
void restorePhonePlayerOrientationIfNeeded({
  required bool enteredScope,
  required bool isFullScreen,
  VoidCallback? onLockPortrait,
}) {
  if (!enteredScope || isFullScreen) return;
  if (onLockPortrait != null) {
    onLockPortrait();
  } else {
    portraitUpMode();
  }
}

/// 離開媒體播放頁 (`didPop`/`didPushNext`/`dispose`) 時釋放計數；全部媒體頁退出後強制恢復瀏覽頁自由旋轉。
void exitPhonePlayerOrientationScope({
  required bool enteredScope,
  VoidCallback? onRestoreBrowse,
}) {
  if (!enteredScope) return;
  if (_phonePlayerOrientationScopeCount > 0) {
    _phonePlayerOrientationScopeCount -= 1;
  }
  if (_phonePlayerOrientationScopeCount == 0) {
    if (onRestoreBrowse != null) {
      onRestoreBrowse();
    } else {
      defaultBrowseOrientationMode(force: true);
    }
  }
}

@visibleForTesting
void resetPhonePlayerOrientationScopeForTest() {
  _phonePlayerOrientationScopeCount = 0;
}

bool _showSystemBar = true;
bool get showSystemBar_ => _showSystemBar;
Future<void>? hideSystemBar() {
  if (!_showSystemBar) {
    return null;
  }
  _showSystemBar = false;
  return SystemChrome.setEnabledSystemUIMode(.immersiveSticky);
}

//退出全屏显示
Future<void>? showSystemBar() {
  if (_showSystemBar) {
    return null;
  }
  _showSystemBar = true;
  return SystemChrome.setEnabledSystemUIMode(
    Platform.isAndroid && DeviceUtils.sdkInt < 29 ? .manual : .edgeToEdge,
    overlays: SystemUiOverlay.values,
  );
}
