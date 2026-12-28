### PiliBabel v3.12.0-beta.4 (Draft Beta Pre-release)

**Parabolic gravity-bounce floating bubble navigation choreography — collapses inward and upward into an invisible-wall apex before accelerating downward as a mini-capsule, and expands in exact mirrored rebound (Draft Pre-release, invisible to stable users; cache preserved).**

- **Parabolic collapse & mirrored expand physics (`lib/common/design/floating_bubble_motion.dart`, `floating_navigation_bar.dart`, `main/view.dart`)**:
  - **Collapse (scrolling up)**: instead of sliding straight down, the floating pill contracts smoothly from both sides toward the center while floating slightly upward to an invisible-wall apex (`dy = -16px`, `8px` in reduced mode), pauses softly as it finishes shrinking into a minimal glowing capsule (`66 × 34px`), then accelerates downward under simulated gravity and fades out cleanly.
  - **Expand (scrolling down)**: plays the exact mirrored inverse (`1.0 → 0.0`) — rises swiftly from below, taps the invisible wall, and blooms smoothly outward from center to full width with zero distortion (true animated `width`/`height` and dynamic stadium endcaps, inner destinations held at full layout size inside `OverflowBox`).
  - **Dreamy glass sheen**: subtle translucent primary glow peaks near the apex and mini-capsule drop phase without impacting resting readability.
  - **Scroll-sync & instant modes**: `FloatingBubbleHideAnimator` drives direction-aware full trajectories for both `BarHideType.sync` and `BarHideType.instant`, respects `AppMotionLevel` (`full` 520/580ms, `reduced` 260/300ms, `off` instant), and falls back completely to the classic slide/translate bar in **PiliPlus Classic Style**.
- **Test hygiene**: relaxes the version assertion in `startup_smoke_test.dart` (`contains('PiliBabel v')`) so future version bumps stay green.
- **Includes all updates from `v3.12.0-beta.3` / `beta.2` / `v3.11.5`**: `Pref.videoTitleFull` 2/1-line linkage across Mine quick actions, segmented controls, action bars, live grids, download cards, dynamics embeds, and settings; `LoginAccountAdapter` `writeByte(5)` fix + lossless `account.hive` self-healing; home search bar fix; CI Draft Pre-release isolation.
- **Cache preserved**: `promptRevision` remains `11`; existing translation caches are untouched.
- **Verification**: `flutter analyze --no-pub` reports **0 issues** on all modified/added files; full `flutter test --no-pub` passes **491/491** (including 6 new physics/widget tests in `floating_bubble_motion_test.dart`).
