# 06 — Verification

> Split from the handoff doc §6 into English per ticket 01, plus the artifact-verification
> decisions from the spec. Rule: **verify, don't trust** — every Play gate is checked on the built
> artifact, never assumed.

## Parity with the web (reference: `~/Games/vibes/chrono-ninja/index.html`)

- [x] The three eras and their three enemies (shurikens / chasers / drones + bullets).
- [x] Slip with reload + meter (`TIEMPO LENTO` / `RECARGANDO…` / `TIEMPO LISTO`).
- [x] Fragmentos with streak.
- [x] 3 lives + invulnerability.
- [x] Record (persisted).
- [x] Pause/exit.
- [x] Spanish texts (copied 1:1).

Verified on ZY32CC37X9 2026-12-16 (ticket 13): era captures in
`.scratch/native-android-port/screenshots/` (feudal shurikens, edo chasers, 3026 drone +
orange bullets); full slip cycle incl. `RECARGANDO…` reload; fragmento pickup with streak
scoring (score jump 429→555 = 55+70 for streak 2); hearts decrement + invulnerability blink
after a hit; `best=985.57…` in `user://chrono-ninja.cfg` reloaded by a fresh process after
force-stop; pause/exit flows; all Spanish strings read 1:1 against the web reference.

## On device (ZY32CC37X9 — moto g30, Android 12, non-rooted, arm64)

- [x] APK installs and launches; audio unlocks on the first touch.
- [x] Floating joystick responds analog; multitouch (move + slip at the same time).
- [x] Quick tap anywhere triggers slip; an accidental tap on UI does not.
- [x] Back button and pause button → pause; pause → continuar/salir.
- [x] ~10-minute session with no FPS drop (Godot overlay) and no errors in the package-filtered
      logcat.
- [x] Screenshots per era (feudal/edo/3026) and of the game-over screen.
- [x] HUD legible at phone size; slip meter under the thumb.

Verified on ZY32CC37X9 2026-12-16 (ticket 13), with two platform observations:

- **Audio is not gesture-gated on Android.** Unlike the web build (AudioContext resume on first
  touch), Godot registers its AudioFlinger client at process start — the title screen, before any
  touch, already shows the game pid in `dumpsys media.audio_flinger` with the mixer writing.
  Audio output was proven flowing during play instead: mixer `framesWritten` advanced +8.09 s of
  audio per ~9 s wall during a gameplay window, output never in standby. The first touch (the tap
  that starts the run) precedes every gameplay sound, so the checklist intent holds.
- **FPS metering:** `dumpsys gfxinfo` is blind to Godot (SurfaceView GL thread — every sample
  repeats the same totals), and `dumpsys SurfaceFlinger --latency` is dead on this build. FPS was
  measured with device `screenrecord` + host `ffprobe` frame counting instead (see resolution).
- The floating joystick anchors where the thumb lands and only after >24 px of travel
  (`ANCHOR_PX`); a shorter drag never becomes a stick. Magnitude = `dist/STICK_RADIUS` clamped
  to 0..1 — measured on-device: 25 % deflect moved +55 px screen, 50 % moved +95/−100 px over
  1.2 s holds (theory 48/97 px at 8.5 u/s).
- Kernel-level multitouch injection (`sendevent /dev/input/event2`) is SELinux-denied on this
  retail device; two-finger concurrency was proven through `input motionevent` pointer injection
  instead (stick held at one point while a second finger's tap fired slip — see
  `screenshots/multitouch-*.png`).

Device flow: `adb -s ZY32CC37X9 install -r`, launch via `monkey -p com.apps77g.chrononinja -c
android.intent.category.LAUNCHER 1`, package-filtered logcat through the `droidlog` skill (pass an
explicit `package:` query — droidlog's `-p` flag only defines `package:mine`), manual play.

## Artifact verification (debug APK and release AAB)

- [x] `apksigner verify --print-certs <artifact>` — signature present (debug builds: Godot's
      auto-generated debug keystore, `CN=Godot, OU=Godot Engine, O=Stichting Godot, C=NL`).
- [x] `aapt2 dump badging <artifact>` — **targetSdkVersion 36**, package
      `com.apps77g.chrononinja`, **64-bit native code** (`native-code: 'arm64-v8a'`), minSdk 24.
- [x] 16 KB page alignment: `zipalign -c -P 16 -v 4 <artifact>` → `Verification successful`
      (for the AAB: also a bundletool config dump).
- [x] `unzip -l <apk>` — no `.scratch` paths, no `export_presets.cfg`, no docs packed.

All four ran against the debug APK rebuilt from HEAD on 2026-12-16 (ticket 13) and passed; the
release AAB gets the same pass (plus the bundletool config dump) in ticket 14.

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