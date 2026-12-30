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
    required this.labelReveal,
    required this.iconScale,
    required this.shellOpacity,
    required this.glowOpacity,
    required this.ignorePointer,
  });

  /// 垂直位移（邏輯像素）：`< 0` 表示向上微抬撞向無形牆，`> 0` 表示加速向下墜落。
  final double dy;

  /// 外層膠囊真實寬度（避免 `scaleX` 將半圓端帽壓成橢圓）。
  final double width;

  /// 外層膠囊真實高度。
  final double height;

  /// 導覽文字展開度：`1.0` 完全展開、`0.0` 已同步收合進圖示處。
  final double labelReveal;

  /// 單層統一導覽圖示的縮放比例，隨膠囊一併縮小。
  final double iconScale;

  /// 外層膠囊殼體不透明度。
  final double shellOpacity;

  /// 撞牆頂點與最小膠囊下落期間的微光層不透明度。
  final double glowOpacity;

  /// 開始收合後禁用點擊命中。
  final bool ignorePointer;
}

/// 單幀頂部操作列（搜尋框／通知鈴鐺／頭像或寬螢幕左側 3 圓形按鈕組）的鏡像拋物線狀態快照。
@immutable
class FloatingTopBarFrame {
  const FloatingTopBarFrame({
    required this.dy,
    required this.scale,
    required this.contentReveal,
    required this.slotHeight,
    required this.shellOpacity,
    required this.ignorePointer,
  });

  /// 垂直位移（邏輯像素）：`> 0` 表示向下微沉蓄力，` < 0` 表示向上拋出收合。
  final double dy;

  /// 等比縮放比例。
  final double scale;

  /// 內容展開度：`1.0` 完全展開、`0.0` 已於收合初段同步淡出。
  final double contentReveal;

  /// 豎屏頂欄佔位高度：由 `fullHeight` 平滑收至 `0.0`，讓下方 Tab 列順暢上滑。
  final double slotHeight;

  /// 不透明度。
  final double shellOpacity;

  /// 開始收合後禁用點擊命中。
  final bool ignorePointer;
}

/// 懸浮氣泡底欄拋物線引力收合／鏡像回彈展開的純數學物理曲線。
///
/// 單層統一變形進度 `p ∈ [0.0, 1.0]`：
/// - `0.0 → 0.26`：文字立即同步向上收合進圖示處並消失，圖示滑向膠囊垂直正中；
/// - `0.16 → 0.58`：圖示隨膠囊一同縮小並伴隨拋物線減速微幅上浮至無形牆頂點（`0.36`），
///   碰壁後轉為緩慢下移並於 `0.58` 收合至最小膠囊狀態；
/// - `0.58 → 1.0`：最小膠囊（僅含縮略圖示、無文字）受重力加速墜落並於尾段淡出消失。
///
/// 展開時以完全相同的純函數從 `1.0 → 0.0` 反向驅動：膠囊撞牆回彈展開至一半稍過（`p ≈ 0.26`）
/// 後，文字才從圖示處向下方優雅展開出現，呈完美鏡像效果。
abstract final class FloatingBubbleMotion {
  static const double labelCollapseEndProgress = 0.24;
  static const double apexProgress = 0.34;
  static const double morphEndProgress = 0.56;
  static const double minCapsuleHeight = 34.0;

  static const Duration collapseDurationFull = Duration(milliseconds: 360);
  static const Duration expandDurationFull = Duration(milliseconds: 390);
  static const Duration collapseDurationReduced = Duration(milliseconds: 190);
  static const Duration expandDurationReduced = Duration(milliseconds: 210);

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
        labelReveal: 1.0,
        iconScale: 1.0,
        shellOpacity: 1.0,
        glowOpacity: 0.0,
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

    // 外層膠囊真實寬高收合：混合線性分量消除 easeInOutCubic 在 p=0 附近的遲緩停頓，
    // 讓大氣泡段（收合前半／展開後半）更俐落，小膠囊拋物線段維持柔順夢幻
    final rawMorph = (p / morphEndProgress).clamp(0.0, 1.0);
    final morphT = (0.45 * rawMorph +
            0.55 * Curves.easeInOutQuad.transform(rawMorph))
        .clamp(0.0, 1.0);
    final dropT = ((p - morphEndProgress) / (1.0 - morphEndProgress)).clamp(
      0.0,
      1.0,
    );
    final baseWidth = ui.lerpDouble(fullWidth, minWidth, morphT)!;
    final width = ui.lerpDouble(baseWidth, minWidth * 0.90, dropT * dropT)!;
    final height = ui.lerpDouble(fullHeight, minCapsuleHeight, morphT)!;

