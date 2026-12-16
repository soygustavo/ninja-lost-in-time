# 03 — Godot implementation map

> Split from the handoff doc §3 into English per ticket 01. Module names and seams here are the
> stable anchors later tickets build on; the powerups handoff (ticket 16) depends on them staying
> intact.

- **Autoload `run.gd`**: run state (title/playing/paused/over), score, best
  (`ConfigFile` `user://chrono-ninja.cfg`), `elapsed`, era, `world_scale`, seeded RNG
  (`RandomNumberGenerator`; optional seed via command line `--seed=N` for tests).
- **`player.gd`**: movement with real delta; reads the input vector from the touch control or the
  keyboard.
- **Enemies as scenes** — a plain `Node3D` + script: `shuriken.gd`, `chaser.gd`, `drone.gd`,
  `bullet.gd`. Contact is a manual xz squared-distance check against the player using the
  threshold in [01-rules.md](01-rules.md)'s collision table (shuriken: `dx²+dz² < 0.8`), **not**
  `Area3D` monitoring — the web reference runs the same distance test, and `Area3D` couldn't express
  a squared threshold without a manual check anyway. All multiply their delta by `run.world_scale`
  in `_physics_process`.
- **`spawner.gd`**: spawn and fragment timers per the formulas in [01-rules.md](01-rules.md);
  spawns at the edges; cap of 14.
- **`pickup.gd` (fragment)**: `Area3D`, life, blinking, streak and scoring via `run.gd`.
- **HUD `Control` on a `CanvasLayer`**: life rhombs (`Polygon2D`), score, era, slip meter.
- **Screens** as `Control` panels (title/pause/end/help) with the texts of
  [01-rules.md](01-rules.md).
- **Vortex**: 3 point-rings on the ground orbiting (speeds +0.1, −0.16, +0.24; 110/80/50 points)
  with `MultiMeshInstance3D` or `GPUParticles3D`; ambient dust (`GPUParticles3D`, ~130 rising
  particles).
- **Particle bursts**: a pool of reusable one-shot `GPUParticles3D` (one per event).
- **Audio**: synthesize at startup in GDScript (`AudioStreamWAV` filling PCM) the cues of
  [01-rules.md](01-rules.md) (pickup with streak tone, hit, slip down/up, era chord, drone shot,
  fragment shimmer). No external files: self-contained project.
- **Bloom**: `WorldEnvironment` with glow tuned (high threshold ~0.78, strength ~0.6) so only
  emissives bloom.
- **RNG**: every spawn uses the run's RNG (determinism for seeded tests).