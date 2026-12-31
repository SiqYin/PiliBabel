### PiliBabel v3.13.19

Fixes **GitHub Issue #19** (Windows desktop search page unclickable / frameless title-bar drag overlay / desktop search UX), while preserving all PiliBabel customizations (`promptRevision = 11` and `flutter: 3.47.2`).

#### Root Causes & Fixes

- **Bound `SimpleScaffold` `appBar` height** (`lib/common/widgets/scaffold/simple_scaffold.dart`):
  - `_RenderScaffoldLayout.performLayout()` previously laid out `appBar` with unbounded `maxHeight: double.infinity`. In `v3.13.5`, a raw `AppBar(flexibleSpace: GlassSurface(child: SizedBox.expand()))` expanded over the entire viewport and swallowed all pointer hits on `SearchPage` (keywords, history, and input field).
  - Building on the `v3.13.8` `GlassAppBar` workaround, `SimpleScaffold` now bounds `appBar` height by `PreferredSizeWidget.preferredSize.height + MediaQuery.paddingOf(context).top` (and `constraints.maxHeight` for non-`PreferredSizeWidget` bars), eliminating this class of hit-testing bug app-wide.
- **Prevent frameless desktop `DragToMoveArea` from overlapping top controls** (`lib/main.dart`):
  - When `showWindowTitleBar` is disabled on desktop, the top `24px` `DragToMoveArea` previously sat over the entire `Navigator` while `MediaQuery.padding.top` stayed `0.0`, swallowing clicks on the top half of `SearchPage` / sub-page toolbars and sidebar controls.
  - Adds `kDesktopFramelessDragBarHeight = 24.0` and `applyDesktopFramelessTopInset()` so non-fullscreen frameless desktop windows raise `padding.top` and `viewPadding.top` to at least `24.0` without shrinking larger values or double-padding `MainApp`.
- **Full-pill click focus & desktop `Ctrl+K` / `Cmd+K` quick search** (`lib/pages/search/view.dart`, `lib/main.dart`):
  - Wraps the `40px` frosted-glass search pill with `MouseRegion(cursor: SystemMouseCursors.text)` and `GestureDetector(behavior: HitTestBehavior.opaque)` so clicking anywhere in the pill padding focuses the `TextField` and restores selection cleanly.
  - Adds global `Ctrl+K` (Windows/Linux) / `Cmd+K` (macOS) shortcut in `onAppKeyEvent()` to open `/search` from any tab when not fullscreen and no dialog is open.
- **Guard `SliverHotKeyword` `Obx` subscription** (`lib/pages/search/widgets/hot_keyword.dart`):
  - Explicitly reads `UiTranslateService.to.revision.value` (when registered) inside `Obx` to prevent GetX `improper use of a GetX` exceptions before translations load.

#### Desktop Navigation Note
- Since `v3.13.2`, PiliBabel defaults to the bottom floating bubble navigation bar on wide/desktop screens, placing the Search button at the top-left circular icon on the Home tab (and now `Ctrl+K` / `Cmd+K` from any tab). Users who prefer the fixed left sidebar can enable it under **Settings -> Appearance -> Use sidebar** and restart.

#### Verification & Compatibility
- **Static analysis**: `dart analyze` across all 5 modified/added files — **No issues found!** (0 errors, 0 warnings, 0 infos).
- **Tests**: **654/654 passed** (added `test/pages/search/search_page_desktop_and_scaffold_test.dart`, 5/5).
- **READMEs & AppStream**: **45/45 READMEs consistent** (13 sections / 35 bands); `com.example.pilibabel.metainfo.xml` validated.
- **Translation cache preserved**: `promptRevision` remains `11`.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
