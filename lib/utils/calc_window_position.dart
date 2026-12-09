import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:collection/collection.dart';
import 'package:flutter/rendering.dart' show Offset, Rect, Size;
import 'package:screen_retriever/screen_retriever.dart';

/// 恢复尺寸任一边达到整屏的这个比例，即视为全屏遗留，改用 maximize。
const _kMaximizeThreshold = 0.99;

/// 光标所在的显示器，取不到时回退主显示器。
Future<Display?> _currentDisplay() async {
  final allDisplays = await screenRetriever.getAllDisplays();
  final cursorScreenPoint = await screenRetriever.getCursorScreenPoint();
  return allDisplays.firstWhereOrNull(
        (display) => (display.visiblePosition! & display.size).contains(
          cursorScreenPoint,
        ),
      ) ??
      await screenRetriever.getPrimaryDisplay();
}

/// 启动时恢复窗口的位置与尺寸，并判断是否需要改成最大化。
///
/// phosh 等 Wayland 手机/平板的面板占用 layer-shell 独占区，GDK 的
/// workArea 不包含面板高度；历史遗留的全屏状态/全屏尺寸恢复后会压在
/// 状态栏下面。尺寸接近整屏时改由合成器 maximize，按面板排除区排版。
Future<({Rect bounds, bool shouldMaximize})> calcWindowBounds(
  Size windowSize,
) async {
  final display = await _currentDisplay();
  final offset = await calcWindowPosition(windowSize, display);
  return (
    bounds: offset & windowSize,
    shouldMaximize: shouldMaximizeWindow(display?.size, windowSize),
  );
}

/// 保存的尺寸是否是全屏遗留。
///
/// 双边都接近整屏 = 同方向的整屏尺寸；任一边超过屏幕只可能是横竖屏切换
/// 后留下的旧尺寸。不能写成「单边 ≥ 99%」：左右半屏分屏（宽 50%、
/// 高≈100%）会被误判成整屏。
bool shouldMaximizeWindow(Size? displaySize, Size windowSize) {
  if (displaySize == null) return false;
  if (displaySize.width <= 0 || displaySize.height <= 0) return false;
  if (windowSize.width <= 0 || windowSize.height <= 0) return false;
  return (windowSize.width >= displaySize.width * _kMaximizeThreshold &&
          windowSize.height >= displaySize.height * _kMaximizeThreshold) ||
      windowSize.width > displaySize.width ||
      windowSize.height > displaySize.height;
}

Future<Offset> calcWindowPosition(Size windowSize, [Display? display]) async {
  final currentDisplay = display ?? await _currentDisplay();
  if (currentDisplay == null) return .zero;

  final double visibleWidth;
  final double visibleHeight;
  if (currentDisplay.visibleSize case final size?) {
    visibleWidth = size.width;
    visibleHeight = size.height;
  } else {
    visibleWidth = currentDisplay.size.width;
    visibleHeight = currentDisplay.size.height;
  }

  final double visibleStartX;
  final double visibleStartY;
  if (currentDisplay.visiblePosition case final offset?) {
    visibleStartX = offset.dx;
    visibleStartY = offset.dy;
  } else {
    visibleStartX = visibleStartY = 0;
  }

  final windowPosition = Pref.windowPosition;
  if (windowPosition != null) {
    try {
      final dx = windowPosition[0];
      final dy = windowPosition[1];
      if (dx >= visibleStartX &&
          dy >= visibleStartY &&
          dx < (visibleWidth - 30) &&
          dy < (visibleHeight - 30)) {
        return Offset(dx, dy);
      }
    } catch (_) {}
  }

  return Offset(
    visibleStartX + (visibleWidth / 2) - (windowSize.width / 2),
    visibleStartY + ((visibleHeight / 2) - (windowSize.height / 2)),
  );
}
