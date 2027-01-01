## PiliBabel v3.13.23 (2027-01-01)

Fixes the member profile header being partially covered after UI translation: when async translated texts arrive and make the expanded header taller (e.g. an extra wrapped line), the pinned sliver app bar kept its stale measured height, so the bottom rows (charging list and guard fleet) were clipped behind the tab bar (`promptRevision = 11` and existing translation caches preserved).

### Root Cause & Fixes (`lib/common/widgets/dynamic_sliver_app_bar/`)
- **Stale expanded-height cache**: `RenderSliverPinnedHeader` measured its expanded `maxExtent` once and only re-measured on width changes. Async UI translations (subscribed via `UiTranslateService.revision` inside `UserInfoCard`) grow the header afterwards, and the overflow was clipped by the header viewport.
- **Re-measure on delegate rebuild**: `triggerRebuild()` now drops the cached extent and re-measures the expanded height from scratch whenever the delegate is rebuilt.
- **Correct collapsed layout while scrolled**: after a re-measure under scroll offset, the child is laid out once more with the fresh extent so it displays collapsed instead of expanded.
- **Subscribe to translation revision**: `lib/pages/member/view.dart` wraps `DynamicSliverAppBar.medium` in an `Obx` that reads `UiTranslateService.to.revision`, rebuilding the delegate as soon as translations arrive.

### Verification
- Static analysis: `dart analyze` on the two changed files -> **No issues found!**; the pre-existing 165-issue repo baseline is unchanged with no new findings.
- Targeted `flutter test test/services/ui_translate/`: **277/277 passed**; full suite: **693/693 passed**.
- All 45 localized `README*.md` files synced and verified; `promptRevision = 11` and `flutter: 3.47.2` pin unchanged.