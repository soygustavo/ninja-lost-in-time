extends Node3D
## Bullet — the AÑO 3026 drone projectile (ticket 07); the web reference builds
## it in `fireBullet()`.
##
## Rules copied 1:1 from the web reference (`fireBullet()` + `updateBullets()`):
## straight flight at constant velocity (xz only — y stays at the launch
## altitude the spawner sets, 1.1), aimed at the player's CURRENT position with
## no spread, speed `6 + 2.5·d` captured at the shot; 5 s life; despawns beyond
## ±(ARENA + 3) WITHOUT a burst; an xz-only squared distance < 0.42 against the
## ninja destroys the bullet with an orange 10/4 burst and calls `Run.hurt()` —
## but only while the ninja is vulnerable (web: `invincible <= 0 &&`), so a
## bullet passes through a blinking ninja instead of dying on it. Every delta
## is multiplied by `Run.world_scale` — the time-slip anchor (ticket 05) scales
## enemies, projectiles and spawn timers, never the player.
##
## Bullets are NOT enemies (web: a separate `bullets` array): they don't count
## toward the spawner's 14-enemy cap, and the era shift clears them WITHOUT a
## burst (web: `nextEra()` removes the bullet meshes silently). The spawner
## connects `despawned` to drop the bullet from its count. The web's shot cue
## (`sound(1200, 0.08, 'square', 300, 0.04)` in `fireBullet()`) is deferred to
## ticket 10.

const ARENA_HALF := 9.0 ## Arena half-width (`ARENA` in the web reference).
const DESPAWN_LIMIT := ARENA_HALF + 3.0 ## Bullets despawn beyond ±(ARENA + 3) (web: updateBullets — one tighter than the enemies' +4).
const LIFE_SECONDS := 5.0 ## Life 5, decremented in scaled seconds (web: `life: 5`).
const HIT_DISTANCE_SQUARED := 0.42 ## xz-only hit: dx² + dz² < 0.42 (web, r ≈ 0.65).

## Hit-burst color: PALETTE.orange #eb927b, linear (web: `burst(b.mesh.position, PALETTE.orange, 10, 4)`).
const HIT_COLOR := Color(0.8308, 0.2874, 0.1981)
const HIT_COUNT := 10 ## web: the 10 in that same burst() call.
const HIT_SPEED := 4.0 ## web: the 4 in that same burst() call.

## Emitted right before this bullet frees itself; the spawner removes it from
## its bullet count.
signal despawned

## Set by the spawner before the node enters the tree (world u/s, xz).
var velocity := Vector3.ZERO
var life := LIFE_SECONDS


func _physics_process(delta: float) -> void:
	if Run.state != Run.State.PLAYING:
		return
	var wdt := delta * Run.world_scale
	position += velocity * wdt
	life -= wdt
	# Life expiry and the arena edge remove the bullet WITHOUT a burst (web:
	# `if (b.life <= 0 || ...edge...) b.dead = true;` — the burst only fires on
	# the hit path below).
	if life <= 0.0 or absf(position.x) > DESPAWN_LIMIT or absf(position.z) > DESPAWN_LIMIT:
		expire()
		return
	# Hit damage — only while vulnerable (web: `invincible <= 0 &&`): a bullet
	# reaching a blinking ninja passes through instead of being consumed, and
	# only the first hit lands (Run.hurt() guards the rest).
	if Run.invincible > 0.0:
		return
	var player := Run.player_node()
	if player == null:
		return
	var dx := position.x - player.position.x
	var dz := position.z - player.position.z
	if dx * dx + dz * dz < HIT_DISTANCE_SQUARED:
		Run.spawn_burst(get_parent(), global_position, HIT_COLOR, HIT_COUNT, HIT_SPEED)
		Run.hurt()
		expire()


## Expires this bullet silently (web: every removal path EXCEPT the hit — life
## expiry, the arena edge, and the era shift — removes the mesh without a
## burst), then hand back to the spawner and free. The hit burst is added to
## THIS node's parent (the spawner), never to this node — a child would die
## with the bullet. Public so the spawner can clear the field on an era shift
## (web: `nextEra()` removes the bullet meshes without bursting them).
func expire() -> void:
	despawned.emit()
	queue_free()