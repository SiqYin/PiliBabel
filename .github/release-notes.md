### PiliBabel v3.13.10

Makes the logged-in home avatar **match the exact circular area of the notification button with no outer white glass border**, and **speeds up home top bar collapse and expand** so both finish earlier than the bottom 3-button bubble.

#### What's New
- **Full-Size Borderless Logged-In Avatar (`home/view.dart`)**:
  - Adds an optional `size` parameter to `userAvatar(...)` so logged-in avatars fill the full `size × size` slot (`42×42` portrait, `38×38` tablet/desktop, `36×36` phone landscape).
  - Adds `_avatarBubbleSlot(size: ...)` in `_HomePageState`: when logged in, renders the circular avatar directly inside `PressableScale` **without** the outer `_circleBubbleShell` glass ring, matching the adjacent notification button area identically (logged-out login icon keeps its circular glass shell).
  - Applied consistently across both portrait (`customAppBar`) and wide-screen / phone landscape (`_wideUnifiedTopRow`).
- **Faster Home Top Bar Collapse & Expand (`floating_bubble_motion.dart`)**:
  - Tunes top bar durations to **`280ms` collapse / `300ms` expand** (reduced **`150ms` / `165ms`**), finishing noticeably earlier than the bottom floating bubble (`360ms` / `390ms`; reduced `190ms` / `210ms`) while keeping the smooth unified `Curves.easeInOutSine` diagonal up-left motion.
- **Tests**:
  - Adds duration-ordering assertions in `topbar_morph_and_glass_test.dart` verifying top bar collapse and expand are strictly faster than the bottom bubble across both full and reduced motion modes.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
