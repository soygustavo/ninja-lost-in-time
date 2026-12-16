extends Node3D
## Spawner (ticket 04) — the run's threat director.
##
## Rules copied 1:1 from the web reference (`update()`, `spawnEnemy()`,
## `edgePoint()`): difficulty `d = min(1, elapsed/100)`; spawn interval
## `lerp(1.5, 0.55, d)`; a 2.2 s opening grace; simultaneous-enemy cap 14;
## the interval resets whether or not the cap blocked the spawn. All spawn
## randomness draws from `Run.rng`, so `--seed=N` reproduces a run.
##
## The spawn timer is multiplied by `Run.world_scale` per the spec's time-slip
## list ("enemies, projectiles, and spawn timers") — ticket 05's parity call:
## the web source itself does not scale its spawn timer (`spawnTimer -= dt`),
## but the approved spec lists spawn timers, so the slip slows spawns too
## (flagged in the ticket-04 resolution, decided in the ticket-05 one).
##
## ÉPOCA FEUDAL spawns shurikens; ticket 06's era rotation will pick the enemy
## kind from the run's era in `_spawn()`.

const SHURIKEN_SCENE := preload("res://scenes/shuriken.tscn")

const GRACE_SECONDS := 2.2 ## web: `reset()` sets `spawnTimer = 2.2`.
const ENEMY_CAP := 14 ## web: `if (enemies.length < 14) spawnEnemy()`.
const ARENA_HALF := 9.0 ## Arena half-width (`ARENA` in the web reference).
const EDGE_RADIUS := ARENA_HALF + 1.5 ## web: `edgePoint()` spawns on the r = ARENA + 1.5 ring.
const SHURIKEN_Y := 0.9 ## web: shuriken flight altitude.
const POOF_COLOR := Color(0.3967, 0.4397, 0.6724) ## foreground #a9b1d6, linear (eraColor of a shuriken).
const SPAWN_POOF_COUNT := 8 ## web: `burst(..., 8, 3)` on spawn.
const SPAWN_POOF_SPEED := 3.0 ## web: the 3 in that same burst() call.

var _spawn_timer := GRACE_SECONDS
var _enemies: Array[Node3D] = []


func _ready() -> void:
	Run.run_started.connect(_on_run_started)


func _process(delta: float) -> void:
	if Run.state != Run.State.PLAYING:
		return
	_spawn_timer -= delta * Run.world_scale
	if _spawn_timer > 0.0:
		return
	_spawn_timer = lerpf(1.5, 0.55, Run.difficulty())
	if _enemies.size() < ENEMY_CAP:
		_spawn()


## The threat spawn (web: `spawnEnemy()`); today it is always a shuriken.
func _spawn() -> void:
	var origin := _edge_point()
	var shuriken := SHURIKEN_SCENE.instantiate() as Node3D
	shuriken.despawned.connect(_on_enemy_despawned.bind(shuriken))
	_enemies.append(shuriken)
	add_child(shuriken)
	# global_position needs the tree, so it is set after add_child — still the
	# same frame, before any physics tick sees the enemy.
	shuriken.global_position = Vector3(origin.x, SHURIKEN_Y, origin.z)
	shuriken.velocity = _aim_at_player(origin)
	_spawn_poof(shuriken.global_position)


## web: `edgePoint()` — a random side, a random point along it (±(ARENA − 1)),
## on the ring just outside the arena. Two RNG draws: side, then t.
func _edge_point() -> Vector3:
	var side := int(Run.rng.randf() * 4.0)
	var t := (Run.rng.randf() * 2.0 - 1.0) * (ARENA_HALF - 1.0)
	match side:
		0:
			return Vector3(t, 0.0, -EDGE_RADIUS)
		1:
			return Vector3(t, 0.0, EDGE_RADIUS)
		2:
			return Vector3(-EDGE_RADIUS, 0.0, t)
		_:
			return Vector3(EDGE_RADIUS, 0.0, t)


## web: `spawnEnemy()`'s direction and speed — toward the player's
## spawn-time position (xz), rotated by the spread
## `(random − 0.5)·(0.9 − 0.4·min(1, elapsed/30))`, scaled by
## `(4.8 + 2.7·d)·(0.75 + 0.25·min(1, elapsed/25))`. One RNG draw: the
## spread, taken after the edge point's two draws to keep the stream order.
func _aim_at_player(origin: Vector3) -> Vector3:
	var dir := Vector3.ZERO
	var player := Run.player_node()
	if player != null:
		dir = player.global_position - origin
		dir.y = 0.0
		dir = dir.normalized()
	var spread := (Run.rng.randf() - 0.5) * (0.9 - 0.4 * minf(1.0, Run.elapsed / 30.0))
	var d := Run.difficulty()
	var early := 0.75 + 0.25 * minf(1.0, Run.elapsed / 25.0)
	return dir.rotated(Vector3.UP, spread) * ((4.8 + d * 2.7) * early)


func _on_enemy_despawned(enemy: Node3D) -> void:
	_enemies.erase(enemy)


## A fresh run (retry): clear the field, restart the grace period.
func _on_run_started() -> void:
	for enemy in _enemies:
		enemy.queue_free()
	_enemies.clear()
	_spawn_timer = GRACE_SECONDS


func _spawn_poof(at: Vector3) -> void:
	Run.spawn_burst(self, at, POOF_COLOR, SPAWN_POOF_COUNT, SPAWN_POOF_SPEED)