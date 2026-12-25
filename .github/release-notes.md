### PiliBabel v3.11.3

**Fixes the sleep timer displaying three consecutive `0 min` entries with clipped bottom buttons, upgrades the player's bottom-right Audio Track switcher, and adds a 2-option default audio-track selector under *Settings → AI Translation* (cache preserved).**

- **Sleep timer placeholder self-healing & guards**:
  - Adds `UiTranslateService.hasMissingPlaceholders()` and checks it in `isStaleTranslation()` so corrupted cached templates (e.g., `{0}分钟 → 0分`) are automatically purged on load without bumping `promptRevision` (stays `11`, preserving all valid cache entries).
  - Appends a strict placeholder-preservation rule in `_builtinTranslateOne()` and throws `FormatException` if output drops any `{n}` token.
  - Pins `{0}分钟`, `{0}小时`, `{0}小时{1}分钟`, and `60分钟` for `ja` / `ko` / `en`; `uiTxP()` falls back to the source template if placeholders are missing.
- **Sleep timer layout & translation polish**:
  - Replaces the non-wrapping bottom action `Row` in `ShutdownTimerService.showScheduleExitDialog()` with a horizontally padded `Wrap` so long labels (e.g., Japanese `動画を一時停止`, `アプリを終了`) wrap cleanly and remain fully tappable on narrow screens.
  - Fixes double `uiTx` wrapping on `ActionRowLineItem` (`e._label`), observes `UiTranslateService.to.revision` safely in `ShutdownPanel`, parameterizes the confirmation toast with `uiTxP()`, and wraps the waiting countdown text in `uiTx()`.
- **Prominent bottom-right Audio Track switcher**:
  - Upgrades `BottomControlType.aiTranslate` (enum identifier preserved for saved fullscreen layout compatibility) from `Icons.translate` to `Icons.record_voice_over_rounded` / `_outlined` with an explicit **Audio Track** label, accent highlight when a dubbed track is active, updated tooltip, and live `Obx` menu items with selection checkmarks (*Original Audio* + track titles).
  - Updates `PlayerLayoutControl.aiTranslate` label and `PlayerControlFace` preview to **Audio Track**.
  - `VideoDetailController.setLanguage()` now normalizes `currLang.value ?? ''` to avoid redundant reloads on original audio, preserves current playback position via `playedTime`, and displays a confirmation toast.
- **2-option default audio-track setting**:
  - Replaces the toggle under *Settings → AI Translation* with a `SegmentedButton<bool>` (**Follow App Language** [default] vs. **Original Audio**, reusing `Pref.audioTrackFollowUiLang`) with mode-specific helper text; extends `PrewarmStrings` for sleep timer and audio-track labels.
- **Verification**: `flutter analyze --no-pub` reports **0 issues** across all 8 modified `lib/` files and the new regression test; full `flutter test --no-pub` passes **338/338** (+7 new regression tests including a `320px` narrow-screen widget test); all 45 README consistency and script-hygiene checks pass.
