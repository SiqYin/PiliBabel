## PiliBabel v3.13.31

Fixes Android Shizuku detection, removes unwanted auto-prompts on entering the cache page, fixes cached video deletion refresh with smooth disappearance animations, completes reactive AI translation for dialogs and menus, and overhauls 3-dot popup menus into non-covering frosted-glass menus.

### What's Changed

- **Android Shizuku Detection & Scan Fixes (`AndroidManifest.xml`, `ShizukuFileService.kt`, `OfficialCacheBridge.kt`, `MainActivity.kt`, `official_cache_bridge.dart`, `official_cache_migration_service.dart`, `official_cache_migration_dialog.dart`)**:
  - Declared the required `rikka.shizuku.ShizukuProvider` in `AndroidManifest.xml` (`${applicationId}.shizuku`, `exported="true"`, `multiprocess="false"`, `permission="android.permission.INTERACT_ACROSS_USERS_FULL"`). Previously `dev.rikka.shizuku:provider:13.1.5` did not register this provider, so Shizuku could never deliver its binder and `Shizuku.pingBinder()` stayed permanently `false`.
  - Hardened `ShizukuFileService` with `@Keep`, root `/data/media/0/` fallback, and explicit `SecurityException` when directory listing is denied.
  - Added `onResume()` binder checks, dynamic `appVersionCode` UserService versioning, a 12-second bind timeout, diagnostic bind errors, and `shizukuUid` reporting.
  - Stopped `OfficialCacheBridge.listTree` from swallowing Shizuku/SAF `PlatformException` errors and updated `scanViaShizuku` to scan both `/download` and `/files/download`.
- **Manual-Only Cache Detection & Removal of 3-Button Prompt (`download/view.dart`, `official_cache_migration_dialog.dart`)**:
  - Removed automatic official-cache detection on entering `DownloadPage`; detection now runs strictly when tapping the top-right import button.
  - Removed the obsolete 3-button prompt with "don't show again", keeping clean Cancel/Confirm actions on the checkable migration list.
- **Cached Video/Audio Deletion Fix & Smooth Disappearance Animation (`download_collection_service.dart`, `download_service.dart`, `audio_cache_service.dart`, `dialog.dart`, `download/controller.dart`, `download/view.dart`)**:
  - Fixed `DownloadCollectionService._handleDownloadRefresh()` skipping `flagNotifier.refresh()` whenever a deleted video belonged to a folder or custom order.
  - Updated `DownloadService.deleteDownload()` to remove entries by `cid`, switched `showConfirmDialog()` to `Navigator.of(dialogContext).pop(...)`, and cleaned up migrated audio cover files in `AudioCacheService.delete()`.
  - Added smooth `260ms` fade, slide, scale, and height-collapse disappearance animations (`_AnimatedCacheDismissTile`) for cached video and audio deletions while preserving record-retention behavior for local downloads.
- **Reactive AI Translation in Dialogs & Menus (`app_modal.dart`, `official_cache_migration_dialog.dart`, `download/view.dart`, `audio_cache_item.dart`, `prewarm_strings.dart`)**:
  - Wrapped `showExpressiveDialog` (both expressive and fallback paths), `_OfficialCachePreviewDialogState`, and `_ExpressiveGlassMenuRoute` in `Obx` revision observers (guarded with `Get.isRegistered<UiTranslateService>()`).
  - Fixed untranslated update-success/failure toasts, wrapped the `AudioCacheItem` subtitle in `Obx`, and added missing cache/menu/Shizuku strings to `PrewarmStrings.download`.
- **Non-Covering Frosted-Glass 3-Dot Popup Menu & Dialog Glass Legibility (`popup_menu.dart`, `app_modal.dart`)**:
  - Replaced `showStaticPositionMenu` in expressive style with `_ExpressiveGlassMenuRoute`, opening cleanly below or above the anchor button with a `6px` gap so it never covers the 3-dot button.
  - Replaced the previous unblurred translucent fill with real `BackdropFilter` frosted glass (`sigma 18-32`, legible tint alpha `0.52-0.74`, opaque fallback when blur is off) and smooth `240ms` expand / `180ms` collapse transitions.
  - Tuned `GlassDialogBackdrop` frosted tint alpha to `0.52-0.74` (`sigma 18-32`) while keeping outer barriers pure transparent.
- **Compatibility**: Preserves `promptRevision = 11` and `flutter: 3.47.2`.

### Verification

- `dart analyze`: 0 errors / 0 warnings on modified and test files.
- `flutter test`: **774/774 passed** (including new `test/v31331_regressions_test.dart`).
- `README*.md` sync: **45/45 languages verified**.
