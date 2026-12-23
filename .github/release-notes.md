### PiliBabel v3.11.0

**Glossary matching refinements, 3-tier authoritative multilingual glossary expansion (+8,818 fields), and streamlined 45-language READMEs.**

- **Glossary matching refinements**: Expands `kCommonNonGameWords` with +64 everyday 2-char words to prevent false triggers in non-game contexts; adds Traditional-to-Simplified source-side normalization (`normalizeScript(..., 'Hans')` + `_extraHantToHans`) so Traditional Chinese titles, comments, and subtitles match glossary terms cleanly; forwards `_currentVideoTitle()` as `contextHint` to `SubtitleTranslateService.translateChunk`; adds `sharedBatchContext` so single-video subtitle and danmaku chunks share game context without leaking across videos; adds 4 regression tests (21 total in `glossary_matcher_test.dart`).
- **3-tier authoritative multilingual glossary expansion**: Strictly additive with zero fabricated translations and zero regressions across all 20 game tables (+8,818 fields: `zh +689`, `tw +1,617`, `en +339`, `ja +1,363`, `ko +4,810`). Full 5-language coverage rises from `25,329` (73.1%) to **`31,014 / 34,663` (89.5%, +5,685)**, and embedded Dart terms reach **`34,684`** (`8,078,448` bytes, `24,788` aliases):
  - **Genshin Impact**: `ko +3,366`, `tw +427`, `ja +15` (full5 `10,237 / 11,644`, +3,747; unwraps `{{tt|...}}` templates).
  - **Wuthering Waves**: `ja +1,000`, `ko +998`, `zh +590`, `tw +580` (full5 `1,064 / 1,454`, +997).
  - **Honkai Impact 3rd**: `en +258`, `ja +256`, `ko +254` (full5 `273 / 404`, +255).
  - **Arknights**: synced to 2026-12-17 `ArknightsGamedata` (`tw +118`, `en/ja/ko +65`, full5 `5,311 / 5,771`).
  - **Blue Archive & BanG Dream!**: both reach **100% full 5-language coverage** (`ba` `152/152` incl. `Tendou Kei → 天童Kei`; `bd` `165/165` incl. `Kasumi Toyama → 戸山香澄`).
  - **Zenless Zone Zero**: `ko +71`, `ja +2`, `zh +1` (full5 `5,155 / 5,169`, 99.7%).
  - **THE iDOLM@STER / hololive / NIJISANJI**: Wikipedia `zh-tw` & Japanese langlink sync (`tw +419`, `zh +30`, `ko +30`).
  - **Ananta**: expanded from the official 5-language site bundle to 29 entries (23 full 5-language) covering characters, locations, and organizations.
  - **Silver Palace / NIKKE / Reverse: 1999**: targeted fills and 9 broken wiki-markup cleanups.
- **Streamlined 45-language READMEs**: Updates all 45 READMEs to `3.11.0`, condenses the prior 18-item version log into 3 concise milestone bands plus `3.11.0`, and refreshes glossary counts from 19 tables / 20,300+ terms to 20 tables / 34,600+ terms.
- **Verification**: `flutter analyze --no-pub` reports 0 errors (14 pre-existing warnings, 147 infos); full `flutter test --no-pub` passes **315/315**; glossary hygiene passes with `RUBY_=0`, `DOUBLE_BRACE=0`, `HTML_TAGS=0`, `ALIAS_CASE_DUPS=0`; all 45 README consistency and script-hygiene checks pass.
