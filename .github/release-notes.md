### PiliBabel v3.13.4

Resolves UP profile tab translation collisions, wires audited untranslated strings across recent releases into AI translation, adds full Android phone landscape adaptation, and synchronizes top-bar parabolic collapse/expand animations with the bottom floating bubble across all platforms.

#### What's New
- **UP Profile Tab Disambiguation & Reactive Refresh**:
  - Adds pinned short translations for `'主页'`, `'动态'`, and `'投稿'` across 10 languages in `_pinnedTranslations` (e.g., `ja`: `ホーム` / `フィード` / `投稿`, `en`: `Home` / `Feed` / `Uploads`, `ko`: `홈` / `피드` / `업로드`, `zh-Hant`: `主頁` / `動態` / `投稿`), eliminating the duplicate `投稿` collision and `主页` clipping without bumping `promptRevision`.
  - Makes `MemberPage` tabs and `UserInfoCard` subscribe reactively to `UiTranslateService.to.revision`, and wraps `officialVerify`, `prInfo`, reservation sheet copy, and charge/guard templates (`uiTxP`).
- **Full Audit & Wiring of Untranslated UI Strings**:
  - Audits changes since `v3.9.0` and wires remaining raw Chinese literals across 17+ files into `uiTx` / `uiTxP`: danmaku merge descriptions, filter counts, scale/transition subtitles, log toggle SnackBar, SponsorBlock region labels, subtitle spacing/opacity, picture parameters & audio delay, interactive video choices, `ReasonType.desc`, video popup menu, incognito dialog, login privacy disclaimer & SMS/captcha error toasts, dynamic `全文`, `@me` / `reply_me` templates, PGC follow headers, opus error text, and accessibility labels.
- **Full Android Phone Landscape Adaptation (`AppLayoutMetrics`)**:
  - Enables Android phone landscape by default with a one-time `phoneHorizontalMigrated` upgrade migration (respecting subsequent manual toggles).
  - Reuses the tablet unified bubble UI with compact vertical sizing (`36px` top row circles, `52px` floating bottom bar with zero overflow on `844×390` and `720×360`, `76px` feed bottom padding, auto left-fixed UP panel on Dynamics, side-by-side profile/actions header on Mine, and `240dp` minimum right pane clamp on Video).
- **Synchronized Top-Bar Parabolic Collapse / Expand Across All Platforms**:
  - Adds `FloatingBubbleMotion.evaluateTopBar(...)` mirroring the exact bottom-bubble keyframes (`0.24` / `0.34` / `0.56`).
  - Synchronizes the portrait search bar + bell + avatar (and wide-screen top-left 3 circular bubble buttons on Android tablet, phone landscape, Windows, and Linux) with the bottom 3-button bubble through the shared `barOffset` / `showBottomBar` / `showTopBar` signals.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Verification**: Analyzer clean (`0 issues` across 36 modified/new files); test suite passed (**575/575**); all 45 language READMEs updated with `3.13.4`.
