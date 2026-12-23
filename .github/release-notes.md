### PiliBabel v3.11.1

**GlossaryMatcher performance overhaul: 7.6× faster index build and 102×–763× faster runtime scanning with 100% matching parity.**

- **2-code-unit prefix-length bitmask index**: Replaces the coarse 1-char bucket `indexOf` scans (which grew to 5,265 forms per bucket on `s`, `「`, `a`, `t`, `c`) with a strict O(N) 2-code-unit prefix + 64-bit length bitmask index across pure ASCII (word-start triggered with end-boundary check before substring allocation), non-ASCII/mixed, single-char CJK, fragment fallback, and game-signal tables.
- **Single-pass scanning**: Merges `detectActiveGames()` and `promptHints()` into one `_scanLine()` pass per text, eliminating 2×–3× redundant bucket scans on titles, long comments, subtitles, and danmaku batches (including `sharedBatchContext: true`).
- **O(1) BMP normalization & zero-allocation hot paths**: Exposes `hantToHansTable` from `app_language.dart` to build a 128 KB `Uint16List(0x10000)` lookup table; rewrites `normalizeForm()` (zero-RegExp, returns the original string when already normalized) and `_normalizeWithMap()`; adds a zero-allocation single-candidate fast path in `resolve()`; drops ~360,000 temporary `Set` allocations during `_build()`.
- **Cache preserved**: `promptRevision` stays at `11`, so upgrading users keep their existing translation cache.
- **Measured Dart VM benchmarks (same real 34,684-term glossary)**:
  - Index build `_build()` (3-run avg): `1,985.8 ms` → **`259.8 ms`** (**7.6× faster**, warm `168.6 ms`)
  - Exact lookup × 5,000: `64.40 ms` → **`1.84 ms`** (**35.0× faster**)
  - 16 UI feed titles (1-by-1 / batch): `128.44 / 128.26 ms` → **`0.55 / 0.38 ms`** (**233× / 338× faster**)
  - 16 mixed English/game titles (1-by-1): `1,391.95 ms` → **`2.11 ms`** (**660× faster**)
  - 10 long 500-char mixed comments: `4,401.28 ms` → **`5.77 ms`** (**763× faster**)
  - 20 subtitle lines (batch / 1-by-1): `36.18 / 51.03 ms` → **`0.17 / 0.50 ms`** (**213× / 102× faster**)
  - 200 danmaku pre-translation (10 chunks): `375.23 ms` → **`0.75 ms`** (**500× faster**)
  - Matching parity verified identical (`HINTS_UI16`: `11/16`, `1,072` chars; `HINTS_SUB20`: `16` lines, `325` chars).
- **Verification**: `flutter analyze --no-pub` reports 0 errors (0 issues in modified files); full `flutter test --no-pub` passes **318/318** (+3 regression tests); all 45 README consistency and script-hygiene checks pass.
