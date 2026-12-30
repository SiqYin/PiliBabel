import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:PiliPlus/common/design/app_motion.dart';
import 'package:PiliPlus/common/design/app_shapes.dart';
import 'package:PiliPlus/common/design/glass_surface.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 滑动气泡分段选择器的单个选项。
class BubbleSegmentOption<T> {
  const BubbleSegmentOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// 参考生态标志性的「滑动弹性气泡分段选择器」。
///
/// - 点击任意选项，或直接**横向滑动拖动**气泡即可平滑切换选项；
/// - 使用 `AppMotion.spring` 弹性滑移，自动适配 RTL 与 Material You `ColorScheme`；
/// - 在 `PiliPlus 原风格` 或 `关闭` 动效级别下仍完整可用，仅关闭过渡动画。
class BubbleSegmentedControl<T> extends StatefulWidget {
  const BubbleSegmentedControl({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    this.height = 44.0,
    this.padding = 4.0,
    this.enableHaptics = true,
    this.alwaysAnimate = false,
    this.useGlass = true,
  }) : assert(options.length >= 2);

  final List<BubbleSegmentOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;
  final double height;
  final double padding;
  final bool enableHaptics;

  /// 当用于在 `PiliBabel` 与 `PiliPlus` 风格之间切换时置为 true，
  /// 确保切换入经典风格的那一帧滑块胶囊依然平滑滑移，不因风格状态瞬间变更为
  /// `AppMotionLevel.off` 而闪烁跳转。
  final bool alwaysAnimate;

  /// 在 `PiliBabel` 新风格下为外轨启用轻层毛玻璃（默认开启）。
  final bool useGlass;

  @override
  State<BubbleSegmentedControl<T>> createState() =>
      _BubbleSegmentedControlState<T>();
}

class _BubbleSegmentedControlState<T> extends State<BubbleSegmentedControl<T>> {
  int _dragIndex = -1;
  bool _dragging = false;

  int get _selectedIndex {
    final idx = widget.options.indexWhere(
      (o) => o.value == widget.selectedValue,
    );
    return idx >= 0 ? idx : 0;
  }

  static bool _isExpandedText() {
    try {
      return Pref.videoTitleFull;
    } catch (_) {
      return false;
    }
  }

  int _indexForDx(double dx, double innerWidth, bool isRtl) {
    final count = widget.options.length;
    if (innerWidth <= 0 || count == 0) return 0;
    final clamped = dx.clamp(0.0, innerWidth - 0.01);
    final raw = (clamped / (innerWidth / count)).floor().clamp(0, count - 1);
    return isRtl ? (count - 1 - raw) : raw;
  }

