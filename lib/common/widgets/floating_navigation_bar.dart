// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;
import 'dart:ui' as ui show ImageFilter, lerpDouble;

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

const double _kMaxLabelTextScaleFactor = 1.3;

const _kNavigationHeight = 64.0;
const _kIndicatorHeight = _kNavigationHeight - 2 * _kIndicatorPaddingInt;
const _kIndicatorWidth = 92.0;
const _kIndicatorPaddingInt = 4.0;
const _kIndicatorPadding = EdgeInsets.all(_kIndicatorPaddingInt);
const _kHorizontalMargin = 16.0;
const _kBorderRadius = BorderRadius.all(.circular(_kNavigationHeight / 2));
const _kNavigationShape = RoundedSuperellipseBorder(
  borderRadius: _kBorderRadius,
);

/// ref [NavigationBar]
class FloatingNavigationBar extends StatelessWidget {
  // ignore: prefer_const_constructors_in_immutables
  FloatingNavigationBar({
    super.key,
    this.animationDuration = const Duration(milliseconds: 500),
    this.selectedIndex = 0,
    required this.destinations,
    this.onDestinationSelected,
    this.backgroundColor,
    this.elevation,
    this.shadowColor,
    this.surfaceTintColor,
    this.indicatorColor,
    this.indicatorShape,
    this.labelBehavior,
    this.overlayColor,
    this.labelTextStyle,
    this.labelPadding,
    this.bottomPadding = 8.0,
    this.collapseProgress = 0.0,
  }) : assert(destinations.length >= 2),
       assert(0 <= selectedIndex && selectedIndex < destinations.length);

  final Duration animationDuration;
  final int selectedIndex;
  final List<Widget> destinations;
  final ValueChanged<int>? onDestinationSelected;
  final Color? backgroundColor;
  final double? elevation;
  final Color? shadowColor;
  final Color? surfaceTintColor;
  final Color? indicatorColor;
  final ShapeBorder? indicatorShape;
  final NavigationDestinationLabelBehavior? labelBehavior;
  final WidgetStateProperty<Color?>? overlayColor;
  final WidgetStateProperty<TextStyle?>? labelTextStyle;
  final EdgeInsetsGeometry? labelPadding;
  final double bottomPadding;

  /// 收合進度 `[0.0, 1.0]`：`0.0` 為完整展開，`1.0` 為拋物線收合至最小膠囊後加速下落消失。
  final double collapseProgress;

  VoidCallback? _handleTap(int index) {
    return onDestinationSelected != null
        ? () => onDestinationSelected!(index)
        : null;
  }

