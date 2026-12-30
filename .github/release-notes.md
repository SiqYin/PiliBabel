### PiliBabel v3.13.9

Unifies the home top bar collapse/expand into **one single smooth, simultaneous motion** (using the full `540/580ms` window so the search pill shrinks softly while notification and avatar stay snugly attached to its right edge and glide diagonally up-left together), and fixes the **invisible empty-input cursor bug on `SearchPage`** after Hero navigation from Home.

#### What's New
- **Unified Simultaneous Home Top Bar Motion (`floating_bubble_motion.dart`, `home/view.dart`)**:
  - Preserves total durations (`540ms` collapse / `580ms` expand; reduced `260ms` / `280ms`), merging the previous sequential "shrink first, then lift" phases into **one continuous synchronized motion** with silky `Curves.easeInOutSine` easing (replacing the snappy `easeInOutCubicEmphasized`).
  - Placeholder fades softly over `0.00 → 0.30`; `searchShrinkT` and `mergeT` stay locked together over `0.00 → 0.85`; `clusterScale` (`1.0 → 0.56`) and upward lift `dy` (`0 → -34px`, reduced `-20px`) begin immediately from frame 0 with `Transform.scale(alignment: Alignment.topCenter)` tracking `slotHeight`.
  - Rewrites `layoutTopBarButtons(...)` so notification and avatar remain **snugly attached to the search pill's right edge** (`8.0 → 6.0` px) on every frame while the unified group centers smoothly — producing a fluid diagonal up-left collapse (exact synchronized reverse on expand; RTL & logged-out 2-button symmetric centering preserved).
  - Tunes wide-screen `evaluateWideTopBar(...)` fade window to `0.40 → 1.00` for consistent visual rhythm.
- **`SearchPage` Empty-Input Invisible Cursor Fix (`search/view.dart`)**:
  - Root cause: `TextField(autofocus: true)` sat directly inside a `Hero` without a `flightShuttleBuilder`. During transition, Flutter mounted a shuttle copy sharing the same `FocusNode`/`TextEditingController`, then disposed the shuttle on landing — killing the IME connection and cursor blink timer until a character was typed.
  - Adds a lightweight static `Hero.flightShuttleBuilder` (pure non-interactive glass pill, never cloning `TextField`).
  - Defers focus until `ModalRoute.of(context)?.animation` completes (via `addPostFrameCallback`), validating `controller.selection` before calling `requestFocus()`, and sets explicit `showCursor: true`, `cursorColor`, `cursorWidth: 2.0`, `cursorRadius`, `textAlignVertical: TextAlignVertical.center`, plus an `onTap` selection guard.
- **Tests**:
  - Updates `topbar_morph_and_glass_test.dart` (100-step diagonal attachment & smoothness assertions + `Hero → SearchPage` empty-cursor regression test) and `phone_landscape_and_translation_test.dart`.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
