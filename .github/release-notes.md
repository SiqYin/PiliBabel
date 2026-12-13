### PiliBabel v3.10.25

**Subtitle batch translation no longer stalls playback.**

- **No more mid-video dead-lock**: If the current subtitle segment can't be translated in time (slow or failing upstream), playback now falls back to the original subtitle and keeps going instead of pausing indefinitely. A new `currentChunkFailed` signal lets `shouldBlockPlayback` release gracefully the moment the playing chunk is marked failed, while the background coordinator keeps retrying it.
- **Manual resume is respected**: If you tap play after a subtitle-induced pause, the current segment is released immediately instead of being pulled back into pause by the next buffer check.
- **Watchdog fallback**: When playback has been paused for the current segment for roughly 12 seconds without a translation, it auto-releases and continues with the original subtitle.
- **Faster failure**: On the playback page a chunk's timeout drops from 60 s to 15 s and retries from 2 to 1, so the worst-case wait shrinks from minutes to seconds. Also removes the dead `shouldPause` policy and aligns `canStart` with the playback-release rule.
- **Verification**: `flutter analyze --no-pub` reports 0 errors, the full `flutter test` suite passes 267/267, `verify_readmes.py` passes 45/45 at 3.10.25, and the Traditional-Chinese tail check passes.
