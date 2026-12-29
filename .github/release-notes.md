### PiliBabel v3.13.3

Refines wide-screen top-left button alignment and bell centering, accelerates tablet and desktop cold-start home feeds, eliminates multi-animation toggle stutter across the app, and brings fast-lane translation speedup to subtitles and danmaku.

#### What's New
- **Wide-Screen Top-Left Button Alignment & Bell Centering (`home/view.dart`)**:
  - Adds responsive left/right padding (`28/24` at `width >= 900`, `20/16` otherwise) and `10px` spacing between the three top-left circular bubble buttons on Android tablets, Windows, and Linux.
  - Fixes the off-center notification bell badge by introducing `msgBadge(..., compact: true)` (`EdgeInsets.zero`, tight `36×36` bounds, `20px` icon, adjusted badge alignment) and unifying search/close/logged-out avatar buttons to `36×36`.
- **Tablet & Desktop Cold-Start Home Feed Speedup**:
  - Tracks and reuses in-flight prefetch requests across `FeedColdStart` and `FeedNextPage` (`takeOrAwait`) to prevent duplicate requests.
  - Fetches pages `0+1` in parallel with `aid` deduplication for wide-screen `RcmdMode.app` (and `ps: 30` for wide `RcmdMode.web`), with dynamic cover prefetch (`10..28`).
  - Defers Windows `WebViewEnvironment.getAvailableVersion()` / `create(...)` until after the first frame via lazy memoized initialization.
- **Smooth Dynamic Color ↔ Auto Rotation Toggle & App-Wide Multi-Animation Governance**:
  - Introduces `AppTransitionScheduler` to coalesce/debounce `Get.updateMyAppTheme()`, `Get.changeThemeMode()`, and `Get.forceAppUpdate()` (with `flushAll()` on `dispose()`).
  - Applies Frame-0 optimistic flipping in `SetSwitchItem`, memoizes `ColorSelectPage` `ColorScheme` previews and swatches with double-tap protection and `RepaintBoundary` isolation, scopes UI-translate settings rebuilds to `StatefulBuilder`, and skips unused mobile `Matrix4` allocations in `PressableScale`.
- **Subtitle & Danmaku 5-Point Translation Speedup**:
  - Routes active playback subtitles and danmaku pretranslation through `fastLane: true` (`Index-Translate-2B` in `auto` mode instead of slow `9B`/`35B`).
  - Adds `initialChunkSize: 8` playhead micro-chunking (splits only the anchor cue block while keeping `chunkSize: 20` elsewhere, with full backward compatibility for legacy checkpoints without `chunkRanges`).
  - Replaces all-or-nothing batch JSON parsing with `parseBuiltinBatchJson` partial rescue so only blank/invalid lines are retried.
  - Routes the active playback micro-chunk to `AiStreamPool.interactive` (12-socket pool, `12s` timeout) and tightens danmaku pretranslation to `fastLane: true` + `12s` timeout.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Verification**: Full Flutter test suite passed (`568/568`); all 45 language READMEs updated with `3.13.3`.
