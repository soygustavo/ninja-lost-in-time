extends Node3D
## Ninja del Tiempo — articulated player rig + movement (ticket 03), invulnerability
## blink + run reset (ticket 04), aura + light (ticket 12).
##
## Rules copied 1:1 from the web reference (`~/Games/vibes/chrono-ninja/index.html`)
## and handoff §1 (Jugador): analog 8.5 u/s movement on real delta, clamped to the
## arena (half-width minus 0.6), orientation toward the movement direction with a
## damped wrap-around angle, run bob / opposite-phase limbs / speed-fluttering
## headband ribbons. Movement only runs while the run state is PLAYING (the web
## gates `update()` the same way); while `Run.invincible` the ninja blinks in
## ~16 Hz ticks (web: `Math.floor(animTime * 16) % 2`).
##
## Input (ticket 11): the floating joystick leads — the Touch autoload's
## anchored stick hands an analog 0..1 vector through `_input_vector()` —
## with the keyboard (WASD + arrows, via the `move_*` input actions) behind
## it for development; same axes, analog magnitude either way.
##
## Ticket 12 splits the scene like the web: this script drives the root (the
## run's position — everything outside reads `player.global_position`) and the
## Rig (the scaled meshes — the bob and the blink land here), while the Aura
## ground ring and the PlayerLight ride the root and follow by parenting:
## neither bobs nor blinks (the web's `player.visible` blink is the rig; the
## aura and light are separate scene objects). The aura pulses its radius
## (web: `scale = 1 + sin(animTime * 3) * 0.06`) — flattened on y so the ring
## reads as the web's flat annulus and its tube never dips under the floor.

const SPEED := 8.5 ## Movement speed at full input, u/s (handoff §1).
const ARENA_HALF := 9.0 ## Arena half-width (`ARENA` in the web reference).
const EDGE_MARGIN := 0.6 ## Movement clamp: ±(ARENA_HALF − EDGE_MARGIN).
const TURN_LAMBDA := 14.0 ## Orientation damping rate (web: `dampAngle(..., 14, dt)`).
const SPEED_NORM_LAMBDA := 8.0 ## Run-animation speed damping (web: `damp(..., 8, dt)`).
const BOB_DAMP_LAMBDA := 10.0 ## Bob settle rate when idle (web: `damp(..., 10, dt)`).
const BLINK_HZ := 16.0 ## Invulnerability blink rate (web: `Math.floor(animTime * 16) % 2`).
const AURA_PULSE_RATE := 3.0 ## Aura pulse angular rate (web: `sin(animTime * 3)`).
const AURA_PULSE_AMOUNT := 0.06 ## Aura pulse depth (web: `* 0.06`).
const AURA_FLATTEN := 0.2 ## Aura's constant y scale — the flat-annulus read.

@onready var _rig: Node3D = $Rig
@onready var _aura: MeshInstance3D = $Aura
@onready var _leg_l: Node3D = $Rig/LegL
@onready var _leg_r: Node3D = $Rig/LegR
@onready var _arm_l: Node3D = $Rig/ArmL
@onready var _arm_r: Node3D = $Rig/ArmR
@onready var _ribbon_l: Node3D = $Rig/RibbonL
@onready var _ribbon_r: Node3D = $Rig/RibbonR

var _anim_time := 0.0
var _speed_norm := 0.0
var _target_speed_norm := 0.0


func _ready() -> void:
	add_to_group(&"player")
	Run.run_started.connect(_on_run_started)


func _physics_process(delta: float) -> void:
	if Run.state != Run.State.PLAYING:
		return
	_move(_input_vector(), delta)


func _process(delta: float) -> void:
	_animate(delta)


## Movement input: the anchored joystick first (ticket 11) — an analog 0..1
## vector, magnitude counting, zero when no stick is anchored — then the
## keyboard (x → world X right positive, y → world Z down/toward the camera
## positive; diagonals normalized, like the web reference).
func _input_vector() -> Vector2:
	var stick := Touch.move_vector()
	if stick != Vector2.ZERO:
		return stick
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")


