import 'dart:async' show Timer;

import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:PiliPlus/common/design/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// 受控的一次性错峰入场动画容器。
///
/// 仅在首次挂载时播放一次；超出前排可见项时自动封顶延迟，
/// 精简模式下退化为快速淡入，关闭或 PiliPlus 原风格下零开销直出。
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.slideOffset = 14.0,
    this.enabled = true,
  });

  final int index;
  final Widget child;
  final double slideOffset;
  final bool enabled;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _opacity;
  Animation<double>? _scale;
  Animation<Offset>? _slide;
  Timer? _delayTimer;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final level = AppDesignConfig.effectiveMotion(context);
    if (!widget.enabled || level == AppMotionLevel.off) return;

    final isFull = level == AppMotionLevel.full;
    final duration = isFull
        ? const Duration(milliseconds: 340)
        : const Duration(milliseconds: 140);
    final controller = AnimationController(vsync: this, duration: duration);
    _controller = controller;

    final curved = CurvedAnimation(
      parent: controller,
      curve: isFull ? AppMotion.spring : AppMotion.soft,
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: controller, curve: AppMotion.soft),
    );
    if (isFull) {
      _scale = Tween<double>(begin: 0.985, end: 1.0).animate(curved);
      _slide = Tween<Offset>(
        begin: Offset(0, widget.slideOffset / 100.0),
        end: Offset.zero,
      ).animate(curved);
    }

    final delayMs = isFull ? (widget.index * 40).clamp(0, 240) : 0;
    if (delayMs == 0) {
      controller.forward();
    } else {
      _delayTimer = Timer(Duration(milliseconds: delayMs), () {
        if (mounted) controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return widget.child;

    Widget child = FadeTransition(opacity: _opacity!, child: widget.child);
    if (_scale != null && _slide != null) {
      child = SlideTransition(
        position: _slide!,
        child: ScaleTransition(scale: _scale!, child: child),
      );
    }
    return child;
  }
}
