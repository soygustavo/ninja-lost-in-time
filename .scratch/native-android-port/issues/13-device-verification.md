# 13: Device verification on ZY32CC37X9

**What to build:** The packaged game is proven on the real phone: the full parity checklist against the living web version and the full device checklist pass — controls, audio, a 10-minute stable session, clean logcat — and screenshots per era plus the game-over screen are captured for the store pack (ticket 15) to reuse.

**Blocked by:** 12 — Polish pass.

**Status:** done

- [x] Parity checklist vs the web reference: three eras and their enemies, slip with reload + meter, fragmentos with streak, 3 lives + invulnerability, record, pause/exit, Spanish texts.
- [x] Device checklist: APK installs and launches; audio unlocks on first touch; floating joystick responds analog; multitouch move + slip together; tap-anywhere triggers slip and UI taps don't; back button and pause open pause with continuar/salir.
- [x] A ~10-minute session: no FPS drop (Godot overlay) and no errors in the package-filtered logcat.
- [x] HUD legible at phone size; slip meter under the thumb.
- [x] Screenshots captured: per era (feudal / edo / 3026) and the game-over screen.
- [x] Known expectations respected, not treated as failures: Motorola Gametime first-launch onboarding (dismiss with "Tal vez más"), preinstalled system-app logcat noise, first-frame jank at launch.
- [x] Any failure is fixed and re-verified before this ticket closes — ticket 14 builds its release AAB from this verified code.

**Sources:** spec (Testing Decisions); handoff §6.

## Resolution (2026-12-16)

The packaged game was proven on ZY32CC37X9 (moto g(30), Android 12, landscape 1600×720) against
both checklists; `docs/06-verification.md` carries the ticks and the platform observations, and
the store-pack captures live in `.scratch/native-android-port/screenshots/` for ticket 15.
Verification-only ticket: no game code changed, and per the spec rule parity was exercised at the
device seam only (no code-level test seams added).

**Artifact first (verify, don't trust).** The debug APK was rebuilt from HEAD and checked before
install: `apksigner verify` (Godot debug keystore), `aapt2 dump badging` (targetSdk 36,
`com.apps77g.chrononinja`, arm64-v8a), `zipalign -c -P 16` (16 KB page alignment), `unzip -l`
(no junk). Installed with `adb install -r` and launched via `monkey`.

**Parity checklist — all seven proven on the device.**

- Three eras and their enemies: feudal shurikens, edo chasers (specters), 3026 drones + orange
  bullets — captures `era-feudal.png`, `era-edo.png` (EDÔ banner), `era-3026.png` (drone ring +
  bullets in flight), `era-3026-banner.png` ("LA LÍNEA TEMPORAL CAMBIA · AÑO 3026").
- Slip with reload + meter: full cycle observed — `TIEMPO LENTO` + vignette + ring →
  `RECARGANDO…` → `TIEMPO LISTO` (`slip-slow.png`, `slip-reload.png`); meter sits bottom-center,
  under the thumb.
- Fragmentos with streak: pickup scoring measured on device — score 429→555 for a streak-2
  chain (55+70), game-over line "6 fragmentos recogidos".
- 3 lives + invulnerability: hearts decrement on a hit (red burst) and the run continues behind
  the invulnerability blink instead of ending.
- Record: `run-as … cat files/chrono-ninja.cfg` → `best=985.5766599999564`; a fresh process after
  `am force-stop` loads and shows MEJOR 985 on the title and HUD.
- Pause/exit and Spanish texts: every string read 1:1 against the web reference (title, run
  banner, era banners, pause panel, game-over panel).

**Device checklist — all items proven, with two platform observations.**

- Installs/launches repeatedly across the session; audio: on Android there is no gesture gate —
  Godot registers its AudioFlinger client at process start (title screen, before any touch), so
  "unlocks on first touch" was proven as output-flow instead: mixer `framesWritten` advanced
  +8.09 s of audio per ~9 s wall during play, output never in standby. Observation recorded in
  the docs.
- Floating joystick analog: the stick anchors where the thumb lands (`multitouch-stick.png`
  shows ring + knob at the touch point), only after >24 px of travel (`ANCHOR_PX`), magnitude
  `dist/STICK_RADIUS` clamped 0..1. Measured: 25 % deflect moved +55 px screen over a 1.2 s hold,
  50 % moved +95/−100 px (theory 48/97 px at 8.5 u/s) — `analog-half-deflect.png`.
- Multitouch move + slip together: stick held at one point while a second finger's tap fired
  slip (`multitouch-slip.png`: `TIEMPO LENTO` while the stick finger is still down). Kernel-level
  `sendevent` injection is SELinux-denied on this retail device, so two-pointer concurrency went
  through `input motionevent` pointer injection.
- Tap-anywhere slip vs UI taps: a gameplay-area tap triggers slip; taps on the pause button and
  on CONTINUAR open/resume pause with the meter still `TIEMPO LISTO` (not consumed).
- Back button and the on-screen pause button both open PAUSA with CONTINUAR/SALIR; CONTINUAR
  resumes, SALIR returns to the title.
- HUD legible at phone size: lives rhombs, score, era tag, MEJOR and the pause button all read
  clearly in the 1600×720 captures, and the slip meter sits bottom-center — under the thumb.

**~10-minute session, FPS and logcat.** Two ~10-minute bot sessions ran (orbit + slip bot,
20-lap attempts with slip on cooldown and retry between attempts): the first produced 119
screenshots and a process that stayed alive 25 minutes; the second was the dedicated measurement
run — bot plus three 60 s device `screenrecord` segments at +15 s / +240 s / +465 s, plus a
pid-filtered `logcat` for the whole span. `dumpsys gfxinfo` is blind to Godot (SurfaceView GL
thread — every sample repeats identical totals) and `dumpsys SurfaceFlinger --latency` is dead on
this build, so FPS was measured as recorded-frames ÷ duration via `ffprobe -count_frames`:
2161/59.67 s = **36.2 fps**, 2431/59.65 s = **40.8 fps**, 2365/59.68 s = **39.6 fps** — no
downward trend across the session (the lowest segment carries a death/game-over prefix; frame
grabs confirm live play in every segment). Package-filtered logcat for the whole session: only
the two documented boot-noise entries (`RegularContextFactory` OpenGL ES context, `AudioSystem`
invalid attributes), zero other errors, zero fatal/ANR, crash buffer empty.

**Known expectations respected, not treated as failures.** Motorola Gametime onboarding was
already dismissed and never reappeared; the `D:…k/s U:…k/s` overlay and its logcat lines are the
preinstalled TrafficIndicator; engine boot audio noise and first-frame jank matched the documented
expectations. The keyboard-only help overlay is the approved design (texts 1:1 with the web);
recorded as an observation, not a failure.

**Store-pack screenshots (ticket 15).** Twelve files under
`.scratch/native-android-port/screenshots/`: `launch-first`, `era-feudal`, `era-edo`,
`era-3026`, `era-3026-banner`, `game-over`, `pause-back`, `slip-slow`, `slip-reload`,
`multitouch-stick`, `multitouch-slip`, `analog-half-deflect`.

**Failures found: none.** Every anomaly met during verification (run restarts between probes,
sub-threshold drags not anchoring, era-tag misreads) traced to device/input mechanics or to my own
injection timing — each was explained and re-proven rather than patched, so this ticket ships no
code change. Ticket 14 can build its release AAB from this verified code.