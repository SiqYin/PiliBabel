import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/design/design.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// Material You 毛玻璃未读提醒气泡（数字胶囊 / 纯红点）。
///
/// 实时订阅 `AppDesignConfig.glassIntensity` 与当前 `ColorScheme`，
/// 完整接入 PiliBabel 内置毛玻璃强度与降级机制。
class GlassUnreadBadge extends StatelessWidget {
  const GlassUnreadBadge({
    super.key,
    this.label,
    this.compact = false,
    this.dotSize = 9.0,
    this.padding,
  });

  final String? label;
  final bool compact;
  final double dotSize;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final isDot = label == null || label!.isEmpty;
    return Obx(() {
      // Touch reactive glass intensity so changing settings updates badges live.
      AppDesignConfig.glassIntensity.value;
      final glass = GlassStyle.resolve(
        context,
        tier: GlassTier.elevated,
        compact: true,
      );
      final isDark = ColorScheme.of(context).brightness == Brightness.dark;
      final crimsonBase = isDark
          ? const Color(0xFFFF4D67)
          : const Color(0xFFFF3855);
      final fillAlpha = glass.blurEnabled
          ? (switch (AppDesignConfig.glassIntensity.value) {
              AppGlassIntensity.subtle => 0.90,
              AppGlassIntensity.standard => 0.80,
              AppGlassIntensity.rich => 0.68,
            })
          : 0.96;
      final tintColor = Color.alphaBlend(
        crimsonBase.withValues(alpha: fillAlpha),
        glass.fillColor,
      );
      final borderColor = Colors.white.withValues(
        alpha: glass.blurEnabled ? (isDark ? 0.36 : 0.62) : 0.30,
      );

      final pillHeight = compact ? 15.0 : 17.5;
      final radius = BorderRadius.circular(999);

      Widget core = Container(
        height: isDot ? dotSize : pillHeight,
        width: isDot ? dotSize : null,
        constraints: isDot ? null : BoxConstraints(minWidth: pillHeight),
        padding: isDot
            ? null
            : (padding ?? EdgeInsets.symmetric(horizontal: compact ? 4.0 : 5.5)),
        alignment: isDot ? null : Alignment.center,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(
                Colors.white.withValues(alpha: glass.blurEnabled ? 0.24 : 0.14),
                tintColor,
              ),
              tintColor,
            ],
          ),
          border: Border.all(color: borderColor, width: 0.85),
        ),
        child: isDot
            ? null
            : Text(
                label!,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: compact ? 9.5 : 10.5,
                  height: 1.0,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
      );

      if (glass.blurEnabled && glass.sigma > 0) {
        core = ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: math.min(glass.sigma, 10.0),
              sigmaY: math.min(glass.sigma, 10.0),
            ),
            child: core,
          ),
        );
      }

      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: crimsonBase.withValues(alpha: isDark ? 0.42 : 0.32),
              blurRadius: compact ? 6 : 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: core,
      );
    });
  }
}

/// 协调消息页内全部未读气泡从上到下依次爆破消除（仿 QQ 級聯消除）。
class WhisperCascadePopCoordinator {
  final Set<_DraggablePopBadgeState> _badges = <_DraggablePopBadgeState>{};
  bool _running = false;

  void _register(_DraggablePopBadgeState badge) => _badges.add(badge);
  void _unregister(_DraggablePopBadgeState badge) => _badges.remove(badge);

  int get registeredVisibleCount => _badges
      .where((b) => b.mounted && b.isCurrentlyVisible)
      .length;

  /// 按当前屏幕全局 Y 坐标（同高按 X）从上到下依次触发气泡爆破。
  Future<void> triggerCascadePop({
    Duration stagger = const Duration(milliseconds: 55),
    bool invokeCallbacks = false,
  }) async {
    if (_running) return;
    _running = true;
    try {
      final entries = <({double y, double x, _DraggablePopBadgeState state})>[];
      for (final b in List<_DraggablePopBadgeState>.from(_badges)) {
        if (!b.mounted || !b.isCurrentlyVisible) continue;
        final pos = b._globalCenter();
        entries.add((y: pos.dy, x: pos.dx, state: b));
      }
      entries.sort((a, b) {
        final byY = a.y.compareTo(b.y);
        return byY != 0 ? byY : a.x.compareTo(b.x);
      });
      for (var i = 0; i < entries.length; i++) {
        final target = entries[i].state;
        if (target.mounted && target.isCurrentlyVisible) {
          unawaited(target.triggerBurstPop(invokeCallback: invokeCallbacks));
          if (i < entries.length - 1 && stagger > Duration.zero) {
            await Future<void>.delayed(stagger);
          }
        }
      }
    } finally {
      _running = false;
    }
  }
}

