### PiliBabel v3.10.33

**List editors gained a filter.**

- **What's new**: The list editors used by settings lists such as blocked users and banned keywords now support filtering: tap the search button in the title bar and the entries are filtered locally by keyword or UID as you type, with a "no matching results" empty state. The scroll position resets while typing so matches stay in view.
- **Interaction polish**: A failed save validation (or an uncommitted add) automatically exits the filter state so the error marks are visible; the empty-list case hides the filter button; tooltips are unified to "filter" wording.
- **Source**: Ported from PiliNara commits `4ff3ebf19` + `7d5563896` (2026-12-19), adapted to PiliBabel's localized strings.
- **Verification**: `flutter analyze` reports 0 errors, the full `flutter test` suite passes 290/290, `verify_readmes.py` passes 45/45 at 3.10.33, and the Traditional-Chinese tail check passes.
