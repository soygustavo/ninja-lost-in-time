extends Node3D
## Drone — the AÑO 3026 threat (ticket 07); the web reference builds it in
## `proto.drone()` (handoff §1, AÑO 3026).
##
## Rules copied 1:1 from the web reference (`spawnEnemy()`'s drone branch +
## `updateEnemies()`'s drone branch): keeps a 5–8 u distance band around the
## player — beyond 8 u it closes at 3.2 u/s, below 5 u it retreats at 2.6 u/s,
## and it ALWAYS strafes laterally at ±2.2 u/s (perpendicular to the player
## direction, sign `orbit`); floats at y = 1.7 ± 0.15 on the run's REAL clock;
## spins 1.5 rad/s (scaled); its core pulses ± 8 % on the real clock; fires a
## bullet every `2.1 − 0.8·d + rand·0.6` s while within 13 u of the player;
## 20 s life; despawns beyond the arena (±(ARENA + 4)); contact is an xz-only
## squared distance < 0.8 that costs a life — but the drone SURVIVES the hit
## (web: only the shuriken is destroyed on contact). Every delta is multiplied
## by `Run.world_scale` — the time-slip anchor (ticket 05) scales enemies,
## projectiles and spawn timers, never the player.
##
## Launch parameters (initial fire delay, orbit direction, bob phase) are
## captured by the spawner from the run's seeded RNG at spawn time; the fire
## interval's redraw happens here, at the shot — the same draw order as the
## web. The spawner connects `despawned` to drop the enemy from its count and
## `shot` to launch the bullet (web: `fireBullet(e.mesh.position)`).

const ARENA_HALF := 9.0 ## Arena half-width (`ARENA` in the web reference).
const DESPAWN_LIMIT := ARENA_HALF + 4.0 ## Despawn beyond ±(ARENA + 4) (web: updateEnemies).
const LIFE_SECONDS := 20.0 ## Life 20, decremented in scaled seconds (web: `life: 20`; the handoff's "vida 20 u" normalization — docs/01-rules.md).
const HOVER_HEIGHT := 1.7 ## Float base height (web: `position.y = 1.7 + ...`).
const BOB_AMPLITUDE := 0.15 ## Bob amplitude (web: `* 0.15`).
const BOB_RATE := 3.0 ## Bob angular rate on the run's REAL clock (web: `sin(elapsed * 3 + e.phase)` — `elapsed` is never scaled).
const SPIN_RADS := 1.5 ## Spin about Y (web: `rotation.y += wdt * 1.5`).
const PULSE_AMPLITUDE := 0.08 ## Core pulse (web: `core.scale.setScalar(1 + Math.sin(elapsed * 6 + e.phase) * 0.08)`).
const PULSE_RATE := 6.0 ## Pulse angular rate on the run's REAL clock (web: `sin(elapsed * 6 + ...)`).
const BAND_INNER := 5.0 ## Distance band inner edge: below it the drone retreats (web: `else if (dist < 5)`).
const BAND_OUTER := 8.0 ## Distance band outer edge: above it the drone approaches (web: `if (dist > 8)`).
const APPROACH_SPEED := 3.2 ## Approach speed toward the player (web: `_move.addScaledVector(_dir, 3.2)`).
const RETREAT_SPEED := 2.6 ## Retreat speed away from the player (web: `_move.addScaledVector(_dir, -2.6)`).
const ORBIT_SPEED := 2.2 ## Lateral strafe speed, always on (web: `-_dir.z * e.orbit * 2.2` / `_dir.x * e.orbit * 2.2`).
const FIRE_RANGE := 13.0 ## Fires only within this xz distance (web: `dist < 13`).
const FIRE_INTERVAL_BASE := 2.1 ## Fire interval base (web: `2.1 - difficulty() * 0.8 + random() * 0.6`).
const FIRE_INTERVAL_PER_D := 0.8 ## Fire interval difficulty term.
const FIRE_INTERVAL_RANDOM := 0.6 ## Fire interval randomness term (one `Run.rng` draw at the shot).
const HIT_DISTANCE_SQUARED := 0.8 ## xz-only contact: dx² + dz² < 0.8 (web, r ≈ 0.89).

## Poof color: eraColor(drone) = cyan #449dab, linear (web: the bursts on
## spawn/despawn use the era color; drones are cyan).
const POOF_COLOR := Color(0.0578, 0.3372, 0.4072)
const POOF_COUNT := 10 ## web: burst(..., 10, 4) on despawn.
const POOF_SPEED := 4.0 ## web: the 4 in that same burst() call.

