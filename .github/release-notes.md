### PiliBabel v3.13.7

Refines the home top bar collapse/expand into a choreographed **shrink → center-merge → scale-down** motion, **drastically overhauls frosted glass translucency** so underlying video colors shine visibly through, and adds on-demand **English (Shavian alphabet, `en-Shaw`)** with dynamically loaded `Noto Sans Shavian`.

#### What's New
- **Choreographed Home Top Bar Morph (Portrait)**:
  - **Collapse**: The search pill rapidly shrinks inward (`0.00 → 0.22`) into a circular magnifying-glass button (placeholder text fades first in `0.00 → 0.12`), then merges with the notification bell and avatar onto the horizontal center axis (`0.16 → 0.36`, keeping the bell strictly centered on screen; 2-button symmetric centering when logged out), and finally all three shrink and lift together along the mirrored parabolic arc (`0.34 → 1.00`), echoing the bottom 3-button bubble.
  - **Expand**: Exact mathematical reverse—the three centered circular buttons grow first, then the search circle expands into the full search pill while notification and avatar glide back to the right.
  - Pure `FloatingBubbleMotion.layoutTopBarButtons(...)` geometry helper with full RTL mirroring and unified circular glass button shells.
- **True Translucent Frosted Glass Overhaul**:
  - Significantly lowers frosted fill opacity in `GlassStyle.resolve` (`subtle` `0.22–0.30`, `standard` `0.28–0.36`, `elevated` `0.34–0.42`; `rich` intensity further clears tint to `×0.86` with stronger blur), raises base `sigma` (`12` / `16` / `22`, compact cap `14`), and introduces crisp luminous white glass borders with delicate specular top sheen.
  - Removes the opaque `0.80 / 0.86` override on `FloatingNavigationBar` (and lowers active pill alpha to `0.62 / 0.72`), lowers `CustomToast` blur alpha (`0.28–0.52`), clears `showStaticPositionMenu` elevation wash, and lightens `AppBarAni` player HUD tint (`0x14 → 0x46`) while keeping zero blur cost when hidden.
- **On-Demand English (Shavian) (`en-Shaw`) + `Noto Sans Shavian` Font**:
  - Adds `English (Shavian)` (`en-Shaw`) directly beneath `English` using the exact same zero-pre-bundle on-demand pack architecture as `mn-Mong` and `ug-Latn`.
  - Ships `packs/transliterators/v1/en_shaw_pack.zip` (`879,402 bytes`, SHA-256 verified) containing a minified forward-only `shavian_pack.json.gz` (CMUdict + LTS rules, zero reverse dictionary), `NotoSansShavian-Regular.ttf` (`12,484 bytes`, loaded dynamically via `FontLoader`), and full MIT / CMUdict / CC BY-SA 4.0 / OFL 1.1 license notices.
  - Pure Dart port of `shavian-transliteratar v0.2.0` passing all 9 §5 acceptance vectors plus placeholder/URL/email protection; automatically managed in the bottom Offline Transliterator Manager card (cannot be deleted while active).

#### Upgrade & Verification Notes
- **Translation cache preserved**: `promptRevision` remains `11`; existing caches carry over untouched.
- **Compatibility**: `flutter: 3.47.2` strictly pinned.
