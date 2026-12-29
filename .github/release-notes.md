### PiliBabel v3.12.5

Unified AI Video Summary (Option A): combines Bilibili's official free AI summary with custom OpenAI-compatible AI Chat under a single default-on entry, adds full multi-language translation for official summaries, and consolidates Settings.

#### What's New
- **Unified default-on `AI` entry**: `Pref.enableAiChat` now defaults to `true`; the video action bar `AI` button opens one unified panel with a smooth `BubbleSegmentedControl` switcher (`Official Summary` / `AI Chat`). Duplicate header icons are hidden when the unified entry is enabled, and the card long-press menu supports the unified setting.
- **Zero-config Bilibili official free summary default**: when no custom API is configured (and no chat history exists), the panel opens directly on Bilibili's official free AI summary (`/x/web-interface/view/conclusion/get`) with full state handling (loading, success, login prompt, processing, unsupported, and error retry).
- **Full multi-language translation & safer seeking**: `AiConclusionPanel` now translates `summary`, `title`, and `content` via `uiTx(...)` with live reactive refresh, adds safe timestamp seeking (`heroTag` / `onSeek`), and provides one-tap copy (`formatPlainText`) and refresh actions.
- **Custom AI onboarding & seamless switching**: switching to `AI Chat` without a custom API shows a Material You onboarding card leading to Settings; when configured, users can switch freely between the free official summary and multi-turn AI Q&A / multi-part analysis. Clearing chat history (`clearChatMessagesOnly`) preserves the cached official summary.
- **Consolidated Settings**: removed the duplicate legacy `Enable AI Summary` toggle from *Settings → Extra Settings*, keeping one clear `AI Video Summary` entry with dynamic status text and an API status card inside `AiSettingPage`.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Docs**: All 45 language READMEs updated with `3.12.5`.
