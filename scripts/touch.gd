extends Node
## Touch controls (ticket 11) — the phone's input layer, per the approved
## design (docs/02-controls.md / handoff §2): a floating joystick and a
## tap-anywhere time slip, with no UI fighting the movement finger. This is
## the input half of the first phone-playable build.
##
## - **Floating joystick**: a touch that moves more than ANCHOR_PX anchors the
##   stick at the touch-down point — where the thumb lands — and drives an
##   analog 0..1 movement vector: dist/STICK_RADIUS clamped to 1, so magnitude
##   counts and the 24 px anchor threshold itself is only ~37 % speed (no
##   accidental full-speed running). Releasing returns the vector to 0. The
##   player reads it through `move_vector()` in its `_input_vector()` — the
##   seam docs/03 left for this ticket.
## - **Tap = time slip**: a touch under TAP_MAX_MSEC that never crossed the
##   anchor threshold, anywhere in the play area, calls `Run.start_slip()`
##   (its own PLAYING/reload guards keep it honest). The movement and time
##   thresholds tell the tap from the stick: crossing ANCHOR_PX converts the
##   touch into the stick — or into nothing, when the stick slot is taken.
## - **Multitouch**: every touch is tracked by its own index, so one finger
##   steers while another taps. One stick at a time — the first anchored finger
##   keeps the slot until it releases (a second finger that moves past the
##   threshold while the slot is taken is inert: it moved, so it is not a tap).
##
## Tracking lives only while the run is PLAYING — `state_changed` wipes the
## slate: nothing — stick, vector, candidate — survives a pause, so a resumed
## run never inherits a ghost input. The run-starting finger is the one twist:
## the screens start the run on the emulated mouse, and the engine delivers the
## emulated mouse BEFORE the raw touch that spawned it (4.7.2 input.cpp
## `_parse_input_event_impl` recurses into the emulated event first), so that
## finger's raw down lands after `start_run()` — RUN_START_GRACE_SECONDS marks
## its candidate slip-immune: it may steer if held, but its release is never a
## slip (the title's start gesture and the game-over retry are the same shape).
##
## UI never fights the fingers: the pause button (and the pause screen's
## buttons) are mouse_filter STOP, and a STOP control consumes pointer events
## — including InputEventScreenTouch/Drag — from `_unhandled_input` (4.7.2
## viewport.cpp `_gui_call_input`), so a touch that lands on a button is
## consumed by the button and never reaches here (handoff §2: UI buttons
## consume their own touch and never trigger slip).
##
## Coordinates are viewport-space: with the project's canvas_items stretch the
## engine transforms every input event by the inverse stretch transform before
## it arrives (4.7.2 viewport.cpp `_make_input_local` — probed on 4.7.2: a
## window-space point at scale 2 lands at half), so the thresholds and the
## stick geometry scale with the UI on any DPI ("viewport scaling for high
## DPI", handoff §2).

const ANCHOR_PX := 24.0 ## handoff §2: a touch that moves more than ~24 px anchors the stick at that point.
const TAP_MAX_MSEC := 200 ## handoff §2: a tap is a quick touch — under ~200 ms.
const STICK_RADIUS := 64.0 ## Full-deflection radius in viewport px — the vector is dist/STICK_RADIUS clamped to 1, so the anchor threshold is ~37 % speed. The joystick visual (joystick.gd) draws its ring at this radius.
const RUN_START_GRACE_SECONDS := 0.05 ## A touch-down born within this many seconds of the run starting is the run-starting finger itself: the screens start the run on the emulated mouse, and the engine delivers the emulated mouse BEFORE the raw touch that spawned it (4.7.2 input.cpp `_parse_input_event_impl` recurses into the emulated event first), so the raw touch lands after `start_run()` has already moved the state. The finger may steer, but its release is never a slip.

## The stick's state — read every frame by the joystick visual (joystick.gd),
## the same re-read pattern the HUD uses for Run. The visual holds no input
## state of its own.
var stick_active := false
var stick_anchor := Vector2.ZERO
var stick_knob := Vector2.ZERO

