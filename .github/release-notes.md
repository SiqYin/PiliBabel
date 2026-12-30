### PiliBabel v3.13.6

Completes the full-app **Frosted Glass Batch 3–5** rollout across overlays, secondary & settings pages, and media immersion (video/live HUD, audio player, and gallery viewer) on Android, Windows, and Linux—with zero GPU blur cost during active video playback.

#### What's New
- **Frosted Glass Batch 3 — Overlays, Sheets, Dialogs, Menus, Toasts & Segmented Controls**:
  - Adds `GlassAppBar` (`PreferredSizeWidget`) for seamless edge-to-edge scrolling beneath translucent top bars.
  - Scales `showExpressiveDialog` barrier blur with the 3-tier intensity setting (`4.5` / `6.5` / `9.0`), upgrades `showExpressiveBottomSheet` to `BackdropGroup` + `GlassSurface(tier: elevated)`, migrates `CustomToast`, `LoadingWidget`, and `NotifyWarning` to elevated glass surfaces, and adds `GlassSurface(tier: subtle)` to `BubbleSegmentedControl`.
  - Aligns `showStaticPositionMenu`, `dialogTheme`, and `bottomSheetTheme` with unified OLED-aware tint and hairline highlight borders.
- **Frosted Glass Batch 4 — Secondary & Settings Pages**:
  - Applies `BackdropGroup`, `extendBodyBehindAppBar`, `GlassAppBar`, and calibrated top scroll insets across Settings, all 7 sub-setting pages (`common_setting.dart`), Layout & Motion, Color Selection, Font Settings, AI Translation Settings, About, and Favorites (`BubbleTabBar` cleanly inset beneath the bar).
  - Leaves `History` and `Watch Later` on `MultiSelectAppBarWidget` to preserve multi-select state handling.
- **Frosted Glass Batch 5 — Media Immersion**:
  - Upgrades video/live player HUD (`AppBarAni`) to cinema frosted glass (`sigma` `7.2` / `10.0` / `12.0`, capped at `12.0`) inside a shared `BackdropGroup`—skipping `BackdropFilter` entirely whenever `controller.value <= 0.01` for zero blur overhead during playback.
  - Replaces the ad-hoc `sigma: 16` blur on `QualityDowngradeBubble` with unified `GlassSurface(tier: elevated)`.
  - Upgrades `AudioPage` with an ambient blurred album-cover backdrop (gradient fallback when blur is disabled), `GlassAppBar`, frosted control deck, and expressive playlist sheet.
  - Upgrades `GalleryViewer`'s page indicator to a centered frosted-glass capsule pill.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
