extends Node
## Run state autoload (tickets 04–08) — the run's brain.
##
## Owns the state machine (title/playing/paused/over), elapsed time, lives,
## the time-slip machine, the era cycle, the score/best/streak state and the
## seeded RNG every spawn draws from. Rules copied 1:1 from the web reference
## (`hurt()`, `startSlip()`, `nextEra()`, `reset()`, `difficulty()`,
## `updateShards()`, `endRound()`): 3 lives; a hit = −1 life + 1.6 s blinking
## invulnerability + camera shake 0.5 + red burst; at 0 lives the run ends
## carrying the survival time; the slip slows the world to 30 % for 2.4 s on an
## 8 s reload (from activation — the web starts the cooldown at activation,
## overlapping the slip) with no invulnerability granted; the era cycle advances
## every 22 s (real delta — the era clock is never slowed by a slip) and
## `start_run()` restarts it at the first era. Scoring (ticket 08): survival
## +10 points/second on the real clock, fragment pickups award
## `40 + 15·min(streak, 8)` with a 4 s streak window (also real delta — the
## spec's slip list scales enemies, projectiles and spawn timers, not the
## score), and the best score persists on the device through a ConfigFile
## (the native counterpart of the web's localStorage).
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

signal state_changed(state: State) ## The run's state moved — ticket 09's screens (title/pause) and the HUD watch it.
signal lives_changed(lives: int) ## A life was lost or reset — ticket 09's HUD life rhombs watch it.
signal run_started()
signal game_over(survived_seconds: float, fragments_taken: int, best: float, new_record: bool) ## The run ended (ticket 08 widens it): the game-over screen tells the whole story — time, fragments, record, ¡Nuevo récord!
signal slip_started() ## The slip began — the vignette (slip_overlay.gd) fades in; the audio autoload (audio.gd) plays the pitch-down cue.
signal slip_ended() ## The slip ran out — the vignette fades out; the audio autoload plays the pitch-up cue.
signal era_changed(era_index: int) ## The timeline shifted (ticket 06) — the spawner dissolves the field, the banner (era_banner.gd) signs the new era; ticket 09's HUD era tag and the audio autoload's chord watch it too.
signal fragment_collected(streak: int) ## A fragment was picked up (ticket 08) — the audio autoload plays the two-note streak tone `620·(1+min(streak,8)·0.12)` (web: `updateShards()`'s pickup branch).
signal hit_landed() ## A hit landed (ticket 10) — emitted after `hurt()`'s guards, like the web's cue inside `hurt()`; the audio autoload plays the noise + sawtooth.

enum State { TITLE, PLAYING, PAUSED, OVER }
## The slip's state for the HUD (ticket 09) — the web meter ternary:
## ACTIVE → TIEMPO LENTO, RELOADING → RECARGANDO…, READY → TIEMPO LISTO
## (ticket 18 dropped the web's "— ESPACIO" suffix from the ready label —
## the meter speaks touch; the spec story 8 names the three states).
enum SlipState { READY, ACTIVE, RELOADING }

const START_LIVES := 3 ## web: `hearts = 3`.
const INVINCIBLE_SECONDS := 1.6 ## web: `invincible = 1.6` (blinking ticks in player.gd).
const HIT_SHAKE := 0.5 ## web: `shake = 0.5` on a hit.
const RED := Pal.RED ## #f7768e in linear space (docs/01-rules.md palette, scripts/palette.gd).
const HIT_BURST_COUNT := 22 ## web: burst(player.position, PALETTE.red, 22, 5.5).
const HIT_BURST_SPEED := 5.5 ## web: the 5.5 in that same burst() call.

const SLIP_SECONDS := 2.4 ## web: `SLIP_SECONDS = 2.4` — the slip's duration, on real delta.
const SLIP_CD := 8.0 ## web: `SLIP_CD = 8` — the reload, set at activation (it overlaps the slip, so the slip is ready again 8 s after the last activation).
const WORLD_SCALE_SLIP := 0.3 ## web: `wdt = dt * (slipTime > 0 ? 0.3 : 1)` — the world at 30 %.
const SLIP_RING_COLOR := Pal.ACCENT ## accent #7aa2f7 in linear space (docs/01-rules.md palette, scripts/palette.gd).
const SLIP_RING_COUNT := 20 ## web: burst(player.position, PALETTE.accent, 20, 5).
const SLIP_RING_SPEED := 5.0 ## web: the 5 in that same burst() call.

