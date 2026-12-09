### PiliBabel v3.10.22

**Upstream PiliNara 2.2.1 sync, glossary re-audit & expansion, and 45-language README cleanup.**

- **Multi-account resume & manual seek recovery**: Resolves initial playback progress across recording and video accounts (`PlaybackResume`), preserves explicit history/user targets during opening and buffering, and syncs user-seek targets cleanly before automatic SponsorBlock skips.
- **Audio-page return progress sync**: Progress changes while listening on the audio-only page (seeking, stream ticks, and completion) now sync back to the video player when returning, without re-opening the media source unnecessarily.
- **Volume boost & mode isolation**: Adds software gain/limiter support (`volume_boost` with updated `media_kit`), caps initial player volume safely before applying boost, and isolates audio boost across video, audio-only, and live-room playback.
- **Playback, UI & desktop refinements**:
  - **Edge-flush pane resizer**: `VideoPaneResizer` stays flush against the pane edge with delayed hover feedback.
  - **Long-press speed-lock toggle**: New setting (`enableLongPressSpeedLock`) to toggle swipe-up speed lock during long-press playback.
  - **Recommendation batch limit**: Adds a setting (`rcmdLoadLimit`) controlling the per-batch item count on the recommendations feed.
  - **Live-to-VOD & layout polish**: Resets audio-only `vid` flag when leaving live rooms for VOD, flattens the danmaku rule entry row, scales the reply save panel cleanly under large font sizes, prevents overflow/overlap on download detail cards and adaptive related-video cards (keeping PiliBabel's single-column related list), adds `MainController.useBottomNav`, and guards desktop window bounds and maximize state.
- **Game glossary re-audit & expansion (19 tables, 20,381 entries)**: Expands *Silver Palace* (`141 → 149`) and *Honkai: Nexus Anima* (`105 → 132`), adds verified entries for *Genshin Impact* (`11,644`), *Zenless Zone Zero* (`5,169`), and *Wuthering Waves* (`1,453`), prunes noisy unverified rows, and sanitizes 72 broken wiki template cells (`0` hygiene violations).
- **45-language README overhaul**: Condenses the version history across all 45 READMEs with 3.10.22 highlights, fixes misplaced sections and font naming inconsistencies in Chinese variants, removes stray cross-language entries, and eliminates residual English sentences in non-English READMEs.
- **Verification**: `flutter analyze --no-pub` reports 0 errors, the full `flutter test` suite passes 266/266 (211 baseline + 55 ported tests), `verify_readmes.py` passes 45/45 at 3.10.22, and cross-language & Traditional-Chinese checks pass.
