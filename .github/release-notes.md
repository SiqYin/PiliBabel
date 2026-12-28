### PiliBabel v3.12.0-beta.2 (Draft Beta Pre-release)

**Hotfix & isolation release for the Material You (M3 Expressive) + Bubble UI and motion overhaul — includes the P0 `v3.11.4` cold-start white screen fix and is published as a Draft Pre-release so normal PiliBabel users stay safely on stable `v3.11.5` and never receive Beta update prompts (cache preserved).**

- **Hotfixes & safeguards**:
  - **P0 cold-start white screen fix & lossless `account.hive` self-healing (`lib/utils/accounts/account_adapter.dart`, `lib/utils/accounts.dart`)**: fixes `LoginAccountAdapter.write()` writing `writeByte(6)` for 5 fields (introduced in `v3.11.4`) to `writeByte(5)`; detects truncated `v3.11.4` frames (`availableBytes <= 0`) on startup, recovers all logged-in accounts losslessly without requiring uninstall or re-login, rewrites & compacts `account.hive` cleanly, and adds a last-resort box reset fallback.
  - **Home search bar `Material` fix (`lib/pages/home/view.dart`)**: avoids passing both `borderRadius` and `shape` simultaneously in PiliBabel style, fixing Flutter's `assert(!(shape != null && borderRadius != null))`.
  - **Startup hardware probe timeout (`lib/common/design/device_perf_detector.dart`)**: caps `DeviceInfoPlugin().androidInfo` at 2 seconds so startup can never hang waiting on a slow platform channel.
  - **Strict pre-release update filtering (`lib/utils/update.dart`)**: adds `isPreReleaseEntry()` and `selectLatestRelease()` to always skip `draft`, `prerelease: true`, and any tag containing `-` (e.g. `-beta`, `-alpha`, `-rc`) on the stable update channel.
  - **CI Draft Pre-release isolation**: `release.yml`, `win_x64.yml`, and `linux_x64.yml` now keep all `-` pre-release tags as `draft: true` + `prerelease: true` so unauthenticated `/releases` stays pinned to the latest stable version (`v3.11.5`).
- **Included from `v3.12.0-beta.1`**:
  - Material You (M3 Expressive) + Bubble UI & global transition/micro-interaction motion overhaul across 6 batches (preserving existing Material You color/theme system, dynamic color, seed palettes, dark mode, pure-black OLED, and all existing app features/content).
  - `Settings → Layout Style & Motion`: switch anytime between **PiliBabel Style** (default) and **PiliPlus Classic Style**, motion level (**Full** [default] / **Reduced** / **Off**), follow system reduce-motion, translucent backdrop blur toggle, floating bubble bottom nav (**enabled by default**), and live tactile preview.
  - First-install low-spec auto-adjustment to **Reduced** (never Off) with post-onboarding bubble prompt and sliding selector.
- **Cache preserved**: `promptRevision` remains `11`; existing translation caches are untouched.
- **Verification**: `flutter analyze --no-pub` reports **0 issues** on all modified/added files; full `flutter test --no-pub` passes **481/481** (including `account_adapter_recovery_test.dart` and `startup_smoke_test.dart`).
