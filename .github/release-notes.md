### PiliBabel v3.10.14

**Configurable realtime-subtitle resume threshold.**

- The "resume after buffering N seconds" value of "auto-pause when realtime subtitles lag" is now adjustable (5–120s, default 15) under Settings → AI translation, with a slider, a numeric input box (typing 5–120 snaps the slider), and a live seconds readout beneath the slider. Default is 15s.
- Translation prefetch range and the resume decision both follow this value. "Pause until fully translated" stays off by default; "auto-pause when subtitles lag" stays on by default.
- Fixes the case where turning off "pause until fully translated" still caused repeated pauses due to subtitle buffering (that pause actually came from the default-on auto-pause, whose resume threshold is now adjustable lower for quicker resuming).
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 192/192, and `verify_readmes.py` reports 44/44 READMEs at 3.10.14.

**Thanks**: thanks to @masktao for reporting.