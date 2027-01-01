import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';

const BorderSide _kHudGlassBorder = BorderSide(
  color: Color(0x38FFFFFF),
  width: 0.85,
);

const Color _kHudTextColor = Color(0xF5FFFFFF);
const Color _kHudWarningIconColor = Color(0xFFFFD54F);

/// 供覆蓋在影片黑屏或 SmartDialog 深色遮罩上的氣泡使用的深色半透明毛玻璃底色，
/// 確保亮色與暗色主題下文字、轉圈動畫與圖示均維持高對比可讀性。
Color hudGlassFill(
  ColorScheme colorScheme, {
  required bool useBlur,
  double opacityScale = 1.0,
}) {
  final isDark = colorScheme.brightness == Brightness.dark;
  final base = Color.alphaBlend(
    colorScheme.primary.withValues(alpha: isDark ? 0.06 : 0.10),
    const Color(0xFF14161A),
  );
  final alpha = useBlur
      ? (0.86 * opacityScale).clamp(0.76, 0.92)
      : (0.94 * opacityScale).clamp(0.84, 0.97);
  return base.withValues(alpha: alpha);
}

/// 與深色毛玻璃 HUD 底色搭配的高亮度主題色進度指示器顏色。
Color hudSpinnerColor(ColorScheme colorScheme) {
  final isDark = colorScheme.brightness == Brightness.dark;
  final accent = isDark ? colorScheme.primary : colorScheme.primaryContainer;
  return Color.lerp(accent, Colors.white, isDark ? 0.55 : 0.45)!;
}

class CustomToast extends StatelessWidget {
  const CustomToast(this.msg, {super.key});

  final String msg;

  static double toastOpacity = Pref.defaultToastOp;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final expressive = AppDesignConfig.isExpressive;
    final bottomMargin = MediaQuery.viewPaddingOf(context).bottom + 30;
    if (expressive) {
      final useBlur = AppDesignConfig.useBlur(context);
      return GlassSurface(
        tier: GlassTier.elevated,
        margin: EdgeInsets.only(bottom: bottomMargin),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        borderRadius: AppShapes.pillBorderRadius,
        overrideColor: hudGlassFill(
          colorScheme,
          useBlur: useBlur,
          opacityScale: toastOpacity,
        ),
        borderSide: _kHudGlassBorder,
        showShadow: true,
        child: Text(
          msg,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: _kHudTextColor,
          ),
        ),
      );
    }
    return Container(
      margin: .only(bottom: bottomMargin),
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: toastOpacity),
        borderRadius: const .all(.circular(20)),
      ),
      child: Text(
        msg,
        style: TextStyle(
          fontSize: 13,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

class LoadingWidget extends StatelessWidget {
  const LoadingWidget(this.msg, {super.key});

  ///loading msg
  final String msg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final expressive = AppDesignConfig.isExpressive;
    if (expressive) {
      final useBlur = AppDesignConfig.useBlur(context);
      return GlassSurface(
        tier: GlassTier.elevated,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        overrideColor: hudGlassFill(colorScheme, useBlur: useBlur),
        borderSide: _kHudGlassBorder,
        showShadow: true,
        child: Column(
          spacing: 20,
          mainAxisSize: .min,
          children: [
            CircularProgressIndicator(
              strokeWidth: 3.2,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              valueColor: AlwaysStoppedAnimation<Color>(hudSpinnerColor(colorScheme)),
            ),
            Text(
              msg,
              style: const TextStyle(
                color: _kHudTextColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const .symmetric(horizontal: 30, vertical: 20),
      decoration: BoxDecoration(
        color: theme.dialogTheme.backgroundColor ?? colorScheme.surfaceContainerHigh,
        borderRadius: const .all(.circular(15)),
      ),
      child: Column(
        spacing: 20,
        mainAxisSize: .min,
        children: [
          CircularProgressIndicator(
            strokeWidth: 3,
            backgroundColor: colorScheme.primary.withValues(alpha: 0.16),
            valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
          ),
          Text(msg, style: TextStyle(color: colorScheme.onSurface)),
        ],
      ),
    );
  }
}

class NotifyWarning extends StatelessWidget {
  const NotifyWarning(this.msg, {super.key});

  final String msg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final expressive = AppDesignConfig.isExpressive;
    if (expressive) {
      final useBlur = AppDesignConfig.useBlur(context);
      return GlassSurface(
        tier: GlassTier.elevated,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        overrideColor: hudGlassFill(colorScheme, useBlur: useBlur),
        borderSide: _kHudGlassBorder,
        showShadow: true,
        child: Column(
          spacing: 5,
          mainAxisSize: .min,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              size: 22,
              color: _kHudWarningIconColor,
            ),
            Text(
              msg,
              style: const TextStyle(
                color: _kHudTextColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        borderRadius: const .all(.circular(8)),
        color: theme.dialogTheme.backgroundColor ?? colorScheme.surfaceContainerHigh,
      ),
      padding: const .symmetric(horizontal: 20, vertical: 10),
      child: Column(
        spacing: 5,
        mainAxisSize: .min,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 22,
            color: colorScheme.onSurface,
          ),
          Text(msg, style: TextStyle(color: colorScheme.onSurface)),
        ],
      ),
    );
  }
}
