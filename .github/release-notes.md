### PiliBabel v3.12.1

Root-cause reliability and race-condition fixes for the built-in update checker — keeping all UI/motion features, existing settings, and translation caches intact.

#### Update Checker Fixes
- **Bounded API payload & widened timeout**: Appended `?per_page=10` to the GitHub Releases request (reducing payload from ~560 KB / 30 releases to ~26 KB gzip), added the `Accept: application/vnd.github+json` header, and increased the Dio request timeout from `4s` to `10s` for better resilience on mobile and proxied networks.
- **Startup retry dialog race eliminated**: Background auto-checks no longer call `SmartDialog.dismiss()` (only manual checks dismiss existing dialogs), preventing the delayed 10-second startup retry from closing a freshly shown update prompt. Added in-flight auto-check deduplication (`_isAutoChecking`) and skipped redundant forced startup retries once the initial check succeeds or notifies.
- **Zero-rate-limit web redirect fallback**: When GitHub's unauthenticated REST API returns `HTTP 403` / `429` (common on shared VPN/CGNAT exit IPs), the checker stops burning extra retry attempts immediately and, on the stable channel, races lightweight `HEAD` requests to `/releases/latest` (`followRedirects: false`) to extract the latest stable tag directly from the `Location` header.
- **Shorter foreground check throttle**: Reduced the foreground auto-check cooldown from `30` minutes to `15` minutes.
- **SemVer-aware pre-release comparison**: `Update.compareVersion` now ranks pre-release qualifiers (`dev` < `alpha` < `beta` < `preview` < `pre` < `rc` < stable) when numeric segments match, while still treating Android commit-hash suffixes (such as `-abcdef123`) as equal to their base stable version.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing AI translation caches carry over untouched.
- **Verification**: `flutter analyze --no-pub` reports **0 issues** on all modified files; full `flutter test --no-pub` passes **502/502** (including `test/utils/update_check_test.dart`); all 45 language READMEs audited.
