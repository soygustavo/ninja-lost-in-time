extends Node
## Run state autoload (tickets 04–05) — the run's brain.
##
## Owns the state machine (title/playing/paused/over), elapsed time, lives,
## the time-slip machine and the seeded RNG every spawn draws from. Rules
## copied 1:1 from the web reference (`hurt()`, `startSlip()`, `reset()`,
## `difficulty()`): 3 lives; a hit = −1 life + 1.6 s blinking invulnerability +
## camera shake 0.5 + red burst; at 0 lives the run ends carrying the survival
## time; the slip slows the world to 30 % for 2.4 s on an 8 s reload (from
## activation — the web starts the cooldown at activation, overlapping the
## slip) with no invulnerability granted. Score/best (ticket 08) and the era
## (ticket 06) will join here as stable anchors.
##
## Seed: `--seed=N` on the command line makes a run reproducible (web:
## `#seed=N`). Godot splits the command line into engine args (before `--`)
## and user args (after `--`) and reads the seed from both, so
## `godot --path . --seed=7` and `godot --path . -- --seed=7` both work. The
## seed is masked to uint32 (web parity: `Number(...) >>> 0`), so a negative
## wraps to a valid seed and junk parses to 0. Without a seed the run
## randomizes, like the web's `Date.now()` default. The RNG stream is NOT
## re-seeded between retries — the web's `reset()` never re-seeds either — so a
## seeded session's spawn sequence continues across retries (a retry does not
## replay run one).

signal state_changed(state: State) ## No listener yet — the HUD/pause screens (ticket 09) watch it.
signal lives_changed(lives: int) ## No listener yet — the HUD life rhombs (ticket 09) watch it.
signal run_started()
signal game_over(survived_seconds: float)
signal slip_started() ## The slip began — the vignette (slip_overlay.gd) fades in; ticket 10 wires the pitch-down cue.
signal slip_ended() ## The slip ran out — the vignette fades out; ticket 10 wires the pitch-up cue.

enum State { TITLE, PLAYING, PAUSED, OVER }
## The slip's state for the HUD (ticket 09) — the web meter ternary:
## ACTIVE → TIEMPO LENTO, RELOADING → RECARGANDO…, READY → TIEMPO LISTO — ESPACIO.
enum SlipState { READY, ACTIVE, RELOADING }

const START_LIVES := 3 ## web: `hearts = 3`.
const INVINCIBLE_SECONDS := 1.6 ## web: `invincible = 1.6` (blinking ticks in player.gd).
const HIT_SHAKE := 0.5 ## web: `shake = 0.5` on a hit.
const RED := Color(0.9301, 0.1812, 0.2705) ## #f7768e in linear space (docs/01-rules.md palette).
const HIT_BURST_COUNT := 22 ## web: burst(player.position, PALETTE.red, 22, 5.5).
const HIT_BURST_SPEED := 5.5 ## web: the 5.5 in that same burst() call.

const SLIP_SECONDS := 2.4 ## web: `SLIP_SECONDS = 2.4` — the slip's duration, on real delta.
const SLIP_CD := 8.0 ## web: `SLIP_CD = 8` — the reload, set at activation (it overlaps the slip, so the slip is ready again 8 s after the last activation).
const WORLD_SCALE_SLIP := 0.3 ## web: `wdt = dt * (slipTime > 0 ? 0.3 : 1)` — the world at 30 %.
const SLIP_RING_COLOR := Color(0.1946, 0.3613, 0.9301) ## accent #7aa2f7 in linear space (docs/01-rules.md palette).
const SLIP_RING_COUNT := 20 ## web: burst(player.position, PALETTE.accent, 20, 5).
const SLIP_RING_SPEED := 5.0 ## web: the 5 in that same burst() call.

const BURST_SCENE := preload("res://scenes/burst.tscn")

## The state machine. Starts PLAYING — the title screen arrives in ticket 09;
## until then a launch drops straight into the run.
var state: State = State.PLAYING
## Real seconds since the run started (the survival clock; never scaled).
var elapsed := 0.0
var lives := START_LIVES
## Seconds of blinking invulnerability left (player.gd reads this to blink).
var invincible := 0.0
## Delta multiplier for enemies, projectiles and spawn timers — 1.0 normally,
## 0.3 while a slip runs (`start_slip()` sets it, the countdown restores it).
## The player always uses real delta; a slip never touches `invincible`.
var world_scale := 1.0
## Seconds of slip left (web: `slipTime`) and of reload left (web: `slipCd`),
## both on real delta and frozen outside PLAYING — the HUD (ticket 09) reads
## them for its meter fill; `slip_state()` maps them to READY/ACTIVE/RELOADING.
var slip_time := 0.0
var slip_cd := 0.0
## The seed in use (−1 when the run randomized), kept for tests and debug.
var run_seed := -1
## The run's RNG — every spawn draws from this, so seeds reproduce runs.
var rng := RandomNumberGenerator.new()

var _player: Node3D


func _ready() -> void:
	run_seed = _parse_seed()
	if run_seed >= 0:
		rng.seed = run_seed
	else:
		rng.randomize()


