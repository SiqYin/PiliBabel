import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:PiliPlus/common/design/app_motion.dart';
import 'package:PiliPlus/common/design/app_shapes.dart';
import 'package:material_ui/material_ui.dart';

/// 异步解析 `cid` 等点击前置请求时的轻量气泡加载指示器与防连点容器。
///
/// 保持外层卡片仍为 `StatelessWidget`，最小化对既有卡片文件的改动面。
class AsyncCardTap extends StatefulWidget {
  const AsyncCardTap({
    super.key,
    required this.builder,
  });

  final Widget Function(
    BuildContext context,
    bool opening,
    Future<void> Function(Future<void> Function() action) runGuarded,
  )
  builder;

  @override
  State<AsyncCardTap> createState() => _AsyncCardTapState();
}

class _AsyncCardTapState extends State<AsyncCardTap> {
  bool _opening = false;

  Future<void> _runGuarded(Future<void> Function() action) async {
    if (_opening) return;
    final markTimer = Future<void>.delayed(const Duration(milliseconds: 90));
    var finished = false;
    markTimer.then((_) {
      if (!finished && mounted && !_opening) {
        setState(() => _opening = true);
      }
    });
    try {
      await action();
    } finally {
      finished = true;
      if (mounted && _opening) {
        setState(() => _opening = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _opening, _runGuarded);
  }
}

/// 居中叠加在封面上的轻柔半透明加载气泡（仅在异步解析超过 90ms 时淡入）。
class CoverOpeningBubble extends StatelessWidget {
  const CoverOpeningBubble({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    final colorScheme = Theme.of(context).colorScheme;
    return Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: AnimatedOpacity(
            opacity: visible ? 1.0 : 0.0,
            duration: AppMotion.duration(AppMotion.micro, context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: AppDesignConfig.isExpressive ? 0.88 : 0.8,
                ),
                borderRadius: AppShapes.pillBorderRadius,
              ),
              child: SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
