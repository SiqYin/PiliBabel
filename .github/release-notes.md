### PiliBabel v3.13.13

Fixes **Android phone browse-page landscape rotation** (Home, Dynamics, and Mine) introduced by orientation-lock leaks in `v3.13.12` while preserving native phone auto-fullscreen playback on video and live room pages, restores crystal frosted glass on the solid top headers of **Dynamics** and **Mine** (keeping originally transparent overlays strictly transparent), and restores **English** release notes.

#### What's New
- **Android Phone Browse-Page Landscape Rotation Fix** (`fullscreen.dart`, `pl_player/controller.dart`, `video/view.dart`, `live_room/view.dart`, `main/view.dart`):
  - Adds `force: true` support to `_setPreferredOrientations` / `portraitUpMode` / `fullMode` / `defaultBrowseOrientationMode`, and removes the fragile `DeviceUtils.isTablet` gate from `defaultBrowseOrientationMode()` on Android so cold launches never lock phones to portrait prematurely.
  - Adds `shouldPlPlayerHandleOrientation(...)` in `PlPlayerController._onOrientationChanged` so an active in-app PiP player floating over Home/Dynamics/Mine never hijacks system orientation back to portrait.
  - Updates `PlPlayerController.resetScreenRotation()` to restore `defaultBrowseOrientationMode(force: true)` when no player page is active, while keeping original `portraitUpMode()` when exiting fullscreen inside a video or live room page.
  - Wires idempotent `didPop()`, `didPushNext()`, and `didPopNext()` scope transitions on both `VideoDetailPageV` and `LiveRoomPage` so rotation unlocks immediately upon returning to browse pages rather than waiting for `dispose()`.
  - Adds `MainApp` `force: true` synchronization on post-frame startup, `didPopNext()`, and `resumed` when no player page holds the scope.
- **Frosted Glass Boundary Refinement** (`dynamics/view.dart`, `mine/view.dart`):
  - Restores crystal frosted glass (`GlassSurface(tier: GlassTier.standard)` + `BackdropGroup`) on the solid top header regions of `DynamicsPage` and `MinePage` that clip scrolling feeds.
  - Keeps all originally transparent overlays strictly transparent (`AppBarAni` player HUD bars, `GalleryViewer` indicator, `AudioPage` unboxed controls & backdrop, and `showExpressiveDialog` dark barrier scrim).
- **Release Notes Language**:
  - Restores `.github/release-notes.md` to English (covering `v3.13.13` only).

#### Verification & Compatibility
- **Static analysis**: `dart analyze` across all 8 modified files — `No issues found!`.
- **Tests**: Full test suite **620/620 passed** (including new `shouldPlPlayerHandleOrientation` and idempotent double-exit scope tests).
- **Translation cache preserved**: `promptRevision` remains `11`.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
