### PiliBabel v3.10.12

**Translation freeze after switching target language, plus three new empty glossary tables.**

- **Translation**: switching the AI-translation target language no longer freezes translation until restart. On a language switch the pipeline now resets its flush gate and invalidates the previous in-flight round; per-request receive timeout is 60s and each flush round has a 150s watchdog, so a stuck request can no longer leave `_busy` permanently true (which previously stopped translation for every language until the app was killed).
- **Glossary**: added three empty glossary tables (0 entries, to be filled later): Silver Palace, Petit Planet, Honkai: Nexus Anima.
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 192/192, and `verify_readmes.py` reports 44/44 READMEs at 3.10.12.

**Thanks**: thanks to @masktao for reporting.