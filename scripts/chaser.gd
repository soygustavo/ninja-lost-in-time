extends Node3D
## Chaser — the samurai specter of EDÔ SOMBRÍO (ticket 06); the web reference
## calls it `chaser` (proto.chaser(), handoff §3).
##
## Rules copied 1:1 from the web reference (`spawnEnemy()` + `updateEnemies()`'s
## chaser branch): homes on the player's CURRENT position — the desired velocity
## points from the specter to the ninja (xz, normalized, scaled by the
## spawn-time `speed`); the current velocity lerps toward it at
## `min(1, wdt·2.5)`, so the specter accelerates into the turn instead of
## snapping onto a new heading; bobs at `0.04 + sin(elapsed·5 + phase)·0.05` on
## the run's REAL clock; 15 s life; despawns beyond the arena (±(ARENA + 4));
## contact is an xz-only squared distance < 0.8 that costs a life — but the
## specter SURVIVES the hit (web: only the shuriken is destroyed on contact).
## Every delta is multiplied by `Run.world_scale` — the time-slip anchor
## (ticket 05) scales enemies, projectiles and spawn timers, never the player.
##
## Launch parameters (speed, bob phase) are captured by the spawner from the
## run's seeded RNG at spawn time; this script owns the homing, the bob, the
## despawn rules and the contact check. The spawner connects `despawned` to
## drop the enemy from its count, and this node frees itself.

const ARENA_HALF := 9.0 ## Arena half-width (`ARENA` in the web reference).
const DESPAWN_LIMIT := ARENA_HALF + 4.0 ## Despawn beyond ±(ARENA + 4) (web: updateEnemies).
const LIFE_SECONDS := 15.0 ## Life 15, decremented in scaled seconds (web: `life: 15`).
const HOMING_LERP_RATE := 2.5 ## Velocity lerp rate (web: `Math.min(1, wdt * 2.5)`).
const BOB_HEIGHT := 0.04 ## Bob base height (web: `position.y = 0.04 + ...`).
const BOB_AMPLITUDE := 0.05 ## Bob amplitude (web: `* 0.05`).
const BOB_RATE := 5.0 ## Bob angular rate on the run's REAL clock (web: `sin(elapsed * 5 + phase)` — `elapsed` is never scaled).
const HIT_DISTANCE_SQUARED := 0.8 ## xz-only contact: dx² + dz² < 0.8 (web, r ≈ 0.89).

## Poof color: eraColor(chaser) = magenta #ad8ee6, linear (web: the bursts on
## spawn/despawn use the era color; chasers are magenta).
const POOF_COLOR := Color(0.4179, 0.2705, 0.7913)
const POOF_COUNT := 10 ## web: burst(..., 10, 4) on despawn.
const POOF_SPEED := 4.0 ## web: the 4 in that same burst() call.

## Emitted right before this enemy frees itself; the spawner removes it from
## its simultaneous-enemy count.
signal despawned

## Set by the spawner before the node enters the tree.
var speed := 0.0 ## Homing speed, captured at spawn (web: `speed: 2.3 + d * 1.6`).
var phase := 0.0 ## Bob phase offset, drawn from the run's RNG (web: `phase: random() * 6.28`).
var velocity := Vector3.ZERO ## Current velocity (web: `vel`) — starts at rest; the homing accelerates it.
var life := LIFE_SECONDS


func _physics_process(delta: float) -> void:
	if Run.state != Run.State.PLAYING:
		return
	var wdt := delta * Run.world_scale
	life -= wdt
	var player := Run.player_node()
	if player != null:
		# Accelerating homing (web: `_dir.subVectors(player.position, ...)` →
		# `e.vel.lerp(_dir, Math.min(1, wdt * 2.5))`): the desired velocity
		# points from the specter to the ninja's current xz position, scaled by
		# `speed`; the current velocity lerps toward it. Directly over the ninja
		# (length² ≤ 0.001) the desired vector stays tiny — the specter eases to
		# a stop on top of the player, like the web.
		var desired := player.position - position
		desired.y = 0.0
		if desired.length_squared() > 0.001:
			desired = desired.normalized() * speed
		velocity = velocity.lerp(desired, minf(1.0, wdt * HOMING_LERP_RATE))
	position += velocity * wdt
	# The bob rides the run's REAL clock (web: `sin(elapsed * 5 + e.phase)`) —
	# a slip slows the flight, not the hover.
	position.y = BOB_HEIGHT + sin(Run.elapsed * BOB_RATE + phase) * BOB_AMPLITUDE
	if velocity.length_squared() > 0.01:
		# Face the velocity (web: `rotation.y = atan2(vel.x, vel.z)`).
		rotation.y = atan2(velocity.x, velocity.z)
	if life <= 0.0 or absf(position.x) > DESPAWN_LIMIT or absf(position.z) > DESPAWN_LIMIT:
		dissolve()
		return
	# Contact damage — only while vulnerable (web: the contact loop runs only
	# when `invincible <= 0`), and only against the run's ninja. The specter is
	# NOT destroyed on contact (web: only the shuriken dies there) — it keeps
	# hunting through the hit.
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
## (the spawner), never to this node — a child would die with the specter.
## Public so the spawner can dissolve the whole field on an era shift (web:
## `nextEra()` bursts every enemy in its era color).
func dissolve() -> void:
	Run.spawn_burst(get_parent(), global_position, POOF_COLOR, POOF_COUNT, POOF_SPEED)
	despawned.emit()
	queue_free()