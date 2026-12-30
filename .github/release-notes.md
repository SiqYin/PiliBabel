### PiliBabel v3.13.11

Brings the **bottom bubble's asymmetric parabolic gravity curve** to the home top bar across **all platforms and orientations** (Windows, Linux, Android tablet, Android phone portrait & landscape), upgrades frosted glass to **3rd-gen ultra-transparent crystal glass**, and confirms identical rendered diameters for the logged-in avatar and notification button.

#### What's New
- **Cross-Platform Parabolic Gravity Top Bar Motion (`floating_bubble_motion.dart`, `home/view.dart`)**:
  - Introduces `_gravityEase(t)` (`0.35 * easeInOutSine + 0.65 * t^2.2`) and C¹ continuous `_parabolicTopDy(p, apexDip, liftDistance)` (`apex = 0.24`, gentle anticipation dip then `v^2.4` gravity-accelerated upward throw), giving distinctly different speeds at start vs end.
  - Applied uniformly to both portrait (`evaluateTopBar`) and wide-screen / landscape (`evaluateWideTopBar`: Windows, Linux, Android tablet, Android phone landscape), with `Transform.scale(alignment: Alignment.topCenter)` unified across both paths.
  - Preserves total durations (`280ms` collapse / `300ms` expand; reduced `150ms` / `165ms`) and snug right-edge button attachment.
- **3rd-Gen Crystal-Clear Frosted Glass (`glass_surface.dart`, `floating_navigation_bar.dart`, `custom_toast.dart`, `app_bar_ani.dart`, `bubble_tab_bar.dart`)**:
  - Retains full blur radii (`sigma 12 / 16 / 22`, compact cap `14`) while lowering frosted fill opacity significantly (`subtle` `0.10–0.15`, `standard` `0.13–0.18`, `elevated` `0.16–0.22`; `rich` intensity clears further to `×0.78`, clamped `0.08–0.32`).
  - Removes the milky top veil (`topHighlightColor` `0.07–0.10`, tighter `stops: [0.0, 0.32]`) and sharpens cut-glass luminous rims (`0.62` light / `0.26` dark / `0.30` OLED).
  - Refines translucency across `FloatingNavigationBar` active pill (`0.42 / 0.48`), `CustomToast` (`0.14–0.30`), `AppBarAni` player HUD tint (`0x0A → 0x2C`), and blurred `BubbleTabBar` indicator (`0.78 / 0.84`).
- **Avatar vs Notification Circle Size Audit**:
  - Confirmed pixel-identical diameters (`42×42` portrait, `38×38` tablet/desktop, `36×36` phone landscape) between the borderless logged-in avatar and the notification button (`Border.all` paints inside the box). Locked with a new widget test.
- **Tests**:
  - Tightens glass translucency assertion to `alpha < 0.35`, adds asymmetric parabolic speed-ratio tests for both portrait & wide-screen top bars, adds equal-diameter widget test, and restores mirrored `apexProgress` test.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
