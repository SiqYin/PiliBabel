### PiliBabel v3.12.3

Polish release for the translation pipeline: removes the last dynamic-interpolation leftovers, fixes a precache batching detail, and extends the P1–P3 optimizations from the home feed and comments to secondary surfaces.

#### Translation Polish
- **Dynamic interpolation fully cleared**: migrated the last 3 multi-line `uiTx('...$...')` calls (danmaku-rule error toast, offline-download "All videos (N)" tab label, current decode format) to parameterized `uiTxP`; a bracket-balanced multi-line scan now reports **0** real dynamic-interpolation calls across `lib/`.
- **Precache worker sizing fix**: `_pumpWorkers()` now sizes the precache-only pool with the precache batch size (8) instead of the visible batch size (6), so no idle worker is spun up.

#### Secondary-Surface Pre-translation
- **Tail-title pre-translation** now also covers search results (all / video / article), creator uploads (only newly loaded pages on load-more), related videos, and dynamics feeds — all on the low-priority precache queue so visible content is never delayed.
- Chinese-keyword searches keep showing the original titles and are skipped; the dynamics feed only pre-translates cache keys that the screen actually requests (plain-text descriptions and titles), never merged placeholder templates.

#### Rich-Text Merge Extended
- **Repost lists and article/opus content** (paragraphs, quotes, headings, bullet lists) now use `RichTextTranslationMerger`: consecutive inline tokens collapse into placeholders, target-language reordering is supported, embedded image grids stay isolated, and code blocks / LaTeX formulas are never translated. Repost author names move to the secondary-visible queue.

#### Docs, Upgrade & Verification
- All 45 language READMEs now describe the current architecture (model tiers & circuit breaker, micro-batch JSON, continuous worker pool with 4-tier queues, isolated danmaku pre-translation pool) and include a `3.12.3` summary.
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- Verification: full `flutter test --no-pub` passes; `dart analyze --fatal-infos` is clean on all touched files; all 45 READMEs audited.