const ERA_SECONDS := 22.0 ## web: `ERA_SECONDS = 22` — each era lasts 22 s before the timeline shifts.

## The Android back button's double delivery (Godot #123454): one press can
## arrive as two `NOTIFICATION_WM_GO_BACK_REQUEST` ~1 ms apart on 3-button nav,
## so the handler debounces within this window (ticket 11).
const GO_BACK_DEBOUNCE_MSEC := 250

## Scoring (ticket 08), copied 1:1 from the web reference (`update()`'s score
## line and `updateShards()`'s pickup branch): survival pays SCORE_PER_SECOND
## per real second; a pickup pays FRAGMENT_POINTS + STREAK_BONUS_PER·min(streak,
## STREAK_CAP); the streak continues when a pickup lands within STREAK_WINDOW
## of the previous one. All on the real clock — the slip list scales enemies,
## projectiles and spawn timers, never the score.
const SCORE_PER_SECOND := 10.0 ## web: `score += dt * 10`.
const FRAGMENT_POINTS := 40 ## web: the `40` in `40 + Math.min(streak, 8) * 15`.
const STREAK_BONUS_PER := 15 ## web: the `15` per streak point in that same expression.
const STREAK_CAP := 8 ## web: `Math.min(streak, 8)` — the bonus caps at streak 8.
const STREAK_WINDOW := 4.0 ## web: `streakTimer = 4` — seconds to keep the streak alive.

## The record (ticket 08) — the native counterpart of the web's
## `saved.set('best', ...)` localStorage entry: a ConfigFile under `user://`
## (docs/03-godot-map.md), loaded at boot and written whenever a run beats it.
const RECORD_PATH := "user://chrono-ninja.cfg"
const RECORD_SECTION := "record"
const RECORD_KEY := "best"

## The era cycle (web: `ERAS`), in rotation order — complete since ticket 07:
## ÉPOCA FEUDAL → EDÔ SOMBRÍO → AÑO 3026 → back to ÉPOCA FEUDAL. Keyed entries
## like arena.gd's RINGS — name and kind self-describing at every use site.
const ERAS := [
	{"name": "ÉPOCA FEUDAL", "kind": &"shuriken"},
	{"name": "EDÔ SOMBRÍO", "kind": &"chaser"},
	{"name": "AÑO 3026", "kind": &"drone"},
]

const BURST_SCENE := preload("res://scenes/burst.tscn")

## The state machine. Starts TITLE (ticket 09) — the web boots into
## `state = 'title'` with the title screen over a fresh world; a run begins
## through `start_run()` (the title screen's start tap/click — ticket 18's
## touch wording — and the game-over retry) and `exit_to_title()` (the pause
## screen's salir) lands back here.
var state: State = State.TITLE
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
## The era cycle (ticket 06): index into ERAS and seconds left in the current
## era. The clock ticks on REAL delta (web: `eraTimer -= dt` in `update()` —
## the rotation is never slowed by a slip, unlike the spawn timer) and only
## while PLAYING; `start_run()` restarts it at the first era (web: `reset()`).
var era_index := 0
var era_timer := ERA_SECONDS
## Scoring (ticket 08), all on the real clock (web parity — see the consts):
## `score` accumulates +10/second of survival plus every pickup; `best` is the
## record loaded from the ConfigFile at boot and written when a run beats it
## (web: `best = saved.get('best', null)`); `streak`/`streak_timer`/
## `fragments_taken` mirror the web's `streak`, `streakTimer` and `shardsTaken`.
## Ticket 09's HUD reads `score`/`best` each frame, like the web's `updateHud()`.
var score := 0.0
var best := 0.0
## Whether a record exists at all (web: `best === null ? '—' : formatScore(best)`)
## — the HUD's MEJOR line shows an em dash until the first record is set. A
## first round that scores nothing sets none (the strict `>` in `hurt()`, the
## web's "a first round that scored nothing sets no best worth cheering"), so
## the web keeps showing "—". Set when a record loads and when a run beats it.
var has_record := false
var streak := 0
var streak_timer := 0.0
var fragments_taken := 0
## The seed in use (−1 when the run randomized), kept for tests and debug.
var run_seed := -1
## The run's RNG — every spawn draws from this, so seeds reproduce runs.
var rng := RandomNumberGenerator.new()

