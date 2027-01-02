## PiliBabel v3.13.28

A focused visual and interaction polish release for the draggable frosted-glass unread notification badge: perfect circular geometry, accurate top-right corner placement, zero-lag 1:1 drag tracking, and a livelier QQ-style bubble pop animation.

### What's Changed

- **Perfect Circular Frosted-Glass Badge (`lib/common/widgets/draggable_pop_badge.dart`)**:
  - Replaced the elongated capsule shape with a true geometric circle (`BoxShape.circle`, equal width and height): `9px` dot, `16/18px` for 1-digit counts, `18/20px` for 2-digit counts, and `20/22px` for `99+`, with centered tabular digits scaled via `FittedBox`.
  - Refined the minimalist Material You crimson glass look with a radial specular highlight, subtle `0.5px` rim, and softer ambient shadow, still synced live to `AppDesignConfig.glassIntensity`.
- **Fixed Top-Right Positioning & Clipping (`draggable_pop_badge.dart`, `home/view.dart`, `main/view.dart`, `whisper/view.dart`)**:
  - Replaced the broken `Align(widthFactor: 1, heightFactor: 1)` overlay (which collapsed onto the icon center) with a custom `_BadgeAnchorLayoutDelegate` (`CustomSingleChildLayout`) anchored cleanly at the top-right corner with tighter `4px` touch padding.
  - Added `_msgBubbleSlot` and moved `DraggablePopBadge` outside `_circleBubbleShell` / `IconButton` in `home/view.dart` so circular glass shells never clip the badge and the notification bell stays completely unobstructed.
  - Refined top-right offsets for the bottom dynamics tab and Whisper category circles.
- **QQ-Style 1:1 Drag Tracking & Lively Burst Physics (`draggable_pop_badge.dart`)**:
  - Eliminated touch-slop lag by driving `_dragOffset` directly from `details.globalPosition - _anchorGlobalCenter` on pan start and update, with velocity-aware fling popping (`breakDistance = 68px`).
  - Switched snap-back recoil to a real `SpringSimulation` (`mass: 1.0, stiffness: 520.0, damping: 18.0`) and tightened the liquid Bezier tether.
  - Redesigned `_BubbleBurstPainter` (`260ms`, `easeOutQuart`) with a brief pop flash, a whisper-thin expanding ripple, 5 asymmetric frosted pearl-blush cloud puffs, and 3 micro-droplets biased along the drag/fling vector.
- **Compatibility**: Preserves `promptRevision = 11` and `flutter: 3.47.2`.

### Verification

- `dart analyze`: `No issues found!`
- `flutter test`: **758/758 passed** (including new perfect-circle and top-right quadrant regression tests in `test/common/widgets/draggable_pop_badge_test.dart`).
- `README*.md` sync: **45/45 languages verified**.