  void _selectIndex(int index) {
    if (index < 0 || index >= widget.options.length) return;
    final target = widget.options[index].value;
    if (target == widget.selectedValue) return;
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    widget.onChanged(target);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final count = widget.options.length;

    return Obx(() {
      final level = AppDesignConfig.effectiveMotion(context);
      final Duration duration;
      final Curve curve;
      final Duration itemDuration;
      final Curve itemCurve;
      final bool showPillShadow;

      if (widget.alwaysAnimate) {
        final configured = AppDesignConfig.motionLevel.value;
        var baseLevel = configured;
        if (baseLevel == AppMotionLevel.full &&
            AppDesignConfig.followSystemReduce.value) {
          try {
            if (MediaQuery.disableAnimationsOf(context)) {
              baseLevel = AppMotionLevel.reduced;
            }
          } catch (_) {}
        }
        if (_dragging) {
          duration = const Duration(milliseconds: 90);
          curve = AppMotion.soft;
        } else {
          switch (baseLevel) {
            case AppMotionLevel.full:
              duration = const Duration(milliseconds: 280);
              curve = AppMotion.spring;
            case AppMotionLevel.reduced:
              duration = const Duration(milliseconds: 200);
              curve = AppMotion.soft;
            case AppMotionLevel.off:
              duration = const Duration(milliseconds: 220);
              curve = AppMotion.emphasized;
          }
        }
        itemDuration = const Duration(milliseconds: 180);
        itemCurve = AppMotion.soft;
        showPillShadow = true;
      } else {
        duration = _dragging
            ? const Duration(milliseconds: 90)
            : AppMotion.duration(AppMotion.bubbleSlide, context);
        curve = _dragging
            ? AppMotion.soft
            : AppMotion.curve(AppMotion.spring, context);
        itemDuration = AppMotion.duration(AppMotion.short, context);
        itemCurve = AppMotion.curve(AppMotion.soft, context);
        showPillShadow = level != AppMotionLevel.off;
      }

      final activeIndex = _dragging && _dragIndex >= 0
          ? _dragIndex
          : _selectedIndex;
      final expanded = _isExpandedText();
      final effectiveHeight = expanded && widget.height < 50.0
          ? 50.0
          : widget.height;

      return LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : count * 92.0 + widget.padding * 2;
          final innerWidth = (maxWidth - widget.padding * 2).clamp(
            0.0,
            double.infinity,
          );
          final segmentWidth = innerWidth / count;
          final visualIndex = isRtl ? (count - 1 - activeIndex) : activeIndex;

          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (details) {
              final dx = details.localPosition.dx - widget.padding;
              final idx = _indexForDx(dx, innerWidth, isRtl);
              setState(() {
                _dragging = true;
                _dragIndex = idx;
              });
              _selectIndex(idx);
            },
            onHorizontalDragUpdate: (details) {
              final dx = details.localPosition.dx - widget.padding;
              final idx = _indexForDx(dx, innerWidth, isRtl);
              if (idx != _dragIndex) {
                setState(() => _dragIndex = idx);
                _selectIndex(idx);
              }
            },
            onHorizontalDragEnd: (_) {
              final idx = _dragIndex;
              setState(() {
                _dragging = false;
                _dragIndex = -1;
              });
              if (idx >= 0) _selectIndex(idx);
            },
            onHorizontalDragCancel: () {
              setState(() {
                _dragging = false;
                _dragIndex = -1;
              });
            },
            child: RepaintBoundary(
              child: SizedBox(
                height: effectiveHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: (AppDesignConfig.isExpressive && widget.useGlass)
                          ? const GlassSurface(
                              tier: GlassTier.subtle,
                              borderRadius: AppShapes.pillBorderRadius,
                              child: SizedBox.expand(),
                            )
                          : DecoratedBox(
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHigh,
                                borderRadius: AppShapes.pillBorderRadius,
                                border: Border.all(
                                  color: colorScheme.outlineVariant.withValues(
                                    alpha: isDark ? 0.2 : 0.35,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(widget.padding),
                      child: Stack(
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(end: visualIndex.toDouble()),
                            duration: duration,
                            curve: curve,
                            builder: (context, animatedIndex, child) {
                              return Positioned(
                                key: const ValueKey(
                                  'bubble_segmented_active_pill',
                                ),
                                left: animatedIndex * segmentWidth,
                                top: 0,
                                bottom: 0,
                                width: segmentWidth,
                                child: child!,
                              );
                            },
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                borderRadius: AppShapes.pillBorderRadius,
                                boxShadow: !showPillShadow
                                    ? null
                                    : [
                                        BoxShadow(
                                          color: colorScheme.primary.withValues(
                                            alpha: isDark ? 0.32 : 0.26,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                              ),
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < count; i++)
                                Expanded(
                                  child: _SegmentTapItem<T>(
                                    option: widget.options[i],
                                    selected: i == activeIndex,
                                    maxLines: expanded ? 2 : 1,
                                    duration: itemDuration,
                                    curve: itemCurve,
                                    onTap: () => _selectIndex(i),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          );
        },
      );
    });
  }
}

class _SegmentTapItem<T> extends StatelessWidget {
  const _SegmentTapItem({
    required this.option,
    required this.selected,
    required this.maxLines,
    required this.duration,
    required this.curve,
    required this.onTap,
  });

  final BubbleSegmentOption<T> option;
  final bool selected;
  final int maxLines;
  final Duration duration;
  final Curve curve;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = selected
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;

    return Semantics(
      selected: selected,
      button: true,
      label: option.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: maxLines > 1 ? 4 : 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (option.icon != null) ...[
                  Icon(option.icon, size: 16, color: color),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: duration,
                    curve: curve,
                    style: TextStyle(
                      color: color,
                      fontSize: maxLines > 1 ? 12 : 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      height: 1.15,
                    ),
                    child: Text(
                      option.label,
                      maxLines: maxLines,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
