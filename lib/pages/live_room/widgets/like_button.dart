import 'dart:async';
import 'dart:math' as math;

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/pages/live_room/controller.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:material_ui/material_ui.dart';

const kLiveBtnSize = 34.0;
const kLiveBtnIconSize = 22.0;
const _kLikeRingStrokeWidth = 1.6;
const kLiveIconColor = Color(0xFFEEEEEE);
const _kLikeRingDuration = Duration(milliseconds: 1200);
const _kLikeReverseDuration = Duration(milliseconds: 400);
const _kMobilePressDelay = Duration(milliseconds: 200);
const _kDesktopPressDelay = Duration(milliseconds: 255);
final _pressDelay = PlatformUtils.isMobile
    ? _kMobilePressDelay
    : _kDesktopPressDelay;
const _likeBatchDelay = Duration(milliseconds: 800);
const _longPressLikeCount = 30;

class LiveLikeButton extends StatefulWidget {
  const LiveLikeButton({
    super.key,
    required this.liveController,
  });

  final LiveRoomController liveController;

  @override
  State<LiveLikeButton> createState() => LiveLikeButtonState();
}

class LiveLikeButtonState extends State<LiveLikeButton>
    with SingleTickerProviderStateMixin {
  AnimationController? _animController;
  AnimationController get animController =>
      _animController ??= AnimationController(
        vsync: this,
        duration: _kLikeRingDuration,
        reverseDuration: _kLikeReverseDuration,
      );
  Animation<double>? _animation;
  Animation<double> get animation =>
      _animation ??= animController.drive(CurveTween(curve: Curves.easeInOut));

  late final _liveController = widget.liveController;
  late final _isLogin = kDebugMode || _liveController.isLogin;

  Timer? _clickTimer;
  Timer? _longPressTimer;
  late final _likeClickTime = RxInt(0);

  void _stopClickTimer() {
    _clickTimer?.cancel();
    _clickTimer = null;
  }

  void _stopLongPressTimer() {
    _longPressTimer?.cancel();
    _longPressTimer = null;
  }

  void _onLongPress() {
    if (!mounted) return;
    _longPressTimer = null;
    HapticFeedback.lightImpact();
    animController.forward().whenComplete(_onLongPressLike);
  }

  void _onLongPressLike() {
    if (!mounted) return;
    if (animController.status != AnimationStatus.completed) return;
    animController.reset();
    _liveController.onLike(_longPressLikeCount);
  }

  void _onTapDown(_) {
    _stopClickTimer();
    if (_likeClickTime.rawValue == 0) {
      _stopLongPressTimer();
      _longPressTimer = Timer(_pressDelay, _onLongPress);
    }
  }

  void _onTapEnd([TapUpDetails? details]) {
    if (_animController?.status == AnimationStatus.forward) {
      animController.reverse();
    } else if (_longPressTimer != null) {
      _stopLongPressTimer();
      if (details != null) {
        _onClick();
      }
    } else {
      _onClick();
    }
  }

  void _onClick() {
    _likeClickTime.value++;
    _clickTimer ??= Timer(_likeBatchDelay, _onClickLike);
  }

  void _onClickLike() {
    if (!mounted) return;
    final count = _likeClickTime.rawValue;
    _likeClickTime.value = 0;
    _clickTimer = null;
    if (count > 0) {
      _liveController.onLike(count);
    }
  }

  @override
  void dispose() {
    _stopClickTimer();
    _stopLongPressTimer();
    _animController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final child = PressableScale(
      pressedScale: 0.88,
      enableHoverLift: false,
      child: Material(
        type: .transparency,
        child: InkWell(
          customBorder: const CircleBorder(),
          overlayColor: _overlayColor(colorScheme),
          onTap: _isLogin ? null : _liveController.toastNotLogin,
          onTapDown: _isLogin ? _onTapDown : null,
          onTapUp: _isLogin ? _onTapEnd : null,
          onTapCancel: _isLogin ? _onTapEnd : null,
          child: _LikeProgressRing(
            size: kLiveBtnSize,
            animation: animation,
            color: colorScheme.primary,
            strokeWidth: _kLikeRingStrokeWidth,
            child: const Icon(
              size: kLiveBtnIconSize,
              color: kLiveIconColor,
              Icons.thumb_up_off_alt,
            ),
          ),
        ),
      ),
    );
    if (_isLogin) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          Positioned(
            left: 30,
            top: -12,
            child: Obx(() {
              final likeClickTime = _likeClickTime.value;
              final isExpressive = AppDesignConfig.isExpressive;
              if (likeClickTime == 0) return const SizedBox.shrink();
              return AnimatedSwitcher(
                duration: isExpressive
                    ? AppMotion.duration(const Duration(milliseconds: 160), context)
                    : const Duration(milliseconds: 160),
                switchInCurve: isExpressive
                    ? AppMotion.curve(AppMotion.spring, context)
                    : Curves.linear,
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Text(
                  key: ValueKey(likeClickTime),
                  'x$likeClickTime',
                  style: TextStyle(
                    fontSize: 16,
                    color: colorScheme.isDark
                        ? colorScheme.primary
                        : colorScheme.inversePrimary,
                  ),
                ),
              );
            }),
          ),
        ],
      );
    }
    return child;
  }

  static WidgetStateProperty<Color?>? _overlayColor(ColorScheme colorScheme) {
    return WidgetStateProperty.resolveWith((states) {
      final color = states.contains(WidgetState.selected)
          ? colorScheme.primary
          : colorScheme.onSurfaceVariant;
      if (states.contains(WidgetState.pressed)) {
        return color.withValues(alpha: 0.1);
      } else if (states.contains(WidgetState.hovered)) {
        return color.withValues(alpha: 0.08);
      } else if (states.contains(WidgetState.focused)) {
        return color.withValues(alpha: 0.1);
      } else {
        return Colors.transparent;
      }
    });
  }
}

class _LikeProgressRing extends StatelessWidget {
  const _LikeProgressRing({
    required this.size,
    required this.animation,
    required this.color,
    required this.strokeWidth,
    required this.child,
  });

  final double size;
  final Animation<double> animation;
  final Color color;
  final double strokeWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) => CustomPaint(
          painter: animation.value > 0
              ? _RingPainter(
                  progress: animation.value,
                  color: color,
                  strokeWidth: strokeWidth,
                )
              : null,
          child: child,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
