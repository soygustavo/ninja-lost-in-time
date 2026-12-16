extends Node3D
## Shuriken — the ÉPOCA FEUDAL threat (ticket 04).
##
## Rules copied 1:1 from the web reference (`spawnEnemy()` + `updateEnemies()`):
## straight flight at constant velocity toward the player position at spawn
## time, y = 0.9, 16 rad/s spin about Y, 12 s life; despawns beyond the arena
## (±(ARENA + 4)); contact is an xz-only squared distance < 0.8 that destroys
## the shuriken and calls `Run.hurt()`. Every delta is multiplied by
## `Run.world_scale` — the time-slip anchor (ticket 05) scales enemies,
## projectiles and spawn timers, never the player.
##
## Launch parameters (position, velocity) are computed by the spawner from the
## run's seeded RNG; this script owns only the flight, the despawn rules and
## the contact check. The spawner connects `despawned` to drop the enemy from
## its count, and this node frees itself.

const ARENA_HALF := 9.0 ## Arena half-width (`ARENA` in the web reference).
const DESPAWN_LIMIT := ARENA_HALF + 4.0 ## Despawn beyond ±(ARENA + 4) (web: updateEnemies).
const LIFE_SECONDS := 12.0 ## Life 12, decremented in scaled seconds (web: `life: 12`).
const SPIN_RADS := 16.0 ## Spin about Y (web: `rotation.y += wdt * 16`).
const HIT_DISTANCE_SQUARED := 0.8 ## xz-only contact: dx² + dz² < 0.8 (web, r ≈ 0.89).

## Poof color: eraColor(shuriken) = foreground #a9b1d6, linear (web: burst on
## spawn/despawn/contact uses the era color; shurikens are foreground).
const POOF_COLOR := Color(0.3967, 0.4397, 0.6724)
const POOF_COUNT := 10 ## web: burst(..., 10, 4) on despawn and on contact.
const POOF_SPEED := 4.0 ## web: the 4 in that same burst() call.

## Emitted right before this enemy frees itself; the spawner removes it from
## its simultaneous-enemy count.
signal despawned

## Set by the spawner before the node enters the tree (world u/s).
var velocity := Vector3.ZERO
var life := LIFE_SECONDS


func _physics_process(delta: float) -> void:
	if Run.state != Run.State.PLAYING:
		return
	var wdt := delta * Run.world_scale
	life -= wdt
	position += velocity * wdt
	rotation.y += SPIN_RADS * wdt
	if life <= 0.0 or absf(position.x) > DESPAWN_LIMIT or absf(position.z) > DESPAWN_LIMIT:
		dissolve()
		return
	# Contact damage — only while vulnerable (web: the contact loop runs only
	# when `invincible <= 0`), and only against the run's ninja.
	if Run.invincible > 0.0:
		return
	var player := Run.player_node()
	if player == null:
		return
	var dx := position.x - player.position.x
	var dz := position.z - player.position.z
	if dx * dx + dz * dz < HIT_DISTANCE_SQUARED:
		dissolve()
		Run.hurt()


## Dissolves this enemy: the era-colored 10/4 poof (web: the burst every
## removal path fires — life expiry, the arena edge, contact, and the era
## shift), then hand back to the spawner and free. The burst is added to THIS
## node's parent (the spawner), never to this node — a child would die with
## the shuriken. Public so the spawner can dissolve the whole field on an era
## shift (web: `nextEra()` bursts every enemy in its era color).
func dissolve() -> void:
	Run.spawn_burst(get_parent(), global_position, POOF_COLOR, POOF_COUNT, POOF_SPEED)
	despawned.emit()
	queue_free()