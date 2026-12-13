### PiliBabel v3.10.26

**Update-check improvements — no more missed update prompts on long-running apps.**

- **Re-check on returning to the foreground**: When the app is resumed, it runs the update check again — throttled to once per 30 minutes and de-duplicated so the same version isn't prompted twice. This fixes the case where a long-running / tray-resident app never noticed a new release.
- **Delayed second check after launch**: A forced re-check ~10 s after entering the main screen covers the window where the network / proxy / DNS isn't ready yet at launch.
- **Failed checks are no longer silent**: If the delayed re-check still can't reach GitHub, a brief notice ("update check failed, please check your network") is shown instead of failing silently.
- **Verification**: `flutter analyze --no-pub` reports 0 errors, the full `flutter test` suite passes 267/267, `verify_readmes.py` passes 45/45 at 3.10.26, and the Traditional-Chinese tail check passes.
