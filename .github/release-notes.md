### PiliBabel v3.10.31

**Subtitle translation and danmaku translation now use the game glossary.**

- **Official terminology in subtitles and danmaku**: When a subtitle line or a danmaku exactly matches an entry in the game glossary, its official translation is used directly without calling the model. For sentences that contain glossary terms, those terms are injected into the translation prompt as required terminology, so character names, items and game-specific terms stay consistent with the glossary.
- **Width-aware terminology**: Subtitle lines use the normal width selection and danmaku use the compact short-form selection (the same rule as community-context text). The built-in model's batched subtitle path now also receives the glossary hints, and the glossary index is built on demand when a subtitle or danmaku translation starts before warm-up finishes.
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 287/287, `verify_readmes.py` passes 45/45 at 3.10.31, and the Traditional-Chinese tail check passes.
