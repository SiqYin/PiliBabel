## PiliBabel v3.13.30

Upgrades the official Bilibili cache import button into an automatic read-and-compare flow with exact status feedback and brings smooth expand/collapse animations plus frosted-glass card backdrops to dialogs across the entire app.

### What's Changed

- **Automatic Official Cache Read & Compare Flow (`official_cache_models.dart`, `official_cache_bridge.dart`, `official_cache_migration_service.dart`, `official_cache_migration_dialog.dart`, `download/view.dart`)**:
  - Tapping the top-right import button on the cache page now immediately opens a "Reading" frosted-glass progress dialog, automatically detects official Bilibili caches, and compares them item-by-item against PiliBabel (ignoring PiliBabel-only items).
  - **Tab-scoped detection**: Checks only video caches in the Cached Videos tab and only audio caches in the Cached Audio tab, with a clear banner reminding users to switch tabs to migrate the other media type.
  - **Exact outcome handling**:
    - Official client not found → displays the exact not-installed notice dialog.
    - All official video/audio caches already exist in PiliBabel → displays the all-saved confirmation dialog.
    - Missing official items found → opens the checkable preview list with **all items checked by default**, a **top-left Select All checkbox** (tristate), **bottom-left Cancel**, and **bottom-right Confirm**.
  - **Manual selector only on read failure**: The 3-method manual access picker (Shizuku / SAF / public folder) is now shown exclusively when automatic reading fails, then re-runs the same comparison logic.
- **Global Dialog Expand/Collapse Animations & Frosted-Glass Cards (`lib/common/design/app_modal.dart`, 75 migrated files / 162 call sites, `update.dart`, `cache_export.dart`, `item.dart`)**:
  - Replaced `showExpressiveDialog` with a custom `_ExpressiveDialogRoute` featuring independent smooth **expand** (`300ms`, scale `0.84 → 1.0` with gentle spring lift and blur ramp-in) and **collapse** (`220ms`, scale `1.0 → 0.84` with smooth fade and blur dissolve when dismissing via Cancel/Confirm/barrier).
  - Added `GlassDialogBackdrop` (`RenderProxyBox` + `ClipRRectLayer` + `BackdropFilterLayer`) to give dialog card bodies true translucent frosted glass synced live to `AppDesignConfig.glassIntensity` while keeping the outer barrier scrim pure transparent.
  - Migrated **162 `showDialog` calls across 75 files** to `showExpressiveDialog`, and updated `SmartDialog` popups (`update.dart`, `cache_export.dart`, `item.dart`) with center-scale transitions and frosted-glass styling.
- **Compatibility**: Preserves `promptRevision = 11` and `flutter: 3.47.2`.

### Verification

- `dart analyze`: 0 errors / 0 warnings on updated dialog glass and cache migration files.
- `flutter test`: **769/769 passed** (including new `expressive_dialog_test.dart`, updated `official_cache_migration_dialog_test.dart`, `official_cache_parsers_test.dart`, and `update_check_test.dart`).
- `README*.md` sync: **45/45 languages verified**.
