import 'dart:async';
import 'dart:io' show Platform;

import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MethodChannel;

/// Android 灵动岛与实时活动通知服务（零白名单双层标准方案 · Layer B）。
///
/// - Android 16+（API 36+）：通过 `MainActivity` 桥接调用原生
///   `Notification.ProgressStyle` + `POST_PROMOTED_NOTIFICATIONS`，
///   无需企业白名单即可在 Pixel、Samsung One UI 8 及各品牌 Android 16
///   支持实时更新的胶囊/锁屏界面上原生显示；
/// - Android 7.0–15（API 24–35）：自动回退为标准进度通知；
/// - 其他平台（Windows / Linux / iOS / macOS）静默跳过。
abstract final class LiveUpdateService {
  static const MethodChannel _channel = MethodChannel('PiliNara');
  static const Duration _throttleWindow = Duration(milliseconds: 500);
  static const int _defaultAccentArgb = 0xFFFB7299;

  static const String _taskDownload = 'download';
  static const String _taskSubtitle = 'subtitle';

  static final Map<String, DateTime> _lastSentAt = <String, DateTime>{};
  static final Map<String, String> _lastSignature = <String, String>{};

  @visibleForTesting
  static Future<dynamic> Function(String method, Map<String, dynamic> args)?
  testInvoker;

  @visibleForTesting
  static DateTime Function()? clock;

  @visibleForTesting
  static void resetForTest() {
    _lastSentAt.clear();
    _lastSignature.clear();
    testInvoker = null;
    clock = null;
  }

  static bool get _isSupportedPlatform {
    if (testInvoker != null) return true;
    try {
      return Platform.isAndroid;
    } catch (_) {
      return false;
    }
  }

  static bool get _isEnabled {
    if (!_isSupportedPlatform) return false;
    try {
      return Pref.enableLiveUpdates;
    } catch (_) {
      return true;
    }
  }

  static DateTime _now() => (clock ?? DateTime.now)();

  static Future<dynamic> _invoke(
    String method, [
    Map<String, dynamic> args = const <String, dynamic>{},
  ]) async {
    final invoker = testInvoker;
    if (invoker != null) {
      return invoker(method, args);
    }
    try {
      return await _channel.invokeMethod(method, args);
    } catch (_) {
      return null;
    }
  }

  static String _txSafe(String src) {
    try {
      return UiTranslateService.txCachedOnly(src);
    } catch (_) {
      return src;
    }
  }

  /// 计算 clamped `0..100` 进度百分比。
  static int computePercent(int done, int total) {
    if (total <= 0 || done <= 0) return 0;
    if (done >= total) return 100;
    return ((done * 100) ~/ total).clamp(0, 100);
  }

  static bool _shouldEmit({
    required String taskKey,
    required String signature,
    required int progress,
    required String stageTag,
  }) {
    final now = _now();
    final prevSig = _lastSignature[taskKey];
    if (prevSig == signature) return false;

    final prevAt = _lastSentAt[taskKey];
    final prevStage = prevSig?.split('|').firstOrNull;
    final isStageChange = prevStage != stageTag;
    final isCompleteEdge = progress >= 100;
    if (!isStageChange &&
        !isCompleteEdge &&
        prevAt != null &&
        now.difference(prevAt) < _throttleWindow) {
      return false;
    }
    _lastSentAt[taskKey] = now;
    _lastSignature[taskKey] = signature;
    return true;
  }

  static void _clearTaskState(String taskKey) {
    _lastSentAt.remove(taskKey);
    _lastSignature.remove(taskKey);
  }

  static Future<Map<String, dynamic>> getCapabilities() async {
    if (!_isSupportedPlatform) {
      return const <String, dynamic>{
        'sdkInt': 0,
        'supportsLiveUpdates': false,
        'canPostPromoted': false,
        'notificationsEnabled': false,
      };
    }
    final res = await _invoke('liveUpdateCapabilities');
    if (res is Map) {
      return Map<String, dynamic>.from(res);
    }
    return const <String, dynamic>{
      'sdkInt': 0,
      'supportsLiveUpdates': false,
      'canPostPromoted': false,
      'notificationsEnabled': false,
    };
  }