/// 支持 360° 弹性橡皮筋拖拽、断线爆破粒子消散的 Material You 毛玻璃未读气泡。
class DraggablePopBadge extends StatefulWidget {
  const DraggablePopBadge({
    super.key,
    required this.visible,
    this.label,
    this.child,
    this.alignment = Alignment.topRight,
    this.offset = Offset.zero,
    this.compact = false,
    this.dotSize = 9.0,
    this.breakDistance = 72.0,
    this.onPopped,
    this.cascadeCoordinator,
    this.participateInCascade = true,
  });

  final bool visible;
  final String? label;
  final Widget? child;
  final Alignment alignment;
  final Offset offset;
  final bool compact;
  final double dotSize;
  final double breakDistance;
  final VoidCallback? onPopped;
  final WhisperCascadePopCoordinator? cascadeCoordinator;
  final bool participateInCascade;

  @override
  State<DraggablePopBadge> createState() => _DraggablePopBadgeState();
}

class _DraggablePopBadgeState extends State<DraggablePopBadge>
    with TickerProviderStateMixin {
  final GlobalKey _anchorKey = GlobalKey();
  OverlayEntry? _dragOverlay;
  AnimationController? _springController;
  Offset _anchorGlobalCenter = Offset.zero;
  Offset _dragOffset = Offset.zero;
  bool _tetherBroken = false;
  bool _dragging = false;
  bool _poppedLocally = false;
  bool _bursting = false;

  bool get isCurrentlyVisible => widget.visible && !_poppedLocally;

  @override
  void initState() {
    super.initState();
    _syncRegistration();
  }

  @override
  void didUpdateWidget(covariant DraggablePopBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cascadeCoordinator != widget.cascadeCoordinator ||
        oldWidget.participateInCascade != widget.participateInCascade) {
      oldWidget.cascadeCoordinator?._unregister(this);
      _syncRegistration();
    }
    if (widget.visible &&
        (!oldWidget.visible || oldWidget.label != widget.label)) {
      _poppedLocally = false;
    }
  }

  void _syncRegistration() {
    if (widget.participateInCascade && widget.cascadeCoordinator != null) {
      widget.cascadeCoordinator!._register(this);
    }
  }

  @override
  void dispose() {
    widget.cascadeCoordinator?._unregister(this);
    _removeDragOverlay();
    _springController?.dispose();
    super.dispose();
  }

  Offset _globalCenter() {
    final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return Offset.zero;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  Size _badgeSize() {
    final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) {
      return Size(widget.compact ? 15 : 18, widget.compact ? 15 : 18);
    }
    return box.size;
  }

  void _removeDragOverlay() {
    _dragOverlay?.remove();
    _dragOverlay = null;
  }

  void _onPanStart(DragStartDetails details) {
    if (!isCurrentlyVisible || _bursting) return;
    _springController?.stop();
    _anchorGlobalCenter = _globalCenter();
    _dragOffset = Offset.zero;
    _tetherBroken = false;
    _dragging = true;
    final motion = AppDesignConfig.effectiveMotion(context);
    if (motion == AppMotionLevel.full) {
      _showDragOverlay();
    }
    setState(() {});
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_dragging) return;
    _dragOffset += details.delta;
    final dist = _dragOffset.distance;
    if (!_tetherBroken && dist >= widget.breakDistance) {
      _tetherBroken = true;
      HapticFeedback.lightImpact();
    }
    _dragOverlay?.markNeedsBuild();
  }

  void _onPanEnd(DragEndDetails details) {
    if (!_dragging) return;
    final releasedOffset = _dragOffset;
    final dist = releasedOffset.distance;
    _dragging = false;

    if (dist >= widget.breakDistance) {
      final burstPos = _anchorGlobalCenter + releasedOffset;
      final dir = dist > 0.001 ? releasedOffset / dist : Offset.zero;
      _removeDragOverlay();
      unawaited(_playBurstAt(burstPos, direction: dir, invokeCallback: true));
      return;
    }

    final motion = AppDesignConfig.effectiveMotion(context);
    if (motion != AppMotionLevel.full || _dragOverlay == null) {
      _removeDragOverlay();
      if (mounted) setState(() {});
      return;
    }

    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _springController?.dispose();
    _springController = controller;
    final anim = Tween<Offset>(begin: releasedOffset, end: Offset.zero).animate(
      CurvedAnimation(parent: controller, curve: Curves.elasticOut),
    );
    controller
      ..addListener(() {
        _dragOffset = anim.value;
        _dragOverlay?.markNeedsBuild();
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed) {
          _removeDragOverlay();
          if (mounted) setState(() {});
        }
      })
      ..forward();
  }

  void _onPanCancel() {
    if (!_dragging) return;
    _dragging = false;
    _removeDragOverlay();
    if (mounted) setState(() {});
  }

  void _showDragOverlay() {
    _removeDragOverlay();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    final isDark = ColorScheme.of(context).brightness == Brightness.dark;
    final crimson = isDark ? const Color(0xFFFF4D67) : const Color(0xFFFF3855);
    final size = _badgeSize();
    final baseRadius = math.max(size.width, size.height) * 0.42;

    _dragOverlay = OverlayEntry(
      builder: (_) {
        final targetCenter = _anchorGlobalCenter + _dragOffset;
        final dist = _dragOffset.distance;
        final progress = (dist / widget.breakDistance).clamp(0.0, 1.0);
        return IgnorePointer(
          child: Stack(
            children: [
              if (!_tetherBroken && dist > 1)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ElasticTetherPainter(
                      anchor: _anchorGlobalCenter,
                      current: targetCenter,
                      anchorRadius: baseRadius * (1.0 - progress * 0.62),
                      headRadius: baseRadius * 0.85,
                      color: crimson.withValues(alpha: 0.82),
                    ),
                  ),
                ),
              Positioned(
                left: targetCenter.dx - size.width / 2,
                top: targetCenter.dy - size.height / 2,
                child: Transform.scale(
                  scale: _tetherBroken ? 1.12 : 1.0 + progress * 0.08,
                  child: GlassUnreadBadge(
                    label: widget.label,
                    compact: widget.compact,
                    dotSize: widget.dotSize,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    overlay.insert(_dragOverlay!);
  }

  /// 对外暴露：由级联协调器按从上到下顺序调用，爆破当前气泡。
  Future<void> triggerBurstPop({bool invokeCallback = true}) async {
    if (!isCurrentlyVisible || _bursting) return;
    await _playBurstAt(
      _globalCenter(),
      direction: Offset.zero,
      invokeCallback: invokeCallback,
    );
  }

  Future<void> _playBurstAt(
    Offset center, {
    required Offset direction,
    required bool invokeCallback,
  }) async {
    if (_bursting) return;
    _bursting = true;
    final motion = AppDesignConfig.effectiveMotion(context);
    if (mounted) {
      setState(() => _poppedLocally = true);
    }
    if (motion != AppMotionLevel.off) {
      HapticFeedback.mediumImpact();
      final overlay = Overlay.maybeOf(context, rootOverlay: true);
      if (overlay != null) {
        final isDark = ColorScheme.of(context).brightness == Brightness.dark;
        final color = isDark ? const Color(0xFFFF4D67) : const Color(0xFFFF3855);
        await _BubbleBurstOverlay.play(
          overlay: overlay,
          center: center,
          direction: direction,
          color: color,
          reduced: motion == AppMotionLevel.reduced,
        );
      }
    }
    _bursting = false;
    if (invokeCallback) {
      widget.onPopped?.call();
    }
  }

  Widget _buildBadge({bool interactive = true}) {
    final badge = Opacity(
      opacity: _dragging ? 0.0 : 1.0,
      child: KeyedSubtree(
        key: _anchorKey,
        child: GlassUnreadBadge(
          label: widget.label,
          compact: widget.compact,
          dotSize: widget.dotSize,
        ),
      ),
    );
    if (!interactive) return badge;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      onPanCancel: _onPanCancel,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: badge,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final show = isCurrentlyVisible;
    if (widget.child == null) {
      return show ? _buildBadge() : const SizedBox.shrink();
    }
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        widget.child!,
        if (show)
          Align(
            alignment: widget.alignment,
            widthFactor: 1,
            heightFactor: 1,
            child: Transform.translate(
              offset: widget.offset,
              child: _buildBadge(),
            ),
          ),
      ],
    );
  }
}

class _ElasticTetherPainter extends CustomPainter {
  const _ElasticTetherPainter({
    required this.anchor,
    required this.current,
    required this.anchorRadius,
    required this.headRadius,
    required this.color,
  });

  final Offset anchor;
  final Offset current;
  final double anchorRadius;
  final double headRadius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final diff = current - anchor;
    final dist = diff.distance;
    if (dist <= 1) return;
    final normal = Offset(-diff.dy / dist, diff.dx / dist);
    final mid = Offset((anchor.dx + current.dx) / 2, (anchor.dy + current.dy) / 2);

    final a1 = anchor + normal * anchorRadius;
    final a2 = anchor - normal * anchorRadius;
    final c1 = current + normal * headRadius;
    final c2 = current - normal * headRadius;

    final path = Path()
      ..moveTo(a1.dx, a1.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, c1.dx, c1.dy)
      ..lineTo(c2.dx, c2.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, a2.dx, a2.dy)
      ..close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas
      ..drawCircle(anchor, math.max(1.5, anchorRadius), paint)
      ..drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ElasticTetherPainter oldDelegate) =>
      oldDelegate.anchor != anchor ||
      oldDelegate.current != current ||
      oldDelegate.anchorRadius != anchorRadius ||
      oldDelegate.color != color;
}

class _BubbleBurstOverlay extends StatefulWidget {
  const _BubbleBurstOverlay({
    required this.center,
    required this.direction,
    required this.color,
    required this.reduced,
    required this.onDone,
  });

  final Offset center;
  final Offset direction;
  final Color color;
  final bool reduced;
  final VoidCallback onDone;

  static Future<void> play({
    required OverlayState overlay,
    required Offset center,
    required Offset direction,
    required Color color,
    required bool reduced,
  }) {
    final completer = Completer<void>();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _BubbleBurstOverlay(
        center: center,
        direction: direction,
        color: color,
        reduced: reduced,
        onDone: () {
          entry.remove();
          if (!completer.isCompleted) completer.complete();
        },
      ),
    );
    overlay.insert(entry);
    return completer.future;
  }

  @override
  State<_BubbleBurstOverlay> createState() => _BubbleBurstOverlayState();
}

class _BubbleBurstOverlayState extends State<_BubbleBurstOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.reduced ? 180 : 320),
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onDone();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) => CustomPaint(
          size: MediaQuery.sizeOf(context),
          painter: _BubbleBurstPainter(
            center: widget.center,
            direction: widget.direction,
            progress: _controller.value,
            color: widget.color,
            reduced: widget.reduced,
          ),
        ),
      ),
    );
  }
}

