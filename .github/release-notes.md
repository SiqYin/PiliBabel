### PiliBabel v3.10.10

**Settings backup file name fix (WebDAV).**

- The settings backup file is now `pilibabel_settings_<platform>.json` instead of `piliplus_settings_<platform>.json` (no longer carrying the `piliplus` suffix).
- Restoring still works with old backups: if the new name is absent, it falls back to the legacy `piliplus_settings_<platform>.json`.
- Note: issue #14 is confirmed resolved by the reporter — re-downloading the 3.10.8 portable package shows the correct version; the earlier mismatch was caused by extracting over an old folder.
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 192/192, and `verify_readmes.py` reports 44/44 READMEs at 3.10.10.

**Thanks**: thanks to @masktao for reporting.