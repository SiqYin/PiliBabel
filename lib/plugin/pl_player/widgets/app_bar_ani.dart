import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class AppBarAni extends StatelessWidget {
  const AppBarAni({
    super.key,
    required this.child,
    required this.controller,
    required this.isTop,
    required this.isFullScreen,
    required this.removeSafeArea,
  });

  final Widget child;
  final AnimationController controller;
  final bool isTop;
  final bool isFullScreen;
  final bool removeSafeArea;

  static final _topPos = Tween<Offset>(
    begin: const Offset(0.0, -1.0),
    end: Offset.zero,
  );
  static final _topExpressivePos = _topPos.chain(
    CurveTween(curve: AppMotion.emphasized),
  );

  static const _topDecoration = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: <Color>[
      Colors.transparent,
      Color(0xBF000000),
    ],
    tileMode: TileMode.mirror,
  );

  static const _topGlassDecoration = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: <Color>[
      Color(0x14000000),
      Color(0x46000000),
    ],
  );

  static final _bottomPos = Tween<Offset>(
    begin: const Offset(0, 1.2),
    end: Offset.zero,
  );
  static final _bottomExpressivePos = _bottomPos.chain(
    CurveTween(curve: AppMotion.emphasized),
  );
  static final _fadeTween = CurveTween(curve: Curves.easeOut);

  static const _bottomDecoration = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[
      Colors.transparent,
      Color(0xBF000000),
    ],
    tileMode: TileMode.mirror,
  );

  static const _bottomGlassDecoration = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[
      Color(0x14000000),
      Color(0x46000000),
    ],
  );

  static double _hudSigma(AppGlassIntensity intensity) => switch (intensity) {
    AppGlassIntensity.subtle => 7.2,
    AppGlassIntensity.standard => 10.0,
    AppGlassIntensity.rich => 12.0,
  };

  @override
  Widget build(BuildContext context) {
    final innerChild = removeSafeArea
        ? child
        : ViewSafeArea(
            left: isFullScreen,
            right: isFullScreen,
            child: child,
          );

    return Obx(() {
      final useBlur = AppDesignConfig.useBlur(context);
      final intensity = AppDesignConfig.glassIntensity.value;
      final expressive =
          AppDesignConfig.isExpressive &&
          AppDesignConfig.effectiveMotion(context) != AppMotionLevel.off;

      final Widget content = useBlur
          ? AnimatedBuilder(
              animation: controller,
              builder: (context, childWidget) {
                final hairline = BorderSide(
                  color: Colors.white.withValues(alpha: 0.18),
                  width: 0.5,
                );
                final decorated = DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: isTop
                        ? _topGlassDecoration
                        : _bottomGlassDecoration,
                    border: isTop
                        ? Border(bottom: hairline)
                        : Border(top: hairline),
                  ),
                  child: childWidget,
                );
                // 播放时 HUD 隐藏（controller.value <= 0.01）绝不挂载 BackdropFilter，确保零 GPU 模糊开销。
                if (controller.value <= 0.01) {
                  return decorated;
                }
                final sigma = _hudSigma(intensity).clamp(0.0, 12.0);
                final filter = ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
                return ClipRect(
                  child: BackdropGroup.of(context) != null
                      ? BackdropFilter.grouped(filter: filter, child: decorated)
                      : BackdropFilter(filter: filter, child: decorated),
                );
              },
              child: innerChild,
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                gradient: isTop ? _topDecoration : _bottomDecoration,
              ),
              child: innerChild,
            );

      if (!expressive) {
        return SlideTransition(
          position: controller.drive(isTop ? _topPos : _bottomPos),
          child: content,
        );
      }
      return FadeTransition(
        opacity: controller.drive(_fadeTween),
        child: SlideTransition(
          position: controller.drive(
            isTop ? _topExpressivePos : _bottomExpressivePos,
          ),
          child: content,
        ),
      );
    });
  }
}