var _player: Node3D
## Time of the last handled back request — the #123454 debounce's memory (ticket 11).
var _last_go_back_msec := -10000
## Idle one-shot bursts awaiting reuse (ticket 12) — the pool behind
## `spawn_burst`, fired nodes return here via `_recycle_burst` once their
## particles are gone.
var _burst_pool: Array[GPUParticles3D] = []


func _ready() -> void:
	run_seed = _parse_seed()
	if run_seed >= 0:
		rng.seed = run_seed
	else:
		rng.randomize()
	_load_record()
	if OS.get_name() == "Android":
		# The play area owns the screen (ticket 11): fullscreen on Android is
		# immersive — the system bars hide (4.7.2 display_server_android.cpp:
		# WINDOW_MODE_FULLSCREEN → enable_immersive_mode, transient on swipe),
		# so no system gesture eats a play-area touch. Home always leaves and a
		# swipe still reveals the bars — the OS's contract, not ours.
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _process(delta: float) -> void:
	if state != State.PLAYING:
		return
	elapsed += delta
	# Scoring (web: `score += dt * 10` in `update()`) — the survival clock's
	# twin, on the real delta; the ×2 powerup multiplier of the web line is
	# out of scope (powerups arrive after the port, docs/05).
	score += delta * SCORE_PER_SECOND
	# The streak window (web: `streakTimer -= dt; if (streakTimer <= 0)
	# streak = 0`) — real delta: the 4 s window is wall-clock, slip or no slip.
	streak_timer -= delta
	if streak_timer <= 0.0:
		streak = 0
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
	# Era rotation (web: `eraTimer -= dt` in `update()` — real delta: the era
	# clock is never slowed by a slip, unlike the spawn timer).
	era_timer -= delta
	if era_timer <= 0.0:
		_next_era()


## The timeline shift (web: `nextEra()`): advance the cycle, re-arm the 22 s
## clock and announce via `era_changed` — the spawner dissolves the field (web:
## the enemy loop bursts every enemy in its era color) and the banner signs the
## new era. The web's 330/415/494→622 Hz chord rides the signal into the audio
## autoload.
func _next_era() -> void:
	era_index = (era_index + 1) % ERAS.size()
	era_timer = ERA_SECONDS
	era_changed.emit(era_index)


## The current era's display name — the banner sign and ticket 09's HUD era
## tag read it.
func era_name() -> String:
	return ERAS[era_index].name


## The current era's enemy kind — the spawner picks the scene it spawns.
func era_kind() -> StringName:
	return ERAS[era_index].kind


## d = min(1, elapsed/100) (web: `difficulty()`), read by the spawner and the
## shuriken's speed ramp.
func difficulty() -> float:
	return minf(1.0, elapsed / 100.0)


## The slip's state for the HUD (ticket 09) — the web meter's label ternary:
## `slipTime > 0 ? 'TIEMPO LENTO' : slipCd > 0 ? 'RECARGANDO…' : 'TIEMPO LISTO — ESPACIO'`.
## The port's ready label drops the "— ESPACIO" suffix (ticket 18 — the meter
## speaks touch; the labels live in hud.gd). The meter fill is derivable from
## `slip_time`/`slip_cd` and the two consts.
func slip_state() -> SlipState:
	if slip_time > 0.0:
		return SlipState.ACTIVE
	if slip_cd > 0.0:
		return SlipState.RELOADING
	return SlipState.READY


