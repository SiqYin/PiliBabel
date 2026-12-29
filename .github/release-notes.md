### PiliBabel v3.13.1

Refines the home-feed refresh divider into a slim horizontal bubble bar with reactive UI translation, and updates the 9 showcase screenshots used across all 45 language READMEs.

#### What's New
- **Slim horizontal "Last seen here, tap to refresh" bubble divider (`RcmdLastSeenDivider`)**: Replaced the full video-card-sized gap in `RcmdPage` with a compact, full-width pill bubble framed by thin horizontal dividers using `SliverMainAxisGroup`, preventing wasted grid space and misalignment after odd counts of newly fetched videos. Supports both `PiliBabel` and `PiliPlus` styles, smooth shift-down animation, press feedback, and ellipsis overflow handling on narrow widths.
- **Reactive translation & prewarming**: Switched the divider text to single-line `上次看到这里，点击刷新` inside an `Obx` subscribed to `UiTranslateService.to.revision` so translations apply live and update on language switches; added the string to `PrewarmStrings` and precached it in `RcmdController` when `savedRcmdTip` is enabled.
- **Refreshed README showcase screenshots**: Replaced all 9 screenshots (`assets/screenshots/readme_{en,zh,ja}_{home,dynamics,mine}.jpg`) with up-to-date captures (including the updated English dynamics capture), preserving the exact language mapping across all 45 READMEs.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Docs**: All 45 language READMEs updated with `3.13.1`.
