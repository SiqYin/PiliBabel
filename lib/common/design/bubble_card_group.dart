import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:PiliPlus/common/design/app_shapes.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// M3 Expressive 分组气泡列表项容器。
///
/// 使用 [Material] + [Clip.antiAlias] 承接表面色阶与圆角裁剪，确保内部
/// `ListTile` / `SwitchListTile` 的水波纹反馈清晰可见且不溢出圆角。
/// - PiliBabel 风格：按 `index`/`count` 呈现外大内小分组圆角 + 细描边；
/// - PiliPlus 原风格：直接透传子组件，零额外开销。
class BubbleCardItem extends StatelessWidget {
  const BubbleCardItem({
    super.key,
    required this.index,
    required this.count,
    required this.child,
    this.color,
    this.horizontalMargin = 12,
    this.gap = 2.5,
  });

  final int index;
  final int count;
  final Widget child;
  final Color? color;
  final double horizontalMargin;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!AppDesignConfig.isExpressive) {
        return child;
      }
      final colorScheme = ColorScheme.of(context);
      final isDark = colorScheme.brightness == Brightness.dark;
      final radius = AppShapes.groupedItemRadius(index, count);
      return Padding(
        padding: EdgeInsets.only(
          left: horizontalMargin,
          right: horizontalMargin,
          top: index == 0 ? 6 : gap / 2,
          bottom: index == count - 1 ? 8 : gap / 2,
        ),
        child: Material(
          color: color ?? colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: colorScheme.outlineVariant.withValues(
                alpha: isDark ? 0.16 : 0.28,
              ),
              width: 0.8,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      );
    });
  }
}

/// 独立气泡表面卡片容器（用于「我的」页用户信息、收藏/历史分区等）。
///
/// - PiliBabel 风格：大圆角 tonal 卡片 + 极细轮廓线 + `Clip.antiAlias`；
/// - PiliPlus 原风格：直接透传子组件。
class BubbleSurfaceCard extends StatelessWidget {
  const BubbleSurfaceCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    this.padding,
    this.radius = AppShapes.radiusL,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!AppDesignConfig.isExpressive) {
        return child;
      }
      final colorScheme = ColorScheme.of(context);
      final isDark = colorScheme.brightness == Brightness.dark;
      final inner = padding != null
          ? Padding(padding: padding!, child: child)
          : child;
      return Padding(
        padding: margin,
        child: Material(
          color: color ?? colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(radius)),
            side: BorderSide(
              color: colorScheme.outlineVariant.withValues(
                alpha: isDark ? 0.16 : 0.28,
              ),
              width: 0.8,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: inner,
        ),
      );
    });
  }
}
