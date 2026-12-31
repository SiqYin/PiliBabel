### PiliBabel v3.13.18

Fixes **6 verified root causes** behind `AudioPage` ("Listen to video") double audio, unresponsive Play/Pause controls, and forced backup-line failover — especially when opening `/audio` while the video page is still loading — while preserving all PiliBabel customizations (`promptRevision = 11` and `flutter: 3.47.2`).

#### Root Causes & Fixes

- **Full `PlPlayerController` suspension while `/audio` is active** (`lib/plugin/pl_player/controller.dart`, `lib/pages/video/controller.dart`, `lib/pages/audio/view.dart`):
  - The `"Current line is too slow, switched to backup line"` toast existed solely in `PlPlayerController`, not `AudioController`.
  - Adds `suspendedForAudio`, `_audioSuspendGen`, `suspendForAudioPage({bool stopMedia})`, and `resumeFromAudioPage()` (with `_hasDataSource` guard to prevent `LateInitializationError` before `setDataSource()`).
  - Suspends `_stallTimer`, silences `stream.error` (including delayed 3s retry and `_isStreamTruncated` callbacks), cancels `MediaProxy`'s `'video'` scope, and blocks `setDataSource()`, `_initializePlayer()`, `play()`, `_rawPlay()`, `playIfExists()`, `_checkPlaybackStall()`, `_recoverInitialLoadHang()`, `_recoverPlaybackStall()`, `_switchToNextLine()`, and `refreshPlayer()`.
  - Tightens `VideoDetailController.abandonForAudioPage()`'s `ready` check with `!isQuerying && !p.processing && p.isCurrentVideoSource(...)`, guards `playerInit()` and all 5 subtitle `PlPlayerController.playIfExists()` call sites, and adds a defense-in-depth suspend in `_AudioPageState.initState()`.
- **`MediaProxy` scope isolation** (`lib/utils/media_proxy.dart`):
  - Previously keyed `_active` solely by `upstreamUri.path`, causing `AudioPage` to forcibly close `VideoPage`'s in-flight `HttpClient` on the same audio track and triggering `Stream ends prematurely` -> backup-line failover with `play: true`.
  - Adds `scope` (`&s=video` / `&s=audio`), `noReferer` (`&nr=1`), and `MediaProxy.cancelScope(scope)`.
- **Stop leaking `Referer` onto `BiliDroid` / APP-signed streams** (`lib/utils/media_proxy.dart`):
  - Previously checked `!ua.contains('Bilibili')`, missing `Constants.userAgent` (`BiliDroid/...`), which injected `Referer: https://www.bilibili.com` onto APP-signed `bilivideo.com` / `bilivideo.cn` URLs under the default `mediaProxyConns == 2` and caused HTTP 403 / 302 fallbacks.
  - Now skips `Referer` injection whenever `noReferer == true` or UA contains `BiliDroid` / `Bilibili`.
- **Move `stream-lavf-o` out of comma-split `Media.extras` + filter non-fatal mpv errors + fix `_openedAt` timing** (`lib/pages/audio/controller.dart`, `lib/plugin/pl_player/controller.dart`):
  - `media_kit` joins `Media.extras` entries by comma, causing libmpv option-parse errors on `stream-lavf-o`. Both players now apply `stream-lavf-o` and `http-persistent` via `setProperty` before `open()` (adding Akamai `request_size=4194304` on `AudioController` as well).
  - Adds `AudioController.isFatalOpenError()` to ignore option-parse and codec hints so only genuine open/network errors trigger backup-line failover.
  - Moves `_openedAt` and `_armStartWatchdog()` right before `p.open(...)` so `Player.create()` does not consume the 800ms grace window.
- **Explicit `play()` / `pause()` in `AudioController.playOrPause()`** (`lib/pages/audio/controller.dart`):
  - Replaces ambiguous `cycle pause` (which could reverse state when a queued call finished after the 2s FFI timeout fallback) with explicit `play()` / `pause()`, immediate `_wantPlaying` / `animController` / `audioSessionHandler` sync, and `_isEffectivelyPlaying(p)`.
- **`AudioSessionHandler` delegation for `/audio`** (`lib/services/audio_session.dart`):
  - Routes interruption pause/resume and becoming-noisy events to `videoPlayerServiceHandler` while `suspendedForAudio == true || Get.currentRoute == '/audio'` instead of waking `PlPlayerController.playIfExists()`.

#### Verification & Compatibility
- **Static analysis**: `dart analyze` across all 8 modified/added files — **0 errors, 0 warnings** (1 minor test `info`).
- **Tests**: **649/649 passed** (expanded `test/audio_progress_sync_test.dart` to 8/8 and added `test/utils/media_proxy_headers_and_scope_test.dart` 3/3).
- **READMEs & AppStream**: **45/45 READMEs consistent** (13 sections / 34 bands); `com.example.pilibabel.metainfo.xml` validated.
- **Translation cache preserved**: `promptRevision` remains `11`.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
