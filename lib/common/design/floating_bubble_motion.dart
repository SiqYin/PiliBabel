import 'dart:math' as math;
import 'dart:ui' as ui show lerpDouble;

import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 單幀懸浮氣泡底欄的物理狀態快照。
@immutable
class FloatingBubbleFrame {
  const FloatingBubbleFrame({
    required this.dy,
    required this.width,
    required this.height,
    required this.contentOpacity,
    required this.contentScale,
    required this.shellOpacity,
    required this.glowOpacity,
    required this.miniIconsOpacity,
    required this.miniIconsScale,
    required this.ignorePointer,
  });

  /// 垂直位移（邏輯像素）：`< 0` 表示向上微抬撞向無形牆，`> 0` 表示加速向下墜落。
  final double dy;

  /// 外層膠囊真實寬度（避免 `scaleX` 將半圓端帽壓成橢圓）。
  final double width;

  /// 外層膠囊真實高度。
  final double height;

  /// 內部導覽圖示與標籤的不透明度。
  final double contentOpacity;

  /// 內部導覽圖示與標籤的縮放比例。
  final double contentScale;

  /// 外層膠囊殼體不透明度。
  final double shellOpacity;

  /// 撞牆頂點與最小膠囊下落期間的微光層不透明度。
  final double glowOpacity;

  /// 最小膠囊內縮略圖示列的不透明度（無文字）。
  final double miniIconsOpacity;

  /// 最小膠囊內縮略圖示列的縮放比例。
  final double miniIconsScale;

  /// 開始收合後禁用點擊命中。
  final bool ignorePointer;
}

/// 懸浮氣泡底欄拋物線引力收合／鏡像回彈展開的純數學物理曲線。
///
/// 進度 `p ∈ [0.0, 1.0]`：
/// - `0.0`：完整展開靜止態；
/// - `0.0 → 0.36`：從兩側向中間收合變小，同時減速向上飄起至無形牆頂點；
/// - `0.36 → 0.58`：碰壁後輕微失重轉向向下緩慢滑落，收合至最小膠囊狀態；
/// - `0.58 → 1.0`：最小膠囊受重力加速墜落並於尾段淡出消失。
///
/// 展開時以完全相同的純函數從 `1.0 → 0.0` 反向驅動，呈完美鏡像效果。
abstract final class FloatingBubbleMotion {
  static const double apexProgress = 0.36;
  static const double morphEndProgress = 0.58;
  static const double minCapsuleHeight = 34.0;

  static const Duration collapseDurationFull = Duration(milliseconds: 400);
  static const Duration expandDurationFull = Duration(milliseconds: 440);
  static const Duration collapseDurationReduced = Duration(milliseconds: 210);
  static const Duration expandDurationReduced = Duration(milliseconds: 240);

  static FloatingBubbleFrame evaluate(
    double progress, {
    required double fullWidth,
    double fullHeight = 64.0,
    bool reduced = false,
    int destinationCount = 3,
  }) {
    final p = progress.clamp(0.0, 1.0);
    if (p <= 0.0) {
      return FloatingBubbleFrame(
        dy: 0.0,
        width: fullWidth,
        height: fullHeight,
        contentOpacity: 1.0,
        contentScale: 1.0,
        shellOpacity: 1.0,
        glowOpacity: 0.0,
        miniIconsOpacity: 0.0,
        miniIconsScale: 1.0,
        ignorePointer: false,
      );
    }

    final apexLift = reduced ? 8.0 : 16.0;
    final dropDistance = reduced ? 104.0 : 128.0;
    final targetMinWidth = 11.0 + destinationCount.clamp(2, 5) * 25.0;
    final minWidth = fullWidth < targetMinWidth ? fullWidth : targetMinWidth;

    // C¹ 連續拋物線垂直位移：前半減速上浮至 -apexLift，後半失重轉向並加速下墜
    final double dy;
    if (p <= apexProgress) {
      final u = (apexProgress - p) / apexProgress;
      dy = -apexLift * (1.0 - u * u);
    } else {
      final v = (p - apexProgress) / (1.0 - apexProgress);
      dy = -apexLift + (apexLift + dropDistance) * math.pow(v, 2.4).toDouble();
    }

    // 外層膠囊真實寬高收合，尾段高速下墜加入輕微氣動收窄
    final morphT = Curves.easeInOutCubic.transform(
      (p / morphEndProgress).clamp(0.0, 1.0),
    );
    final dropT = ((p - morphEndProgress) / (1.0 - morphEndProgress)).clamp(
      0.0,
      1.0,
    );
    final baseWidth = ui.lerpDouble(fullWidth, minWidth, morphT)!;
    final width = ui.lerpDouble(baseWidth, minWidth * 0.90, dropT * dropT)!;
    final height = ui.lerpDouble(fullHeight, minCapsuleHeight, morphT)!;

    // 內容在膠囊收窄至最小前率先輕柔內收淡出，零擁擠與零裁切
    final contentT = ((p - 0.05) / 0.34).clamp(0.0, 1.0);
    final contentOpacity = (1.0 - Curves.easeOutCubic.transform(contentT))
        .clamp(0.0, 1.0);
    final contentScale = ui.lerpDouble(
      1.0,
      0.84,
      Curves.easeInOutCubic.transform(contentT),
    )!;

    // 縮略圖示列在文字淡出途中順滑接棒顯現（p ∈ [0.16, 0.40]），杜絕空白氣泡空窗
    final miniInT = ((p - 0.16) / 0.24).clamp(0.0, 1.0);
    final miniIconsOpacity = Curves.easeOutCubic
        .transform(miniInT)
        .clamp(0.0, 1.0);
    final miniSettleScale = ui.lerpDouble(
      1.12,
      1.0,
      Curves.easeOutCubic.transform(miniInT),
    )!;
    final miniIconsScale = ui.lerpDouble(miniSettleScale, 0.90, dropT * dropT)!;

    // 殼體尾段加速淡出，並在頂點附近泛起極淡的玻璃微光
    final tailT = ((p - 0.78) / 0.22).clamp(0.0, 1.0);
    final shellOpacity = p >= 1.0
        ? 0.0
        : (1.0 - Curves.easeInQuad.transform(tailT)).clamp(0.0, 1.0);
    final glowOpacity =
        (math.sin(p * math.pi) * (1.0 - contentOpacity * 0.7) * shellOpacity)
            .clamp(0.0, 1.0);

    return FloatingBubbleFrame(
      dy: dy,
      width: width,
      height: height,
      contentOpacity: contentOpacity,
      contentScale: contentScale,
      shellOpacity: shellOpacity,
      glowOpacity: glowOpacity,
      miniIconsOpacity: miniIconsOpacity,
      miniIconsScale: miniIconsScale,
      ignorePointer: p > 0.15,
    );
  }
}