class _BubbleBurstPainter extends CustomPainter {
  const _BubbleBurstPainter({
    required this.center,
    required this.direction,
    required this.progress,
    required this.color,
    required this.reduced,
  });

  final Offset center;
  final Offset direction;
  final double progress;
  final Color color;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final eased = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - progress).clamp(0.0, 1.0);

    // Expanding translucent shockwave ring.
    final ringPaint = Paint()
      ..color = color.withValues(alpha: fade * 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (1.0 - eased) * 3.0 + 0.8;
    canvas.drawCircle(center, 8 + eased * (reduced ? 18 : 28), ringPaint);

    if (reduced) return;

    // 8 radial glass droplets biased slightly toward drag direction.
    const dropletCount = 8;
    for (var i = 0; i < dropletCount; i++) {
      final angle = (math.pi * 2 / dropletCount) * i + 0.25;
      final radial = Offset(math.cos(angle), math.sin(angle));
      final drift = radial * (6 + eased * 24) + direction * (eased * 12);
      final r = (1.0 - eased * 0.78) * (i.isEven ? 3.8 : 2.6);
      final dotPaint = Paint()
        ..color = Color.alphaBlend(
          Colors.white.withValues(alpha: 0.35),
          color,
        ).withValues(alpha: fade * 0.92);
      canvas.drawCircle(center + drift, math.max(0.4, r), dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BubbleBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
