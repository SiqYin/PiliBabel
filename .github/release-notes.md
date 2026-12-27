### PiliBabel v3.11.4

**Syncs upstream PiliNara and PiliPlus improvements across danmaku merge performance, in-app PiP lifecycle safety, AI Video Assistant multi-P workflows, token auto-refresh, Geetest4 verification, SponsorBlock AIGC & node selection, playback/live-room reliability, and desktop fixes (cache preserved).**

- **Danmaku merge performance overhaul**:
  - Adds inverted-index candidate retrieval, columnar IPC serialization, a shared warm background Worker, two-phase emission with `cutoffProgress`, and offline background protobuf decoding while preserving `UiTranslateService` and `pretranslateLoadedDanmaku()`.
- **In-app PiP lifecycle & refcount cleanup**:
  - Retires timers and controllers cleanly on exit, balances `fromPop` and `_transferredPlayerRefToPip` reference counts, guards against non-autoplay preemption pause races, ensures live PiP refcount symmetry, and decouples PiP window scaling.
- **AI Video Assistant upgrades**:
  - Appends multi-P context automatically, adds cross-P timestamp parsing and direct jumping (`timestamp_parser.dart`), introduces a 4-second auto-collapsing long-text banner (`AnimatedSize`), and replaces the template selector with an MD3E menu.
- **Authentication & account reliability**:
  - Adds automatic token refresh (`lib/http/refresh.dart` and 6-field `account_adapter.dart`).
  - Integrates the Geetest4 risk verification dialog while preserving Linux desktop webview support.
- **SponsorBlock enhancements**:
  - Switches skipping to direct millisecond precision with segment merging and outro handling.
  - Adds the AIGC full-video category group and sub-categories, plus a selectable server node list (`assets/sponsor_block_servers.json` with `bsb.prts.cc` default and `/api/ready` → `status/uptime` fallback).
- **Playback, live room & UI improvements**:
  - Adds a searchable virtualized picker in AI model and font settings (preserving bundled LXGW WenKai and the dual-pane save footer).
  - Adds hot-page pagination budgets and request throttling.
  - Live room hardening: 16-byte TCP header guard, long-press continuous like (`like_button.dart`), plain-text chat/SC copy, fullscreen SC getter, `startTrace`/`stopTrace`, and `blackMids` feed filtering.
  - Playback & audio fixes: CDN host replacement hardening (port, HTTP/MCDN, `uparams`, `openFailureHint`), volume boost `alimiter` target and fallback, keeping `>100%` volume unlocked on reopen, background audio-only resume and PiP exit state, audio `playNext()` part advancement, and Android media skip notification icons (`ic_player_skip_next.xml` / `ic_player_skip_previous.xml`).
  - UI & content fixes: video pane resizer ratio tuning and mobile handle toggle, collection download multi-P confirmation, related video large-font layout, instant home `hideTopBar` gradient, PNG clipboard transcoding, default favorite folder editing, settings export/import clear order, opus link/CSS colors and `fontLevel`, vote decoration, video member panel, `member_comic` pagination, and `clipInfoList` download support.
- **Desktop & build fixes**:
  - Updates `audio_service_win` to `0.1.0` (`ref: upstream`), restricts macOS reopen to `MainFlutterWindow`, sets Linux `minimumSize: null` and links `-lgcc_s`, compacts the player `_moreBtn`, and removes unused `elfutils` from `linux_x64.yml`.
- **Cache preserved**: `promptRevision` remains `11`; existing translation caches are untouched.
- **Verification**: `flutter analyze --no-pub` reports **0 issues** across all modified and added files; full `flutter test --no-pub` passes **445/445** (+107 new tests across 13 new test suites); all 45 README consistency and script-hygiene checks pass.
