> **Statement:** Distributing PiliBabel installers without permission is an infringement. Please download only from the official [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Full statement: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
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
- **Two engines, one switch.** *Built-in* (default) uses bilibili's official **Index-Translate-35B-A3B** free endpoint — nothing to configure. *Own API* keeps the previous behaviour: point it at any OpenAI-compatible `/chat/completions` endpoint with your own base URL / key / model. The AI video-summary feature and the AI translation feature still have **completely independent** endpoints and settings, both living under one **"AI features"** page.
- **One language list, both engines.** The target-language list is not split by engine — the same list is offered whichever engine you pick. It unifies the **151 languages** of bilibili's official model with **7 more it does not cover** — Traditional Chinese, Simplified and Traditional Wu, Taiwan Hokkien, Zhuang, and Tâi-gí. Regional and script variants are kept **separate entries** rather than folded together — Moroccan / Egyptian / Najdi / Levantine Arabic are each their own choice, as are Cyrillic-vs-Latin Serbian, Uzbek and Urdu.
- **Honest about coverage.** Languages inside the official inventory are covered by bilibili's model. The handful outside it — Traditional Chinese, Simplified and Traditional Wu, Taiwan Hokkien, Zhuang and Tâi-gí — still appear in the list, marked as such, so you know at a glance that a better result may need your own model.
- **Translate once, then it's fixed.** Each source string is translated **exactly once**; the result is persisted locally and **never re-translated** when you reopen a screen — the same principle as the official client, for stable, predictable translations.
- **Per-comment Original ⇄ Translation toggle** (a small icon, not a Chinese word). `@mentions / [emoji] / #topics# / links` are preserved as tokens, and **comments containing hyperlinks still translate while keeping the link clickable**.
- **Danmaku (弹幕) translation** — an independent toggle in the player's top-right control row, **off by default** and gated behind a confirmation whose own text is translated. Once enabled, danmaku ahead of the playhead are pre-translated in **~15-second batches** (seeking to the middle is handled correctly, not from the start), so the translation is usually ready by the time it scrolls in.
- **Thinking-mode switch** (`enable_thinking`) for quality-vs-speed, plus **"test translation"** and **clear-cache** buttons in settings.
- **Fast language switching**: batched requests with limited concurrency against a persistent cache; switching language force-rebuilds the current screen once, so you are not left staring at untranslated text. Turning AI translation off reverts the whole UI to the original text and issues no requests at all.
- **First-launch onboarding.** The first time you open the app, an English dialog offers to turn translation on. Accepting it enables translation, selects the built-in model, opens the AI settings page and immediately asks which language you want — so a new user goes from install to translated app in two taps.
- **A glossary for the games and franchises you actually watch.** 19 tables cover Genshin Impact, Honkai: Star Rail, Zenless Zone Zero, Wuthering Waves, Honkai Impact 3rd, Arknights, Blue Archive, NIKKE, Umamusume, BanG Dream!, Reverse: 1999, Neverness to Everness, hololive, NIJISANJI and THE iDOLM@STER, Silver Palace, Petit Planet Honkai: Nexus Anima, Azur Promilia — five languages each, 20,100+ terms. Short names, multi-part names and terms buried inside a sentence all resolve to the official translation, and every table has its own switch so you can turn off works you do not watch.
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
| Model | bilibili **Index-Translate-35B-A3B** | anything OpenAI-compatible |
| Endpoint | `index-translate.bilibili.com/v1` | your base URL |
| API key | **not needed** | yours |
| Cost | free | whatever your provider charges |
| Requests | one string per request | batched (≤ 16 per request) |
| Extra languages | — | any language your model knows |

**Why per-request for the built-in engine.** Index-Translate is a translation *specialist*, and the calling convention its authors document is a single-item template ("translate the following text into X, output only the translation"). PiliBabel therefore sends one string per request on this engine instead of the numbered-list/JSON-array batch prompt it uses for own-API setups. The endpoint is free, so there is nothing to gain by gambling on batch output — this is a deliberate trade of a few more requests for far fewer ways to fail.

**Upgrading from 0.3.x.** Your own API settings — base URL, key and model — are **left exactly as you configured them**. The engine selection simply defaults to the built-in model, so on first launch after upgrading you will be on bilibili's free model; open *Settings → AI → AI features → translation engine* and switch back to *Own API* to return to your previous setup instantly.

## How the AI interface translation works (technical)

The repository has **no i18n / ARB resource layer** — UI strings are hard-coded Chinese. Rather than rewriting every widget, PiliBabel adds a thin translation layer on top:

1. **A global lookup wrapper.** `lib/services/ui_translate/` exposes a top-level `uiTx(String src)`. Widget text that used to be `Text('中文')` becomes `Text(uiTx('中文'))`. A scripted **codemod** applied this across the project (`tool/ui_translate_*.py`) — about **223 files / ~1,650+ strings** — automatically dropping the now-invalid `const` keyword where required (including generics such as `const X<T>(...)` and dotted names such as `const Positioned.fill(...)`, and converting `static const` list/map declarations to `static final`).
2. **A `GetxService` core** (`ui_translate_service.dart`):
   - a persistent **source → translation** cache (backed by GetStorage), so every string is translated once and reused forever;
   - `tx()` reads an `RxInt revision` first, then decides: if disabled → return the original; if the target is **Simplified Chinese (`zh-CN`)**, return the original without an API request (Bilibili's source content is overwhelmingly Simplified Chinese). Every other target — including Traditional Chinese, Cantonese, Wu/Shanghainese, and Hokkien/Min Nan — goes through the configured engine; Chinese-family membership alone does not skip translation. Then serve from cache or **enqueue**;
   - enqueued strings are flushed by a **worker pool** with **per-chunk incremental apply** (each returned chunk bumps `revision` so text updates progressively), and results are **persisted** (throttled). Batch size and concurrency follow the engine: **1 per request** on the built-in model, **≤ 16 with ≤ 10 in flight** on your own API.
3. **Engine resolution.** `TranslateProvider` (`builtin` / `custom`) decides which URL, key and model the transport uses; both engines otherwise share one code path and one language list, so switching engines is a single setting and never a different feature set.
4. **The transport** reuses the same verified **streaming** channel as AI video summary — `AiChatService.streamChat` → `{base}/chat/completions` with `stream: true` (compatible with gateways that only support streaming) — extended so translation can use its **own** `apiUrl` / `apiKey` / `model` and an `enable_thinking` flag. The change is **backward-compatible**, so video summary keeps working unchanged.
5. **Interpolated sentences** use `uiTxP(template, args)`: a whole sentence with `{0}`/`{1}` placeholders is translated as one stable key (the prompt asks the model to keep the placeholders), then the values are substituted back — so `"共 {0} 条"`-style strings translate without mangling the dynamic parts.
6. **Language table** (`app_language.dart`): each `AppLanguage` carries a display autonym, a `toModel` prompt string that encodes script/region conventions, and a flag for whether bilibili's official inventory covers it. Script rules (Simplified vs Traditional, and the dialect-consistency instructions) reach the model only through the prompt, and a deterministic normalisation pass on the client fixes stray glyphs afterwards.
7. **Comments** go through `uiTxComment(text, id)`, keeping `@ / [emoji] / #topic# / link` as intact tokens; rich-text spans that carry links are translated while the link recognizer is preserved, and a per-comment id set drives the Original ⇄ Translation toggle.
8. **Danmaku** (`danmaku/view.dart`): when its toggle is on, a position listener walks `[playhead, playhead + 15s]` one second at a time and warms `uiTx()` on each danmaku's content, so items are pre-translated before they reach the screen; enabling it clears and repaints the canvas.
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

## Changelog: 2.6.x → 3.10.21

Seven bands of work, summarised. The itemised history lives in `CHANGELOG.md`.

- **2.6.x — local media.** Offline audio caching (separate video/audio modules, remembers the last choice, entries on the video page, the audio-only page and the audio player; original format kept; selectable quality) and download-to-local with its own menu item, quality chosen after the media type, and the system file picker when no folder is set.
- **3.0.x — networking that heals itself.** Per-host health tracking with primary/backup switching, DNS resolution with caching, connection prewarm, risk-control (412) cooldown, region detection with manual override, and a CDN speed test shared with the API layer.
- **3.1.0 — playback.** An adaptive forward buffer driven by the video track's bitrate, plus player and audio fixes.
- **3.2.0 — the official-app-style foundation.** Request fingerprint (buvid/fp/session_id/env), gRPC host failover, retry interceptor, per-host concurrency limiter, cold-start feed prewarm, official feed event parameters, CDN candidate ordering with overseas fallbacks, feed next-page prefetch, a bounded cover prefetch queue and play-url prefetch — with the audio and comment paths moved onto the same foundation.
- **3.3.x — the long tail.** Dynamics (P3) gRPC rendering and dynamic cards for charging / applet / topic-set / subscription; the home first screen losing its covers fixed; an upstream PiliNara sync (black status bar, download resume after the process is killed, media-kit update, Wayland black-video workaround); then a wrap-up pass that reworked the image pipeline to connect directly (fixing both "covers need a pull-to-refresh" and a data-wide outage), moved data requests to direct connections by default, routed audio and video through a multi-connection segmented proxy, capped seek waits at 600 ms, and restored the per-screen behaviour of the "show full title" toggle.
- **3.4.0 — the audit.** Analyzer brought to **0 errors / 0 warnings**, all 44 language READMEs given an AI-translation note, the remaining backlog and the known behaviour differences versus the official app written down in `docs/`.
- **3.5.0–3.10.21 — terminology, translation, subtitles, polish, and player fixes.** The glossary grew to **19 tables in five languages** (12 games plus hololive, NIJISANJI and THE iDOLM@STER, Silver Palace, Petit Planet Honkai: Nexus Anima, Azur Promilia, 20,100+ terms) and learned to resolve short names and every fragment of a multi-part name, to match terms inside a sentence, and to be switched off per table. Also: the official AI voice-over track can follow the interface language, the search page's trending keywords are translated and given two lines, the update dialog reads as plain text instead of raw Markdown and is translated first so it never opens in Chinese, automatic update checking for the glossary tables, and the stutter that appeared when AI translation was switched on is gone. A crash introduced in 3.6.3, where turning AI translation on could leave pages blank and then close the app, is fixed in 3.6.4. In 3.6.5 an embedded term no longer stops the rest of a paragraph from being translated, the glossary screen follows the app theme, the tables are on by default, and the version the app reports about itself now matches its release tag. 3.6.6 fixes surname parts of a name expanding to the full name, makes the glossary screen follow the app theme again (with working switches), and lets official glossary names override stale cached translations; 3.6.7 fixes the glossary counter stuck at 14/15 with every switch on, and repairs three tables whose displayed counts were wrong (Reverse: 1999 embedded nothing at all). 3.6.8 adds AI subtitle translation — Chinese subtitles are translated in context-aware chunks with realtime buffering, per-track management, an offline Vietnamese dictionary, and optional proxy routing (contributed by [saukhoai](https://github.com/saukhoai) via [PR #2](https://github.com/SiqYin/PiliBabel/pull/2)). 3.6.9 polishes the subtitle button sizing, adds first-run auto-setup with system language detection, translates the player bar segment info, syncs audio track selection with language changes, and fixes untranslated action feedback messages. 3.7.0 adds a HiRes audio badge to the player bar, fixes audio player seek and re-entry bugs, adds automatic audio track loss detection with lossless recovery, and fixes video progress bar flickering during seek. 3.7.1 turns the cover's subtitle button into a plain icon that matches the cover-translate button and sits just above it, explains both buttons once on first launch, starts subtitle pre-translation as soon as a video is opened, and stops reporting “no subtitles / not signed in” as a failure. 3.7.2 fixes subtitle translation that could never succeed: the per-line “same as source” rejection becomes a chunk-level check (Chinese-family targets exempt), batch JSON failures fall back to line-by-line translation, bad cues are dropped, a stalled job now gives up and reports the real error, completion and failure get a toast, and signed-out error messages are translated. 3.7.3 audits the whole subtitle chain: anime shares one identity key between the background job and the player, so a finished translation is found and “delete translation” really deletes it; double-tapping can no longer turn a success into a failure; downloaded tracks carry the full target code, so switching between Simplified, Traditional, Cantonese and Wu no longer mounts the wrong script; out-of-order cues are sorted before cleaning, empty tracks no longer count as a successful download, Japanese and Korean are no longer judged untranslated, multi-part state is aggregated instead of overwritten, and every subtitle feedback string is pre-warmed. 3.7.4 fixes the subtitle cache button that could spin forever: batch jobs now always finish (a part without subtitles no longer stalls the whole set), the same episode opened from different entrances is no longer translated twice or missed, completion and failure toasts always arrive, Vietnamese track names no longer flash Chinese first, subtitle downloads also try the v2 address, and a damaged translation is never copied into offline videos. 3.7.5 makes danmaku translation actually work: whole segments are batch pre-translated so bullet comments arrive on screen already translated; the translate queue no longer starves freshly refreshed titles behind pre-warmed labels; the cover button's progress ring turns into a checkmark the moment it fills and is easier to read while loading; old translated tracks named by bare language tags are recovered instead of retranslated; and the release-notes archive is complete again. 3.7.6 unifies the progress rings of the two cover buttons: both now use the same 17-pixel determinate ring that fills clockwise from nothing instead of spinning forever; it also fixes a state-key clash that kept collection and multi-part batch jobs from ever finishing — the selected part really starts translating now, and the batch can complete. 3.7.7 turns the cover buttons into a three-button column — danmaku, subtitles and cover translation: each button is small at rest, grows while loading and settles back to a green checkmark when done, and the column shifts smoothly whenever one of them grows; the cover ring now shows the real download progress; danmaku pre-translation gets its own button that fetches every segment up front and batch-translates it; and uploader names now always use the full glossary form while titles and comments keep the short one — スターレイル also gains its standalone short form スタレ. 3.7.8 keeps the momentum going: the first-launch intro now explains all three cover buttons (danmaku, subtitles and cover translation); opening a video auto-starts danmaku pre-translation right alongside subtitles; danmaku pre-translation switches to the same concurrent worker pool that makes subtitles feel instant; and cover vision requests are serialized in click order with automatic retries on gateway timeouts, so tapping several covers at once no longer breaks the first ones and transient 504s heal themselves. 3.7.9 adds right-to-left interface mirroring: when the interface language is written right-to-left (Arabic, Hebrew, Uyghur and the other Arabic/Hebrew-script variants), navigation, lists, alignment and paddings mirror automatically, while images and video content never flip — the player timeline stays left-to-right. The cover's translate-button column and badges also switch sides to follow the reading direction. 3.7.10 adds right-to-left interface mirroring: when the interface language is written right-to-left (Arabic, Hebrew, Uyghur and the other Arabic/Hebrew-script variants), navigation, lists, alignment and paddings mirror automatically, while images and video content never flip — the player timeline stays left-to-right. The cover's translate-button column and badges also switch sides to follow the reading direction. 3.7.11 lays the three cover buttons out horizontally instead of vertically — cover translation anchored at the corner, then subtitles, then danmaku — with the same size morph and push-aside animation now moving along the row, and RTL mirroring following the reading direction. 3.7.12 adds cancel/undo to the three cover buttons: tapping a button while it loads stops the job, clears everything it cached and returns the button to rest; tapping a finished one (green checkmark) revokes the translation and wipes its caches too — a finished job can always be taken back. 3.8.0 makes bullet comments switch from Chinese to their translation in place: a danmaku that went out before its translation was ready flips to the translated text the moment that translation lands, mid-flight and without restarting playback. The three cover buttons also switch from a vertical stack to a horizontal row (cover, subtitles, danmaku), the first-launch intro now describes them left-to-right, and the canvas_danmaku renderer is vendored into the repo to support the in-place text swap. 3.8.1 wraps up the 3.7 era: subtitles hardened end to end, danmaku pre-translated with in-place translation swap, cover vision with cancel/undo, RTL interface mirroring with a smooth flip transition, and every language now searchable by autonym or English name (Uyghur included). 3.8.2 makes direction switching safe and search seamless: the mirror flip transition no longer blanks the screen — the view rotates edge-on, swaps its direction in place and unfolds again, with the double-subtree flip that duplicated the navigator removed; and the language picker now strips invisible control characters from pasted text, adapts the search field's direction to what you type, and updates results in realtime without pressing Enter. 3.8.3 brings the brand icon back where it had gone blank: the dynamics "all uploaders" avatar and the save panel's logo render the real full-color logo again, instead of the monochrome disc left behind when the old outline artwork was replaced with the full-bleed gradient one. 3.8.4 merges hardening contributed by saukhoai: waiting for a translation proxy route now times out after 60 seconds and abandoned waiters can no longer steal released slots; a new switch decides whether playback may pause when realtime subtitle buffering falls behind (on by default) and playback always resumes when a subtitle job gives up; and eleven more fixed UI labels gained offline Vietnamese translations. 3.8.5 starts subtitle translation from the timestamp you actually begin playing at: resuming a long video no longer grinds through every earlier part before reaching your position, while opening from 0:00 behaves exactly as before. 3.8.6 makes the player bar's HiRes badge actually appear: it used to read a plain field inside a reactive block, which GetX rejects outright, so it had never rendered since 3.7.0; it now sits left of the segment info, hides itself when the video has no HiRes track, lights up while HiRes audio is playing, and can be tapped to switch between HiRes and the best non-HiRes track. 3.8.7 — Tâi-gí. 3.8.8 fixes the language search box — the list now filters while you type, no Enter needed — and adds two switches for auto-translating subtitles and danmaku when you open a video (both on by default). 3.8.9 finishes the two auto-translate switches — turning one off now really stops every automatic subtitle and danmaku translation — makes the translation caches language-aware, and speeds up danmaku translation. (3.8.10, 3.8.11, 3.8.12) (3.8.10, 3.8.11, 3.8.12, 3.8.13) 3.8.12 / 3.8.13 / 3.8.14 / 3.9.0 / 3.9.1 ports upstream PiliNara features: `#tag` search, hideable sidebar labels, scroll-wheel volume, av number in the intro, jumpscare segments, hold-to-rewind, video rotation, full-screen SuperChat opacity/scale, interruptible AI chat, and the section panel. **3.9.2 / 3.9.3** grows the built-in glossary from 11,742 to 19,482 entries (Genshin 5,788, Star Rail 2,823, ZZZ 1,815, Wuthering Waves 1,443), adds game-title entries for all fifteen tables (异环 is now NTE in Japanese), and gives every new table a full/short form pair. 3.9.4 points the audio player's download icon at the local download the icon promises: it used to open the in-app audio cache, which writes into the app's own storage where nothing can be found in your folders. It now saves the audio into the download folder you picked, and the old cache entry stays in the ⋮ menu with subtitles that say where each one puts the file. 3.9.5 makes every search box accept Simplified and Traditional Chinese interchangeably: keywords are automatically searched in both scripts (including substitutes for multi-form characters), and the search boxes that still bypassed the AI keyword translation — live, space, comment, topic, @mention, download list, settings, music video list — are now wired to it. 3.9.6 makes every search box outside the home screen show results as you type (debounced, no Enter needed) — history, favorites, watch later, follows, download list, live, UP space, comments, topics and mentions — and the segment bar under the video now wraps long titles to up to 3 lines inside their own segment at a fixed readable size, growing taller as needed, instead of shrinking the font into unreadability. 3.9.7 adds a “follow system language / lock my chosen language” toggle under the app-language picker: by default the app now follows the system language on every launch — when the chosen language differs, a guided animation scrolls to the picker and switches automatically (whatever you tap yourself in that window wins), and switching back to “follow” aligns immediately — while locking stops the automatic switching entirely; the old first-launch-only onboarding is removed in favour of this single flow. 3.9.8 fixes the two font-setting bugs reported by @masktao (#5, #6) — thank you! On wide windows' two-pane layout the font page had no Reset/Apply buttons at all, so font changes silently reverted after a restart; the same pair now sits at the foot of the embedded page (and Apply no longer pops the whole settings page), and the settings search now also indexes the page-level entries — fonts, AI translation, theme, WebDAV, About — it previously missed entirely. 3.9.9 makes the listen-only page independent of the video: it fetches its own audio stream and plays the moment the audio is ready, while the video side's pending stream request, subtitle jobs and stuck player are dropped as you enter — so a video that will not load no longer drags the audio down with it. A line that refuses to start is retried on the next candidate address and then re-fetched, with a visible “loading audio” hint instead of two frozen 00:00s. 3.9.10 enlarges the player's time display from a hard-coded 10 to 12 and lets it follow the app's font-size setting (Settings → Font → Size), which used to have no effect on it; it also restores dragging on a window with the title bar hidden — a transparent strip at the top moves the window (double-click maximizes or restores), and in in-app fullscreen or desktop PiP you can drag the picture itself. Thanks to @masktao for reporting (#7, #8). 3.10.0 syncs a large batch of features from upstream PiliPlus 2.2.1 / PiliNara: a danmaku-filter on/off switch with a paused banner, danmaku-density progress for cached videos, commenter-name keyword filtering, reverse article lists, threaded comments, offline volume normalization, live viewing trace, and a fans-medal management page with auto-wearing. It also fixes the download queue not refreshing after a quality change, anonymous buvid fetching, crashes on empty DASH streams, article/dynamic navigation, and missing volume data on download entries. 3.10.1 adds a fullscreen player layout editor (drag controls between header/actions/bottom/left/right, hide them, and restore per orientation), a draggable pane ratio on the video page with a “Page ratio” entry, fixes portrait editor safe-area and preview sizing, defers macOS double-click fullscreen until the double tap is confirmed, and syncs the download panel UI plus dynamic fold_action finishing touches from upstream. 3.10.2 fixes UI translation on the Home → Messages → Likes page: the Latest/All headers, “liked my danmaku/comment/video”, the liker’s nickname, my comment/danmaku content and video title, plus the matching text on the Like details page are now translated. 3.10.3 completes the upstream sync: full threaded comments with indentation, collapse/expand and a foldable comment list; reverse article content; new proto fields (ReplyInfo/HotReplyInfo/HotspotCard/FoldCard); unified article navigation; main ESC back via maybePop; a danmaku-filter management card in live settings; live-trace start/stop service; and the live_dm_block → live_info_by_user model migration. 3.10.4 splits the live-room controller into eleven mixin modules (a structural refactor with no behavior change, ~1330→554 lines) and routes the newly added in-app UI text through the AI translation pipeline. 3.10.5 adds a danmaku-count control to the fullscreen player layout that shows the current part's danmaku count in the header. 3.10.6 fixes the playback-speed setting that could not be changed more than once, and fixes the CDN list where every speed test failed and the selected CDN was ignored for on-demand playback (causing stutter). Thanks to @masktao for reporting. 3.10.7 makes home-feed video cards show at most two title lines with a tighter layout, matching the web. Thanks to @masktao for reporting. 3.10.8 restores the related-video sidebar to a single column and fixes the 'show full title' option (compact two lines by default, full titles when enabled). Thanks to @masktao for reporting. 3.10.9 adds a close-window button at the bottom of the left navigation bar when the system title bar is hidden. Thanks to @masktao for the suggestion. 3.10.10 renames the settings backup file to pilibabel_settings (no longer piliplus) and keeps restoring old backups. Thanks to @masktao for reporting. 3.10.11 sets the 'show full title' default by target language: Chinese and its dialects (Simplified/Traditional Chinese, Cantonese, Wu, Taiwanese Hokkien) default to off (two lines), while other languages (including Tâi-gí) default to on; the toggle can always be changed manually. Thanks to @masktao for reporting. 3.10.12 fixes translation stopping after switching the AI-translation target language (previously a restart was needed), and adds three empty glossary tables: Silver Palace, Petit Planet, Honkai: Nexus Anima. 3.10.13 refreshes all 18 glossary tables to the newest game versions (Star Rail 4.7, ZZZ 3.3, Arknights 2.7.91, Genshin's HoYoWiki data re-harvested, Wuthering Waves up to 4.0) — 19,482 → 19,876 entries — and fills the three tables that shipped empty: Silver Palace (21), Petit Planet (25) and Honkai: Nexus Anima (105). 3.10.14 makes the realtime-subtitle auto-pause resume threshold adjustable (5–120s, default 15) with a slider, numeric input and live seconds readout, fixing repeated pauses even after disabling 'pause until fully translated'. Thanks to @masktao for reporting. 3.10.15 adds local watch history when signed out (default 200 entries with a configurable cap, category filter, search and resume) and fixes MediaProxy tail stalls via tiered sliding-window chunking and end-of-video stall-check protection. Thanks to @mklm1525 for PR #16 and PR #17. 3.10.16 adds a 5-language Azur Promilia glossary table (263 entries across Simplified Chinese, Traditional Chinese, English, Japanese and Korean), adds a horizontal left-to-right Traditional Mongolian README (README.mn-Mong.md) and in-app translation target (mn-Mong), and bundles Noto Sans Mongolian (~328 KB, SIL OFL 1.1) so Traditional Mongolian renders cleanly without system fonts. 3.10.17 rebuilds the built-in Traditional Mongolian (mn-Mong) translation pipeline onto a single fast Cyrillic Mongolian (mn) request paired with local offline conversion via a pure-Dart port of MIT-licensed @gege-mn/gege-converter (~345 KB gzipped lexicon, 87 offline UI strings, a blue Traditional Mongolian picker note, and auto-healing for v3.10.16 caches), and restores custom/bundled font rendering (including LXGW WenKai) across danmaku, subtitles, and non-Mongolian UI by subsetting Noto Sans Mongolian to Mongolian glyphs only (~328 KB), defaulting enableCustomDanmakuFont to true, gating theme/picker font fallback to mn-Mong, and making canvas_danmaku update its font on option changes. 3.10.18 relaxes realtime-subtitle playback gating: playback resumes as soon as the subtitle chunk at the current position is translated (it no longer waits for the whole video), and the buffer setting now controls how many seconds of subtitles are prefetched ahead. Thanks to @masktao for reporting. 3.10.19 fixes Traditional Mongolian (mn-Mong) layout and numerals: reduced line height so 4-line titles and multi-line buttons are no longer clipped or overflowing, and transliterates Arabic digits and Western punctuation in translations to Traditional Mongolian script digits/punctuation. Thanks to @masktao for reporting. 3.10.18~3.10.19 added the Traditional Mongolian option. 3.10.20 saves video covers at their original resolution by stripping Bilibili's @resize/format suffix, so a saved cover is always the full-quality original image. 3.10.21 fixes the fallback when opening external links: if the matching app is missing (e.g. Google Maps), it now opens the web page in the browser with a clear message instead of dumping the raw exception.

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
