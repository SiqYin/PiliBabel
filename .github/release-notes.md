### PiliBabel v3.10.30

**Fixes the “listen to video” double-audio bug.**

- **No more video starting behind the audio**: If you opened the audio-only page while the video was still loading, the video would still auto-start once loading finished and play on top of the audio. The pending video load's autoplay is now suppressed one-shot (`PlPlayerController.suppressAutoplayOnce`) and its init callback is aborted when the page has been abandoned for the audio page (`_abandonedForAudio`) — the loading video no longer starts behind the audio, and returning to the video page clears the suppression and re-fetches the stream.
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 284/284, `verify_readmes.py` passes 45/45 at 3.10.30, and the Traditional-Chinese tail check passes.