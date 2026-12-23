### PiliBabel v3.10.34

**SponsorBlock server migration and upstream PiliPlus fixes.**

- **SponsorBlock server migrated to `https://bsb.prts.cc` (fixes retired `www.bsbsb.top` 404s)**: Updates the default server (`SponsorBlockApi.server`), switches the health check to `/api/ready`, updates the project link, routes SponsorBlock requests with `NoAccount` instead of mutating `AccountManager.blockServer`, and automatically migrates stored legacy `www.bsbsb.top` values to `https://bsb.prts.cc` while preserving custom third-party servers. Resetting the server now clears the stored key and refreshes status/user info immediately. Also enables debug-mode bad-certificate bypass matching upstream `e80cf062c`.
- **Video pinned-header stability**: Freezes the cached pinned header height while the video route is hidden (`!isShowing`), preventing height fallback jumps when returning from pushed routes (equivalent adaptation of PiliPlus `ff758a449`).
- **Bottom player controls cleanup**: Merges `BottomControlType.pre`/`next` into `skip` (preserving `manual: true` and `uiTx` localization; safe subset of PiliPlus `72422c23d` without bumping patched `material_ui` or dropping `M3ELoadingIndicator.size`).
- **Verification**: `flutter analyze --no-pub` reports 0 errors (and 0 issues in all 11 touched/added files), the full `flutter test` suite passes 294/294 (including 4 new SponsorBlock unit tests in `test/http/sponsor_block_server_test.dart`), `verify_readmes.py` passes 45/45 at 3.10.34, and language/Traditional-Chinese checks pass.
