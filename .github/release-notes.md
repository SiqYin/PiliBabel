### PiliBabel v3.13.15

Fixes the thumbnail **"Long Image" (`长图`) badge overlap** with the bottom-left image translation button (`CoverTranslateButton`) on narrow 3-column image grids, ensuring translated labels such as Japanese `長い画像` remain cleanly separated and bounded within the thumbnail.

#### What's New
- **Top-Right Long Image Badge with Width Guard** (`badge.dart`, `image_grid_view.dart`):
  - Adds optional `maxLines` and `overflow` parameters to `PBadge` (disabling `softWrap` when `maxLines == 1`).
  - Moves the `ImageGridView` long-image badge from `right: 8, bottom: 8` to `top: 6, right: 6`, wrapped in `ConstrainedBox(maxWidth: max(0, width - 12))` with `maxLines: 1, overflow: TextOverflow.ellipsis`.
  - Prevents overlap with bottom-left `CoverTranslateButton` and keeps even extra-long translations clipped neatly inside narrow 3-column thumbnails.
  - Leaves the article carousel badge (`article/view.dart`) unchanged since it has no `CoverTranslateButton` and its top-right corner already holds the `1/N` page indicator; `Live` photo tiles already skip `CoverTranslateButton`.

#### Verification & Compatibility
- **Static analysis**: `dart analyze` across `badge.dart`, `image_grid_view.dart`, and `image_grid_long_pic_badge_test.dart` — `No issues found!`.
- **Tests**: **625/625 passed** (full suite), including new widget regression tests in `test/image_grid_long_pic_badge_test.dart` verifying top-right placement, zero `Rect` overlap with `CoverTranslateButton`, and strict thumbnail-width containment for both Japanese (`長い画像`) and extra-long English labels.
- **Translation cache preserved**: `promptRevision` remains `11`.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
