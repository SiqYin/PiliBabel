> **Statement:** Distributing PiliBabel installers without permission is an infringement. Please download only from the official [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Full statement: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Logo: an abstract, avant-garde spiraling Tower of Babel — five razor-tapered white crescents twisting upward in rhythm, symbolizing diverse languages converging beyond barriers.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>A third-party Bilibili client with AI-powered translation.</b></p>
    <p>Babel — tearing down the language barrier, so everyone can enjoy bilibili in their own language.</p>
    <p>Unifies bilibili's official 151-language inventory with 7 more it does not cover - Traditional Chinese, Simplified and Traditional Wu, Taiwan Hokkien, Zhuang, and Tâi-gí.</p>
    <p>Translation works out of the box on bilibili's own free model — no API key required.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><b>English</b> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Home" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dynamics" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Me" />
</div>

<br/>

> **Disclaimer.** PiliBabel is an **unofficial, open-source, third-party** client. It is **not affiliated with, endorsed by, or sponsored by** bilibili / bilibili Inc. Every API is gathered from the official public endpoints; **no paid content is unlocked or cracked**. Please read the full [Disclaimer](#disclaimer) and [License](#license) sections.

## What is PiliBabel?

PiliBabel is an **independent third-party fork built on top of [PiliNara](https://github.com/Starfallan/PiliNara)**, and it inherits everything PiliNara inherits:

```
bilibili (official public API)
        ▲
   PiliPala / PiliPalaX        — the original project
        ▲
   PiliPlus                    — active fork
        ▲
   PiliNara                    — fork of PiliPlus (personal tweaks)
        ▲
   PiliBabel  ← you are here   — fork of PiliNara
```

PiliBabel keeps **every feature of PiliNara / PiliPlus** (see the [inherited feature log](#inherited-feature-log-from-pilinara--piliplus) near the bottom) and adds **two headline capabilities the upstream clients do not have**:

> **AI interface & content translation** — the whole app (UI labels, video titles, UP names, comments, dynamics, feed, and even live danmaku) is rendered in the language **you** choose.

And since 1.0 it does so **out of the box**: the translation model is **built in**. bilibili open-sourced its own translation model family, [Index-Translate](https://github.com/bilibili/Index-Translate), and serves it from a free public endpoint. PiliBabel ships pointed at it, so translation works the moment you install the app — no sign-up, no key, no bill. If you would rather use your own model, the own-API path is still there, one tap away.

> **Headphone audio that actually stays in sync** — with Bluetooth or wired headphones, the sound no longer trails the picture. The official app gets this right; PiliNara and PiliPlus do not, out of the box. PiliBabel now asks mpv for **AudioTrack** first, which *measures* the audio output latency the same way the official client does, instead of **OpenSL ES**, which only *estimates* it.

## Key features

- **Headphone audio in sync.** The player now uses mpv's **AudioTrack** backend by default (order `audiotrack,aaudio,opensles`) instead of **OpenSL ES**. AudioTrack reports a *measured* output latency — it reads the played-out frame count and the device presentation timestamp — which is exactly how the official bilibili app and Android's own `MediaSync` keep picture and sound together. OpenSL ES only *estimates* it, so on Bluetooth headphones the audio clock drifted and the picture was shown early. In testing, the lag is essentially gone. Reorder it any time in Settings → Video → Audio output device.

- **AI translation, everywhere.** Navigation tabs, video cards, detail pages, comments, dynamics, and the Mine / Favorites / History / Messages / Search surfaces — a global sweep covers **~1,650+ UI strings**, plus dynamic content (titles, author names, action counts).
- **Two engines, one switch.** *Built-in* (default) uses bilibili's official **Index-Translate** free endpoint (`Auto / 2B / 9B / 35B` tiers; `Auto` routes live UI to fast `Index-Translate-2B` with a session circuit breaker and instant `2B` rescue) — nothing to configure. *Own API* keeps the previous behaviour: point it at any OpenAI-compatible `/chat/completions` endpoint with your own base URL / key / model. The AI video-summary feature and the AI translation feature still have **completely independent** endpoints and settings, both living under one **"AI features"** page.
- **One language list, both engines.** The target-language list is not split by engine — the same list is offered whichever engine you pick. It unifies the **151 languages** of bilibili's official model with **7 more it does not cover** — Traditional Chinese, Simplified and Traditional Wu, Taiwan Hokkien, Zhuang, and Tâi-gí. Regional and script variants are kept **separate entries** rather than folded together — Moroccan / Egyptian / Najdi / Levantine Arabic are each their own choice, as are Cyrillic-vs-Latin Serbian, Uzbek and Urdu.
- **Honest about coverage.** Languages inside the official inventory are covered by bilibili's model. The handful outside it — Traditional Chinese, Simplified and Traditional Wu, Taiwan Hokkien, Zhuang and Tâi-gí — still appear in the list, marked as such, so you know at a glance that a better result may need your own model.
- **Translate once, then it's fixed.** Each source string is translated **exactly once**; the result is persisted locally and **never re-translated** when you reopen a screen — the same principle as the official client, for stable, predictable translations.
- **Per-comment Original ⇄ Translation toggle** (a small icon, not a Chinese word). `@mentions / [emoji] / #topics# / links` are preserved as tokens, and **comments containing hyperlinks still translate while keeping the link clickable**.
- **Danmaku (弹幕) translation** — an independent toggle in the player's top-right control row, **off by default** and gated behind a confirmation whose own text is translated. Once enabled, danmaku ahead of the playhead are pre-translated in **~15-second batches** (seeking to the middle is handled correctly, not from the start), so the translation is usually ready by the time it scrolls in.
- **Thinking-mode switch** (`enable_thinking`) for quality-vs-speed, plus **"test translation"** and **clear-cache** buttons in settings.
- **Fast language switching**: batched requests with limited concurrency against a persistent cache; switching language force-rebuilds the current screen once, so you are not left staring at untranslated text. Turning AI translation off reverts the whole UI to the original text and issues no requests at all.
- **First-launch onboarding.** The first time you open the app, an English dialog offers to turn translation on. Accepting it enables translation, selects the built-in model, opens the AI settings page and immediately asks which language you want — so a new user goes from install to translated app in two taps.
- **A glossary for the games and franchises you actually watch.** 20 tables cover Genshin Impact, Honkai: Star Rail, Zenless Zone Zero, Wuthering Waves, Honkai Impact 3rd, Arknights, Blue Archive, NIKKE, Umamusume, BanG Dream!, Reverse: 1999, Neverness to Everness, hololive, NIJISANJI and THE iDOLM@STER, Silver Palace, Petit Planet, Honkai: Nexus Anima, Azur Promilia, Ananta — five languages each, 34,600+ embedded terms. Short names, multi-part names and terms buried inside a sentence all resolve to the official translation, and every table has its own switch so you can turn off works you do not watch.
- **Official AI voice-over that follows the interface language.** When a video carries bilibili's own AI-dubbed track and one of them matches your interface language, it is selected automatically; otherwise playback stays on the original audio.
- **Search speaks your language too.** "Everyone is searching" and "Search discoveries" are translated, and each trending keyword gets two lines so a translated phrase is not cut off.
- **The update dialog is readable.** Release notes arrive as GitHub Markdown; the app strips the formatting so you read plain sentences, and translates them at the highest priority so the dialog never opens in Chinese.
- **Playback that works worldwide.** PiliBabel selects the overseas edge (global **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`) that bilibili's geo-routed `playurl` already offers instead of pinning you to a mainland (Aliyun/Shenzhen) node — so users outside mainland China no longer stall ("audio keeps playing, video freezes"). You can still pin a CDN manually in Settings.
- **A "Theme & Colour" page, Material You style.** Light / dark / follow-system are chosen from **three live preview cards** — each one renders a miniature of the real interface in the exact colours that mode would apply (the "follow system" card is split diagonally, light over dark). Below them: **dynamic colour** (taken from the system wallpaper where the device supports it), **high-contrast dark** (true-black surfaces, easier on the eyes at night) and **always-dark player**. The colour half keeps the full FlexScheme palette — **19 seed colours** plus a separate **"palette style"** that decides how every container colour is derived from the seed, independently of which seed you pick.
- **LXGW WenKai ships with the app.** The **LXGW WenKai (霞鹜文楷)** typeface is **bundled and set as the default** — a warm, highly legible Chinese font you have the moment you install, instead of hunting for one in a picker. It applies to the whole interface *and* to danmaku. You can still switch back to the system font, pick any installed system font, or import your own `.ttf` / `.otf` / `.ttc`; a font you had explicitly chosen before is kept across the upgrade. Weight and size stay adjustable as before.

## Offline audio caching & download-to-local (unique to PiliBabel)

Two capabilities upstream PiliNara / PiliPlus don't have — both aimed at actually owning your media offline.

### Cache audio (audio-only offline cache)

- **The track, not the video.** A *Cache audio* entry sits right below *Cache video* in the video page menu, plus a dedicated cache-audio button in the top bar of the listen-video page.
- **Pick the quality tier.** Hi-Res lossless, Dolby Atmos, 192K, 132K or 64K — the same preset list the video quality picker uses.
- **Original container, no transcoding.** The file is written exactly as the CDN serves it: `m4a`, `mp3`, `flac`, `wav`, `aac` or `ogg`.
- **Its own module.** The cache page is split into *Cached videos* / *Cached audio* and remembers which module you were on last time.
- Tapping a cached audio item opens the audio player straight away; items delete one by one or in bulk.

### Download to local folder

- **Its own menu entry.** *Download to local folder* is a separate entry in the video page menu, right under *Cache audio* — caching inside the app and saving to a folder are two different actions.
- **Download video or download audio.** The entry first asks which one, then asks for the quality tier (video quality / audio quality picker).
- **Your folder, your rules.** Pick any folder through the system file manager (Settings → *Download to local folder*), and change or clear it whenever you want. If you haven't picked one yet, the folder picker opens on the spot.
- **Directly playable files.** Video is fetched as a single muxed stream (`fnval=1`), so what lands on disk is a plain MP4 you can hand to any player — no sidecar streams to stitch together.
- **Audio keeps its original format** — no transcoding, exactly like the in-app cache.
- Files are named after the video title and never overwrite an existing download.

## The two translation engines

| | Built-in (default) | Own API |
|---|---|---|
| Model | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | anything OpenAI-compatible |
| Endpoint | `index-translate.bilibili.com/v1` | your base URL |
| API key | **not needed** | yours |
| Cost | free | whatever your provider charges |
| Requests | micro-batch JSON (6 visible / 8 precache) + 4-way fallback | batched (≤ 16 per request) |
| Extra languages | — | any language your model knows |

**Micro-batching on the built-in engine.** Index-Translate works best with concise translation prompts, so PiliBabel sends small JSON micro-batches (6 visible / 8 precache strings per request) to cut HTTP round-trips ~6–8×. If a batch reply is malformed, only invalid slots are re-translated and the request falls back seamlessly to 4-way concurrent single-item calls. In `Auto` mode, live UI requests go straight to fast `Index-Translate-2B` with immediate `2B` rescue on transient errors or timeouts.

**Upgrading from 0.3.x.** Your own API settings — base URL, key and model — are **left exactly as you configured them**. The engine selection simply defaults to the built-in model, so on first launch after upgrading you will be on bilibili's free model; open *Settings → AI → AI features → translation engine* and switch back to *Own API* to return to your previous setup instantly.

## How the AI interface translation works (technical)

The repository has **no i18n / ARB resource layer** — UI strings are hard-coded Chinese. Rather than rewriting every widget, PiliBabel adds a thin translation layer on top:

1. **A global lookup wrapper.** `lib/services/ui_translate/` exposes a top-level `uiTx(String src)`. Widget text that used to be `Text('中文')` becomes `Text(uiTx('中文'))`. A scripted **codemod** applied this across the project (`tool/ui_translate_*.py`) — about **223 files / ~1,650+ strings** — automatically dropping the now-invalid `const` keyword where required (including generics such as `const X<T>(...)` and dotted names such as `const Positioned.fill(...)`, and converting `static const` list/map declarations to `static final`).
2. **A `GetxService` core** (`ui_translate_service.dart`):
   - a persistent **source → translation** cache (backed by GetStorage), so every string is translated once and reused forever;
   - `tx()` reads an `RxInt revision` first, then decides: if disabled → return the original; if the target is **Simplified Chinese (`zh-CN`)**, return the original without an API request (Bilibili's source content is overwhelmingly Simplified Chinese). Every other target — including Traditional Chinese, Cantonese, Wu/Shanghainese, and Hokkien/Min Nan — goes through the configured engine; Chinese-family membership alone does not skip translation. Then serve from cache or **enqueue**;
   - enqueued strings are flushed by a **continuous pipelined worker pool** across 4-tier bounded LIFO queues (`urgent` ↔ `primaryVisible` max 96 > `secondaryVisible` nicknames max 96 > `precache` max 300, capped at 3 workers) with a `250ms` periodic revision throttle and `4s` dirty-flagged persistence plus background lifecycle flush. Batch size and concurrency follow the engine: **6 visible / 8 precache** micro-batches on built-in, **≤ 16 with ≤ 10 in flight** on your own API.
3. **Engine resolution.** `TranslateProvider` (`builtin` / `custom`) decides which URL, key and model the transport uses; both engines otherwise share one code path and one language list, so switching engines is a single setting and never a different feature set.
4. **The transport** reuses the same verified **streaming** channel as AI video summary — `AiChatService.streamChat` → `{base}/chat/completions` with `stream: true` (compatible with gateways that only support streaming) — extended so translation can use its **own** `apiUrl` / `apiKey` / `model` and an `enable_thinking` flag. The change is **backward-compatible**, so video summary keeps working unchanged.
5. **Interpolated sentences** use `uiTxP(template, args)`: a whole sentence with `{0}`/`{1}` placeholders is translated as one stable key (the prompt asks the model to keep the placeholders), then the values are substituted back — so `"共 {0} 条"`-style strings translate without mangling the dynamic parts.
6. **Language table** (`app_language.dart`): each `AppLanguage` carries a display autonym, a `toModel` prompt string that encodes script/region conventions, and a flag for whether bilibili's official inventory covers it. Script rules (Simplified vs Traditional, and the dialect-consistency instructions) reach the model only through the prompt, and a deterministic normalisation pass on the client fixes stray glyphs afterwards.
7. **Comments** go through `uiTxComment(text, id)`, keeping `@ / [emoji] / #topic# / link` as intact tokens; rich-text spans that carry links are translated while the link recognizer is preserved, and a per-comment id set drives the Original ⇄ Translation toggle.
8. **Danmaku** (`danmaku/view.dart`): when its toggle is on, lookahead pre-translation walks `[playhead, playhead + 15s]` in `3s` strides with full `100ms` bucket scanning on an isolated background HTTP pool (`6` connections, semaphore-limited); live danmaku renders via read-only synchronous `txCachedOnly` cache lookup without ever polluting the interactive UI queue.
9. **Storage keys**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Settings UI**: a single first-level "AI features" page (`lib/pages/setting/ui_translate/`) with independent blocks for AI video summary and AI translation.

**Worldwide CDN (`VideoUtils.getCdnUrl`).** Stream URLs are signed, and rewriting a URL's host gets it rejected with 403 — so playback never rewrites hosts. PiliBabel returns the geo-routed URL bilibili hands the client's IP, and when the candidate list already contains an overseas edge (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`) that one is preferred. Downloads, where a host swap is safe, additionally prefer the global Akamai edge and rotate to the next signed candidate when a line stalls or rejects a resume. Raw `/v/resource` P2P links still fall back to the existing relay to avoid 404s.

**Design trade-offs / known limits.** Because strings are wrapped in place rather than extracted into resources, a few non-`Text` string parameters and some rich-text spans are still being filled in incrementally. Strings that double as **logic keys** (compared with `==`, used as tab names such as `简介`, or enum labels used in switches) are deliberately **not** blanket-wrapped, to avoid breaking behaviour. Danmaku translation is best-effort on a scrolling canvas — under extremely dense danmaku you may briefly see the original before the translation arrives. Translation needs network; without one, non-Chinese targets simply do not take effect. The built-in endpoint is a free public service run by bilibili — if it is ever rate-limited or unavailable, the app tells you so and you can switch to your own API.

## Build & verify

The app is built with a patched Flutter SDK plus patched `material_ui` / `cupertino_ui` packages via `lib/scripts/patch.ps1` and `lib/scripts/build.ps1` (exactly like PiliNara / PiliPlus). GitHub Actions produces a **debug APK** on every push (`.github/workflows/ui-translate-debug.yml`), and **publishing a tag `v*` auto-builds & releases Android, Windows and Linux** artifacts (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Platforms
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

PiliBabel ships **Android (APK), Windows and Linux** builds from Releases; iOS/Pad aren't packaged in this fork yet.

<br/>

## Download

Grab a build from **Releases**, or clone the repo and build it locally.

### Arch Linux

Thanks to [@nlsdt](https://github.com/nlsdt) for packaging (the PiliNara recipe carries over to PiliBabel).

```bash
sudo pacman -S pilinara      # via the Arch Linux CN repository
paru -S pilinara-bin         # or via AUR: pilinara-bin (prebuilt) / pilinara (source)
```

<br/>

## Changelog: 2.6.x → 3.13.31

Summary of version milestones. Itemised history lives in `CHANGELOG.md`.

- **2.6.x–3.8.x** — Offline audio caching & local downloads, overseas CDN & gRPC foundation, adaptive playback, multi-language game/VTuber glossary, realtime AI subtitle & batch danmaku translation, and RTL interface mirroring.
- **3.9.x–3.10.21** — Upstream PiliNara sync, cross-script Simplified/Traditional live search, follow-system language, decoupled listen-only audio, fullscreen layout editor, threaded comments, local watch history, offline Traditional Mongolian (`mn-Mong`) with subsetted font, and frameless window dragging.
- **3.10.22–3.10.35** — PiliNara 2.2.1 & PiliPlus sync (portable `PiliBabelData`, two-finger double-tap danmaku, SponsorBlock `bsb.prts.cc`, list-editor filter, skip control), non-stalling subtitle fallback, BV-only video IDs, translated copy actions, and `GlossaryMatcher` overhaul (multi-candidate disambiguation, 2-char proper nouns, Ruby/Wiki cleanup, search reverse-lookup, danmaku title context).
- **3.11.0** — Refines glossary matching (Traditional→Simplified source normalization, +64 everyday-word guards, shared single-video subtitle/danmaku context, video title context for subtitles) and completes a 3-tier authoritative multilingual glossary expansion (+8,818 fields, +5,685 full 5-language entries to 31,014 / 34,663 across 20 games; 34,684 embedded terms including `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100%, `bd` 100%, `zzz`, and `imas`/`holo`/`niji`).
- **3.11.1** — Overhauls `GlossaryMatcher` performance with a 2-code-unit prefix-length bitmask index, single-pass context/term scanning, O(1) BMP Traditional→Simplified lookup, and zero-allocation hot paths (index build 7.6× faster at ~260 ms, exact lookup 35× faster, UI/EN/subtitle/danmaku scanning 102×–660× faster, and 500-char comments 763× faster at 5.8 ms while keeping 100% matching parity and warm cache).
- **3.11.2** — Fixes slow and failing built-in translations with a model tier selector (`Auto / 2B / 9B / 35B`) and session circuit breaker (defaults to fast `Index-Translate-2B`, probes `35B/9B` asynchronously, auto-falls back on transient 504/timeout), isolated low-priority precache queue with windowed flushing, real `CancelToken` watchdog (`25s/75s`), cooldown backoff retries (`2s→300s`), shared Keep-Alive connection pool, and `4`-way concurrent subtitle fallback (20-item flush `1.07s` / `0.49s` avg warm, 20-line subtitle batch `3.50s`, cache kept).
- **3.11.3** — Fixes the sleep timer showing three `0 min` entries (placeholder validation, cache self-healing, and pinned duration templates) and clipped bottom buttons (`Wrap` layout); upgrades the player's bottom-right **Audio Track** switcher (voice-over icon + label, active highlight, checkmarks, position-preserving switch) and replaces the *Settings → AI Translation* toggle with a 2-option default selector (*Follow App Language* / *Original Audio*, cache kept).
- **3.11.4** — Upstream PiliNara/PiliPlus sync: danmaku merge perf overhaul (inverted index, columnar IPC, shared Worker, offline decode), in-app PiP lifecycle & refcount cleanup, AI assistant multi-P context & cross-P timestamp jump, auto token refresh & Geetest4 verification, SponsorBlock AIGC categories/node list/ms skip, searchable picker, hot-page throttling, live-room TCP guard/long-press like/copy, CDN & volume-boost fixes, and desktop build fixes (cache kept).
- **3.11.5** — Emergency hotfix fixing a cold-start white screen caused by `LoginAccountAdapter` writing a mismatched Hive field count (`writeByte(6)` → `writeByte(5)`), adding lossless `account.hive` self-healing and strict pre-release update filtering (cache kept).
- **3.12.0** — Major Material You (M3 Expressive) + Bubble UI & global motion overhaul (keeping full Material You palette & all features): default-on floating bubble bottom bar with parabolic "invisible wall" bounce collapse/expand, unified single-layer 1:1 morph & pixel-locked normalized-index active indicator, *Settings → Layout Style & Motion* (PiliBabel vs PiliPlus Classic, Full/Reduced/Off, live preview) + first-install low-spec auto-Reduced bubble prompt, full-app translated-text expansion linked to `Pref.videoTitleFull` & truncation fixes, cross-platform phone/tablet/desktop sidebar & responsive adaptation, and `LoginAccountAdapter` recovery + home search bar fix (cache kept).
- **3.12.1** — Fixes update-checker reliability & race conditions: adds `?per_page=10` (cuts payload to ~26 KB gzip) and `10s` Dio timeout, prevents the 10s startup retry from dismissing an active update dialog (with in-flight dedupe), adds a zero-rate-limit `/releases/latest` redirect fallback on `HTTP 403/429`, lowers foreground throttle to `15 min`, and adds SemVer pre-release ordering (cache kept).
- **3.12.2** — Comprehensive UI translation scheduler, throughput, cache-hygiene, rich-text merge, and danmaku pipeline overhaul (P0–P3): `250ms` periodic throttle, continuous worker pool with 4-tier bounded LIFO queues (titles/UI > UP nicknames > precache capped at 3), fast `Index-Translate-2B` live UI (`10s` timeout, `4s` full-sentence probe, instant `2B` rescue), built-in micro-batch JSON (6/8 per request) with fallback, tail/next-page title pre-translation in `RcmdController` and `HotController`, all 201 dynamic `uiTx` calls migrated to `uiTxP`, dirty-flagged `4s` debounced + background persist, `RichTextTranslationMerger` placeholder merging for comments/dynamics, isolated `interactive` (12) vs `background` (6) HTTP pools, `AsyncSemaphore` limiting, `txCachedOnly` live danmaku lookup, `3s`-stride lookahead, and incremental segment pre-translation (cache kept).
- **3.12.3** — Completes remaining translation polish and extends P1–P3 optimizations to secondary surfaces: migrates the last 3 multi-line dynamic-interpolation `uiTx` calls to `uiTxP` (0 left across `lib/`), fixes `_pumpWorkers()` to use `_effectivePrecacheBatchSize`, adds low-priority tail-title pre-translation to search results (`all`/`video`/`article`), creator uploads, related videos, and dynamics feeds (preserving source-language search and exact cache keys), extends `RichTextTranslationMerger` to repost lists and opus articles/quotes/headings/lists (code blocks and LaTeX untouched), and refreshes the technical architecture docs across all 45 READMEs (`promptRevision = 11` preserved).
- **3.12.4** — UI polish, smoother transitions, and zero-whitelist dual-layer Android Dynamic Island / Live Updates: removes the legacy bottom `NavigationBar` remnant in Theme & Color; keeps `PiliBabel ↔ PiliPlus` style switching silky smooth with `BubbleSegmentedControl(alwaysAnimate: true)`, deferred full-app theme apply, and `AnimatedContainer` card morphing; replaces the confusing Layout & Motion icon with `Icons.dashboard_customize_outlined` (and `Icons.animation_rounded` inside); adds zero-latency home pull-to-refresh bubble-pop & old-cards-glide-down animations (`EntranceStyle.bubblePop` / `shiftDown`); completely refactors the poor-network quality-downgrade prompt into a unified Material You floating bubble with optional blur, spring enter/exit, pill CTAs, and 10s countdown bar; adds zero-whitelist dual-layer Android Live Updates (`MediaSession` metadata/WebP-to-JPG cover/speed sync across Samsung Now Bar, OPPO Fluid Cloud, Xiaomi Super Island, Honor Magic Capsule & Pixel + Android 16+ native `Notification.ProgressStyle` for downloads and background subtitle translation with automatic fallback and a new Android toggle; `promptRevision = 11` preserved).
- **3.12.5** — Unified AI Video Summary (Option A): merges Bilibili's official free AI summary (`/x/web-interface/view/conclusion/get`) and custom OpenAI-compatible AI Chat into one default-on video `AI` entry with a smooth `BubbleSegmentedControl` mode switcher (`Official Summary` / `AI Chat`), auto-defaults to the free official summary when no custom API is configured, translates `summary`/`title`/`content` via `uiTx`, adds safe timestamp seeking, copy/refresh actions, onboarding cards for login and optional custom API setup, and consolidates Settings into one clear `AI Video Summary` entry (`promptRevision = 11` preserved).
- **3.13.0** — Full brand icon overhaul (`C5-5D`): replaces the legacy tower and green `P` icons across every platform with a new pure-white, 5-tier sharp crescent-spiral Tower of Babel on the signature `#000000 → #3A6DA2` gradient — covering desktop/mobile launcher icons, Android adaptive vector & monochrome status-bar/Live Updates icon, Android/iOS splash screens, Windows `.ico`, macOS/Linux tray & package icons, in-app Dynamics "All" avatar, About page, Save/Share badge, and all 45 READMEs (`promptRevision = 11` preserved).
- **3.13.1** — Replaces the home-feed full-card "Last seen here, tap to refresh" gap with a slim horizontal bubble divider (`RcmdLastSeenDivider` via `SliverMainAxisGroup`) with reactive `uiTx` translation and prewarming, and updates all 9 showcase screenshots across EN/ZH/JA (`promptRevision = 11` preserved).
- **3.13.2** — Adds spectrum-based Auto Color Rotation (default ON, cold launch & resume, 1–100 cycle steps, optional Never Repeat loop, and swatch re-tap origin reset) and unifies the wide-screen PiliBabel UI across Android tablets, Windows, and Linux with top-row circular action bubbles, a centered dynamic-width bottom floating bubble bar, 6-column feeds, and desktop mouse-wheel parabolic hide/expand (`promptRevision = 11` preserved).
- **3.13.3** — Refines wide-screen top-left circular button alignment and centers the message bell badge across Android tablets, Windows, and Linux; speeds up tablet and desktop cold-start home feeds via in-flight prefetch reuse, parallel wide-screen first-page loading, and lazy Windows WebView2 init; eliminates lag during simultaneous Theme/Dynamic Color toggles and app-wide multi-animation transitions (`AppTransitionScheduler`, Frame-0 switches, `RepaintBoundary` isolation); and accelerates subtitle & danmaku translation with fast-lane `2B` routing, 8-cue playhead micro-chunks, partial JSON rescue, and interactive connection-pool priority (`promptRevision = 11` preserved).
- **3.13.4** — Fixes UP profile tab translation collisions (`'主页'` / `'动态'` / `'投稿'` pinned across 10 languages, plus reactive `MemberPage` tabs & `UserInfoCard`); wires audited untranslated strings from recent releases into AI translation across 17+ files; adds full Android phone landscape adaptation (`AppLayoutMetrics`, default-on migration, compact `52px` floating bar & `36px` top row, side-by-side Mine header, left-fixed Dynamics UP strip); and synchronizes top-bar search/bell/avatar parabolic collapse & expand with the bottom floating bubble across Android phone/tablet, Windows, and Linux (`promptRevision = 11` preserved).
- **3.13.5** — Adds on-demand Latin Uyghur (`ug-Latn`, ULY 2008, LTR non-mirrored UI with proper capitalization) and converts Traditional Mongolian (`mn-Mong`, lexicon + `Noto Sans Mongolian` font, ~689 KB saved from installers) to on-demand download packs with zero-confirm smooth-progress dialogs, multi-CDN SHA-256 verification, and a bottom manager card to delete inactive packs; also rolls out Frosted Glass Batch 1–2 (`GlassSurface`, `GlassTier`, 3 intensity presets, OLED adaptation, `SimpleScaffold.extendBodyBehindAppBar`, `BackdropGroup` across Home/all 5 tabs, floating bottom bar, fallback sidebar, Dynamics, Mine, Search, and Member pages; `promptRevision = 11` preserved).
- **3.13.6** — Completes Frosted Glass Batch 3–5 across overlays (`GlassAppBar`, intensity-scaled dialogs/bottom sheets, toasts, popups, segmented controls), secondary & settings pages (with `extendBodyBehindAppBar` and calibrated top insets), and media immersion (cinema `AppBarAni` HUD that skips `BackdropFilter` when hidden, unified `QualityDowngradeBubble`, ambient-blur `AudioPage`, and capsule `GalleryViewer` indicator; `promptRevision = 11` preserved).
- **3.13.7** — Upgrades the home top bar to a 3-stage shrink → center-merge → scale-down morph echoing the bottom bubble (exact reverse on expand), overhauls frosted glass to be genuinely translucent so underlying colors shine clearly through (lower fill alpha, higher sigma, luminous borders across nav bar/toasts/menus/HUD), and adds on-demand English (Shavian alphabet, `en-Shaw`) powered by a pure-Dart `shavian-transliteratar v0.2.0` port with dynamically loaded `Noto Sans Shavian` font (`en_shaw_pack.zip`, SHA-256 verified, bottom delete manager; `promptRevision = 11` preserved).
- **3.13.8** — Fixes a critical regression where the search box vanished and typed input became invisible on `SearchPage` (migrating to `GlassAppBar` with bounded height inside `SimpleScaffold` plus explicit text/hint styling), and completely overhauls the home top bar collapse/expand animation into a silky-smooth C¹/C²-continuous overlapping choreography (symmetric inward shrink with zero reversal, zero avatar double-jerk, invariant widget tree, `RepaintBoundary` caching, persistent `Visibility` mount, and instant wide-screen glide; `promptRevision = 11` preserved).
- **3.13.9** — Unifies the home top bar collapse/expand into a single continuous simultaneous motion (within the full `540/580ms` window: the search pill shrinks smoothly with `easeInOutSine` while notification and avatar stay snugly attached to its right edge and glide diagonally up-left together, scaling down and lifting as one; exact reverse on expand), and fixes the invisible empty-input cursor bug on `SearchPage` caused by Hero cloning the `TextField` during route flight (static `flightShuttleBuilder` + deferred post-transition focus + explicit cursor styling; `promptRevision = 11` preserved).
- **3.13.10** — Removes the outer white glass ring from the logged-in home avatar so it matches the exact circular area of the adjacent notification button across portrait (`42×42`), tablet/desktop (`38×38`), and phone landscape (`36×36`), and speeds up the unified home top bar animation (`280/300ms`, reduced `150/165ms`) so both collapse and expand finish earlier than the bottom 3-button bubble (`360/390ms`; `promptRevision = 11` preserved).
- **3.13.11** — Adds the bottom bubble's asymmetric parabolic gravity curve to the home top bar across all platforms and orientations (Windows, Linux, Android tablet, phone portrait & landscape; `280/300ms`), upgrades frosted glass to 3rd-gen ultra-transparent crystal glass (`0.10–0.22` alpha, luminous cut-glass rims, lighter nav/toast/tab/HUD tints), and confirms identical rendered diameters for the logged-in avatar and notification button (`42/38/36`; `promptRevision = 11` preserved).
- **3.13.12** — Completes a global frosted-glass boundary audit reverting all originally transparent overlays (video player top/bottom `AppBarAni` HUD bars, `GalleryViewer` indicator, `AudioPage` controls & backdrop, `DynamicsPage` top bar slab, `MinePage` header slab, and `showExpressiveDialog` barrier blur) back to transparent so content is never obstructed, while keeping crystal glass strictly on originally solid surfaces. Also restores native Android phone landscape behavior (auto-fullscreen on rotation instead of tablet split-screen on `VideoDetailPageV` and `LiveRoomPage`) via a one-time `Pref.horizontalScreen` rollback, keeping scoped phone landscape rotation only for previously portrait-only browse pages (`promptRevision = 11` preserved).
- **3.13.13** — Fixes Android phone browse-page landscape rotation (Home, Dynamics, Mine) across 5 interlocking orientation-lock leaks (`defaultBrowseOrientationMode` no longer gated by `DeviceUtils.isTablet`, `PlPlayerController._onOrientationChanged` ignores sensors outside player pages/fullscreen, `resetScreenRotation()` restores browse rotation when no player is active, immediate `didPop`/`didPushNext`/`didPopNext` scope lifecycle on `VideoDetailPageV` & `LiveRoomPage`, and `MainApp` `force: true` sync) while keeping native phone auto-fullscreen playback. Restores crystal glass on the solid `DynamicsPage` & `MinePage` top headers (keeping originally transparent overlays pure transparent), and restores English `.github/release-notes.md` (`promptRevision = 11` preserved).
- **3.13.14** — Smoothly slides the wide/landscape Home top tab bar (Android phone landscape, tablet landscape, Windows, Linux) left into exact horizontal center when the top-left 3 circular action buttons collapse, and back right when they re-expand (`FloatingBubbleMotion.layoutWideTopBar`). Also fixes two severe Audio ('Listen to Video') bugs: failover frozen progress/unresponsive Play/Pause (recreates `Player` on backup/refetch, adds open timeout & FFI `pause` fallback, stops ignoring stalled lines on synthetic `playing=true`, unconditionally pauses video on handoff) and permanently disappearing bottom-right total duration (reactive `playerReady` readout + fresh `AudioController` on re-entry; `promptRevision = 11` preserved).
- **3.13.15** — Moves the `Long Image` badge on `ImageGridView` thumbnails from bottom-right to top-right with width-constrained single-line ellipsis so translated labels (e.g. Japanese `長い画像`) never overlap the bottom-left `CoverTranslateButton` (`promptRevision = 11` preserved).
- **3.13.16** — Merges all Category A upstream stability and compatibility fixes from PiliNara and PiliPlus (24 items): Akamai bounded-Range streaming (`request_size=4194304`) and CDN speed-test header fix, UPOS mirror explicit-port matching, WBI failed/stale key cache fixes, `csrf` update on token refresh, `confirmRefresh` account extra fix, `onCloseAll` PiP/fullscreen teardown hardening, `exitDesktopPip` aspect-ratio ordering, Linux detached `xdg-open` and Wayland hide/show surface workaround (`flutter#197519`), `videoPlayerController` null checks, late play URL owner guard, media session cleanup, download HTTP 200 Range-ignore restart, dynamics/member infinite pagination guard, `CommonListController`/`CommonDataController` `try/finally` loading reset, received-likes `isEnd` reset, initial recommendation retry, live block rule item removal, `replyCast` `memberV2` hydration, dynamics like-color null crash fix, history progress stale guard, and login keyboard fix (`promptRevision = 11` preserved).
- **3.13.17** — Merges upstream PiliPlus Batches B1, B2, C1, and C2 (24 landed items): play-owner recovery on modal close (`#3836`), required `isPipMode`, live emote permissions & lock badges, image viewer progress toggle & `GlobalData` `late` init (`#3868`), unlocked search end-date picker (`#3860`), clean PGC share URLs (`#3862`), dynamic `app_logo.png` cover guard, live fans panel button, iOS `PingFang SC` fallback (`#3886`), coin thunder positioning, tab/semantics accessibility fixes, non-fullscreen gesture threshold (`14px`), locked-controls initial guard (`#3917`), gRPC IM `UpdateAck` & `GetTotalUnread`, required `dimension` on `toVideoPage`, `CommonReloadMixin` jump-to-top across 19 files (`#3867`), `dlna_dart: ^0.1.4`, Linux AppStream metainfo (`#3834`), non-home TabBar height cleanup, `PlayerBar` slotted refactor with legacy `'skip'` migration (preserving `aiTranslate` & transparent bar), and global `ThemeExt.bold` font-weight alignment across 42 UI files (`#3805`, `promptRevision = 11` & `flutter: 3.47.2` preserved).
- **3.13.18** — Root-cause fix for AudioPage double audio, dead Play/Pause, and forced backup-line failover: suspends `PlPlayerController` (timer/errors/setDataSource/subtitle wakeups/audio session) while `/audio` is active, isolates `MediaProxy` `_active` keys by `video`/`audio` scope, stops injecting `Referer` onto `BiliDroid`/`noReferer` APP-signed streams, moves `stream-lavf-o` out of comma-split `Media.extras` to `setProperty` (with Akamai `request_size=4194304`), filters non-network mpv option-parse errors, records `_openedAt` right before `open()`, and switches `AudioController.playOrPause()` to explicit `play()`/`pause()` with no `cycle pause` timeout reversal (`promptRevision = 11` & `flutter: 3.47.2` preserved).
- **3.13.19** — Fixes GitHub Issue #19 (Windows desktop search page & sidebar): bounds `SimpleScaffold` `appBar` height by `PreferredSizeWidget.preferredSize.height + topPadding` so expanding `flexibleSpace` bars can never swallow body clicks, raises `MediaQuery` top `padding`/`viewPadding` by `24px` under frameless desktop windows so `DragToMoveArea` never overlaps sub-page toolbars or sidebar controls, makes the entire `40px` frosted-glass search pill clickable with a text cursor, and adds `Ctrl+K` (`Cmd+K` on macOS) desktop quick search (`promptRevision = 11` & `flutter: 3.47.2` preserved).
- **3.13.20** — Fixes video black-screen toast/quality-bubble and danmaku-sending loading-spinner contrast (dark primary-tinted frosted HUD glass with crisp white text and luminous accent spinner across light/dark modes), adds the **Unified Translation for Specific Terms** setting (`uiTranslateUnifiedTerms`, default ON) so recurring labels like `IP Location` stay identical across the same page, and simplifies IP location countries/regions to concise short names (`Hong Kong`, `Macau`, `Taiwan`, `US`, `UK`, `UAE`, etc.) (`promptRevision = 11` & `flutter: 3.47.2` preserved).
- **3.13.21** — Comprehensive 159-language punctuation overhaul: fixes Uyghur Latin (`ug-Latn`) glottal stop & comma display (ASCII straight `'` `U+0027` instead of full-width-rendered `’` `U+2019`, full-width Chinese punctuation → ASCII half-width, rebuilt `uey_to_uly_pack.json.gz`), adds a span-protected `punctuation_normalizer.dart` covering all 159 languages (native punctuation for CJK/Japanese/Arabic/Urdu/Persian/Thaana/Indic/Traditional Mongolian/Tibetan/Myanmar/Khmer/Ethiopic/Armenian/Shavian and crisp half-width ASCII for Latin/Cyrillic/Korean/Greek/etc.), auto-repairs existing caches in-place (`promptRevision = 11` preserved), normalizes glossary punctuation hits, adds `uiListJoin`/`uiColonSep`, and removes hardcoded CJK punctuation concatenations across UI pages.
- **3.13.22** — Fixes the intermittent broken update dialog: removes the extra commit-history link below release notes, fixes the bottom-right `Github` button silently doing nothing when `assets` is empty (302 web fallback) by guaranteeing fallback to the release page URL (`resolveReleasePageUrl`/`resolveDownloadUrl`), and fetches tag `.github/release-notes.md` on 302 fallback without GitHub REST API quota (`promptRevision = 11` preserved).
- **3.13.23** — Fixes the member profile header being partially covered after UI translation: when async translated texts arrive and make the expanded header taller, the pinned sliver app bar kept its stale measured height, so the bottom rows (charging list and guard fleet) were clipped behind the tab bar; the header now re-measures its expanded height on every delegate rebuild and subscribes to the translation revision (`promptRevision = 11` preserved).
- **3.13.24** — Upgrades the built-in Shavian (`en-Shaw`) transliteration engine to shavian-transliteratar v1.0.0: fixes General American spellings (r-coloured ligatures such as `car` → 𐑒𐑸, LOT vowel 𐑪, the `and` word sign 𐑯) and supports both the ReadLex (default) and General American standards; a ReadLex / General American slider expands smoothly below the application-language option only when English (Shavian) is selected (`promptRevision = 11` preserved).
- **3.13.25** — Fixes a rare, persistent background-tint bug during color rotation: in light mode the main frame's bottom background could occasionally turn into a solid accent color (such as dark green) and stay stuck until the next color change. The bottom layer is now drawn as a plain opaque color layer inside a per-color repaint boundary, so every theme color change builds a fresh layer; a transparent Material host preserves ink effects.
- **3.13.26** — Fixes subtitle translation collapsing into hallucinated code or infinite repetition loops: adds unified degeneration detection (glued/periodic repetition, dominant repeated tokens, code-hallucination scoring, and length-explosion bounds) with streaming early-abort and context-free `9B` escalation, rejects degenerate slots in micro-batch JSON, upgrades `verifierVersion` to `3` to re-verify cached VTT artifacts and purge stale entries, and keeps `promptRevision = 11` intact.
- **3.13.27** — Adds unified HDR and Live Photo compatibility across images and video covers (top-left micro-badges matching cover translate controls, gray-to-orange interactive Live Photo toggle, Android 14+ hardware Ultra HDR GainMap rendering, original-metadata upload preservation, and full appearance-settings probe controls defaulting to viewer-only), plus Material You frosted-glass unread bubbles with QQ-style elastic drag-to-pop and top-to-bottom cascade clearing (`promptRevision = 11` preserved).
- **3.13.28** — Polishes the draggable Material You frosted-glass unread badge: switches to a true perfect circle across dots, 1-digit, 2-digit, and `99+` counts with a cleaner minimalist crimson glass finish, fixes top-right corner placement so it never blocks the notification bell center or gets clipped by circular bubble shells, adds zero-lag 1:1 finger tracking with real spring recoil, and upgrades the burst animation to a lively QQ-style pop with a brief flash, whisper-thin ripple, frosted cloud puffs, and micro-droplets (`promptRevision = 11` preserved).
- **3.13.29** — Adds cross-platform official Bilibili cache migration across Android, Windows, and Linux with automatic startup Shizuku permission requests, SAF/public-folder fallbacks, zero-permission desktop detection (stripping Electron 9-byte prefixes and supporting UWP caches), a checkable scan preview dialog with online/removed status probing, online relinking, and offline archival (`danmaku.xml`→`danmaku.pb`, three-tier local covers, BLV remux). Also nests circular unread badges cleanly inside notification and message-category circles at the inner icon's top-right corner (`promptRevision = 11` preserved).
- **3.13.30** — Turns the cache page's import button into an automatic read-and-compare flow (scoped by video/audio tab, ignoring PiliBabel-only items, showing exact not-installed/all-saved dialogs, opening a default-checked list with top-left Select All, bottom-left Cancel, and bottom-right Confirm, and falling back to the 3-method manual picker only when auto-reading fails). Also brings smooth expand/collapse animations and translucent frosted-glass card backdrops to dialogs app-wide (`162` migrated calls + `SmartDialog` popups; `promptRevision = 11` preserved).
- **3.13.31** — Fixes Shizuku detection on Android by registering `rikka.shizuku.ShizukuProvider` in `AndroidManifest.xml`, adding `@Keep`/root fallback/permission error reporting to `ShizukuFileService`, adding `onResume` binder checks, raising UserService bind timeout, scanning both `/download` and `/files/download`, and stopping `listTree` from swallowing IPC errors. Removes automatic official-cache detection on entering the cache page and removes the 3-button "don't show again" prompt. Fixes cached video deletion failing to refresh when the item belonged to a folder or custom order, and adds smooth fade-shrink-collapse disappearance animations for cached video and audio deletions (without touching local download record retention). Overhauls 3-dot popup menus into non-covering frosted-glass routes with smooth expand/collapse animations, improves dialog frosted-glass legibility, and wraps dialogs/menus in reactive AI translation observers (`promptRevision = 11` preserved).

## Inherited feature log (from PiliNara / PiliPlus)

Everything below is carried over from PiliNara (and, transitively, PiliPlus); PiliBabel adds the AI translation layer on top.

**UI & platform adaptation**
- [x] App renamed per platform so multiple clients can coexist (PiliBabel installs alongside PiliNara)
- [x] Fixed Flutter rendering under Xiaomi HyperOS mini-window ([#161086](https://github.com/flutter/flutter/issues/161086), via [venera#467](https://github.com/venera-app/venera/pull/467)); predictive back animation on Android
- [x] Customizable "Mine" card order/count; history-card preview & "watch later" sections
- [x] Auto sidebar switching with configurable trigger width; copy-image from long-press / right-click; large MD3E style refresh

**Font system** — a unified import pool with content-hash de-duplication, danmaku fonts merged into the same pool, `loadFontFromList` with ttc support, and pure-ASCII hash family names.

**Playback, mini-window & quality** — in-app mini-window (drag, resize, SponsorBlock skip, auto system PIP, live self-rescue bar), concurrent-audio playback, in-app volume up to 200%, custom video CDN domain & regional node selection with latency test, separate half/full-screen default quality, swipe-up speed lock, tablet keyboard control, live SuperChat timestamps, live heartbeat for fan-intimacy.

**Subtitles, AI & offline** — bilingual subtitles with independent secondary-subtitle styling, AI subtitle analysis (custom OpenAI-compatible endpoint, timestamp jump, templates, persisted conversations, soft no-subtitle fallback), WEBVTT/SRT export, offline-cache dual view with folder management & metadata persistence, export downloads to the public Download folder (Android).

**Danmaku & blocking** — enhanced merged-danmaku scaling ([Pakku.js](https://github.com/xmcp/pakku.js)-style), list-based visual regex blocking with import/export, SponsorBlock seek-into-segment skip, Gaussian-kernel high-energy progress bar.

**Recommendation / dynamic / comment filtering** — title/UP/channel keywords, duration, play-count, like-rate, followed-UP exemption, unauthorized/charge-only filtering, shared whitelist, commerce/unauthorized dynamics, UP-own-comment & pinned-comment exemptions, App+Web merged-feed mode.

**Dynamics, search & user info** — custom notes for UPs, note-replaces-nickname across 13 name slots, independent nested-comment sort, local keyword search filter, b23.tv short-link jump, charge-only badge, hide-recommendation-reason toggle, coin XP display.

**Live enhancements** — fan-medal wearing panel, DLNA cast preferring HLS, SuperChat time display, mini-window bottom control bar for self-rescue.

**System integration & desktop** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), rebuilt audio-focus handling.

<details>
<summary>Full original feature/checklist (verbatim, from PiliNara — click to expand)</summary>

**feat**
编辑动态 · DLNA 投屏 · 离线缓存/播放 · 点击弹幕悬停(点赞/复制/举报) · 播放音频 · 跳过番剧片头/片尾 · 安卓 `loudnorm` · Win/Mac 极验/短信登录 · 视频截取动图 · AI 原声翻译 · SuperChat · 播放课堂视频 · 发起投票 · 发布动态/评论支持富文本/表情/@用户 · 修改消息/聊天设置 · 展示折叠消息 · 查看用户图文 · 动态话题 · 直播分区 · 分享至消息 · 创建/修改/删除关注分组 · 移除粉丝 · 直播弹幕发送表情 · 收藏夹排序 · 稍后再看分类 · WebDAV 备份/恢复 · 保存评论/动态 · 高级弹幕 · 取消/置顶评论 · 记笔记 · 多账号支持 · 屏蔽带货动态/评论 · 互动视频 · 发评/动态反诈 · 高能进度条 · 滑动跳转预览缩略图 · Live Photo · 复制/移动/排序收藏夹 · 超分辨率 · 会员彩色弹幕 · 播放全部/继续/倒序 · Cookie 登录 · 显示视频分段信息 · 调节字幕/全屏弹幕大小 · 收藏夹多选删除 · 搜索用户动态 · 直播弹幕 · 修改资料 · 创建/编辑/删除收藏夹 · 评论楼中楼对话/定位/排序 · 评论点踩 · 私信发图 · 投币动画 · 取消/追番 · 取消/订阅合集 · SponsorBlock · 显示完整合集 · 三连/番剧三连动画 · 带图评论 · 视频 TAG · 筛选搜索 · 转发动态 · 合集图片 · 私信删除/置顶/撤回 · 举报 · 发布/删除/置顶动态

**opt**
专栏界面 · 私信界面 · 收藏面板 · PIP · 视频封面 · 回复界面 · 系统通知 · 评论显示 · 亮度调节 · 视频播放 · 视频 staff · 防止 bottomsheet 遮挡全屏视频

**fix**
番剧分集点赞/投币/收藏 · bugs

**功能**
推荐视频列表(app 端) · 最热视频 · 热门直播 · 番剧列表 · 黑名单屏蔽 · 无痕模式 · 游客模式；用户(粉丝/关注/拉黑、主页、关注取关、离线缓存、稍后再看、观看记录、我的收藏、站内私信)；动态(全部/投稿/番剧、评论与回复)；播放(双击快进快退、播放暂停、亮度音量、上滑全屏、手势快进、全屏方向、倍速、硬件加速、画质/音质/解码、弹幕、字幕、记忆播放、比例)；搜索(热搜、历史、默认词、投稿/番剧/直播/用户、排序与时长筛选)；视频详情(分 P 切换、点赞投币收藏、相关视频、评论身份、排序与二楼、回复、点赞、笔记图)；设置(画质/音质/解码预设、图片质量、主题、震动、高帧率、自动全屏、横屏适配)

</details>

<br/>

## Disclaimer

PiliBabel is a personal, interest-driven project, provided **for learning and testing only**; please delete it within **24 hours** of download.

- PiliBabel is an **unofficial third-party** client and is **not affiliated with, endorsed by, or sponsored by bilibili**.
- All APIs are gathered from official public endpoints; **no cracked, over-privileged, or paywall-bypassing content** is provided.
- **AI translation runs on a third-party model endpoint.** By default that is bilibili's own free public Index-Translate service; if you switch to your own API, it is the endpoint you configured. Translation quality and compliance are the responsibility of the user and the chosen model provider; this project hosts **no model and no API key**.
- Respect copyright and bilibili's Terms of Service. Use responsibly.

> **Documentation language note.** This README and its translations are written and maintained with the help of AI translation tooling. Technical statements are reviewed against the source code, but wording may differ slightly between language versions; if anything looks inconsistent, the English README is the reference.

With respect to the original and upstream authors for their open-source dedication:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — the direct parent project of PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — the open-source translation model family the built-in engine calls

If any content infringes your rights, please contact us for takedown.

<br/>

## License

PiliBabel is licensed under the **GNU General Public License v3.0 (GPL-3.0)** — the same license as PiliNara, PiliPlus and PiliPala. Because it is a derivative work, **PiliBabel must also be distributed under GPL-3.0**: you are free to use, study, share and modify it, provided you keep the same license, the copyright notices, and this license text. See [`LICENSE`](./LICENSE).

Third-party components (Flutter packages, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio), etc.) remain under their own licenses.

The bundled **LXGW WenKai** typeface is licensed separately under the **SIL Open Font License 1.1**; its licence text ships inside the app as `assets/fonts/LXGWWenKai-OFL.txt`. The bundled **Noto Sans Mongolian** typeface is also licensed under the **SIL Open Font License 1.1** (`assets/fonts/NotoSansMongolian-OFL.txt`).

<br/>

## Acknowledgements

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — bilibili's open-source translation model family, and the free public endpoint behind the built-in engine
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — the open-source Chinese typeface bundled with the app, under the SIL Open Font License 1.1
- [Noto Sans Mongolian](https://github.com/notofonts/mongolian) — the sans-serif Traditional Mongolian fallback typeface bundled with the app (~328 KB subset), under the SIL Open Font License 1.1
- [@gege-mn/gege-converter](https://github.com/gege-mn/gege-converter) — offline Cyrillic-to-Traditional Mongolian lexicon & rule engine ported to Dart (`assets/mongolian/GEGE-LICENSE.txt`, MIT License)
- [saukhoai](https://github.com/saukhoai) — for contributing the AI subtitle translation system (chunked translation with context, realtime buffering, offline dictionary for Vietnamese, and proxy routing), via [PR #2](https://github.com/SiqYin/PiliBabel/pull/2)
- and more
- Inspired by bilibili's official "AI interface translation".
