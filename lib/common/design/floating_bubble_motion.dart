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
    required this.clusterScale,
    required this.searchShrinkT,
    required this.mergeT,
    this.collapseT = 0.0,
    required this.contentReveal,
    required this.slotHeight,
    required this.shellOpacity,
    required this.ignorePointer,
  });

  /// 垂直位移（邏輯像素）：`> 0` 表示向下微沉蓄力，` < 0` 表示向上拋出收合。
  final double dy;

  /// 寬螢幕整體縮放比例（與 [clusterScale] 同步）。
  final double scale;

  /// 合併成三枚圓形按鈕後一併縮小的等比縮放比例。
  final double clusterScale;

  /// 左側搜尋欄向內收縮成圓形放大鏡按鈕的進度：`0.0` 全寬、`1.0` 純圓。
  final double searchShrinkT;

  /// 三枚按鈕向中軸線合併置中的進度：`0.0` 分佈兩側、`1.0` 中間按鈕嚴格居中。
  final double mergeT;

  /// 合併完成後整體磁吸內聚、縮小並收起的進度：`0.0` 剛合併、`1.0` 完全收合。
  final double collapseT;

  /// 搜尋欄佔位文字展開度：`1.0` 完全展開、`0.0` 已於收合初段同步淡出。
  final double contentReveal;

  /// 豎屏頂欄佔位高度：由 `fullHeight` 平滑收至 `0.0`，讓下方 Tab 列順暢上滑。
  final double slotHeight;

  /// 不透明度。
  final double shellOpacity;

  /// 開始收合後禁用點擊命中。
  final bool ignorePointer;
}

/// 單幀豎屏頂欄三枚元素（搜尋欄／通知鈴鐺／頭像）在可用寬度內的精準幾何定位。
@immutable
class FloatingTopBarLayout {
  const FloatingTopBarLayout({
    required this.searchLeft,
    required this.searchWidth,
    required this.msgLeft,
    required this.avatarLeft,
  });

  final double searchLeft;
  final double searchWidth;
  final double msgLeft;
  final double avatarLeft;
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

  /// 頂欄同步收展專用時長：收合／展開皆快於底欄懸浮氣泡（`360/390ms`、減弱 `190/210ms`），
  /// 讓上方搜尋欄與兩鈕俐落收攏／就位後底欄再自然落定。
  static const Duration topBarCollapseDurationFull = Duration(
    milliseconds: 280,
  );
  static const Duration topBarExpandDurationFull = Duration(milliseconds: 300);
  static const Duration topBarCollapseDurationReduced = Duration(
    milliseconds: 150,
  );
  static const Duration topBarExpandDurationReduced = Duration(
    milliseconds: 165,
  );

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

