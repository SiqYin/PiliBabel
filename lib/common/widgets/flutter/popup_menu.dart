// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// ignore_for_file: prefer_initializing_formals

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide PopupMenuItem;
import 'package:material_ui/material_ui.dart' as material show PopupMenuItem;

const _kDefaultPopupMenuPadding = EdgeInsets.all(8);
const _kMd3eMenuContainerRadius = BorderRadius.all(Radius.circular(16));
const _kMd3eMenuItemRadius = BorderRadius.all(Radius.circular(12));
const _kMd3eMenuItemSelectedRadius = BorderRadius.all(Radius.circular(12));

Future<T?> showStaticPositionMenu<T>({
  required BuildContext context,
  required List<PopupMenuEntry<T>> items,
  T? initialValue,
  double? elevation,
  Color? shadowColor,
  Color? surfaceTintColor,
  ShapeBorder? shape,
  EdgeInsetsGeometry? menuPadding,
  Color? color,
  bool useRootNavigator = false,
  BoxConstraints? constraints,
  EdgeInsetsGeometry? menuItemOuterPadding,
  Color? menuItemStateLayerColor,
  Clip clipBehavior = Clip.antiAlias,
  RouteSettings? routeSettings,
  AnimationStyle? popUpAnimationStyle,
  bool? requestFocus,
}) {
  final button = context.findRenderObject();
  final overlay = Overlay.maybeOf(context)?.context.findRenderObject();
  if (button is! RenderBox ||
      overlay is! RenderBox ||
      !button.attached ||
      !overlay.attached ||
      !button.hasSize ||
      !overlay.hasSize) {
    return Future<T?>.value();
  }
  final buttonTopLeft = button.localToGlobal(Offset.zero, ancestor: overlay);
  final buttonBottomRight = button.localToGlobal(
    button.size.bottomRight(Offset.zero),
    ancestor: overlay,
  );
  final buttonRect = Rect.fromPoints(buttonTopLeft, buttonBottomRight);
  final wrappedItems = _wrapPopupMenuItems(
    items,
    initialValue,
    menuItemOuterPadding,
    menuItemStateLayerColor,
  );
  final effectiveMenuPadding =
      menuPadding ?? _PopupMenuDefaultsM3(context).menuPadding!;

  if (AppDesignConfig.isExpressive) {
    final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
    final capturedThemes = InheritedTheme.capture(
      from: context,
      to: navigator.context,
    );
    final expandDuration = AppMotion.duration(
      popUpAnimationStyle?.duration ?? const Duration(milliseconds: 140),
      context,
    );
    final collapseDuration = AppMotion.duration(
      popUpAnimationStyle?.reverseDuration ?? const Duration(milliseconds: 100),
      context,
    );
    final mediaPadding = MediaQuery.paddingOf(context);
    final estimatedHeight = _estimatePopupMenuHeight(
      wrappedItems,
      effectiveMenuPadding,
    );

    return navigator.push<T>(
      _ExpressiveGlassMenuRoute<T>(
        buttonRect: buttonRect,
        overlaySize: overlay.size,
        safePadding: mediaPadding,
        estimatedHeight: estimatedHeight,
        items: wrappedItems,
        capturedThemes: capturedThemes,
        menuPadding: effectiveMenuPadding,
        elevation: elevation,
        shadowColor: shadowColor,
        shape: shape,
        color: color,
        constraints: constraints,
        clipBehavior: clipBehavior,
        expandDuration: expandDuration,
        collapseDuration: collapseDuration,
        barrierLabel: MaterialLocalizations.of(context).menuDismissLabel,
        settings: routeSettings,
        requestFocus: requestFocus,
      ),
    );
  }

  final position = RelativeRect.fromRect(
    buttonRect,
    Offset.zero & overlay.size,
  );
  return showMenu<T>(
    context: context,
    position: position,
    items: wrappedItems,
    initialValue: initialValue,
    elevation: elevation ?? _PopupMenuDefaultsM3(context).elevation,
    shadowColor: shadowColor ?? _PopupMenuDefaultsM3(context).shadowColor,
    surfaceTintColor:
        surfaceTintColor ?? _PopupMenuDefaultsM3(context).surfaceTintColor,
    shape: shape ?? _PopupMenuDefaultsM3(context).shape,
    menuPadding: effectiveMenuPadding,
    color: color ?? _PopupMenuDefaultsM3(context).color,
    useRootNavigator: useRootNavigator,
    constraints: constraints,
    clipBehavior: clipBehavior,
    routeSettings: routeSettings,
    popUpAnimationStyle: popUpAnimationStyle,
    requestFocus: requestFocus,
  );
}

