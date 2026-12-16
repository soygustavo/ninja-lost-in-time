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
## The enemy kind follows the run's era (ticket 06): ÉPOCA FEUDAL throws
## shurikens, EDÔ SOMBRÍO sends samurai specters — and an era shift dissolves
## the whole field with era-colored bursts (web: `nextEra()`). Ticket 07 adds
## AÑO 3026's drones here — plus the bullets they fire (web: `fireBullet()`,
## launched on the drone's `shot` signal) — and joins the era-shift field clear
## (the web clears `bullets` there too, without a burst).

const SHURIKEN_SCENE := preload("res://scenes/shuriken.tscn")
const CHASER_SCENE := preload("res://scenes/chaser.tscn")
const DRONE_SCENE := preload("res://scenes/drone.tscn")
const BULLET_SCENE := preload("res://scenes/bullet.tscn")

const GRACE_SECONDS := 2.2 ## web: `reset()` sets `spawnTimer = 2.2`.
const ENEMY_CAP := 14 ## web: `if (enemies.length < 14) spawnEnemy()`.
const ARENA_HALF := 9.0 ## Arena half-width (`ARENA` in the web reference).
const EDGE_RADIUS := ARENA_HALF + 1.5 ## web: `edgePoint()` spawns on the r = ARENA + 1.5 ring.
const SHURIKEN_Y := 0.9 ## web: shuriken flight altitude.
const CHASER_SPEED_BASE := 2.3 ## web: chaser `speed: 2.3 + d * 1.6` (captured at spawn).
const CHASER_SPEED_PER_D := 1.6 ## web: the difficulty term of that same speed.
const CHASER_PHASE_SCALE := 6.28 ## web: chaser `phase: random() * 6.28` (bob offset).
const DRONE_HOVER_Y := 1.7 ## web: drone spawn altitude (`m.position.set(pos.x, 1.7, pos.z)`).
const DRONE_FIRE_DELAY_BASE := 1.2 ## web: drone `fire: 1.2 + random()` — the initial shot delay, captured at spawn.
const DRONE_PHASE_SCALE := 6.28 ## web: drone `phase: random() * 6.28` (bob/pulse offset).
const BULLET_Y := 1.1 ## web: bullet flight altitude (`m.position.y = 1.1`).
const BULLET_SPEED_BASE := 6.0 ## web: bullet `6 + difficulty() * 2.5` (captured at the shot).
const BULLET_SPEED_PER_D := 2.5 ## web: the difficulty term of that same speed.
## Spawn-poof colors (web: `burst(e.mesh.position, eraColor(kind), 8, 3)` —
## the era color of the kind being spawned).
const SHURIKEN_POOF_COLOR := Color(0.3967, 0.4397, 0.6724) ## foreground #a9b1d6, linear.
const CHASER_POOF_COLOR := Color(0.4179, 0.2705, 0.7913) ## magenta #ad8ee6, linear.
const DRONE_POOF_COLOR := Color(0.0578, 0.3372, 0.4072) ## cyan #449dab, linear.
const SPAWN_POOF_COUNT := 8 ## web: `burst(..., 8, 3)` on spawn.
const SPAWN_POOF_SPEED := 3.0 ## web: the 3 in that same burst() call.

var _spawn_timer := GRACE_SECONDS
var _enemies: Array[Node3D] = []
## The drone bullets in flight (web: the separate `bullets` array) — NOT
## enemies: they don't count toward ENEMY_CAP, and the era shift clears them
## without a burst (web: `nextEra()`).
var _bullets: Array[Node3D] = []


func _ready() -> void:
	Run.run_started.connect(_on_run_started)
	Run.era_changed.connect(_on_era_changed)


func _process(delta: float) -> void:
	if Run.state != Run.State.PLAYING:
		return
	_spawn_timer -= delta * Run.world_scale
	if _spawn_timer > 0.0:
		return
	_spawn_timer = lerpf(1.5, 0.55, Run.difficulty())
	if _enemies.size() < ENEMY_CAP:
		_spawn()


## The threat spawn (web: `spawnEnemy()`), kind picked by the run's era
## (ticket 06).
func _spawn() -> void:
	match Run.era_kind():
		&"chaser":
			_spawn_chaser()
		&"drone":
			_spawn_drone()
		_:
			_spawn_shuriken()


## ÉPOCA FEUDAL's shurikens (web: `spawnEnemy()`'s shuriken branch): from the
## edge ring at flight altitude, aimed at the player's spawn-time position.
func _spawn_shuriken() -> void:
	var origin := _edge_point()
	var shuriken := SHURIKEN_SCENE.instantiate() as Node3D
	shuriken.despawned.connect(_on_enemy_despawned.bind(shuriken))
	_enemies.append(shuriken)
	add_child(shuriken)
	# global_position needs the tree, so it is set after add_child — still the
	# same frame, before any physics tick sees the enemy.
	shuriken.global_position = Vector3(origin.x, SHURIKEN_Y, origin.z)
	shuriken.velocity = _aim_at_player(origin)
	_spawn_poof(shuriken.global_position, SHURIKEN_POOF_COLOR)


