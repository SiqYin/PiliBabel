### PiliBabel v3.12.0-beta.6 (Draft Beta Pre-release)

**Unified single-layer floating bubble morph — destination labels tuck upward immediately into their icons on collapse and unfurl downward past halfway expand, while icons scale 1:1 synchronously with the bubble from the very first frame (Draft Pre-release, invisible to stable users; cache preserved).**

- **Unified single-layer morph (`lib/common/design/floating_bubble_motion.dart`, `floating_navigation_bar.dart`)**:
  - **Eliminates Beta 5's abrupt two-layer icon swap**: removes the separate shrunken mini-icon overlay completely; one single destination row stays inside the shrinking capsule from start to finish (zero double icons, zero sudden size pop).
  - **1:1 synchronous continuous icon scaling from frame 0**: `iconScale` is now bound directly to the capsule's own `morphT` (`1.0 → 0.62 → 0.56`), using continuous `Align(widthFactor/heightFactor)` + `Transform.scale` so icons always hug the bubble size tightly at every single pixel; inner indicator padding smoothly interpolates `4px → 3px`.
  - **Immediate label tuck-up & mirrored downward unfurl**:
    - On **collapse**: labels immediately tuck upward into their icons (`p ∈ [0.0, 0.26]`, finishing as soon as the bubble has shrunk slightly), freeing the icons to glide to vertical center and shrink cleanly with the capsule.
    - On **expand**: exact mirrored inverse — the capsule rebounds and widens outward past halfway (`p ≈ 0.26`) before the labels unfurl smoothly downward directly from beneath each icon.
  - **Preserves parabolic gravity-bounce & brisker speed**: keeps the invisible-wall apex (`dy = -16px`), gravity-accelerated drop, subtle glow sheen, and `400ms / 440ms` (`210ms / 240ms` reduced) cadence.
- **Includes all updates from `v3.12.0-beta.5`–`beta.2` & `v3.11.5`**: `Pref.videoTitleFull` 2/1-line linkage, `LoginAccountAdapter` `writeByte(5)` fix + lossless `account.hive` self-healing, home search bar fix, and CI Draft Pre-release isolation.
- **Cache preserved**: `promptRevision` remains `11`; existing translation caches are untouched.
- **Verification**: `flutter analyze --no-pub` reports **0 issues** across all modified files; full `flutter test --no-pub` passes **491/491** (updated `floating_bubble_motion_test.dart` verifies monotonic 1:1 icon scaling from `p = 0.0`, single-layer icon count, zero text in mini-capsule phase, and exact mirror symmetry).