    // 文字於 p ∈ [0.0, 0.24] 立刻同步向上收合進圖示處；展開時則於過半後自圖示處向下展開
    final labelT = (p / labelCollapseEndProgress).clamp(0.0, 1.0);
    final labelReveal = p >= labelCollapseEndProgress
        ? 0.0
        : (1.0 - Curves.easeOutQuad.transform(labelT)).clamp(0.0, 1.0);

    // 圖示與膠囊本體自 p = 0 起嚴格 1:1 同步縮放，始終緊貼氣泡尺寸（無延遲、無跳變）
    final baseIconScale = ui.lerpDouble(1.0, 0.62, morphT)!;
    final iconScale = ui.lerpDouble(baseIconScale, 0.56, dropT * dropT)!;

    // 殼體尾段加速淡出，並在頂點附近泛起極淡的玻璃微光
    final tailT = ((p - 0.78) / 0.22).clamp(0.0, 1.0);
    final shellOpacity = p >= 1.0
        ? 0.0
        : (1.0 - Curves.easeInQuad.transform(tailT)).clamp(0.0, 1.0);
    final glowOpacity =
        (math.sin(p * math.pi) * (1.0 - labelReveal * 0.85) * shellOpacity)
            .clamp(0.0, 1.0);

    return FloatingBubbleFrame(
      dy: dy,
      width: width,
      height: height,
      labelReveal: labelReveal,
      iconScale: iconScale,
      shellOpacity: shellOpacity,
      glowOpacity: glowOpacity,
      ignorePointer: p > 0.15,
    );
  }

  /// 與底部懸浮氣泡完全鏡像同步的頂部操作列拋物線物理曲線。
  ///
  /// 共用 [labelCollapseEndProgress]、[apexProgress]、[morphEndProgress]，
  /// 確保收合／展開時頂部與底部在同一幀到達蓄力頂點與收合終點。
  static FloatingTopBarFrame evaluateTopBar(
    double progress, {
    required double fullHeight,
    bool reduced = false,
  }) {
    final p = progress.clamp(0.0, 1.0);
    if (p <= 0.0) {
      return FloatingTopBarFrame(
        dy: 0.0,
        scale: 1.0,
        contentReveal: 1.0,
        slotHeight: fullHeight,
        shellOpacity: 1.0,
        ignorePointer: false,
      );
    }

    final apexDrop = reduced ? 5.0 : 10.0;
    final liftDistance = reduced ? 58.0 : 76.0;

    final double dy;
    if (p <= apexProgress) {
      final u = (apexProgress - p) / apexProgress;
      dy = apexDrop * (1.0 - u * u);
    } else {
      final v = (p - apexProgress) / (1.0 - apexProgress);
      dy = apexDrop - (apexDrop + liftDistance) * math.pow(v, 2.4).toDouble();
    }

    final rawMorph = (p / morphEndProgress).clamp(0.0, 1.0);
    final morphT = (0.45 * rawMorph +
            0.55 * Curves.easeInOutQuad.transform(rawMorph))
        .clamp(0.0, 1.0);
    final dropT = ((p - morphEndProgress) / (1.0 - morphEndProgress)).clamp(
      0.0,
      1.0,
    );
    final scale = ui.lerpDouble(
      ui.lerpDouble(1.0, 0.72, morphT)!,
      0.64,
      dropT * dropT,
    )!;

    final labelT = (p / labelCollapseEndProgress).clamp(0.0, 1.0);
    final contentReveal = p >= labelCollapseEndProgress
        ? 0.0
        : (1.0 - Curves.easeOutQuad.transform(labelT)).clamp(0.0, 1.0);

    final slotT =
        ((p - labelCollapseEndProgress) / (1.0 - labelCollapseEndProgress))
            .clamp(0.0, 1.0);
    final slotHeight = ui.lerpDouble(
      fullHeight,
      0.0,
      Curves.easeInOutCubic.transform(slotT),
    )!;

    final tailT = ((p - 0.78) / 0.22).clamp(0.0, 1.0);
    final shellOpacity = p >= 1.0
        ? 0.0
        : (1.0 - Curves.easeInQuad.transform(tailT)).clamp(0.0, 1.0);

    return FloatingTopBarFrame(
      dy: dy,
      scale: scale,
      contentReveal: contentReveal,
      slotHeight: slotHeight,
      shellOpacity: shellOpacity,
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
        (_controller.isAnimating || (_controller.value - target).abs() < 0.001)) {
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
