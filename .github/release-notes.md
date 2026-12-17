### PiliBabel v3.10.28

**The video page now shows a single video ID instead of both.**

- **One ID per video**: The video page's ID line used to show the BV number and the AV number together (since 3.8.12). It now shows exactly one — the **BV number** whenever the video has one, which includes older videos: BV numbers are derived deterministically from the AV number, so any video that already has a BV number only shows that. The **AV number** is shown only when a video genuinely has no BV number (the interface returned no `bvid`); and when neither exists (e.g. anime episodes), nothing is shown. Tapping still copies the displayed ID.
- **Implementation**: The selection rule lives in `IdUtils.videoIdLabel()` (`lib/utils/id_utils.dart`), covered by 5 unit tests (`test/utils/video_id_label_test.dart`).
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 284/284, `verify_readmes.py` passes 45/45 at 3.10.28, and the Traditional-Chinese tail check passes.
