import 'package:material_ui/material_ui.dart';

/// 主框架底层背景层（3.13.25 补丁）。
///
/// 原先主框架根节点直接用默认 `Material`（不指定 color/type）充当背景：Material 会走
/// `PhysicalModel` 图层绘制与缓存，与上层共享毛玻璃 `BackdropGroup`／`BackdropFilter.grouped`
/// 及外层 `Opacity`／`FadeTransition` saveLayer 合成时，若底层缓冲或图层缓存出现异常像素，
/// 只要 `Material.color` 未变就不会重绘，错误底色（如整块深绿）会一直保留到下次切色。
///
/// 这里改为：
/// 1. 用纯 [ColoredBox]（普通不透明绘制，不走 PhysicalModel 背景路径）画底层实色；
/// 2. 外层套独立 [RepaintBoundary]，其 `key` 同时随背景色与轮换代次 [generation] 改变，
///    每次切色／轮换都强制创建并光栅化全新图层，绝不复用上一轮的背景缓存层；
/// 3. 内层用 `MaterialType.transparency` 的透明 `Material` 保留 Ink 祖先（`InkWell` 等正常），
///    自身不再绘制任何背景或 `PhysicalModel` 背景层。
class MainFrameBackground extends StatelessWidget {
  const MainFrameBackground({
    super.key,
    required this.backgroundColor,
    this.generation = 0,
    this.child,
  });

  final Color backgroundColor;
  final int generation;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    // Keyed RepaintBoundary only wraps the background ColoredBox (NOT child),
    // so Light/Dark/System toggles and color rotations still force a brand-new
    // rasterized background layer without unmounting MainLayout/PageView or
    // resetting the active tab (e.g. Mine -> Home).
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            key: ValueKey<(int, int)>(
              (backgroundColor.toARGB32(), generation),
            ),
            child: ColoredBox(color: backgroundColor),
          ),
        ),
        Material(
          type: MaterialType.transparency,
          child: child,
        ),
      ],
    );
  }
}