double _estimatePopupMenuHeight<T>(
  List<PopupMenuEntry<T>> items,
  EdgeInsetsGeometry menuPadding,
) {
  var total = menuPadding.resolve(TextDirection.ltr).vertical;
  for (final item in items) {
    total += item.height;
  }
  return total;
}

class _AnchoredMenuLayoutDelegate extends SingleChildLayoutDelegate {
  _AnchoredMenuLayoutDelegate({
    required this.buttonRect,
    required this.safePadding,
    required this.openBelow,
    required this.alignRight,
    required this.gap,
    required this.edgeInset,
  });

  final Rect buttonRect;
  final EdgeInsets safePadding;
  final bool openBelow;
  final bool alignRight;
  final double gap;
  final double edgeInset;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final safeTop = safePadding.top + edgeInset;
    final safeBottom = constraints.maxHeight - safePadding.bottom - edgeInset;
    final safeLeft = safePadding.left + edgeInset;
    final safeRight = constraints.maxWidth - safePadding.right - edgeInset;
    final availHeight = openBelow
        ? safeBottom - (buttonRect.bottom + gap)
        : (buttonRect.top - gap) - safeTop;
    final maxWidth = math.max(136.0, math.min(280.0, safeRight - safeLeft));
    final maxHeight = math.max(80.0, availHeight);
    return BoxConstraints(
      minWidth: 136.0,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final safeTop = safePadding.top + edgeInset;
    final safeBottom = size.height - safePadding.bottom - edgeInset;
    final safeLeft = safePadding.left + edgeInset;
    final safeRight = size.width - safePadding.right - edgeInset;

    final rawX = alignRight
        ? buttonRect.right - childSize.width
        : buttonRect.left;
    final dx = rawX.clamp(
      safeLeft,
      math.max(safeLeft, safeRight - childSize.width),
    ).toDouble();

    final rawY = openBelow
        ? buttonRect.bottom + gap
        : buttonRect.top - gap - childSize.height;
    final dy = rawY.clamp(
      safeTop,
      math.max(safeTop, safeBottom - childSize.height),
    ).toDouble();
    return Offset(dx, dy);
  }

  @override
  bool shouldRelayout(covariant _AnchoredMenuLayoutDelegate oldDelegate) {
    return oldDelegate.buttonRect != buttonRect ||
        oldDelegate.safePadding != safePadding ||
        oldDelegate.openBelow != openBelow ||
        oldDelegate.alignRight != alignRight ||
        oldDelegate.gap != gap ||
        oldDelegate.edgeInset != edgeInset;
  }
}

class _ExpressiveGlassMenuRoute<T> extends PopupRoute<T> {
  _ExpressiveGlassMenuRoute({
    required this.buttonRect,
    required this.overlaySize,
    required this.safePadding,
    required this.estimatedHeight,
    required this.items,
    required this.capturedThemes,
    required this.menuPadding,
    required this.expandDuration,
    required this.collapseDuration,
    this.elevation,
    this.shadowColor,
    this.shape,
    this.color,
    this.constraints,
    this.clipBehavior = Clip.antiAlias,
    this.barrierLabel,
    super.settings,
    super.requestFocus,
  }) {
    final safeTop = safePadding.top + _edgeInset;
    final safeBottom = overlaySize.height - safePadding.bottom - _edgeInset;
    final spaceBelow = safeBottom - (buttonRect.bottom + _gap);
    final spaceAbove = (buttonRect.top - _gap) - safeTop;
    _openBelow =
        estimatedHeight <= spaceBelow ||
        (spaceBelow >= spaceAbove && spaceBelow >= 140.0);
    _alignRight = buttonRect.center.dx >= overlaySize.width * 0.5;
  }

  static const double _gap = 6.0;
  static const double _edgeInset = 8.0;

  final Rect buttonRect;
  final Size overlaySize;
  final EdgeInsets safePadding;
  final double estimatedHeight;
  final List<PopupMenuEntry<T>> items;
  final CapturedThemes capturedThemes;
  final EdgeInsetsGeometry menuPadding;
  final Duration expandDuration;
  final Duration collapseDuration;
  final double? elevation;
  final Color? shadowColor;
  final ShapeBorder? shape;
  final Color? color;
  final BoxConstraints? constraints;
  final Clip clipBehavior;

