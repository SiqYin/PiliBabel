import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:PiliPlus/common/design/app_shapes.dart';
import 'package:PiliPlus/common/design/glass_surface.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 滑动弹性气泡 Tab 栏。
///
/// - PiliBabel 风格：胶囊轨道 + 全圆角实心滑块指示器，直接由 Flutter
///   `TabController.animation` 驱动，支持点击平滑滑移与手指左右滑动 `TabBarView`
///   时的实时跟手拉伸，并自动适配超长译文与 RTL 方向；
/// - PiliPlus 原风格：无侵入回退至经典下划线 `TabBar`。
class BubbleTabBar extends StatelessWidget {
  const BubbleTabBar({
    super.key,
    required this.controller,
    required this.tabs,
    this.isScrollable = false,
    this.tabAlignment,
    this.onTap,
    this.padding,
    this.labelStyle,
    this.unselectedLabelStyle,
    this.labelPadding,
    this.height = 40.0,
    this.margin = const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    this.compact = false,
    this.useGlass = true,
    this.classicTabBarBuilder,
  });

  final TabController? controller;
  final List<Widget> tabs;
  final bool isScrollable;
  final TabAlignment? tabAlignment;
  final ValueChanged<int>? onTap;
  final EdgeInsetsGeometry? padding;
  final TextStyle? labelStyle;
  final TextStyle? unselectedLabelStyle;
  final EdgeInsetsGeometry? labelPadding;
  final double height;
  final EdgeInsetsGeometry margin;
  final bool compact;
  final bool useGlass;
  final Widget Function(BuildContext context)? classicTabBarBuilder;

  static bool _isExpandedText() {
    try {
      return Pref.videoTitleFull;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isExpressive = AppDesignConfig.isExpressive;
      final level = AppDesignConfig.effectiveMotion(context);
      final expanded = _isExpandedText();
      if (!isExpressive) {
        if (classicTabBarBuilder != null) {
          return classicTabBarBuilder!(context);
        }
        return TabBar(
          controller: controller,
          tabs: tabs,
          isScrollable: isScrollable,
          tabAlignment: tabAlignment,
          dividerColor: Colors.transparent,
          dividerHeight: 0,
          splashBorderRadius: Style.mdRadius,
          labelStyle: labelStyle,
          unselectedLabelStyle: unselectedLabelStyle,
          labelPadding: labelPadding,
          padding: padding,
          onTap: onTap,
        );
      }

      final theme = Theme.of(context);
      final colorScheme = theme.colorScheme;
      final isDark = colorScheme.brightness == Brightness.dark;
      final effectiveHeight = compact ? 36.0 : height;
      final baseLabelStyle =
          labelStyle ??
          TabBarTheme.of(context).labelStyle ??
          TextStyle(fontSize: compact ? 12.5 : 13);
      final baseUnselectedStyle =
          unselectedLabelStyle ??
          TabBarTheme.of(context).unselectedLabelStyle ??
          TextStyle(fontSize: compact ? 12.5 : 13);

      final innerTabBar = TabBar(
          controller: controller,
          tabs: tabs,
          isScrollable: isScrollable,
          tabAlignment:
              tabAlignment ??
              (isScrollable ? TabAlignment.start : TabAlignment.fill),
          dividerColor: Colors.transparent,
          dividerHeight: 0,
          indicatorSize: TabBarIndicatorSize.tab,
          splashBorderRadius: AppShapes.pillBorderRadius,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          padding: EdgeInsets.zero,
          labelPadding:
              labelPadding ??
              EdgeInsets.symmetric(
                horizontal: !isScrollable && expanded
                    ? 8
                    : (compact ? 10 : 14),
              ),
          labelColor: colorScheme.onPrimary,
          unselectedLabelColor: colorScheme.onSurfaceVariant,
          labelStyle: baseLabelStyle.copyWith(fontWeight: FontWeight.w600),
          unselectedLabelStyle: baseUnselectedStyle.copyWith(
            fontWeight: FontWeight.w500,
          ),
          indicator: BoxDecoration(
            color: (useGlass && AppDesignConfig.useBlur(context))
                ? colorScheme.primary.withValues(alpha: isDark ? 0.78 : 0.84)
                : colorScheme.primary,
            borderRadius: AppShapes.pillBorderRadius,
            boxShadow: level == AppMotionLevel.off
                ? null
                : [
                    BoxShadow(
                      color: colorScheme.primary.withValues(
                        alpha: isDark ? 0.3 : 0.24,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          onTap: onTap,
        );

      final track = useGlass
          ? GlassSurface(
              tier: GlassTier.standard,
              compact: compact,
              height: effectiveHeight,
              padding: const EdgeInsets.all(3),
              borderRadius: AppShapes.pillBorderRadius,
              child: innerTabBar,
            )
          : Container(
              height: effectiveHeight,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
                borderRadius: AppShapes.pillBorderRadius,
                border: Border.all(
                  color: colorScheme.outlineVariant.withValues(
                    alpha: isDark ? 0.2 : 0.34,
                  ),
                ),
              ),
              child: innerTabBar,
            );

      final wrapped = Padding(padding: margin, child: track);
      if (!isScrollable) return wrapped;

      final align = switch (tabAlignment) {
        TabAlignment.center => Alignment.center,
        TabAlignment.start || TabAlignment.startOffset =>
          AlignmentDirectional.centerStart,
        _ => AlignmentDirectional.centerStart,
      };
      return Align(alignment: align, child: wrapped);
    });
  }
}
