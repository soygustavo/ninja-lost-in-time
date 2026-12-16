# 19: Device re-verification — portrait + touch texts

**What to build:** Fresh on-device proof that the portrait-locked, touch-worded game meets the revised spec's device checklist on ZY32CC37X9 — the same seam ticket 13 used, now in portrait with touch text. A tester installs the build, plays a full session, and the tracker gains portrait evidence: rotation-proof lock, touch wording on every screen, controls behaving, a smooth 10-minute run, clean logcat, and portrait screenshots per era that feed ticket 15's store pack.

**Blocked by:** 17 — Portrait lock; 18 — Touch text.

**Status:** ready-for-agent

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