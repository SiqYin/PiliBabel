## PiliBabel v3.13.26

Fixes subtitle translation collapsing into hallucinated code or infinite repetition loops (for example, a short subtitle cue expanding into `UserManager.getUserById(...)` and repeating `NavControllerNavController...` across the entire video frame).

### What Changed
- **Unified Degeneration & Hallucination Detection (`subtitle_text_quality.dart`)**:
  - Adds `hasRepetitionLoop` to catch glued/periodic substring loops (such as `NavControllerNavController...` and glued non-Latin repeats) as well as dominant repeated long tokens, while sparing laughter, ellipsis, and normal lyrics.
  - Adds `codeHallucinationScore` / `looksLikeCodeHallucination` to reject fabricated code chains when the source cue does not contain code syntax, preserving legitimate programming tutorial subtitles.
  - Adds `hasRunawayLengthExplosion` with separate CJK and non-CJK ceilings to stop unbounded expansions while leaving ample headroom for verbose target languages (German, Vietnamese, Tamil, Shavian, Uyghur Latin, Traditional Mongolian, etc.).
  - Adds `looksDegenerateTranslation` (source-aware) and `looksDegenerateText` (conservative source-free check).
- **Streaming Early-Abort & Context-Free Escalation (`ui_translate_service.dart`)**:
  - Adds `collectGuardedStream` and `_streamChatGuarded` across built-in single-line, built-in batch, and custom API translation streams to cancel runaway or looping streams immediately instead of waiting for server cutoff.
  - Retries degenerate single-line outputs once with a minimal context-free prompt (escalating `Index-Translate-2B` to `Index-Translate-9B` in `auto` mode) and escalates degenerate `2B` batches to `9B` once before per-line fallback; persistently degenerate outputs throw `FormatException` and are never cached or shown.
  - Rejects degenerate slots individually in `parseBuiltinBatchJson` so healthy cues in the same batch are preserved.
  - Extends `looksSelfLooped` and `isStaleTranslation` so legacy looped/degenerate UI and danmaku cache entries are pruned automatically on load.
- **Validation, Cache Re-Verification & Player Safety**:
  - Enforces `looksDegenerateTranslation` inside `SubtitleTranslationOutput._validateLine`.
  - Bumps `SubtitleTextQuality.verifierVersion` from `2` to `3` and checks `looksDegenerateText` in `_storedArtifactIsIntact` and the video player's live VTT update handler so previously cached corrupted subtitle chunks are automatically reopened and re-translated while clean chunks are kept.
  - Keeps `promptRevision = 11` unchanged so valid UI translation caches remain intact.
- **Regression Tests**:
  - Adds coverage for the exact hallucination/loop payload, short code hallucinations, glued non-Latin loops, legitimate coding tutorials, lyrics, verbose languages, selective chunk reopening from `verifierVersion: 2` checkpoints, micro-batch slot rejection, and streaming early-abort.