## The analog vector `move_vector()` hands the player, and the private touch
## slate: the anchored stick's index (−1 when none) and the tap candidates —
## touch index -> {"pos": the touch-down point, "msec": the down time,
## "slip": whether a quick release may tap-slip (the run-starting finger's
## may not — RUN_START_GRACE_SECONDS)}.
var _stick_vector := Vector2.ZERO
var _stick_id := -1
var _candidates := {}


func _ready() -> void:
	Run.state_changed.connect(_on_state_changed)


## The analog movement vector (0..1 magnitude) — player.gd reads it while the
## run is PLAYING (its own state gate); zero when no stick is anchored.
func move_vector() -> Vector2:
	return _stick_vector


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_on_touch(event)
	elif event is InputEventScreenDrag:
		_on_drag(event)


## A press starts a tap candidate — but only while PLAYING. The run-starting
## finger's raw down also arrives while PLAYING (the engine dispatches the
## emulated mouse that started the run before the raw touch that spawned it),
## so it is tracked too — born run-young and slip-immune: it steers if held,
## its release is never a slip.
func _on_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if Run.state == Run.State.PLAYING:
			# A candidate born run-young (< RUN_START_GRACE_SECONDS into the run)
			# is the run-starting finger — its raw down lands after the emulated
			# mouse that started the run (input.cpp's emulate-first delivery), so
			# it may steer but never tap-slips.
			_candidates[event.index] = {"pos": event.position, "msec": Time.get_ticks_msec(), "slip": Run.elapsed >= RUN_START_GRACE_SECONDS}
	else:
		_release(event.index)


## A drag steers the anchored stick, or converts a candidate that just crossed
## the anchor threshold into it — the stick anchors where the thumb landed
## (the candidate's touch-down point, not the crossing point).
func _on_drag(event: InputEventScreenDrag) -> void:
	if event.index == _stick_id:
		_update_stick(event.position)
		return
	var candidate: Variant = _candidates.get(event.index)
	if candidate == null:
		return
	var anchor: Vector2 = candidate.pos
	if event.position.distance_to(anchor) <= ANCHOR_PX:
		return
	# Past the threshold — out of tap territory either way.
	_candidates.erase(event.index)
	if _stick_id != -1:
		return # First-anchor wins: the slot is taken, this finger is inert.
	_stick_id = event.index
	stick_active = true
	stick_anchor = anchor
	_update_stick(event.position)


## The vector is the drag offset from the anchor, magnitude dist/STICK_RADIUS
## clamped to 1; the knob (the visual's follower) is the offset clamped to the
## ring, so it never leaves the stick's reach.
func _update_stick(pos: Vector2) -> void:
	var offset := pos - stick_anchor
	var dist := offset.length()
	if dist > 0.0:
		_stick_vector = offset / dist * minf(dist / STICK_RADIUS, 1.0)
	else:
		_stick_vector = Vector2.ZERO
	stick_knob = stick_anchor + offset.limit_length(STICK_RADIUS)


## A release ends the stick (the vector returns to 0) or judges the tap: quick
## enough (< TAP_MAX_MSEC), never past the anchor threshold (candidates that
## moved too far are gone), and born slip-able — the run-young candidate is
## the run-starting finger, which steers but never slips. `start_slip()`'s own
## guards (PLAYING, no reload, no active slip) keep it honest.
func _release(index: int) -> void:
	if index == _stick_id:
		_stick_id = -1
		_stick_vector = Vector2.ZERO
		stick_active = false
		return
	var candidate: Variant = _candidates.get(index)
	if candidate == null:
		return
	_candidates.erase(index)
	if candidate.slip and Run.state == Run.State.PLAYING and Time.get_ticks_msec() - candidate.msec < TAP_MAX_MSEC:
		Run.start_slip()


## Any state change wipes the slate: leaving PLAYING drops the stick and the
## candidates (a held finger never survives a pause), entering PLAYING starts
## clean (no stale candidate from a screen).
func _on_state_changed(_state: int) -> void:
	_stick_id = -1
	_stick_vector = Vector2.ZERO
	stick_active = false
	_candidates.clear()