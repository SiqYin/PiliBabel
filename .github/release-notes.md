### PiliBabel v3.12.0-beta.3 (Draft Beta Pre-release)

**Full-app translated text expansion & truncation audit — links the "Mine" page quick-action row, segmented controls, action bars, live area grids, download cards, dynamics embeds, and settings controls directly to the global `Pref.videoTitleFull` ("标题完全显示") switch (Draft Pre-release, invisible to stable users; cache preserved).**

- **Unified `Pref.videoTitleFull` linkage (open together, close together)**:
  - **Mine page quick-action row (`lib/pages/mine/view.dart`)**: `离线缓存` / `观看记录` / `我的订阅` / `稍后再看` / `专栏投稿` now display **2 lines** when expanded (`Pref.videoTitleFull == true`) and **1 line** when off, in both PiliBabel style (`IntrinsicHeight` for equal card heights, `fontSize: 11.5`) and PiliPlus Classic style (`minHeight: 80` when expanded); stats row (`动态` / `关注` / `粉丝`) likewise switches between 2 and 1 lines without clipping.
  - **`BubbleSegmentedControl` (`lib/common/design/bubble_segmented.dart`)**: links `maxLines` (`2`/`1`) and minimum height (`50px` when expanded) to `Pref.videoTitleFull`, with safe fallback for uninitialized boxes.
  - **`BubbleTabBar` (`lib/common/design/bubble_tab_bar.dart`)**: tightens horizontal `labelPadding` (`8px`) on non-scrollable tabs when expanded to prevent clipping of longer translations.
  - **Player interaction bars (`action_item.dart`, `ugc/view.dart`, `pgc/view.dart`, `audio/view.dart`)**: links `ActionItem` label `maxLines` (`2`/`1`) and row height (`58px`/`48px`) to `Pref.videoTitleFull`.
  - **Live area grids (`live_area/view.dart`, `live_area_detail/view.dart`)**: links tile height (`96px`/`80px`) and label `maxLines` (`2`/`1`) to `Pref.videoTitleFull`.
  - **Download cards (`download/view.dart`, `download/detail/widgets/item.dart`)**: links audio task title and part label `maxLines` (`2`/`1`) to `Pref.videoTitleFull`.
  - **Dynamics embedded cards (`module_panel.dart`, `additional_panel.dart`)**: links music title, card title/subtitle, reserve title, and item name `maxLines` (`2`/`1`) to `Pref.videoTitleFull`.
  - **PGC detail title (`pgc/view.dart`)**: links header title `maxLines` (`2`/`1`) to `Pref.videoTitleFull`.
  - **Settings & Subtitle `SegmentedButton`s (`ui_translate/view.dart`, `danmaku_merge_setting.dart`, `header_control.dart`)**: links button labels to `2`/`1` lines, updates the **标题完全显示** subtitle description, and moves danmaku merge mark-position selector out of `ListTile.trailing` into a full-width row to eliminate narrow-screen crowding (with `uiTx` applied to subtitles).
- **Horizontal overflow & clipping fixes**:
  - **Floating bottom navigation bar (`floating_navigation_bar.dart`)**: wraps destination labels in `FittedBox(fit: BoxFit.scaleDown)` with `maxLines: 1, softWrap: false` so long translated nav names shrink gracefully without clipping.
  - **Search filter headers (`search_panel/article/view.dart`, `search_panel/user/view.dart`)**: replaces bare `Spacer()` with `Expanded` + `TextOverflow.ellipsis` to eliminate narrow-screen `RenderFlex` horizontal overflow.
- **Includes all fixes from `v3.12.0-beta.2` & `v3.11.5`**: `LoginAccountAdapter` `writeByte(5)` fix + lossless `account.hive` self-healing, home search bar `Material` fix, 2s hardware probe timeout, strict pre-release filtering, and CI Draft Pre-release isolation.
- **Cache preserved**: `promptRevision` remains `11`; existing translation caches are untouched.
- **Verification**: `flutter analyze --no-pub --no-fatal-infos` reports **0 errors / 0 warnings** across all 20 modified/added files (only 1 pre-existing `year2023` deprecation info); full `flutter test --no-pub` passes **485/485** (including 4 new layout tests in `translated_layout_expansion_test.dart`).
