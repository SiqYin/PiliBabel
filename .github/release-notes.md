### PiliBabel v3.10.21

**External-link fallback fix.**

- When an `intent://` link has no matching app on the device (e.g. Google Maps not installed), `PageUtils.launchURL` now rewrites `intent://host/path` to `https://host/path` and opens it in the browser; only if that also fails it shows a friendly message ("Unable to open external app; the matching app may not be installed") instead of dumping the raw `PlatformException(ACTIVITY_NOT_FOUND, …)`.
- Plain https launches that fail now also show a friendly message instead of "Could not launch …".
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 211/211, `verify_readmes.py` reports 45/45 READMEs at 3.10.21, and the Traditional-Chinese tail check passes.