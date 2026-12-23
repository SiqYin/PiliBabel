# 历史 Release Notes（仅存档，不再作为 Release 正文）

Release 正文由 `.github/release-notes.md` 提供，只放**当前这一版**的说明。

### PiliBabel v3.10.34

**SponsorBlock server migration and upstream PiliPlus fixes.**

- **SponsorBlock server migrated to `https://bsb.prts.cc` (fixes retired `www.bsbsb.top` 404s)**: Updates the default server (`SponsorBlockApi.server`), switches the health check to `/api/ready`, updates the project link, routes SponsorBlock requests with `NoAccount` instead of mutating `AccountManager.blockServer`, and automatically migrates stored legacy `www.bsbsb.top` values to `https://bsb.prts.cc` while preserving custom third-party servers. Resetting the server now clears the stored key and refreshes status/user info immediately. Also enables debug-mode bad-certificate bypass matching upstream `e80cf062c`.
- **Video pinned-header stability**: Freezes the cached pinned header height while the video route is hidden (`!isShowing`), preventing height fallback jumps when returning from pushed routes (equivalent adaptation of PiliPlus `ff758a449`).
- **Bottom player controls cleanup**: Merges `BottomControlType.pre`/`next` into `skip` (preserving `manual: true` and `uiTx` localization; safe subset of PiliPlus `72422c23d` without bumping patched `material_ui` or dropping `M3ELoadingIndicator.size`).
- **Verification**: `flutter analyze --no-pub` reports 0 errors (and 0 issues in all 11 touched/added files), the full `flutter test` suite passes 294/294 (including 4 new SponsorBlock unit tests in `test/http/sponsor_block_server_test.dart`), `verify_readmes.py` passes 45/45 at 3.10.34, and language/Traditional-Chinese checks pass.

### PiliBabel v3.7.5

**Danmaku translation now actually works — and the queue, the cover button and the archive got their long-overdue fixes.**

**Bullet comments arrive translated instead of mostly Chinese.** Danmaku used to be queued for translation one line at a time just 15 seconds ahead of the playhead, while the built-in engine issues one request per line — popular videos could never keep up, and a comment whose translation missed its birth moment displayed the original forever (canvas items render once). Whole segments are now batch pre-translated the moment they load, so comments appear in the target language from the first frame; toggling the switch warms everything already loaded too.

**Freshly refreshed titles no longer starve behind pre-warmed labels.** Pre-translation used to dump 200+ strings into the top-priority queue and drain it exclusively, leaving newly pulled titles waiting tens of seconds. Pre-warming now feeds the normal queue, and the two queues take turns, so new titles get service within a round or two.

**The cover button's ring turns into a checkmark the moment it fills.** It used to stop at a complete circle with no completion cue at all. Now a filled ring becomes a small green check and stays; the ring itself is larger with a bigger hollow centre, making progress easier to read while loading.

**Old translated tracks are reused instead of retranslated.** Legacy tracks named by bare language tags (`zh-app-ai`) now recover their full target code from metadata, so a Traditional Chinese translation made months ago is found again when you switch back; wrong-script files are still refused.

**Housekeeping.** The release-notes archive is complete again (34 versions from 3.4.0 to 3.7.2 recovered from history), and 17 slow async file checks were modernised. A deeper speed pass on the subtitle chunk pipeline is evaluated and deferred to the next release.

Downloads are below.

### PiliBabel v3.7.4

**Fixes the subtitle cache button that could spin forever — every path that left the button stuck is now closed.**

**Batch pre-translation could hang on "translating" forever.** Collection batches only cleaned up their timer when the queue ended, but a part taken over by the player's own task finished later — so the parent task stayed "translating" with no way out. Finalisation now follows the task states: the monitor keeps watching until every part reaches a terminal state, and a part without subtitles counts as "handled" instead of stalling the whole set on "checking video list".

**The same episode opened from different places was translated twice — and the player could not find the finished translation.** The cover card started work under `ep<episode>` while the player looked up bvid, so the two keys never matched. Identity resolution now promotes everything to one canonical key (bvid → aid → epId → seasonId), so cache, artifact, status and "delete translation" all agree.

**Completion and failure toasts could be lost — or pop twice.** Moving a task between keys used to drop its notification, while attaching to an already-running task re-announced it. Notifications now follow the task: exactly one, never lost.

**A failed verification left the button spinning.** The "translation incomplete" exit path never cleared the running state. Every exit now resets the button and offers a tappable retry.

**Vietnamese track names showed Chinese first — or forever.** When track labels moved to the shared translation pipeline, the offline dictionary and pre-warm list were not updated, so Vietnamese users saw raw Chinese labels (permanently without an AI provider). Fixed labels now resolve offline instantly and are back in both lists.

**Subtitle downloads ignored the v2 address.** Tracks that only ship `subtitle_url_v2` were skipped entirely; downloads and exports now try each candidate address. Damaged or stale-version translation artifacts are never copied into offline videos.

**Translator stall guard is now pinned by tests.** The "three rounds without progress must give up" rule has a regression test, so it cannot silently regress.

Downloads are below.

### PiliBabel v3.7.3

**A twelve-point audit of the whole subtitle chain, fixing the corner cases that made a finished translation invisible or turned a success into a failure.**

**Anime (pgc) never saw its own finished translation.** The previous release unified the *read* side to `ep<episode>`, but the background job still wrote its cache and artifact under `bvid ?? 'av<aid>'`. Anime has no bvid, so the key collapsed to `avnull`: the job finished, the artifact was written, and the player looked for `ep<episode>` and found nothing — so opening the video translated it all over again. "Delete translation" also computed its cache key from `ep<episode>` and deleted nothing, leaving orphan JSON files behind. The whole chain now shares one identity key (bvid → aid → epId → seasonId), while ordinary videos keep bvid so existing caches and artifacts still match.

**Double-tapping the button could turn a success into a failure.** The start check ran before an `await`, so two taps both saw "not started yet" and attached the same job twice. Both ran the completion step — replace cache, then rename it onto the canonical file — and the second rename found no source file, threw, and overwrote a completed task with `failed`. An entry lock now ignores the duplicate start.

**Switching between Simplified, Traditional, Cantonese and Wu could mount the wrong script.** Downloaded translation tracks were named after the bare language tag (`zh-app-ai`), so all four scripts shared one name. They now carry the full target code (`zh-Hant-app-ai`); old Chinese-family caches are no longer treated as ready-made translations, while other languages keep using their existing cache.

**Out-of-order subtitles lost valid lines.** Timeline cleaning now sorts by start time (stably) before checking overlaps, so one long cue in an external or local VTT can no longer make every following sentence look like "the fourth overlap" and get dropped.

**An empty track is no longer reported as a successful download.** When nothing survives cleaning the converter returns an empty string instead of `"WEBVTT"`, so the player does not mount a subtitle track with no text in it, and "the player says there are subtitles, the background says there are none" cannot happen.

**Japanese and Korean targets were judged as "the model did not translate".** Kanji words are legitimately identical to the Chinese source, so the copied-block check now exempts targets that use Han characters (Chinese family, Japanese, Korean); English, Vietnamese and others are still rejected when copied.

**Multi-part videos no longer overwrite each other's state.** A video with several parts used a one-hop alias map, so the last part registered hid the others and the cover could show "done" while a part was still translating, or the reverse. State is now aggregated one-to-many.

**Subtitle feedback is fully pre-warmed.** The warm list grew from 16 to 60 strings, so the in-progress, verifying and failure messages shown the first time the cover button appears are no longer Chinese-only.

**"No Chinese subtitles" is no longer a dead button.** An empty subtitle list caused by being signed out used to grey the button out with no tap handler; after signing in you can now tap it to re-check.

Downloads are below.

### PiliBabel v3.7.2

**Subtitle translation could never succeed. This release fixes the whole failure chain, and makes progress and outcome visible.**

**Why every chunk failed.** The result validator rejected any output line that was identical to its source line. But simplified → traditional Chinese, Chinese → Japanese kanji words, names and numbers legitimately translate to the same string, so virtually every chunk threw and the track never finished. The per-line identity check is gone; only empty output is rejected. "The model just copied everything" is now judged per chunk (at least two lines with Han characters, 80% or more copied), and Chinese-family targets — Simplified, Traditional, Cantonese, Wu and Minnan — are exempt entirely.

**The batch fast path no longer kills a whole block.** An HTTP error, a proxy hiccup or a broken stream on the JSON-array request used to abort the block. It now falls back to the per-line template. Per-line output that gets stripped down to nothing no longer quietly returns the original text: it reports the failure instead.

**A single bad cue no longer invalidates the entire track.** Zero-length and reversed timestamps are dropped while parsing, so one corrupt cue cannot trip the track-wide timeline check and make the app say "no usable subtitles".

**No more endless spinner after the red ring.** When no chunk could be produced, the coordinator kept retrying forever and never completed, leaving the UI spinning with neither an error nor a result. It now gives up after three consecutive rounds with no newly validated chunk. Startup failures also carry the real exception type (401, timeout, validation rejection) instead of one generic message.

**You can now tell when it is done.** A single video shows a toast when pre-translation completes or fails; a whole collection reports once at the end ("all N parts pre-translated") instead of once per part.

**Signed-out error pages are translated.** "Account not signed in" and "Tap to retry" came straight from the Bilibili API as Chinese and were shown verbatim; they now go through the interface translator.

Downloads are below.

### PiliBabel v3.7.1

**A smaller subtitle button, an explanation the first time you open the app, and auto pre-translation when you tap a video.**

**Subtitle button, now icon-only.** The "translate subtitles" action on a cover used to be an icon-plus-label pill, twice the width of the cover-translate button next to it. It is now a single icon with exactly the same metrics as the cover button (28×28 hit area, 13px glyph, black54, radius 4) and sits directly above it. Progress shows as a ring, completion as a check, failure as a refresh icon; tapping the whole button retranslates.

**Why "translate subtitles" always failed.** Starting a translation re-fetches `/x/player/v2` for the track list, and **that endpoint returns an empty list when you are not signed in — even for videos that really do have CC subtitles**. The old code only checked for `null`, so the empty list fell through to "cannot download a source subtitle" and was reported as a failure. That is why it failed every time and retrying never helped: there was no source to retry. An empty list is now its own state: not a failure, no retry offered, a muted `subtitles_off` icon instead, with separate wording for "not signed in" and "this video has no subtitles".

**Failures no longer hide their cause.** The startup path used to swallow every exception behind one generic message. The message now carries the exception type, so a real fault becomes identifiable at a glance.

**First-run explainer.** The first time you reach the home feed, a dialog explains the two buttons at the bottom-left of a cover: the upper one pre-translates subtitles, the lower one reads the cover and translates the text on it. Dismissed with "Got it".

**"AI translation is on" dialog — English, translated first.** Both onboarding dialogs are written in English and queued at the highest translation priority, so they read in your own language the moment they appear instead of opening in Chinese.

**Tapping a video starts pre-translation.** As soon as the player page knows the bvid/aid/cid, the subtitle track is queued in the background — by the time the first frame is up, the translation is usually ready. Only the current part is queued; whole-collection batches stay on the cover button.

**Not shown when it cannot work.** With Simplified Chinese as the target language, or with AI translation off, the subtitle button is no longer rendered at all.

Downloads are below.

### PiliBabel v3.7.0

**HiRes badge, audio player seek fixes, and video playback audio/progress recovery.**

**HiRes badge.** A "HiRes" indicator now appears in the player's bottom control bar between the episode list and aspect-ratio buttons. It turns from grey to the theme color when the current audio track is Hi-Res lossless.

**Audio player seek fix.** Dragging the progress bar no longer triggers premature auto-advance or unexpected pausing. The `completed` event is now ignored during drag operations.

**Audio player re-entry fix.** Exiting and re-entering the audio-only player now correctly initializes the player, fixing the "00:00 and can't play" issue caused by the initialization flag not being reset.

**Video playback audio recovery.** Added automatic audio track loss detection: when video is playing but audio silently drops (DASH EDL audio stream failure), the player performs a lossless reopen to restore audio. Combined with the progress bar seek fix below.

**Video progress bar seek fix.** Seeking during playback no longer causes the progress bar to flash to the far right or flicker wildly. The `completed` event and position updates are now properly guarded during seek operations.

Downloads are below.

### PiliBabel v3.6.9

**Polish: subtitle button sizing, first-run auto-setup, segment info translation, audio track language sync, and toast translation fixes.**

**Subtitle button sizing.** The AI subtitle translation button on video card covers now matches the height of the cover translate button for a cleaner, more uniform look.

**First-run auto-setup.** New installs now automatically detect the system language and enable AI translation — no dialog, no manual setup. A guided animation walks through the settings page, then a simple confirmation dialog appears. This runs only on fresh installs; updates and existing users are unaffected.

**Segment info translation.** The segment name shown in the player's bottom control bar (when tapping the screen) is now translated consistently with the segment labels on the progress bar.

**Audio track language sync.** When the interface language changes, reopening a video now correctly re-evaluates which audio track to select. Previously the audio track was cached per-video and didn't follow language changes.

**Toast translation fixes.** Action feedback messages (like, coin, favorite, follow, pin, subscribe, mute, etc.) are now properly routed through the translation system. Server response messages are also translated. Added 16 new entries to the pre-translation list for instant display.

