### PiliBabel v3.10.15

**Local watch history when signed out & MediaProxy tail-stall fix.**

- **Local watch history (PR #16)**: When signed out, watch history (UGC videos, bangumi/cinema/courses, live rooms, and articles) is now persisted locally in Hive (`GStorage.localHistory`, default 200 entries). The History page, History Search, and the "Mine" quick-access cards automatically switch to local records with category filtering, Simplified/Traditional-compatible search, single/multi-select/watched deletion, clear/pause toggles, immediate seek persistence, and automatic playback resume from any entry. Configurable limit added under Settings → Other settings → Local watch history limit.
- **MediaProxy tail-stall fix (PR #17)**: Replaces whole-remainder splitting with tiered sliding-window chunking (512 KB initial chunk + 2 MB steady chunks, auto-retry, keep-alive connection reuse) to prevent late-stream CDN idle timeouts (`TCP Zero Window`), adds explicit `resp.close()` for `http-persistent=yes`, passes through mpv `User-Agent`/`Referer` with LRU metadata caching, and protects the final 3 seconds in `_checkPlaybackStall()` against false stall recovery.
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 195/195, and `verify_readmes.py` reports 44/44 READMEs at 3.10.15.

**Thanks**: thanks to @mklm1525 for contributing both features/fixes via PR #16 and PR #17.