## The web's `formatScore` (`Math.floor(value).toLocaleString()`), minus the
## locale: Godot has no locale-aware grouping (`String.humanize_number` groups
## with commas), and the ticket-08 resolution left this choice to ticket 09 —
## so, as there, numbers print as plain integers (the game-over `MEJOR` line
## included, so both screens read the same). The web's own grouping follows the
## browser locale; this port's text is Spanish and the decision is flagged here
## rather than hidden.
static func format_score(value: float) -> String:
	return str(floori(value))


## Starts a slip (web: `startSlip()`), guarded like the web's call site — only
## while playing, with no slip active and no reload running — so any input
## source (the touch tap and the dev keyboard) can call it freely.
## The world drops to 30 % and an accent particle ring bursts at the ninja;
## the web's pitch-down/noise cue rides `slip_started` into the audio autoload.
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
## `time_slip` action) plus the state keys (ticket 09). The PLAYING guard
## inside `start_slip()` keeps the slip from fighting the game-over retry on
## the same keys: there the state is OVER, so only the retry handler acts.
## Pause (web: `pause` = Esc/P) toggles PLAYING ↔ PAUSED; leave (web: `leave`
## = Q) exits a paused run to the title — the web's Q goes back to Game Vibes,
## the native port has no launcher, so salir lands on the title screen. The
## web's pause key on the title/end screens is also a Game Vibes trip
## (`history.back()`); with no launcher there is nothing to go back to.
##
## Input order (probed on 4.7.2): `_unhandled_input` runs in REVERSE tree
## order — the screens (later in `main.tscn`, help last) see a key before this
## autoload, and a screen that acts consumes it (`set_input_as_handled`), so
## the run-start key never doubles as a slip. The modal check is the
## belt-and-braces: while the help screen is open it consumes every key itself,
## and this guard stands the state keys down even if the order ever changed.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"time_slip"):
		start_slip()
	elif event.is_action_pressed(&"pause"):
		_toggle_pause()
	elif event.is_action_pressed(&"leave"):
		if state == State.PAUSED and not ui_is_modal():
			exit_to_title()


## True while a modal screen (the help overlay) is open — the help screen joins
## the "modal" group while visible. The web's state machine gives screen input
## exclusivity for free (state 'help' swallows the frame); native screens need
## this so a key that closes the help never also acts on the screen under it.
func ui_is_modal() -> bool:
	return get_tree().get_first_node_in_group(&"modal") != null


## Esc/P (web: `wasPressed('pause')`): PLAYING → PAUSED and back. The web only
## toggles in those two states (title/over run the launcher trip instead).
func _toggle_pause() -> void:
	if ui_is_modal():
		return
	match state:
		State.PLAYING:
			pause()
		State.PAUSED:
			resume()


## Opens the pause (PLAYING → PAUSED) — the ticket-11 touch layer's two doors:
## the HUD's on-screen pause button and the Android back button ride this;
## Esc/P arrives through `_toggle_pause()`. Guarded twice over: a modal screen
## (help) stands it down — the run stays frozen while help swallows keys — and
## nothing happens off PLAYING (the web's pause key toggles in those two states
## only either).
func pause() -> void:
	if ui_is_modal():
		return
	if state != State.PLAYING:
		return
	state = State.PAUSED
	state_changed.emit(state)


## The Android back button (ticket 11). The platform propagates
## `NOTIFICATION_WM_GO_BACK_REQUEST` down the whole tree (4.7.2 window.cpp:
## WINDOW_EVENT_GO_BACK_REQUEST → `_propagate_window_notification`), and with
## `quit_on_go_back` off (the project setting) the default quit never fires —
## so back never exits a run directly (handoff §2). The #123454 twin is
## debounced away (GO_BACK_DEBOUNCE_MSEC). PLAYING → pause, PAUSED → resume,
## OVER → the title (the run slate wipes, like the pause screen's salir),
## TITLE → quit — the last one the Android convention: there is nothing left
## to go back to.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_on_go_back()


func _on_go_back() -> void:
	if ui_is_modal():
		return # help swallows state moves while it is open; a key closes it.
	var now := Time.get_ticks_msec()
	if now - _last_go_back_msec < GO_BACK_DEBOUNCE_MSEC:
		return
	_last_go_back_msec = now
	match state:
		State.PLAYING:
			pause()
		State.PAUSED:
			resume()
		State.OVER:
			exit_to_title()
		State.TITLE:
			get_tree().quit()


