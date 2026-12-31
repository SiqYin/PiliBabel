### PiliBabel v3.13.17

Merges upstream **PiliPlus Batches B1, B2, C1, and C2** — **24 landed items** (plus 1 verified N/A: `23d45c122`, and 10 incompatible/unmatched upstream commits skipped) — while preserving all PiliBabel customizations (`UiTranslateService`, `v3.13.13` phone orientation scoping, `v3.13.14` Audio failover/duration fixes, `v3.13.15` badge ellipsis, crystal frosted glass, transparent player bars, and `promptRevision = 11`).

#### What's New

**Batch B1 — Player, UI & Compatibility Fixes (15 landed, 1 N/A)**
- **Search end-date unlock (`34bb65cee`, `#3860`)**: Unlocks video search end-date picker back to `2009-06-26` and resets the begin date when unset or after the selected end date.
- **PGC clean share links (`ec16fc06f`, `#3862`)**: Extracts `buildCopyLinkTile` (preserving `uiTx` labels) and removes playtime from default PGC copied links while keeping exact-time sharing on the dedicated action.
- **Dynamic `app_logo.png` cover guard (`007f285d2`)**: Checks non-empty cover strings and skips `safeThumbnailUrl` for `app_logo.png`, preserving all `CoverTranslateButton` overlays.
- **Live emote permissions (`4191044e0`)**: Parses `perm`, `unlockShowText`, and `unlockShowColor`; dims locked emotes (preserving `reduceLuxColor`), renders translated unlock badges, and disables tap-to-send.
- **Image viewer progress toggle & `GlobalData` `late` init (`0295ef0aa`, `bf51b9e63`, `#3868`)**: Converts `GlobalData` fields to `late`, adds `showImageViewProgress` preference (default `true`), safely handles `null` URLs in `thumbnailUrl`, and adds `test/utils/image_thumbnail_test.dart`.
- **Live fans panel & WebView safe area (`4c6d9e59e`)**: Restores the live room fans panel menu item (translated), guards `routeObserver` subscription when `widget.url != null`, and wraps WebView with `SafeArea(top: false)`.
- **iOS `PingFang SC` fallback (`4c1647462`, `#3886`)**: Defaults to `PingFang SC` on iOS and appends native CJK fallbacks **after** `baseFallback` so on-demand fonts retain priority.
- **Coin thunder, semantics, gesture & controls guards (`548a28421`, `97b540936`, `2a7c04457`, `1a302c67f`, `0e05082f7`, `#3917`)**: Repositions the coin thunder overlay (skipping the upstream `kReleaseMode` login bypass), restores `SemanticsRole.tab` labels on vertical tabs, sets `textDirection = ltr` on indicator/indent semantics, lowers non-fullscreen horizontal gesture threshold to `14.0`, and guards initial toolbar sync with `!controlsLock.value`.
- **Explicit `isPipMode` & `playOwnerTag` recovery (`db2229880`, `87bdad952`, `#3836`)**: Makes `isPipMode` required across player/danmaku widgets, passes `autoplay` explicitly to `_initializePlayer(bool autoplay)`, adds `setPlayOwnerTag`, and restores ownership when modal bottom sheets close (guarded by `!isClosed && !_abandonedForAudio`).
- *(N/A: `23d45c122` multi-line blacklist UID input — PiliBabel's `blacklist/view.dart` has no `_onAddMid` dialog.)*

**Batch B2 — gRPC IM, Dimensions, Reload-to-Top & Dependency (4/4)**
- **gRPC IM `UpdateAck` & `GetTotalUnread` (`86649e8a9`)**: Adds `ImGrpc.updateAck`, acknowledges the newest message (`msgs.first`) instead of `msgs.last`, switches `MainController.queryUnreadMsg` to `ImGrpc.getTotalUnread()`, and updates `disableLikeMsg` live from settings.
- **Required `dimension` on `toVideoPage` (`7ffac2fb0`)**: Passes `episode.dimension` for PGC/PUGV routes and updates all 13 remaining call sites with `dimension: null`.
- **`CommonReloadMixin` jump-to-top (`e494ec5f4`, `#3867`)**: Migrates 19 controllers/views to scroll cleanly to top on reload.
- **`dlna_dart` update (`02bb3a727`)**: Bumps `dlna_dart` from `^0.1.0` to `^0.1.4` (single dependency change; `flutter: 3.47.2` and `media_kit` unchanged).

**Batch C1 — Linux AppStream, TabBar & PlayerBar (3/3)**
- **Linux AppStream metainfo (`45d65997b`, `#3834`)**: Adds `assets/linux/com.example.pilibabel.metainfo.xml`, updates `com.example.pilibabel.desktop` (`zh_CN` / `zh_TW`), and integrates AppStream metadata into `linux_x64.yml` (deb/rpm/AppImage).
- **Non-home TabBar cleanup (`b83788557`)**: Updates `dynamics_detail`, `live_room/contribution_rank`, and `member` tab bars while keeping `home/view.dart` and `video/view.dart` untouched. Added `test/common/widgets/tabbar_test.dart`.
- **`PlayerBar` slotted refactor (`69b784969`)**: Rebuilds `PlayerBar` using `SlottedMultiChildRenderObjectWidget`, splits `skip` into `skip2Prev` / `skip2Next` with legacy `'skip'` migration, keeps `aiTranslate` and `viewPoints` unwrapped so translated labels never truncate, and preserves transparent player bars. Added `test/pages/player/player_bar_test.dart`.

**Batch C2 — Global Font-Weight Alignment (2/2)**
- **`ThemeExt.bold` across 42 UI files (`68fbba7c9`, `#3805`)**: Aligns bold text with the user's configured app font weight via `ThemeExt`, preserving `PBadge` ellipsis, `uiTx`, `CoverTranslateButton`, and `v3.13.14` `AudioPage` fixes.
- **Font-weight migration & test (`4ed799131`)**: Retains `appFontWeightV1 -> appFontWeightV2` migration and adds `test/utils/font_weight_test.dart`.

*(Skipped 10 upstream commits: `20f6f0228`, `5ce265e9d`, `948adfe5b`, `4e4db7ce0`, `67581fc0c`, `ba910bb47`, `55ddd6e86`, `5a23b0995`, `114d57e78`, `e2b82e374`.)*

#### Verification & Compatibility
- **Static analysis**: `dart analyze` — **0 errors, 0 warnings** (1 pre-existing `info`).
- **Tests**: **643/643 passed** (added `image_thumbnail_test.dart`, `tabbar_test.dart`, `player_bar_test.dart`, and `font_weight_test.dart`).
- **READMEs & AppStream**: **45/45 READMEs consistent** (13 sections / 33 bands); `com.example.pilibabel.metainfo.xml` validated.
- **Translation cache preserved**: `promptRevision` remains `11`.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