  double _computeSlotWidth(
    BuildContext context,
    ThemeData theme, {
    bool compact = false,
  }) {
    final baseStyle =
        (labelTextStyle?.resolve({WidgetState.selected}) ??
                theme.textTheme.labelMedium?.copyWith(
                  fontSize: compact ? 11 : 12,
                ) ??
                TextStyle(fontSize: compact ? 11 : 12))
            .copyWith(fontSize: compact ? 11 : null);
    final textScaler = MediaQuery.textScalerOf(context).clamp(
      maxScaleFactor: _kMaxLabelTextScaleFactor,
    );
    var maxLabelWidth = 0.0;
    for (final dest in destinations) {
      if (dest is FloatingNavigationDestination) {
        final painter = TextPainter(
          text: TextSpan(text: dest.label, style: baseStyle),
          maxLines: 1,
          textDirection: Directionality.of(context),
          textScaler: textScaler,
        )..layout();
        if (painter.width > maxLabelWidth) {
          maxLabelWidth = painter.width;
        }
      }
    }
    final minSlot = compact ? 84.0 : _kIndicatorWidth;
    final maxSlot = compact ? 124.0 : 136.0;
    return math.max(minSlot, maxLabelWidth + (compact ? 20.0 : 24.0)).clamp(
      minSlot,
      maxSlot,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaults = _NavigationBarDefaultsM3(context);
    final screenSize = MediaQuery.sizeOf(context);
    final isPhoneLandscape = AppLayoutMetrics.isPhoneLandscape(screenSize);
    final effectiveHeight = AppLayoutMetrics.navBarHeight(screenSize);
    final effectiveBottomPadding = isPhoneLandscape
        ? math.min(bottomPadding, 4.0)
        : bottomPadding;
    final effectiveSlotWidth = _computeSlotWidth(
      context,
      theme,
      compact: isPhoneLandscape,
    );

    final navigationBarTheme = NavigationBarTheme.of(context);
    final effectiveLabelBehavior =
        labelBehavior ??
        navigationBarTheme.labelBehavior ??
        defaults.labelBehavior!;

    final padding = MediaQuery.viewPaddingOf(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;

    return Padding(
      padding: .fromLTRB(
        padding.left + _kHorizontalMargin,
        0,
        padding.right + _kHorizontalMargin,
        effectiveBottomPadding + padding.bottom,
      ),
      child: Obx(() {
        final isExpressive = AppDesignConfig.isExpressive;
        final level = AppDesignConfig.effectiveMotion(context);
        final useBlur = AppDesignConfig.useBlur(context);
        final effectiveBg = ElevationOverlay.applySurfaceTint(
          backgroundColor ??
              navigationBarTheme.backgroundColor ??
              defaults.backgroundColor!,
          surfaceTintColor ??
              navigationBarTheme.surfaceTintColor ??
              defaults.surfaceTintColor,
          elevation ?? navigationBarTheme.elevation ?? defaults.elevation!,
        );

        Widget buildDestinationsRow({
          required bool useSlidingIndicator,
          double labelReveal = 1.0,
          double iconScale = 1.0,
        }) {
          return Row(
            crossAxisAlignment: .stretch,
            children: <Widget>[
              for (int i = 0; i < destinations.length; i++)
                Expanded(
                  child: _SelectableAnimatedBuilder(
                    duration: isExpressive
                        ? AppMotion.duration(AppMotion.medium, context)
                        : animationDuration,
                    isSelected: i == selectedIndex,
                    builder: (context, animation) {
                      final info = _NavigationDestinationInfo(
                        index: i,
                        selectedIndex: selectedIndex,
                        totalNumberOfDestinations: destinations.length,
                        selectedAnimation: animation,
                        labelBehavior: effectiveLabelBehavior,
                        indicatorColor: indicatorColor,
                        indicatorShape: indicatorShape,
                        overlayColor: overlayColor,
                        onTap: _handleTap(i),
                        labelTextStyle: labelTextStyle,
                        labelPadding: labelPadding,
                        useSlidingIndicator: useSlidingIndicator,
                        labelReveal: labelReveal,
                        iconScale: iconScale,
                        compact: isPhoneLandscape,
                        child: destinations[i],
                      );
                      return useSlidingIndicator
                          ? PressableScale(
                              pressedScale: 0.93,
                              enableHoverLift: false,
                              child: info,
                            )
                          : info;
                    },
                  ),
                ),
            ],
          );
        }

        if (!isExpressive) {
          return SizedBox(
            height: effectiveHeight,
            width:
                destinations.length * effectiveSlotWidth +
                2 * _kIndicatorPaddingInt,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: effectiveBg,
                shape: RoundedSuperellipseBorder(
                  side: defaults.borderSide,
                  borderRadius: _kBorderRadius,
                ),
              ),
              child: Padding(
                padding: _kIndicatorPadding,
                child: Semantics(
                  role: .tabBar,
                  explicitChildNodes: true,
                  container: true,
                  child: buildDestinationsRow(useSlidingIndicator: false),
                ),
              ),
            ),
          );
        }

        final naturalWidth =
            destinations.length * effectiveSlotWidth +
            2 * _kIndicatorPaddingInt;

        return LayoutBuilder(
          builder: (context, constraints) {
            final fullWidth = constraints.maxWidth.isFinite
                ? math.min(naturalWidth, constraints.maxWidth)
                : naturalWidth;
            final frame = FloatingBubbleMotion.evaluate(
              collapseProgress,
              fullWidth: fullWidth,
              fullHeight: effectiveHeight,
              reduced: level == AppMotionLevel.reduced,
              destinationCount: destinations.length,
            );
            if (frame.shellOpacity <= 0.001) {
              return SizedBox(height: effectiveHeight, width: fullWidth);
            }

            final dynamicRadius = BorderRadius.all(
              Radius.circular(frame.height / 2),
            );
            final pillBg = useBlur
                ? colorScheme.surfaceContainerHigh.withValues(
                    alpha: isDark ? 0.80 : 0.86,
                  )
                : colorScheme.surfaceContainerHigh;
            final pillBorder = BorderSide(
              color: colorScheme.outlineVariant.withValues(
                alpha: isDark ? 0.24 : 0.36,
              ),
            );
            final activeIndicatorColor =
                indicatorColor ??
                navigationBarTheme.indicatorColor ??
                colorScheme.secondaryContainer;

            final indicatorPad = isPhoneLandscape
                ? 3.0
                : ui.lerpDouble(
                    3.0,
                    4.0,
                    ((frame.height - 34.0) / 30.0).clamp(0.0, 1.0),
                  )!;
            final Widget unifiedDestinations = Padding(
              padding: EdgeInsets.all(indicatorPad),
              child: Semantics(
                role: .tabBar,
                explicitChildNodes: true,
                container: true,
                child: LayoutBuilder(
                  builder: (context, innerConstraints) {
                    final count = destinations.length;
                    final slotWidth = innerConstraints.maxWidth / count;
                    final visualIndex = isRtl
                        ? (count - 1 - selectedIndex)
                        : selectedIndex;
                    return Stack(
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: visualIndex.toDouble()),
                          duration: AppMotion.duration(
                            AppMotion.bubbleSlide,
                            context,
                          ),
                          curve: AppMotion.curve(AppMotion.spring, context),
                          builder: (context, animatedIndex, child) {
                            return Positioned(
                              key: const ValueKey(
                                'floating_nav_active_indicator',
                              ),
                              left: animatedIndex * slotWidth,
                              top: 0,
                              bottom: 0,
                              width: slotWidth,
                              child: child!,
                            );
                          },
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: activeIndicatorColor,
                              shape:
                                  indicatorShape ??
                                  navigationBarTheme.indicatorShape ??
                                  RoundedSuperellipseBorder(
                                    borderRadius: dynamicRadius,
                                  ),
                              shadows: level == AppMotionLevel.off
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: colorScheme.primary.withValues(
                                          alpha: isDark ? 0.22 : 0.14,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                            ),
                          ),
                        ),
                        buildDestinationsRow(
                          useSlidingIndicator: true,
                          labelReveal: frame.labelReveal,
                          iconScale: frame.iconScale,
                        ),
                      ],
                    );
                  },
                ),
              ),
            );

            Widget barContent = ClipRRect(
              borderRadius: dynamicRadius,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: pillBg,
                  shape: RoundedSuperellipseBorder(
                    side: pillBorder,
                    borderRadius: dynamicRadius,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (frame.glowOpacity > 0.001)
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: dynamicRadius,
                            color: colorScheme.primary.withValues(
                              alpha: (isDark ? 0.12 : 0.08) * frame.glowOpacity,
                            ),
                          ),
                        ),
                      ),
                    unifiedDestinations,
                  ],
                ),
              ),
            );

            if (useBlur) {
              barContent = ClipRRect(
                borderRadius: dynamicRadius,
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: barContent,
                ),
              );
            }

            final capsule = Container(
              height: frame.height,
              width: frame.width,
              decoration: BoxDecoration(
                borderRadius: dynamicRadius,
                boxShadow: level == AppMotionLevel.off
                    ? null
                    : [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(
                            alpha: (isDark ? 0.34 : 0.12) * frame.shellOpacity,
                          ),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
              ),
              child: barContent,
            );

            return SizedBox(
              height: effectiveHeight,
              width: fullWidth,
              child: Center(
                child: IgnorePointer(
                  ignoring: frame.ignorePointer,
                  child: Transform.translate(
                    offset: Offset(0, frame.dy),
                    child: Opacity(
                      opacity: frame.shellOpacity,
                      child: capsule,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

class FloatingNavigationDestination extends StatelessWidget {
  const FloatingNavigationDestination({
    super.key,
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.tooltip,
    this.enabled = true,
  });

  final Widget icon;

  final Widget? selectedIcon;

  final String label;

  final String? tooltip;

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final info = _NavigationDestinationInfo.of(context);
    const selectedState = <WidgetState>{WidgetState.selected};
    const unselectedState = <WidgetState>{};
    const disabledState = <WidgetState>{WidgetState.disabled};

    final navigationBarTheme = NavigationBarTheme.of(context);
    final defaults = _NavigationBarDefaultsM3(context);
    final animation = info.selectedAnimation;
    final enabled = this.enabled && info.onTap != null;

    return Stack(
      alignment: .center,
      clipBehavior: .none,
      children: [
        if (!info.useSlidingIndicator)
          NavigationIndicator(
            animation: animation,
            shape:
                info.indicatorShape ??
                navigationBarTheme.indicatorShape ??
                defaults.indicatorShape!,
            color:
                info.indicatorColor ??
                navigationBarTheme.indicatorColor ??
                defaults.indicatorColor!,
          ),
        _NavigationDestinationBuilder(
          label: label,
          tooltip: tooltip,
          enabled: enabled,
          buildIcon: (context) {
            final IconThemeData rawSelectedIconTheme =
                navigationBarTheme.iconTheme?.resolve(selectedState) ??
                defaults.iconTheme!.resolve(selectedState)!;
            final IconThemeData rawUnselectedIconTheme =
                navigationBarTheme.iconTheme?.resolve(unselectedState) ??
                defaults.iconTheme!.resolve(unselectedState)!;
            final IconThemeData rawDisabledIconTheme =
                navigationBarTheme.iconTheme?.resolve(disabledState) ??
                defaults.iconTheme!.resolve(disabledState)!;
            final IconThemeData selectedIconTheme = info.compact
                ? rawSelectedIconTheme.copyWith(size: 20.0)
                : rawSelectedIconTheme;
            final IconThemeData unselectedIconTheme = info.compact
                ? rawUnselectedIconTheme.copyWith(size: 20.0)
                : rawUnselectedIconTheme;
            final IconThemeData disabledIconTheme = info.compact
                ? rawDisabledIconTheme.copyWith(size: 20.0)
                : rawDisabledIconTheme;

            final Widget selectedIconWidget = IconTheme.merge(
              data: enabled ? selectedIconTheme : disabledIconTheme,
              child: selectedIcon ?? icon,
            );
            final Widget unselectedIconWidget = IconTheme.merge(
              data: enabled ? unselectedIconTheme : disabledIconTheme,
              child: icon,
            );
            return _StatusTransitionWidgetBuilder(
              animation: animation,
              builder: (context, child) {
                final resolved = animation.isForwardOrCompleted
                    ? selectedIconWidget
                    : unselectedIconWidget;
                if (info.iconScale >= 0.999) return resolved;
                return Align(
                  widthFactor: info.iconScale,
                  heightFactor: info.iconScale,
                  child: Transform.scale(
                    scale: info.iconScale,
                    child: resolved,
                  ),
                );
              },
            );
          },
          buildLabel: (context) {
            if (info.labelReveal <= 0.001) {
              return const SizedBox.shrink();
            }
            final TextStyle? effectiveSelectedLabelTextStyle =
                info.labelTextStyle?.resolve(selectedState) ??
                navigationBarTheme.labelTextStyle?.resolve(selectedState) ??
                defaults.labelTextStyle!.resolve(selectedState);
            final TextStyle? effectiveUnselectedLabelTextStyle =
                info.labelTextStyle?.resolve(unselectedState) ??
                navigationBarTheme.labelTextStyle?.resolve(unselectedState) ??
                defaults.labelTextStyle!.resolve(unselectedState);
            final TextStyle? effectiveDisabledLabelTextStyle =
                info.labelTextStyle?.resolve(disabledState) ??
                navigationBarTheme.labelTextStyle?.resolve(disabledState) ??
                defaults.labelTextStyle!.resolve(disabledState);
            final EdgeInsetsGeometry labelPadding = info.compact
                ? const EdgeInsets.only(top: 1.5)
                : info.labelPadding ??
                      navigationBarTheme.labelPadding ??
                      defaults.labelPadding!;

            final rawTextStyle = enabled
                ? animation.isForwardOrCompleted
                      ? effectiveSelectedLabelTextStyle
                      : effectiveUnselectedLabelTextStyle
                : effectiveDisabledLabelTextStyle;
            final textStyle = info.compact
                ? rawTextStyle?.copyWith(fontSize: 11.0, height: 1.05)
                : rawTextStyle;

            final labelWidget = Padding(
              padding: labelPadding,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: _kMaxLabelTextScaleFactor,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    uiTx(label),
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle,
                  ),
                ),
              ),
            );
            if (info.labelReveal >= 0.999) return labelWidget;
            return Opacity(
              opacity: info.labelReveal,
              child: Transform.scale(
                scale: 0.78 + 0.22 * info.labelReveal,
                alignment: Alignment.topCenter,
                child: labelWidget,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _NavigationDestinationBuilder extends StatefulWidget {
  const _NavigationDestinationBuilder({
    required this.buildIcon,
    required this.buildLabel,
    required this.label,
    this.tooltip,
    this.enabled = true,
  });

  final WidgetBuilder buildIcon;

  final WidgetBuilder buildLabel;

  final String label;

  final String? tooltip;

  final bool enabled;

  @override
  State<_NavigationDestinationBuilder> createState() =>
      _NavigationDestinationBuilderState();
}

class _NavigationDestinationBuilderState
    extends State<_NavigationDestinationBuilder> {
  final GlobalKey iconKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final info = _NavigationDestinationInfo.of(context);
    final navigationBarTheme = NavigationBarTheme.of(context);
    final defaults = _NavigationBarDefaultsM3(context);
    final selected = info.index == info.selectedIndex;
    final colors = Theme.of(context).colorScheme;
    final overlayColor =
        info.overlayColor ??
        navigationBarTheme.overlayColor ??
        WidgetStateProperty.resolveWith<Color?>((states) {
          final color = selected
              ? colors.onSecondaryContainer
              : colors.onSurfaceVariant;
          if (states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.focused)) {
            return color.withValues(alpha: .1);
          }
          if (states.contains(WidgetState.hovered)) {
            return color.withValues(alpha: .08);
          }
          return Colors.transparent;
        });

    // Paint ink above the indicator so the selected background cannot hide it.
    final child = Material(
      type: .transparency,
      child: InkWell(
        customBorder:
            info.indicatorShape ??
            navigationBarTheme.indicatorShape ??
            defaults.indicatorShape,
        overlayColor: overlayColor,
        onTap: widget.enabled ? info.onTap : null,
        canRequestFocus: widget.enabled,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0 * info.labelReveal),
          child: _NavigationBarDestinationLayout(
            icon: widget.buildIcon(context),
            iconKey: iconKey,
            label: widget.buildLabel(context),
            labelReveal: info.labelReveal,
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        role: .tab,
        selected: selected,
        enabled: widget.enabled,
        button: true,
        child: Stack(
          alignment: .center,
          children: [
            _NavigationBarDestinationTooltip(
              message: widget.tooltip ?? widget.label,
              child: child,
            ),
            if (!kIsWeb)
              Semantics(
                label: MaterialLocalizations.of(context).tabLabel(
                  tabIndex: info.index + 1,
                  tabCount: info.totalNumberOfDestinations,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavigationDestinationInfo extends InheritedWidget {
  const _NavigationDestinationInfo({
    required this.index,
    required this.selectedIndex,
    required this.totalNumberOfDestinations,
    required this.selectedAnimation,
    required this.labelBehavior,
    required this.indicatorColor,
    required this.indicatorShape,
    required this.overlayColor,
    required this.onTap,
    this.labelTextStyle,
    this.labelPadding,
    this.useSlidingIndicator = false,
    this.labelReveal = 1.0,
    this.iconScale = 1.0,
    this.compact = false,
    required super.child,
  });

  final int index;

  final int selectedIndex;

  final int totalNumberOfDestinations;

  final Animation<double> selectedAnimation;

  final NavigationDestinationLabelBehavior labelBehavior;

  final Color? indicatorColor;

  final ShapeBorder? indicatorShape;

  final WidgetStateProperty<Color?>? overlayColor;

  final VoidCallback? onTap;

  final WidgetStateProperty<TextStyle?>? labelTextStyle;

  final EdgeInsetsGeometry? labelPadding;

  final bool useSlidingIndicator;

  final double labelReveal;

  final double iconScale;

  final bool compact;

  static _NavigationDestinationInfo of(BuildContext context) {
    final _NavigationDestinationInfo? result = context
        .dependOnInheritedWidgetOfExactType<_NavigationDestinationInfo>();
    assert(
      result != null,
      'Navigation destinations need a _NavigationDestinationInfo parent, '
      'which is usually provided by NavigationBar.',
    );
    return result!;
  }

  @override
  bool updateShouldNotify(_NavigationDestinationInfo oldWidget) {
    return index != oldWidget.index ||
        selectedIndex != oldWidget.selectedIndex ||
        totalNumberOfDestinations != oldWidget.totalNumberOfDestinations ||
        selectedAnimation != oldWidget.selectedAnimation ||
        labelBehavior != oldWidget.labelBehavior ||
        indicatorColor != oldWidget.indicatorColor ||
        indicatorShape != oldWidget.indicatorShape ||
        overlayColor != oldWidget.overlayColor ||
        labelTextStyle != oldWidget.labelTextStyle ||
        labelPadding != oldWidget.labelPadding ||
        useSlidingIndicator != oldWidget.useSlidingIndicator ||
        labelReveal != oldWidget.labelReveal ||
        iconScale != oldWidget.iconScale ||
        onTap != oldWidget.onTap;
  }
}

class NavigationIndicator extends StatelessWidget {
  const NavigationIndicator({
    super.key,
    required this.animation,
    this.color,
    this.shape = _kNavigationShape,
    this.width = _kIndicatorWidth,
    this.height = _kIndicatorHeight,
  });

  final Animation<double> animation;

  final Color? color;

  final ShapeBorder shape;

  final double width;

  final double height;

  static final _anim = Tween<double>(
    begin: .5,
    end: 1.0,
  ).chain(CurveTween(curve: Curves.easeInOutCubicEmphasized));

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final double scale = animation.isDismissed
            ? 0.0
            : _anim.evaluate(animation);

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(scale, 1.0, 1.0),
          child: child,
        );
      },

      child: _StatusTransitionWidgetBuilder(
        animation: animation,
        builder: (context, child) {
          return _SelectableAnimatedBuilder(
            isSelected: animation.isForwardOrCompleted,
            duration: const Duration(milliseconds: 100),
            alwaysDoFullAnimation: true,
            builder: (context, fadeAnimation) {
              return FadeTransition(
                opacity: fadeAnimation,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: shape,
                    color: color ?? Theme.of(context).colorScheme.secondary,
                  ),
                  child: SizedBox(
                    width: width,
                    height: height,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _NavigationBarDestinationLayout extends StatelessWidget {
  const _NavigationBarDestinationLayout({
    required this.icon,
    required this.iconKey,
    required this.label,
    required this.labelReveal,
  });

  final Widget icon;

  final GlobalKey iconKey;

  final Widget label;

  final double labelReveal;

  @override
  Widget build(BuildContext context) {
    return _DestinationLayoutAnimationBuilder(
      builder: (context, animation) {
        return CustomMultiChildLayout(
          delegate: _NavigationDestinationLayoutDelegate(
            animation: animation,
            labelReveal: labelReveal,
          ),
          children: <Widget>[
            LayoutId(
              id: _NavigationDestinationLayoutDelegate.iconId,
              child: KeyedSubtree(key: iconKey, child: icon),
            ),
            LayoutId(
              id: _NavigationDestinationLayoutDelegate.labelId,
              child: FadeTransition(
                alwaysIncludeSemantics: true,
                opacity: animation,
                child: label,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DestinationLayoutAnimationBuilder extends StatelessWidget {
  const _DestinationLayoutAnimationBuilder({required this.builder});

  final Widget Function(BuildContext, Animation<double>) builder;

  @override
  Widget build(BuildContext context) {
    final info = _NavigationDestinationInfo.of(context);
    switch (info.labelBehavior) {
      case NavigationDestinationLabelBehavior.alwaysShow:
        return builder(context, kAlwaysCompleteAnimation);
      case NavigationDestinationLabelBehavior.alwaysHide:
        return builder(context, kAlwaysDismissedAnimation);
      case NavigationDestinationLabelBehavior.onlyShowSelected:
        return _CurvedAnimationBuilder(
          animation: info.selectedAnimation,
          curve: Curves.easeInOutCubicEmphasized,
          reverseCurve: Curves.easeInOutCubicEmphasized.flipped,
          builder: builder,
        );
    }
  }
}

class _NavigationBarDestinationTooltip extends StatelessWidget {
  const _NavigationBarDestinationTooltip({
    required this.message,
    required this.child,
  });

  final String message;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      verticalOffset: 34,
      excludeFromSemantics: true,
      preferBelow: false,
      child: child,
    );
  }
}

class _NavigationDestinationLayoutDelegate extends MultiChildLayoutDelegate {
  _NavigationDestinationLayoutDelegate({
    required this.animation,
    required this.labelReveal,
  }) : super(relayout: animation);

  final Animation<double> animation;
  final double labelReveal;

  static const int iconId = 1;

  static const int labelId = 2;

  @override
  void performLayout(Size size) {
    double halfWidth(Size size) => size.width / 2;
    double halfHeight(Size size) => size.height / 2;

    final Size iconSize = layoutChild(iconId, BoxConstraints.loose(size));
    final Size labelSize = layoutChild(labelId, BoxConstraints.loose(size));

    final double effectiveReveal = animation.value * labelReveal;
    final double yPositionOffset =
        halfHeight(iconSize) + halfHeight(labelSize) * effectiveReveal;
    final double iconYPosition = halfHeight(size) - yPositionOffset;
    final double labelTuckUp = (1.0 - labelReveal) * (labelSize.height * 0.75);

    positionChild(
      iconId,
      Offset(
        halfWidth(size) - halfWidth(iconSize),
        iconYPosition,
      ),
    );

    positionChild(
      labelId,
      Offset(
        halfWidth(size) - halfWidth(labelSize),
        iconYPosition + iconSize.height - labelTuckUp,
      ),
    );
  }

  @override
  bool shouldRelayout(_NavigationDestinationLayoutDelegate oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.labelReveal != labelReveal;
  }
}

class _StatusTransitionWidgetBuilder extends StatusTransitionWidget {
  const _StatusTransitionWidgetBuilder({
    required super.animation,
    required this.builder,
    // ignore: unused_element_parameter
    this.child,
  });

  final TransitionBuilder builder;

  final Widget? child;

  @override
  Widget build(BuildContext context) => builder(context, child);
}

class _SelectableAnimatedBuilder extends StatefulWidget {
  const _SelectableAnimatedBuilder({
    required this.isSelected,
    this.duration = const Duration(milliseconds: 200),
    this.alwaysDoFullAnimation = false,
    required this.builder,
  });

  final bool isSelected;

  final Duration duration;

  final bool alwaysDoFullAnimation;

  final Widget Function(BuildContext, Animation<double>) builder;

  @override
  _SelectableAnimatedBuilderState createState() =>
      _SelectableAnimatedBuilderState();
}

class _SelectableAnimatedBuilderState extends State<_SelectableAnimatedBuilder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.duration = widget.duration;
    _controller.value = widget.isSelected ? 1.0 : 0.0;
  }

  @override
  void didUpdateWidget(_SelectableAnimatedBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.isSelected != widget.isSelected) {
      if (widget.isSelected) {
        _controller.forward(from: widget.alwaysDoFullAnimation ? 0 : null);
      } else {
        _controller.reverse(from: widget.alwaysDoFullAnimation ? 1 : null);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _controller);
  }
}

class _CurvedAnimationBuilder extends StatefulWidget {
  const _CurvedAnimationBuilder({
    required this.animation,
    required this.curve,
    required this.reverseCurve,
    required this.builder,
  });

  final Animation<double> animation;
  final Curve curve;
  final Curve reverseCurve;
  final Widget Function(BuildContext, Animation<double>) builder;

  @override
  _CurvedAnimationBuilderState createState() => _CurvedAnimationBuilderState();
}

class _CurvedAnimationBuilderState extends State<_CurvedAnimationBuilder> {
  late AnimationStatus _animationDirection;
  AnimationStatus? _preservedDirection;

  @override
  void initState() {
    super.initState();
    _animationDirection = widget.animation.status;
    _updateStatus(widget.animation.status);
    widget.animation.addStatusListener(_updateStatus);
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_updateStatus);
    super.dispose();
  }

  void _updateStatus(AnimationStatus status) {
    if (_animationDirection != status) {
      setState(() {
        _animationDirection = status;
      });
    }
    switch (status) {
      case AnimationStatus.forward || AnimationStatus.reverse
          when _preservedDirection != null:
        break;
      case AnimationStatus.forward || AnimationStatus.reverse:
        setState(() {
          _preservedDirection = status;
        });
      case AnimationStatus.completed || AnimationStatus.dismissed:
        setState(() {
          _preservedDirection = null;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final shouldUseForwardCurve =
        (_preservedDirection ?? _animationDirection) != AnimationStatus.reverse;

    final Animation<double> curvedAnimation = CurveTween(
      curve: shouldUseForwardCurve ? widget.curve : widget.reverseCurve,
    ).animate(widget.animation);

    return widget.builder(context, curvedAnimation);
  }
}

class _NavigationBarDefaultsM3 extends NavigationBarThemeData {
  _NavigationBarDefaultsM3(this.context)
    : super(
        height: _kNavigationHeight,
        elevation: 3.0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      );

  final BuildContext context;
  late final _colors = Theme.of(context).colorScheme;
  late final _textTheme = Theme.of(context).textTheme;

  BorderSide get borderSide => _colors.isDark
      ? const BorderSide(color: Color(0x08FFFFFF))
      : const BorderSide(color: Color(0x08000000));

  @override
  Color? get backgroundColor => _colors.surfaceContainer;

  @override
  Color? get shadowColor => Colors.transparent;

  @override
  Color? get surfaceTintColor => Colors.transparent;

  @override
  WidgetStateProperty<IconThemeData?>? get iconTheme {
    return WidgetStateProperty.resolveWith((Set<WidgetState> states) {
      return IconThemeData(
        size: 24.0,
        color: states.contains(WidgetState.disabled)
            ? _colors.onSurfaceVariant.withValues(alpha: 0.38)
            : states.contains(WidgetState.selected)
            ? _colors.onSecondaryContainer
            : _colors.onSurfaceVariant,
      );
    });
  }

  @override
  Color? get indicatorColor =>
      _colors.secondaryContainer.withValues(alpha: .8);

  @override
  ShapeBorder? get indicatorShape => _kNavigationShape;

  @override
  WidgetStateProperty<TextStyle?>? get labelTextStyle {
    return WidgetStateProperty.resolveWith((Set<WidgetState> states) {
      final TextStyle style = _textTheme.labelMedium!;
      return style.apply(
        color: states.contains(WidgetState.disabled)
            ? _colors.onSurfaceVariant.withValues(alpha: 0.38)
            : states.contains(WidgetState.selected)
            ? _colors.onSecondaryContainer
            : _colors.onSurfaceVariant,
      );
    });
  }

  @override
  EdgeInsetsGeometry? get labelPadding => const EdgeInsets.only(top: 2);
}
