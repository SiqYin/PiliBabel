### PiliBabel v3.10.13

**All 18 glossary tables refreshed to the newest game versions, and the three tables that shipped empty are now filled.**

- **Glossary refresh**: Genshin re-harvested from HoYoWiki (11,506 → 11,643), Honkai: Star Rail moved to 4.7 (6,301 → 6,407), Zenless Zone Zero switched to the 3.3 community translation database plus a fresh Fandom `Other Languages` pass (4,963 → 5,169), Wuthering Waves Japanese names up to 4.0, Arknights on the 2026-11-13 client data (5,619 → 5,718), plus smaller gains for Honkai Impact 3rd, Blue Archive and NIKKE.
- **Size**: embedded entries 19,482 → **19,876**; full tables 31,810 → 32,520 rows.
- **The three empty tables are filled**:
  - **Silver Palace — 21 entries**, complete in Simplified Chinese, Traditional Chinese, English, Japanese and Korean (official site locale bundle + Fandom).
  - **Honkai: Nexus Anima — 105 entries**, 104 of them complete in all five languages (Fandom `Other Languages` page by page).
  - **Petit Planet — 25 entries**, 14 with a Simplified Chinese name and all 25 with the English one. Japanese and Korean are deliberately left empty: neither the JP nor the KR official site has published entity names yet, so nothing was transliterated or machine-converted.
- The three game titles are now part of the glossary manifest in all five languages and appear on the glossary-tables page.
- **Two data defects fixed**: rebuilding the ZZZ table silently dropped 3,148 Fandom supplement rows (restored), and 32 NIJISANJI entries carried the agency name 彩虹社 / 니지산지 as the person's translation (64 wrong cells cleared).
- **Verification**: 19,876 embedded entries, 7,339 aliases, 2,827 name fragments; all six constant maps free of duplicate keys, `dart format` parses the 3.6 MB generated file, and a standalone Dart project loads it and asserts the counts at runtime.
