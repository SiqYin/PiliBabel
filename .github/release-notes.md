### PiliBabel v3.10.20

**Video covers are now saved at their original resolution.**

- Saving a video cover strips Bilibili's `@…` resize/format suffix and downloads the highest-resolution original image, so a saved cover is never downscaled. It adds `ImageUtils.originImgUrl` and only affects the saved file, not the thumbnails used for on-screen display.
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 211/211, `verify_readmes.py` reports 45/45 READMEs at 3.10.20, and the Traditional-Chinese tail check passes.