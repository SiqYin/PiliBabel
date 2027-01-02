import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:PiliPlus/common/design/app_motion.dart';
import 'package:PiliPlus/common/design/app_shapes.dart';
import 'package:PiliPlus/common/design/glass_surface.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

Widget _buildTranslatedDialog(BuildContext context, WidgetBuilder builder) {
  if (!Get.isRegistered<UiTranslateService>()) {
    return builder(context);
  }
  return Obx(() {
    UiTranslateService.to.revision.value;
    return builder(context);
  });
}

/// 统一的弹性毛玻璃弹窗入口：
/// - PiliBabel 风格 + 完整/精简动效：流畅展开（300ms 弹性缩放 + 微上浮 + 模糊渐入）
///   与收合（220ms 缩放收拢 + 渐隐 + 模糊消散），弹窗本体接入系统毛玻璃强度，
///   外层遮罩保持纯透明暗色不模糊；
/// - PiliPlus 原风格或关闭动效：退回 Flutter 默认 [showDialog]。
Future<T?> showExpressiveDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? barrierLabel,
  Color? barrierColor,
  bool useSafeArea = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
  TraversalEdgeBehavior? traversalEdgeBehavior,
  bool? requestFocus,
}) {
  final level = AppDesignConfig.effectiveMotion(context);
  if (!AppDesignConfig.isExpressive || level == AppMotionLevel.off) {
    return showDialog<T>(
      context: context,
      builder: (dialogContext) =>
          _buildTranslatedDialog(dialogContext, builder),
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: barrierColor,
      useSafeArea: useSafeArea,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
      anchorPoint: anchorPoint,
      traversalEdgeBehavior: traversalEdgeBehavior,
      requestFocus: requestFocus,
    );
  }

  final themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: useRootNavigator).context,
  );
  final expandDuration = AppMotion.duration(
    const Duration(milliseconds: 160),
    context,
  );
  final collapseDuration = AppMotion.duration(
    const Duration(milliseconds: 120),
    context,
  );
  final effectiveBarrierColor =
      barrierColor ?? Colors.black.withValues(alpha: 0.42);
  final effectiveLabel =
      barrierLabel ??
      MaterialLocalizations.of(context).modalBarrierDismissLabel;

  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    _ExpressiveDialogRoute<T>(
      pageBuilder: (dialogContext) {
        Widget dialog = themes.wrap(
          Builder(
            builder: (c) => _buildTranslatedDialog(c, builder),
          ),
        );
        if (useSafeArea) {
          dialog = SafeArea(child: dialog);
        }
        return dialog;
      },
      barrierDismissible: barrierDismissible,
      barrierLabel: effectiveLabel,
      barrierColor: effectiveBarrierColor,
      expandDuration: expandDuration,
      collapseDuration: collapseDuration,
      settings: routeSettings,
      anchorPoint: anchorPoint,
      traversalEdgeBehavior: traversalEdgeBehavior,
      requestFocus: requestFocus,
    ),
  );
}

class _ExpressiveDialogRoute<T> extends PopupRoute<T> {
  _ExpressiveDialogRoute({
    required this.pageBuilder,
    required this.expandDuration,
    required this.collapseDuration,
    bool barrierDismissible = true,
    String? barrierLabel,
    Color? barrierColor,
    super.settings,
    super.traversalEdgeBehavior,
    super.requestFocus,
    this.anchorPoint,
  }) : _barrierDismissible = barrierDismissible,
       _barrierLabel = barrierLabel,
       _barrierColor = barrierColor;

  final WidgetBuilder pageBuilder;
  final Duration expandDuration;
  final Duration collapseDuration;
  final bool _barrierDismissible;
  final String? _barrierLabel;
  final Color? _barrierColor;
  final Offset? anchorPoint;

  @override
  bool get barrierDismissible => _barrierDismissible;

  @override
  String? get barrierLabel => _barrierLabel;

  @override
  Color? get barrierColor => _barrierColor;

  @override
  Duration get transitionDuration => expandDuration;

