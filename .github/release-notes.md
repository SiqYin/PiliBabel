### PiliBabel v3.13.16

Merges all **Category A upstream stability, compatibility, and crash fixes** from **PiliNara** (`661ebe469..main`) and **PiliPlus** (`3a69534d4..main`) — 24 items reviewed (22 code updates landed, 2 verified already present in PiliBabel) — while preserving all PiliBabel customizations (`UiTranslateService`, `v3.13.13` phone orientation scoping, `v3.13.14` Audio failover/duration fixes, crystal frosted glass, and `promptRevision = 11`).

#### What's New

**Player, PiP, Desktop & Linux Stability**
- **`onCloseAll()` teardown hardening** (`PiliNara 9e41fa551`): Exits desktop PiP/fullscreen, resets `isFullScreen`, stops active video/live in-app PiP overlays before popping to root and disposing, and guards `dispose()` / `_onPopInvokedWithResult()` / `SimpleVideo` against `isCloseAll` and null `videoController`.
- **`exitDesktopPip()` bounds order** (`PiliNara 4392d64a3` / `PiliPlus c92f5d640`): Awaits `setAspectRatio(0)` before restoring `minimumSize` and `bounds` so GTK3/Wayland WMs do not clamp restored window bounds.
- **Linux detached `xdg-open`** (`PiliNara d93e3e9d7` / `PiliPlus c92f5d640`): Adds `PathUtils.openDir()` using `ProcessStartMode.detached` on Linux so opening folders never hangs, and reuses it in both download folder entry points.
- **Linux Wayland hide/show blank-window workaround** (`PiliPlus c92f5d640`): Adds `GDK_WINDOWING_WAYLAND` `map-event` leaf resize queueing in `linux/runner/my_application.cc` (`flutter/flutter#197519`).
- **Player null safety & late-URL guard** (`PiliPlus eb323b1a3`, `2fa4ccbba`): Null/disposed guards in `isCompleted`, `onDoubleTapCenter()`, and `preInitPlayer` checks; tracks `playOwnerTag` on `setPlayCallBack` so closed or covered video pages ignore late play URL responses.
- **Media session cleanup** (`PiliPlus cb8030021`): Clears the system media session when the last video page disposes or `clear()` is called, even if background playback was toggled off.

**CDN, Auth/Refresh, WBI & Download Reliability**
- **UPOS mirror explicit port support** (`PiliPlus d5e0340b9`): Matches optional `:port` in `_mirrorRegex` and normalizes explicit ports to `:443` for backup and overseas direct selections.
- **Akamai bounded Range streaming** (`PiliPlus b8636b985`): Appends `request_size=4194304` to `stream-lavf-o` when all active tracks use Akamai (avoiding HTTP 403 on open-ended Range) and sends bounded `Range` headers in CDN speed tests.
- **WBI key cache fixes** (`PiliPlus 55acfd456`, `8783e7b90`): Moves fetch inside `try`, persists `timeStamp` only on success, checks full year/month/day, and clears `_future` in `whenComplete` so failed or next-day fetches never pin stale keys.
- **Token refresh & CSRF sync** (`PiliPlus efea12f90`, `6b4f60a77`): Updates `LoginAccount.csrf` when `bili_jct` rotates, passes `Options(extra: {'account': account})` in `RefreshHttp.confirmRefresh()`, returns `LoadingState<Map>`, and removes debug `jsonEncoder.convert` calls that threw on non-JSON payloads.
- **Download Range-ignore recovery** (`PiliPlus abca2a130`): Restarts cleanly from byte 0 when a server ignores `Range` and responds HTTP 200 for `received > 0`.

**Feed Pagination, Controllers, Replies, Dynamics, Live & Login**
- **Pagination & loading guards** (`PiliPlus 23e104b11`, `3cbf937a7`, `40e53baf0`, `b73039838`): Stops recursive dynamics/member pagination when `offset` is empty or unchanged; wraps `CommonDataController` / `CommonListController` `queryData` in `try/finally`; recomputes `isEnd` on received-likes refresh; shows retry when initial recommendations fail with no cached items.
- **Live block rules & replies** (`PiliPlus 214d29025`, `0d2ff51df`): Removes live block rules by item instead of stale index; moves `replyCast` to `ReplyUtils` with full `memberV2` hydration and reads `memberV2.basic` in child replies and delete dialogs.
- **Dynamics, history & login fixes** (`PiliPlus d36f9c27b`, `5b6c72cd1`, `3360d4051`): Reuses resolved like icon color when `like.status` is null; marks `HistoryItemModel.playbackProgress` stale after first read; keeps virtual keyboard open during inner horizontal scrolls on the login page (`notification.depth == 0`).
- *(Already present in PiliBabel: `1d695fe1a` `showTranslation` check in `reply_item_grpc.dart`, `9556ceb7e` count-before-zero in `like_button.dart`.)*

#### Verification & Compatibility
- **Static analysis**: `dart analyze` across all 39 modified/added files — **0 errors, 0 warnings** (2 pre-existing `info` hints).
- **Tests**: **639/639 passed** (added 7 upstream test suites + extended `video_utils_test.dart` and `pip_lifecycle_cleanup_test.dart`).
- **Translation cache preserved**: `promptRevision` remains `11`.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
