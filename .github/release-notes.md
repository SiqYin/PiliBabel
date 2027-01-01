## PiliBabel v3.13.20 (2027-01-01)

Fixes HUD bubble contrast on video black screens and danmaku loading dialogs, introduces the **Unified Translation for Specific Terms** setting, and simplifies IP location countries and regions to concise short names (`promptRevision = 11` and existing translation caches preserved).

### Highlights
- **High-Contrast Video Black-Screen Toast & Quality Downgrade Bubble** (`lib/common/widgets/custom_toast.dart`, `lib/plugin/pl_player/widgets/quality_downgrade_bubble.dart`):
  - Introduced `hudGlassFill()` (dark `#14161A` base lightly tinted with `colorScheme.primary`, alpha `0.86` with blur / `0.94` without blur), subtle white rim border (`0x38FFFFFF`), and crisp white foreground text (`0xF5FFFFFF`).
  - Updated `CustomToast` and `QualityDowngradeBubble` expressive cards (including bright text, dismiss action, primary accent pill button, and countdown bar) so alerts remain clearly legible over pure black video screens, dark scrims, and pure white surfaces in both light and dark modes (WCAG AAA >= 7:1 contrast for primary text).
- **Readable Danmaku-Sending Loading Spinner & Warning Bubble** (`lib/common/widgets/custom_toast.dart`, `lib/common/widgets/loading_widget.dart`):
  - Added `hudSpinnerColor()` (bright primary-accented indicator blended toward white) with explicit `AlwaysStoppedAnimation<Color>` typing and subtle track contrast for `LoadingWidget` (e.g. while sending danmaku) and `NotifyWarning`, plus improved classic-mode surface/foreground fallbacks.
- **Unified Translation for Specific Terms Setting** (`lib/services/ui_translate/unified_terms.dart`, `lib/services/ui_translate/ui_translate_service.dart`, `lib/pages/setting/ui_translate/view.dart`, `lib/utils/storage_key.dart`, `lib/utils/storage_pref.dart`, `lib/services/ui_translate/prewarm_strings.dart`):
  - Added `Pref.uiTranslateUnifiedTerms` (default `true`) right below the auto-translate danmaku switch in the UI Translation settings page; toggling refreshes the UI immediately without clearing cached translations.
  - Decomposes `IP Location: <region>` labels into a single shared prefix key plus a normalized short region so recurring labels stay consistent across the entire comment section instead of drifting between synonyms. Also injects unified-term rules into all 3 UI translation prompt builders.
  - Aligned all language map keys in `unified_terms.dart` directly with `app_language.dart` (`zh-TW`, `yue-Hant`, `wuu-Hans`, `nan-TW`, `ukr-cyrl`, etc.).
- **Short Country & Region Names for IP Locations** (`lib/services/ui_translate/unified_terms.dart`):
  - Added `normalizeIpRegion()` and multilingual short-name mappings (`kIpShortRegions`) so verbose official country names shorten cleanly (`US`, `UK`, `UAE`, etc.), and Hong Kong, Macau, and Taiwan always render without redundant prefixes. Region simplification remains active even when the unified-terms toggle is turned off.

### Verification
- New regression tests: `toast_loading_contrast_test.dart` and `unified_terms_and_ip_location_test.dart` (targeted suite: **33/33 passed**).
- Full test suite: **676/676 passed**; all 45 localized `README*.md` files synced and verified.
- Compatibility: `promptRevision = 11` unchanged (existing translation caches preserved); `flutter: 3.47.2` pin unchanged.
