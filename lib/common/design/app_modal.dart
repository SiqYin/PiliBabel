import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:PiliPlus/common/design/app_motion.dart';
import 'package:PiliPlus/common/design/app_shapes.dart';
import 'package:PiliPlus/common/design/glass_surface.dart';
import 'package:material_ui/material_ui.dart';

/// 统一的弹性气泡弹窗入口。
///
/// - PiliBabel 风格 + 完整/精简动效：淡入 + 轻微缩放弹性弹出，
///   仅在 [AppDesignConfig.useBlur] 为 true 时对静态遮罩叠加轻度模糊；
/// - PiliPlus 原风格或关闭动效：直接退回 Flutter 默认 [showDialog]。
Future<T?> showExpressiveDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? barrierLabel,
  Color? barrierColor,
  bool useRootNavigator = true,
}) {
  final level = AppDesignConfig.effectiveMotion(context);
  if (!AppDesignConfig.isExpressive || level == AppMotionLevel.off) {
    return showDialog<T>(
      context: context,
      builder: builder,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: barrierColor,
      useRootNavigator: useRootNavigator,
    );
  }

  final useBlur = AppDesignConfig.useBlur(context);
  final duration = AppMotion.duration(AppMotion.medium, context);
  final effectiveBarrierColor =
      barrierColor ?? Colors.black.withValues(alpha: useBlur ? 0.36 : 0.45);
  final effectiveLabel =
      barrierLabel ??
      MaterialLocalizations.of(context).modalBarrierDismissLabel;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: effectiveLabel,
    barrierColor: effectiveBarrierColor,
    useRootNavigator: useRootNavigator,
    transitionDuration: duration,
    pageBuilder: (dialogContext, _, _) => builder(dialogContext),
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final scaleCurve = CurvedAnimation(
        parent: animation,
        curve: AppMotion.curve(AppMotion.spring, dialogContext),
        reverseCurve: AppMotion.emphasized,
      );
      final fadeCurve = CurvedAnimation(
        parent: animation,
        curve: AppMotion.soft,
        reverseCurve: AppMotion.emphasized,
      );

      Widget content = FadeTransition(
        opacity: fadeCurve,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(scaleCurve),
          child: child,
        ),
      );

      if (useBlur) {
        final baseBarrierSigma = switch (AppDesignConfig.glassIntensity.value) {
          AppGlassIntensity.subtle => 4.5,
          AppGlassIntensity.standard => 6.5,
          AppGlassIntensity.rich => 9.0,
        };
        final sigma = baseBarrierSigma * animation.value;
        if (sigma > 0.05) {
          content = BackdropFilter(
            filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: content,
          );
        }
      }
      return content;
    },
  );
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
