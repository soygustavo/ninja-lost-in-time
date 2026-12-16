extends Node3D
## Fragmento — a time fragment (ticket 08), the scoring goal beyond surviving.
##
## Rules copied 1:1 from the web reference (`spawnShard()`, `updateShards()`
## and `draw()`'s shard loop): an octahedral cyan crystal hovering at
## y = 0.9 ± 0.15, spinning 2.2 rad/s, 9 s life, blinking in ~8 Hz ticks
## during the last 2 s of its life, picked up at xz distance < ~1.05
## (squared < 1.1). The life and the pickup window tick on REAL delta — the
## web runs `updateShards(dt)` on the real clock, so a time slip slows enemies
## and spawn timers but never extends a fragment. Life expiry is silent: the
## fragment just fades from this timeline (web: the mesh leaves the scene, no
## burst).
##
## Pickup is the same manual xz squared-distance check the enemies use
## (docs/03), not an `Area3D` — the web runs the same `dx*dx + dz*dz < 1.1`
## test, and the ninja is a plain Node3D with no physics body for an Area3D
## to monitor anyway.
##
## On pickup the fragment fires the cyan 16/4.5 burst at its spot (web:
## `burst(s.mesh.position, PALETTE.cyan, 16, 4.5)`) and hands the streak-
## scaled scoring to `Run.collect_fragment()` (web: `shardsTaken++`, the 4 s
## streak window, `40 + 15·min(streak, 8)`). Ticket 10's audio: the spawn
## shimmer plays at the spawner's spawn site (web: `spawnShard()`), and the
## two-note streak tone (`620·(1+min(streak,8)·0.12)`) rides the run's
## `fragment_collected` signal into the audio autoload (web:
## `updateShards()`'s pickup branch).
##
## Launch parameters (position, phase) are drawn by the spawner from the run's
## seeded RNG; this script owns the life, the pickup check and the dance.

const LIFE_SECONDS := 9.0 ## Life 9 (web: `shards.push({ ..., life: 9, ... })`), real delta.
const BLINK_LIFE := 2.0 ## Blinks during the last 2 s (web: `s.life > 2 || ...`).
const BLINK_HZ := 8.0 ## Blink rate (web: `Math.floor(animTime * 8) % 2`).
const PICKUP_DISTANCE_SQUARED := 1.1 ## xz pickup: dx² + dz² < 1.1 (web, r ≈ 1.05 — the "~1.05").
const BASE_Y := 0.9 ## Hover base height (web: `m.position.set(x, 0.9, z)`).
const SPIN_RADS := 2.2 ## Spin about Y on the real clock (web draw(): `rotation.y += dt * 2.2`).
const BOB_AMPLITUDE := 0.15 ## Bob amplitude (web draw(): `* 0.15`).
const BOB_RATE := 2.5 ## Bob angular rate (web draw(): `sin(animTime * 2.5 + s.phase)`).

## Pickup burst: cyan #449dab in linear space (docs/01-rules.md palette) —
## the same cyan the drone ring carries (web: `burst(..., PALETTE.cyan, 16, 4.5)`).
const PICKUP_BURST_COLOR := Color(0.0578, 0.3372, 0.4072)
const PICKUP_BURST_COUNT := 16 ## web: the 16 in that burst() call.
const PICKUP_BURST_SPEED := 4.5 ## web: the 4.5 in that same burst() call.

## Emitted right before this fragment frees itself; the spawner removes it
## from the field count (same shape as the enemies' `despawned`).
signal despawned

## Set by the spawner before the node enters the tree.
var life := LIFE_SECONDS
var phase := 0.0 ## Bob/spin phase offset, drawn from the run's RNG (web: `phase: random() * 6.28`).
## The fragment's own animation clock (web: the global `animTime` of `draw()`;
## a per-node clock with the random phase reads identically and is never reset,
## like the player's).
var _anim_time := 0.0


func _physics_process(delta: float) -> void:
	if Run.state != Run.State.PLAYING:
		return
	# The life ticks on REAL delta (web: `updateShards(dt)` — the slip slows
	# enemies and spawn timers, never the fragments' clock).
	life -= delta
	if _try_pickup():
		return
	if life <= 0.0:
		despawned.emit()
		queue_free()


func _process(delta: float) -> void:
	_anim_time += delta
	rotation.y += SPIN_RADS * delta
	position.y = BASE_Y + sin(_anim_time * BOB_RATE + phase) * BOB_AMPLITUDE
	# Blink before fading from this timeline (web draw():
	# `s.mesh.visible = s.life > 2 || Math.floor(animTime * 8) % 2 === 0`).
	visible = life > BLINK_LIFE or int(_anim_time * BLINK_HZ) % 2 == 0


## The pickup check (web: `updateShards()`'s distance branch): xz-only against
## the run's ninja. On a hit: the cyan burst at the fragment's spot, the
## streak-scaled scoring via the run, then hand back to the spawner and free.
## The burst goes to THIS node's parent (the spawner), never to this node — a
## child would die with the fragment.
func _try_pickup() -> bool:
	var player := Run.player_node()
	if player == null:
		return false
	var dx := position.x - player.position.x
	var dz := position.z - player.position.z
	if dx * dx + dz * dz >= PICKUP_DISTANCE_SQUARED:
		return false
	Run.spawn_burst(get_parent(), global_position, PICKUP_BURST_COLOR, PICKUP_BURST_COUNT, PICKUP_BURST_SPEED)
	Run.collect_fragment()
	despawned.emit()
	queue_free()
	return true