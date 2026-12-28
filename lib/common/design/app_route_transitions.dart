import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:PiliPlus/common/design/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// Material You Expressive 共享轴微缩放 + 轻上滑路由转场。
///
/// - `full`：入场淡入 + `0.955 -> 1.0` 微缩放 + 轻上移，退场轻后退（`1.0 -> 0.975`）；
/// - `reduced`：短促淡入 + 极轻 `0.985 -> 1.0` 缩放，无位移；
/// - `off` / `PiliPlus 原风格`：直出无延迟。
class ExpressivePageTransitionsBuilder extends PageTransitionsBuilder {
  const ExpressivePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final level = AppDesignConfig.effectiveMotion(context);
    if (level == AppMotionLevel.off) {
      return child;
    }

    if (level == AppMotionLevel.reduced) {
      final fade = CurvedAnimation(parent: animation, curve: AppMotion.soft);
      final scale = Tween<double>(begin: 0.985, end: 1.0).animate(fade);
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(scale: scale, child: child),
      );
    }

    final inEmphasized = CurvedAnimation(
      parent: animation,
      curve: AppMotion.emphasized,
      reverseCurve: AppMotion.emphasized.flipped,
    );
    final inFade = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.72, curve: AppMotion.soft),
      reverseCurve: const Interval(0.0, 0.65, curve: AppMotion.soft),
    );
    final outEmphasized = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppMotion.emphasized,
      reverseCurve: AppMotion.emphasized.flipped,
    );

    return FadeTransition(
      opacity: Tween<double>(begin: 1.0, end: 0.92).animate(outEmphasized),
      child: ScaleTransition(
        scale: Tween<double>(begin: 1.0, end: 0.975).animate(outEmphasized),
        child: FadeTransition(
          opacity: inFade,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.025),
              end: Offset.zero,
            ).animate(inEmphasized),
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.955,
                end: 1.0,
              ).animate(inEmphasized),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