## Emitted right before this enemy frees itself; the spawner removes it from
## its simultaneous-enemy count.
signal despawned
## Emitted when the drone fires (web: `fireBullet(e.mesh.position)` from the
## drone's update) — the spawner launches the bullet from `from`. The web's
## shot cue (`sound(1200, 0.08, 'square', 300, 0.04)`) is deferred to ticket 10.
signal shot(from: Vector3)

## Set by the spawner before the node enters the tree.
var orbit := 1 ## Lateral strafe sign, drawn at spawn (web: `orbit: random() < 0.5 ? 1 : -1`).
var phase := 0.0 ## Bob/pulse phase offset, drawn from the run's RNG (web: `phase: random() * 6.28`).
var fire := 0.0 ## Seconds until the next shot check can fire; the initial delay is drawn at spawn (web: `fire: 1.2 + random()`), the interval redraws here at the shot.
var life := LIFE_SECONDS
## The pulsing core node (web: `g.userData.core`) — the ring does NOT pulse.
@onready var _core: Node3D = $Core


func _physics_process(delta: float) -> void:
	if Run.state != Run.State.PLAYING:
		return
	var wdt := delta * Run.world_scale
	life -= wdt
	var player := Run.player_node()
	# The distance band (web: `_dir.subVectors(player.position, ...)` with
	# y zeroed): approach beyond 8 u, retreat below 5 u, and ALWAYS add the
	# lateral strafe perpendicular to the player direction (`orbit` picks
	# the side). `dist` is measured BEFORE the move — the fire check below
	# reuses it, like the web's pre-move `const dist`. Without a player in the
	# tree the distance stays INF: no band move, no shot.
	var dist := INF
	if player != null:
		var to_player := player.position - position
		to_player.y = 0.0
		dist = to_player.length()
		to_player = to_player.normalized()
		var move := Vector3.ZERO
		if dist > BAND_OUTER:
			move += to_player * APPROACH_SPEED
		elif dist < BAND_INNER:
			move -= to_player * RETREAT_SPEED
		move.x += -to_player.z * orbit * ORBIT_SPEED
		move.z += to_player.x * orbit * ORBIT_SPEED
		position += move * wdt
	# The float, the spin and the core pulse: the float and the pulse ride the
	# run's REAL clock (web: `sin(elapsed * 3 ...)` / `sin(elapsed * 6 ...)` —
	# a slip slows the flight, not the hover), the spin is scaled.
	position.y = HOVER_HEIGHT + sin(Run.elapsed * BOB_RATE + phase) * BOB_AMPLITUDE
	rotation.y += SPIN_RADS * wdt
	_core.scale = Vector3.ONE * (1.0 + sin(Run.elapsed * PULSE_RATE + phase) * PULSE_AMPLITUDE)
	# The fire timer (web: `e.fire -= wdt; if (e.fire <= 0 && dist < 13)`):
	# the timer drains even out of range, so a drone that arrives within 13 u
	# fires at once; the interval redraws from the run's RNG at the shot (web:
	# `2.1 - difficulty() * 0.8 + random() * 0.6`).
	fire -= wdt
	if fire <= 0.0 and dist < FIRE_RANGE:
		fire = FIRE_INTERVAL_BASE - FIRE_INTERVAL_PER_D * Run.difficulty() + Run.rng.randf() * FIRE_INTERVAL_RANDOM
		shot.emit(global_position)
	if life <= 0.0 or absf(position.x) > DESPAWN_LIMIT or absf(position.z) > DESPAWN_LIMIT:
		dissolve()
		return
	# Contact damage — only while vulnerable (web: the contact loop runs only
	# when `invincible <= 0`), and only against the run's ninja. The drone is
	# NOT destroyed on contact (web: only the shuriken dies there) — it keeps
	# patrolling through the hit.
	if Run.invincible > 0.0:
		return
	if player == null:
		return
	var dx := position.x - player.position.x
	var dz := position.z - player.position.z
	if dx * dx + dz * dz < HIT_DISTANCE_SQUARED:
		Run.hurt()


## Dissolves this enemy: the era-colored 10/4 poof (web: the burst every
## removal path fires — life expiry, the arena edge, and the era shift), then
## hand back to the spawner and free. The burst is added to THIS node's parent
## (the spawner), never to this node — a child would die with the drone.
## Public so the spawner can dissolve the whole field on an era shift (web:
## `nextEra()` bursts every enemy in its era color).
func dissolve() -> void:
	Run.spawn_burst(get_parent(), global_position, POOF_COLOR, POOF_COUNT, POOF_SPEED)
	despawned.emit()
	queue_free()