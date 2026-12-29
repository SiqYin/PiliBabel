### PiliBabel v3.13.2

Adds spectrum-based Auto Color Rotation and unifies the wide-screen PiliBabel floating bubble UI & motion across Android tablets, Windows, and Linux.

#### What's New
- **Auto Color Rotation (`ThemeColorRotationService` & `ColorSelectPage`)**:
  - Enabled by default (preserves legacy users who explicitly enabled Dynamic Color) and mutually exclusive with Dynamic Color.
  - Advances one step smoothly on both **cold launch** (before `runApp`, avoiding frame-0 color flash) and **warm resume** (`paused` / desktop `hidden` → `resumed` via a permanent global `WidgetsBindingObserver`, ignoring transient `inactive → resumed` overlays and PiP).
  - Expanding sub-controls under Auto Color Rotation:
    - **Never Repeat** toggle (default OFF): when OFF, returns cleanly to the exact starting hue after one loop; when ON, returns to a nearby hue using a golden-ratio conjugate step with subtle chroma/tone modulation so colors loop around the spectrum continuously without repeating.
    - **Cycle Steps** integer input (`1–100`, default `50`).
  - Exact 15-swatch interaction: tapping a swatch turns rotation OFF and selects it (turning rotation back ON resumes from that swatch); if rotation is ON and the active color has already rotated away from the selected swatch, tapping that selected swatch again resets back to it as the new origin while keeping rotation ON.
- **Unified Wide-Screen Bubble UI (Plan B — Android Tablet, Windows & Linux)**:
  - Removes the legacy left sidebar by default in `PiliBabel` expressive mode (still available via `PiliPlus` style or explicit `useSideBar`), expanding home video feeds naturally to **6 columns**.
  - Consolidates the wide-screen header into a single row: 3 independent `38px` circular bubble buttons on the left (avatar, messages with unread badge, search), centered `BubbleTabBar`, and a right-side circular close button in frameless desktop mode (`DragToMoveArea` preserved cleanly).
  - Dynamically sizes `FloatingNavigationBar` slot width to fit longer translated labels (e.g., `トップページ`) on one line with icon above text.
  - Also refines fallback tablet sidebar to a narrow icon-above-label `NavigationRail` so long translated labels never clip.
- **Desktop Mouse-Wheel Parabolic Hide / Expand**:
  - On Windows and Linux, scrolling **down or up** with the mouse wheel immediately collapses the bottom floating bubble along its parabolic curve; stopping for `350ms` expands it back along the mirrored parabolic curve.

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Docs**: All 45 language READMEs updated with `3.13.2`.