## EDÔ SOMBRÍO's specters (web: `spawnEnemy()`'s chaser branch): from the edge
## ring at ground level, no launch velocity (the homing accelerates them from
## rest), with the spawn-time speed and a bob phase drawn from the run's RNG —
## the phase draw keeps the stream order after the edge point's two draws
## (web: `speed: 2.3 + d * 1.6, phase: random() * 6.28`).
func _spawn_chaser() -> void:
	var origin := _edge_point()
	var chaser := CHASER_SCENE.instantiate() as Node3D
	chaser.despawned.connect(_on_enemy_despawned.bind(chaser))
	_enemies.append(chaser)
	add_child(chaser)
	chaser.global_position = Vector3(origin.x, 0.0, origin.z)
	chaser.speed = CHASER_SPEED_BASE + CHASER_SPEED_PER_D * Run.difficulty()
	chaser.phase = Run.rng.randf() * CHASER_PHASE_SCALE
	_spawn_poof(chaser.global_position, CHASER_POOF_COLOR)


## AÑO 3026's drones (web: `spawnEnemy()`'s drone branch): from the edge ring
## at hover altitude, with the initial fire delay, orbit direction and bob
## phase drawn from the run's RNG — the three draws keep the stream order
## after the edge point's two (web: `fire: 1.2 + random(), orbit:
## random() < 0.5 ? 1 : -1, phase: random() * 6.28`). The `shot` signal hands
## every fire back here (web: `fireBullet(e.mesh.position)`).
func _spawn_drone() -> void:
	var origin := _edge_point()
	var drone := DRONE_SCENE.instantiate() as Node3D
	drone.despawned.connect(_on_enemy_despawned.bind(drone))
	drone.shot.connect(_on_drone_shot)
	_enemies.append(drone)
	add_child(drone)
	drone.global_position = Vector3(origin.x, DRONE_HOVER_Y, origin.z)
	drone.fire = DRONE_FIRE_DELAY_BASE + Run.rng.randf()
	drone.orbit = 1 if Run.rng.randf() < 0.5 else -1
	drone.phase = Run.rng.randf() * DRONE_PHASE_SCALE
	_spawn_poof(drone.global_position, DRONE_POOF_COLOR)


## A drone fired (web: `fireBullet(e.mesh.position)`, called from the drone's
## update): the bullet launches from the drone's position at flight altitude.
## The web's shot cue (`sound(1200, 0.08, 'square', 300, 0.04)`) is deferred
## to ticket 10.
func _on_drone_shot(from: Vector3) -> void:
	_spawn_bullet(from)


## The drone bullet (web: `fireBullet()`): at the drone's xz, y = 1.1, aimed
## at the player's CURRENT position (xz, no spread — unlike the shuriken's
## spawn-time aim), speed `6 + 2.5·d` captured at the shot. No RNG draw — the
## direction is deterministic, like the web's.
func _spawn_bullet(from: Vector3) -> void:
	var bullet := BULLET_SCENE.instantiate() as Node3D
	bullet.despawned.connect(_on_bullet_despawned.bind(bullet))
	_bullets.append(bullet)
	add_child(bullet)
	bullet.global_position = Vector3(from.x, BULLET_Y, from.z)
	bullet.velocity = _aim_bullet_at_player(bullet.global_position)


## web: `fireBullet()`'s direction and speed — toward the player's CURRENT
## position (xz), normalized, scaled by `6 + 2.5·d`.
func _aim_bullet_at_player(from: Vector3) -> Vector3:
	var dir := Vector3.ZERO
	var player := Run.player_node()
	if player != null:
		dir = player.global_position - from
		dir.y = 0.0
		dir = dir.normalized()
	return dir * (BULLET_SPEED_BASE + BULLET_SPEED_PER_D * Run.difficulty())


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


func _on_bullet_despawned(bullet: Node3D) -> void:
	_bullets.erase(bullet)


## A fresh run (retry): clear the field — enemies AND bullets (web: `reset()`
## removes the bullet meshes alongside the enemies, without a burst) — and
## restart the grace period.
func _on_run_started() -> void:
	for enemy in _enemies:
		enemy.queue_free()
	_enemies.clear()
	for bullet in _bullets:
		bullet.queue_free()
	_bullets.clear()
	_spawn_timer = GRACE_SECONDS


## The timeline shift (web: `nextEra()`'s enemy loop): every current enemy
## dissolves with its era-colored 10/4 burst — the same burst its natural
## despawn fires — and every bullet in flight is cleared WITHOUT a burst (web:
## `for (const b of bullets) scene.remove(b.mesh);` — the ticket-06 note
## reserved this seam; the projectiles join it in ticket 07). The duplicates
## guard the `_enemies.erase()` / `_bullets.erase()` the `despawned` signals
## trigger synchronously.
func _on_era_changed(_era_index: int) -> void:
	for enemy in _enemies.duplicate():
		enemy.dissolve()
	for bullet in _bullets.duplicate():
		bullet.expire()


func _spawn_poof(at: Vector3, color: Color) -> void:
	Run.spawn_burst(self, at, color, SPAWN_POOF_COUNT, SPAWN_POOF_SPEED)