### PiliBabel v3.13.8

Fixes a **critical regression where the search box vanished and typed input became invisible on `SearchPage`**, and **completely overhauls the home top bar collapse/expand animation** for silky-smooth, C¹/C²-continuous motion across portrait and wide-screen layouts.

#### What's New
- **P0 Fix — `SearchPage` Search Box Disappearance (`glass_surface.dart`, `search/view.dart`)**:
  - Root cause: `SearchPage` was the only remaining screen using a raw `AppBar(flexibleSpace: GlassSurface(child: const SizedBox.expand()))` inside `SimpleScaffold(extendBodyBehindAppBar: true)`, whose unbounded `maxHeight` layout caused the entire `AppBar` and its `TextField` to collapse and disappear.
  - Adds an optional `shape` parameter to `GlassAppBar` (forwarded only outside expressive mode) and migrates `SearchPage._buildAppBar` to `GlassAppBar` so the app bar stays bounded by `ConstrainedBox(maxHeight: preferredSize.height + topPadding)`.
  - Explicitly sets `style` (`onSurface`, `fontSize: 15`), `hintStyle` (`outline`), and `contentPadding: EdgeInsets.zero` on the search `TextField` for crisp vertical centering and legibility over frosted glass.
- **Complete Home Top Bar Animation Overhaul (`floating_bubble_motion.dart`, `home/view.dart`)**:
  - Dedicated smoother top-bar durations (`540ms` collapse / `580ms` expand; reduced `260ms` / `280ms`), leaving bottom-bubble durations unchanged.
  - Rewrites `evaluateTopBar(...)` as an overlapping C¹/C²-continuous 3-stage curve: placeholder fade (`0.00 → 0.18`), search pill shrink (`0.00 → 0.34`, `easeInOutCubicEmphasized`), center merge (`0.16 → 0.54`, `easeInOutCubic`), magnetic scale-down `collapseT` (`0.48 → 1.00`, zero-derivative start eliminating avatar double-jerk), gentle anticipation (`+2.5px`) transitioning smoothly into `-38px` lift, and smooth fade tail (`0.64 → 1.00`).
  - Upgrades `layoutTopBarButtons(..., collapseT)` to shrink the search pill **symmetrically inward** around its center with `mergedGap = 8.0` matching `spreadGap` (zero direction reversal, magnetically tightening to `5.0` during collapse).
  - Adds `FloatingBubbleMotion.evaluateWideTopBar(...)` so wide-screen / landscape circular buttons glide smoothly right from `p = 0.0` with no frozen dead zone.
  - Eliminates per-frame jank: pre-builds `RepaintBoundary`-wrapped static subtrees outside `AnimatedBuilder`, keeps `_buildMorphingSearchPill` on a 100% invariant `ClipRRect` + `Stack` widget tree (no conditional text unmount), and replaces conditional top-bar unmounting with `Visibility(maintainState: true, maintainAnimation: true)`.
- **Tests**:
  - Updates `topbar_morph_and_glass_test.dart` with 100-step frame-continuity anti-snap assertions and a `SearchPage` `GlassAppBar` + `SimpleScaffold` + `TextField` regression widget test.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
