### PiliBabel v3.12.4

UI polish, silky bidirectional style switching, instant home-refresh bubble transitions, redesigned network quality prompt, and zero-whitelist dual-layer Android Dynamic Island / Live Updates support.

#### UI & Motion Improvements
- **Removed legacy bottom bar remnant** in *Settings → Theme & Color* (`color_select.dart`).
- **Silky `PiliBabel ⇄ PiliPlus` style switching**: `BubbleSegmentedControl` gains `alwaysAnimate` so the pill slides cleanly even when entering classic mode; `LayoutMotionSettingPage` morphs card corners/borders via `AnimatedContainer` and defers the heavy full-app theme rebuild by `300ms` (flushing automatically on page exit).
- **Clearer Layout & Motion icon**: replaced `Icons.auto_awesome_motion_outlined` with `Icons.dashboard_customize_outlined` in Settings and Settings Search (and `Icons.animation_rounded` on the motion-level section header).
- **Zero-latency home pull-to-refresh bubble transition**: old cards and the "last seen here" divider glide downward smoothly (`EntranceStyle.shiftDown`), while newly fetched top cards pop in like fast bubbles (`EntranceStyle.bubblePop`, mounted on frame 0 with no timer so cover loading starts immediately).
- **Redesigned poor-network quality-downgrade prompt**: replaced the legacy strip with a unified Material You floating bubble (`QualityDowngradeBubble`) featuring 24px corners, optional blur, spring enter/exit, pill CTAs with `PressableScale`, a 10s bottom countdown bar, live translation updates, and classic fallback.

#### Zero-Whitelist Dual-Layer Android Live Updates
- **Layer A — Enhanced `MediaSession`**: populates `album` / `displayTitle` / `displaySubtitle`, uses cached translated titles (`txCachedOnly`), converts Bilibili CDN `.webp` cover suffixes to `.jpg` on Android/Windows for OEM capsule decoders, and syncs playback speed (`onSpeedChange`) from both video player and Listen-to-Video mode.
- **Layer B — Native Android 16+ `Notification.ProgressStyle`**: adds `POST_PROMOTED_NOTIFICATIONS`, `LiveUpdateHelper.kt`, and throttled `LiveUpdateService` (`500ms`) for offline/local downloads and background AI subtitle translation, with automatic fallback to standard progress notifications on Android 7–15 and a new Android toggle (*Dynamic Island & Live Updates*) in *Settings → Layout & Motion*.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Docs**: All 45 language READMEs updated with `3.12.4`.