  /// 更新缓存/本地下载的实时进度胶囊。
  static Future<void> updateDownloadProgress({
    required String title,
    required int downloadedBytes,
    required int totalBytes,
    String? stageLabel,
    int queueRemaining = 0,
  }) async {
    if (!_isEnabled) return;
    final indeterminate = totalBytes <= 0;
    final percent = computePercent(downloadedBytes, totalBytes);
    final stage = stageLabel ?? _txSafe('正在缓存视频');
    final shortText = indeterminate
        ? (queueRemaining > 0 ? '+$queueRemaining' : '')
        : (queueRemaining > 0 ? '$percent% · +$queueRemaining' : '$percent%');
    final subtitle = indeterminate
        ? stage
        : (queueRemaining > 0
              ? '$stage · $percent% · +$queueRemaining'
              : '$stage · $percent%');
    final signature = '$stage|$percent|$queueRemaining|$title';
    if (!_shouldEmit(
      taskKey: _taskDownload,
      signature: signature,
      progress: percent,
      stageTag: stage,
    )) {
      return;
    }
    await _invoke('liveUpdateProgress', <String, dynamic>{
      'taskKey': _taskDownload,
      'title': title,
      'subtitle': subtitle,
      'shortText': shortText,
      'progress': percent,
      'indeterminate': indeterminate,
      'accentColor': _defaultAccentArgb,
    });
  }

  static Future<void> completeDownload({
    required String title,
    bool failed = false,
  }) async {
    _clearTaskState(_taskDownload);
    if (!_isEnabled) return;
    await _invoke('liveUpdateComplete', <String, dynamic>{
      'taskKey': _taskDownload,
      'title': title,
      'subtitle': failed ? _txSafe('下载失败') : _txSafe('下载完成'),
      'autoCancelMs': 5000,
    });
  }

  static Future<void> cancelDownload() async {
    _clearTaskState(_taskDownload);
    if (!_isSupportedPlatform) return;
    await _invoke('liveUpdateCancel', <String, dynamic>{
      'taskKey': _taskDownload,
    });
  }

  /// 更新后台 AI 字幕翻译的实时进度胶囊。
  static Future<void> updateSubtitleProgress({
    required String title,
    required double progress,
    bool verifying = false,
  }) async {
    if (!_isEnabled) return;
    final percent = (progress.clamp(0.0, 1.0) * 100).round().clamp(0, 100);
    final stage = verifying ? _txSafe('校验字幕中') : _txSafe('字幕翻译中');
    final shortText = '$percent%';
    final subtitle = '$stage · $percent%';
    final signature = '$stage|$percent|$title';
    if (!_shouldEmit(
      taskKey: _taskSubtitle,
      signature: signature,
      progress: percent,
      stageTag: stage,
    )) {
      return;
    }
    await _invoke('liveUpdateProgress', <String, dynamic>{
      'taskKey': _taskSubtitle,
      'title': title,
      'subtitle': subtitle,
      'shortText': shortText,
      'progress': percent,
      'indeterminate': false,
      'accentColor': _defaultAccentArgb,
    });
  }

  static Future<void> completeSubtitle({
    required String title,
    bool failed = false,
  }) async {
    _clearTaskState(_taskSubtitle);
    if (!_isEnabled) return;
    await _invoke('liveUpdateComplete', <String, dynamic>{
      'taskKey': _taskSubtitle,
      'title': title,
      'subtitle': failed ? _txSafe('字幕翻译失败') : _txSafe('字幕翻译完成'),
      'autoCancelMs': 5000,
    });
  }

  static Future<void> cancelSubtitle() async {
    _clearTaskState(_taskSubtitle);
    if (!_isSupportedPlatform) return;
    await _invoke('liveUpdateCancel', <String, dynamic>{
      'taskKey': _taskSubtitle,
    });
  }

  static Future<void> cancelAll() async {
    _lastSentAt.clear();
    _lastSignature.clear();
    if (!_isSupportedPlatform) return;
    await _invoke('liveUpdateCancelAll');
  }
}