## Resumes a paused run (the pause screen's CONTINUAR button; the Esc/P path
## goes through `_toggle_pause()`). Web: `show('playing')` from paused.
func resume() -> void:
	if state != State.PAUSED:
		return
	state = State.PLAYING
	state_changed.emit(state)


## Exits a paused run to the title screen (the pause screen's SALIR button and
## the web's leave key Q). The run slate is wiped exactly like `start_run()`'s
## and `run_started` is broadcast as the world-reset — the spawner clears the
## field, the ninja recentres, the vignette fades and the banner signs the
## break (the web's `reset()` shows that same sign at load) — so the title
## always sits over a fresh world, like first launch. No run has started: the
## state lands on TITLE.
func exit_to_title() -> void:
	_reset_run_slate()
	state = State.TITLE
	run_started.emit()
	state_changed.emit(state)
	lives_changed.emit(lives)


## The ninja, resolved lazily through the "player" group (the autoload is
## ready before the main scene exists).
func player_node() -> Node3D:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player")
	return _player


## One fragment picked up (web: `updateShards()`'s pickup branch — pickup.gd
## fires the cyan burst at the fragment's spot and calls in here for the
## state): the streak continues when the previous pickup landed within
## STREAK_WINDOW (web: `streak = streakTimer > 0 ? streak + 1 : 1`), else it
## restarts at 1; the window re-arms to 4 s (web: `streakTimer = 4`); the
## points are `40 + 15·min(streak, 8)` (web: `score += (40 + Math.min(streak,
## 8) * 15) * mult` — the ×2 `mult` is a powerup, out of scope). The web's
## two-note streak tone rides the `fragment_collected` seam into the audio
## autoload.
func collect_fragment() -> void:
	fragments_taken += 1
	streak = streak + 1 if streak_timer > 0.0 else 1
	streak_timer = STREAK_WINDOW
	score += FRAGMENT_POINTS + STREAK_BONUS_PER * minf(float(streak), float(STREAK_CAP))
	fragment_collected.emit(streak)


## One hit (web: `hurt()`): −1 life, 1.6 s invulnerability, camera shake, red
## burst at the ninja; at 0 lives the run ends with the survival time. The
## guard makes overlapping shurikens harmless — only the first hit lands.
## The hit's noise/sawtooth cue rides `hit_landed` into the audio autoload
## (web: `noise(0.35, 0.3, 400)` + `sound(200, 0.4, 'sawtooth', 55, 0.22)`
## inside `hurt()`).
func hurt() -> void:
	if state != State.PLAYING or invincible > 0.0:
		return
	lives -= 1
	invincible = INVINCIBLE_SECONDS
	get_tree().call_group(&"camera", &"shake", HIT_SHAKE)
	var player := player_node()
	if player != null:
		spawn_burst(get_tree().current_scene, player.global_position, RED, HIT_BURST_COUNT, HIT_BURST_SPEED)
	hit_landed.emit()
	lives_changed.emit(lives)
	if lives <= 0:
		state = State.OVER
		state_changed.emit(state)
		# web `endRound(false, ...)`: `isBest = score > (best ?? 0)` — strict,
		# so a first round that scored nothing sets no record worth cheering;
		# a beaten record persists through the ConfigFile (web:
		# `saved.set('best', best)` — localStorage).
		var new_record := score > best
		if new_record:
			best = score
			has_record = true
			_save_record()
		game_over.emit(elapsed, fragments_taken, best, new_record)


## Fires one particle burst under `parent` and returns it — the single home for
## the burst shape (hit bursts, spawn poofs, pickup bursts, despawn and
## era-dissolve poofs, the slip ring). Ticket 12: backed by a pool of reusable
## GPUParticles3D nodes instead of instantiate/free per event — the web shares
## one 300-point pool across every burst; here the pool reuses nodes instead,
## growing to the peak concurrent burst count (a few dozen at most: an era
## dissolve clears at most 14 enemies at once) and holding those nodes for the
## session. `fire()`'s recycle callback returns each node here once its
## particles are gone; a re-fired burst restarts via `restart()` (burst.gd).
func spawn_burst(parent: Node, at: Vector3, color: Color, count: int, speed: float) -> GPUParticles3D:
	var burst := _acquire_burst(parent)
	burst.fire(at, color, count, speed, _recycle_burst.bind(burst))
	return burst


