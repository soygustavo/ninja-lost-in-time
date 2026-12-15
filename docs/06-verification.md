# 06 — Verification

> Split from the handoff doc §6 into English per ticket 01, plus the artifact-verification
> decisions from the spec. Rule: **verify, don't trust** — every Play gate is checked on the built
> artifact, never assumed.

## Parity with the web (reference: `~/Games/vibes/chrono-ninja/index.html`)

- [ ] The three eras and their three enemies (shurikens / chasers / drones + bullets).
- [ ] Slip with reload + meter (`TIEMPO LENTO` / `RECARGANDO…` / `TIEMPO LISTO`).
- [ ] Fragmentos with streak.
- [ ] 3 lives + invulnerability.
- [ ] Record (persisted).
- [ ] Pause/exit.
- [ ] Spanish texts (copied 1:1).

## On device (ZY32CC37X9 — moto g30, Android 12, non-rooted, arm64)

- [ ] APK installs and launches; audio unlocks on the first touch.
- [ ] Floating joystick responds analog; multitouch (move + slip at the same time).
- [ ] Quick tap anywhere triggers slip; an accidental tap on UI does not.
- [ ] Back button and pause button → pause; pause → continuar/salir.
- [ ] ~10-minute session with no FPS drop (Godot overlay) and no errors in the package-filtered
      logcat.
- [ ] Screenshots per era (feudal/edo/3026) and of the game-over screen.
- [ ] HUD legible at phone size; slip meter under the thumb.

Device flow: `adb -s ZY32CC37X9 install -r`, launch via `monkey -p com.apps77g.chrononinja -c
android.intent.category.LAUNCHER 1`, package-filtered logcat through the `droidlog` skill (pass an
explicit `package:` query — droidlog's `-p` flag only defines `package:mine`), manual play.

## Artifact verification (debug APK and release AAB)

- [ ] `apksigner verify --print-certs <artifact>` — signature present (debug builds: Godot's
      auto-generated debug keystore, `CN=Godot, OU=Godot Engine, O=Stichting Godot, C=NL`).
- [ ] `aapt2 dump badging <artifact>` — **targetSdkVersion 36**, package
      `com.apps77g.chrononinja`, **64-bit native code** (`native-code: 'arm64-v8a'`), minSdk 24.
- [ ] 16 KB page alignment: `zipalign -c -P 16 -v 4 <artifact>` → `Verification successful`
      (for the AAB: also a bundletool config dump).
- [ ] `unzip -l <apk>` — no `.scratch` paths, no `export_presets.cfg`, no docs packed.

Tool paths on this machine: `~/Android/Sdk/build-tools/36.1.0/{aapt2,zipalign,apksigner}`,
`~/Android/Sdk/platform-tools/adb`.

## Determinism

The seeded run RNG (optional `--seed=N` command line) makes runs reproducible for debugging and
for comparing against the web version's behavior.

## Expected noise (not failures)

- Motorola **Gametime** (game mode) shows a first-launch onboarding dialog over the game on first
  launch — dismiss with "Tal vez más". Not our app.
- Preinstalled system-app logcat noise (`info.kfsoft.android.TrafficIndicator`,
  PhoneInterfaceManager "No UICC") is not the game's.
- First-frame jank (Davey / skipped frames) at launch is normal.
- Engine audio-init noise on every boot, before any project code runs:
  `E AudioSystem | invalid attributes {...} when converting to stream` and
  `W RegularContextFactory | creating OpenGL ES 3.0 context` (observed 2026-12-15 on
  ZY32CC37X9; reproducible on a fresh launch of a project with zero scripts; the scaffold
  contains no audio). Platform-level, not a game defect — re-check only if audio misbehaves.
- Android 16 back gesture (Godot #117653): the fix is present in 4.7, but the proof device
  (Android 12) cannot exercise the predictive-back path — re-check on an Android 16 device if one
  becomes available.