import 'dart:io' show Platform;

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/models/common/font/app_font.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoThemeData;
import 'package:flutter/foundation.dart' show PlatformDispatcher;
import 'package:material_ui/material_ui.dart';

class ThemeExt extends ThemeExtension<ThemeExt> {
  final FontWeight bold;

  const ThemeExt({this.bold = FontWeight.bold});

  @override
  ThemeExt copyWith({FontWeight? bold}) {
    return ThemeExt(bold: bold ?? this.bold);
  }

  @override
  ThemeExt lerp(ThemeExtension<ThemeExt>? other, double t) {
    if (other is! ThemeExt) return this;
    return ThemeExt(bold: bold);
  }
}

abstract final class ThemeUtils {
  static late ThemeData lightTheme;

  static late ThemeData darkTheme;

  static late ThemeMode themeMode;

  static ThemeData get theme {
    if (themeMode == .dark ||
        (themeMode == .system &&
            PlatformDispatcher.instance.platformBrightness == .dark)) {
      return darkTheme;
    }
    return lightTheme;
  }

  static bool get isDarkMode => theme.isDark;

  static String themeUrl(bool isDark) =>
      'native.theme=${isDark ? 2 : 1}&night=${isDark ? 1 : 0}';

  static ThemeData getThemeData({
    required ColorScheme colorScheme,
    required bool isDynamic,
    bool isDark = false,
  }) {
    final fontWeight = Pref.appFontWeight;
    // 走解析后的族名：未设置过时解析为内置的霞鹜文楷
    final customFont = Pref.appFontFamily;
    // 系统默认字体（customFont == null）仅在传统蒙文或肖伯纳字母界面下附加按需回退字体，
    // 避免非对应界面系统字体被 fontFamilyFallback[0] 抢走首选权。
    final activeLang = Pref.uiTranslateLang;
    final baseFallback =
        (customFont != null ||
            activeLang == 'mn-Mong' ||
            activeLang == 'en-Shaw')
        ? AppFont.bundledFontFallback
        : null;
    // TODO: remove in next flutter stable
    // https://github.com/flutter/flutter/issues/196630
    // On iOS, defaulting null fontFamily to 'PingFang SC' with native CJK
    // fallbacks avoids CoreText fallback stalls while preserving on-demand
    // font priority ahead of system CJK fonts.
    final fontFamily = customFont ?? (Platform.isIOS ? 'PingFang SC' : null);
    final fontFamilyFallback = Platform.isIOS
        ? <String>[
            ...?baseFallback,
            if (customFont != null) 'PingFang SC',
            'PingFang TC',
            'PingFang HK',
            '.AppleSystemUIFont',
          ]
        : baseFallback;

    TextTheme? textTheme;
    // 传统蒙文用竖写字体在横排界面渲染时行盒偏高，压低行高避免多行溢出/被裁。
    final isMong = Pref.uiTranslateLang == 'mn-Mong';
    if (fontWeight != .normal || isMong) {
      final textStyle = TextStyle(
        fontWeight: fontWeight == .normal ? null : fontWeight,
        fontFamilyFallback: fontFamilyFallback,
        height: isMong ? 1.0 : null,
        leadingDistribution:
            isMong ? TextLeadingDistribution.even : null,
      );
      textTheme = TextTheme(
        displayLarge: textStyle,
        displayMedium: textStyle,
        displaySmall: textStyle,
        headlineLarge: textStyle,
        headlineMedium: textStyle,
        headlineSmall: textStyle,
        titleLarge: textStyle,
        titleMedium: textStyle,
        titleSmall: textStyle,
        bodyLarge: textStyle,
        bodyMedium: textStyle,
        bodySmall: textStyle,
        labelLarge: textStyle,
        labelMedium: textStyle,
        labelSmall: textStyle,
      );
    }

    final expressive = AppDesignConfig.isExpressive;
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        titleSpacing: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        titleTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: fontWeight,
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          color: colorScheme.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        surfaceTintColor: isDark ? colorScheme.surfaceContainerHighest : null,
      ),
      snackBarTheme: SnackBarThemeData(
        elevation: expressive ? 6 : 20,
        behavior: expressive ? SnackBarBehavior.floating : null,
        shape: expressive ? const StadiumBorder() : null,
        actionTextColor: colorScheme.primary,
        closeIconColor: colorScheme.secondary,
        backgroundColor: colorScheme.secondaryContainer,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          fontWeight: fontWeight,
          color: colorScheme.onSecondaryContainer,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colorScheme.surfaceContainerLow,
        elevation: expressive ? 4 : 3,
        shadowColor: colorScheme.shadow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: expressive
              ? AppShapes.menuRadius
              : const BorderRadius.all(Radius.circular(16)),
          side: expressive
              ? BorderSide(
                  color: colorScheme.outlineVariant.withValues(
                    alpha: isDark ? 0.2 : 0.3,
                  ),
                )
              : BorderSide.none,
        ),
        menuPadding: EdgeInsets.symmetric(vertical: expressive ? 6 : 4),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            color: colorScheme.onSurface,
            fontSize: 14,
            letterSpacing: 0.1,
            fontWeight: FontWeight.w500,
            fontFamily: fontFamily,
            fontFamilyFallback: fontFamilyFallback,
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(expressive ? 16 : 12),
          ),
        ),
        controlAffinity: .leading,
      ),
      cardTheme: expressive
          ? CardThemeData(
              elevation: 0,
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              shadowColor: Colors.transparent,
              color: isDark
                  ? colorScheme.surfaceContainerLow
                  : colorScheme.surfaceContainerLowest,
              shape: RoundedRectangleBorder(
                borderRadius: AppShapes.cardRadius,
                side: BorderSide(
                  color: colorScheme.outlineVariant.withValues(
                    alpha: isDark ? 0.2 : 0.34,
                  ),
                ),
              ),
            )
          : CardThemeData(
              elevation: 1,
              margin: EdgeInsets.zero,
              shadowColor: Colors.transparent,
              surfaceTintColor: isDark ? colorScheme.onSurfaceVariant : null,
            ),
      progressIndicatorTheme: isDark
          ? ProgressIndicatorThemeData(
              // ignore: deprecated_member_use
              year2023: false,
              refreshBackgroundColor: colorScheme.onInverseSurface,
            )
          // ignore: deprecated_member_use
          : const ProgressIndicatorThemeData(year2023: false),
      dialogTheme: DialogThemeData(
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: fontWeight,
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          color: colorScheme.onSurface,
        ),
        backgroundColor: expressive
            ? (isDark && colorScheme.surface == Colors.black
                  ? const Color(0xFF1A1A1E)
                  : colorScheme.surfaceContainerHigh)
            : colorScheme.surface,
        surfaceTintColor: expressive ? Colors.transparent : null,
        shape: expressive
            ? RoundedRectangleBorder(
                borderRadius: AppShapes.dialogRadius,
                side: BorderSide(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : colorScheme.outlineVariant.withValues(alpha: 0.36),
                ),
              )
            : null,
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: expressive
            ? (isDark && colorScheme.surface == Colors.black
                  ? const Color(0xFF17171B)
                  : colorScheme.surfaceContainerLow)
            : colorScheme.surface,
        surfaceTintColor: expressive ? Colors.transparent : null,
        shape: RoundedRectangleBorder(
          borderRadius: Style.bottomSheetRadius,
          side: expressive
              ? BorderSide(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.10)
                      : colorScheme.outlineVariant.withValues(alpha: 0.30),
                )
              : BorderSide.none,
        ),
      ),
      // ignore: deprecated_member_use
      sliderTheme: const SliderThemeData(year2023: false),
      tooltipTheme: TooltipThemeData(
        textStyle: TextStyle(
          fontSize: expressive ? 13 : 14,
          color: expressive ? colorScheme.onInverseSurface : Colors.white,
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          fontWeight: fontWeight,
        ),
        decoration: BoxDecoration(
          color: expressive
              ? colorScheme.inverseSurface.withValues(alpha: 0.94)
              : const Color(0xE6616161),
          borderRadius: expressive
              ? AppShapes.pillBorderRadius
              : const BorderRadius.all(Radius.circular(4)),
        ),
      ),
      chipTheme: expressive
          ? ChipThemeData(
              shape: const StadiumBorder(),
              side: BorderSide(
                color: colorScheme.outlineVariant.withValues(
                  alpha: isDark ? 0.25 : 0.36,
                ),
              ),
            )
          : null,
      inputDecorationTheme: expressive
          ? const InputDecorationTheme(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            )
          : null,
      cupertinoOverrideTheme: CupertinoThemeData(
        selectionHandleColor: colorScheme.primary,
      ),
      switchTheme: const SwitchThemeData(
        padding: .zero,
        materialTapTargetSize: .shrinkWrap,
        thumbIcon: WidgetStateProperty<Icon?>.fromMap(
          <WidgetStatesConstraint, Icon?>{
            WidgetState.selected: Icon(Icons.done),
            WidgetState.any: null,
          },
        ),
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: expressive
              ? const WidgetStatePropertyAll(StadiumBorder())
              : null,
        ),
      ),
      outlinedButtonTheme: expressive
          ? OutlinedButtonThemeData(
              style: ButtonStyle(
                shape: const WidgetStatePropertyAll(StadiumBorder()),
                side: WidgetStatePropertyAll(
                  BorderSide(
                    color: colorScheme.outlineVariant.withValues(
                      alpha: isDark ? 0.45 : 0.65,
                    ),
                  ),
                ),
              ),
            )
          : null,
      elevatedButtonTheme: expressive
          ? const ElevatedButtonThemeData(
              style: ButtonStyle(
                shape: WidgetStatePropertyAll(StadiumBorder()),
                elevation: WidgetStatePropertyAll(1),
              ),
            )
          : null,
      textButtonTheme: expressive
          ? const TextButtonThemeData(
              style: ButtonStyle(
                shape: WidgetStatePropertyAll(StadiumBorder()),
              ),
            )
          : null,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: expressive
            ? {
                TargetPlatform.android: Pref.enablePredictiveBack
                    ? const PredictiveBackPageTransitionsBuilder()
                    : const ExpressivePageTransitionsBuilder(),
                TargetPlatform.windows: const ExpressivePageTransitionsBuilder(),
                TargetPlatform.linux: const ExpressivePageTransitionsBuilder(),
                TargetPlatform.macOS: const ExpressivePageTransitionsBuilder(),
              }
            : {
                TargetPlatform.android: Pref.enablePredictiveBack
                    ? const PredictiveBackPageTransitionsBuilder()
                    : const ZoomPageTransitionsBuilder(),
              },
      ),
      extensions: [
        fontWeight == .normal ? const ThemeExt() : ThemeExt(bold: fontWeight),
      ],
    );
    if (isDark && Pref.isPureBlackTheme) {
      return darkenTheme(theme);
    }
    return theme;
  }

  static ThemeData darkenTheme(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final color = colorScheme.surfaceContainerHighest.darken(0.7);
    return theme.copyWith(
      canvasColor: Colors.black,
      scaffoldBackgroundColor: Colors.black,
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      cardTheme: theme.cardTheme.copyWith(
        color: colorScheme.surfaceContainer.darken(0.75),
      ),
      dialogTheme: theme.dialogTheme.copyWith(backgroundColor: color),
      bottomSheetTheme: theme.bottomSheetTheme.copyWith(
        backgroundColor: color,
      ),
      bottomNavigationBarTheme: theme.bottomNavigationBarTheme.copyWith(
        backgroundColor: color,
      ),
      navigationBarTheme: theme.navigationBarTheme.copyWith(
        backgroundColor: color,
      ),
      navigationRailTheme: theme.navigationRailTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      popupMenuTheme: theme.popupMenuTheme.copyWith(color: color),
      colorScheme: colorScheme.copyWith(
        primary: colorScheme.primary.darken(0.1),
        onPrimary: colorScheme.onPrimary.darken(0.1),
        primaryContainer: colorScheme.primaryContainer.darken(0.1),
        onPrimaryContainer: colorScheme.onPrimaryContainer.darken(0.1),
        inversePrimary: colorScheme.inversePrimary.darken(0.1),
        secondary: colorScheme.secondary.darken(0.05),
        onSecondary: colorScheme.onSecondary.darken(0.05),
        secondaryContainer: colorScheme.secondaryContainer.darken(0.05),
        onSecondaryContainer: colorScheme.onSecondaryContainer.darken(0.05),
        error: colorScheme.error.darken(0.05),
        surface: Colors.black,
        onSurface: colorScheme.onSurface.darken(0.15),
        surfaceTint: colorScheme.surfaceTint.darken(),
        inverseSurface: colorScheme.inverseSurface.darken(),
        onInverseSurface: colorScheme.onInverseSurface.darken(),
        surfaceContainer: colorScheme.surfaceContainer.darken(),
        surfaceContainerHigh: colorScheme.surfaceContainerHigh.darken(),
        surfaceContainerHighest: colorScheme.surfaceContainerHighest.darken(
          0.4,
        ),
      ),
    );
  }
}
