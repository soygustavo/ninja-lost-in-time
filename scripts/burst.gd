extends GPUParticles3D
## One-shot particle burst (ticket 04) — port of the web reference's
## `burst()`: `count` points launched outward and upward from `at` (offset
## +0.4 y, like the web pool), arcing under gravity 6 u/s² with drag, then
## gone.
##
## The web shares one 300-point pool across every burst; ticket 12 gives this
## node the same reuse — Run's pool (run.gd `spawn_burst`) keeps fired nodes
## and re-fires them through `restart()` instead of instantiate/free per
## event.
##
## Two small simplifications vs the web pool: the web varies each particle's
## brightness (0.75..1.25× the color) which GPUParticles3D has no per-particle
## knob for, so bursts are flat-colored; and the web's drag is horizontal-only
## while Godot's friction-mode damping slows all axes — the arcs read the same.

const LIFETIME := 0.65 ## web: 0.45 + random·0.4, mean 0.65.
const LIFETIME_RANDOMNESS := 0.3077 ## ±0.2 around 0.65 → the web's 0.45..0.85.
const GRAVITY := -6.0 ## web: `pVel.y -= 6 * dt`.
const DAMPING := 1.5 ## web: horizontal velocity *= 1 − 1.5·dt (friction-mode damping).
const POINT_SIZE := 0.16 ## web burst PointsMaterial size.
const EMISSION_RADIUS := 0.12 ## the web emits exactly at pos; a hair of radius keeps it from being one point.
const SPREAD_DEGREES := 80.0 ## outward fan around +Y (web: random horizontal angle + upward bias).


## Fires one burst: `count` particles of `color` fly outward and upward from
## `at`, scaled by `speed`. `done`, when given, is called once the burst is
## over — Run's pool passes its recycle callback; standalone use (no callback)
## frees the node, as before.
func fire(at: Vector3, color: Color, count: int, speed: float, done := Callable()) -> void:
	var ppm := ParticleProcessMaterial.new()
	ppm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	ppm.emission_sphere_radius = EMISSION_RADIUS
	ppm.direction = Vector3.UP
	ppm.spread = SPREAD_DEGREES
	ppm.initial_velocity_min = speed * 0.35 ## web: r = speed · (0.35 + random·0.65).
	ppm.initial_velocity_max = speed
	ppm.gravity = Vector3(0.0, GRAVITY, 0.0)
	ppm.set_param(ParticleProcessMaterial.PARAM_DAMPING, Vector2(DAMPING, DAMPING))
	ppm.particle_flag_damping_as_friction = true ## multiplicative drag, like the web's.
	ppm.lifetime_randomness = LIFETIME_RANDOMNESS
	ppm.color = Color(color.r, color.g, color.b, 0.95) ## web opacity 0.95.
	process_material = ppm
	if draw_pass_1 == null:
		var mesh := SphereMesh.new()
		mesh.radius = POINT_SIZE * 0.5
		mesh.height = POINT_SIZE
		mesh.radial_segments = 6
		mesh.rings = 4
		# The process material's `color` only reaches the screen if the draw-pass
		# material reads the particle vertex color (docs: "color multiplies the
		# particle mesh's vertex colors … vertex_color_use_as_albedo must be
		# true"). Unshaded + alpha match the web's unlit, 0.95-opacity points.
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.shading_mode = StandardMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = StandardMaterial3D.TRANSPARENCY_ALPHA
		mesh.surface_set_material(0, mat)
		draw_pass_1 = mesh
	one_shot = true
	amount = count
	lifetime = LIFETIME
	global_position = at + Vector3(0.0, 0.4, 0.0)
	# A fresh emission every fire: `restart()` re-initialises the one-shot
	# simulation regardless of its ended state (the engine's `emitting`/
	# `active` bookkeeping outlives the particles — 4.7.2
	# gpu_particles_3d.cpp keeps `active` true for 2× lifetime), so pooled
	# nodes re-fire cleanly.
	restart()
	# Once the longest-lived particle (0.85 s) is gone, plus margin: hand the
	# node back to the pool, or free it when fired standalone.
	var timer := get_tree().create_timer(LIFETIME * (1.0 + LIFETIME_RANDOMNESS) + 0.25)
	if done.is_valid():
		timer.timeout.connect(done)
	else:
		timer.timeout.connect(queue_free)