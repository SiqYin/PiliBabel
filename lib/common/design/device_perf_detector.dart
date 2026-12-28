import 'dart:io' show File, Platform;

import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

/// 首次安装时的低配设备检测器。
///
/// 仅在检测到设备配置较低、且用户尚未手动选择动效档位时，
/// 将默认动效级别调整为「精简」（**绝不自动设为关闭**），
/// 并置位 [Pref.lowSpecMotionPromptPending]，待全部引导动画完成后弹出提示气泡。
abstract final class DevicePerfDetector {
  /// 纯判定逻辑（方便单元测试）：
  /// - 标记为低内存设备 (`isLowRamFlag`)
  /// - 物理内存 `<= 4096 MB`
  /// - CPU 逻辑核数 `<= 4`
  /// - Android API Level `<= 29` (Android 10 及更早)
  @visibleForTesting
  static bool isLowSpecHardware({
    int? totalRamMb,
    int? cpuCores,
    int? androidSdkInt,
    bool isLowRamFlag = false,
    bool isDesktop = false,
  }) {
    if (isLowRamFlag) return true;
    if (totalRamMb != null && totalRamMb <= 4096) return true;
    if (cpuCores != null && cpuCores <= (isDesktop ? 2 : 4)) return true;
    if (!isDesktop && androidSdkInt != null && androidSdkInt <= 29) {
      return true;
    }
    return false;
  }

  /// 从 Linux/Android `/proc/meminfo` 文本解析 `MemTotal`（MB）。
  @visibleForTesting
  static int? parseProcMemInfoTotalMb(String content) {
    final match = RegExp(
      r'^MemTotal:\s+(\d+)\s*kB',
      multiLine: true,
    ).firstMatch(content);
    if (match == null) return null;
    final kb = int.tryParse(match.group(1)!);
    if (kb == null || kb <= 0) return null;
    return kb ~/ 1024;
  }

  /// 探测当前设备是否属于低配设备。任何平台读取失败均安全降级，绝不崩溃。
  static Future<bool> detectCurrentDeviceIsLowSpec() async {
    int? totalRamMb;
    int? cpuCores;
    int? androidSdkInt;
    bool isLowRamFlag = false;

    try {
      cpuCores = Platform.numberOfProcessors;
    } catch (_) {}

    if (Platform.isAndroid || Platform.isLinux) {
      try {
        final memFile = File('/proc/meminfo');
        if (memFile.existsSync()) {
          final content = memFile.readAsStringSync();
          totalRamMb = parseProcMemInfoTotalMb(content);
        }
      } catch (_) {}
    }

    if (Platform.isAndroid) {
      try {
        final info = await DeviceInfoPlugin().androidInfo.timeout(
          const Duration(seconds: 2),
        );
        androidSdkInt = info.version.sdkInt;
        isLowRamFlag = info.isLowRamDevice;
      } catch (_) {}
    }

    return isLowSpecHardware(
      totalRamMb: totalRamMb,
      cpuCores: cpuCores,
      androidSdkInt: androidSdkInt,
      isLowRamFlag: isLowRamFlag,
      isDesktop: Platform.isWindows || Platform.isLinux || Platform.isMacOS,
    );
  }

  /// 首次安装检测入口：仅执行一次。
  static Future<void> runFirstInstallCheckIfNeeded() async {
    try {
      if (Pref.lowSpecDeviceChecked) return;
      final alreadyConfigured = Pref.hasExplicitMotionLevel;
      final isLowSpec = !alreadyConfigured && await detectCurrentDeviceIsLowSpec();

      if (isLowSpec) {
        await AppDesignConfig.setMotionLevel(AppMotionLevel.reduced);
        Pref.lowSpecMotionPromptPending = true;
      }
      Pref.lowSpecDeviceChecked = true;
    } catch (_) {
      // 任何存储或平台探测异常都绝不阻塞启动
    }
  }
}