> **Acknowledgement:** The subtitle translation system was originally contributed by [saukhoai](https://github.com/saukhoai) via [PR #2](https://github.com/SiqYin/PiliBabel/pull/2).

Downloads are below.

### PiliBabel v3.6.8

**Adds AI-powered subtitle translation: real-time Chinese→target-language subtitles with context-aware chunked translation, offline dictionary for Vietnamese, and optional proxy routing.**

**Core subtitle translation engine.** Chinese subtitles are split into 20-cue chunks with 4 lines of overlap context for consistent character names and pronouns. Each chunk is translated independently with retry, timeout, and quality validation (residual Han detection, timing integrity, context-echo rejection). Completed translations are checkpointed to disk and survive app restarts.

**Realtime buffering.** Playback starts when 60 seconds of translated subtitles are available ahead; auto-pauses if coverage drops below 15 seconds. The translation queue prioritizes the current playback position, then nearby chunks, then future segments. Seeking immediately reprioritizes work.

**Subtitle track management.** A new track list appears in the player's subtitle menu: Bilibili's own tracks (including official AI translations) plus a live AI-translated track with progress labels. Manual per-part selection is remembered for the session. A compact card-cover button on video cards shows translation status and offers one-tap retranslation.

**Vietnamese offline dictionary.** 309 common UI labels are instantly translated offline when Vietnamese is selected as the interface language — no API call, no network round trip. Falls through to the AI translation pipeline for dynamic content.

**Optional HTTP/SOCKS5 proxy routing.** Translation requests can be routed through user-configured proxies (6 concurrent slots per proxy) to accelerate subtitle translation. The device's direct connection is always available as a fallback; invalid proxy configuration never blocks translation.

**Settings.** New subtitle section: chunk size (10–40 cues), concurrency (1–5), context overlap (0–8 lines), wait-for-complete toggle, playlist prefetch (0–5 videos), and proxy configuration.

**Bonus fixes:** QR code refresh race condition, and video quality/codec selection tolerance when the DASH stream list doesn't match the declared formats.

> **Acknowledgement:** The subtitle translation system was originally contributed by [saukhoai](https://github.com/saukhoai) via [PR #2](https://github.com/SiqYin/PiliBabel/pull/2). We adapted and integrated the core engine, generalized it for all target languages, and merged the Vietnamese offline dictionary and proxy routing as optional features. Thank you for this substantial contribution!

Downloads are below.

### PiliBabel v3.6.7

**Fixes "14/15 glossary tables enabled" showing even with all switches on, and audits every per-table count.**

**The 14/15 bug.** When v3.6.4 introduced "off by default", the migration wrote *every* embedded id prefix into the disabled set — including `game`, the prefix of the 8 game-title entries (`game|zzz`, `game|hsr`, …). The glossary screen only renders the 15 tables that appear in the manifest and has no switch for `game`, so turning all 15 switches on still left `game` stuck in the disabled set, and the counter (`tables − disabled.count`) sat permanently at 14/15. Worse, those 8 game-name rows (the short names like ゼンゼロ / スタレ) were silently disabled at runtime too.

Now the count no longer subtracts: it walks the manifest tables and checks each against the disabled set, shared by both the settings tile and the glossary page. `game` is always treated as enabled (it has no switch), and the page sanitises legacy leftovers from the stored set on load, so affected installs heal themselves.

**Per-table counts, audited one by one:**
- *Reverse: 1999* displayed **0 terms**: all 100 rows had their category reverted to `term` by an earlier rebuild and were excluded from embedding. Fixed — 100/100 now embedded.
- *BanG Dream!* was 3 rows short and *Neverness to Everness* 1 short: band and organisation names (CRYCHIC, sumimi, Glitter☆Green, 环) were filtered out by the category whitelist. They are exactly the proper nouns that appear in titles, so the whitelist now includes them; both tables match their harvested totals.
- Template residue scrubbed from values (`37}}`, `{{rubi`, a key containing a newline, 69 rows with `{{tt` tails) so junk can never surface as a translation.

Where a table embeds fewer terms than it was harvested with (Genshin Impact, Honkai: Star Rail, Zenless Zone Zero, Wuthering Waves), that is by design — only the core subset ships in-app. The subtitle now reads "N terms embedded" instead of "N terms", so the number matches what it actually measures.

Embedded terms: 11,637 → **11,741**.

Downloads are below.

### PiliBabel v3.6.6

**Three fixes: a surname fragment translating as a full name, the glossary page rendering as two unclickable purple labels, and correct glossary names being masked by stale cache.**

**"马斯克" came out as "エラ・マスク".** Name fragments split out of a multi-part name were registered as aliases pointing at the *whole* record, so the fragment `马斯克` (Musk) resolved to the full name of `艾拉·马斯克` (Ella Musk) — every Elon Musk title turned into Ella Musk. Fragments now go through a dedicated table that maps each fragment to the *corresponding fragment* of the translation: `马斯克 → マスク`, `蕾法爱菈 → レファエラ`. A fragment only asserts one part of a name, so this is correct regardless of who the text is about.

The table is built conservatively: a mapping is only created when **every language in the record splits into the same number of parts** (otherwise we do not guess); a spelling that maps to more than one different translation is dropped entirely (e.g. `艾拉` is ambiguous, so it goes to the model); and a spelling that is itself a real entry is dropped so standalone entries always win (`菲欧妮` still resolves through its own record). 137,000 harmful fragment aliases were also cleaned out of the source data.

**The glossary page showed only two purple labels, and nothing was clickable.** That page mistakenly used `SwitchListTile.adaptive` from `flutter/material` inside a bare `Scaffold`, while the rest of the app uses `material_ui` — only its widgets follow the app's light/dark themes and colour palettes. It now uses `SimpleScaffold` with `material_ui`'s `SwitchListTile`, wraps the page in `Obx` so translations refresh as they arrive, and no longer hard-codes the section heading colour.

**"桑多涅" came out as "サンドロネ" instead of the glossary's "サンドローネ".** In 3.6.4 the lookup order was changed to cache-first for performance, which let an earlier wrong model translation permanently shadow the correct official name in the glossary — the cache is keyed by source text and returns on hit, so the glossary never got a chance. Since 3.6.5 removed the expensive substring scan, `_glossaryTranslate` is now a single O(1) lookup, so the original performance rationale no longer applies. The order is back to **glossary before cache**, in both `_tx` and `_txUrgent`.

Downloads are below.

### PiliBabel v3.6.5

**Fixes a serious translation bug, makes the glossary screen follow your theme, restores the tables to on-by-default, and repairs a self-reported version mismatch that caused endless update prompts.**

**The translation bug.** Terms found *inside* a sentence used to be substituted in place, and that resulting string was returned as the finished translation. So with a Japanese interface and a Simplified-Chinese paragraph, a single embedded term became Japanese while the rest stayed Chinese — and because that mixed string now contained Japanese, later checks concluded it was already Japanese and never translated it at all. The whole paragraph was left untranslated.

Now an embedded term is no longer substituted. The paragraph goes to the model as normal, and the matched terms are injected into the prompt as forced translations, so the model uses the official names while translating the rest of the sentence properly.

**Short names are used in titles again.** A title containing 绝区零 was showing the full name ゼンレスゾーンゼロ instead of the short form ゼンゼロ. The glossary already picks short vs. full form by text width, but the prompt-injection step hard-coded the "normal" width and never received the caller's intent. The width is now threaded through, so narrow contexts such as titles keep using the short form.

**The glossary screen follows the theme.** It previously used a bare `Scaffold` with untinted switches, so under a dark theme or a custom palette it rendered as a white background with black text and purple buttons. It now uses the same `SimpleScaffold` + `ViewSafeArea` as the settings pages, and takes every colour from `Theme.of(context).colorScheme`.

**Glossary tables are on by default again.** All 15 are enabled out of the box; you can still switch off individual works on the glossary page.

**Fixed the version the app reports about itself.** v3.6.4.1 was tagged `v3.6.4.1` while `pubspec.yaml` still said `3.6.4`. The app derives its reported version only from pubspec, so it believed it was 3.6.4, saw a newer tag, and kept prompting to update forever. Flutter's `version:` field only accepts `x.y.z+build`, so the rule is that the tag's numeric part must equal pubspec's `x.y.z`. `build.ps1` now verifies this and fails the build when they disagree, so a self-contradictory release cannot ship again.

**Performance.** The term-injection scan now uses the same first-character bucketing as the in-sentence matcher. Its cost went from scaling with the glossary (54,000 comparisons per string) to scaling with the text (a few dozen), so a large glossary can no longer make translation slow or crash the app.

Downloads are below.

### PiliBabel v3.6.4.1

**Urgent fix: v3.6.4 opened to a permanent black screen.**

**What happened.** To move glossary index construction off the first frame, v3.6.4 called `warmGlossary()` at the end of `UiTranslateService.onInit()`, and that method read the service's own settings through `to`. But `onInit` runs while the service is *still being registered* — resolving `to` at that moment throws. The exception escaped `onInit`, and `onInit` is invoked from a synchronous `..put()` inside `main()`, before `runApp()`. Startup therefore aborted before the first frame was ever built: a black screen that never goes away, and no crash either, because there is no frame loop left to crash.

**The fix.** `warmGlossary()` no longer touches `to`. It reads `Pref.uiTranslateEnabled` directly and wraps the whole warm-up in `try`, so a failed warm-up can never affect startup. Warm-up is purely an optimisation; it should never be able to break launching.

Also restored a doc comment that had been dropped from `rebuildGlossaryIndex`, and fixed a missing newline at end of file.

Everything from v3.6.4 is included, of course: the single-pass term scan, the background index warm-up, and all glossary tables defaulting to off.

Downloads are below.

### PiliBabel v3.6.4

**Urgent fix: with v3.6.3, turning AI translation on could leave pages blank and then crash the app. This release also switches every glossary table to off by default.**

**What went wrong.** v3.6.3 added in-sentence term matching using a loop that replaced a term, rescanned from the start, and repeated while anything still matched. But most glossary forms are *self-containing* — measured 45,601 out of 53,953 have a translation whose lowercase form still contains the source form (the key `genshin impact` translates to `Genshin Impact`, and Japanese names are often identical to the Japanese key). So the same form was found again after replacement, the loop never ended, and each pass allocated another growing string buffer until the process ran out of memory and was killed. That is what you saw: open a page, nothing loads, then it closes itself.

It now uses a **single-pass cursor scan**: on a hit the cursor jumps past the matched source, and text already written never takes part in further matching. Termination is guaranteed by construction rather than depending on the data.

**A second hazard, also fixed.** The glossary index and its buckets were built lazily on first use — which happened during the first frame of a page, synchronously, over 50,000 entries. That alone could freeze the frame. The index is now warmed up in the background shortly after launch, and the hot path simply skips the glossary until it is ready, so it can never block rendering.

**All glossary tables now default to off.** The 15 built-in tables are no longer enabled automatically; open Settings → Terms and turn on the ones you care about. This also removes the overhead of matching against tables you never asked for.

Downloads are below.

### PiliBabel v3.6.3

**Fixes the lag when AI translation is on, turns the glossary into a page with per-table switches, adds hololive / NIJISANJI / THE iDOLM@STER, and fills every table in five languages.**

**Fixed the lag (important).** With AI translation on, the UI felt sluggish; turning it off made it smooth again. The cause: every translation lookup ran a glossary search first, and on a miss that degraded into scanning 50,000+ term forms by substring — once per widget per frame. Now the translation cache is consulted first, the substring scan only runs on short strings (≤80 chars), and terms are bucketed by their first character: measured comparisons drop from 53,953 to 18–323 per title, i.e. 167–2,997× fewer.

**The glossary is now its own page.** The settings entry is renamed to "术语集" (Glossary) and opens a dedicated page that lists all 15 tables under two sections — games and franchises — each with its own switch, **all enabled by default**. You can turn off a game you don't play so its proper nouns are not applied to unrelated contexts.

**Three new tables:** hololive (83 talents), NIJISANJI (239 livers) and THE iDOLM@STER (282 characters).

**All 15 tables now cover five languages** (Simplified Chinese, Traditional Chinese, English, Japanese, Korean) with no gaps in the 769 newly added records. 1,236 of those values were filled in from community-standard names and are tagged with their provenance so they can be reviewed later.

**Fixed "Check for updates" always failing.** The manifest URL pointed at a `glossary` branch that never existed, so it always returned 404. It now ships with the main branch at `docs/glossary-manifest.json`.

**Fixed two untranslated strings:** the description under "Audio track follows UI language" and the note under the app-language selector. They did call the translation helper, but were not wrapped in the reactive `Obx` that rebuilds when a translation arrives, so they stayed Chinese forever.

Also repaired 36 BanG Dream rows whose Japanese name was the literal `{{ruby` — leftover template fragments from an earlier parse.

Downloads are below.

### PiliBabel v3.6.2

**Glossary overhaul: short forms and name fragments now resolve, terms inside sentences match, four new games, consistent word formation for grouped labels, and pre-translated dialogs on sub-screens.**

**Short names and every name fragment now resolve** — this was the real cause of "Phoenix still comes out wrong in Japanese". The glossary used to store exactly one standard name per language, while titles and comments use short forms. The harvester did collect aliases, but the generator silently dropped them. Full names are now split into **every fragment**: `菲欧妮・蕾法爱菈` → `菲欧妮` + `蕾法爱菈` + the full name, likewise for `フィオニー・レファエラ` and `Phoenix Reffaella`. 12,280 aliases ship (ambiguous common words are filtered out to avoid false hits).

**Terms inside sentences match too.** Previously the whole string had to equal a term, so titles like "【绝区零】菲欧妮实战演示" never matched and went straight to the model. It now tries exact match first, then scans the sentence for known terms (longest form first) and substitutes them.

**Four new games.** Umamusume (321 entries), BanG Dream! (101 — MyGO and Ave Mujica are bands inside that game, so one source covers them), Reverse: 1999 (100) and Neverness to Everness (25).

**Grouped labels share one word-formation pattern.** Chinese "缓存视频 / 缓存音频" is "action + object", so the translation must be structurally identical. The model used to mix "動画をキャッシュ" (verb + object) with "キャッシュ音響" (noun compound); the whole group is now pinned to the noun-compound form, and the prompt rule was rewritten into something checkable.

**Dialogs on sub-screens are pre-translated.** Opening the offline-cache, settings or "Mine" hubs now queues the menu items and confirm dialogs that only appear on tap (maintained in a new `PrewarmStrings` file), so they are already translated when the user opens them.

The Zenless Zone Zero table also went from 2,907 rows (634 empty placeholders) to **4,965 rows at 99.8% coverage in four languages**.

Downloads are below.

### PiliBabel v3.6.1

**Found new community data sources and filled in the Japanese/Korean proper nouns for Wuthering Waves and Honkai Impact 3rd.**

**Wuthering Waves Japanese names: 28 → 58 entries.** The data comes from `wikiwiki.jp/w-w`, a Japanese community wiki last modified 2026-10-29 whose table covers up to version 3.8. Fandom has no Japanese sub-wiki for this game, the official site is a single-page app, and the third-party APIs that used to work are gone — this is currently the only source with *current* Japanese names. Newly covered includes リリー (3.8), 鎖暝 (3.7) and 景燃 (3.6).

**Honkai Impact 3rd: Japanese 19 → 33 entries, Korean 0 → 27 entries.** The Japanese names come from `wikiwiki.jp/houkai3rd` (its sidebar groups all 90 battlesuits under their valkyrie), and the Korean names from the `붕괴3rd/발키리` page on `namu.wiki` (last edited 2026-09-24).

The two wikis organise names differently from the mainland BWIKI (valkyrie/battlesuit vs. character) and share no ids, so the mapping was aligned valkyrie by valkyrie by hand. Where a pair could not be confirmed it was left blank rather than guessed.

**Still missing:** Korean names for Wuthering Waves, English names for Honkai Impact 3rd, and Korean names for some Genshin NPCs — these genuinely do not exist in any public source I could find. Details are in `docs/outstanding.md` section 9.

Downloads are below.

### PiliBabel v3.6.0

**Update dialog: page markup is stripped, and its translation now jumps the queue so you no longer stare at an untranslated dialog.**

**No more markup symbols.** The update description comes from a GitHub Release and is raw Markdown. It was displayed as-is, so bold markers, backticks, heading hashes, leading dashes and link syntax all showed up literally in the dialog. It is now flattened to plain text first — code blocks, inline code, images, links, headings, blockquotes, list markers, horizontal rules, bold/italic/strikethrough and tables are all removed, leaving only readable content and line structure.

**The update dialog's translation is now top priority.** The dialog appears the instant the app launches, which is exactly when the main UI pushes dozens of strings into the translation queue. The dialog body used to queue up alongside them, so its translation often took a long time to arrive. It now uses a **separate high-priority queue**:

- the priority queue is neither batched nor debounced — it dispatches immediately
- each translation round drains the priority queue first, before the normal queue
- the two queues are mutually exclusive, so no string is ever translated twice

Net effect: right after launch, the update dialog's translation shows up first and the rest of the UI follows.

Downloads are below.

### PiliBabel v3.5.9

**Fixes trending keywords growing to three lines: it should be one line → two lines.**

In v3.5.6, when trending keywords were made to wrap onto a second line, `maxLines` was written as `full ? 3 : 1` — so expanding produced **three** lines instead of the intended two, which is why many trending entries showed an extra blank line.

It is now `full ? 2 : 1`: **one line by default, two lines when "show full title" is enabled.**

The third line was originally reserved out of concern that a label would get clipped when the text filled two full lines. But the label is a `WidgetSpan` that flows with the text rather than occupying its own line, so two lines are enough for the keyword plus its label.

Downloads are below.

### PiliBabel v3.5.8

**Zenless Zone Zero glossary greatly expanded; glossary can now check for updates; live rooms can save their cover.**

**Zenless Zone Zero glossary switched to a living source.** The previous source stopped updating in July 2024 and only covered versions 1.0/1.1, which is why Chinese/Japanese/Korean coverage sat at 6%. It now uses a community-reviewed multilingual glossary (tagged up to version 3.3): rows **1057 → 2907**, Simplified Chinese **94 → 2270**, Japanese **61 → 2256**, Korean **61 → 2257**.

**Glossary update check.** Settings → AI Translate now has a "Game glossary" entry. It can be checked manually, and will also check itself at most once per 24 hours. The check only fetches a few-KB version manifest (no term data), then compares per-game version and hash; if something moved it reports "N game glossaries can be updated". The manifest URL can be pointed at your own mirror via `Pref.glossaryManifestUrl`.

**Live room "save cover".** The live-room overflow menu previously offered only copy link / share room / open in browser / share to messages — **there was no way to save the cover**. It has been added, reusing the exact same save implementation as the video page's "save cover". The entry is hidden when no cover is available.

**Still incomplete (missing upstream data, not a missing feature):** Japanese/Korean names for Wuthering Waves, EN/JA/KO names for Honkai Impact 3rd, and Korean names for some Genshin NPCs do not exist in any public source I could find. Details are in `docs/outstanding.md` section 9.

Downloads are below.

### PiliBabel v3.5.6

**Search: trending keywords are translated and laid out on two lines. Listen-only page: the media session state is fixed. Subtitles: the track matching the app language is picked automatically.**

- **Trending entries, two lines** - each trending keyword may wrap to two lines and its badge
  moves to a second row. A translation is usually much longer than the Chinese original, and
  keeping the badge inline squeezed the keyword into an ellipsis. The layout follows the
  **标题完全显示** switch (renamed from 视频标题完全显示 in this release); turn it off and the
  single-line layout comes back.
- **Listen-only page media session** - that page drives its own media_kit player and has no
  `PlPlayerController`, while the handler only reported state when one existed. As a result the
  page never reported anything: the play/pause icon and progress in the notification and the
  system media panel stayed at their initial values. The gate now also accepts the page's own
  playing-state callback.
- **Subtitles follow the app language** - with the default subtitle preference, a track matching
  the app language is selected when one exists (Japanese UI plus a Japanese subtitle track shows
  it directly, no translation pass). Without such a track the previous behaviour stands: open the
  Chinese track and translate it in the background.
- The full ranking page (bilibili 热搜) follows the same line-count switch.

中文摘要：本版把热搜条目改成上下两行（关键词最多两行、小标签另起一行），跟随设置里的
「标题完全显示」（原「视频标题完全显示」，本版改名）；「完整榜单」页同步。修好听视频页
从不向系统上报媒体会话状态的问题（该页没有 `PlPlayerController`，被「有播放器才上报」
的门槛挡掉），通知栏与系统媒体面板的播放/暂停图标和进度现在是对的。字幕方面：字幕偏好
保持默认时优先选与界面语言一致的那条轨，没有才退回「开中文轨并翻译」。

### PiliBabel v3.5.5

**Added: AI translation for the search page's trending keywords.**

- The two section titles - `大家都在搜` and `搜索发现` - were hard-coded Chinese; they now
  follow the app language.
- The trending keywords themselves are translated, as is the recommendation reason some
  entries carry (`recommend_reason`). Tapping an entry still searches the **original**
  keyword, so the translated display never changes the query.
- The same applies to the full ranking page (`完整榜单` / bilibili 热搜).
- The little badges next to entries are **not** translated, because they are images:
  `直播中` is a bundled animation (`assets/images/live/live.gif`), and `新` / `独家` / `梗`
  and friends are server-provided icon images (the `icon` field). Text baked into an image
  can't be swapped by text translation.
- All three spots are wrapped in `Obx`, so translations show up as soon as they come back
  instead of requiring a page reload.

中文摘要：本版把搜索页的热搜接入了 AI 翻译——「大家都在搜」「搜索发现」两个标题、热搜
条目的关键词、部分条目右侧的推荐理由，以及「完整榜单」页的榜单条目都会跟随界面语言；
点进去搜索仍然使用原文关键词。条目后面的小标签（「直播中」是内置动图，「新 / 独家 / 梗」
是服务端下发的图标图片）是图片，没有接翻译。三处都包了 `Obx`，译文回来后自动刷新。

### PiliBabel v3.5.4

**Added: official "AI original-voice translation" audio tracks now follow the app
language. Fixed: switching tracks was silent; headphone pause key did nothing.**

- **New — audio track follows the app language.** When a video ships one of
  Bilibili's official AI-dubbed tracks (the player's `AI原声翻译（Beta）` list) and
  that list contains a track matching the app language, the track is selected
  automatically when the video opens, with a one-time toast. Toggle:
  Settings → AI translation → **声轨跟随界面语言** (on by default).
  - **Rule**: if Bilibili doesn't offer the app language, playback stays on the
    original audio. A Korean interface with only English/Japanese available does
    **not** fall back to "the closest language", and no local dubbing is
    synthesized (evaluated and deliberately rejected). The reverse also works: a
    foreign-language video carrying an AI Chinese track switches to Chinese when
    the interface is Chinese.
  - No auto-switch while logged out: anonymous `cur_language` is silently ignored
    by the server, so switching would only make the UI lie about the audio. We
    also trust **only the server's echo** — if `cur_language` doesn't come back
    equal to the language we asked for, playback stays on the original audio.
  - The switch happens **before playback starts** (you never hear the original
    track first), is attempted once per part, respects a manual choice
    (including "关闭翻译"), and carries the chosen language across parts.
- **Fixed: switching the audio track produced no audio change.** By default the
  media URLs come from the official APP source (gRPC `PlayView`), and
  `PlayViewReq` has **no language parameter at all** — Web's `language` metadata
  was merely copied onto the APP result. So the UI said "English" while the
  audio stayed Mandarin: the feature was broken under default settings. When a
  language is requested we now stay on the Web source (the two token families
  require opposite request fingerprints — APP links must not send `Referer`, Web
  links must — so video-from-APP + audio-from-Web is not an option either).
- **Fixed: the headphone play/pause key could play but never pause.**
  `audio_service`'s Android side routes `KEYCODE_MEDIA_PLAY`, `PAUSE`,
  `PLAY_PAUSE` and `HEADSETHOOK` all into `handler.click(MediaButton.media)`
  (the key always means "toggle", never "pause"), and the default implementation
  decides using `playbackState.playing` — the state we **report to the system**,
  which is only updated when `setPlaybackState` passes three gates (background
  playback enabled, a media item registered, a `PlPlayerController` instance
  alive). The 听视频 (listen-only) page drives its own media_kit `Player` and has
  no `PlPlayerController`, so that reported value stayed at its initial `false`
  and every key press took the `play()` branch. We now override `click()` and
  read the **actual** player state.

中文摘要：本版新增「声轨跟随界面语言」——稿件带官方 AI 原声翻译声轨且有与界面语言一致
的一轨时，开播前自动选中（AI 翻译设置页，默认开）；官方没有对应语种就保持原声，不做
就近兜底、不做本地合成。同时修两个问题：① 默认「直链走 APP 同源」时 `PlayViewReq`
没有语言参数，导致切换声轨后界面显示已切、声音仍是原声（现在指定语言就不走 APP 同源）；
② 戴耳机时播放/暂停键按得出播放、按不出暂停——`audio_service` 把这几种按键全部路由到
`click()`，而默认实现看的是「上报给系统」的播放状态，听视频页没有 `PlPlayerController`
实例、那份状态永远停在初始的 `false`，现在改读真实播放状态。

### PiliBabel v3.5.3

**Fixed: "Cache audio" on the video page was actually caching video.**

- **Symptom.** Opening 音频缓存 from a video's ⋮ menu showed the same cache-video
  panel, and tapping an entry cached the video instead of producing an audio
  file. Only the 听视频 page's cache-audio button behaved correctly.
- **Root cause.** The cache panel (`DownloadPanel`) is shared by video and audio,
  but its `isAudio` flag was used **only** to choose which module the
  "view cache" button jumps to. The tap handler was hard-wired to
  `downloadVideo` / `downloadBangumi` — the audio path was never connected.
- **Fix.**
  - New `_onAudioCache()` shares `AudioCacheService` with the 听视频 page and
    writes a plain audio file (m4a/flac…) at the quality chosen in the panel.
    For multi-part videos the part inherits its parent episode's aid/bvid/cover,
    so episodes in a season no longer collapse onto the same video.
  - `_onDownload` routes to the audio path right after the "multi-part videos
    need an explicit part" check, so the interaction matches the video panel.
  - **Cache state is now checked per module**: audio against
    `AudioCacheService.isCached`, video against `cidSet` — previously an
    already-cached video made audio caching silently skip as "already cached".
  - The audio panel hides the **video** quality selector (it had no effect on
    the output and was misleading) and keeps only audio quality.
  - "Cache all" goes through the same entry point and follows the audio path.

中文摘要：修复视频页「音频缓存」实际缓存视频的问题。根因是视频/音频共用的缓存面板里，
`isAudio` 只用于「查看缓存」的跳转，点条目永远走视频下载分支，音频链路没接上。
现在音频走与「听视频」页相同的 `AudioCacheService`、按所选音质落盘纯音频文件；
分P 继承所属分集的 aid/bvid；缓存状态按模块分开判断；音频面板只保留音质选择。

Downloads are below.

### PiliBabel v3.5.2

**Short names now actually apply where they matter: titles and the comment
section.** Plus the two previous releases are summarised below.

- **The abbreviation rule is wired up — 31 UI surfaces.** Until now `txTight()`
  existed but nothing called it, so the full/short rule never fired. It now
  covers:
  - **23 list / card titles** — video cards (H/V), dynamic video & extra cards,
    live cards, embedded opus cards, audio lists, download list & detail,
    article list, search suggestions, messages, member pages;
  - **7 navigation labels** — home tabs, the three bottom-bar variants, drawer,
    rail (including the rail width measurement, which must render the same
    form as the label or the width comes out wrong);
  - **the comment section** — comment bodies now pick the short form too,
    because a comment section *is* the community.
- **Result (same data, measured):**

  | Term | Title / comments | Body text |
  |---|---|---|
  | 绝区零 | ゼンゼロ / 젠존제 / ZZZ | ゼンレスゾーンゼロ / 젠레스 존 제로 / Zenless Zone Zero |
  | 崩坏：星穹铁道 | スタレ / 붕스 / HSR | 崩壊:スターレイル / 붕괴: 스타레일 / Honkai: Star Rail |
  | 蔚蓝档案 | ブルアカ / 블아 / BA | ブルーアーカイブ / 블루 아카이브 / Blue Archive |
  | 明日方舟 | アクナイ / 명방 / AK | アークナイツ / 명일방주 / Arknights |

- New helper `uiTxTight(src)`. Glossary entries marked as *inferred* are **live
  and in normal use** — the yellow highlight in the reference sheet only
  distinguishes official sources from inferred ones; it is not a to-do.

中文摘要：简称机制此前只有实现、没有调用方，实际没生效。本版接入 **31 处窄位界面**——
列表/卡片标题 23 处、导航标签 7 处（含侧栏宽度测量，必须与渲染同形态）、
评论区正文（评论区本身就是社区语境）。效果：标题与评论区用 ゼンゼロ / スタレ /
ブルアカ / アクナイ 这类通行简称，正文才用全称。术语表中标记为「推断」的条目
**已正常启用**，标黄只用于区分来源，不是待办。

---

### PiliBabel v3.5.1

**New: Arknights (明日方舟) glossary — the 8th game.**
**Fixed: three kinds of error popups (malformed retry URL / credential leak / type-error crash).**

- **Arknights glossary (5,663 terms).** Official data from all five servers
  (CN 简中 / TW 繁中 / EN / JA / KR, `ArknightsAssets/ArknightsGamedata` client
  data tables, auto-synced daily), joined by the same in-game IDs — official
  text, not machine translation. Covers operators / NPCs / enemies / items /
  skills. Traditional Chinese comes straight from the TW server (no conversion).
  Game title carries community short forms per our slang-first policy:
  アークナイツ→**アクナイ**, 명일방주→**명방**, Arknights→**AK**.
- **Fixed the malformed retry URL (`https://https//app.bilibili.com/...`).**
  The host list stores full URLs (`https://app.bilibili.com`), but the
  host-switch retry composed `scheme://$host` with it, producing
  `https://https://app.bilibili.com` — exactly the broken URL in the error
  popups; every such retry was doomed. Worse, the "current host" comparison
  compared a bare hostname against full URLs and never matched, so host
  switching had never actually switched. Both fixed.
- **Fixed error popups leaking the full request URL.** Toasts appended the raw
  request URI, whose query string contains `access_key` / `sign` credentials —
  one screenshot and they are out. Popups now show only `scheme://host + path`
  (truncated), with a space between message and URL.
- **Hardened the cookie header handling.** dio headers are
  `Map<String, dynamic>`; when the cookie header holds a List, the previous
  `as String?` cast threw
  `type 'List<dynamic>' is not a subtype of type 'String'` — the most likely
  source of that popup. Both String and List are now accepted. Per user
  decision, raw type-error text is still shown verbatim (to help future
  diagnosis) until the root cause is fully pinned down.

中文摘要：新增《明日方舟》术语表（五服官方数据按 ID 对齐，5663 条，繁中为台服官方数据）；
修复换主机重试拼出 `https://https//...` 坏地址（且换主机从未真正生效）的根因；
修复错误弹窗泄露带 `access_key`/`sign` 的完整 URL（现只显示 host+path 并截断）；
兼容 cookie 头为 List 时的类型崩溃，类型错误信息按要求保留上屏以便查证。

---

### PiliBabel v3.5.0

**New: game glossary + full/short name mechanism.** UI translation now uses
official localized names for game proper nouns instead of leaving them to the
model.

- **Seven games, five languages, ~4,900 core terms embedded**: Genshin Impact /
  Honkai: Star Rail / Zenless Zone Zero / Wuthering Waves / Honkai Impact 3rd /
  Blue Archive / Goddess of Victory: NIKKE. Sources: official HoYoWiki API,
  game-extracted text (StarRailRes / ZenlessRes), and community wikis
  (Fandom / BWIKI), aligned by official IDs — not machine translation.
- **Two activation paths**: (1) exact match — any-language full or short form of
  a term returns the official name directly (no cache, no request, cannot be
  overridden by the model); (2) prompt injection — terms found in the batch are
  forced onto the model via the system prompt.
- **Full/short name mechanism (no longer hard-coded per phrase)**: official and
  community short forms (ゼンレスゾーンゼロ→ゼンゼロ, 崩壊:スターレイル→スタレ,
  ブルーアーカイブ→ブルアカ, Wuthering Waves→WuWa…) are first-class. Bilibili
  gaming comment sections *are* the community, so community slang is legitimate
  and preferred: any term with an established short form defaults to it;
  body-text width expands to the full name. New `txTight()` for narrow spots
  (list titles / buttons / tabs).
- The old hard-coded `'绝区零': 'ゼンゼロ'` pin was removed — it now falls out of
  the general mechanism. Prompt revision +1 (9): old translation caches are
  retranslated once after upgrade.

中文摘要：内嵌七款游戏五语核心术语表（约 4900 条，官方渠道按 ID 精确对齐）；
命中术语直接返回官方译名 + 批量翻译注入提示词双链路；全称/简称通用机制——
社区俚语简称（ゼンゼロ/スタレ/ブルアカ/WuWa 等）直接转正、默认使用，
正文宽度才展开全称；移除「绝区零→ゼンゼロ」硬编码。

Downloads are below.

### PiliBabel v3.4.10

**The real root cause: an invalid `4096` bit OR-ed into `fnval` made **every audio stream fetch** be rejected with `-400 请求错误`. This is why "video downloads all work, audio downloads all fail".**

**Symptom.** Every "download audio to local" attempt failed with `错误(-400): 请求错误`, with byte-identical text, while "download video to local" worked fine.

**Root cause.** The two audio fetch paths (download-audio and cache-audio) sent `fnval: 4048 | 4096` = **8144**. Per the bilibili playurl spec, `fnval` is a bitmask whose valid bits are only `1` (mp4) / `16` (dash) / `32` / `64` (HDR) / `128` (4K) / `256` (Dolby) — **`4096` is not a valid bit**. The video DASH path uses the default `4048` and always worked; adding `4096` makes the whole request invalid, so the server rejects it at the parameter-parsing stage with `-400`. That is also why it failed every single time with exactly the same message.

**Fix.** Both paths are back to `fnval: 4048` without the 4096 bit. Hi-Res tracks are delivered as part of the DASH response anyway; that bit was never needed.

Note: this has nothing to do with the audio/video merging feature — merging runs *after* a successful fetch, so a failed fetch never reaches it.

Downloads are below.

### PiliBabel v3.4.9

**Fixes `-400 请求错误` when downloading video/audio to a local folder: play-url parameters now come from the authoritative video-detail response.**

The v3.4.8 diagnostic release revealed the real error: `错误(-400): 请求错误` — meaning the **request parameters themselves were invalid**, not a login or risk-control problem.

**Root cause.** The working "cache audio" path uses the authoritative values returned by the video-detail API (`videoDetail.aid / bvid / cid`). "Download to local" instead used page state — `aid`, `bvid`, and `seasonCid ?? cid.value`. Here `seasonCid` is the **item selected inside a collection**, which is not always the cid currently being played. Whenever the two fall out of sync (just switched part, just tapped a collection entry, detail not loaded yet), `cid` no longer matches `bvid`, and the server rejects the request with `-400 请求错误`.

**Fix.** Both download calls now **prefer the authoritative `aid` / `bvid` / `cid` from the detail response**, falling back to page state only when unavailable. `cid` no longer uses `seasonCid` but the currently playing one — matching where the audio-cache path gets its parameters.

Downloads are below.

### PiliBabel v3.4.8

**Diagnostic release: a failed play-url fetch now shows the server's actual reason instead of a bare generic message.**

In v3.4.7 the failure toast contained only "failed to fetch stream, cannot download locally" with no cause at all — because all three fetch paths only matched the `Success` case and **discarded the code / message the server returned**.

This release adds `_fetchErrReason`, which appends `Error.errMsg` to the message, e.g. "failed to fetch stream, cannot download locally: 错误(-404): …". A failure now immediately tells you whether it is a login/session problem, risk control, a video with no audio stream, or a bad URL — no more guessing.

Everything else (bangumi parameter fix, persistent failed records for retry, 绝区零 → ゼンゼロ) is as in v3.4.7.

Downloads are below.

### PiliBabel v3.4.7

**Fixes "failed to fetch stream" when downloading audio/video to a local folder; failed fetches now leave a retryable record; Japanese "绝区零" is pinned to "ゼンゼロ".**

**Root cause of the stream-fetch failure (a genuine bug).** All three fetch paths in the download service (single-file video / DASH high-quality video / audio) hard-coded `videoType: VideoType.ugc` and **never passed `seasonId` / `epid`**. A bangumi (PGC) item requires `ep_id` / `season_id` when requesting `playurl`; without them the server simply returns no stream — so the whole download fails at the very first step and the user sees "failed to fetch stream, cannot download locally". This explains why **some** videos always failed: every bangumi-type item hit it. All three paths now use `epId == null ? ugc : pgc` and carry `epid` / `seasonId`; the video page passes them down as well (null for UGC).

**Failed fetches now leave a record.** Previously a fetch failure only showed a toast — nothing appeared in the list, so the user could neither see "this one was attempted and failed" nor retry. A `failed` record is now written, visible under "Offline cache → Download video / Download audio", where the user can tap "Re-download" to retry. (The placeholder path never creates a real file; the record's `failed` flag is what the list keys on.)

**Japanese pinned translation:** `绝区零` → `ゼンゼロ` (a game proper noun; the model tends to produce long, inconsistent renderings like 「ゼンレスゾーンゼロ」, so it is pinned via the manual translation table).

Downloads are below.

### PiliBabel v3.4.6

**The offline-cache screen is now four sibling tabs; translation gains a "parallel variants share one style" rule; the APK slimming takes effect.**

**Cache screen restructured.** "Mine → Offline cache" used to offer three entries — Cached videos / Cached audio / Download status — and the last one required another tap into a second-level page that held Download video / Download audio. All four are now **sibling tabs on one level**: **Cached videos / Cached audio / Download video / Download audio**. No more nested navigation. (The old "Download status" page is kept for existing entry points, but the main screen no longer requires it.)

**New translation rule: parallel variants must share one style.** The model previously rendered structurally parallel items in inconsistent styles — e.g. in Japanese it turned the "cache video" label into a verb phrase while rendering "cache audio" as a noun compound, so the two did not read as a set. The prompt now requires that structurally parallel items use **the same word-formation pattern** — same word order and same grammatical form, differing only in the object noun. If the source is "noun + noun", the translation is a noun compound; if it is "verb + object", the translation is verb + object. This applies to **every target language**, not just Japanese. Because the cache holds the old, inconsistent translations, `promptRevision` is bumped to 8 so those entries are re-translated once.

**APK slimming.** The release build now passes `--target-platform android-arm,android-arm64` (alongside `abiFilters`), dropping the x86/x86_64 FFmpeg native libraries. This release exists to verify the actual size reduction.

Downloads are below.

### PiliBabel v3.4.5

**Fixes the leftover silent video after merging in v3.4.4: a folder used to end up with both "xxx (1080P+).mp4" (silent) and "xxx (合并).mp4" (with sound).**

**Cause.** The merged output was given a **new name** via `uniquePath` (`title (合并).mp4`), and only then did the code try to delete the original video track. The deletion was a single `deleteSync`, but the downloader had only just closed its write handle — on some platforms (especially Windows) the file is briefly still held open. The delete failed, the failure was silently swallowed, and the silent original video stayed behind. Hence two files.

**Fix.**
1. Merging now writes to a **temporary file** and only moves it into place after a non-empty check, so a half-written output can never be left behind.
2. Deleting the split tracks now **retries** (up to 6 attempts, 150 ms apart) to let the holding process release the handle.
3. After a successful delete, the merged file is **renamed to the original video's name** (quality suffix preserved, e.g. `title (1080P+).mp4`) — so the folder ends up with exactly **one** file, named consistently with single-file tiers, and no stray "(合并)" file.
4. If the original video track genuinely cannot be deleted (extreme locking), the merged file is kept and its path returned — better an extra file than losing the one the user can actually play.

**No "(合并)" in the exported filename.** The merged output finally uses the **video's own title** (quality suffix preserved, e.g. `title (1080P+).mp4`). The parenthesis marker was only an internal implementation detail and has no business appearing in a filename the user sees.

**Smaller APK.** Bundling FFmpeg had pushed the APK from 75.9 MB to 105.2 MB. The `_min` variant is already the smallest feature set, but it ships `.so` files for five CPU architectures by default. It is now limited to the two a phone actually needs — `arm64-v8a` (modern devices) and `armeabi-v7a` (older 32-bit ones) — dropping x86/x86_64, which only emulators and a handful of ChromeOS devices use. This should save well over ten megabytes. Desktop builds (Windows/Linux) are unaffected.

Downloads are below.

### PiliBabel v3.4.4

**High-quality downloads are now merged into a single playable video, and the false "file deleted" warning during downloads is fixed.**

- **High-quality downloads (1080P60 / 4K / HDR / Dolby / 8K) are merged automatically.** At those tiers bilibili only serves a DASH **split stream**, so the files on disk used to be "video track + audio track" — neither playable on its own, and users would wonder why an extra audio file appeared. Once both tracks finish downloading, the FFmpeg bundled inside the app performs a **container-level remux (`-c copy`, no re-encoding)** into a single MP4 with the index moved to the front (`-movflags +faststart`), playable by double-clicking; the two split files are then deleted. If merging fails, the split tracks are kept and the app says so explicitly — never "you downloaded it and got nothing". **No quality tier is restricted**; every tier remains selectable.
- **FFmpeg ships inside the app** via `ffmpeg_kit_flutter_new_min` (smallest variant, no GPL components). On Android it goes into the APK's native libraries, on Windows/Linux into the installer — **users never have to install ffmpeg themselves**, and behaviour is identical on all three platforms. (Android minSdk raised to 24 accordingly; Linux builds now install `libjson-glib-dev`.)
- **No more false "local file deleted" while downloading.** `fileMissing` checks the file live, and during a download the file hasn't been written yet, so it was always true — the UI showed a progress bar and a red "file deleted" line at the same time. A new `shouldCheckIntegrity` (only when done or failed) gates the check; both the red line and the "re-download / clean record" menu now use it.

Downloads are below.

### PiliBabel v3.4.3

**Fixes a regression introduced in v3.4.2: cache-screen covers grew again.**

**Cause.** In v3.4.2 I removed the fixed cover height from `DetailItem` on the grounds that "its grid uses a fixed `mainAxisExtent` of 100". **That premise was wrong** — `DetailItem` is reused by two different grids:
- "Cached videos / Folders": hard-coded `mainAxisExtent: 100`
- "Currently caching / Download search": uses `GridMixin`, which grows to 148 when "show full title" is enabled

With no fixed height, it derived its cover from the available height again on the latter two pages, so the cover grew back.

**Fix.** `DetailItem` again pins its own cover height, computed against the **shortest** container: `100 − 5 px padding top and bottom = 90`. A new constant `Style.cardHCoverHeightCompact` documents this, so a future change can't re-break it by reasoning about only one of the two containers.

**Full audit included.** Every horizontal-card cover was scanned: the other 26 are already pinned; the 9 unpinned ones were verified to be **vertical** cards (cover inside a `Column`, width-driven, unaffected by container height), and only `DownloadFolderCard` sits in a `Row` — but it is used solely by the fixed-height-100 grid, so it is safe.

Downloads are below.

### PiliBabel v3.4.2

**Root-cause fix for the "video cover grows" family of bugs, plus two layout defects on the cache screen.**

- **The cover-height contract is now a single constant** (`Style.cardHCoverHeight`). The root cause: in a horizontal card the cover uses `AspectRatio`, and a `Row` gives children unbounded width — so `AspectRatio` derives its **width from the available height**. Grid `mainAxisExtent` in turn grows by 38 when "show full title" is on, which meant **every card had to remember to pin its own cover height**. That contract was duplicated across 20+ files, so it could only be fixed one reported card at a time. 26 horizontal cards and skeletons now use the shared constant: extra cell height goes to the text column only, and cover size is constant.
- **Cache screen: "cover shrank but the text column didn't narrow back".** `DetailItem` (cached videos / currently caching / folders) lives in a grid whose `mainAxisExtent` is a fixed 100, so it never needed a fixed-height box; an extra `SizedBox` taller than the available height (100 − 5 px padding top and bottom = 90) squeezed the cover while the row still allocated the old width to the text column. Removed — proportions are correct again.
- **Module bar scrolls horizontally.** "Cache video / Cache audio / Download status" get noticeably longer in some languages; a fixed `Row` pushed the right-most label off-screen with no way to see it. It now scrolls sideways when needed.
- **"Download status" is no longer tinted with the theme colour.** It is an entry point, not a module switch, so it now uses exactly the same styling as an unselected module button (`colorScheme.outline`, 13 px) instead of looking selected.

Downloads are below.

### PiliBabel v3.4.1

**Three cache/download fixes, plus automatic collection sub-folders for local downloads.**

- **Failed cache items can be retried now.** Previously, tapping a failed item jumped to the "Currently caching" page — which only lists queued tasks, so a failed entry could do nothing there — while "Re-cache" was buried in the top-right menu. The result was exactly "there is no re-download button and tapping does nothing". Now:
  - tapping a failed item **re-caches it directly**;
  - the cover shows a **visible "Re-cache" button**, no menu needed.
- **Covers in "Currently caching / cache list" no longer grow.** `DetailItem`'s cover is also a `Row` + `AspectRatio` (width derived from available height), so it grew when "show full title" made the grid cell taller. It is now pinned to its original height.
- **The cache/download pages open on the tab that matches the entry point.**
  - "Cache video" → the cache screen opens on **Cached videos**; "Cache audio" → **Cached audio**. (Previously it always reused whatever module you last visited, so tapping "cache audio" could land on audio and tapping "cache video" could also land on audio.)
  - "Download video / Download audio" → the download screen opens on the matching tab.
- **Automatic collection sub-folders.** When downloading to a local folder, if the video belongs to a collection (`ugc_season`), a sub-folder named after the **collection title** is created inside your chosen folder; a plain multi-part video uses the video title instead. Later episodes of the same collection land in the same folder automatically. Collection names are sanitised (illegal characters such as `\ / : * ? " < > |` removed, over-long names truncated).

Downloads are below.

### PiliBabel v3.4.0

**Wrap-up release for this whole round (3.0.5 → 3.4.0).** This is the version that closes the round.

The round's theme was overseas-network experience, parity with the official app, and landing the AI translation layer. What 3.4.0 itself does:

- **Analyzer cleaned up** — `flutter analyze` reports **0 errors / 0 warnings**; infos went **373 → 53** (the remainder are items deliberately kept, itemised with reasons in `docs/outstanding.md`). 296 `prefer_const_constructors` and friends were fixed in bulk via CI's `dart fix --apply`; the rest (cascades, anonymous types, `onReorder` migration, `cancel_subscriptions`, context guards) were done by hand and verified by a real compile.
- **Second pass on video-cover sizing** — thirteen more cards (history, favourites for videos/bangumi/columns/notes, member favourites, member search, season series, rankings, article search, subscriptions, comment search, and the bangumi skeleton) still enlarged their cover when "show full title" made the grid cell taller. All covers are now pinned to their original height, so the toggle no longer changes cover size anywhere.
- **UP (uploader) profile translation completed** — the "大会员 / 年度大会员" badge, the personal signature, "xx 人为 TA 充电" and "xx 人加入大航海", the IP-location line and the uploader's own category tags (both come from the same server-provided `spaceTag`), the "主页 / 动态 / 投稿" tab titles, every follow-button state, the follow date, and "等 N 人也关注了 TA" now all go through `uiTx` / `uiTxP`.
- **Documentation closed out** — all 44 language READMEs carry an AI-translation note; the English and Chinese README changelogs are brought up to 3.4.0; what is outstanding, what is blocked, what was deliberately not done, and how the app knowingly differs from the official client are documented in `docs/outstanding.md` and `docs/known-differences-vs-official.md`.
- **Repository tidied** — every temporary `diag/**` diagnostic branch deleted; only `feat/ai-ui-translate` and `main` remain on the remote (plus the local working branch `work/v3.3.7-fixes`).
- **Explicitly not doing**: swapping the player kernel (decided for this round), migrating the home feed / main search / dynamics main feed to gRPC (missing proto definitions, or the gRPC payload degrades rich text).

The three changes from this round that matter most to users:
1. **Image pipeline now connects directly** — fixes "covers only appear after a pull-to-refresh" and removes the tunnel-flooding failure that had taken the whole data layer down.
2. **Data requests connect directly by default** — noticeably faster loading than 3.0.5, with a switch to revert.
3. **Audio and video use multi-connection segmented transfer by default** — the buffer keeps ahead of the playhead, seeking is much faster, and it no longer crashes or hangs.

See the README's "Changelog: 2.6.x → 3.4.0" and the individual 3.3.x entries below for the full itemisation.

Downloads are below.

### PiliBabel v3.3.6

**gRPC host order fix - the comment section and the dynamic feed work again.**

- Every gRPC call was going to `grpc.biliapi.net` first. That is the official native gRPC host, and it reports `Grpc-Status` in HTTP/2 trailers; our client talks HTTP/1.1 through Dio, never sees trailers, so the status header was simply missing and every call was treated as a failure. The comment section sat on "tap to retry" forever and the dynamic feed's media never resolved.
- The host order is back to what it was before the network rework: `app.bilibili.com` first (the App-side host returns `Grpc-Status` in the response headers), with `grpc.biliapi.net` kept as the failover.
- The error text also spells out what actually came back now - `grpc-status`, `bili-status-code`, the HTTP status and the request URL - so a failure reads as a reason instead of an empty retry button.

Everything from v3.3.5 is included as well: the cached-audio fixes (a finished task no longer leaves a stuck 100% progress bar, and deleting a finished task no longer deletes the shared audio file), the re-cache / re-download actions on all four cache and download entries, the analyze cleanup, and the selective upstream picks.

Downloads are below.

### PiliBabel v3.0.4

**Overseas playback stalls, targeted: the play-4s-freeze-4s cycle**

- The CDN speed probe now downloads **512KB** per node instead of 64KB. Overseas throttling on Bilibili edges kicks in *after* a burst allowance — a 64KB probe fits entirely inside it, so fast and throttled nodes measured the same and the probe was useless. 512KB measures sustained throughput; a throttled node (~100KB/s) now times out and gets discarded.
- Speed results are now **persisted across sessions** (valid 7 days). They used to live in memory for 30 minutes only, so the first videos after every app start were back to guessing nodes statically. Restarting now picks up last session's measured best edge; background re-probes keep healing network changes.
- With no measurements available, the static fallback now prefers edges in tiers: Akamai global (anycast) > Bilibili overseas upos mirrors (mirror*ov) > HK edges (cn-hk-eq-bcache / bilivideo.tv), instead of the server's own listing order.

**Also**

- The release notes shown in the "new version" dialog are now run through the AI translation layer: the dialog opens with the original text and refreshes automatically once the translation arrives (cached per language).

Everything inherited from PiliNara / PiliPlus is unchanged.

Downloads are below.

### PiliBabel v3.0.3

**Fixed: the "server error" popup on every single video**

- Opening a video fired a request for player metadata (subtitle list, chapter timeline, resume position). That request was missing a Referer header — and with the app's User-Agent now presenting a browser fingerprint, a browser UA **without** a Referer is exactly what the server-side risk control treats as a spoofed browser and rejects. Result: one scary "server error + URL" toast per video, and the metadata (resume position, subtitles, chapters) silently lost every time.
- The request now sends the same Referer the desktop web uses.
- Belt and braces: this metadata is non-fatal (playback itself goes through the app-source gRPC path), so if the server still rejects it, the failure now degrades silently instead of popping a toast on every video.

Everything inherited from PiliNara / PiliPlus is unchanged.

Downloads are below.

### PiliBabel v3.0.2

**The overseas performance release: closing the gap with the official app at the transport layer**

If you use PiliBabel outside mainland China, this release targets the single biggest reason it felt slower than the official app in *every* network area — video loading, comments, feed refresh, dynamics:

**HTTP/2 multiplexing is now on by default**

- Every request the app makes — including the app-API feeds and gRPC comments — used to run over HTTP/1.1, where each concurrent request builds its own connection: on a high-latency overseas link that's 2–3 extra round trips before the first byte of every single request.
- The official app multiplexes everything over a few long-lived HTTP/2 connections. PiliBabel now does the same, app-wide. This is the change that makes comments, feeds, dynamics and playback startup feel dramatically closer to the official client abroad.
- Users who explicitly turned HTTP/2 off in settings keep their choice.

**Connection pre-warm on launch**

- 1.5 seconds after startup the app quietly opens connections to `api.bilibili.com` and `app.bilibili.com` (DNS + TCP + TLS), so your first feed refresh and everything after reuse warm connections instead of paying handshake costs again.

**A real browser User-Agent on web endpoints**

- Web-facing requests previously identified themselves as a bare `Dart/3.6` client — an obvious non-browser fingerprint that overseas IPs get rate-limited on. They now present a standard browser UA, matching the player's web fingerprint.

**Feed cover prefetch**

- Each page of the home feed prefetches the next ~10 covers into the image cache, so scrolling hits warm cache instead of waiting on overseas image requests.

**Also fixed**

- Vote badges in comments ("voted 'xxx'") now go through AI translation, matching the already-translated red/blue team prefixes.

**A note on dynamics**

- Migrating the dynamics feed to the gRPC endpoint was evaluated and deliberately skipped: the accessible gRPC dynamics API serves plain-text bodies (no rich text / emotes), which would *downgrade* content. The dynamics endpoint already sits on the main API domain and benefits from everything above.

Everything inherited from PiliNara / PiliPlus is unchanged.

Downloads are below.

### PiliBabel v2.6.6

**The quality pickers now point you at the tier you probably want**

**New: a recommended tier, highlighted, in the download quality pickers**

- The video / audio quality pickers offer many tiers, and most of them never show up in the official app's interface — easy to get lost.
- The picker now reads your *Settings → Audio & video* defaults (separate values for Wi-Fi and cellular), checks whether you are currently on Wi-Fi or cellular, and highlights the matching tier in **blue with a check mark**, plus a one-line note explaining what the highlight means.
- It is a hint, not a pre-selection: nothing is picked for you, the choice stays yours.
- If your configured tier isn't offered in the current list (e.g. you defaulted to 4K but 4K isn't available), the nearest tier below it is highlighted instead.
- All new strings go through the AI translation layer, as always.

Everything inherited from PiliNara / PiliPlus is unchanged.

Downloads are below.

### PiliBabel v2.6.5

**Premium-quality downloads actually work, and failed downloads can be retried in place**

**Fixed: downloading premium qualities (1080P60, 4K, Dolby, HDR, 8K) failed even with a logged-in premium account**

- The root cause is on the server side: above 1080P, those qualities exist **only as separate DASH streams**. The download-to-local path requested the single-muxed-MP4 endpoint (`fnval=1`), which tops out at 1080P even for premium accounts — for higher tiers it returns a downgraded stream, or no stream at all, which showed up as "download failed".
- Premium qualities now download through DASH: you get a **video track (`mp4`) plus an audio track (`m4a`)**, with the two downloads chained and their progress merged into one record tagged *split stream*. Players such as mpv / VLC can play the pair together or merge them later. 1080P and below remain a single, directly playable MP4 file exactly as before.
- The quality picker marks every above-1080P tier as *split-stream download* so there are no surprises.

**Fixed: Hi-Res audio could never be downloaded**

- The stream request was missing the Hi-Res flag (`fnval` bit 4096), so the Hi-Res (FLAC) track never appeared in the response — even for premium accounts, picking Hi-Res silently fell back to 320K.
- The flag is now sent; and whenever the chosen quality (video or audio) isn't available for your account, a toast tells you exactly which tier is being downloaded instead of failing silently.

**New: "Re-download" on the Download status page**

- On both the *Downloaded video* / *Downloaded audio* tabs, the three-dot menu now offers *Re-download* — visible only when the record is **failed** or its **local file is gone**.
- One tap restarts the download with the exact quality you picked last time: no need to find the video again or go through the quality pickers. Old records without stored quality fall back to 1080P / 192K.

Everything inherited from PiliNara / PiliPlus is unchanged.

Downloads are below.

### PiliBabel v2.6.4

**Audio cache polish: no duplicate caching, a progress line that tells the whole story, and a start toast**

**Fixed: the cache-audio button appeared while playing an already cached audio**

- Opening a cached audio from *Mine → Offline cache → Cached audio* plays the local file, but the top-right cache button was still there — tapping it cached the same audio all over again.
- While the player is on a local cached file, the cache entry is now hidden from both the top bar and the *More* menu. It comes back automatically if you switch to another, not-yet-cached track in the playlist. (Playing cached videos was already guarded this way.)

**Improved: the cache-audio progress row now shows speed and size**

- It used to show only a percentage. It now reads like `45% 358K/s 3.4M/12.6M` — percentage, current speed, and loaded / total size — using nothing but digits and the unit letters K / M / G, so every language can read it without translation.

**New: a start toast for cache audio**

- *Download to local* already announced itself with a small toast when the download started; caching audio stayed silent. Caching audio now shows `Caching audio: <title>`, AI-translated like every other string.

**Docs**

- The AI-written note at the bottom of the README was removed from every language version (the Taiwanese one keeps it).

Everything inherited from PiliNara / PiliPlus is unchanged.

Downloads are below.

### PiliBabel v2.6.3

**Download-to-local actually works, and you can see what happened to every download**

**Fixed: download-to-local failed, and the exported MP4 was 0 bytes**

- A `fnval=1` single muxed MP4 is signed *for its own host*. The app rewrote that host to another CDN, which the server rejects with 403 — so every candidate failed and the file that had already been created stayed at 0 bytes.
- Host rewriting is gone: the URL the server returned is tried first, with its backup URLs as fallbacks, exactly like the mature `DownloadHttp` path does for `durl`.
- The request now uses bilibili's own downloader User-Agent and a Referer with the trailing slash, matching the player's own headers.
- If every line fails, the empty file is removed instead of being left behind as a fake 0-byte video.

**New: Download status page**

- *Mine → Offline cache* now has a third button, *Download status*, next to *Cache video* / *Cache audio*.
- It splits into *Downloaded video* / *Downloaded audio*, and for every item shows the cover, the title, the UP name, how much has been downloaded out of the total size, and a progress bar while it is still downloading.
- If the local file is gone, the row says so: *Local file deleted*.
- The three-dot menu offers *Delete* (removes the local file; the row stays and becomes *Local file deleted*) and *Clean up record* (only enabled once the file is missing — that is what finally removes the row). Deleting asks for confirmation first.

**Fixed: translations left over from the previous language**

- The translation cache was a flat *source → translation* map with no language dimension. Switching language cleared it, but requests still in flight when you switched came back afterwards and were written into the cache as if they belonged to the new language — a handful of strings (often UP names or titles) stayed in the old language forever and survived restarts, leaving manual cache-clearing as the only cure.
- The cache is now bucketed per target language, and every in-flight request writes into the language it was issued for. Switching language therefore keeps the previous language's translations available (switching back is instant) without ever mixing them into the new one.

**New: Russian README**

- `README.ru.md`, with the same screenshots as the English one; every language version now links to it.

Everything inherited from PiliNara / PiliPlus is unchanged.

Downloads are below.

### PiliBabel v2.6.2

**Cache audio, and download to a folder you own**

Two things upstream PiliNara / PiliPlus don't do — and the main reason you might want this fork.

**Cache audio (audio-only offline cache)**

- A *Cache audio* entry sits right below *Cache video* in the video page menu, and a dedicated cache-audio button sits left of the sort / sleep-timer / more buttons in the listen-video page top bar.
- Pick the quality tier: Hi-Res lossless, Dolby Atmos, 192K, 132K or 64K — the same preset list the video quality picker uses.
- Files are written in their original container (`m4a` / `mp3` / `flac` / `wav` / `aac` / `ogg`) — no transcoding.
- The cache page is split into *Cached videos* / *Cached audio* and remembers the module you were on last time.
- Tapping a cached audio item opens the audio player; items delete one by one or in bulk.

**Download to local folder**

- *Download to local folder* is its own entry in the video page menu, right under *Cache audio* — caching inside the app and saving to a folder are two separate actions.
- It first asks *Download video* or *Download audio*, then asks for the quality tier (video quality / audio quality picker).
- Choose the target folder through the system file manager (Settings → *Download to local folder*); change or clear it any time. If it isn't configured yet, the folder picker opens on the spot.
- Video is fetched as a single muxed stream (`fnval=1`), so what lands on disk is a plain MP4 that any player can open.
- Audio keeps its original format, same as the in-app cache.
- Files are named after the video title and never overwrite an existing download.

Everything inherited from PiliNara / PiliPlus is unchanged.

Downloads are below.

### PiliBabel v2.6.1

**Cache audio, and download to a folder you own**

Two things upstream PiliNara / PiliPlus don't do — and the main reason you might want this fork.

**Cache audio (audio-only offline cache)**

- A *Cache audio* entry sits right below *Cache video* in the video page menu, and in the *More* menu of the listen-video page.
- Pick the quality tier: Hi-Res lossless, Dolby Atmos, 192K, 132K or 64K — the same preset list the video quality picker uses.
- Files are written in their original container (`m4a` / `mp3` / `flac` / `wav` / `aac` / `ogg`) — no transcoding.
- The cache page is split into *Cached videos* / *Cached audio* and remembers the module you were on last time.
- Tapping a cached audio item opens the audio player; items delete one by one or in bulk.

**Download to local folder**

- The cache menu now offers two branches: keep it inside the app, or write it to a folder you own.
- Choose that folder through the system file manager (Settings → *Download to local folder*); change or clear it any time. If it isn't configured yet, the app takes you straight to that setting.
- Video is fetched as a single muxed stream (`fnval=1`), so what lands on disk is a plain MP4 that any player can open.
- Audio keeps its original format, same as the in-app cache.
- Files are named after the video title and never overwrite an existing download.

Everything inherited from PiliNara / PiliPlus is unchanged.

Downloads are below.

### PiliBabel v2.5.1

**Cache audio**

- New "Cache audio" feature: save the audio track of a video (or of the listen-video page) to local storage.
- The download page is now split into two modules - Cached videos and Cached audio - and remembers the module you were last on.
- The entry sits right below "Cache video" in the video page menu, and in the "More" menu of the listen-video page.
- Pick any quality from Hi-Res lossless down to 64K, mirroring the video quality presets.
- Files are written in their original container (m4a / mp3 / flac / wav / aac / ogg) - no transcoding.
- Tapping a cached audio item opens the audio player; items can be deleted one by one or in bulk.

Downloads are below.

### PiliBabel v2.4.5

- Searching in Simplified Chinese no longer goes through AI translation: the query is sent as-is, and titles in the results stay in the original language.
- "Simplified Chinese" is now decided by glyph: the text must contain Han characters, contain no kana or Hangul, and every Han character must be a simplified or shared (inherited) form - traditional-only forms and Japanese shinjitai are excluded.
- Searching in a foreign language still translates the query into Chinese, and now also searches with the original text; both result sets are merged by rank with duplicates removed.

Downloads are below.

### PiliBabel v2.4.1

**Fixes**

- Android launcher icon: the adaptive icon was still taking its colours from the system theme on Android 12+ (`system_neutral2_700` foreground, `system_accent1_100` background) and shipped a `<monochrome>` layer, so devices showed a themed grey tower on a light purple tile instead of the new artwork. The adaptive icon is now fixed: a vector diagonal gradient from black (`#000000`) to blue (`#3a6da2`) with a pure white tower, and the Android 12+ colour overrides plus the monochrome layer are gone. Every device now shows the same icon.

### PiliBabel v2.4.0

**New icon**

- Android, Windows and Linux now share one icon: a pure white tower (`#ffffff`) on a diagonal gradient that runs from black (`#000000`) at the top-left to blue (`#3a6da2`) at the bottom-right. The shape, the canvas size and the tower's proportions are unchanged. The README logo and the tray icons use the same palette.

**Index Translate outage handling**

- On launch PiliBabel probes the built-in Bilibili Index Translate endpoint. If it is unavailable, an English notice explains the outage and offers `Got it` (change nothing, keep using the app) or `Use my own AI translation`. The second option walks you through 我的 → 设置 → AI 翻译 → 翻译引擎 and switches the engine to your own API configuration; if you have not set one up yet it simply opens that screen for you to fill in.
- If you were switched over by that prompt and the official endpoint later recovers, PiliBabel asks once whether to keep your current configuration or switch back to the Bilibili model, with the same guided animation. This notice is translated by your own AI translation setup.

Downloads are below.

### PiliBabel v2.3.12

**Fixes**

- Fixed a compile error introduced in 2.3.11 (a missing `}` closing the named parameters of the translation-engine picker), which broke the Linux build. The Index Translate outage detection and guided engine switch are unchanged.

Downloads are below.

### PiliBabel v2.3.11

**New**

- Startup health check for bilibili's built-in translation service (Index Translate). If the service is unavailable, an English dialog offers either to dismiss it or to switch to your own AI translation API. Choosing the latter walks you through Mine → Settings → AI Translation → Translation Engine and switches the engine for you.
- Once Index Translate recovers, and if you were moved to your own API by that outage dialog, a second dialog asks whether to keep your current setup or switch back to the free built-in model. This dialog is AI-translated.

Downloads are below.

### PiliBabel v2.3.10

**Changes**

- Japanese UI labels now use fixed short forms: 已关注 renders as "フォロー中" instead of the longer "フォローしました", and 关注 renders as "フォローする" instead of "フォロー". The short form applies only when an entry is a standalone label or button; the same words inside a sentence are still translated normally.
- The prompt revision was bumped to 6 so cached translations such as "フォローしました" are discarded and re-translated.

Downloads are below.

### PiliBabel v2.3.9

**Fixes**

- Fixed a regression from 2.3.8 where search history chips had their text pushed to the bottom and overlapping the chip's lower edge. History chips are now sized by their own line count instead of a single shared fixed height, so short keywords keep their normal height and long keywords grow the chip with even padding.

Downloads are below.

### PiliBabel v2.3.8

**Fixes**

- Search history: long keywords that wrap to multiple lines were squeezed together. The history item height is now computed from the actual line count instead of being fixed to a single line.
- Search keywords were being picked up by the AI translator. User input such as search history and search suggestions is no longer sent for translation, so question-like keywords (e.g. "AI发展到什么程度了") can no longer be treated as a prompt, answered, and written back into the search history.

Downloads are below.

### PiliBabel v2.3.7

Fixes two output problems in image translation.

- When an image contains only a character or two, the model could degenerate into endless repetition, emitting empty "original / translation" pairs or looping the same one or two lines. The prompt only said how many groups to split the text into, with no stop condition, so the model kept padding when there was nothing left to enumerate. It now states that each group may appear only once, that no empty entries may be added, and that the model must stop as soon as it notices a repeat. A `max_tokens` cap was also added.
- The image description was frequently skipped. It is now mandatory, and the output is post-processed to drop empty entries, truncate repeated loops and cap the total number of lines.

Downloads are below.

### PiliBabel v2.3.3

Fixes an intermittent "image download failed" error in image translation.

- Image translation now uses one shared HTTP client that honours the app's proxy settings and is rebuilt when the network changes. Previously each request created a bare `Dio()` that ignored the configured proxy and was never reset, so after a network switch or proxy reconnect it could keep failing with `SocketException: No route to host` (errno 113) until the app was restarted.
- Image downloads now set a connect timeout.
- Image downloads now retry each candidate URL once before giving up.

Downloads are below.

### PiliBabel v2.3.2

- The frozen-picture line switch from 2.3.0 did not compile: it passed the flag as a
  named argument on the recovery method, and the compiler refused it even though the
  parameter was declared. The flag now travels on a field that the recovery method reads
  once, which compiles and behaves the same. Nothing else changes.

Downloads are below.

### PiliBabel v2.0.0

Two milestones since 1.0.0: the whole interface can now be read in your own language, and
image translation reaches every corner of the app. A round-up of what changed in between.

**Translation itself**

- **Built-in engine, no API key.** PiliBabel ships with Bilibili's own free Index-Translate
  model, so translation works the moment you install it. Your own API settings are kept and
  can be switched back to at any time. The language list grew from 29 to 157 entries,
  keeping regional and script variants as separate entries rather than merging them.
- **The whole player, not just its chrome.** The listen-video page, chapter names on the
  progress bar and roughly two hundred strings that used to reach the screen untranslated
  - settings subtitles, danmaku presets, the log viewer, context menus, publish dialogs and
  more - all go through the translation table now.
- **Subtitles follow your interface language.** Bilibili pre-generates translated subtitle
  tracks server-side; PiliBabel now picks the one matching your interface language by
  scoring, and attaches the other as a secondary track.

**Image translation**

- Tap the corner button on a cover, a comment picture or an article illustration and the
  text in it is read, translated and the picture described. Around seventy files were
  touched so that every video cover in the app carries it - the home feed, dynamics,
  favourites, search, subscriptions, music, downloads, rankings, member pages and the live
  lists. Animated images are skipped on purpose, and quoted videos in dynamics are covered
  too.

**Reading long titles**

- English, French, German and Japanese titles are longer than the Chinese original, so a
  two-line cap used to cut them off. A new option in AI translation settings stretches the
  card blocks vertically - the home feed, member pages, rankings, live and search grids -
  and gives titles up to four lines. It follows the translation switch and can be turned
  off by hand.

**Comment and dynamics reading**

- **Expand comments by default** and **expand dynamics by default**, two switches under
  Settings - Other, open every "show more" without a tap. Both are off by default.

**Playback and appearance**

- Audio output on Android now prefers AudioTrack, matching Bilibili's own app, which fixes
  the half-beat lag on Bluetooth headsets.
- A truncated video segment on some CDN hosts used to leave audio playing over a black
  picture; bad hosts are now excluded per host, with ffmpeg stream reconnection.
- A Material You style theme and colour page with live preview cards, and LXGW WenKai
  embedded as the default font for both interface and danmaku.

**Reliability**

- Fixed a GetX pitfall where a widget that read no observable rendered as a grey block, and
  hooked up `FlutterError.onError` so build failures are recorded and visible in the app log
  instead of disappearing.

Downloads are below.

### PiliBabel v1.11.0

- **New: expand dynamics by default.** A switch under Settings - Other, right below the
  comment one, opens every "show more" in an uploader's dynamics so long posts read in full
  without a tap. Off by default.
- Quoted videos in dynamics now follow the title switch as well.

Downloads are below.

### PiliBabel v1.10.9

- **Quoted videos in dynamics follow the switch too.** When an uploader forwards someone
  else's video, that quoted card kept a single-line title no matter what the option said.
  Its title now shows two lines with the option on and one line with it off, matching the
  dynamics feed itself.

Downloads are below.

### PiliBabel v1.10.8

- Fixed a syntax error introduced in v1.10.7 by converting a grid delegate that lived
  inside a method instead of on a class; that file is back to its original form.
- The home feed grid delegate is still recomputed on every build, so the blocks follow the
  switch: on stretches them to four title lines, off puts them back right away.

Downloads are below.

### PiliBabel v1.10.7

**The home feed blocks now grow and shrink with the switch.**

- The grid delegate on the home feed was a `late final` field: it was computed once and
  then cached, so rebuilding the page never picked up the new height. It is a getter now
  and is recomputed on every build.
- Turning the option on stretches the home blocks to fit four title lines; turning it off
  puts them back immediately. The same applies to the member, ranking, live and search grids.

Downloads are below.

### PiliBabel v1.10.6

- **Turning the option off now actually shrinks the blocks back.** The grid reads its
  height when it is built, so switching the option off left the home feed blocks stretched
  until the page was recreated. Toggling the switch now forces a rebuild, so the home feed
  and the dynamics feed both return to their original size immediately.

Downloads are below.

### PiliBabel v1.10.5

- **The switch is now where it belongs.** "Show full video titles" lives in AI translation
  settings, right under "Enable AI translation" - the previous build had it on the wrong
  page, so it was not visible.
- **It follows the translation switch.** Turning AI translation on turns it on, turning it
  off turns it off, and you can still flip it by hand at any time.
- **Dynamics titles get two lines too.** A dynamics video title was capped at one line;
  with the option on it now takes two, and the dynamics entry grows with it. The same
  switch controls both the home feed and the dynamics feed.

Downloads are below.

### PiliBabel v1.10.4

- **The title option now has a switch of its own.** It sits in AI translation settings,
  right under the AI video assistant toggle, and is on by default - turn it off and cards
  go back to their original height and two-line titles.
- The taller block itself shipped in v1.10.3: the title area grows by 38px in every cover
  grid, so translated titles really do fit instead of being clipped.

Downloads are below.

### PiliBabel v1.10.3

**The extra title lines now actually fit.**

- Raising the title to four lines was not enough on its own: the card block has a fixed
  height, so the third and fourth lines were being clipped and only a sliver of the third
  line was visible - worse than before. The block is now genuinely taller: the title area
  grows by 38px in every cover grid (home recommendations, member pages, rankings, live
  lists, search) when the option is on.
- Comments can also be expanded by default now, from Settings - Other.

Downloads are below.

### PiliBabel v1.10.2

- Fixed a missing import that broke the v1.10.1 build.
- **New: expand comments by default.** A new switch under Settings - Other turns every
  "show more" in the comment section into an already-expanded state, so long comments are
  fully readable without a tap. Off by default.

Downloads are below.

### PiliBabel v1.10.1

- Fixed a broken settings key that made v1.10.0 fail to build.
- **New: expand comments by default.** A new switch under Settings - Other turns every
  "show more" in the comment section into an already-expanded state, so long comments are
  fully readable without a tap. Off by default.

Downloads are below.

### PiliBabel v1.10.0

**Long translated titles get room to breathe.**

- **Video blocks stretch when needed.** Titles translated into English, French, German or
  Japanese are longer than the Chinese original and were being cut off after two lines. The
  title area now takes up to four lines when the new option is on, and the block grows with it.
- **On by default, and yours to turn off.** The option follows the translation feature: it
  starts enabled, and can be switched off at any time in AI translation settings.

Downloads are below.

### PiliBabel v1.9.0

**Image translation is now everywhere, not just on some cards.**

- **Every video cover in the app has the button.** The dynamics feed - the one that was
  missing it - plus favourites, search, subscriptions, music, downloads, rankings, the
  member pages, the live lists and the rest. Around seventy files were covered in this pass,
  on top of the ones done earlier.
- **Comments, articles and quoted videos too.** Pictures in comments and article illustrations
  were already done; video covers embedded in articles and forwarded dynamics now carry the
  button as well.
- **One tap, one action.** Tapping the picture still opens it full size; only the button in
  its bottom-left corner starts a translation.

Downloads are below.

### PiliBabel v1.8.18

**The translate button on comment pictures actually responds now.**

- **Taps were being swallowed.** The comment image grid runs its own hit test and only ever
  recorded the grid cell itself, never asking the cell's children - so the button inside the
  picture never received a tap, and the grid's own handler opened the full-size image instead.
  The grid now lets its children hit test first. Tapping the picture still opens the full-size
  image; tapping the button in its bottom-left corner translates it.
- **Both dialog buttons look the same.** "Close" was drawn in the outline colour, which read as
  a disabled button. It uses the same colour as "Detect again" now.

Downloads are below.

### PiliBabel v1.8.17

**The covers that used to spin forever should stop doing that.**

- **The fetch is width-capped now.** A few covers were taking so long to come down that the
  whole request timed out before the model ever saw them - typically very large uploads on a
  slow image node. The picture is now requested at 720px wide and 60 quality, which is still
  plenty for reading the text, and the original is only used if that fails.
- **Downloads give up sooner.** Send and receive limits on the image fetch are 10 and 20
  seconds, so a stuck node no longer eats the whole budget before the fallback is tried.
- **Plain http image addresses are upgraded to https.** Some covers are served over http,
  which Android can stall on.

Downloads are below.

### PiliBabel v1.8.16

**Image translation: faster, and it now covers comments and articles.**

- **Much faster on big images.** Recognition used to fetch the original picture - often a
  megabyte or more - and upload it in full. It now asks the image service for a compressed
  copy first and only falls back to the original if that fails, which is where the long
  waits were coming from.
- **Comments and article illustrations too.** The button is no longer only on video covers:
  pictures in comments and images inside articles get it as well. It is called "image
  translation" everywhere now.
- **Animated images are skipped.** GIFs, and WebP files that carry an animation block, are
  refused with a short message instead of being sent for recognition.

Downloads are below.

### PiliBabel v1.8.15

**Cover recognition no longer gives up after 15 seconds.**

- **The wait was too short.** Reading a cover means downloading the image, uploading it and then
  waiting for a vision model to answer - far slower than plain text translation, and slower
  still on a poor connection. The 15 second limit was cutting the request off before the model
  could reply; it is now 60 seconds, which is what the HTTP layer was already allowing.
- **The timeout message says something useful.** Instead of the raw exception text, it now
  explains the wait and points at the "detect again" button.

Downloads are below.

### PiliBabel v1.8.14

**Cover translation now translates the text instead of reading it out.**

- **The prompt asks for a translation.** It was describing the writing on the cover in its
  original language - a Japanese interface got back the Chinese text it was looking at. It now
  asks for the text to be recognised and translated into the interface language first, and to
  describe the picture afterwards. Guessing at characters is still forbidden: only what is
  actually on the cover gets translated.
- **The dialog gained a "detect again" button.** Bottom left re-runs the recognition if the
  result is not good enough; bottom right closes it.

Downloads are below.

### PiliBabel v1.8.13

**Cover translation stops inventing text that is not there.**

- **The prompt now forbids guessing.** It asks for the text on the image, a description of what
  the image shows, and nothing else: no inferring, no filling in the blanks, no inventing
  characters that are not on the cover. Anything illegible or uncertain is to be reported as
  illegible rather than guessed at.

Downloads are below.

### PiliBabel v1.8.12

**Cover translation describes the picture, not just its text.**

- **The prompt changed.** It used to ask only for the text on the image and to answer "no text
  found" when there was none. It now asks for a translation of the text first and a
  description of what the image shows second, so a cover without any writing still comes back
  with something useful.

Downloads are below.

### PiliBabel v1.8.11

**The cover image is sent with its real format.**

- **Why the server answered 500.** The cover was always declared as `image/jpeg`, but the
  Bilibili CDN hands WebP to a mobile user agent. The server tried to decode WebP bytes as
  JPEG and failed. The format is now read from the image's own header - WebP, PNG, GIF and
  JPEG are all recognised.
- **A fallback for the data URI.** If the server rejects an inline image with a 5xx, the
  request is retried once with the plain image URL, which is how the endpoint originally
  expected to receive it.
- **Failures stay readable.** A failed image download, an empty response and an HTTP error
  each report themselves, so the reason is visible rather than guessed.

Downloads are below.

### PiliBabel v1.8.10

**Cover translation actually sends the image now.**

- **A string escape had swallowed the payload.** The base64 data URI was written with an
  escaped dollar sign, so instead of the encoded image the request carried the literal text
  `${base64Encode(bytes)}`. The escape is corrected.
- **Everything from 1.8.9 still applies.** The app downloads the cover itself (with the
  Referer the CDN expects) and sends it inline, so no server side fetch is left to fail;
  request failures surface their own message instead of a generic one; and the result dialog
  uses the same `SmartDialog` + `AlertDialog` + `ColorScheme` style as the update dialog.

Downloads are below.

### PiliBabel v1.8.9

**Cover translation works, and the dialog matches the rest of the app.**

- **The cover is fetched by the app now.** The image used to be handed to the model as a
  plain Bilibili CDN URL and the server did the fetching, which fails silently because that
  CDN expects a Referer. The app downloads the cover itself and sends it inline as a data
  URI, so there is no server side fetch left to fail.
- **Failures are readable.** The request layer no longer swallows its exceptions: a failed
  image download, an empty response or an HTTP error each surface as their own message in the
  dialog instead of the generic "no content returned".
- **The dialog follows the app theme.** It uses the same `SmartDialog` animation, `AlertDialog`
  and `ColorScheme` as the update dialog, so it picks up the current theme instead of being a
  hardcoded dark card.

Downloads are below.

### PiliBabel v1.8.8

**The cover translation strings go through the translation table again.**

- **Interface text is translated.** The progress toast, the dialog title and the close button
  were hardcoded while chasing the dialog bug; they run through the translation table now, the
  same way the rest of the app does. Failure messages use the template form so each distinct
  error does not turn into its own dictionary entry.
- **Everything else is unchanged from 1.8.7.** The result dialog is a plain container that does
  not depend on any Material context, failures are printed verbatim instead of being swallowed,
  and the button stays the topmost element of the cover stack with its original small size and
  a 28x28 tap target.

Downloads are below.

### PiliBabel v1.8.7

**The cover translation result now actually shows up.**

- **The dialog no longer fails to build.** It was an `AlertDialog`, which depends on
  `MaterialLocalizations`; the app level overlay that hosts it does not necessarily provide
  that context, so building it failed and all that was left was the dimmed barrier behind it.
  It is now a plain container that depends on nothing, with its own close button.
- **Failures are shown, not swallowed.** Whatever goes wrong - a request error, a timeout, an
  empty response - is printed verbatim in the dialog, so a failure can be read instead of
  guessed at.
- **Tap handling kept from 1.8.6.** The button is the topmost child of the cover stack, its
  tap target is a fixed 28x28 block, the visible icon stays at its original 13 pixels, and a
  press shows a toast and starts the spinner immediately.

Downloads are below.

### PiliBabel v1.8.6

**The cover translation button, take three.**

- **Build fix.** 1.8.4 and 1.8.5 never produced a release: 1.8.4 shipped with an unbalanced
  parenthesis and 1.8.5 called a dialog API this codebase does not have. Both are corrected.
- **Nothing can sit in front of the button.** It is now the last child of the cover stack,
  which makes it the topmost element and the first one a tap reaches. It used to be inserted
  right after the cover image, leaving the badges painted after it.
- **The dialog no longer depends on the card.** It opens through the app level dialog rather
  than the card's own context, so a list rebuild or a recycled card cannot swallow a result
  that has already arrived.
- **Immediate feedback.** A tap shows a toast and starts the button spinner before the request
  goes out, and the request carries a 15 second timeout.
- **Original size.** The visible button keeps its 13 pixel icon and 3 pixel padding; the tap
  target underneath is a fixed 28x28 block.

Downloads are below.

### PiliBabel v1.8.5

**The cover translation button is now the topmost element on the cover.**

- **Nothing can sit in front of it any more.** The button used to be inserted right after the
  cover image, which left the badges painted after it. Stack hit testing walks children from
  the last one backwards, so anything painted later gets first claim on a tap. The button is
  now the last child of the cover stack, making it the topmost element and the first one a tap
  reaches.
- **The dialog no longer depends on the card.** It opens through the app level dialog rather
  than the card's own context, so a list rebuild or a recycled card can no longer swallow a
  result that has already arrived.
- **Explicit hit area.** The tap target is a fixed 28x28 block with an opaque hit test, while
  the visible button keeps its original 13 pixel icon and 3 pixel padding.

Downloads are below.

### PiliBabel v1.8.4

**The cover translation button is now the topmost element on the cover.**

- **Nothing can sit in front of it any more.** The button used to be inserted right after the
  cover image, which left the badges painted after it. Stack hit testing walks children from
  the last one backwards, so anything painted later gets first claim on a tap. The button is
  now the last child of the cover stack, which makes it the topmost element and the first one
  a tap reaches.
- **The dialog no longer depends on the card.** It is opened through the app level dialog
  rather than the card's own context, so a list rebuild or a recycled card can no longer
  swallow a result that already arrived.
- **Explicit hit area.** The tap target is a fixed 28x28 block with an opaque hit test, while
  the visible button keeps its original 13 pixel icon and 3 pixel padding.

Downloads are below.

### PiliBabel v1.8.3

**The cover translation button reacts the moment you press it.**

- **Immediate feedback on press.** A tap now shows a toast and starts the button spinner
  before the request goes out, so there is never a silent gap between pressing and seeing
  something.
- **The request can no longer hang.** It carries a 15 second timeout; a stalled connection
  ends in the failure dialog instead of leaving the button spinning forever, which is what a
  dead button looked like from the outside.
- **Back to the old size.** The icon is 13 again with the original 3 pixel padding, so the
  button looks exactly as it did before. The tap area underneath is an invisible 28x28, which
  is what makes it easy to hit.
- **Ripple instead of a bare gesture detector.** The button now uses an `InkWell` inside a
  transparent `Material`, so a press is visibly acknowledged.

Downloads are below.

### PiliBabel v1.8.2

**The cover translation button is back.**

- **Why it vanished in 1.8.1.** The button's state container had been simplified to a plain
  widget, and the `Obx` wrapper around it was left with no observable to read. GetX throws
  when an `Obx` builder reads nothing, so the whole button subtree failed to build and simply
  was not drawn. The same mistake sat in the dialog body on the branch that shows a
  successful translation.
- **What changed.** The button no longer wraps a stateless container in `Obx` - it has no
  reason to rebuild when a translation lands. The dialog keeps `Obx` only where the label
  genuinely reads the translation, and the body is a plain `Text`.
- **Kept from 1.8.1.** The larger tap target (a fixed 32x32 area with an opaque hit test) and
  the guarantee that every tap ends in a dialog, whether the request succeeds or fails.

Downloads are below.

### PiliBabel v1.8.1

**The cover translation button answers every time it is pressed.**

- **No more dead taps.** The button used to bail out silently in three cases: an empty cover
  URL, the translation service not being registered yet, and the request throwing an
  exception. Any of them made a tap do nothing at all - not even a spinner. All three now end
  in a dialog: the translation on success, and the reason for the failure otherwise.
- **Bigger tap target.** The icon grew from 13 to 19, and the button now reserves a fixed
  32x32 area with an opaque hit test, so the padding around the icon is tappable as well.
- **Tooltip removed from the tap path.** It sat between the gesture detector and the icon and
  could swallow the press on some platforms.

Downloads are below.

### PiliBabel v1.8.0

**Subtitles and covers translate themselves now.**

- **Built-in Chinese subtitles are translated.** When a video ships a Chinese subtitle track
  (including Bilibili's `ai-zh` auto-generated one) and the interface language is anything
  other than Simplified Chinese, that track is opened automatically and its lines are
  translated into the interface language. Simplified Chinese is left alone, since the source
  is already Simplified Chinese, and a video with no subtitles keeps them off. Auto-opening
  only applies while the subtitle preference is still at its default; if you have picked a
  preference yourself, your choice wins. Translation itself is not optional: whatever Chinese
  track is on screen gets translated.
- **Cover translation.** Every video cover now carries a small button in its bottom-left
  corner. Tapping it asks the built-in multimodal model what the text on that cover says and
  shows the answer in the interface language; a cover with no text says so. The request only
  goes out when you tap.
- **Badges translate too.** The charging-exclusive and interactive-video labels next to the
  video title, and the badges on video cards, used to be hardcoded or taken straight from the
  API and stayed Chinese. They go through the translation table now.
- **Search boxes on the list pages.** Watch history, favourites, following and watch-later
  each have their own search box, and typing in the interface language found nothing because
  Bilibili's search only understands the Chinese original. They now resolve the query the
  same way the video search page does, and fall back to exactly what you typed when
  translation is unavailable.

Downloads are below.

### PiliBabel v1.7.0

**Interface translation now covers the whole player, not just the chrome.**

- **Listen-video page.** The audio page only translated its buttons and tooltips; the
  body it renders — video title, UP name, description, playlist entries — went out in
  the source language. All of it goes through the translation table now, and the panels
  refresh themselves the moment a translation lands.
- **Chapter names on the progress bar.** The segment labels an uploader writes are
  painted by a RenderBox that only repainted when the playback position moved, so the
  translation arrived after the last repaint and never showed. It repaints on the
  translation revision now.
- **The rest of the app.** A sweep of the tree added ~200 more strings that reached the
  screen without going through the translation table: settings subtitles, danmaku merge
  presets, log viewer, search include/exclude dialogs, history controls, player
  fullscreen and lock buttons, live danmaku block, favourite tabs, login tabs, the
  context menus, publish and repost dialogs, and the list goes on. Enum labels, static
  field initializers and interpolated strings were left alone on purpose — their values
  double as request parameters and comparison keys.
- **README language inventory corrected.** The old text claimed 150 official languages
  plus four minority languages and three dialects that PiliBabel added. Cantonese,
  Tibetan, Uyghur and Miao were already in the official list; the real split is 151
  official plus six the official list does not cover — Traditional Chinese, Simplified
  and Traditional Wu, mainland and Taiwan Hokkien, and Zhuang. All 12 translations of
  the README carry the corrected numbers now.

Downloads are below.

### PiliBabel v1.6.4

- **The language picker got tidier.** Group heads used to be bold and sit 20px to the left of their variants, which read as an accident rather than a hierarchy. Every row now shares one weight and one left padding, and the picker no longer needs the group/variant distinction at all.
- **Common languages come first.** The list now follows the 29 languages shipped before 1.0.0 - back when the built-in Bilibili model did not exist yet - in their original order: 简体中文, 繁體中文, English, 日本語, 한국어, the 简体/繁體 粤语, 吴语 and 闽南语 pairs, 壮语, then العربية, Filipino, Français, Deutsch, עברית, Hmong, Bahasa Indonesia, Italiano, Bahasa Melayu, Монгол, Русский, Español, ไทย, བོད་སྐད་, Türkçe, ئۇيغۇرچە, Tiếng Việt. Everything else follows in the A-Z order it already had, so the languages people actually use are reachable without scrolling.
- **New: search by autonym.** A search field above the list filters by the language's own name - type 한국어 for Korean, français for French. It matches the language code too, so 'ko' works as well. A note under the field says so.

Downloads are below.

### PiliBabel v1.6.3

- **Fixed: the "choose app language" dialog only offered 6 languages.** With the default Simplified Chinese interface the list showed nothing but the 6 entries outside Bilibili's official inventory - 繁體中文, 简体吴语, 繁體吳語, 大陆闽南语, 臺灣閩南語, Vahcuengh - so a fresh install could not even pick 简体中文 back. The other 151 languages were simply missing.
- **The data was never the problem.** `appLanguages` holds all 151 official entries plus those 6, and the coverage note above the list ("covers 151 languages") was correct the whole time. The 151 rows were being dropped while rendering.
- **Why they vanished.** Each row sits in its own `Obx` so it refreshes when a translation arrives. An official row has no subtitle, so it never calls `uiTx`, which left that `Obx` with no observable at all - and the row failed to build. A release build shows no red screen for that, it just drops the row silently. The 6 unofficial rows do call `uiTx`, which is exactly why only those 6 survived.
- Every row now reads `UiTranslateService.to.revision.value` up front, the same idiom the page body and the cancel button already use, so all 151 official languages are back.

Downloads are below.

### PiliBabel v1.6.2

- **Subtitles can now follow your interface language.** Bilibili delivers auto-translated subtitles as *separate tracks the server has already generated* — the official FAQ describes ASR on the foreign-language audio and then a machine translation on top (Chinese → English/Thai/Indonesian/Vietnamese, English/Japanese/Korean → Chinese), and they show up in the subtitle menu as 「中文（自动翻译）」. So the official app's "set the interface to English and the English subtitles turn on" is just picking the matching track on the client; there is no translation API to call and nothing extra to pay for.
- **New subtitle preference: 「跟随界面语言」** (我的 → 设置 → 播放设置 → 字幕偏好). An English interface picks the English track, a Japanese one the Japanese track. It is appended at the end of the enum, so the three existing preferences keep their stored values and behave exactly as they did.
- **Matching is deliberately tolerant.** Bilibili writes the same language in several shapes (`zh-CN`, `zh-Hans`, `ai-zh`), so tracks are scored rather than compared: exact match, same language, same language but a different Chinese script, or no match. Simplified Chinese no longer loses to a Traditional track merely because the string differs.
- **Dual subtitles come along for free.** When the chosen track is a translation rather than the original, the other track is attached as the secondary subtitle — the same English-over-Chinese pairing the official app calls 双语字幕. It only ever fills an empty slot, so a secondary subtitle you picked yourself is never overwritten.
- If nothing matches your interface language, the old rule still applies (first track, unless it is an AI track and the device is not muted), so you get a subtitle rather than none.
- One limit worth stating plainly: the interface language cannot conjure up a track the server never sent — this only chooses among the tracks Bilibili already delivers.

Downloads are below.

### PiliBabel v1.6.1

- **Fixed: sound playing over a black picture.** One of Bilibili's CDN hosts was truncating the video segment mid-response (measured: 835 KB of a 956.9 MB file, and 3.7 MB of a 284.8 MB file). ffmpeg treats that as end-of-file, so the video track simply stops — no packets, no frames — while the audio, a separate stream, keeps playing. These errors used to be logged and nothing else.
- **Bad hosts are now remembered by host, not by line index.** The same host often sits at several positions in the candidate list, so banning an index still landed on the same machine — that is why reloading never helped. A truncated response now blacklists that host, and line switching skips it.
- **Network streams reconnect instead of ending.** `--stream-lavf-o=reconnect=1,reconnect_streamed=1,reconnect_delay_max=10` resumes the download with a Range request rather than treating the cut connection as a finished file.
- Recovery now starts the moment a truncation is seen, instead of waiting for the watchdog to conclude the video track is frozen.

Downloads are below.

### PiliBabel v1.6.0

- **Settings got tidier.** 「AI 功能」 is now 「AI 翻译」, and it holds the translation settings only — the 「AI 界面翻译」 sub-heading is gone, because the page title already says it.
- **「AI 视频总结」 moved back to 我的 → 设置 → 其它设置** (the same place as PiliNara), between 「番剧片头/片尾跳过类型」 and 「检查未读动态」. It opens the existing AI 视频总结设置 page: master switch, API config, model picker and prompt templates.

Downloads are below.

### PiliBabel v1.5.0

- **Headphone audio is back in sync.** The player used to ask mpv for OpenSL ES first, which only *estimates* the output latency; AudioTrack *measures* it, the same way the official Bilibili app does. The default order is now `audiotrack,aaudio,opensles` — reorder it in 设置 → 视频 → 音频输出设备.
- **A black picture with sound playing is no longer silent.** If the video track stops producing frames while audio keeps going, the loading indicator comes back with 画面加载中，点击重试, and the app reloads the same line and quality before switching anything.

Downloads are below.

### PiliBabel v1.4.4

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**Lowering the quality is now your decision, not the app's.** Until now, when the connection could not sustain the current bitrate, the app lowered the quality by itself. That was wrong — the official web player does not force it either: it offers a prompt ("drop to 720p HD?") and only acts when you accept. This release matches that: the app now asks.

The card reads **当前网速带不动该画质，是否降到 720P 高清？** with two choices — **降到 720P 高清** and **暂不**. Only tapping the first actually lowers the quality, one step at a time. Tapping 暂不, or simply letting the card expire after 10 seconds, leaves the picture exactly as it is: the app will rather let it stutter than quietly reduce your resolution. It will not nag either — you get at most two offers per video, and accepting resets that count.

Line switching is still automatic (preferring lines over quality is deliberate), so this only moves the one decision that cannot be undone quickly — quality takes 2 minutes of stable playback to climb back up. The prompt names the exact level it would drop to, and that level comes from the same calculation the downgrade itself uses, so what you are offered is what you get.

Both settings were renamed to match what they now do, since their old wording no longer described reality: **带宽不足时询问是否降画质** (on by default — it only ever asks) and **卡顿时自动换线路** (on by default). Note that the quality setting now genuinely controls whether you are asked at all; with it off the app stays silent and leaves everything to you.

### PiliBabel v1.4.4

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**Lowering the quality is now your decision, not the app's.** Until now, when the connection could not sustain the current bitrate, the app lowered the quality by itself. That was wrong — the official web player does not force it either: it offers a prompt ("drop to 720p HD?") and only acts when you accept. This release matches that: the app now asks.

The card reads **当前网速带不动该画质，是否降到 720P 高清？** with two choices — **降到 720P 高清** and **暂不**. Only tapping the first actually lowers the quality, one step at a time. Tapping 暂不, or simply letting the card expire after 10 seconds, leaves the picture exactly as it is: the app will rather let it stutter than quietly reduce your resolution. It will not nag either — you get at most two offers per video, and accepting resets that count.

Line switching is still automatic (preferring lines over quality is deliberate), so this only moves the one decision that cannot be undone quickly — quality takes 2 minutes of stable playback to climb back up. The prompt names the exact level it would drop to, and that level comes from the same calculation the downgrade itself uses, so what you are offered is what you get.

Both settings were renamed to match what they now do, since their old wording no longer described reality: **带宽不足时询问是否降画质** (on by default — it only ever asks) and **卡顿时自动换线路** (on by default). Note that the quality setting now genuinely controls whether you are asked at all; with it off the app stays silent and leaves everything to you.

### PiliBabel v1.4.3

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

This release is about the playback watchdog: one bug where quality dropped before lines were tried, one failure mode the watchdog structurally could not see, and a guard so the first fix cannot make things worse.

**Lines are now genuinely tried before quality is lowered.** The order was already "switch line, then lower quality", but the line probe introduced in 1.4.0 turned that on its head: `_switchToNextLine` walked the candidates and, **if none of them passed the probe, gave up immediately** — so the flow fell straight through to lowering quality. A single false negative (timeout, a rejected `Range` request, a fingerprint detail) was enough to show you a quality drop without a single line attempt. The probe is now a **preference, not a gate**: if nothing passes, the app still switches to the next candidate in order. Switching among candidates is safe — those URLs were each signed for this machine, and it is only *rewriting the host* that breaks them (which this app deliberately never does). Only the "failed to start" path still requires a passing probe, because blind switching there can cascade. The number of line attempts allowed before any quality change also went from one pass over the candidates to **two**.

**"Picture frozen, sound playing" is now detected.** This one had no detection path at all. Audio and video segments are separate requests; when the video one is refused, audio is unaffected — so `paused-for-cache` is false, the forward buffer is fine, and the position keeps advancing. Both of the watchdog's existing criteria therefore fail to fire, and the state simply persists: picture stuck, sound fine, progress bar draggable, **no indication whatsoever**. A comment in the source even names this shape ("that is precisely the picture-stopped/audio-continuing form") but, having excluded position as a criterion, nothing replaced it. There is now a separate check: the position is advancing **and** mpv's `estimated-vf-fps` (the measured output frame rate) has been 0 for 10 s. When both hold, normal recovery runs. If the property is unavailable the app deliberately does **not** judge — a false positive would trigger a line switch or a quality drop, which costs more than the missed detection.

**A switched-to line that shows nothing is now blacklisted.** Switching to a backup line and getting a black screen is the same "video track unusable" failure under a different name. Lines that fail the probe, and lines that turn out not to produce any picture after switching, are recorded and skipped — so the app stops cycling through the same bad line. The list resets per video (indexes refer to that video's candidates) and when every candidate has failed (the network may just be having a moment). If nothing usable remains, the ladder proceeds to lowering quality or re-fetching, as before.

### PiliBabel v1.4.3

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

This release is about the playback watchdog: one bug where quality dropped before lines were tried, one failure mode the watchdog structurally could not see, and a guard so the first fix cannot make things worse.

**Lines are now genuinely tried before quality is lowered.** The order was already "switch line, then lower quality", but the line probe introduced in 1.4.0 turned that on its head: `_switchToNextLine` walked the candidates and, **if none of them passed the probe, gave up immediately** — so the flow fell straight through to lowering quality. A single false negative (timeout, a rejected `Range` request, a fingerprint detail) was enough to show you a quality drop without a single line attempt. The probe is now a **preference, not a gate**: if nothing passes, the app still switches to the next candidate in order. Switching among candidates is safe — those URLs were each signed for this machine, and it is only *rewriting the host* that breaks them (which this app deliberately never does). Only the "failed to start" path still requires a passing probe, because blind switching there can cascade. The number of line attempts allowed before any quality change also went from one pass over the candidates to **two**.

**"Picture frozen, sound playing" is now detected.** This one had no detection path at all. Audio and video segments are separate requests; when the video one is refused, audio is unaffected — so `paused-for-cache` is false, the forward buffer is fine, and the position keeps advancing. Both of the watchdog's existing criteria therefore fail to fire, and the state simply persists: picture stuck, sound fine, progress bar draggable, **no indication whatsoever**. A comment in the source even names this shape ("that is precisely the picture-stopped/audio-continuing form") but, having excluded position as a criterion, nothing replaced it. There is now a separate check: the position is advancing **and** mpv's `estimated-vf-fps` (the measured output frame rate) has been 0 for 10 s. When both hold, normal recovery runs. If the property is unavailable the app deliberately does **not** judge — a false positive would trigger a line switch or a quality drop, which costs more than the missed detection.

**A switched-to line that shows nothing is now blacklisted.** Switching to a backup line and getting a black screen is the same "video track unusable" failure under a different name. Lines that fail the probe, and lines that turn out not to produce any picture after switching, are recorded and skipped — so the app stops cycling through the same bad line. The list resets per video (indexes refer to that video's candidates) and when every candidate has failed (the network may just be having a moment). If nothing usable remains, the ladder proceeds to lowering quality or re-fetching, as before.

### PiliBabel v1.4.2

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**Automatic quality reduction now steps down one level at a time.** Watching a 4K video on a slow connection used to drop you straight to 720p in a single jump. That was deliberate — the reasoning was that walking down one level per step, with a cooldown between each, would take several minutes of stuttering before reaching a playable quality. But dropping several levels at once is jarring, and it leaves you no chance to stop at a level you would have been happy with. The target is now the **next lower quality** rather than a computed one, so 4K descends through 1080P60 → 1080P+ → 1080P → 720P.

Two adjustments keep that from turning back into the problem the jump was avoiding:

- **Consecutive steps are followed by a shorter cooldown** — 10 seconds instead of the usual 25 s. A four-step descent therefore completes in roughly 40 s rather than two minutes.
- **The per-window action budget was raised** from 8 to 14, because stepping needs more actions than jumping (and line switches may come first). The budget still exists, and once the ladder is exhausted the app stops acting entirely instead of looping.

Each step raises the **正在降码率** notice, whose **关闭降码率** button stops the descent — so the ladder is visible and you can settle on any level. (Raising quality again was already step-wise and is unchanged.)

### PiliBabel v1.4.1

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks language.

A translation-quality release. Both fixes are in the prompt/guard layer, so the translation cache is invalidated once on upgrade and everything re-translates.

**Fixed: a model's own note appearing *inside* a comment translation.** 1.4.0 stopped empty messages from reaching the API, but that was not the whole story — it still happened, several times per comment. The clue was the pattern: the note appeared **after every emoji**, four or five times in one comment. That only makes sense if the text is not translated as a whole: comment bodies are **split into segments** (plain text / emotes / topics / @-mentions / links) and **each plain-text segment is sent separately**. Between adjacent emotes the split produces whitespace or punctuation-only fragments; sent to the model, those do not produce a translation — they produce a note saying the message is empty, and that note is not empty, so it was stored and displayed in the middle of the comment.

The guard is therefore no longer "is it empty" or "is it blank" but **"does it contain anything translatable"** — any letter from Latin, Greek, Cyrillic, Hebrew, Arabic, Devanagari, Thai, kana, CJK or Hangul. Emoji-only, punctuation-only and digit-only fragments now return unchanged without ever calling the API. Previously-stored bad entries stop mattering, and the revision bump clears the rest.

Two supporting changes: notes are now **stripped out of** a reply instead of discarding the whole reply (they arrive embedded between good sentences, so throwing the reply away also threw away the translation — you would have seen the raw text), and the prompt states that content needing no translation should be passed through unaltered. The matching deliberately **does not** look for the word "translate" itself, since a perfectly ordinary comment can be about translation; that case is covered by a test.

**Fixed: the model answering questions in the text instead of only translating.** A comment asking "为什么现在有这么多人买小米" came back translated *and* answered. Both prompts (built-in and bring-your-own-API) now state explicitly: translate only — do not answer, explain, comment on, or add to anything, and do not offer a view on any question raised in the source text.

### PiliBabel v1.4.0

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

1.4.0 is about **surviving a bad connection the way the official clients do** — same starting point, but with the recovery behaviour that used to be missing.

**Line selection now probes before it switches.** The official app tests its alternatives and moves on when one fails; this app used to pick one address and stay with it forever. Stall recovery was already implemented (switch line → lower quality → re-fetch), but it was **off by default**, so in practice the app just sat there while the official client kept playing. Recovery is now **on by default**, with tighter thresholds: hard stalls act after 12 s (was 20 s), the throughput window is 10 s (was 15 s), and the cooldown is 25 s (was 60 s — nobody waits a minute). The "two consecutive bad windows" test is deliberately kept, because acting on a single window misreads the normal buffering at the start of a video as a slow line.

**Before switching lines, the candidate is now probed.** A direct URL's signature is bound to its host, so an address can be 403 for reasons the player cannot see; historically, switching blindly onto one of those produced a dead video track and a black reload — the cure was worse than the disease. Each candidate is now checked with a `Range: bytes=0-0` request using **exactly the fingerprint playback will use** (APP token → official APP UA, no Referer; web token → Safari UA + Referer), and only a 200/206 is accepted. If nothing responds, the app does not switch at all. The same path now also covers **failing to start**: instead of showing an error immediately, it tries the next verified line first.

**Quality goes back up.** Lowering the bitrate is a step back, and until now nothing ever took the step forward again — you were stuck at the reduced quality for the rest of the video. After **120 seconds of continuous** playback without a stall (any stall resets the timer), the quality is raised **one step at a time** and watched again. Raising it straight back to the original would mean that a momentarily better network immediately stalls again, and a picture that keeps jumping is worse than one that stays low.

**A notice when the bitrate drops, with a switch to turn it off.** The official client lowers quality silently, which is how you end up wondering why the picture suddenly looks soft. A small card now appears over the player — "正在降码率" with a **关闭降码率** button — for 8 seconds; tapping the button turns automatic quality reduction off (the same setting as in Settings → Player settings). Both strings go through the interface translation, and the card is wrapped in an `Obx` so the translated text appears when it arrives.

**Fixed: a model's own "cannot translate" note appearing as a translation.** This one predates the built-in translation engine, so it was never about where the prompt lives. An empty user message makes the model answer with a *note* rather than a translation — and that note is not empty, so it was stored and shown as the translated comment (observed: 「（ユーザーからのメッセージが空であるため、翻訳できません。）」). The guard only rejected truly empty strings; **whitespace-only content** (spaces, newlines, zero-width characters) went straight through. Whitespace is now treated as nothing-to-translate and never reaches the API, plus a safety net discards replies that look like the model talking about the task instead of doing it. Already-polluted cache entries no longer matter: those keys can never be looked up again.

**Fixed: the loading percentage stopped meaning anything.** Two symptoms, one cause — a buffering *fill level* is not a progress bar. It falls as playback consumes the buffer (11% back to 6%), and it reaches 100% when the buffer is full, which does **not** mean playback can start (hence the 100% that then sat there). The number is now **monotonic within a load and capped at 99**, so 100% is reserved for the moment playback actually begins — when the indicator itself disappears.

### PiliBabel v1.3.0

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**The colour palette is now 15 well-separated colours instead of 19 with duplicates.** This turned out to be a measurement problem rather than a taste problem: the swatch draws the *generated* scheme (primary / tertiary / primaryContainer), and the generation rule (FlexTones.material3Legacy) fixes chroma — primary 48, tertiary 24, and tertiary hue = seed hue + 60. **The seed's lightness and saturation are discarded; only its hue survives.** So two seeds that look different as raw colours can render as the same swatch. Measured that way, the worst pair was **蓝绿色 ↔ 灰色 at ΔE 2.0 — visually identical**. "Grey" (#9E9E9E) is the real surprise: a neutral grey has a CAM16 hue of 209.5°, and with chroma forced to 48 it renders as **cyan-blue, not grey at all**. Shipped deletions are 默认绿 (10° from 绿色), 灰色 (it isn't grey), 浅蓝色 (11° from 蓝色) and 棕色 (13° from 红色) — chosen by exhaustive search over all 3876 combinations to maximise the worst-case separation, while keeping 红色 and every other colour users expect. Minimum ΔE rises from 2.0 to 8.0. The remaining 15 are ordered **by hue**, which also fills a 5 × 3 grid with no jarring jumps between neighbours.

**Upgrading will not silently change your theme.** `customColor` is stored as an index, and removing colours shifts every index — so there is now a one-time `colorPaletteRevision` migration that maps old indices onto the nearest surviving colour (grey → blue-green, preserving what you were actually looking at). `Pref.customColor` is also bounds-checked, since an out-of-range index used to mean a RangeError at startup.

**Dynamic colour no longer looks like it works when it doesn't.** With dynamic colour on, picking a seed colour has no effect — but nothing said so. There is now a line under the palette saying exactly that (translated along with the rest of the interface), and the swatches fade to 35% when dynamic colour is active, so it reads as "selectable, but currently inert".

**Fixed: a failed load showed a black screen with no explanation.** When the media failed to load, `dataStatus` became `error` — and the loading indicator's three conditions (`loading` / `isReloading` / `isBuffering`) covered none of them, so the whole indicator was skipped and you got pure black. You could not tell "still loading" from "already dead". The indicator now stays visible in the error state and shows a failure icon with **加载失败，点击重试**; tapping it retries. (The other suspect — `suppressBufferingIndicator` — was checked and is correctly reset in a `finally`, so it cannot latch.)

### PiliBabel v1.2.0

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

1.2.0 is a translation-coverage release: hundreds of strings that were still hard-coded Chinese now go through the AI interface translation, plus one important fix to *how* the built-in engine is prompted.

**Fixed: the built-in engine used to translate our own instruction text into the output.** The per-comment / per-title translation prompt was sent as one user message — instruction first, text after. The shorter the text, the larger the instruction's share, so Index-Translate would sometimes translate the instruction too, and its Japanese rendering ("直接翻訳結果のみを出力し…") ended up inside comments, repeating once per render pass (3× in the list, 5× in the details page). The instruction now lives in the **system** message and the user message carries only the raw text. The translation cache is invalidated once on upgrade, so comments that already contain the artifact re-translate automatically.

**~200 previously hard-coded Chinese strings are now translated.** This covers enum labels (hardware decoding modes, video/audio qualities, CDN lines and regions, SponsorBlock segment types), toasts and errors (network failures, AI request errors, login failures, download errors, cache deletion confirmations), interpolated subtitles ("当前使用：…", "剩余 X", "已缓冲 X%") rewritten as proper templates, and the multi-line help texts under the filter settings. Strings that must stay Chinese — AI prompts, log messages, API payload values, map keys matched against server categories — were deliberately excluded.

**Settings restructure.** **主题与色彩 (Theme & Colour)** and **字体设定 (Font)** are now top-level settings entries, on the same tier as AI features and playback settings, instead of being buried inside 外观设定. Inside Theme & Colour, the pointless home-page screenshot preview is gone (changing the palette already recolours the whole app live), and the **palette is always visible** — it used to collapse when dynamic colour was on, so you had to toggle it off just to pick a colour.

**Message page: the four top entries now split the width evenly.** Longer translations (Japanese "回信してください" vs Chinese "回复我的") used to overflow the row and push the last entry off-screen entirely. Each entry is now an equal-width slot with ellipsis. A project-wide audit found and fixed three more layouts with the same problem (the incognito-mode dialog buttons, the share sheet title, SponsorBlock list rows).

**Danmaku translation now behaves per engine.** With the built-in official model (free, no quota) it **defaults to on** and toggles immediately — no confirmation dialog. With your own API it still defaults to off and shows the token warning first. This also fixes the danmaku-translate button not appearing at all for built-in users: the availability check looked at the user-configured API fields, which are empty when the built-in engine is selected.

**The loading percentage now means "loading progress".** It used to show buffered-duration ÷ total-duration, which on long videos sat at 0–3% (mpv only readaheads a minute or two before starting). It now reads mpv's `cache-buffering-state` — the same 0→100 fill the mpv OSD shows — and reaches 100 exactly when playback begins. Falls back to the old formula when the property is unavailable (local files).

### PiliBabel v1.1.0

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

1.1.0 is a look-and-feel release: a Material You **Theme & Colour** page, and a typeface that now ships inside the app.

**Themes you can see before you pick.** Theme mode is no longer a three-item popup. It is three **live preview cards**, and each one draws a miniature of the real interface in the exact colours that mode would apply — the "follow system" card is split diagonally, light over dark, because that is literally what it does. Below them sit **dynamic colour** (taken from the system wallpaper where the device supports it), **high-contrast dark** (true-black surfaces, easier at night) and **always-dark player**. The colour half keeps the full FlexScheme palette: **19 seed colours**, plus a separate **"palette style"** that decides how every container colour is derived from the seed — independent of which seed you choose. Previews are generated from the same source as the live theme, so enabling dynamic colour does not leave the preview lying. (Modelled on animeko's Theme/Colour layout; PiliBabel keeps the FlexScheme palette on top of it.)

**LXGW WenKai is now built in — and it is the default.** The app ships with the **霞鹜文楷 (LXGW WenKai)** typeface and uses it out of the box, so you get a warm, highly legible Chinese font the moment you install instead of hunting for one in a picker. It applies to the whole interface *and* to danmaku. Nothing was taken away: you can switch back to the system font, pick any installed system font, or import your own `.ttf` / `.otf` / `.ttc`. **If you had explicitly picked a font before upgrading, that choice is kept** — only "never chose anything" now resolves to LXGW WenKai. Weight and size remain adjustable, as before. The font is licensed separately under the SIL Open Font License 1.1; its licence text ships in the app and the About page credits the project.

**Fixed: the long black screen after tapping reload.** The loading indicator used to require `playerStatus.isPlaying` — but mpv's cache-pause sets `pause` at the same time, and media_kit derives `playing` from `pause`. So during exactly the case the indicator exists for (waiting on data), the condition was false and nothing was shown. There was a second gap while re-opening the media: `dataStatus` is still `loaded` there and `isBuffering` may not have flipped yet, so neither branch held. A new `isReloading` flag covers that window and the `isPlaying` precondition is gone — pausing by hand still shows nothing, because `isBuffering` stays false then.

**The loading indicator now shows progress.** A thin bar and an Arabic-numeral percentage under the animation, no caption. It is `(position + buffered) / duration`, i.e. how much of the video has actually been fetched — position is included so that reloading halfway through does not report 0% while you are visibly 60% in. On live streams there is no total, so only the animation is shown rather than a percentage permanently stuck at zero.

**Also:** two hard-coded Chinese strings on the font settings page (the danmaku-font entry and the preview caption) are now part of the AI interface translation; the "current theme: …" subtitle under Settings is translated too. In Settings, **应用主题 is now 主题与色彩** — the standalone "theme mode" row moved into that page, and "pure black theme" is now called **高对比度深色** there, matching animeko's wording.

**Size:** the bundled font is 25 MB uncompressed; the real increase per platform depends on how the package compresses it.

**Documentation:** the README (all 12 languages) now describes the theme page and the built-in / imported fonts as distinguishing features, and thanks LXGW WenKai in the acknowledgements.

### PiliBabel v1.0.1

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

Fixes for 1.0.0, plus one thing 1.0.0 should have had.

**Upgrading from 0.3.x now tells you what changed.** If you were already using PiliBabel before 1.0, the first launch after updating shows a short notice: translation is now built in and has been switched to bilibili's free model, so there is nothing left to configure — and your own base URL, key and model are untouched, one tap away under 翻译引擎. Tap 去看看 and it opens the settings page, scrolls to the translation section and opens the engine picker, so switching back is right there. This appears **once**; 1.0.0 → 1.0.1 and later will not show it again. Fresh installs still get the "turn on AI translation" dialog instead — never both.

**Fixed: the coverage note in the language picker stayed in Chinese.** The line about languages outside the official list was rendering under 简体吴语 / 繁體吳語 / 大陆闽南语 / 臺灣閩南語 but not under 繁體中文 — the same string, translated in one place and not another. The dialog's title and cancel button were wrapped in a reactive scope and the list rows were not, so each row kept whatever uiTx returned at build time and only corrected itself if it happened to be rebuilt after the translation arrived. Every row now refreshes. Two more of the same kind: the page title would never have refreshed, and the engine picker would have stayed Chinese on a cold cache.

**Fixed: "test translation" refused to run on the built-in engine**, claiming the API address and model had to be configured. It was reading the own-API fields, which are necessarily empty when the built-in engine is selected; it now reads the resolved values.

**Thinking mode and the test button moved into the own-API section**, so they appear with it. Thinking does nothing for the built-in engine — Index-Translate emits the translation directly, and the endpoint ignores the parameter outright (measured: `enable_thinking` true and false return byte-identical output). The built-in path now sends a fixed `false`. Clear cache stays available for both engines.

**Also fixed:** five strings that interpolated a value before calling uiTx, so each distinct value became its own translation key. They use the placeholder template now.

**Documentation:** the README is back to one file per language (English in README.md, the rest in README.<code>.md), so the language bar navigates to that language's page again.

### PiliBabel v1.0.0

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**Translation now works out of the box.** Nothing to sign up for, no key, no bill: bilibili open-sourced its own translation model family, [Index-Translate](https://github.com/bilibili/Index-Translate), and serves it from a free public endpoint. PiliBabel ships pointed at it, so a fresh install translates the moment you open it — which it never did before, because you had to bring an API first.

**What's new in 1.0.0**
- **Two engines, one switch.** *Built-in* (the default) uses bilibili's official **Index-Translate-35B-A3B** free endpoint. *Own API* is the previous behaviour, unchanged: any OpenAI-compatible `/chat/completions` endpoint with your own base URL / key / model. Switching is a single setting and never changes which features you get.
- **One language list for both engines — 157 entries, up from 29.** It merges the **150 languages** of bilibili's official inventory with the **4 languages of China's ethnic minorities and 3 Chinese dialects** PiliBabel adds, plus Traditional Chinese. Regional and script variants are kept as **separate entries** rather than folded together: Moroccan / Egyptian / Najdi / Levantine Arabic are each their own choice, and so are Cyrillic-vs-Latin Serbian, Uzbek and Urdu. The picker groups a family together visually without merging any entry.
- **Honest about coverage.** The handful outside the official inventory — Traditional Chinese, and the Chinese dialects and minority languages above that bilibili does not list — stay selectable, but the picker says so plainly, so you know when a better result would need your own model. The picker also tells you that a custom API can translate any language your model knows, well beyond this list.
- **Upgrading from 0.3.x keeps your setup.** Your base URL, key and model are left exactly as configured. Only the engine selection defaults to the built-in model, so you land on bilibili's free model; switch back to *Own API* and your configuration is there untouched.
- **Onboarding does the work — and shows you where.** The first-launch dialog (still English) offers to turn translation on. Accept, and it walks you through it on screen: it opens the AI settings page, scrolls down to the translation section, flips the switch on in front of you, and only then asks which language you want. The steps are deliberately visible rather than firing off behind a dialog, so you learn where these settings live — install to translated in two taps.
- **Built-in engine goes one string per request.** Index-Translate is a translation specialist whose documented calling convention is a single-item template, and the endpoint is free, so there is nothing to gain by gambling on batched output. Own-API setups keep batching, since those are usually billed per token.

**Also in this release (previously shipped as 0.3.10)**
- Fixed the grey blocks that appeared in the feed. They were not a design element but Flutter's error box for a failed build: feed cards wrap their title and UP name in an `Obx`, and GetX throws when an `Obx` builds without reading any observable — which `uiTx` did for every empty string, and feed items with no UP name hit every time.
- Build errors are no longer silent. They never reached any log before, so a failed subtree just turned grey with nothing to go on. They now go through the app's own logger and appear in 设置 → 日志.
- No more grey slab for a failed widget in release builds; a failed subtree renders as nothing instead, and debug keeps the red box with the stack.

**Documentation**
- The README is now available in twelve languages — English, 中文, 粵語, 日本語, Français, Deutsch, Español, 한국어, العربية, Tiếng Việt, Bahasa Melayu and Bahasa Indonesia — and the language switcher moves between them **within the page** instead of sending you to a separate file.

### PiliBabel v0.3.10

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**What's new in 0.3.10**
- **Fixed the grey blocks that appeared in the feed.** A grey rectangle in the middle of a card was not a design element — it was Flutter's error box for a failed widget build. Feed cards draw their title and UP name as `Obx(() => Text(uiTx(...)))`, and GetX throws outright when an `Obx` finishes building without having read a single observable. `UiTranslateService.tx()` returned before touching its revision whenever the string was empty, so any empty string left its `Obx` with no dependency at all — and feed items with no UP name (which includes 充电专属 entries, where the payload has no `up_name`) hit this every time. Affected rows now render normally.
- **Build errors are no longer silent.** They were previously neither logged nor reported anywhere: a failed subtree just turned grey. They now go through the app's own logger, so with 设置 → 日志 enabled they show up in the in-app log page and in Catcher2. If you ever see something missing or odd, that page is where the reason will be.
- **No more grey slab for a failed widget.** In release builds a failed subtree now renders as nothing rather than a large opaque grey rectangle, which is a good deal less alarming to look at and no longer wrecks the layout around it. Debug builds keep the red error box, since that is what you want while developing.

### PiliBabel v0.3.9

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**What's new in 0.3.9**
- **The player now tells you *why* it stutters.** 播放信息 (the player's ⋮ menu → 播放信息) used to be a one-off snapshot taken when you opened it, and it showed none of the numbers that actually distinguish the two very different causes of a stall. It now refreshes every second and reports, live: the hardware decoder and video output actually in use, the display / source / output frame rates, the four frame-drop counters, and the network side — bytes per second coming down, the video and audio bitrates, how much is buffered ahead, and whether mpv has paused for buffering. There is a 复制全部 button that copies the whole lot at once, and the panel works the same way on video, 听视频 and live.
- Why this matters: a stall where the picture freezes but the sound and the progress bar keep going has two completely different causes — the network not keeping up with the chosen quality, or decoding/rendering not keeping up — and on screen they look identical. The counters settle it immediately: if `paused-for-cache` is yes and the download rate is well below the video bitrate, it is the line; if the buffer stays healthy while `decoder-frame-drop` / `frame-drop-count` climb, it is the decoder.
- No behaviour change to playback itself in this release.

### PiliBabel v0.3.8

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**What's new in 0.3.8**
- **Playback no longer freezes every few seconds and skips ahead.** The reported shape was: a few seconds in, the picture stalls for a few seconds, then moves again — and once, the picture stopped for good while the sound and the progress bar carried on. The progress bar would also creep forward *during* the stall (00:03 → 00:05) and playback would resume at 00:05, so part of the video was never shown. The cause was the video-synchronisation mode. The `display-*` family of modes works by predicting when each frame will reach the screen from the display's refresh rate, which only works if buffer swaps actually block on vertical sync. On a phone they do not: the picture is drawn into a `SurfaceTexture` that the Flutter texture pipeline then consumes asynchronously, so there is no vsync-locked presentation to measure against and the prediction is guesswork — mpv corrects by dropping and repeating frames, and the audio clock, which is what drives playback, keeps advancing. Android now uses mpv's own default (`audio`), which is the robust mode because it assumes nothing about the display. Desktop is unchanged. If you preferred the old behaviour, 设置 → 播放器设置 → 视频同步 still offers every mode.
- **Opening a video no longer shows a black, frozen picture first.** On some videos the player would sit on a black screen for a moment before the picture appeared. The app was attaching the video surface before the decoder had reported the frame size, and at that point the surface is still 1×1 — so the first frame was drawn as one solid colour, and the picture only reappeared once the real size was applied. The surface is now attached at the point the media library expects, after the output size is known. If a short wait remains with a loading indicator, that is the network fetching the stream, not this issue.
- **Hardware decoding is picked more sensibly by default.** The preferred-decode list was `AVC → AV1` and did not contain HEVC at all, so any quality bilibili serves without an AVC track — 1080P high bitrate, 1080P60, 4K — landed on AV1. The order is now `AVC → HEVC → AV1`, matching bilibili's own ordering, so a format your device can decode in hardware always outranks one it cannot. AV1 can still be put first in 设置 → 音视频设置 → 首选解码格式.

### PiliBabel v0.3.7

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**What's new in 0.3.7**
- **投屏 (Cast) can now actually find devices.** The cast screen spun for 20 seconds and then reported «no devices» — every time, on every network. The cause was not permissions but the network interface: the discovery code opened its sockets on the wildcard address and never said *which* interface to send from, so on a phone with Wi-Fi plus mobile data, or with a VPN up, the search packet left through the wrong interface and never reached your local network at all. The app now enumerates your network interfaces and runs the search on each of them explicitly, re-sending it seven times over the first twelve seconds. Verified end-to-end against a DLNA renderer on a real LAN: the old approach found 0 devices, the new one found every device on the network.
- **The cast screen can no longer get stuck.** The «searching» state used to be cleared only when the device list finished streaming — but that list never finishes, so a failure could leave the page spinning forever with no way to retry. The search now always ends after 20 seconds, and shows a message while it runs instead of a blank screen.
- **Searching in your own language now works.** With interface translation on, titles are shown in your language — so you naturally search in your language. But bilibili's search only understands Chinese, so those searches came back empty. The app now translates what you typed back into Simplified Chinese before searching, and translates the results' titles into your language as they arrive. If you search for a title by the name it was translated to, the app recognises it and looks up the original directly, without calling the model at all.
- **Search result titles are now translated.** They were the one place the translation never reached: search results arrive with the matched keyword marked up for highlighting, and the cards rendered that markup directly, bypassing translation entirely. Translated results now show a complete translated title instead of the original Chinese with a highlight.
- **Dialect translations no longer mix Simplified and Traditional characters.** 简体吴语 / 繁體吴语 / 简体粤语 / 繁體粤语 / 大陆闽南语 / 臺灣閩南語 came out as a mix of both, and often in the wrong script entirely. Two things were wrong: the instructions themselves were written in the opposite script from the one they asked for, and they never spelled out which characters to watch. Each language now states its script in its own characters, lists the characters that usually drift, and asks for a self-check — and the result is normalised against a character table before it is cached, so what you see stays in one script.
- **Content already in your language is left alone.** A Japanese title in a Japanese interface is no longer sent to the model — it is shown as it is. This only applies where the writing system identifies the language unambiguously (kana, Hangul, Thai, Tibetan, Hebrew); scripts shared by several languages are deliberately excluded, so a French title is never mistaken for «already English».

### PiliBabel v0.3.6

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**What's new in 0.3.6**
- **线路地区 (line region) — a new setting that fixes stuttering when you are outside mainland China.** bilibili hands out both mainland mirrors and overseas hosts (Akamai / `*ov` / `hk_bcache`) for the same video, and which one is fast depends entirely on where you are: mainland mirrors get throttled to roughly 100 KB/s from abroad, while Akamai is slower than a nearby mainland mirror if you are in China. The app now detects your region from your IP on first launch and picks accordingly — 中国大陆 / 日本 / 港澳台 / 其他地区, with a manual override in 设置 → 音视频设置 → 线路地区.
- **On-demand video now honours your region.** Previously, with「直链取流与官方 APP 一致」on (the default), playback always took the *first* URL bilibili offered and ignored everything else — including the CDN setting. That first URL is often a mainland mirror, so from abroad the video stream starved while audio (a far smaller stream) kept playing: the picture would freeze and stutter while the sound and progress bar carried on. The app still never rewrites the host (direct-link signatures are bound to it, and rewriting returns 403), but it now picks a signed overseas URL from the same list when you are abroad.
- **Downloads follow the region too.** Rewriting mainland mirrors to Akamai was added for overseas users but applied to everyone; it is now only done when you are actually abroad. In mainland China downloads stay on the domestic mirror, which is faster.
- The CDN picker is grouped by region, with the group recommended for your location listed first.

### PiliBabel v0.3.5

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**What's new in 0.3.5**
- **投屏 (Cast) can now find devices on Android.** Tapping cast used to spin for 20 seconds and then report «no devices», every time. Since Android 7.0 the Wi-Fi driver discards all multicast and broadcast frames unless the app holds a `MulticastLock` — and PiliBabel neither declared `CHANGE_WIFI_MULTICAST_STATE` nor took the lock, so the SSDP search never even left the phone. The lock is now held for the whole time the app is in the foreground. If your network still shows nothing, the message now tells you to check that the TV has casting enabled and that both devices share one Wi-Fi — router client isolation is a common culprit.
- **The cast screen can no longer get stuck.** A failure while starting the search used to leave the page spinning forever, with no way to retry: the search state was set before the part that could fail and was only cleared on the success path. Failures are now handled, the retry button always comes back, and a real error is reported separately from simply finding nothing. Retrying also reuses the network port, so a socket the system has not released yet can no longer make the retry itself fail.
- **New: 专栏投稿 (publish a column article).** Available from *Me*. bilibili has no app-side interface for creating articles and its publishing API requires an account we cannot obtain, so this opens the official editor in-app with your existing login carried over, exactly like the video-note feature already does. The security check is yours to pass in the page; submitted articles go through review as usual.
- Every new string is routed through interface translation, so the new cast messages and the whole publishing page are translated along with the rest of the app when you enable it.

### PiliBabel v0.3.4

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**What's new in 0.3.4**
- **听视频 (Listen) actually loads audio now.** Tapping the audio button at the top of a video opened the player but never started playback, with the elapsed time stuck at `00:00`. The audio page was requesting the video page's direct link with the wrong request fingerprint: that link is an APP-origin direct stream, which the CDN only serves when **no** `Referer` header is sent, but the audio page was sending a Safari user agent *and* a `bilibili.com` referrer. The CDN refused the stream, so the player never knew the track length. The audio page now picks the fingerprint that matches where the link came from, and stops rewriting the CDN host for these APP-origin links.
- **Failures are no longer silent.** If the server returns no playable information, no audio track, or an unsupported format, the audio page now says so instead of leaving you at `00:00` with no explanation. The real track length is also filled in from the server response up front, so the duration shows even if playback itself later fails.
- **Audio quality selection, matching the official app.** The audio page had no way to change quality at all. It now offers the qualities the current stream actually contains (Hi-Res, Dolby, 192K, 132K, 64K), switches track in place without re-fetching, and keeps your current position — the same behaviour as the official player. The panel hides itself when the current source offers only one quality. Your choice is remembered for next time.
- **The quality shown now matches what plays.** When you jump from a video into 听视频, the video page has already picked a track for the audio it hands over, so it now passes that choice along — previously the audio page displayed the default quality while playing a different one.

Loop modes, play order (normal / reverse / random) and the speed panel already matched the official app and are unchanged.


AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**What's new in 0.3.3**
- **The Babel Tower icon now sits between the two previous sizes.** 0.3.0's mark was slightly too large and 0.3.1 over-corrected to something too small, so the tower has been re-scaled to a middle ground — roughly 32 % of the canvas width instead of 37 % (0.3.0) or 28 % (0.3.1). The three tiers, central arch and split crown keep exactly the same proportions as 0.3.0; only the overall size changed. Applied to the Android adaptive icon, all legacy Android mipmaps, the Play Store icon, the Windows `.ico`, the Linux desktop icon and the circular README mark. Android Material You dynamic colouring is unchanged.

### PiliBabel v0.3.2

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**What's new in 0.3.2**
- **The Babel Tower icon is back to the 0.3.0 design.** 0.3.1 shrank the tower; it has now been fully reverted, so the enlarged T1 mark from 0.3.0 is restored across every surface: the Android adaptive icon, all legacy Android mipmaps, the Play Store icon, the Windows `.ico`, the Linux desktop icon, and the circular README mark. Android Material You dynamic colouring is unchanged.

### PiliBabel v0.3.1

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**What's new in 0.3.1**
- **Adjusted the Babel Tower icon to the approved reference size.** The 0.3.0 tower was too large; Android, Windows, Linux, README, Play Store, and legacy Android raster assets now use the more compact T1 proportions shown in the design preview. Android Material You dynamic colouring is unchanged.

### PiliBabel v0.3.0

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**What's new in the 0.3 series**
- **New PiliBabel icon:** the old P-shaped placeholder is replaced by a letter-free, minimalist Babel Tower symbol. The enlarged T1 mark uses three stepped tower levels, a central arch entrance, and a split crown to suggest layered languages and the Babel story.
- **The icon is applied across Android, Windows, Linux, and README:** Android keeps PiliNara/PiliPlus's Material You dynamic-colour resources on Android 12+ (`system_accent1_100`, `system_neutral2_700`, and dark-mode counterparts), while Android 11 and desktop builds use the brand green/white fallback. The README now uses the circular Babel Tower mark.

### Previous release notes

AI interface & content translation layered on top of **PiliNara / PiliPlus** — the whole app speaks your language.

**Install**
*Android* — download `PiliBabel.apk` below, allow “install unknown apps”, and open it. Every release is signed with the **stable PiliBabel key**, so newer versions **upgrade in place** (no uninstall needed) and the app keeps coexisting with PiliNara.
*Desktop* — `PiliBabel_windows_*` (portable zip / setup exe) and `PiliBabel_linux_*` (deb / rpm / AppImage / tar.gz) are attached to each release.

**What's new**
- **README previews now match each locale.** English, Chinese, and Japanese READMEs each show three language-matched phone screenshots in Home → Dynamics → Me order, instead of reusing the same old preview strip.
- **Fixed a language-picker UI/label bug.** The old popup could paint its long menu over the API-key field, and it sent language names (which are already autonyms) through AI translation; numbered batch prompts could leak numbering into labels such as "9. 简体中文". The selector is now an opaque scrollable dialog and displays language names literally.
- **Wu-language translations no longer drift into Hokkien.** Both Simplified and Traditional Wu prompts are now explicitly based on Shanghai speech, with Suzhou usage only as a reference where Shanghai needs a natural equivalent. The model is instructed to keep each translation consistently Shanghainese/Wu, never splice in Hokkien, Cantonese, or Mandarin phrasing, and self-check dialect consistency before returning. On upgrade, cached results are invalidated once for the currently selected language when it is one of the targets whose locale rules changed, so old mixed-dialect output cannot mask the new prompt.
- **Each Chinese-family target now has its own writing standard.** Traditional Chinese and Taiwan Hokkien use the Chinese Taiwan region education authorities' Traditional Chinese character standard; Cantonese uses Hong Kong Traditional Chinese conventions; Traditional Wu uses the 《古籍表繁體》(古籍表標準) standard by name. Simplified Chinese remains the only source-language target that skips the API; Traditional Chinese, Cantonese, Wu, and both Hokkien targets translate normally.
- **Traditional Wu now names its standard correctly.** The prompt used to describe it as "mainland classical-text collation/publishing Traditional forms"; it now points at the 《古籍表繁體》 standard explicitly, and the prompt revision was bumped so cached Traditional-Wu output is invalidated on upgrade.
- **The language picker no longer bleeds over the API-key field.** Replaced the overflowing dropdown menu with an opaque, scrollable picker dialog; it shows every target without painting language rows over the translation key input, and the dialog labels update with async UI translations.
- **README previews are now locale-specific.** The English, Chinese, and Japanese READMEs each show their own Home → Dynamics → Me screenshots, left to right; images are resized for repository-friendly size.
- **A Chinese target language no longer spends your API tokens on comments.** With the target set to Chinese, PiliBabel now behaves exactly like PiliNara / PiliPlus: nothing is auto-translated through your own endpoint. Foreign comments are covered by bilibili's own **free** translation — the per-comment 「翻译」 button (gRPC `ReplyItem/TranslateReply`), which has always been in the app. Where the original translates nothing, we translate nothing either, so the danmaku-translate button is now **hidden** for Chinese targets rather than silently doing nothing. Any non-Chinese target keeps the previous behaviour: your configured API does the translating. The settings copy next to the language picker says which mode you are in.
- **The player's 画面比例 (aspect-ratio) menu is translated now.** 拉伸 / 自动 / 裁剪 / 等宽 / 等高 / 原始 / 限制 / 4:3 / 16:9 were hard-coded enum labels — in both the player and the live-room control bars. They now go through the translation pipeline, are pre-warmed as soon as the player UI renders (a popup menu is built once, so waiting until it opens is too late), and live-update if the translation arrives after it is already open.
- **Turning AI translation off now restores *all* original text.** Three places had cached the translated strings and could never go back: the settings list's per-option subtitles (a `static final` list, so `uiTx()` was evaluated once at class initialisation), every settings sub-page's item list (captured in `initState`), and the settings search index (`late final`). All three now resolve the source text at render time inside a reactive builder, so switching translation off reverts them immediately.
- **The danmaku-translation confirmation dialog is fixed and now animates in.** Three things:
  * its warning line is now sourced in **English** — `Danmaku AI translation consumes a lot of tokens. Continue?` — so it stays readable when interface translation is off, not configured yet, or still in flight;
  * it is now **actually translated into your target language**. A dialog is built exactly once, so without a reactive dependency a translation that arrives *after* the dialog opened could never appear — the source line stayed frozen on screen even with the target language set to Japanese. The dialog body is now wrapped in a reactive builder, so the translation replaces the text in place as soon as it lands (and it is still pre-warmed while the player controls render, so it is usually already translated before you tap);
  * all three references to that line now share one constant, so the pre-warm key can never drift from the rendered key — a silent mismatch there would make pre-warming useless.
  * it also **fades in with a slight rise and scale over 220 ms** (via `showGeneralDialog`) instead of snapping into view.
- **Optional: adapt the bitrate to your actual speed** — *Me → Settings → Player → 带宽不足时自动降低画质*, **off by default**; you decide whether the app may change your quality. When you turn it on: the "plays 1–2 s, stalls 3–4 s, repeats" cycle has exactly one root cause — sustained throughput below the stream's bitrate — and no buffer size can fix it (a bigger buffer only postpones the stall). The player measures *content seconds advanced ÷ seconds elapsed* over 15-second windows and, after two consecutive windows below 60 %, drops to **the highest quality tier your measured speed can actually carry** — in one step, not one tier at a time (walking 8K → 1080P one tier per round would take minutes of stuttering), and resumes from the same position.
- **Automatic line-switching stays a separate, off-by-default switch** (*Me → Settings → Player → 卡顿时自动换线（实验）*). The quality drop never switches edges, so it cannot land on a rejected candidate — the failure mode behind the earlier "video track died while audio kept playing, then reload gave a black screen". Both switches now live on the Player settings page, and their labels/descriptions go through the AI-translation pipeline like the rest of the UI.
- **A measuring bug that made the old self-healing a no-op.** mpv's `cache-pause` sets `pause=yes` whenever the cache runs dry, and `media_kit` derives `stream.playing` straight from `pause` — so during the very stalls the watchdog exists to catch, `isPlaying` was `false` and the guard reset the measurement window on every hiccup. A 15-second window could therefore never complete, and the throughput ratio was never computed: the "slow line" self-healing added back in v0.2.12 had never once fired. The guard now only treats a *user* pause / EOF / backgrounding as "don't measure" (using mpv's `paused-for-cache` signal), so windows accumulate across stalls. The app also starts at the **highest tier your account can access** (upstream default, up to 8K/HDR) — worth knowing when comparing against the official app, which starts at 1080P.
- **Video & audio stream URLs now come from the same source as the official bilibili app.** Playback no longer uses the web endpoint `/x/player/wbi/playurl` — it uses the app's own gRPC `bilibili.app.playurl.v1.PlayURL/PlayView`, and the media request is fingerprinted the way the app fingerprints it. This is not cosmetic: the CDN validates the request against the *token's* issuing client. Measured on the same video from the same IP — a **web** token is only accepted together with `Referer: https://www.bilibili.com` **and**, on `upos-*-mirror*ov` edges, a Safari/macOS user-agent (Chrome and BiliDroid UAs get a hard `403`); an **app** token is only accepted with **no** `Referer` at all (any UA). The two are mutually exclusive, so the old web path was one UA/header change away from losing the video track — and the audio page, which already used the app endpoint, is exactly why it never stuttered while video did. Streams are now played in the order bilibili hands them out (no edge-picking, no host rewriting), and the player switches `user-agent`/`referrer` per source. The web call is still issued **in parallel**, purely for the metadata the app endpoint doesn't return (subtitle-language list, resume position, clip info), so nothing else regresses. Switch: *Settings → Player → 直链取流与官方 APP 一致* — on by default, off restores the old web behaviour.
- AI interface & content translation with **translate-once + local persistence** — never re-translated on reopen.
- ~35 target languages via **your own** OpenAI-compatible endpoint; the translation endpoint is fully **independent** from AI video summary.
- Per-comment **Original ⇄ Translation** toggle; hyperlinks are preserved and stay clickable.
- **Danmaku translation** — an independent player toggle that pre-translates ahead of the playhead in ~15-second batches.
- **Thinking-mode** switch, **test-translate**, and a batched/concurrent pipeline (progressive per-chunk apply for faster first load).
- **Tap-to-switch caching, always responsive.** Tapping any queued item starts it **immediately** and sends the item that was downloading back to the queue — there is no download lock any more, so a stalled edge or a hung metadata request can never make the list ignore your taps. A hard failure now names its reason, and the queue moves on to the next item instead of dying on the first one.
- **First-launch onboarding** dialog pointing to *Settings → AI → AI interface translation*, with a one-tap shortcut to that page.
- **Toggle semantics are now explicit**: turning AI translation **off** falls back to the original text everywhere and issues **zero** API requests (your token/quota is never touched); turning it **on** translates foreign-language content — e.g. comments — into your selected language.
- **Worldwide playback**: outside mainland China the player now picks bilibili's own **overseas edges** (Akamai / `mirror*ov`) straight from the geo-routed stream URLs instead of forcing a China-only mirror, which is what caused “audio plays, video freezes” and endless retry toasts.
- **Mid-playback video stalls, done properly this time.** DASH video and audio are two separate signed URLs, so a throttled edge can starve only the video: mpv reports **no error at all**, and its position keeps advancing on the **audio** clock — which is exactly why the previous “position frozen” watchdog could never fire and v0.2.10 felt unchanged. Detection now uses the buffer itself (`buffering` sustained / forward buffer drained) held for **20 seconds**, and recovery is tiered and rate-limited: switch to another edge bilibili already handed us (never a rewritten host, so no 403), else re-request the playurl — at most once every **3 minutes**, at most **3 times per 10 minutes**, and short 2–5 s hiccups are left to the buffer instead of being “fixed” by a reopen that throws the buffer away.
- **The automatic line-switching / quality-dropping is now opt-in and OFF by default** (*Settings → Player → 卡顿时自动换线/降画质（实验）*) while the failure mode behind it is investigated. Reported sequence: stutters started, then the **video track died while audio kept playing**, then “重载视频” gave a black screen. The mechanism that fits best: an automatic switch can land on a candidate whose **video** URL is rejected (403 from an overseas IP) while its audio URL still delivers — mpv then plays audio over a frozen picture and emits **no error at all**, so nothing recovers, and a reload re-requests into the same situation. A user-configured custom CDN node rewrites hosts the same way and has exactly the same failure mode. With the switch off the player issues **no** automatic re-opens at all (upstream behaviour). Also: picture parameters are re-applied after a manual line switch.
- **Single-loop no longer parks at the end (video as well as audio).** The video player's “从头播放” path had the same defect as the audio page: it seeked to 0 *before* `play()`, and `seek()` clears `media_kit`'s `completed` flag — which is exactly the flag `play()` needs in order to perform the real restart — so it degraded into a no-op `pause=false` and could freeze on the last frame with the play button still showing *playing* (its inner seek wasn't even awaited, so it also raced). It now plays first, verifies 250 ms later, and only then falls back to an explicit `pause → seek(0) → play`.
- **Audio single-loop no longer stops at 00:00.** On the audio page, “单个循环” could finish, snap the bar back to 00:00 and then just sit there with the play button still showing *playing* — occasionally, but often. Cause: `media_kit`'s `play()` only performs the real restart (seek to 0 → `playlist-pos=0` → unpause) **while `state.completed` is still true**, and the old fallback called `seek(0)` *first* — which clears `completed` — so `play()` degenerated into a no-op `pause=false` on a player that was already parked at EOF, while still emitting "playing" to the UI. The restart now calls `play()` **first**, while `completed` is still set, so the library performs its full restart; it verifies 250 ms later and only then falls back to an explicit `pause() → seek(0) → play()` (which is also what makes a manual tap on the play button recover from a stuck state). Also fixed: the `completed:false` event emitted after a seek was being reported to the media session as “playback finished”.
- **A line that is merely *slow* now heals itself too.** The previous watchdog only saw a *frozen* player, so the classic overseas pattern — play 1–2 s, stall 5 s, repeat forever — never triggered it (every 2 s of playback reset the counter) and no buffer size can fix it, because the line's throughput is simply below the stream's bitrate. The player now measures **content seconds advanced ÷ seconds elapsed** over 15-second windows; two consecutive bad windows (under 60 %) mean *this line can't carry this bitrate*, and it escalates: switch to another edge bilibili already handed us → if that still can't keep up, **automatically drop one quality tier** (toast: 已自动降低画质, position preserved) → and if there is no other edge and you are already at the lowest tier, it re-requests the playurl once and then **stops touching anything** instead of looping.
- **Bigger default video buffer (4 MB → 32 MB forward).** 4 MB is only ~4 s of an 8 Mbps stream and ~1–2 s of 4K, so any overseas throttle drained it and produced the “stutters every few seconds” cycle. The default demuxer buffer is now 32 MB (~16 s, still clamped by 缓冲时长), addressable in *Settings → Player → 缓冲大小*. Live streams keep their own small cap so the picture never drifts far behind the live edge.
- **Downloads**: a stalled line is now decided in **5 seconds of zero bytes** — switch to the next signed edge, at most twice (so one task tries 3 lines); when there is nothing left to switch to, it either **yields** to another queued item (partial file kept, fresh stream URLs when its turn comes again) or, if nothing else is queued, reports **download failed**. On top of that, a matching 5s “no new bytes in **any** phase” **global** watchdog also covers the phases where the per-line timer isn't running yet (a switched edge that accepts the connection but never replies) — that was the old “frozen at a fixed MB forever” bug. Rotation keeps resuming from the partial file, audio no longer gets corrupted by rejected Range requests, a line trickling below ~32 KB/s on the last edge re-requests fresh stream URLs (or fails), danmaku fetching is time-boxed and optional so a slow overseas `dm` endpoint can't wedge the queue, and if the queue is ever held up longer than 8s the UI names the stage it is stuck in. Any hard failure now surfaces with its reason (disk write errors and other non-HTTP exceptions can no longer leave a row sitting on “downloading” forever), and when an item fails for good the queue automatically moves on to the next one instead of dying on the first failure.
- **Downloads**: a stalled line is now decided in **5 seconds of zero bytes** — switch to the next signed edge, at most twice (so one task tries 3 lines); when there is nothing left to switch to, it either **yields** to another queued item (partial file kept, fresh stream URLs when its turn comes again) or, if nothing else is queued, reports **download failed**. On top of that, a matching 5s “no new bytes in **any** phase” **global** watchdog also covers the phases where the per-line timer isn't running yet (a switched edge that accepts the connection but never replies) — that was the old “frozen at a fixed MB forever” bug. Rotation keeps resuming from the partial file, audio no longer gets corrupted by rejected Range requests, a line trickling below ~32 KB/s on the last edge re-requests fresh stream URLs (or fails), danmaku fetching is time-boxed and optional so a slow overseas `dm` endpoint can't wedge the queue, and if the queue is ever held up longer than 8s the UI names the stage it is stuck in. Any hard failure now surfaces with its reason (disk write errors and other non-HTTP exceptions can no longer leave a row sitting on “downloading” forever), and when an item fails for good the queue automatically moves on to the next one instead of dying on the first failure.
- **Faster caching from overseas.** The downloader now keeps an **Akamai global-edge variant** of each signed stream URL as an extra candidate, and treats anything under **512 KB/s** as slow enough to switch (the old bar was 64 KB/s, so a mainland edge throttled to ~100 KB/s was never abandoned — that was the “always 100 KB/s in Japan” report).
- **Audio progress is shown too.** During “downloading audio” the row now reports combined video+audio MB / MB instead of a blank, so long exports no longer look frozen at the last video byte.

**Fork lineage**: PiliBabel → PiliNara → PiliPlus → PiliPala. GPL-3.0, same as upstream.

> Unofficial third-party client, not affiliated with or endorsed by bilibili. For learning & testing; please delete within 24 hours of download.

### PiliBabel v3.9.6

**Every search box outside the home screen now shows results as you type — no Enter needed.**

History, favorites, watch-later, followed users, and the download list used to wait for you to press Enter; they now fire a debounced search (200 ms) right after you stop typing, and clear back to the initial state when you empty the box. The two-tab search screens — live, UP space (videos and posts), and in-video comments — behave the same way. Enter still works as an instant search; on live search, a digits-only query is deliberately left to Enter so typing a room number doesn't jump rooms mid-typing. Keyword resolution and the simplified/traditional variant search from 3.9.5 run unchanged under the hood, with per-word caching so continuous typing doesn't multiply requests.

**The chapter (segment) bar under the video no longer shrinks its text into unreadability.** When a segment title is wider than its segment, the bar used to scale the whole label down proportionally — with long original titles and even longer translations, the glyphs ended up a few pixels tall. It now wraps the title automatically inside its own segment, up to 3 lines (ellipsis beyond that), at a fixed, readable font size; the bar simply grows taller to fit the tallest segment, and looks exactly like before when everything fits on one line. Translated titles re-layout as soon as they arrive.

Nothing else changed: the home screen search keeps its suggestion-as-you-type flow, and all variant searches stay first-page-only with per-item de-duplication.

### PiliBabel v3.9.7

**The app now follows your system language — with a switch to lock your own choice.**

Every launch compares the chosen app language (Settings → AI Translation → “Choose app language”) against the system language. When they differ, a guided animation walks you there step by step: the AI Translation page scrolls into view, then further to the language field, the picker opens so you can see the full list, and after a short pause the system language is selected for you — whatever you tap yourself in that window wins, and the whole interface rebuilds in the new language the moment the picker closes. This replaces the old first-launch-only onboarding: new installs still auto-enable AI translation silently on the built-in free model, but the language switch is now the same guided flow as everyone else's, and it re-runs on every launch whenever the languages drift apart — including after you change your system language.

A segmented toggle right below the picker controls it: **Follow system language** (default) keeps the behavior above and also aligns immediately when you switch back to it; **Lock my chosen language** opts out entirely — no detection, no switching, your pick stays untouched. All new labels are translated through the same AI translation as the rest of the interface. System-language detection also handles script subtags correctly (zh_Hant → Traditional Chinese) and no longer produces language codes retired in 3.8.10.

### PiliBabel v3.9.8

**Two font-setting bugs are fixed — both found and reported by @masktao (#5, #6). Thank you!**

On wide windows the settings page switches to a two-pane layout, and the font page was embedded without its app bar — which is where the “Reset” and “Apply” buttons lived. Embedded like that, font changes had no way to be saved at all and silently reverted after a restart (#5). The same pair of buttons now sits at the foot of the font page whenever it is embedded; saving also no longer pops the whole settings page, which the old back-then-apply flow would have done from the embedded position.

The settings search indexed only the entries inside the seven category pages, so the page-level entries — fonts, AI translation, theme & colors, WebDAV, About — could never be found, and searching for “font” returned nothing (#6). Those five page entries are now part of the search index and open their page when tapped.


### PiliBabel v3.10.21

**External-link fallback fix.**

- When an `intent://` link has no matching app on the device (e.g. Google Maps not installed), `PageUtils.launchURL` now rewrites `intent://host/path` to `https://host/path` and opens it in the browser; only if that also fails it shows a friendly message ("Unable to open external app; the matching app may not be installed") instead of dumping the raw `PlatformException(ACTIVITY_NOT_FOUND, …)`.
- Plain https launches that fail now also show a friendly message instead of "Could not launch …".
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 211/211, `verify_readmes.py` reports 45/45 READMEs at 3.10.21, and the Traditional-Chinese tail check passes.

### PiliBabel v3.10.33

**List editors gained a filter.**

- **What's new**: The list editors used by settings lists such as blocked users and banned keywords now support filtering: tap the search button in the title bar and the entries are filtered locally by keyword or UID as you type, with a "no matching results" empty state. The scroll position resets while typing so matches stay in view.
- **Interaction polish**: A failed save validation (or an uncommitted add) automatically exits the filter state so the error marks are visible; the empty-list case hides the filter button; tooltips are unified to "filter" wording.
- **Source**: Ported from PiliNara commits `4ff3ebf19` + `7d5563896` (2026-12-19), adapted to PiliBabel's localized strings.
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 290/290, `verify_readmes.py` passes 45/45 at 3.10.33, and the Traditional-Chinese tail check passes.
