### PiliBabel v3.10.19

**Traditional Mongolian (mn-Mong) layout and numerals.**

- **Line height**: when the language is mn-Mong, all TextTheme styles get `height: 1.0` + even leading; the home-feed card title height changes from 1.38 to 1.0. Fixes clipped 4-line titles and multi-line buttons (e.g. the "Mine" quick entries) whose third line pressed onto the divider / overflowed.
- **Numerals/punctuation**: after Cyrillic→Traditional-Mongolian transliteration, the translation pipeline converts Arabic digits 0–9 to Mongolian digits (U+1810–1819) and common Western sentence punctuation to Traditional Mongolian punctuation (。᠃, ，᠂, ：᠄, ！᠅, …᠁); `{0}` placeholders are skipped; dynamic numbers (views/duration/progress) are not globally replaced; brackets/quotes with no Traditional Mongolian equivalent are left as-is.
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 211/211, `verify_readmes.py` reports 45/45 READMEs at 3.10.19, Traditional-Chinese tail check passes.
- Note: the default line height 1.0 may need real-device fine-tuning.

**Thanks**: thanks to @masktao for reporting.