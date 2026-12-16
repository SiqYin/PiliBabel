### PiliBabel v3.10.27

**Upstream sync — two-finger double-tap to toggle danmaku, and HTTP/2 now also speaks http/1.1.**

- **Two-finger double-tap to toggle danmaku (PiliNara `8bbec15b2`)**: Adds a `TwoFingerDoubleTapGestureRecognizer`; double-tapping the player with two fingers toggles danmaku with an "on/off" toast, and it stays inert when controls are locked or the feature is disabled. A new "two-finger double-tap danmaku" setting (`enableTwoFingerDoubleTapDm`, default on) is added, backed by 12 gesture-recognizer unit tests.
- **HTTP/2 also advertises http/1.1 (PiliPlus `0a095bd27`)**: `ConnectionManager.supportedProtocols` now includes both `h2` and `http/1.1`, fixing TLS handshakes rejected with `no_application_protocol` by servers that only offer http/1.1.
- **Note**: The other PiliPlus commits from 12-13~16 were triaged as not applicable, already covered by PiliBabel's own implementations, or deferred as larger separate-batch work.
- **Verification**: `flutter analyze --no-pub` reports 0 errors, the full `flutter test` suite passes 279/279, `verify_readmes.py` passes 45/45 at 3.10.27, and the Traditional-Chinese tail check passes.
