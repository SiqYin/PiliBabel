### PiliBabel v3.10.23

**Truly portable Windows build and a customizable image-cache directory.**

- **Truly portable build**: The Windows portable package (`*_portable.zip`) now ships a `portable` marker file next to the executable. On launch, the app detects it and stores all data — Hive settings, image cache, WebView data, and the default download folder — inside a `PiliBabelData` folder beside the exe instead of `%APPDATA%\com.example\PiliBabel`. The installer build has no marker and keeps using the system application-data directory, so the two variants do not interfere.
- **Customizable image-cache directory**: A new "Image cache path" setting on desktop lets you choose, reset, or copy the image-cache folder just like the download cache (takes effect after restart). When unset, the default location is used.
- **Verification**: `flutter analyze --no-pub` reports 0 errors, the full `flutter test` suite passes 266/266, `verify_readmes.py` passes 45/45 at 3.10.23, and the Traditional-Chinese tail check passes.

**Thanks**: Thanks to @masktao for the report.