## Takes an idle burst from the pool — re-parenting it under `parent` when it
## last fired elsewhere (safe: an idle burst has no particles in flight) — or
## instantiates a fresh one when the pool is empty. Nodes the scene teardown
## freed are skipped, not reused: the pool pops as an untyped Variant, because
## assigning a freed instance to an object-typed variable is itself an error.
func _acquire_burst(parent: Node) -> GPUParticles3D:
	while not _burst_pool.is_empty():
		var popped: Variant = _burst_pool.pop_back()
		if is_instance_valid(popped) and popped is GPUParticles3D and popped.is_inside_tree():
			var burst := popped as GPUParticles3D
			if burst.get_parent() != parent:
				burst.get_parent().remove_child(burst)
				parent.add_child(burst)
			return burst
	var fresh := BURST_SCENE.instantiate() as GPUParticles3D
	parent.add_child(fresh)
	return fresh


## The recycle callback `fire()` schedules: the burst's particles are gone, so
## the node goes back to the idle pool. A dangling ref (freed with the scene)
## is a no-op.
func _recycle_burst(burst: GPUParticles3D) -> void:
	if is_instance_valid(burst) and burst.is_inside_tree():
		_burst_pool.push_back(burst)


## (Re)starts a run — the game-over retry and the title screen's start
## tap/click (tickets 09/18). Resets the run state here; the spawner, the
## player, the slip overlay and the era banner listen for `run_started` and
## reset themselves.
## The RNG stream continues (web parity: `reset()` never re-seeds).
func start_run() -> void:
	_reset_run_slate()
	state = State.PLAYING
	run_started.emit()
	state_changed.emit(state)
	lives_changed.emit(lives)


## The slate wipe shared by `start_run()` and `exit_to_title()` — the web's
## `reset()` before every round.
func _reset_run_slate() -> void:
	elapsed = 0.0
	lives = START_LIVES
	invincible = 0.0
	# web `reset()`: `slipTime = 0; slipCd = 0;` and the vignette class comes
	# off — the overlay listens for `run_started` and fades itself out.
	slip_time = 0.0
	slip_cd = 0.0
	world_scale = 1.0
	# web `reset()`: `eraIndex = 0; eraTimer = ERA_SECONDS;` — a retry restarts
	# the cycle at ÉPOCA FEUDAL.
	era_index = 0
	era_timer = ERA_SECONDS
	# web `reset()`: `score = 0; streak = 0; streakTimer = 0; shardsTaken = 0`
	# — the scoring slate is wiped; the record survives (web: `best` is never
	# reset by `reset()`).
	score = 0.0
	streak = 0
	streak_timer = 0.0
	fragments_taken = 0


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


## Loads the record at boot (web: `best = saved.get('best', null)`). A missing
## file reads as no record; a malformed file parses key-less (the default
## 0.0); and a wrong-typed value — junk — is ignored, because `get_value`
## hands back whatever is stored whatever the default says (probed on 4.7.2:
## a stored string returns the string). The web's `saved` swallows storage
## failures and junk the same way ("storage can fail or hold junk; the game
## must still run"). An int reads fine (`float(value)` — files from an older
## build may hold one).
func _load_record() -> void:
	var config := ConfigFile.new()
	if config.load(RECORD_PATH) != OK:
		return
	var value: Variant = config.get_value(RECORD_SECTION, RECORD_KEY, 0.0)
	if value is float or value is int:
		best = float(value)
		has_record = true


## Writes the record when a run beats it (web: `saved.set('best', best)`).
## Loads first so any future keys in the file survive the write.
func _save_record() -> void:
	var config := ConfigFile.new()
	config.load(RECORD_PATH)
	config.set_value(RECORD_SECTION, RECORD_KEY, best)
	config.save(RECORD_PATH)