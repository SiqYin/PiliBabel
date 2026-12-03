### PiliBabel v3.10.18

**Realtime-subtitle playback gating relaxed.**

- With "auto-pause when realtime subtitles lag" enabled, playback is now released as soon as the subtitle chunk at the current position is translated — it no longer requires "N seconds of continuous look-ahead coverage" and no longer falls back to "translate to the end", fixing the long-video case where it degenerated into "wait for the whole video to be translated".
- The buffer value is redefined as "seconds of subtitles to prefetch ahead" (5–120s, default 15): it only affects translation look-ahead and no longer blocks playback; the settings text was updated accordingly.
- "Pause until fully translated" stays off by default; "auto-pause when subtitles lag" stays on by default.
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 211/211, `verify_readmes.py` reports 45/45 READMEs at 3.10.18, and the Traditional-Chinese tail check passes.

**Thanks**: thanks to @masktao for reporting.