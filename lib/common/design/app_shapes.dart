import 'package:material_ui/material_ui.dart';

/// Material You (M3 Expressive) 气泡圆角与表面层级 Token。
///
/// 所有颜色均从调用方的 [ColorScheme] 派生，绝不硬编码配色，
/// 以完整兼容动态取色、自定义种子色、配色变体、深色及纯黑 OLED 模式。
abstract final class AppShapes {
  /// 首页搜索栏到搜索页的共享元素 Hero tag（仅从首页打开时附加，防递归重复 tag）。
  static const String homeSearchBarHeroTag = 'pilibabel_home_search_bar';

  static const double radiusS = 12.0;
  static const double radiusM = 16.0;
  static const double radiusL = 24.0;
  static const double radiusXL = 28.0;
  static const double radiusXXL = 32.0;
  static const double radiusPill = 999.0;

  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(18));
  static const BorderRadius dialogRadius = BorderRadius.all(
    Radius.circular(radiusXL),
  );
  static const BorderRadius sheetTopRadius = BorderRadius.vertical(
    top: Radius.circular(radiusXL),
  );
  static const BorderRadius pillBorderRadius = BorderRadius.all(
    Radius.circular(radiusPill),
  );
  static const BorderRadius menuRadius = BorderRadius.all(Radius.circular(20));

  /// M3 Expressive 分组列表项圆角：
  /// - 单项：四周大圆角
  /// - 首项：顶部大圆角 + 底部小圆角
  /// - 中项：四周小圆角
  /// - 末项：顶部小圆角 + 底部大圆角
  static BorderRadius groupedItemRadius(
    int index,
    int count, {
    double outer = 20.0,
    double inner = 6.0,
  }) {
    if (count <= 1) {
      return BorderRadius.all(Radius.circular(outer));
    }
    if (index == 0) {
      return BorderRadius.vertical(
        top: Radius.circular(outer),
        bottom: Radius.circular(inner),
      );
    }
    if (index == count - 1) {
      return BorderRadius.vertical(
        top: Radius.circular(inner),
        bottom: Radius.circular(outer),
      );
    }
    return BorderRadius.all(Radius.circular(inner));
  }

  /// 统一气泡卡片装饰（表面色阶 + 极细描边 + 可选柔阴影）。
  static BoxDecoration bubbleCardDecoration(
    ColorScheme colorScheme, {
    bool isDark = false,
    double radius = 20.0,
    bool elevated = false,
  }) {
    final bg = isDark
        ? colorScheme.surfaceContainerLow
        : colorScheme.surfaceContainerLowest;
    return BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      border: Border.all(
        color: colorScheme.outlineVariant.withValues(
          alpha: isDark ? 0.22 : 0.36,
        ),
        width: 1,
      ),
      boxShadow: elevated
          ? [
              BoxShadow(
                color: colorScheme.shadow.withValues(
                  alpha: isDark ? 0.28 : 0.07,
                ),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: colorScheme.shadow.withValues(
                  alpha: isDark ? 0.16 : 0.03,
                ),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ]
          : null,
    );
  }
}