  @override
  Duration get reverseTransitionDuration => collapseDuration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final child = pageBuilder(context);
    return DisplayFeatureSubScreen(
      anchorPoint: anchorPoint,
      child: child,
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (dialogContext, widgetChild) {
        final isReversing = animation.status == AnimationStatus.reverse;
        final t = animation.value.clamp(0.0, 1.0);
        final double scale;
        final double dy;
        final double opacity;
        if (isReversing) {
          final curve = Curves.easeOutCubic.transform(t);
          scale = 0.84 + 0.16 * curve;
          dy = 10.0 * (1.0 - curve);
          opacity = Curves.easeInOut.transform(t);
        } else {
          final scaleCurve = AppMotion.curve(
            const Cubic(0.22, 1.12, 0.36, 1.0),
            dialogContext,
          ).transform(t);
          final moveCurve = Curves.easeOutCubic.transform(t);
          final fadeT = (t / 0.65).clamp(0.0, 1.0);
          scale = 0.84 + 0.16 * scaleCurve;
          dy = 14.0 * (1.0 - moveCurve);
          opacity = Curves.easeOut.transform(fadeT);
        }

        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(
              scale: scale,
              child: GlassDialogBackdrop(
                blurProgress: opacity.clamp(0.0, 1.0),
                child: widgetChild!,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 为弹窗卡片本体（`AlertDialog` / `SimpleDialog` / `Dialog`）叠加毛玻璃材质。
///
/// 通过定位子树首个弹窗 `RenderPhysicalShape` 的真实矩形与圆角绘制
/// `ClipRRectLayer + BackdropFilterLayer`，并将局部 `dialogTheme.backgroundColor`
/// 设为透明，使弹窗内部呈現通透毛玻璃質感而不模糊外層遮罩。
class GlassDialogBackdrop extends StatelessWidget {
  const GlassDialogBackdrop({
    super.key,
    required this.child,
    this.blurProgress = 1.0,
  });

  final Widget child;
  final double blurProgress;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      AppDesignConfig.style.value;
      AppDesignConfig.blurEnabled.value;
      AppDesignConfig.glassIntensity.value;

      if (!AppDesignConfig.isExpressive || !AppDesignConfig.useBlur(context)) {
        return child;
      }

      final theme = Theme.of(context);
      final isDark = theme.brightness == Brightness.dark;
      final style = GlassStyle.resolve(context, tier: GlassTier.elevated);
      final intensity = AppDesignConfig.glassIntensity.value;
      final fillAlpha = switch ((isDark, style.isOled, intensity)) {
        (false, _, AppGlassIntensity.subtle) => 0.74,
        (false, _, AppGlassIntensity.standard) => 0.66,
        (false, _, AppGlassIntensity.rich) => 0.58,
        (true, true, AppGlassIntensity.subtle) => 0.74,
        (true, true, AppGlassIntensity.standard) => 0.66,
        (true, true, AppGlassIntensity.rich) => 0.58,
        (true, false, AppGlassIntensity.subtle) => 0.68,
        (true, false, AppGlassIntensity.standard) => 0.60,
        (true, false, AppGlassIntensity.rich) => 0.52,
      };
      final baseSurface = style.isOled
          ? const Color(0xFF1A1A1E)
          : theme.colorScheme.surfaceContainerHigh;
      final fillColor = Color.alphaBlend(
        theme.colorScheme.primary.withValues(alpha: isDark ? 0.03 : 0.025),
        baseSurface.withValues(alpha: fillAlpha),
      );
      final sigma = style.sigma.clamp(18.0, 32.0) * blurProgress.clamp(0.0, 1.0);

      return Theme(
        data: theme.copyWith(
          dialogTheme: theme.dialogTheme.copyWith(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            shadowColor: Colors.transparent,
          ),
        ),
        child: _GlassDialogRenderBox(
          sigma: sigma,
          fillColor: fillColor,
          topHighlightColor: style.topHighlightColor,
          borderColor: style.borderColor,
          shadowColor: style.shadowColor,
          child: child,
        ),
      );
    });
  }
}

class _GlassDialogRenderBox extends SingleChildRenderObjectWidget {
  const _GlassDialogRenderBox({
    required this.sigma,
    required this.fillColor,
    required this.topHighlightColor,
    required this.borderColor,
    required this.shadowColor,
    required super.child,
  });

  final double sigma;
  final Color fillColor;
  final Color topHighlightColor;
  final Color borderColor;
  final Color shadowColor;

  @override
  _RenderGlassDialogBox createRenderObject(BuildContext context) {
    return _RenderGlassDialogBox(
      sigma: sigma,
      fillColor: fillColor,
      topHighlightColor: topHighlightColor,
      borderColor: borderColor,
      shadowColor: shadowColor,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderGlassDialogBox renderObject,
  ) {
    renderObject
      ..sigma = sigma
      ..fillColor = fillColor
      ..topHighlightColor = topHighlightColor
      ..borderColor = borderColor
      ..shadowColor = shadowColor;
  }
}

class _RenderGlassDialogBox extends RenderProxyBox {
  _RenderGlassDialogBox({
    required double sigma,
    required Color fillColor,
    required Color topHighlightColor,
    required Color borderColor,
    required Color shadowColor,
  }) : _sigma = sigma,
       _fillColor = fillColor,
       _topHighlightColor = topHighlightColor,
       _borderColor = borderColor,
       _shadowColor = shadowColor;

  double _sigma;
  Color _fillColor;
  Color _topHighlightColor;
  Color _borderColor;
  Color _shadowColor;

  final LayerHandle<ClipRRectLayer> _clipHandle = LayerHandle<ClipRRectLayer>();
  final LayerHandle<BackdropFilterLayer> _blurHandle =
      LayerHandle<BackdropFilterLayer>();

  set sigma(double value) {
    if (_sigma == value) return;
    _sigma = value;
    markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  set fillColor(Color value) {
    if (_fillColor == value) return;
    _fillColor = value;
    markNeedsPaint();
  }

  set topHighlightColor(Color value) {
    if (_topHighlightColor == value) return;
    _topHighlightColor = value;
    markNeedsPaint();
  }

  set borderColor(Color value) {
    if (_borderColor == value) return;
    _borderColor = value;
    markNeedsPaint();
  }

  set shadowColor(Color value) {
    if (_shadowColor == value) return;
    _shadowColor = value;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => _sigma > 0.05;

  @override
  bool get isRepaintBoundary => true;

  @override
  void dispose() {
    _clipHandle.layer = null;
    _blurHandle.layer = null;
    super.dispose();
  }

  RenderPhysicalShape? _findDialogCard(RenderObject? root) {
    if (root == null) return null;
    if (root is RenderPhysicalShape &&
        root.hasSize &&
        root.size.width >= 140 &&
        root.size.height >= 48) {
      return root;
    }
    RenderPhysicalShape? found;
    root.visitChildren((child) {
      found ??= _findDialogCard(child);
    });
    return found;
  }

  void _paintGlassCard(Canvas canvas, Rect rect, RRect rrect) {
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.alphaBlend(_topHighlightColor, _fillColor),
          _fillColor,
        ],
        stops: const [0.0, 0.36],
      ).createShader(rect);
    canvas.drawRRect(rrect, fillPaint);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = _borderColor;
    canvas.drawRRect(rrect.deflate(0.5), borderPaint);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final card = _findDialogCard(child);
    if (card == null) {
      _clipHandle.layer = null;
      _blurHandle.layer = null;
      super.paint(context, offset);
      return;
    }

    final rect = MatrixUtils.transformRect(
      card.getTransformTo(this),
      Offset.zero & card.size,
    ).shift(offset);

    BorderRadius radius = AppShapes.dialogRadius;
    final clipper = card.clipper;
    if (clipper is ShapeBorderClipper &&
        clipper.shape is RoundedRectangleBorder) {
      final shape = clipper.shape as RoundedRectangleBorder;
      radius = shape.borderRadius.resolve(TextDirection.ltr);
    }
    final rrect = radius.toRRect(rect);

    // Ambient shadow around the dialog card.
    final shadowPaint = Paint()
      ..color = _shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    context.canvas.drawRRect(rrect.shift(const Offset(0, 6)), shadowPaint);

    if (_sigma > 0.05) {
      _clipHandle.layer = context.pushClipRRect(
        needsCompositing,
        Offset.zero,
        rect,
        rrect,
        (clipCtx, _) {
          final blurLayer = (_blurHandle.layer ?? BackdropFilterLayer())
            ..filter = ImageFilter.blur(sigmaX: _sigma, sigmaY: _sigma);
          _blurHandle.layer = blurLayer;
          clipCtx.pushLayer(
            blurLayer,
            (blurCtx, _) {
              _paintGlassCard(blurCtx.canvas, rect, rrect);
            },
            Offset.zero,
          );
        },
        oldLayer: _clipHandle.layer,
      );
    } else {
      _clipHandle.layer = null;
      _blurHandle.layer = null;
      _paintGlassCard(context.canvas, rect, rrect);
    }

    super.paint(context, offset);
  }
}

/// 统一的弹性大圆角底部面板入口。
Future<T?> showExpressiveBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool useSafeArea = true,
  bool showDragHandle = false,
  bool enableDrag = true,
  Clip? clipBehavior,
  Color? backgroundColor,
  BoxConstraints? constraints,
}) {
  final level = AppDesignConfig.effectiveMotion(context);
  final isExpressive = AppDesignConfig.isExpressive;
  final useGlassSheet =
      isExpressive &&
      backgroundColor == null &&
      AppDesignConfig.useBlur(context);

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    showDragHandle: useGlassSheet ? false : showDragHandle,
    enableDrag: enableDrag,
    clipBehavior: useGlassSheet ? Clip.antiAlias : clipBehavior,
    backgroundColor: useGlassSheet ? Colors.transparent : backgroundColor,
    constraints: constraints,
    shape: isExpressive
        ? const RoundedRectangleBorder(borderRadius: AppShapes.sheetTopRadius)
        : null,
    sheetAnimationStyle: (isExpressive && level != AppMotionLevel.off)
        ? AnimationStyle(
            duration: AppMotion.duration(AppMotion.medium, context),
            reverseDuration: AppMotion.duration(AppMotion.short, context),
          )
        : null,
    builder: useGlassSheet
        ? (sheetContext) => BackdropGroup(
            child: GlassSurface(
              tier: GlassTier.elevated,
              borderRadius: AppShapes.sheetTopRadius,
              showShadow: true,
              child: Material(
                type: MaterialType.transparency,
                child: showDragHandle
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 4),
                            child: Container(
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: ColorScheme.of(
                                  sheetContext,
                                ).outlineVariant.withValues(alpha: 0.7),
                                borderRadius: AppShapes.pillBorderRadius,
                              ),
                            ),
                          ),
                          Flexible(child: builder(sheetContext)),
                        ],
                      )
                    : builder(sheetContext),
              ),
            ),
          )
        : builder,
  );
}