  /// 與底部懸浮氣泡相呼應的頂部搜尋欄＋通知＋頭像單一連貫同步收展曲線：
  /// - 收合（`0.0 → 1.0`，總時長 `280ms`／減弱 `150ms`，早於底欄完成）：
  ///   搜尋欄對稱圓滑縮成圓形放大鏡按鈕（`0.00 → 0.85`，`easeInOutSine`），
  ///   **同時**通知鈴鐺與頭像緊貼搜尋欄右側一同向左上斜滑收攏、整體等比縮小並上提淡出；
  ///   提示文字於 `0.00 → 0.30` 柔和淡出。
  /// - 展開（`1.0 → 0.0`，`300ms`／減弱 `165ms`，早於底欄完成）：以完全相同的純函數同步反向展開。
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
        clusterScale: 1.0,
        searchShrinkT: 0.0,
        mergeT: 0.0,
        collapseT: 0.0,
        contentReveal: 1.0,
        slotHeight: fullHeight,
        shellOpacity: 1.0,
        ignorePointer: false,
      );
    }

    // 提示文字於前 30% 柔和淡出，避免搜尋欄收窄時擠壓裁切。
    final rawText = (p / 0.30).clamp(0.0, 1.0);
    final contentReveal = p >= 0.30
        ? 0.0
        : (1.0 - Curves.easeInOutSine.transform(rawText)).clamp(0.0, 1.0);

    // 統一單一動作：搜尋欄收縮與兩側按鈕靠攏完全鎖定，吃滿 85% 時間窗口，Curves.easeInOutSine 圓滑無猛衝。
    final rawShrink = (p / 0.85).clamp(0.0, 1.0);
    final searchShrinkT = Curves.easeInOutSine
        .transform(rawShrink)
        .clamp(0.0, 1.0);
    final mergeT = searchShrinkT;

    // 同步等比縮小並立刻平滑上提，與右兩鈕左移合成連貫的左上斜向收合弧線。
    final collapseT = Curves.easeInOutSine.transform(p).clamp(0.0, 1.0);
    final clusterScale = ui.lerpDouble(1.0, 0.56, collapseT)!;
    final liftDistance = reduced ? 20.0 : 34.0;
    final dy = -liftDistance * collapseT;

    final slotT = ((p - 0.06) / 0.90).clamp(0.0, 1.0);
    final slotHeight = ui.lerpDouble(
      fullHeight,
      0.0,
      Curves.easeInOutSine.transform(slotT),
    )!;

    final fadeT = ((p - 0.52) / 0.48).clamp(0.0, 1.0);
    final shellOpacity = p >= 1.0
        ? 0.0
        : (1.0 - Curves.easeInOutQuad.transform(fadeT)).clamp(0.0, 1.0);

    return FloatingTopBarFrame(
      dy: dy,
      scale: clusterScale,
      clusterScale: clusterScale,
      searchShrinkT: searchShrinkT,
      mergeT: mergeT,
      collapseT: collapseT,
      contentReveal: contentReveal,
      slotHeight: slotHeight,
      shellOpacity: shellOpacity,
      ignorePointer: p > 0.15,
    );
  }

  /// 寬螢幕／橫屏左上角已為三枚獨立圓形按鈕，自 `p = 0.0` 起即直接平滑收縮上提淡出，
  /// 不再沿用豎屏的搜尋欄收縮死區，徹底消除起手停頓感。
  static FloatingTopBarFrame evaluateWideTopBar(
    double progress, {
    required double fullHeight,
    bool reduced = false,
  }) {
    final p = progress.clamp(0.0, 1.0);
    if (p <= 0.0) {
      return FloatingTopBarFrame(
        dy: 0.0,
        scale: 1.0,
        clusterScale: 1.0,
        searchShrinkT: 1.0,
        mergeT: 1.0,
        collapseT: 0.0,
        contentReveal: 0.0,
        slotHeight: fullHeight,
        shellOpacity: 1.0,
        ignorePointer: false,
      );
    }

    final collapseT = Curves.easeInOutSine.transform(p).clamp(0.0, 1.0);
    final scale = ui.lerpDouble(1.0, 0.52, collapseT)!;
    final liftDistance = reduced ? 16.0 : 26.0;
    final dy = -liftDistance * collapseT;
    final slotHeight = ui.lerpDouble(fullHeight, 0.0, collapseT)!;
    final fadeT = ((p - 0.40) / 0.60).clamp(0.0, 1.0);
    final shellOpacity = p >= 1.0
        ? 0.0
        : (1.0 - Curves.easeInOutQuad.transform(fadeT)).clamp(0.0, 1.0);

    return FloatingTopBarFrame(
      dy: dy,
      scale: scale,
      clusterScale: scale,
      searchShrinkT: 1.0,
      mergeT: 1.0,
      collapseT: collapseT,
      contentReveal: 0.0,
      slotHeight: slotHeight,
      shellOpacity: shellOpacity,
      ignorePointer: p > 0.15,
    );
  }

  /// 計算豎屏頂欄三枚元素在任意動畫幀下的精準水平座標（支援 RTL 鏡像）。
  ///
  /// 通知鈴鐺與頭像每一幀都**緊貼搜尋欄右緣**（間距由 `spreadGap` 平滑微收至 `6.0`），
  /// 隨搜尋欄收窄整體自動水平置中，搭配上提形成流暢的左上斜向同步收合。
  static FloatingTopBarLayout layoutTopBarButtons({
    required double availableWidth,
    required double circleSize,
    required bool hasMsgButton,
    required double searchShrinkT,
    required double mergeT,
    double collapseT = 0.0,
    bool isRtl = false,
    double spreadGap = 8.0,
    double mergedGap = 8.0,
  }) {
    final sT = searchShrinkT.clamp(0.0, 1.0);
    final gap = ui.lerpDouble(spreadGap, 6.0, sT)!;

    final avatarRestLeft = (availableWidth - circleSize).clamp(
      0.0,
      double.infinity,
    );
    final msgRestLeft = hasMsgButton
        ? (avatarRestLeft - spreadGap - circleSize).clamp(0.0, double.infinity)
        : avatarRestLeft;
    final fullSearchWidth = hasMsgButton
        ? (msgRestLeft - spreadGap).clamp(circleSize, double.infinity)
        : (avatarRestLeft - spreadGap).clamp(circleSize, double.infinity);

    final searchWidth = ui.lerpDouble(fullSearchWidth, circleSize, sT)!;
    final rightButtonsSpan = hasMsgButton
        ? 2.0 * (circleSize + gap)
        : (circleSize + gap);
    final groupWidth = searchWidth + rightButtonsSpan;
    final maxSearchLeft = (availableWidth - searchWidth).clamp(
      0.0,
      double.infinity,
    );

    var searchLeft = ((availableWidth - groupWidth) / 2.0).clamp(
      0.0,
      maxSearchLeft,
    );
    var msgLeft = searchLeft + searchWidth + gap;
    var avatarLeft = hasMsgButton
        ? (msgLeft + circleSize + gap)
        : (searchLeft + searchWidth + gap);

    if (isRtl) {
      searchLeft = availableWidth - searchLeft - searchWidth;
      msgLeft = availableWidth - msgLeft - circleSize;
      avatarLeft = availableWidth - avatarLeft - circleSize;
    }

    return FloatingTopBarLayout(
      searchLeft: searchLeft,
      searchWidth: searchWidth,
      msgLeft: msgLeft,
      avatarLeft: avatarLeft,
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
    this.collapseDurationFull = FloatingBubbleMotion.collapseDurationFull,
    this.expandDurationFull = FloatingBubbleMotion.expandDurationFull,
    this.collapseDurationReduced = FloatingBubbleMotion.collapseDurationReduced,
    this.expandDurationReduced = FloatingBubbleMotion.expandDurationReduced,
  });

  final RxDouble? barOffset;
  final RxBool? showBottomBar;
  final double topBarHeight;
  final Duration collapseDurationFull;
  final Duration expandDurationFull;
  final Duration collapseDurationReduced;
  final Duration expandDurationReduced;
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
      (AppMotionLevel.reduced, true) => widget.collapseDurationReduced,
      (AppMotionLevel.reduced, false) => widget.expandDurationReduced,
      (_, true) => widget.collapseDurationFull,
      (_, false) => widget.expandDurationFull,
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
