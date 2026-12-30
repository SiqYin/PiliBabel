import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 毛玻璃层级定义。
enum GlassTier {
  /// 轻层：内嵌搜索框、次级标签底轨
  subtle,

  /// 标准层：顶部栏、圆形气垫按钮、侧边栏、分段气泡轨
  standard,

  /// 抬升层：底部悬浮导航气泡、弹窗与进度浮层
  elevated,
}

/// 解析后的毛玻璃视觉参数（动态派生自当前 `ColorScheme`、OLED 模式与强度设置）。
class GlassStyle {
  const GlassStyle({
    required this.blurEnabled,
    required this.sigma,
    required this.fillColor,
    required this.borderColor,
    required this.topHighlightColor,
    required this.shadowColor,
    required this.isOled,
  });

  final bool blurEnabled;
  final double sigma;
  final Color fillColor;
  final Color borderColor;
  final Color topHighlightColor;
  final Color shadowColor;
  final bool isOled;

  static bool _isPureBlackActive(ColorScheme colorScheme) {
    if (colorScheme.brightness != Brightness.dark) return false;
    if (colorScheme.surface == Colors.black) return true;
    try {
      return Pref.isPureBlackTheme;
    } catch (_) {
      return false;
    }
  }

  static double _intensityMultiplier(AppGlassIntensity intensity) =>
      switch (intensity) {
        AppGlassIntensity.subtle => 0.72,
        AppGlassIntensity.standard => 1.0,
        AppGlassIntensity.rich => 1.35,
      };

  static GlassStyle resolve(
    BuildContext context, {
    GlassTier tier = GlassTier.standard,
    bool compact = false,
  }) {
    final colorScheme = ColorScheme.of(context);
    final isDark = colorScheme.brightness == Brightness.dark;
    final isOled = _isPureBlackActive(colorScheme);
    final activeBlur = AppDesignConfig.useBlur(context);
    final intensity = AppDesignConfig.glassIntensity.value;

    final baseSigma = switch (tier) {
      GlassTier.subtle => 10.0,
      GlassTier.standard => 14.0,
      GlassTier.elevated => 20.0,
    };
    var sigma = activeBlur ? baseSigma * _intensityMultiplier(intensity) : 0.0;
    if (compact && sigma > 12.0) {
      sigma = 12.0;
    }

    final baseSurface = isOled
        ? const Color(0xFF1A1A1E)
        : switch (tier) {
            GlassTier.subtle => colorScheme.surfaceContainer,
            GlassTier.standard => colorScheme.surfaceContainerHigh,
            GlassTier.elevated => colorScheme.surfaceContainerHigh,
          };

    final alpha = activeBlur
        ? switch ((tier, isDark, isOled)) {
            (GlassTier.subtle, false, _) => 0.62,
            (GlassTier.subtle, true, true) => 0.66,
            (GlassTier.subtle, true, false) => 0.56,
            (GlassTier.standard, false, _) => 0.72,
            (GlassTier.standard, true, true) => 0.72,
            (GlassTier.standard, true, false) => 0.64,
            (GlassTier.elevated, false, _) => 0.78,
            (GlassTier.elevated, true, true) => 0.78,
            (GlassTier.elevated, true, false) => 0.72,
          }
        : (isOled ? 0.96 : 1.0);

    final primaryWashAlpha = activeBlur
        ? (isDark ? 0.06 : 0.04)
        : (isOled ? 0.03 : 0.0);
    final fillColor = Color.alphaBlend(
      colorScheme.primary.withValues(alpha: primaryWashAlpha),
      baseSurface.withValues(alpha: alpha),
    );

    final borderColor = isOled
        ? Colors.white.withValues(alpha: activeBlur ? 0.16 : 0.12)
        : (isDark
              ? Colors.white.withValues(alpha: activeBlur ? 0.12 : 0.08)
              : colorScheme.outlineVariant.withValues(
                  alpha: activeBlur ? 0.42 : 0.36,
                ));

    final topHighlightColor = isDark
        ? Colors.white.withValues(alpha: isOled ? 0.18 : 0.12)
        : Colors.white.withValues(alpha: 0.28);

    final shadowColor = isOled
        ? Colors.black.withValues(alpha: 0.55)
        : colorScheme.shadow.withValues(alpha: isDark ? 0.28 : 0.10);

    return GlassStyle(
      blurEnabled: activeBlur,
      sigma: sigma,
      fillColor: fillColor,
      borderColor: borderColor,
      topHighlightColor: topHighlightColor,
      shadowColor: shadowColor,
      isOled: isOled,
    );
  }
}

