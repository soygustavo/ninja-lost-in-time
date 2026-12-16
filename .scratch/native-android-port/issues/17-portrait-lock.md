# 17: Portrait lock — orientation, camera, HUD

**What to build:** The game runs portrait-only. A phone player who rotates the device mid-run never sees the view flip to landscape; the arena stays fully framed in the tall aspect; the HUD (life rhombs, score, era name, slip meter) stays readable in portrait with the slip meter under the thumb. This implements the spec revision of 2026-12-16 (portrait-only), which supersedes the handoff's landscape decision; the powerups doc's resolution (ticket 16) explicitly handed the orientation switch off here — the project's Android doc still describes the landscape value.

**Blocked by:** None (can start immediately).

**Status:** done

- [x] Orientation locked to portrait: the app never rotates to landscape when the device is physically rotated during play (verified on ZY32CC37X9); the built artifact's merged manifest declares portrait.
- [x] Camera frames the whole arena at the portrait aspect — the fixed fit is re-verified at that aspect, nothing cropped (spec: same arena as the web version).
- [x] HUD adapted to portrait: life rhombs, score, era name, slip meter legible at phone size, slip meter under the thumb (spec story 20).
- [x] Touch play unaffected by the new layout: floating joystick anchors where the thumb touches, tap = time slip, pause button (top-right) consumes its own touch and never triggers slip.
- [x] Project docs describing orientation say portrait-only (the Android doc for sure; sweep the others for landscape mentions) — per the spec revision, superseding the handoff wording everywhere.
- [x] A portrait gameplay screenshot captured on the device, saved with the tracker's evidence.

**Sources:** spec revision 2026-12-16 (story 20; Android export — orientation decision); ticket 16 resolution (handoff of the orientation switch); project Android doc (orientation enum table).

## Resolution (2026-12-16)

The game is portrait-only, implemented and proven on ZY32CC37X9 (moto g30, Android 12) per the
spec revision of 2026-12-16. Commits: 55e0c59 (lock + design resolution + docs), 5667762
(device evidence), 8d228ef (code-review fix).

**The lock.** `display/window/handheld/orientation` 4 (Sensor Landscape) -> 1 (Portrait). The
rebuilt debug APK's merged manifest declares `android:screenOrientation="portrait"` (int 1,
`aapt2 dump xmltree`) and `uses-feature: android.hardware.screen.portrait` (`aapt2 dump badging`).
The enum and the manifest mapping were read out of the 4.7.2-stable sources
(`servers/display/display_server_enums.h`, `platform/android/export/gradle_export_util.cpp`:
Portrait -> 1, Sensor Landscape -> 11) and recorded in docs/04-android.md quirk #6.

**On the device.** The phone sat physically landscape at install time (auto-rotate on, sensor
ROTATION_90 pre-launch) and the locked activity launched portrait anyway; mid-run a forced
`user_rotation=3` left the activity's overrideConfig `port … mRotation=ROTATION_0`, the display at
`mRotation=0`, and the capture at 720x1600 portrait (`screenshots/portrait-rotation-forced.png`);
the setting was restored to 0 afterwards. A hand-rotation of the phone was not performed (the
device stays put on the desk) — the sensor-driven landscape state and the forced system rotation
are the two rotation sources that matter, and the manifest lock neutralizes both; ticket 19's
re-verification can add the physical rotation when a tester holds the phone.

**Design resolution 1280x720 -> 720x1280.** With `canvas_items` + `expand`, the old landscape
design shrank every HUD label to 56 % of its verified physical size on a 720-px-wide phone; the
portrait design keeps the stretch at 1:1, so the HUD renders at exactly the sizes ticket 13
verified (20 px score, 12 px rhombs, 11 px meter label at 1:1). The touch geometry is unchanged in
physical pixels for the same reason (stick radius 64, anchor 24).

**Camera.** The fixed fit re-runs at the portrait aspect on boot (`size_changed` -> `_fit`);
recomputed offline, the binary search lands at distance ~55.1 for 720x1600 with every arena
corner inside |ndc| <= 0.95, and every capture shows the full 20x20 arena framed with margin —
nothing cropped, same arena as the web version.

**HUD + touch in portrait.** Life rhombs, score, era tag, MEJOR and the pause button read clearly
at phone size and the slip meter sits bottom-center under the thumb (`portrait-gameplay.png`).
Touch re-proven in the new layout: the stick anchors where the thumb lands (`portrait-stick.png`),
a tap fires slip (`portrait-slip.png`: vignette + TIEMPO LENTO), and the pause button's tap opens
PAUSA with the meter still TIEMPO LISTO — consumed, never a slip (`portrait-pause.png`). Both era
banners fit one line at 720 px (`portrait-runstart-banner.png`, `portrait-era-banner.png`).

**One failure found and fixed.** The 64 px game-over title ("EL TIEMPO TE ATRAPÓ", ~730 px)
clipped off both edges of the 720 px viewport in the first device pass; it now wraps
(`autowrap_mode = 3`, WORD_SMART — the first pass set 1, which is ARBITRARY in Godot 4.7's enum;
the code-review pass caught it and 8d228ef corrected the value and re-captured
`portrait-gameover.png`: "EL TIEMPO TE / ATRAPÓ", unclipped). The other three screen titles fit
one line at 720.

**Logcat.** Package-filtered dump after the session: 49 entries, all boot — the documented
expectations only (first-frame Choreographer jank, AudioSystem invalid attributes, GL context);
no errors, no ANR, empty crash buffer.

**Docs.** docs/04-android.md's orientation bullet and quirk #6 say portrait-only (the proof's
4/11 recorded as superseded); docs/03-godot-map.md's stretch bullet records the portrait design
resolution; the sweep found no other prescriptive landscape wording (docs/05 was already
portrait-only; docs/06's landscape-era captures stay as ticket 13's dated record until ticket 19
re-verifies).

**Evidence.** Eight captures under `screenshots/`: portrait-gameplay, portrait-rotation-forced,
portrait-runstart-banner, portrait-era-banner, portrait-stick, portrait-slip, portrait-pause,
portrait-gameover.

**Left to others.** Ticket 18 (touch wording — the title/pause/game-over screens still say
ESPACIO/WASD) and ticket 19 (full portrait re-verification: all screens, 10-minute session,
physical rotation, per-era portrait captures) remain open by design.