/// 監聽底欄滾動偏移（sync）或顯隱布林值（instant），
/// 在 PiliBabel 風格下以拋物線收合／鏡像展開驅動懸浮氣泡底欄；
/// 在 PiliPlus 原風格下完全退回 `classicBuilder`。
class FloatingBubbleHideAnimator extends StatefulWidget {
  const FloatingBubbleHideAnimator({
    super.key,
    required this.builder,
    required this.classicBuilder,
    this.barOffset,
    this.showBottomBar,
    this.topBarHeight = 56.0,
  });

  final RxDouble? barOffset;
  final RxBool? showBottomBar;
  final double topBarHeight;
  final Widget Function(BuildContext context, double collapseProgress) builder;
  final Widget Function(BuildContext context) classicBuilder;

  @override
  State<FloatingBubbleHideAnimator> createState() =>
      _FloatingBubbleHideAnimatorState();
}

class _FloatingBubbleHideAnimatorState extends State<FloatingBubbleHideAnimator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: _initialCollapsed ? 1.0 : 0.0,
  );
  Worker? _offsetWorker;
  Worker? _showWorker;
  double _lastOffset = 0.0;
  bool _targetHidden = false;

  bool get _initialCollapsed {
    if (widget.showBottomBar case final show?) {
      return !show.value;
    }
    if (widget.barOffset case final off?) {
      return off.value >= widget.topBarHeight - 1.0;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _targetHidden = _initialCollapsed;
    _lastOffset = widget.barOffset?.value ?? 0.0;
    _bindWorkers();
  }

  @override
  void didUpdateWidget(covariant FloatingBubbleHideAnimator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.barOffset != widget.barOffset ||
        oldWidget.showBottomBar != widget.showBottomBar) {
      _disposeWorkers();
      _lastOffset = widget.barOffset?.value ?? 0.0;
      _bindWorkers();
    }
  }

  void _bindWorkers() {
    if (widget.barOffset case final barOffset?) {
      _offsetWorker = ever<double>(barOffset, _onBarOffsetChanged);
    }
    if (widget.showBottomBar case final showBottomBar?) {
      _showWorker = ever<bool>(showBottomBar, (show) => _setHidden(!show));
    }
  }

  void _disposeWorkers() {
    _offsetWorker?.dispose();
    _offsetWorker = null;
    _showWorker?.dispose();
    _showWorker = null;
  }

  void _onBarOffsetChanged(double offset) {
    final delta = offset - _lastOffset;
    _lastOffset = offset;

    if (offset <= 1.0) {
      _setHidden(false);
    } else if (offset >= widget.topBarHeight - 1.0) {
      _setHidden(true);
    } else if (delta > 0.5 && offset >= 12.0) {
      _setHidden(true);
    } else if (delta < -0.5 && offset <= widget.topBarHeight - 12.0) {
      _setHidden(false);
    }
  }

  void _setHidden(bool hidden) {
    if (!mounted) return;
    final target = hidden ? 1.0 : 0.0;
    if (_targetHidden == hidden &&
        (_controller.value - target).abs() < 0.001 &&
        !_controller.isAnimating) {
      return;
    }
    _targetHidden = hidden;

    final level = AppDesignConfig.effectiveMotion(context);
    if (level == AppMotionLevel.off) {
      _controller.value = target;
      return;
    }
    final duration = switch ((level, hidden)) {
      (AppMotionLevel.reduced, true) =>
        FloatingBubbleMotion.collapseDurationReduced,
      (AppMotionLevel.reduced, false) =>
        FloatingBubbleMotion.expandDurationReduced,
      (_, true) => FloatingBubbleMotion.collapseDurationFull,
      (_, false) => FloatingBubbleMotion.expandDurationFull,
    };
    _controller.animateTo(target, duration: duration, curve: Curves.linear);
  }

  @override
  void dispose() {
    _disposeWorkers();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!AppDesignConfig.isExpressive) {
        return widget.classicBuilder(context);
      }
      return AnimatedBuilder(
        animation: _controller,
        builder: (ctx, _) => widget.builder(ctx, _controller.value),
      );
    });
  }
}