/// 统一毛玻璃表面容器。
///
/// - 当 `AppDesignConfig.useBlur(context)` 为 true 且 `enabled` 为 true 时，
///   在祖先存在 [BackdropGroup] 且 [grouped] 为 true 的情况下自动走
///   `BackdropFilter.grouped` 共享单次 GPU 模糊 Pass（对 Skia 尤其关键）；
/// - 降级或关闭毛玻璃时零离屏模糊开销，回退为高质感半透明/实底气泡表面；
/// - 严禁将其直接套用在滚动列表中的单张视频/动态/评论卡片上。
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.tier = GlassTier.standard,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.alignment,
    this.compact = false,
    this.grouped = true,
    this.showShadow = false,
    this.enabled = true,
    this.borderSide,
    this.overrideColor,
  });

  final Widget child;
  final GlassTier tier;
  final BorderRadius? borderRadius;
  final BoxShape shape;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final bool compact;
  final bool grouped;
  final bool showShadow;
  final bool enabled;
  final BorderSide? borderSide;
  final Color? overrideColor;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // 显式订阅风格、动效档位、毛玻璃开关与强度，切换时即时刷新。
      AppDesignConfig.style.value;
      AppDesignConfig.motionLevel.value;
      AppDesignConfig.blurEnabled.value;
      AppDesignConfig.glassIntensity.value;

      final style = GlassStyle.resolve(
        context,
        tier: tier,
        compact: compact,
      );
      final activeBlur = enabled && style.blurEnabled && style.sigma > 0.01;
      final isCircle = shape == BoxShape.circle;
      final resolvedRadius =
          isCircle ? null : (borderRadius ?? const BorderRadius.all(Radius.circular(18)));
      final fill = overrideColor ?? style.fillColor;
      final effectiveBorder = borderSide != null
          ? Border.fromBorderSide(borderSide!)
          : Border.all(color: style.borderColor, width: 1.0);

      final BoxDecoration outerDecoration = BoxDecoration(
        shape: shape,
        borderRadius: resolvedRadius,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: style.shadowColor,
                  blurRadius: tier == GlassTier.elevated ? 18 : 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      );

      Widget surface = DecoratedBox(
        decoration: BoxDecoration(
          shape: shape,
          borderRadius: resolvedRadius,
          color: fill,
          border: effectiveBorder,
          gradient: activeBlur
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.alphaBlend(style.topHighlightColor, fill),
                    fill,
                  ],
                  stops: const [0.0, 0.38],
                )
              : null,
        ),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          alignment: alignment,
          child: child,
        ),
      );

      if (activeBlur) {
        final filter = ImageFilter.blur(
          sigmaX: style.sigma,
          sigmaY: style.sigma,
        );
        final useGrouped = grouped && BackdropGroup.of(context) != null;
        final blurred = useGrouped
            ? BackdropFilter.grouped(filter: filter, child: surface)
            : BackdropFilter(filter: filter, child: surface);
        surface = isCircle
            ? ClipOval(child: blurred)
            : ClipRRect(borderRadius: resolvedRadius!, child: blurred);
      } else {
        surface = isCircle
            ? ClipOval(child: surface)
            : ClipRRect(borderRadius: resolvedRadius!, child: surface);
      }

      Widget result = DecoratedBox(decoration: outerDecoration, child: surface);
      if (margin != null) {
        result = Padding(padding: margin!, child: result);
      }
      return result;
    });
  }
}

/// 向下传递悬浮毛玻璃顶栏占据的高度，供可滚动页面补充顶部安全留白与刷新指示器偏移。
class GlassOverlayScope extends InheritedWidget {
  const GlassOverlayScope({
    super.key,
    required this.topInset,
    required super.child,
  });

  final double topInset;

  static double topInsetOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<GlassOverlayScope>()
            ?.topInset ??
        0.0;
  }

  @override
  bool updateShouldNotify(GlassOverlayScope oldWidget) =>
      oldWidget.topInset != topInset;
}
