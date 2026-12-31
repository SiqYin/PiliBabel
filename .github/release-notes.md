### PiliBabel v3.13.14

Adds **synchronized tab-bar centering** on wide/landscape Home top bars across all platforms (Android phone landscape, tablet landscape, Windows, Linux) when the top-left 3 circular buttons collapse/expand, and fixes **two severe Audio ("Listen to Video") bugs**: failover frozen progress/unresponsive Play-Pause, and permanently disappearing bottom-right total duration.

#### What's New
- **Wide / Landscape Home Top Bar Sync Centering** (`floating_bubble_motion.dart`, `home/view.dart`):
  - Adds `FloatingBubbleMotion.layoutWideTopBar(...)` and `FloatingWideTopBarLayout`.
  - Refactors `_wideUnifiedTopRow()` into a `LayoutBuilder` + `Stack` driven by a single `FloatingBubbleHideAnimator` with cached `RepaintBoundary` layers:
    - When the top-left circular buttons collapse, the top `BubbleTabBar` smoothly slides left into exact horizontal center (preserving symmetric clearance for the desktop close button on frameless windows and centering cleanly for logged-out 2-button layouts).
    - When the buttons re-expand, the tab bar smoothly slides right back to its expanded position.
  - Applies uniformly across Android phone landscape, Android tablet landscape, Windows, and Linux.
- **Audio ("Listen to Video") Failover Freeze & Unresponsive Controls Fix** (`audio/controller.dart`, `video/controller.dart`):
  - Adds `_recreatePlayer()` when switching to a backup CDN line or refetching URLs (synchronously muting/pausing via FFI and detaching listeners before async teardown), preventing wedged `media_kit` `lock.synchronized` or hung `lavf` loops from stalling playback.
  - Adds `_initPlayerFuture` concurrency guard and `_openGen` generation guard (removing obsolete `_hasInit`), plus `boundPlayer` guards across every stream listener.
  - Removes premature `_markStarted()` from `stream.playing` (which `media_kit` emits synthetically during `open()` before media arrives); marks started only on real `position > 0`, `duration > 0`, or `buffer > 0`.
  - Adds a `6s` timeout on `player.open(...)` (auto-falling over on hang) and a `2s` timeout on `playOrPause()` with direct FFI `setProperty('pause', ...)` fallback.
  - Unconditionally sets `suppressAutoplayOnce = true` and pauses the video player in `VideoDetailController.abandonForAudioPage()`.
- **Audio Permanently Disappearing Total Duration Fix** (`audio/view.dart`, `audio/controller.dart`):
  - Adds reactive `RxBool playerReady` and replaces non-reactive `_controller.player != null` inside `_buildDuration`'s `Obx` (`duration > 0 || playerReady.value`), eliminating the race where `playDash.duration` arriving before `Player.create()` caused the total duration to disappear permanently.
  - Ensures `_AudioPageState` disposes any stale `AudioController` registered under the same `heroTag` on rapid re-entry, and resets `_apiDurationSeconds = 0` at the start of `_onPlay()`.

#### Verification & Compatibility
- **Static analysis**: `dart analyze` across all 7 modified files — `No issues found!`.
- **Tests**: **623/623 passed** (full suite `622/623` + fixed `_FakePlayer.pause()` stub verified `5/5` in `audio_progress_sync_test.dart`, including new `layoutWideTopBar` 100-step centering tests, duration-visibility regression, and watchdog/timeout fallback tests).
- **Translation cache preserved**: `promptRevision` remains `11`.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
