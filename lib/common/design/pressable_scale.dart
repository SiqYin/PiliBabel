import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:PiliPlus/common/design/app_motion.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 通用弹性按压微交互容器。
///
/// 使用 [Listener] 而非 [GestureDetector]，绝不干扰子组件的 [InkWell] 水波纹、
/// 长按、右键及滚动列表的手势竞技场；桌面端可叠加轻柔悬停上浮反馈。
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.pressedScale = 0.96,
    this.hoverLift = 1.5,
    this.enabled = true,
    this.enableHoverLift = true,
    this.alignment = Alignment.center,
  });

  final Widget child;
  final double pressedScale;
  final double hoverLift;
  final bool enabled;
  final bool enableHoverLift;
  final Alignment alignment;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  void _setHovered(bool value) {
    if (_hovered == value || !mounted) return;
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final level = AppDesignConfig.effectiveMotion(context);
      if (!widget.enabled || level == AppMotionLevel.off) {
        return widget.child;
      }

      final isFull = level == AppMotionLevel.full;
      final targetScale = _pressed
          ? (isFull ? widget.pressedScale : 0.985)
          : 1.0;
      final targetOffsetY =
          (isFull && widget.enableHoverLift && _hovered && !_pressed)
          ? -widget.hoverLift
          : 0.0;

      final duration = AppMotion.duration(
        _pressed ? const Duration(milliseconds: 110) : AppMotion.micro,
        context,
      );
      final curve = AppMotion.curve(
        _pressed ? AppMotion.soft : AppMotion.spring,
        context,
      );

      final useHoverContainer =
          PlatformUtils.isDesktop && isFull && widget.enableHoverLift;
      Widget content = AnimatedScale(
        scale: targetScale,
        duration: duration,
        curve: curve,
        alignment: widget.alignment,
        child: !useHoverContainer
            ? widget.child
            : AnimatedContainer(
                duration: AppMotion.duration(AppMotion.short, context),
                curve: AppMotion.curve(AppMotion.soft, context),
                transform: Matrix4.translationValues(0, targetOffsetY, 0),
                child: widget.child,
              ),
      );

      content = Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _setPressed(true),
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: content,
      );

      if (PlatformUtils.isDesktop && widget.enableHoverLift && isFull) {
        content = MouseRegion(
          onEnter: (_) => _setHovered(true),
          onExit: (_) => _setHovered(false),
          child: content,
        );
      }

      return content;
    });
  }
}
