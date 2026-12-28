### PiliBabel v3.12.0-beta.7 (Draft Beta Pre-release)

**Locks the floating bubble active indicator 100% to the current tab throughout collapse and expand (zero rightward drift or leftward snap) and speeds up the large-bubble morph phase (Draft Pre-release, invisible to stable users; cache preserved).**

- **Root-cause fix for tab indicator drift/wobble (`lib/common/widgets/floating_navigation_bar.dart`)**:
  - Previously, `AnimatedPositioned` animated **pixel coordinates** (`left` / `width`) with a 360ms overshooting spring, causing it to lag behind live `slotWidth` during capsule shrinking/expanding (appearing to slide rightward onto the next tab on collapse and briefly snapping leftward to Home on expand).
  - Replaced with `TweenAnimationBuilder<double>` animating **only the normalized tab index** (`visualIndex.toDouble()`), multiplied by live `slotWidth` inside a synchronous `Positioned`: zero drift or wobble during collapse & expand, while tab taps keep the exact smooth spring slide.
- **Brisker big-bubble phase (`lib/common/design/floating_bubble_motion.dart`)**:
  - Blended a linear start component (`0.45 * rawMorph + 0.55 * easeInOutQuad`) into `morphT` to eliminate the sluggish `t³` stall near `p = 0`, making departure from and arrival into the full-size bubble much snappier while keeping the mini-capsule parabolic bounce smooth and dreamy.
  - Tuned phase thresholds & durations: `labelCollapseEndProgress: 0.24`, `apexProgress: 0.34`, `morphEndProgress: 0.56`; `360ms / 390ms` (full) and `190ms / 210ms` (reduced).
  - Switched `labelReveal` curve to `Curves.easeOutQuad` for crisp tuck-up & downward bloom.
- **Includes all updates from `v3.12.0-beta.6`–`beta.2` & `v3.11.5`**: unified single-layer morph with 1:1 continuous icon scaling, `Pref.videoTitleFull` 2/1-line linkage, `LoginAccountAdapter` `writeByte(5)` fix + lossless `account.hive` self-healing, home search bar fix, and CI Draft Pre-release isolation.
- **Cache preserved**: `promptRevision` remains `11`; existing translation caches are untouched.
- **Verification**: `flutter analyze --no-pub` reports **0 issues** on all modified files; full `flutter test --no-pub` passes **492/492** (new frame-by-frame indicator lock regression test in `floating_bubble_motion_test.dart`, updated `navigation_motion_test.dart`).
