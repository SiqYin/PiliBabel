### PiliBabel v3.13.0

Full brand icon overhaul (`C5-5D` — 5-tier sharp crescent-spiral Tower of Babel): replaces every legacy tower icon and leftover green `P` graphic across all platforms while keeping the signature `#000000 → #3A6DA2` diagonal gradient.

#### What's New
- **Core brand mark & Linux packaging**: Replaced `assets/images/logo/logo.png` and `assets/images/logo/desktop/logo_large.png` (`512×512` RGBA circle) — updating all **45 language READMEs**, the in-app **Dynamics "All" avatar** (`up_panel.dart`), **About page**, **Save/Share panel badge**, and Linux `.deb` / `.rpm` / `.AppImage` desktop & tray icons.
- **Windows / macOS / iOS app icons**: Replaced both Windows multi-resolution `.ico` files (`16→256px`, 7 frames RGBA), all **21 iOS AppIcon** assets (opaque RGB full-bleed square, removing the legacy green `P`), and all **7 macOS AppIcon** assets (HIG-scaled RGBA squircle).
- **Android adaptive vector, notification / Live Updates & mipmaps**: Rebuilt `ic_launcher_foreground.xml` with 5 crisp pure-white vector paths (keeping the fixed black-to-blue gradient `ic_launcher_background.xml` without `<monochrome>`), replaced the legacy green `P` in `ic_notification_icon.xml` with a scaled pure-white 5-tier Babel tower (status bar, media playback & Android 16+ Live Updates), and updated `ic_launcher-playstore.png` plus all 5 `mipmap-*/ic_launcher.png` files.
- **Splash screens**: Replaced all **10 Android** light/dark `splash.png` files and all **6 iOS** `LaunchImage` files with the centered circular `C5-5D` mark on a transparent canvas, eliminating leftover green `P` splash art.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Docs**: All 45 language READMEs updated with `3.13.0`.