## Applies one step of movement on the real (unscaled) delta — the player is
## never slowed by time slip (handoff §1).
func _move(input: Vector2, delta: float) -> void:
	if input.length_squared() <= 0.0:
		_target_speed_norm = 0.0
		return
	var limit := ARENA_HALF - EDGE_MARGIN
	position.x = clampf(position.x + input.x * SPEED * delta, -limit, limit)
	position.z = clampf(position.z + input.y * SPEED * delta, -limit, limit)
	rotation.y = damp_angle(rotation.y, atan2(input.x, input.y), TURN_LAMBDA, delta)
	_target_speed_norm = input.length()


## Run animation (web reference `draw()`): vertical bob while running, ribbons
## fluttering with speed, legs and arms swinging in opposite phase, the aura
## ring pulsing under the ninja. The bob and the blink land on the Rig — the
## root (and with it the aura and the light) stays put, like the web's
## scene-level aura/light.
func _animate(delta: float) -> void:
	_anim_time += delta
	_speed_norm = damp_value(_speed_norm, _target_speed_norm, SPEED_NORM_LAMBDA, delta)
	if _speed_norm > 0.1:
		_rig.position.y = absf(sin(_anim_time * 11.0)) * 0.08
	else:
		_rig.position.y = damp_value(_rig.position.y, 0.0, BOB_DAMP_LAMBDA, delta)
	var swing := 0.45 + _speed_norm * 0.75 + sin(_anim_time * 9.0) * 0.12 * (0.4 + _speed_norm)
	_ribbon_l.rotation.x = swing
	_ribbon_r.rotation.x = swing * 0.92
	_ribbon_l.rotation.z = sin(_anim_time * 7.0) * 0.15
	_ribbon_r.rotation.z = -sin(_anim_time * 7.0) * 0.15
	var run := _speed_norm * sin(_anim_time * 12.0)
	_leg_l.rotation.x = run * 0.7
	_leg_r.rotation.x = -run * 0.7
	_arm_l.rotation.x = -run * 0.55
	_arm_r.rotation.x = run * 0.55
	# The aura's radius pulse (web: `aura.scale.setScalar(1 + sin(animTime * 3)
	# * 0.06)`); y keeps the flat-annulus flatten instead of pulsing.
	var pulse := 1.0 + sin(_anim_time * AURA_PULSE_RATE) * AURA_PULSE_AMOUNT
	_aura.scale = Vector3(pulse, AURA_FLATTEN, pulse)
	# Blink while invincible (web: `player.visible = invincible > 0 &&
	# state === 'playing' ? Math.floor(animTime * 16) % 2 === 0 : true`) —
	# the rig only; the aura and the light keep burning.
	if Run.invincible > 0.0 and Run.state == Run.State.PLAYING:
		_rig.visible = int(_anim_time * BLINK_HZ) % 2 == 0
	else:
		_rig.visible = true


## A fresh run (web: `reset()`): the ninja returns to the arena center, facing
## the default way, fully visible.
func _on_run_started() -> void:
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	_rig.position = Vector3.ZERO
	_rig.visible = true
	_speed_norm = 0.0
	_target_speed_norm = 0.0


## Exponential damping toward `to` (port of three.js `MathUtils.damp`).
static func damp_value(from: float, to: float, lambda: float, dt: float) -> float:
	return from + (to - from) * (1.0 - exp(-lambda * dt))


## Damped angle interpolation with wrap-around (port of the web reference's
## `dampAngle`): always takes the short way around the circle.
static func damp_angle(current: float, target: float, lambda: float, dt: float) -> float:
	var d := fmod(target - current, TAU)
	if d > PI:
		d -= TAU
	elif d < -PI:
		d += TAU
	return current + d * (1.0 - exp(-lambda * dt))