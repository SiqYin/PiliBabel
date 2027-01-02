## PiliBabel v3.13.29

Adds cross-platform official Bilibili cache migration across Android, Windows, and Linux — including automatic startup Shizuku permission requests, SAF/public-folder fallback channels, a checkable scan preview dialog, online relinking, and offline archival for removed content — plus refines circular unread badge placement inside notification and message-category buttons.

### What's Changed

- **Android Shizuku Auto-Request & SAF Bridge (`android/app/src/main/aidl/.../IShizukuFileService.aidl`, `ShizukuFileService.kt`, `OfficialCacheBridge.kt`, `MainActivity.kt`, `AndroidManifest.xml`, `build.gradle.kts`)**:
  - Added Shizuku (`dev.rikka.shizuku:api/provider:13.1.5`) and `androidx.documentfile:documentfile:1.0.1` with `<queries>` package detection (`tv.danmaku.bili`, `com.bilibili.app.in`, `com.bilibili.app.blue`, `moe.shizuku.privileged.api`) and zero `MANAGE_EXTERNAL_STORAGE` usage.
  - Automatically sends a one-time Shizuku permission request when launching PiliBabel if Shizuku is running and not yet granted (silent no-op otherwise).
  - Supports streaming reads/copies via Shizuku `UserService` (`ParcelFileDescriptor`), SAF directory authorization pre-aimed at `Android/data/<pkg>/download`, and public copied folder import.
- **Cross-Platform Official Cache Migration Engine (`lib/services/download/official_cache_migration/`)**:
  - Zero-permission auto-detection on Windows (`%USERPROFILE%\Videos\bilibili`, custom paths from `%APPDATA%\bilibili`, legacy UWP caches) and Linux (`~/Videos/bilibili`, `~/.config/bilibili`, Wine/Deepin-Wine prefixes), plus manual directory picking.
  - Parses official Android `entry.json`, desktop Electron `.videoInfo` (losslessly stripping the 9-byte `'0'` prefix when present and identifying pure-audio tracks), and UWP `.dvi`; automatically detects and skips DRM-protected headers (`encv`/`enca`/`sinf`/`pssh`) and duplicate CIDs.
  - Converts `danmaku.xml` to protobuf `danmaku.pb` (with XML entity decoding), remuxes multi-part `.blv`/`.flv` via built-in `FFmpegKit` (`-c copy`), and guarantees local `cover.jpg` (local file → remote URL → FFmpeg first-frame fallback).
  - Probes online vs. removed status with bounded concurrency: relinks online entries to fresh metadata while reusing copied local media, and preserves removed entries offline with `migratedFromOfficial` / `isOfflineArchived` markers (supporting local `cover.jpg` on `AudioCacheEntry`).
- **Checkable Scan Preview Dialog & Cache Page Integration (`official_cache_migration_dialog.dart`, `download/view.dart`)**:
  - Prompts once when entering `DownloadPage` (with "Don't ask again" / "Later" / "Review & Migrate") and exposes a permanent AppBar import button.
  - Interactive checkable preview with select-all/none, live online/offline status badges, disk-space warning, duplicate/DRM skip counts, folder switching, cancellable copy progress, and completion summary.
- **Inner-Circle Unread Badge Refinement (`draggable_pop_badge.dart`, `home/view.dart`, `whisper/view.dart`)**:
  - Tightened compact circular badge diameters (`8px` dot, `14.5px` 1-digit, `16px` 2-digit, `17.5px` `99+`) and nestled the badge cleanly inside the circular white/frosted button right at the inner icon's top-right corner across the home notification button and Whisper top 4 category buttons while preserving unclipped dragging.
- **Compatibility**: Preserves `promptRevision = 11` and `flutter: 3.47.2`.

### Verification

- `dart analyze`: 0 errors / 0 warnings on all created and modified files (`No issues found!` on refined badge & dialog files).
- `flutter test`: **766/766 passed** (including new `official_cache_parsers_test.dart` 6/6, `official_cache_migration_dialog_test.dart` 1/1, and updated `draggable_pop_badge_test.dart` 7/7).
- `README*.md` sync: **45/45 languages verified**.
