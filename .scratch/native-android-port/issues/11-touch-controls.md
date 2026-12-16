# 11: Touch controls

**What to build:** The game is fully playable on the phone: a floating joystick that anchors where the thumb lands and gives analog movement, a quick tap anywhere that triggers time slip without fighting the movement finger, and pause reachable via the Android back button or an on-screen button — never an accidental exit. This is the first phone-playable build.

**Blocked by:** 10 — Synthesized audio + first-touch unlock.

**Status:** done

- [x] Floating joystick: a touch that moves more than ~24 px anchors the stick at that point; analog 0..1 vector (magnitude counts — no accidental full-speed running); releasing returns it to 0.
- [x] Tap = time slip: a touch under ~200 ms without movement, anywhere in the play area; distinguished from the joystick by movement and time thresholds.
- [x] Multitouch: moving with one finger while tapping with another (independent touch IDs).
- [x] UI buttons (pause, top-right) consume their own touch and never trigger slip.
- [x] Android back button and the pause button both open pause, never direct exit; the pause screen offers continuar/salir.
- [x] System gestures disabled in the play area; viewport scaling for high DPI.
- [x] Verified on ZY32CC37X9: debug build installed, a full run played by touch only, back button opens pause. (The Android 16 predictive-back path can't be exercised on this device — re-check if an Android 16 device becomes available, per the spec.)

**Sources:** spec (Touch input); handoff §2, F5.

## Resolution (2026-12-16)

The phone's input layer is the new `Touch` autoload (`scripts/touch.gd`): a
per-touch-index state machine over `InputEventScreenTouch/Drag` in
`_unhandled_input` — a touch that moves more than 24 px anchors the floating
stick at the thumb's landing point and drives an analog 0..1 vector
(dist/STICK_RADIUS clamped, so the anchor threshold itself is only ~37 %
speed — no accidental full-speed running); a release under 200 ms that never
crossed the threshold calls `Run.start_slip()`; every touch keeps its own
index, so one finger steers while another taps. `player.gd` reads
`Touch.move_vector()` ahead of the keyboard; the stick's visual
(`scripts/joystick.gd`) re-reads the autoload every frame and joins between
SlipOverlay and the screens. The HUD's pause button (top-right, 48 px, STOP)
consumes its own touch; the Android back button arrives as
`NOTIFICATION_WM_GO_BACK_REQUEST` (`quit_on_go_back` off) and opens pause;
`window/stretch` canvas_items + expand scales the thresholds and the UI for
high-DPI phones; Android-only fullscreen makes the play area immersive.
Verified with a throwaway 53-assertion checker driving the real scene
headlessly plus a touch-only session on ZY32CC37X9 (both checkers deleted —
tickets 03–10 precedent).

- **Engine fact that shaped the design (emulated-mouse-first):** the engine
  dispatches the emulated mouse BEFORE the raw touch that spawned it (4.7.2
  `input.cpp` `_parse_input_event_impl` recurses into the emulated event
  first), so the run-starting finger's raw down lands after `start_run()`
  has already moved the state to PLAYING — without a guard, every run
  started by a tap would fire an immediate slip. `RUN_START_GRACE_SECONDS`
  (0.05) marks candidates born run-young slip-immune: they may steer if
  held, but their release is never a slip. Verified on device: the title
  tap starts the run with the meter still on TIEMPO LISTO.
- **Multitouch:** proven headlessly — independent touch indices (one finger
  anchors the stick while another taps; first anchor wins the stick slot, a
  second moved finger is inert). NOT verifiable on ZY32CC37X9: adb injects
  single-touch only. The on-device multitouch check stays with ticket 13's
  checklist.
- **Device session (ZY32CC37X9, debug APK, touch-only):** title → tap starts
  the run; tap → TIEMPO LENTO slip (vignette + slowed world); long swipe →
  stick ring anchored at the thumb, knob clamped to the ring, ninja moving
  at an analog vector; back → PAUSA with the run preserved (CONTINUAR/SALIR);
  pause button → PAUSA with the meter still on TIEMPO LISTO (the button's own
  tap never slipped); CONTINUAR → resume; SALIR → title; game over → tap
  retries. Immersive mode confirmed (no system bars in the captures).
  Package-filtered logcat clean beyond the documented engine noise (the
  AudioSystem attributes warning).
- **Back branches beyond PLAYING (flagged in review, kept):** the approved
  design only covers back → pause during a run ("never direct exit"). The
  handler fills the gaps the design doesn't mention with Android convention:
  PAUSED → resume, OVER → title, TITLE → quit (nothing left to go back to;
  with `quit_on_go_back` off, back would otherwise be a no-op). "Never direct
  exit" holds: a run can only ever be paused by back. The rationale lives in
  the `run.gd` comment.
- **Navigation modes:** the device runs gesture navigation
  (`navigation_mode=2`), so the 3-button double-delivery path (Godot #123454)
  can't be exercised there — the 250 ms debounce is proven headlessly. The
  Android 16 predictive-back re-check stays as the ticket's note says.
- **Scope note:** the help screen stays keyboard-only (Slash) — no touch
  entry point exists on the title, so it is unreachable on a phone; no ticket
  criterion asked for it, and the pause screen's salir is the touch exit.
  Worth a look in ticket 12 (polish).
- **Code-review pass:** no hard standards violations, no missing criteria.
  Judgement calls left unfixed and noted here: the pause button's StyleBoxes
  duplicate `pause.tscn`'s palette (a shared Theme/.tres waits on ticket 12's
  palette decision — the repo has no theme infrastructure yet); the tap
  candidate rides as a string-keyed Dictionary private to `touch.gd`. One fix
  committed on top (769ec77): the Joystick stacking comment in `main.tscn`
  now owns the Hud overlap it flagged — the stick paints over the pause
  button when anchored near it (transient; input unaffected, the Joystick
  IGNOREs every pointer event).