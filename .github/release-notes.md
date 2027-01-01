## PiliBabel v3.13.22 (2027-01-01)

Fixes the intermittent broken update dialog where an extra commit-history link appeared below the release description and the bottom-right `Github` button silently did nothing (`promptRevision = 11` and existing translation caches preserved).

### Root Causes & Fixes (`lib/utils/update.dart`)
- **Removed extra commit link below release description**: Deleted the extra `TextButton` linking to `/commits/main` from the update dialog body so navigation is always unified through the bottom-right action button(s).
- **Fixed dead bottom-right `Github` button on empty `assets` / 302 fallback**: Previously `onDownload()` silently returned when `data['assets']` was empty (such as after GitHub REST API rate-limiting triggered `_fetchLatestReleaseViaWebRedirect()`). Added `resolveReleasePageUrl()` and `resolveDownloadUrl()` so every fallback, missing/empty `assets` list, or unmatched platform asset reliably opens the GitHub Release page URL (`https://github.com/SiqYin/PiliBabel/releases/tag/<tag>`).
- **Quota-free release notes on 302 fallback**: After resolving the latest release tag via `HEAD /releases/latest`, `_fetchLatestReleaseViaWebRedirect()` now races Dio and direct connections (4s timeout) to fetch that tag's `.github/release-notes.md` directly without consuming GitHub REST API quota.
- **Testable dialog builder**: Extracted `Update.buildUpdateDialog(...)` and updated fallback prompt copy to guide users straight to the bottom-right button.

### Verification
- Expanded `test/utils/update_check_test.dart` with unit tests for `resolveReleasePageUrl` / `resolveDownloadUrl` (empty `assets` on Android/Windows/Linux, matched assets, explicit URLs) and widget tests verifying the extra link is absent and the `Github` button always routes to the release page URL.
- Static analysis: `dart.exe analyze` (`update.dart`, `update_check_test.dart`) -> **No issues found!**.
- Full test suite: **693/693 passed** (including **10/10** in `update_check_test.dart`).
- All 45 localized `README*.md` files synced and verified; `promptRevision = 11` and `flutter: 3.47.2` pin unchanged.
