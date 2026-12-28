### PiliBabel v3.12.0

A major **Material You (M3 Expressive) + Bubble UI** and **global motion** overhaul across the entire app, paired with floating bubble navigation physics, full-app translated-text layout expansion, and startup/account reliability hardening — while keeping PiliBabel's complete Material You color/theme system, existing features, and translation caches intact.

#### Material You (M3 Expressive) & Bubble Visual Refresh
- **Unified design & motion token system**: Centralized expressive corner radii, tonal/frosted bubble surfaces, spacing, elevation, and spring/curve tokens (`design_tokens.dart`, `motion_tokens.dart`) across the app without altering the existing Material You dynamic/custom palette engine.
- **Cohesive bubble components**: Refreshed pill search bars, `BubbleSegmentedControl`, capsule `BubbleTabBar`, rounded bottom sheets & dialogs, and grouped bubble settings cards.
- **Global tactile micro-interactions**: Added consistent spring press/release feedback (`BouncyTap`), smoother route transitions, modal sheet reveals, and animated list/selection changes across buttons, video cards, tabs, and navigation controls.

#### Floating Bubble Bottom Navigation & Parabolic Morph Physics
- **Floating frosted-glass bubble bar (enabled by default)**: Replaces the flat bottom bar in PiliBabel Style with a translucent, rounded floating pill dock.
- **Parabolic "invisible wall" collapse & mirrored expand**: Scrolling down collapses the capsule horizontally from both sides while nudging gently upward toward an apex before accelerating downward off-screen; scrolling up replays the exact mirrored bounce back into full width.
- **Unified single-layer continuous morph**: Removed the jarring two-layer icon cross-fade so destination icons scale 1:1 with the capsule from frame 0 with zero snap or double-image flicker. Text labels tuck upward immediately at the start of collapse and unfurl downward past halfway during expand.
- **Pixel-locked active tab indicator**: Replaced pixel-coordinate `AnimatedPositioned` with a normalized-index `TweenAnimationBuilder` multiplied by live `slotWidth` inside a synchronous `Positioned`. The active highlight stays 100% locked onto the current tab throughout collapse and expand (zero rightward drift or leftward snap), while retaining smooth spring slides when tapping tabs.
- **Brisk tuned cadence**: Eliminated the sluggish initial pause in the large-bubble phase by blending a linear start component into `morphT` (`0.45 * rawMorph + 0.55 * easeInOutQuad`) and tightening phase durations to `360ms / 390ms` (Full) and `190ms / 210ms` (Reduced).

#### Layout Style & Motion Settings + First-Install Adaptive Performance
- **New *Settings → Layout Style & Motion* sub-page**: Switch between **PiliBabel Style** (default) and **PiliPlus Classic Style** (preserving the original layout and transition feel), choose motion level (**Full / Reduced / Off**), toggle **Follow System Reduce-Motion**, **Translucent Blur**, and **Floating Bottom Navigation**, and test the feel directly on an interactive tactile preview card.
- **First-install low-spec auto-adjustment**: Non-blocking hardware probe (with a 2-second timeout) detects low-spec devices and automatically sets motion to **Reduced** (never **Off**). After all onboarding animations finish, a bubble prompt notifies the user (`根据您当前的配置，已将界面动效调整为精简`) with a 3-way sliding selector (**Full / Reduced / Off**) and a shortcut into **Layout Style & Motion** settings.

#### Translated-Text Layout Expansion & Full-App Truncation Fixes
- **Linked Mine quick-action & stats rows**: Connected the **Mine** page quick-action buttons (`离线缓存`, `观看记录`, `我的订阅`, `稍后再看`, `专栏投稿`) and stats row directly to **Full Title Display** (`Pref.videoTitleFull`). Labels expand to 2 lines when enabled for longer translations and stay 1 line when disabled, with `IntrinsicHeight` keeping all quick-action buttons aligned at equal height.
- **Full-app narrow-screen & long-translation audit**: Eliminated clipping and overflow across `BubbleSegmentedControl`, `BubbleTabBar`, `FloatingNavigationBar` (`FittedBox.scaleDown`), UGC/PGC/Audio `ActionItem` rows, live-area grids, offline download cards, embedded dynamics cards, PGC titles, danmaku-merge / AI-translate / player header `SegmentedButton`s, and article/user search filter headers.

#### Startup, Account & Update Reliability Hardening
- **Hive account adapter & lossless cold-start recovery**: Fixed `LoginAccountAdapter` writing a mismatched field count (`writeByte(6)` for 5 serialized fields) to `writeByte(5)`, and added lossless cold-start self-healing (`availableBytes <= 0` truncation guard, rewrite + `compact()`, and safe last-resort reset) so existing users can overwrite-install safely without losing login state or clearing app data.
- **Home search bar stability**: Fixed a `Material` ancestor edge case on the Home top search bar.
- **Strict pre-release update filtering & CI isolation**: Stable installs strictly ignore pre-release update tags, and pre-release CI builds are isolated as Draft Pre-releases so they never disrupt production users.

#### Cross-Platform Adaptation (Android Phone / Tablet & Windows / Linux Desktop)
- **Floating bubble sidebar & split-screen safety**: In PiliBabel Style, tablet `NavigationDrawer` and desktop/tablet `NavigationRail` render inside a unified frosted rounded bubble container with safe-area padding de-duplication, `FittedBox` header scaling, and scrollable vertical overflow protection for short windows and split-screen panes.
- **Reactive top search bar & navigation mode sync**: Made `MainController.useBottomNav` reactive (`RxBool`) and aligned `HomePage`'s top bar directly with `useBottomNav` so phone landscape, narrow split-screen windows, and large portrait tablets never miss or duplicate search/avatar/message controls.
- **Responsive controls, dialogs & desktop pointers**: Locked `BubbleSegmentedControl` active pills via normalized index across live resizes with clickable pointer cursors, capped `LayoutMotionSettingPage` width at `720px` on wide tablets/desktops, removed the artificial video-detail `BubbleTabBar` max-width cap, guarded `showExpressiveDialog` against zero-sigma blur artifacts on Skia/Android, made the low-spec prompt scrollable in tight landscape panes, and tuned `DevicePerfDetector` CPU thresholds separately for desktop vs mobile.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; all existing AI translation caches carry over seamlessly.
- **Android overwrite-install safe**: Monotonic `versionCode` ensures seamless in-place upgrades over previous stable and test builds.
- **Verification**: `flutter analyze --no-pub` reports **0 issues** on all modified files; full `flutter test --no-pub` passes **497/497** (including multi-platform phone/tablet/desktop adaptation tests); all 45 language READMEs audited.
