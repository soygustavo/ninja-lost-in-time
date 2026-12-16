# 17: Portrait lock — orientation, camera, HUD

**What to build:** The game runs portrait-only. A phone player who rotates the device mid-run never sees the view flip to landscape; the arena stays fully framed in the tall aspect; the HUD (life rhombs, score, era name, slip meter) stays readable in portrait with the slip meter under the thumb. This implements the spec revision of 2026-12-16 (portrait-only), which supersedes the handoff's landscape decision; the powerups doc's resolution (ticket 16) explicitly handed the orientation switch off here — the project's Android doc still describes the landscape value.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [x] Orientation locked to portrait: the app never rotates to landscape when the device is physically rotated during play (verified on ZY32CC37X9); the built artifact's merged manifest declares portrait.
- [x] Camera frames the whole arena at the portrait aspect — the fixed fit is re-verified at that aspect, nothing cropped (spec: same arena as the web version).
- [x] HUD adapted to portrait: life rhombs, score, era name, slip meter legible at phone size, slip meter under the thumb (spec story 20).
- [x] Touch play unaffected by the new layout: floating joystick anchors where the thumb touches, tap = time slip, pause button (top-right) consumes its own touch and never triggers slip.
- [x] Project docs describing orientation say portrait-only (the Android doc for sure; sweep the others for landscape mentions) — per the spec revision, superseding the handoff wording everywhere.
- [x] A portrait gameplay screenshot captured on the device, saved with the tracker's evidence.

**Sources:** spec revision 2026-12-16 (story 20; Android export — orientation decision); ticket 16 resolution (handoff of the orientation switch); project Android doc (orientation enum table).