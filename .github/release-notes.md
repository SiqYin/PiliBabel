### PiliBabel v3.12.0-beta.5 (Draft Beta Pre-release)

**Refines the parabolic floating bubble navigation animation with shrunken icon-only badges inside the collapsed mini-capsule and a brisker ~23% faster cadence (Draft Pre-release, invisible to stable users; cache preserved).**

- **Mini-capsule icon strip (no text) (`lib/common/design/floating_bubble_motion.dart`, `floating_navigation_bar.dart`)**:
  - When shrinking into the mini-capsule (and throughout its invisible-wall bounce, gravity drop, and mirrored expand), shrunken icon-only badges of all active bottom-nav destinations smoothly cross-fade in (`p ∈ [0.16, 0.40]`) inside the capsule — zero text labels, zero empty blank-bubble gap.
  - The currently selected tab icon sits inside a subtle circular tonal highlight, and every icon uses `FittedBox(fit: BoxFit.contain)` so explicit-size icons and Dynamics badges scale crisply inside the `34px`-tall capsule without clipping.
  - Mini-capsule width adapts cleanly to destination count (`61px` for 2 tabs, `86px` for 3 tabs, `111px` for 4 tabs).
  - Softens the glass-sheen glow overlay slightly so the mini-icons stay crisp and legible.
- **Brisker animation cadence**:
  - **Full motion**: collapse `520ms → 400ms`, expand `580ms → 440ms`.
  - **Reduced motion**: collapse `260ms → 210ms`, expand `300ms → 240ms`.
- **Includes all updates from `v3.12.0-beta.4` / `beta.3` / `beta.2` / `v3.11.5`**: parabolic invisible-wall bounce choreography, `Pref.videoTitleFull` 2/1-line linkage, `LoginAccountAdapter` `writeByte(5)` fix + lossless `account.hive` self-healing, home search bar fix, and CI Draft Pre-release isolation.
- **Cache preserved**: `promptRevision` remains `11`; existing translation caches are untouched.
- **Verification**: `flutter analyze --no-pub` reports **0 issues** on all modified/added files; full `flutter test --no-pub` passes **491/491** (updated `floating_bubble_motion_test.dart` asserts mini-icon presence, zero label text, and updated durations).
