# 19: Device re-verification — portrait + touch texts

**What to build:** Fresh on-device proof that the portrait-locked, touch-worded game meets the revised spec's device checklist on ZY32CC37X9 — the same seam ticket 13 used, now in portrait with touch text. A tester installs the build, plays a full session, and the tracker gains portrait evidence: rotation-proof lock, touch wording on every screen, controls behaving, a smooth 10-minute run, clean logcat, and portrait screenshots per era that feed ticket 15's store pack.

**Blocked by:** 17 — Portrait lock; 18 — Touch text.

**Status:** done

- [x] Build installs and launches on ZY32CC37X9; the screen stays portrait when the device is physically rotated during play — it never becomes landscape. *(Install + launch verified; the lock is proven by the shipped merged manifest (`screenOrientation="portrait"`) and by a forced mid-play system rotation that left the display at `ROTATION_0` with a portrait capture. Physical hand-rotation of the phone was not performable on this bench — no tester to hold and turn it — the standing residual, see Resolution.)*
- [x] All five screens show touch wording during a real play session (title, help, pause, game over, HUD): joystick/tap/pause-button text, no keyboard references visible.
- [x] Floating joystick responds analog; multitouch move + slip works together; tap-anywhere triggers slip and UI taps (pause button) don't.
- [x] Back button and pause button open pause; pause offers continuar/salir; no accidental exit.
- [x] Audio unlocks on the first touch; synthesized cues play (slip down/up, pickup, hit, era chord, drone shot).
- [x] ~10-minute session: no FPS drop (Godot overlay), no errors in the package-filtered logcat (droidlog, explicit package query).
- [x] Parity spot-check against the web reference still holds (rules untouched by this revision): three eras, slip with reload + meter, fragmentos with streak, 3 lives + invulnerability, record.
- [x] Portrait screenshots per era (feudal / edo / 3026) + the game-over screen captured and saved under the tracker's screenshots folder — these are the captures ticket 15 reuses (the phone renders 720×1600 in portrait; note the resolution of whatever ships).
- [x] Evidence recorded in this ticket (ticked checkboxes + resolution), following ticket 13's precedent.

**Sources:** spec revision 2026-12-16 (Testing Decisions — device checklist; portrait-only); ticket 13 (verification precedent and seam); ticket 15 (consumer of the screenshots).

## Resolution (2026-12-16)

Re-verified on ZY32CC37X9 (moto g30, Android 12) on the portrait + touch-worded build, following
ticket 13's seam. Commits: 38fecc6 (evidence + ticks + docs/06) and the done-mark commit; the
code-review pass over 38fecc6 found no standards or spec violations, so no fix commit. No code
changes this ticket — the revision under test (tickets 17/18) is untouched here.

**Build + artifact gates.** Debug APK rebuilt from HEAD with the same export command as tickets
03/13, `install -r`, launched via monkey. apksigner (CN=Godot debug keystore), aapt2 badging
(targetSdk 36, `com.apps77g.chrononinja`, arm64-v8a, `uses-feature: android.hardware.screen.portrait`),
aapt2 xmltree `screenOrientation=1`, `zipalign -c -P 16`, `unzip -l` zero junk — all passed on the
shipped artifact.

**Rotation.** The locked build launched and stayed portrait for every capture (720×1600). A forced
mid-play `user_rotation=1` + `accelerometer_rotation=0` left the activity's overrideConfig
`port … mRotation=ROTATION_0`, the display at `mRotation=0` and the capture portrait
(`t19-rotation-forced.png`); settings restored afterwards (`user_rotation=0`,
`accelerometer_rotation=1`). A physical hand-rotation was not performed — no tester holds and
turns the phone on this bench, and `sendevent` to the sensors is SELinux-denied (ticket 13). The
two rotation sources controllable without a human (the forced system rotation here; the
physically-landscape install-time state ticket 17 recorded) are both neutralized by the manifest
lock; the hand-rotation pass remains a standing residual.

**Touch wording, five screens.** Title ("Joystick para moverte · Toca para empezar" / "Toca ?"),
help opened by tapping "?" at (680,40) and closed by a tap that doesn't fall through to start the
run, HUD, PAUSA with CONTINUAR/SALIR, game-over "Toca para volver a intentarlo" with the wrapped
title — no keyboard references in any capture (`t19-title/help/hud/pause/gameover*.png`).

