import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 全局界面布局风格
enum AppUiStyle {
  /// PiliBabel 新版 Material You Expressive 气泡风格与全场景流畅动效（默认）
  pilibabel,

  /// 经典 PiliPlus 原风格（回退至重构前的界面样式与默认动效）
  piliplus,
}

/// 界面动效级别（仅在 [AppUiStyle.pilibabel] 下生效）
enum AppMotionLevel {
  /// 完整：弹簧曲线、滑动气泡、错峰入场与静态浮层毛玻璃
  full,

  /// 精简：缩短时长并关闭毛玻璃与弹性过冲，兼顾流畅与省电
  reduced,

  /// 关闭：停用界面过渡与微交互动画
  off,
}

/// 毛玻璃强度档位（仅在 [AppUiStyle.pilibabel] 且开启毛玻璃时生效）。
enum AppGlassIntensity {
  /// 轻柔：更低的模糊半径与略高的透明度
  subtle,

  /// 标准：兼顾通透感、可读性与 GPU 开销（默认）
  standard,

  /// 浓郁：更高的模糊半径与更明显的磨砂层次
  rich,
}

/// 全局响应式设计语言与动效配置中心。
///
/// 独立于主题配色系统（保留既有 Material You ColorScheme / 动态取色 / 变体 / 纯黑 OLED）。
/// 所有读取都对单元测试安全：Hive 未打开时回退到默认值，不会抛出异常。
abstract final class AppDesignConfig {
  static final Rx<AppUiStyle> style = AppUiStyle.pilibabel.obs;
  static final Rx<AppMotionLevel> motionLevel = AppMotionLevel.full.obs;
  static final RxBool blurEnabled = true.obs;
  static final Rx<AppGlassIntensity> glassIntensity =
      AppGlassIntensity.standard.obs;
  static final RxBool followSystemReduce = true.obs;

  static void initFromPref() {
    try {
      final styleIdx = Pref.appUiStyle;
      style.value = styleIdx >= 0 && styleIdx < AppUiStyle.values.length
          ? AppUiStyle.values[styleIdx]
          : AppUiStyle.pilibabel;

      final motionIdx = Pref.motionLevel;
      motionLevel.value =
          motionIdx >= 0 && motionIdx < AppMotionLevel.values.length
          ? AppMotionLevel.values[motionIdx]
          : AppMotionLevel.full;

      blurEnabled.value = Pref.motionBlurEnabled;
      final glassIdx = Pref.glassIntensity;
      glassIntensity.value =
          glassIdx >= 0 && glassIdx < AppGlassIntensity.values.length
          ? AppGlassIntensity.values[glassIdx]
          : AppGlassIntensity.standard;
      followSystemReduce.value = Pref.motionFollowSystemReduce;
    } catch (_) {
      // Hive 尚未初始化（例如独立单元测试）时保持默认值
    }
  }

  /// 当前是否处于 PiliBabel 新版气泡/动效风格。
  static bool get isExpressive => style.value == AppUiStyle.pilibabel;

  /// 计算当前实际生效的动效级别（综合风格选择、用户档位与系统「减弱动画」）。
  static AppMotionLevel effectiveMotion([BuildContext? context]) {
    if (!isExpressive) return AppMotionLevel.off;
    final configured = motionLevel.value;
    if (configured == AppMotionLevel.off) return AppMotionLevel.off;
    if (followSystemReduce.value && context != null) {
      try {
        if (MediaQuery.disableAnimationsOf(context)) {
          return AppMotionLevel.reduced;
        }
      } catch (_) {}
    }
    return configured;
  }

  /// 是否允许在静态浮层与弹窗遮罩上启用毛玻璃效果。
  static bool useBlur([BuildContext? context]) =>
      isExpressive &&
      blurEnabled.value &&
      effectiveMotion(context) == AppMotionLevel.full;

  static void applyTheme() {
    try {
      Get.updateMyAppTheme();
    } catch (_) {
      // 单元测试或根控制器尚未挂载时忽略
    }
  }

  static Future<void> setStyle(
    AppUiStyle value, {
    bool notifyTheme = true,
  }) async {
    style.value = value;
    try {
      await GStorage.setting.put(SettingBoxKey.appUiStyle, value.index);
    } catch (_) {}
    if (notifyTheme) {
      applyTheme();
    }
  }

  static Future<void> setMotionLevel(AppMotionLevel value) async {
    motionLevel.value = value;
    try {
      await GStorage.setting.put(SettingBoxKey.motionLevel, value.index);
    } catch (_) {}
  }

  static Future<void> setBlurEnabled(bool value) async {
    blurEnabled.value = value;
    try {
      await GStorage.setting.put(SettingBoxKey.motionBlurEnabled, value);
    } catch (_) {}
  }

  static Future<void> setGlassIntensity(AppGlassIntensity value) async {
    glassIntensity.value = value;
    try {
      await GStorage.setting.put(SettingBoxKey.glassIntensity, value.index);
    } catch (_) {}
  }

  static Future<void> setFollowSystemReduce(bool value) async {
    followSystemReduce.value = value;
    try {
      await GStorage.setting.put(
        SettingBoxKey.motionFollowSystemReduce,
        value,
      );
    } catch (_) {}
  }

  @visibleForTesting
  static void resetForTest({
    AppUiStyle style = AppUiStyle.pilibabel,
    AppMotionLevel motionLevel = AppMotionLevel.full,
    bool blurEnabled = true,
    AppGlassIntensity glassIntensity = AppGlassIntensity.standard,
    bool followSystemReduce = true,
  }) {
    AppDesignConfig.style.value = style;
    AppDesignConfig.motionLevel.value = motionLevel;
    AppDesignConfig.blurEnabled.value = blurEnabled;
    AppDesignConfig.glassIntensity.value = glassIntensity;
    AppDesignConfig.followSystemReduce.value = followSystemReduce;
  }
}
