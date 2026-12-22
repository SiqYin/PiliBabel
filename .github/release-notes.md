### PiliBabel v3.10.32

**Copy actions now give you the displayed (translated) text.**

- **What changed**: Long-press copy on the video title and the danmaku list, tap-to-copy on profile names, and the reply "copy all / free copy" panel used to put the *original untranslated* text on the clipboard even though the interface showed the translation. All of these now copy exactly what is displayed — the translation when one is shown, the original otherwise.
- **How**: Title / danmaku list / profile-name copy reuse the same `uiTx` lookup the UI renders with (cache hit = translation). The reply copy uses the new async lookup `commentTextAsync`, which waits for the translation to arrive before copying (official "show translation" replies prefer the official translation; entries switched to "show original" still copy the original). 3 new unit tests cover the behavior.
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 290/290, `verify_readmes.py` passes 45/45 at 3.10.32, and the Traditional-Chinese tail check passes.