func _process(delta: float) -> void:
	if state != State.PLAYING:
		return
	elapsed += delta
	# Time slip (web: `update()`'s slip block). Duration and reload tick on
	# real delta and freeze with the run (the web's `update()` only runs while
	# playing); the world scale drops to 30 % for the slip's duration — the
	# player keeps the real delta, and no invulnerability is ever granted.
	if slip_time > 0.0:
		slip_time -= delta
		if slip_time <= 0.0:
			slip_time = 0.0
			world_scale = 1.0
			slip_ended.emit()
	slip_cd = maxf(0.0, slip_cd - delta)
	invincible = maxf(0.0, invincible - delta)


## d = min(1, elapsed/100) (web: `difficulty()`), read by the spawner and the
## shuriken's speed ramp.
func difficulty() -> float:
	return minf(1.0, elapsed / 100.0)


## The slip's state for the HUD (ticket 09) — the web meter's label ternary:
## `slipTime > 0 ? 'TIEMPO LENTO' : slipCd > 0 ? 'RECARGANDO…' : 'TIEMPO LISTO — ESPACIO'`.
## The meter fill is derivable from `slip_time`/`slip_cd` and the two consts.
func slip_state() -> SlipState:
	if slip_time > 0.0:
		return SlipState.ACTIVE
	if slip_cd > 0.0:
		return SlipState.RELOADING
	return SlipState.READY


## Starts a slip (web: `startSlip()`), guarded like the web's call site — only
## while playing, with no slip active and no reload running — so any input
## source (the keyboard today, ticket 11's tap tomorrow) can call it freely.
## The world drops to 30 % and an accent particle ring bursts at the ninja;
## the web's pitch-down/noise cues arrive with ticket 10 via `slip_started`.
func start_slip() -> void:
	if state != State.PLAYING or slip_cd > 0.0 or slip_time > 0.0:
		return
	slip_time = SLIP_SECONDS
	slip_cd = SLIP_CD
	world_scale = WORLD_SCALE_SLIP
	slip_started.emit()
	var player := player_node()
	if player != null:
		spawn_burst(get_tree().current_scene, player.global_position, SLIP_RING_COLOR, SLIP_RING_COUNT, SLIP_RING_SPEED)


## Keyboard activation (web: `wasPressed('action')` = Space/Enter, the
## `time_slip` action). The PLAYING guard inside `start_slip()` keeps this from
## fighting the game-over retry on the same keys: there the state is OVER, so
## only the retry handler acts.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"time_slip"):
		start_slip()


## The ninja, resolved lazily through the "player" group (the autoload is
## ready before the main scene exists).
func player_node() -> Node3D:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player")
	return _player


## One hit (web: `hurt()`): −1 life, 1.6 s invulnerability, camera shake, red
## burst at the ninja; at 0 lives the run ends with the survival time. The
## guard makes overlapping shurikens harmless — only the first hit lands.
## (The hit's synthesized noise/sawtooth arrives with ticket 10.)
func hurt() -> void:
	if state != State.PLAYING or invincible > 0.0:
		return
	lives -= 1
	invincible = INVINCIBLE_SECONDS
	get_tree().call_group(&"camera", &"shake", HIT_SHAKE)
	var player := player_node()
	if player != null:
		spawn_burst(get_tree().current_scene, player.global_position, RED, HIT_BURST_COUNT, HIT_BURST_SPEED)
	lives_changed.emit(lives)
	if lives <= 0:
		state = State.OVER
		state_changed.emit(state)
		game_over.emit(elapsed)


## Instantiates a one-shot particle burst under `parent`, fires it and returns
## it; `fire()` self-frees the node once the burst is over. The single home for
## the instantiate → add_child → fire shape (hit burst, spawn and despawn poofs).
func spawn_burst(parent: Node, at: Vector3, color: Color, count: int, speed: float) -> GPUParticles3D:
	var burst := BURST_SCENE.instantiate() as GPUParticles3D
	parent.add_child(burst)
	burst.fire(at, color, count, speed)
	return burst


## (Re)starts a run — the game-over retry, and the anchor ticket 09's title
## screen will call too. Resets the run state here; the spawner and the player
## listen for `run_started` and reset themselves. The RNG stream continues
## (web parity: `reset()` never re-seeds), and era timers (ticket 06) will
## hook `run_started` the same way.
func start_run() -> void:
	elapsed = 0.0
	lives = START_LIVES
	invincible = 0.0
	# web `reset()`: `slipTime = 0; slipCd = 0;` and the vignette class comes
	# off — the overlay listens for `run_started` and fades itself out.
	slip_time = 0.0
	slip_cd = 0.0
	world_scale = 1.0
	state = State.PLAYING
	run_started.emit()
	state_changed.emit(state)
	lives_changed.emit(lives)


## `--seed=N`, read from the user args (after `--`) first and then the engine
## args (before `--`), so both invocation forms work; −1 when absent. The seed
## is masked to uint32 — the web's `Number(...) >>> 0` — so a negative wraps to
## a valid seed and a non-numeric N parses to 0, matching the web for junk.
func _parse_seed() -> int:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			return int(arg.trim_prefix("--seed=")) & 0xFFFFFFFF
	for arg in OS.get_cmdline_args():
		if arg.begins_with("--seed="):
			return int(arg.trim_prefix("--seed=")) & 0xFFFFFFFF
	return -1