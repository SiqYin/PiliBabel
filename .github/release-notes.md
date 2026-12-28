### PiliBabel v3.12.0-beta.1 (Beta Pre-release)

**Comprehensive Material You (M3 Expressive) + Bubble UI and global transition/micro-interaction motion overhaul — while preserving PiliBabel's existing Material You color/theme system (dynamic color, seed palettes, dark mode, pure-black OLED) and all existing app features/content (cache preserved).**

- **Layout Style & Motion settings (`Settings → Layout Style & Motion`)**:
  - Switch anytime between **PiliBabel Style** (default) and **PiliPlus Classic Style** (cleanly reverts to the pre-refactor visual layout and motion).
  - Three motion levels: **Full** (default), **Reduced**, and **Off**, plus toggles for **follow system reduce-motion**, **translucent backdrop blur**, and **floating bubble bottom nav** (**enabled by default**), complete with a live tactile preview card.
- **First-install low-spec auto-adaptation**:
  - Detects low-RAM, low-core, or older Android hardware on first launch and automatically sets motion to **Reduced** (never Off).
  - After all first-launch onboarding animations finish, presents a bubble dialog explaining the adjustment with an interactive sliding selector (**Full** / **Reduced** / **Off**) and a direct button to open `Layout Style & Motion`.
- **Navigation, tabs & cards**:
  - Single sliding spring pill indicator on the floating bubble bottom bar (with optional frosted blur) and `BubbleTabBar` across Home, Dynamics, Search Results, Favorites, History, Watch Later, Follow, Video Detail, and Member Profile.
  - Smooth `PageView` and fade+scale main-tab transitions, pill Hero transition from the Home search bar to Search, and `ExpressivePageTransitionsBuilder` route transitions (preserving Android predictive back).
  - `PressableScale` & `AsyncCardTap` with opening indicator on video/live/dynamics cards, subtle staggered entrance on Home recommendations, and seamless auto-play cover crossfade on Video Detail.
- **Dialogs, sheets, player & settings polish**:
  - Expressive spring+blur dialogs and 28px rounded bottom sheets (`showExpressiveDialog` / `showExpressiveBottomSheet`).
  - Spring fade+slide player `AppBarAni`, expressive HUD indicator transitions, and tactile `ComBtn`, `ActionItem`, and `ActionRowLineItem` micro-interactions.
  - Audio player tonal play/pause bubble, expressive sheets/dialogs, and cover crossfade; live room like button feedback and SuperChat bubble corner polish.
  - M3 Expressive grouped bubble cards (`BubbleCardItem` / `BubbleSurfaceCard`) in Settings and Mine, with animated dual-pane detail transitions.
- **Cache preserved**: `promptRevision` remains `11`; existing translation caches are untouched.
- **Verification**: `flutter analyze --no-pub` reports **0 issues** across all modified and added files; full `flutter test --no-pub` passes **473/473** (+28 new tests across 6 new `test/common/design/` test suites).
