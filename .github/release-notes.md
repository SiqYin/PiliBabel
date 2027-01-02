## PiliBabel v3.13.25 (2027-01-02)

Fixes a rare, persistent background-tint bug during automatic color rotation: in light mode, the main frame's bottom background (the area outside white cards and frosted-glass bubbles) could occasionally turn into a solid accent color — for example, a deep green — and stay stuck until the next color change. This patch forces the bottom background layer to be recreated from scratch on every color change.

### Root cause analysis
- Reproduced scope: light mode, main-frame tabs (Home / Dynamics / Mine); white cards and glass bubbles on top stayed normal, and exiting and returning rotated to the next theme color, which cleared the stuck tint.
- Using the exact pinned dependencies (`flex_seed_scheme 5.0.1` and `material_ui 1.2.0`), we ran the real `SeedColorScheme.fromSeeds` generator across **109,620** combinations (every `FlexSchemeVariant`, all 15 palette swatches, cyclic and never-repeat rotation formulas, and extreme-hue seeds): the minimum lightness of `colorScheme.surface` and `ThemeData.canvasColor` was always tone **97.83** (near-white), while `surfaceContainerLowest` (cards) stayed tone **100**. That rules out a dark HCT surface value and points to the bottom background layer's rendering / raster caching not being refreshed.

### Patch
- New `MainFrameBackground` (`lib/common/widgets/main_frame_background.dart`), wired into `MainApp` (`lib/pages/main/view.dart`):
  - The bottom background is now painted by a plain opaque `ColoredBox` (same `Theme.of(context).canvasColor` as before) instead of the default `Material`'s `PhysicalModel` layer.
  - An outer `RepaintBoundary` carries a `ValueKey` derived from the background color's ARGB value and `ThemeColorRotationService.revision`, so every swatch change or rotation step creates a brand-new, freshly rasterized compositor layer instead of reusing a potentially stale background cache.
  - Inside it, a `MaterialType.transparency` `Material` still provides the ancestor `Material` / ink controller for `InkWell` ripples without painting its own background. The optional main-frame gradient background setting (`enableGradientBg`) continues to work unchanged when enabled.
- Verification: `dart analyze` on changed files reports **No issues found!**; 2 new widget tests added (`test/common/widgets/main_frame_background_test.dart`); full `flutter test` suite passes **732/732**; READMEs updated **45/45** (`promptRevision = 11` and `flutter: 3.47.2` unchanged).
