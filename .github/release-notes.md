### PiliBabel v3.13.5

Adds on-demand **Latin Uyghur (`ug-Latn`, ULY 2008)**, converts **Traditional Mongolian (`mn-Mong`, lexicon + `Noto Sans Mongolian` font)** into an on-demand download pack (~689 KB smaller installers), and rolls out **Frosted Glass Batch 1–2** (design foundation + core navigation & primary pages across Android, Windows, and Linux).

#### What's New
- **On-Demand Latin Uyghur (`ug-Latn`, ULY 2008)**:
  - Adds `Uyghurche (Latin)` (`ug-Latn`) directly beneath Traditional Uyghur (`ug`) with LTR non-mirrored layout and proper ULY capitalization (`é→É`, `ö→Ö`, `ü→Ü`), preserving `{0}` placeholders, URLs, and technical acronyms (`Bilibili`, `AI`, `VIP`, `UID`, etc.).
  - Ships zero pre-bundled mapping tables: only a lightweight rule interpreter lives in the app while the full `uey_to_uly_pack.json.gz` pack (`1,573 bytes`, SHA-256 verified) downloads on demand.
- **On-Demand Traditional Mongolian (`mn-Mong`) Lexicon + Font**:
  - Moves both `cyrl_to_mong_lexicon.json.gz` (`353 KB`) and `NotoSansMongolian-Regular.ttf` (`328 KB`) out of pre-bundled assets into a single `mn_mong_pack.zip` pack (`469,114 bytes`, SHA-256 verified), saving ~689 KB from every build and loading the font dynamically via `FontLoader`.
- **Zero-Confirm Smooth-Progress Downloader & Bottom Delete Manager**:
  - Tapping `ug-Latn` or `mn-Mong` without a local pack immediately opens a frosted-glass download dialog with a smoothly animated progress bar, percentage readout, multi-CDN fallback, and SHA-256 verification (canceling or failing preserves the previous language).
  - Adds an **Offline Transliterator Manager** card at the bottom of AI Translation settings: each pack can be deleted **only when its language is not currently active**; deleting unloads memory state and forces re-download on switch-back.
- **Frosted Glass Batch 1–2 (Foundation + Core Navigation & Primary Pages)**:
  - Adds `GlassSurface`, `GlassTier` (`subtle` / `standard` / `elevated`), `GlassOverlayScope`, 3 intensity presets (`subtle` / `standard` / `rich`), pure-black OLED contrast tuning, `SimpleScaffold.extendBodyBehindAppBar`, and `RefreshIndicator.edgeOffset`.
  - Applies `BackdropGroup` + `BackdropFilter.grouped` (single blur pass for Skia efficiency) across `FloatingNavigationBar`, `BubbleTabBar`, `HomePage` (portrait, phone landscape, tablet, desktop) + all 5 tabs, fallback sidebar, `DynamicsPage`, `MinePage`, `SearchPage`, and `MemberPage`. *(Batch 3–5 overlays, secondary pages, and media immersion will follow in `v3.13.6`.)*

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
- **Note**: Transliterator packs are served from `packs/transliterators/v1/` on `main` via multi-CDN mirrors.