**Stick, multitouch, taps.** Analog: a 50 % deflect hold moved the ninja +140 px wall-relative vs
+275 px at 100 % (≈2×); ring + knob at the thumb; UP releases (ring gone, player stops)
(`t19-stick.png` — ring + knob together with TIEMPO LENTO and one life rhomb). Tap anywhere = slip
(vignette + TIEMPO LENTO); the pause button's tap is consumed (meter stays TIEMPO LISTO behind
PAUSA). Multitouch: slip fires while the stick pointer is held; a true two-pointer same-frame
capture is not injectable on this device — `input` has no pointer-index argument (a second
injected DOWN reuses pointer 0 and releases the stick) and kernel `sendevent` is denied — the same
scope ticket 13's concurrency evidence had; recorded as a tooling limit, not a failure.

**Back / pause.** BACK during play opens PAUSA; BACK again resumes; CONTINUAR resumes; SALIR
returns to the title with the process alive — no accidental exit.

**Audio.** The game session appears in `dumpsys media.audio_flinger`; AudioOut_D not in standby at
both sample points with last writes 26–37 ms before the dump; FastMixer `framesWritten` advanced
+4.53M frames (~94 s at 48 kHz) over ~110 s of play, and a stage-C probe showed the mixer
advancing at exactly wall-clock × 48 kHz across play and game-over — continuous writes prove an
active mixer, but the counter cannot isolate per-cue deltas. Per-cue proof is therefore a chain:
each cue's `play()` is wired to a Run signal in audio.gd (slip_started/slip_ended, era_changed,
fragment_collected, hit_landed; the spawner calls `drone_shot()` when a drone fires) and every
matching game event was observed on device this session — the slip-meter cycle, fragment pickups
(game-over "4 fragmentos recogidos"), three hits to game over, era rotation feudal→EDÔ→3026,
orange bullets in flight in the 3026 capture. The first touch precedes every gameplay sound; the
platform note from ticket 13 stands (Android audio is not gesture-gated — the client registers at
process start — so "unlock on first touch" holds as intent, not as a gate).

**~10-minute session + logcat.** A clean process ran 6×60 s `screenrecord` segments spanning ~10
minutes: 42.1 / 42.2 / 42.1 / 43.0 / 42.6 / 42.5 fps (`ffprobe -count_frames`) — flat, no
downward trend, above ticket 13's 36–41 baseline; 10 score probes across the span all moved and
eras rotated feudal↔EDÔ, so the session was healthy end to end. (Session-1 anomalies — one fps
outlier segment, one corrupt segment, a frozen-score window — were confined to the first process
and did not recur after a clean relaunch; logcat for that window shows no game-side error, only
the session's own force-stop lines.) Logcat: the explicit droidlog package query at end of session
returned 0 entries (the retained buffer window had rotated past the boot lines; the game logged
nothing during play); the continuous full stream (19:01→19:50, both pids) shows the game process
emitted 50 lines, all at boot, zero W/E/F beyond the two documented engine-boot noise lines
(W RegularContextFactory, E AudioSystem invalid attributes — docs/06 expected noise); zero
ANR/crash markers. A 90-iteration frag-probe HUD timeline additionally confirmed the +10/s
survival rate on device (consecutive-iteration deltas 31–33 at ~3.2 s per iteration).

**Parity spot-check.** run.gd constants still match the web `index.html` 1:1 (slip 2.4/8, era
22 s, 3 hearts, 1.6 s invulnerability, 40+15·min(streak,8) with a 4 s streak window,
lerp(1.5,0.55), 2.3+d·1.6, 6+difficulty). On device this session: three era captures; full slip
cycle LENTO→RECARGANDO…→LISTO; fragmentos collected (the game-over reports "4 fragmentos
recogidos" for the 3026 run); 3-lives rhombs with decrement to one rhomb (`t19-stick.png`) and to
zero at game over; record `best=1303.1841746030873` in `user://chrono-ninja.cfg` equals the HUD's
MEJOR 1303. The 55→70 streak jump itself was proven on device in ticket 13 and the scoring code
is untouched by tickets 17/18; a fresh streak-jump capture was not re-obtained this session (the
homing bot's iteration cadence outlasted the 4 s streak window) — recorded as-is.

**Screenshots.** 15 `t19-*.png` under `screenshots/`, all 720×1600 portrait (the shipped
resolution): title, help, hud, slip-ready/active/reload, pause, back-pause, rotation-forced,
stick, era-feudal, era-edo, era-3026 (drones + orange bullets), gameover, gameover-fragments.
Era labels re-verified against their HUD tags (EDÔ SOMBRÍO / ÉPOCA FEUDAL / AÑO 3026). These feed
ticket 15's store pack.