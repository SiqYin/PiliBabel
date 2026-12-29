import 'dart:async' show Timer;

import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:PiliPlus/common/design/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// 入场动画形态。
enum EntranceStyle {
  /// 默认轻量错峰上浮淡入（首屏通用）
  standard,

  /// 极速气泡弹出（首页下拉刷新顶部新视频，第 0 帧即挂载子组件并发加载封面）
  bubblePop,

  /// 平滑下滑让位（首页下拉刷新时被新视频顶下去的旧视频与「上次看到这里」分隔气泡）
  shiftDown,
}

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
    this.style = EntranceStyle.standard,
  });

  final int index;
  final Widget child;
  final double slideOffset;
  final bool enabled;
  final EntranceStyle style;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  static const Curve _bubblePopCurve = Cubic(0.22, 1.28, 0.36, 1.0);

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
    switch (widget.style) {
      case EntranceStyle.bubblePop:
        // 使用单个 AnimationController + Interval，无需 Timer：
        // child 在第 0 帧立即挂载并发加载图片，与原有刷新耗时完全一致。
        final delayMs = isFull
            ? (widget.index * 20).clamp(0, 120)
            : (widget.index * 10).clamp(0, 40);
        final animMs = isFull ? 210 : 120;
        final totalMs = delayMs + animMs;
        final start = delayMs / totalMs;
        final controller = AnimationController(
          vsync: this,
          duration: Duration(milliseconds: totalMs),
        );
        _controller = controller;
        final motionCurve = Interval(
          start,
          1.0,
          curve: isFull ? _bubblePopCurve : AppMotion.soft,
        );
        final fadeEnd = (start + (1.0 - start) * 0.65).clamp(0.0, 1.0);
        _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: controller,
            curve: Interval(start, fadeEnd, curve: AppMotion.soft),
          ),
        );
        _scale = Tween<double>(begin: isFull ? 0.84 : 0.94, end: 1.0).animate(
          CurvedAnimation(parent: controller, curve: motionCurve),
        );
        if (isFull) {
          _slide = Tween<Offset>(
            begin: const Offset(0, -0.05),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: controller, curve: motionCurve));
        }
        controller.forward();

      case EntranceStyle.shiftDown:
        // 旧视频已加载完成，保持 1.0 不透明度，仅快速平滑向下滑入让位。
        final controller = AnimationController(
          vsync: this,
          duration: Duration(milliseconds: isFull ? 200 : 110),
        );
        _controller = controller;
        final curved = CurvedAnimation(
          parent: controller,
          curve: AppMotion.emphasized,
        );
        _slide = Tween<Offset>(
          begin: Offset(0, isFull ? -0.18 : -0.08),
          end: Offset.zero,
        ).animate(curved);
        controller.forward();

      case EntranceStyle.standard:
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

    Widget child = widget.child;
    if (_opacity != null) {
      child = FadeTransition(opacity: _opacity!, child: child);
    }
    if (_scale != null) {
      child = ScaleTransition(scale: _scale!, child: child);
    }
    if (_slide != null) {
      child = SlideTransition(position: _slide!, child: child);
    }
    return child;
  }
}
