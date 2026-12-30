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
Future<void>? _setPreferredOrientations(List<DeviceOrientation> orientations) {
  if (_lastOrientation == orientations) {
    return null;
  }
  _lastOrientation = orientations;
  return SystemChrome.setPreferredOrientations(orientations);
}

Future<void>? portraitUpMode() {
  return _setPreferredOrientations(const [.portraitUp]);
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

Future<void>? fullMode() {
  return _setPreferredOrientations(
    const [.portraitUp, .portraitDown, .landscapeLeft, .landscapeRight],
  );
}

/// Android 手機在未開啟平板分欄橫屏 (`Pref.horizontalScreen == false`) 時，
/// 允許在原版僅支援豎屏的瀏覽頁（首頁/動態/我的等）自由橫置旋轉。
bool get allowBrowsePhoneLandscape =>
    Platform.isAndroid && !DeviceUtils.isTablet && !Pref.horizontalScreen;

/// 瀏覽頁預設螢幕方向：平板/已開啟橫屏適配/Android 手機瀏覽頁均允許旋轉；其餘維持豎屏。
Future<void>? defaultBrowseOrientationMode() {
  if (Pref.horizontalScreen || allowBrowsePhoneLandscape) {
    return fullMode();
  }
  return portraitUpMode();
}

int _phonePlayerOrientationScopeCount = 0;

bool get hasActivePhonePlayerOrientationScope =>
    _phonePlayerOrientationScopeCount > 0;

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

/// 離開媒體播放頁 (`dispose`) 時釋放計數；全部媒體頁退出後恢復瀏覽頁自由旋轉。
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
      defaultBrowseOrientationMode();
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