  late final bool _openBelow;
  late final bool _alignRight;

  @override
  final String? barrierLabel;

  @override
  bool get barrierDismissible => true;

  @override
  Color? get barrierColor => null;

  @override
  Duration get transitionDuration => expandDuration;

  @override
  Duration get reverseTransitionDuration => collapseDuration;

  Widget _buildItemsList() {
    Widget list = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items,
    );
    if (Get.isRegistered<UiTranslateService>()) {
      list = Obx(() {
        UiTranslateService.to.revision.value;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        );
      });
    }
    return Padding(
      padding: menuPadding,
      child: list,
    );
  }

  Widget _buildFrostedSurface(BuildContext context, double fadeProgress) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final glassStyle = GlassStyle.resolve(context, tier: GlassTier.elevated);
    final intensity = AppDesignConfig.glassIntensity.value;
    final effectiveRadius = switch (shape) {
      RoundedRectangleBorder(:final borderRadius) =>
        borderRadius.resolve(TextDirection.ltr),
      _ => AppShapes.menuRadius,
    };

    Widget body = SingleChildScrollView(
      primary: false,
      child: IntrinsicWidth(
        stepWidth: 16.0,
        child: _buildItemsList(),
      ),
    );
    if (constraints != null) {
      body = ConstrainedBox(constraints: constraints!, child: body);
    }

    final useBlur = glassStyle.blurEnabled && color == null;
    if (useBlur) {
      final fillAlpha = switch ((isDark, glassStyle.isOled, intensity)) {
        (false, _, AppGlassIntensity.subtle) => 0.72,
        (false, _, AppGlassIntensity.standard) => 0.64,
        (false, _, AppGlassIntensity.rich) => 0.56,
        (true, true, AppGlassIntensity.subtle) => 0.74,
        (true, true, AppGlassIntensity.standard) => 0.66,
        (true, true, AppGlassIntensity.rich) => 0.58,
        (true, false, AppGlassIntensity.subtle) => 0.68,
        (true, false, AppGlassIntensity.standard) => 0.60,
        (true, false, AppGlassIntensity.rich) => 0.52,
      };
      final baseSurface = glassStyle.isOled
          ? const Color(0xFF1A1A1E)
          : colorScheme.surfaceContainerHigh;
      final fillColor = Color.alphaBlend(
        colorScheme.primary.withValues(alpha: isDark ? 0.03 : 0.025),
        baseSurface.withValues(alpha: fillAlpha),
      );
      final sigma = glassStyle.sigma.clamp(18.0, 32.0) * fadeProgress;

      final content = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: effectiveRadius,
          border: Border.all(color: glassStyle.borderColor, width: 1.0),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(glassStyle.topHighlightColor, fillColor),
              fillColor,
            ],
            stops: const [0.0, 0.34],
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: body,
        ),
      );

      final clipped = ClipRRect(
        borderRadius: effectiveRadius,
        clipBehavior: clipBehavior,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: content,
        ),
      );

      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: effectiveRadius,
          boxShadow: [
            BoxShadow(
              color: glassStyle.shadowColor.withValues(
                alpha: (glassStyle.shadowColor.a * 1.15).clamp(0.14, 0.55),
              ),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: clipped,
      );
    }

    // Blur disabled / reduced motion / custom opaque color: strictly opaque surface.
    final opaqueColor = color ?? colorScheme.surfaceContainerHigh;
    final opaqueBorder =
        shape ??
        RoundedRectangleBorder(
          borderRadius: effectiveRadius,
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(
              alpha: isDark ? 0.28 : 0.42,
            ),
          ),
        );
    return Material(
      color: opaqueColor,
      surfaceTintColor: Colors.transparent,
      elevation: elevation ?? 6,
      shadowColor: shadowColor ?? colorScheme.shadow,
      shape: opaqueBorder,
      clipBehavior: clipBehavior,
      child: body,
    );
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final anchorAlignment = Alignment(
      _alignRight ? 1.0 : -1.0,
      _openBelow ? -1.0 : 1.0,
    );
    return capturedThemes.wrap(
      CustomSingleChildLayout(
        delegate: _AnchoredMenuLayoutDelegate(
          buttonRect: buttonRect,
          safePadding: safePadding,
          openBelow: _openBelow,
          alignRight: _alignRight,
          gap: _gap,
          edgeInset: _edgeInset,
        ),
        child: AnimatedBuilder(
          animation: animation,
          builder: (menuContext, _) {
            final t = animation.value.clamp(0.0, 1.0);
            final isReversing = animation.status == AnimationStatus.reverse;
            final double scale;
            final double dy;
            final double opacity;
            if (isReversing) {
              final curve = Curves.easeInCubic.transform(t);
              scale = 0.88 + 0.12 * curve;
              dy = (_openBelow ? -4.0 : 4.0) * (1.0 - curve);
              opacity = curve;
            } else {
              final curve = Curves.easeOutCubic.transform(t);
              scale = 0.86 + 0.14 * curve;
              dy = (_openBelow ? -6.0 : 6.0) * (1.0 - curve);
              opacity = Curves.easeOut.transform((t / 0.70).clamp(0.0, 1.0));
            }
            return Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, dy),
                child: Transform.scale(
                  scale: scale,
                  alignment: anchorAlignment,
                  child: _buildFrostedSurface(
                    menuContext,
                    opacity.clamp(0.0, 1.0),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

List<PopupMenuEntry<T>> _wrapPopupMenuItems<T>(
  List<PopupMenuEntry<T>> items,
  T? initialValue,
  EdgeInsetsGeometry? menuItemOuterPadding,
  Color? menuItemStateLayerColor,
) {
  return items.map((item) {
    if (item is material.PopupMenuItem<T>) {
      return CustomPopupMenuItem<T>(
        value: item.value,
        height: item.height,
        selected: initialValue != null && item.represents(initialValue),
        enabled: item.enabled,
        padding: item.padding,
        labelTextStyle: item.labelTextStyle,
        textStyle: item.textStyle,
        mouseCursor: item.mouseCursor,
        onTap: item.onTap,
        outerPadding: menuItemOuterPadding,
        stateLayerColor: menuItemStateLayerColor,
        child: item.child,
      );
    }
    return item;
  }).toList();
}

class StaticPopupMenuButton<T> extends StatelessWidget {
  const StaticPopupMenuButton({
    super.key,
    required this.itemBuilder,
    this.initialValue,
    this.onSelected,
    this.onCanceled,
    this.tooltip,
    this.elevation,
    this.shadowColor,
    this.surfaceTintColor,
    this.padding = _kDefaultPopupMenuPadding,
    this.child,
    this.icon,
    this.iconSize,
    this.enabled = true,
    this.borderRadius,
    this.shape,
    this.menuPadding,
    this.color,
    this.useRootNavigator = false,
    this.constraints,
    this.menuItemOuterPadding,
    this.menuItemStateLayerColor,
    this.clipBehavior = Clip.antiAlias,
    this.routeSettings,
    this.popUpAnimationStyle,
    this.requestFocus,
  });

  final PopupMenuItemBuilder<T> itemBuilder;
  final T? initialValue;
  final PopupMenuItemSelected<T>? onSelected;
  final PopupMenuCanceled? onCanceled;
  final String? tooltip;
  final double? elevation;
  final Color? shadowColor;
  final Color? surfaceTintColor;
  final EdgeInsetsGeometry padding;
  final Widget? child;
  final Widget? icon;
  final double? iconSize;
  final bool enabled;
  final BorderRadius? borderRadius;
  final ShapeBorder? shape;
  final EdgeInsetsGeometry? menuPadding;
  final Color? color;
  final bool useRootNavigator;
  final BoxConstraints? constraints;
  final EdgeInsetsGeometry? menuItemOuterPadding;
  final Color? menuItemStateLayerColor;
  final Clip clipBehavior;
  final RouteSettings? routeSettings;
  final AnimationStyle? popUpAnimationStyle;
  final bool? requestFocus;

  Future<void> _showButtonMenu(BuildContext context) async {
    final value = await showStaticPositionMenu<T>(
      context: context,
      items: itemBuilder(context),
      initialValue: initialValue,
      elevation: elevation,
      shadowColor: shadowColor,
      surfaceTintColor: surfaceTintColor,
      shape: shape,
      menuPadding: menuPadding,
      color: color,
      useRootNavigator: useRootNavigator,
      constraints: constraints,
      menuItemOuterPadding: menuItemOuterPadding,
      menuItemStateLayerColor: menuItemStateLayerColor,
      clipBehavior: clipBehavior,
      routeSettings: routeSettings,
      popUpAnimationStyle: popUpAnimationStyle,
      requestFocus: requestFocus,
    );
    if (value == null) {
      onCanceled?.call();
      return;
    }
    onSelected?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final buttonTheme = Theme.of(context);
    final menuTheme = buttonTheme.copyWith(highlightColor: Colors.transparent);
    return Theme(
      data: menuTheme,
      child: Builder(
        builder: (menuContext) {
          final onPressed = enabled ? () => _showButtonMenu(menuContext) : null;
          if (child case final child?) {
            Widget result = child;
            if (padding != _kDefaultPopupMenuPadding) {
              result = Padding(
                padding: padding,
                child: result,
              );
            }
            if (enabled) {
              result = InkWell(
                onTap: onPressed,
                borderRadius: borderRadius,
                child: result,
              );
            }
            if (tooltip case final tooltip?) {
              result = Tooltip(message: tooltip, child: result);
            }
            return Theme(data: buttonTheme, child: result);
          }
          return Theme(
            data: buttonTheme,
            child: IconButton(
              tooltip:
                  tooltip ?? MaterialLocalizations.of(context).showMenuTooltip,
              padding: padding,
              iconSize: iconSize ?? 24,
              onPressed: onPressed,
              icon: icon ?? const Icon(Icons.more_vert),
            ),
          );
        },
      ),
    );
  }
}

class CustomPopupMenuItem<T> extends PopupMenuEntry<T> {
  const CustomPopupMenuItem({
    super.key,
    this.value,
    this.height = kMinInteractiveDimension,
    this.selected = false,
    this.enabled = true,
    this.borderRadius,
    this.padding,
    this.labelTextStyle,
    this.textStyle,
    this.mouseCursor,
    this.onTap,
    this.outerPadding,
    this.stateLayerColor,
    required this.child,
  });

  final T? value;

  @override
  final double height;

  final bool selected;

  final bool enabled;

  final BorderRadius? borderRadius;

  final EdgeInsetsGeometry? padding;

  final WidgetStateProperty<TextStyle?>? labelTextStyle;

  final TextStyle? textStyle;

  final MouseCursor? mouseCursor;

  final VoidCallback? onTap;

  final EdgeInsetsGeometry? outerPadding;

  final Color? stateLayerColor;

  final Widget? child;

  @override
  bool represents(T? value) => value == this.value;

  @override
  CustomPopupMenuItemState<T> createState() => CustomPopupMenuItemState<T>();
}

class CustomPopupMenuItemState<T> extends State<CustomPopupMenuItem<T>> {
  @protected
  @override
  Widget build(BuildContext context) {
    final PopupMenuThemeData popupMenuTheme = PopupMenuTheme.of(context);
    final Set<WidgetState> states = <WidgetState>{
      if (widget.selected) WidgetState.selected,
      if (!widget.enabled) WidgetState.disabled,
    };

    final colors = ColorScheme.of(context);
    final customStateLayerColor = widget.stateLayerColor;
    final selectedForegroundColor =
        customStateLayerColor ?? colors.onSecondaryContainer;

    var style =
        widget.labelTextStyle?.resolve(states) ??
        widget.textStyle ??
        popupMenuTheme.labelTextStyle?.resolve(states)! ??
        _PopupMenuDefaultsM3(context).labelTextStyle!.resolve(states)!;
    if (widget.selected && customStateLayerColor != null) {
      style = style.copyWith(color: selectedForegroundColor);
    }
    //使用Flutter原始的颜色方案，来计算选中状态的颜色
    final selectedColor = customStateLayerColor == null
        ? colors.secondaryContainer
        : Theme.of(context).brightness == Brightness.dark
        ? const Color(0x40CCCCCC)
        : const Color(0x66BCBCBC);
    final stateLayerColor = widget.selected
        ? selectedForegroundColor
        : customStateLayerColor ?? colors.onSurface;

    final onTap = !widget.enabled || widget.value == null && widget.onTap == null
        ? null
        : () {
            Navigator.pop<T>(context, widget.value);
            widget.onTap?.call();
          };
    final borderRadius = widget.borderRadius ??
        (widget.selected ? _kMd3eMenuItemSelectedRadius : _kMd3eMenuItemRadius);

    return ListTileTheme.merge(
      contentPadding: .zero,
      titleTextStyle: style,
      iconColor: widget.selected ? selectedForegroundColor : colors.outline,
      child: Padding(
        padding: widget.outerPadding ?? _PopupMenuDefaultsM3.menuItemOuterPadding,
        child: Material(
          color: widget.selected ? selectedColor : Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius,
            mouseCursor: widget.mouseCursor,
            highlightColor: stateLayerColor.withValues(alpha: 0.1),
            hoverColor: stateLayerColor.withValues(alpha: 0.08),
            focusColor: widget.selected
                ? Colors.transparent
                : stateLayerColor.withValues(alpha: 0.1),
            splashColor: stateLayerColor.withValues(alpha: 0.1),
            child: AnimatedDefaultTextStyle(
              style: style,
              duration: kThemeChangeDuration,
              child: IconTheme.merge(
                data: IconThemeData(
                  size: 20,
                  color: widget.selected
                      ? selectedForegroundColor
                      : colors.outline,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: widget.height),
                  child: Padding(
                    padding: widget.padding ?? _PopupMenuDefaultsM3.menuItemPadding,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomPopupMenuDivider extends PopupMenuEntry<Never> {
  const CustomPopupMenuDivider({
    super.key,
    required this.height,
    this.thickness,
    this.indent,
    this.endIndent,
    this.radius,
  });

  @override
  final double height;

  final double? thickness;

  final double? indent;

  final double? endIndent;

  final BorderRadiusGeometry? radius;

  @override
  bool represents(void value) => false;

  @override
  State<CustomPopupMenuDivider> createState() => _CustomPopupMenuDividerState();
}

class _CustomPopupMenuDividerState extends State<CustomPopupMenuDivider> {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: widget.height,
      thickness: widget.thickness,
      indent: widget.indent,
      color: ColorScheme.of(context).outline.withValues(alpha: 0.2),
      endIndent: widget.endIndent,
      radius: widget.radius,
    );
  }
}

// BEGIN GENERATED TOKEN PROPERTIES - PopupMenu

// Do not edit by hand. The code between the "BEGIN GENERATED" and
// "END GENERATED" comments are generated from data in the Material
// Design token database by the script:
//   dev/tools/gen_defaults/bin/gen_defaults.dart.

// dart format off
class _PopupMenuDefaultsM3 extends PopupMenuThemeData {
  _PopupMenuDefaultsM3(this.context)
    : super(elevation: 3.0);

  final BuildContext context;
  late final ThemeData _theme = Theme.of(context);
  late final ColorScheme _colors = _theme.colorScheme;
  late final TextTheme _textTheme = _theme.textTheme;

  @override WidgetStateProperty<TextStyle?>? get labelTextStyle {
    return WidgetStateProperty.resolveWith((Set<WidgetState> states) {
      final TextStyle style = _textTheme.labelLarge!.copyWith(
        letterSpacing: 0.1,
        fontWeight: FontWeight.w500,
      );
      if (states.contains(WidgetState.disabled)) {
        return style.apply(color: _colors.onSurface.withValues(alpha: 0.38));
      }
      if (states.contains(WidgetState.selected)) {
        return style.apply(color: _colors.onSecondaryContainer);
      }
      return style.apply(color: _colors.onSurface);
    });
  }

  @override
  Color? get color => _colors.surfaceContainerLow;

  @override
  Color? get shadowColor => _colors.shadow;

  @override
  Color? get surfaceTintColor => Colors.transparent;

  @override
  ShapeBorder? get shape {
    if (!AppDesignConfig.isExpressive) {
      return const RoundedRectangleBorder(
        borderRadius: _kMd3eMenuContainerRadius,
      );
    }
    final isDark = _colors.brightness == Brightness.dark;
    return RoundedRectangleBorder(
      borderRadius: AppShapes.menuRadius,
      side: BorderSide(
        color: _colors.outlineVariant.withValues(alpha: isDark ? 0.2 : 0.3),
      ),
    );
  }

  // TODO(bleroux): This is taken from https://m3.material.io/components/menus/specs
  // Update this when the token is available.
  @override
  EdgeInsets? get menuPadding => const EdgeInsets.symmetric(vertical: 4.0);

  // TODO(tahatesser): This is taken from https://m3.material.io/components/menus/specs
  // Update this when the token is available.
  static EdgeInsets menuItemPadding  = const EdgeInsets.symmetric(horizontal: 16.0);

  static EdgeInsets menuItemOuterPadding = const EdgeInsets.symmetric(
    horizontal: 4,
    vertical: 2,
  );
}// dart format on

// END GENERATED TOKEN PROPERTIES - PopupMenu
