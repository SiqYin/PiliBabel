### PiliBabel v3.11.5 (Emergency Hotfix)

**Fixes the `v3.11.4` offline cold-start pure-white-screen crash with lossless on-disk `account.hive` self-healing (install directly over `v3.11.4` — no uninstall or re-login required) and hardens stable update channel pre-release filtering (cache preserved).**

- **P0 cold-start white screen fix (`lib/utils/accounts/account_adapter.dart`)**: fixes `LoginAccountAdapter.write()` writing `writeByte(6)` for 5 fields (`0, 1, 2, 3, 5`) to `writeByte(5)`, which previously caused `RangeError: Not enough bytes available.` in `GStorage.init()` → `exit(0)` on the next cold start after `refreshTokenIfNeeded()` saved `expiresIn`.
- **Lossless `account.hive` self-healing (`lib/utils/accounts/account_adapter.dart`, `lib/utils/accounts.dart`)**: detects truncated `v3.11.4` frames (`availableBytes <= 0`), recovers all logged-in accounts losslessly on first launch, rewrites & compacts `account.hive` cleanly, and adds a last-resort reset fallback if a box suffers unrecoverable disk corruption.
- **Strict pre-release update filtering (`lib/utils/update.dart`)**: adds `isPreReleaseEntry()` and `selectLatestRelease()` to skip `draft`, `prerelease: true`, and any `-` pre-release tag on the stable channel.
- **Upgrade instructions**: users experiencing a white screen on `v3.11.4` can install `v3.11.5` directly over their existing app without uninstalling; all accounts, settings, and translation caches (`promptRevision: 11`) are preserved.
- **Verification**: `flutter analyze --no-pub` reports **0 issues** on all modified/added files; full `flutter test --no-pub` passes **448/448** (including 3 new binary-level Hive recovery tests in `account_adapter_recovery_test.dart`).
