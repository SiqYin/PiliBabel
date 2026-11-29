### PiliBabel v3.10.11

**The "show full title" default now follows the target translation language, and the toggle is always manually adjustable.**

- For target languages 简体中文 / 繁體中文 / 粤语 / 简体吴语 / 繁體吳語 / 台湾闽南语, the option defaults to off (card titles at most two lines, matching the original). For all other languages (including Tâi-gí), it defaults to on (extra lines, since translated text is usually longer).
- When translation is off, it defaults to off.
- The toggle always takes effect and can be changed manually at any time (it is not auto-reset).
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 192/192, and `verify_readmes.py` reports 44/44 READMEs at 3.10.11.

**Thanks**: thanks to @masktao for reporting.