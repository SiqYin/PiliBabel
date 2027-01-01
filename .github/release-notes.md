## PiliBabel v3.13.21 (2027-01-01)

Comprehensive punctuation overhaul across **all 159 supported languages**: fixes Uyghur Latin (`ug-Latn`) glottal stops and commas rendering as full-width CJK glyphs, introduces a span-protected punctuation normalizer covering every script family, auto-repairs existing caches in-place (`promptRevision = 11` preserved), and removes hardcoded CJK punctuation concatenations from UI pages.

### Highlights
- **Uyghur Latin (`ug-Latn`) Fix & Rebuilt Pack** (`lib/services/ui_translate/uyghur_converter/uyghur_uey_to_uly_converter.dart`, `tool/build_transliterator_packs.py`, `packs/transliterators/v1/uey_to_uly_pack.json.gz`, `lib/services/ui_translate/transliterator_pack_manager.dart`):
  - Replaced all hardcoded curly right single quotes (`U+2019`, which render as `1.00em` full-width glyphs under `Locale("zh", "CN")` CJK system fonts such as MS YaHei) with strict ASCII straight apostrophes `'` (`U+0027`), including offline glossary entries (`Me'shuqlar`, `Sür'et`).
  - Added a Dart-side `normalizeUlyPunctuation()` safeguard (effective immediately even with older on-disk packs) that converts Arabic and leaked Chinese full-width punctuation to crisp ASCII half-width marks with natural post-punctuation spacing (including directly before protected URLs and placeholders).
  - Rebuilt and pinned `uey_to_uly_pack.json.gz` (`1,630 bytes`, SHA-256 `b0f5786a5429d46220fb8d0c52ca4fd9a413e1aa67223401b5911e2a4ff25ac2`).
- **All-159-Language Punctuation Normalizer** (`lib/services/ui_translate/punctuation_normalizer.dart`):
  - Explicitly classifies every language in `appLanguages` across 15 native script profiles (`cjkChinese`, `cjkJapanese`, `uyghurLatin`, `shavian`, `mongolianTraditional`, `tibetan`, `myanmar`, `khmer`, `ethiopic`, `armenian`, `indicDanda`, `arabicStandard`, `urduFullStop`, `thaana`, and `halfwidthWestern`).
  - Protects URLs, emails, `{0}`/`%s`/`%d` placeholders, inline code spans, and numeric literals (`1,000`, `3.14`, `12:30`), while normalizing leaked Chinese full-width punctuation and `1.00em` curly quotes into each script's authentic marks (e.g., Arabic/Persian/Uyghur/Thaana `، ؛ ؟`, Urdu `۔`, Indic danda `।`, Traditional Mongolian `᠂ ᠃ ᠄ ᠅ ᠁`, Tibetan `།`, Myanmar `၊ ။`, Khmer `។`, Ethiopic `፣ ። ፤ ፥`, Armenian `։ «»`, preserving `ʻ` `U+02BB` for Hawaiian/Uzbek and Shavian namer dot `·`).
- **Full Pipeline Integration & In-Place Cache Repair** (`lib/services/ui_translate/ui_translate_service.dart`, `lib/services/ui_translate/unified_terms.dart`, `lib/services/ui_translate/mongolian_converter/mongolian_converter.dart`, `lib/services/ui_translate/mongolian_ui_translations.dart`):
  - Runs `normalizePunctuation()` for all 159 languages in `_finalizeTransliteratedOutputs()`, heals existing persisted caches automatically in `_loadCache()` without bumping `promptRevision = 11`, normalizes game glossary punctuation hits (e.g., English/Korean quotes and colons), adds punctuation guidance to all 3 UI translation prompt builders, fixes `mongolian_ui_translations.dart` (film/TV entry comma -> `᠂`), adds `'zh-TW'` keys to `_pinnedTranslations`, and delegates `formatIpLocation()` separators to `localizedColonSeparator()`.
- **UI Hardcoded Punctuation Cleanup**:
  - Replaced UI-visible hardcoded CJK punctuation joiners and concatenations across 10 files (`user_info_card.dart`, `vote.dart`, `style_settings.dart`, `video_settings.dart`, `ui_translate/view.dart`, `cdn_select_dialog.dart`, `reply_new/view.dart`, `ai_chat/controller.dart`, `audio/view.dart`, `login/controller.dart`) with `uiListJoin()`, `uiColonSep()`, and `uiTxP()`.

### Verification
- Static analysis: `dart.exe analyze` (19 files) -> **0 errors, 0 warnings**.
- New exhaustive test suite `punctuation_normalization_all_languages_test.dart` (verifies all 159 languages, protected spans, cache repair, glossary normalization, `uiListJoin`/`uiColonSep`) + expanded `uyghur_uey_to_uly_test.dart`.
- Full test suite: **688/688 passed**; all 45 localized `README*.md` files synced and verified.
- Compatibility: `promptRevision = 11` unchanged (existing translation caches healed in-place); `flutter: 3.47.2` pin unchanged.
