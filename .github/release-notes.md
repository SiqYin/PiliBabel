### PiliBabel v3.12.2

Comprehensive UI translation scheduler, throughput, cache-hygiene, rich-text merge, and danmaku pipeline overhaul (P0–P3) — eliminating the ~20-second home scroll stall, accelerating built-in translation throughput ~5×, and isolating background danmaku requests from interactive UI translation while keeping existing caches intact.

#### P0 — Core Scheduler Overhaul
- **Periodic revision throttle**: Replaced the 700ms trailing debounce in `_bumpRevisionSoon()` with a true `250ms` periodic `PeriodicEventCoalescer`, so streaming translation results refresh the UI steadily instead of starving until the entire wave finishes.
- **Continuous pipelined worker pool & 4-tier bounded LIFO queues**: Replaced the 20-item `Future.wait` barrier and `_busy` lock with a continuous worker pool (`_pumpWorkers`/`_runWorker`, `_inFlight` dedupe, per-chunk `CancelToken` + independent watchdog). Prioritizes `urgent` ↔ `primaryVisible` (titles/UI, bounded 96, LIFO recency-first) > `secondaryVisible` (`uiTxWide` nicknames, bounded 96) > `precache` (bounded 300, capped at 3 of 10 workers), with debounce tightened from `180ms` to `100ms`.
- **Fast `auto` live-UI routing & instant `2B` rescue**: Tightened built-in UI `receiveTimeout` from `25s` to `10s`, locked `auto` live UI translation to fast `Index-Translate-2B` (manual `9B`/`35B` overrides remain respected), switched background high-tier probes to full-sentence latency (`4s` timeout), and added immediate first-error single-request `2B` fallback across UI, subtitle batch, and image translation.

#### P1 — Built-in Micro-Batch JSON & Feed Prefetch
- **Micro-batch JSON (6 visible / 8 precache)**: Added `parseBuiltinBatchJson` and `_translateBuiltinUiBatch` for the built-in engine, cutting HTTP overhead ~6–8× with partial-slot rescue (only re-translating invalid indices) and seamless 4-way concurrent single-item fallback on malformed output.
- **Feed tail-title pre-translation**: Extended `UiTranslateService.precache` to preserve `UiTextWidth`, and wired below-the-fold & next-page title pre-translation into `RcmdController` (single, merged, and `_prefetchNextPage`) and `HotController`.

#### P2 — Cache Hygiene & Non-Blocking Persist
- **Dynamic interpolation cleanup**: Fixed `uiTxPAsync` to translate templates before filling arguments, and migrated all **201** real dynamic-interpolation `uiTx` calls across the app (login countdown, live audience count, dynamics stats, sliders, dialogs, etc.) to parameterized `uiTxP` (only 2 commented lines and 1 literal `\$` help text remain).
- **Dirty-flagged debounced persistence**: Removed hot-path synchronous full-table `_persist()` calls, replacing them with dirty-flagged `4s` debounced persistence and explicit `flushPersistIfDirty()` on `paused`/`inactive`/`hidden`/`detached` lifecycle transitions.

#### P3 — Rich-Text Merge & Danmaku Pipeline Isolation
- **Merged-segment placeholder translation**: Added pure-Dart `RichTextTranslationMerger` and integrated it into comments (`reply_item_grpc.dart`) and dynamics (`rich_node_panel.dart`). Collapses consecutive inline tokens (emotes, `@mentions`, links, timestamps) into single `{0}`/`{1}` placeholders, supports natural target-language reordering, isolates embedded image grids via `RichBreakSegment`, and safely falls back on placeholder mismatch or literal `{0}` input.
- **Isolated HTTP pools & danmaku throttling**: Physically split `AiChatService` into `interactive` (12-conn) and `background` (6-conn) HTTP stream pools; added global `AsyncSemaphore` concurrency limiting, upfront batch dedupe, and cooldown backoff retries; added cache-only `txCachedOnly` for live danmaku rendering and in-place swapping (never polluting the UI queue); switched lookahead pre-translation to a `3s` stride with full `100ms` bucket scanning, and switched segment ingestion to incremental-only pre-translation.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing AI translation caches carry over untouched.
- **Verification**: `dart analyze --fatal-infos` reports **0 errors / 0 warnings / 0 new infos** on all P0–P3 files; full `flutter test --no-pub` passes **523/523**; all 45 language READMEs synced and audited.
