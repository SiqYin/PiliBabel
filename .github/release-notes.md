## PiliBabel v3.13.24 (2027-01-02)

Upgrades the built-in English → Shavian (`en-Shaw`) transliteration engine from v0.2.0 to the shavian-transliteratar v1.0.0 engine: fixes the General American spellings (r-coloured ligatures, LOT vowel, `and` word sign) and adds **two spelling standards** — **ReadLex** (default, left) and **General American** (right) — with an animated standard slider in the AI translation settings (`promptRevision = 11` and all existing translation caches preserved).

### What was checked first
- PiliBabel embedded the shavian-transliteratar **v0.2.0** pure-Dart forward engine (source commit `fa18953`): its default `us` mode mapped phonemes one-to-one (no r-coloured ligatures, `hot` spelled 𐑣𐑭𐑑), a legacy rule-based `uk` approximation was also present, the on-demand pack used the wrong `and` abbreviation 𐑟, and there was **no ReadLex data at all** — neither standard of the 1.0.0 converter.

### Engine port aligned with v1.0.0 (`lib/services/ui_translate/shavian_converter/`)
- `shavian_phonetics.dart`: replaced the legacy UK layer with `spellTokens` (r-coloured ligatures Are / Or / Air / Err / Array / Ear / Ian / Yew, LOT = On 𐑪, unstressed AH→Ado / IY→If, final happy-vowel destress, UH+R → Wool+Array) and `sameSounds` (ligature unfolding + ALWAYS / UNSTRESSED vowel pairs).
- `shavian_converter.dart`: added the ReadLex lexicon path (`readlexEntry` with compact letter-code decoding and uppercase word-sign / reinserted-r IPA restoration), `normaliseStandard` (`readlex` default; `ga`/`us` → General American; legacy `uk` → ReadLex), `spellings` / `americanOption` / `chooseSpelling` (words missing from ReadLex fall back to CMUdict spelled in General American; under General American a ReadLex spelling is kept when it differs only by convention; `an` / `mr` / `mrs` always use ReadLex), letter name Z as *zed* in ReadLex and *zee* in General American, the `and` word sign fixed to the standard 𐑯, and the five classic word signs (`the` `of` `and` `to` `for`) enabled by default.
- `dart analyze` on changed files: **No issues found!**. Cross-checked against the converter's Node engine on 5,959 lines (6,000 frequent words + phrases, both standards): **0 mismatches**.

### On-demand pack rebuilt (`packs/transliterators/v1/en_shaw_pack.zip`)
- Payload `version: 2`, `sourceCommit: 1fc5008`: updated tables (`and` → 𐑯, corrected Up IPA), added `data.readlex` (71,500 ReadLex entries, MIT) and `ReadLex-LICENSE.txt`; pack size `879,402 → 1,705,239 bytes`, new SHA-256 `2bfe0bbc…5ed86a` pinned in `transliterator_pack_manager.dart`.
- Outdated packs (version < 2 or missing ReadLex data) are rejected as stale and automatically re-downloaded through the existing no-confirmation smooth progress dialog at startup or when selecting the language (`pages/main/view.dart`).

### Two standards & settings
- New preferences `Pref.uiTranslateShavianStandard` (`'readlex'` default / `'ga'`) and `Pref.uiTranslateShavianCacheVersion`; reactive `AiSettingController.shavianStandard` with `saveShavianStandard()`.
- `UiTranslateService.onShavianStandardChanged()` clears only the `en-Shaw` cache bucket (translations, reverse index/cache, queues, in-flight requests) and re-prewarms — other languages are untouched. `onInit` invalidates cached `en-Shaw` entries created by the old engine once (`shavianCacheVersion = 1`).

### Settings slider (`pages/setting/ui_translate/view.dart`)
- Directly below the "Choose application language" field a `_ShavianStandardExpander` with a `BubbleSegmentedControl<String>` appears (**ReadLex** on the left, **General American** on the right) **only while English (Shavian) is the selected language**.
- Expanding animates the height factor and opacity from 0 (`320ms`, `easeOutCubic`), so the existing content below (explanatory text, follow-system switch, …) glides down; switching to another language collapses it (`260ms`, `easeInCubic`) and removes it afterwards while the content below glides back up. Respects the motion level setting (reduced 180/150ms, off = instant). The labels are added to the prewarm list.

### Other
- About page Shavian attribution now includes `ReadLex MIT`; the `en-Shaw` note in the language picker mentions ReadLex / General American.

### Verification
- Rewrote `test/services/ui_translate/shavian_converter_test.dart` (46 cases) and added `test/pages/setting/ui_translate/shavian_standard_slider_test.dart` (4 cases: default & normalisation, standard switch clears only the en-Shaw bucket, upgrade purges old en-Shaw cache only, widget expand / collapse / select / remember).
- Full `flutter test`: **730/730 passed**. `promptRevision = 11` and `flutter: 3.47.2` pin unchanged.
