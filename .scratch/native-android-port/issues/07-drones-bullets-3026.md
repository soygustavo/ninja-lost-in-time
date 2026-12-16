# 07: AÑO 3026 — drones + bullets

**What to build:** The final era's threat: orbiting drones keep a distance band, strafe laterally and fire emissive orange bullets at the player. The era cycle completes across all three eras.

**Blocked by:** 06 — Era rotation + EDÔ SOMBRÍO specters.

**Status:** done

- [x] Drones: octahedron + emissive ring; float at y ≈ 1.7 ± 0.15; distance band 5–8 u (>8 approach at 3.2 u/s, <5 retreat at 2.6, always lateral orbit ±2.2); fire every `2.1 − 0.8·d + rand·0.6` s when within 13 u; 20 s life; `world_scale`-aware.
- [x] Bullets: emissive orange sphere, speed `6 + 2.5·d`, y = 1.1, 5 s life; `world_scale`-aware; xz hit < 0.42 and the bullet is destroyed on hit.
- [x] Era cycle now completes: feudal → edo → 3026 → feudal.
- [x] Drone shot cue deferred to ticket 10.

**Sources:** spec (Enemies — drones); handoff §1 (AÑO 3026), F3.

## Resolution (2026-12-16)

AÑO 3026's threats are built with every rule copied 1:1 from the web reference
(`~/Games/vibes/chrono-ninja/index.html`, living source of truth) and verified
with a throwaway 198-assertion checker driving the real scene plus windowed
screenshots (both deleted after passing — ticket-03/04/05/06 precedent).

- **Scenes/scripts:** `scripts/drone.gd` + `scenes/drone.tscn` (the drone),
  `scripts/bullet.gd` + `scenes/bullet.tscn` (the projectile),
  `scripts/spawner.gd` (drone spawn, bullet launch and clears), `scripts/run.gd`
  (the era cycle completes).
- **Drone:** octahedron core + horizontal emissive ring rig. Godot has no
  octahedron primitive — the web's `OctahedronGeometry(0.36)` maps to two
  square pyramids (`CylinderMesh`, `radial_segments` 4, one radius 0) joined
  base-to-base at ±0.18; a probe settled that a 4-segment Godot cylinder puts
  its square's corners on the ±x/±z axes, so the six vertices land exactly on
  the web's `(±0.36,0,0),(0,±0.36,0),(0,0,±0.36)`. The ring is
  `TorusGeometry(0.58, 0.05, 8, 28)` → inner/outer 0.53/0.63 with rings 28 /
  `ring_segments` 8 (the player-headband mapping), unrotated because Godot's
  torus lies in XZ (ticket-03 note). Behavior: 5–8 u band (>8 approach 3.2,
  <5 retreat 2.6, always the lateral strafe ±2.2 with the spawn-time `orbit`
  sign); hover `1.7 + sin(elapsed·3 + phase)·0.15` and the core pulse ± 8 % on
  the run's REAL clock (a slip slows the flight, not the hover — asserted);
  spin 1.5 rad/s scaled; fire within 13 u every `2.1 − 0.8·d + rand·0.6` s,
  the timer draining out of range so an arriving drone fires at once (asserted
  both directions, on the web's pre-move distance); 20 s life; despawn beyond
  ±(ARENA + 4); contact `dx²+dz² < 0.8` costs a life but the drone SURVIVES
  (web: only the shuriken dies); every delta × `Run.world_scale` (asserted
  mid-slip through the real slip path). Spawn captures
  `fire = 1.2 + rand`, `orbit = rand < 0.5 ? ±1`, `phase = rand·6.28` from the
  run RNG in web stream order after the edge draws (seeded reproduction
  asserted); spawn poof cyan 8/3, dissolve cyan 10/4.
- **Bullets:** emissive orange sphere (r 0.16) at y = 1.1, aimed at the
  player's CURRENT position with no spread, speed `6 + 2.5·d` captured at the
  shot, 5 s life, world_scale-scaled flight; xz hit < 0.42 destroys the bullet
  with an orange 10/4 burst + `Run.hurt()` (the hurt's red burst joins — the
  web fires both); passes through a blinking ninja instead of dying on it
  (web: `invincible <= 0 &&`); silent on life expiry and the ±(ARENA + 3)
  edge — one tighter than the enemies' +4. Tracked by the spawner apart from
  the 14-enemy cap; the era shift clears them WITHOUT a burst (web:
  `nextEra()` — the seam ticket 06 reserved for this ticket) and retry clears
  them too.
- **Era cycle:** `Run.ERAS` gains AÑO 3026 (drone) — feudal → edo → 3026 →
  feudal, asserted across three shifts with the banner signing each name.
- **Deferred:** the drone shot cue (`sound(1200, 0.08, 'square', 300, 0.04)`)
  to ticket 10, noted at the `shot` signal and `_on_drone_shot()`.
- **Verification:** headless import clean; the 198-assertion checker drove the
  real scene — era table + three-shift cycle with banners, drone spawn (edge
  ring, altitude, captured params, seeded determinism, cyan poof),
  band/strafe/orbit-flip/diagonal movement, hover/spin/pulse formulas on the
  real clock, world_scale at 30 %, fire range + interval reset + out-of-range
  drain, life expiry + edge despawn + contact survival, bullet flight/y-lock/
  speed/aim, hit (orange + red bursts, life, invulnerability), invuln
  pass-through, silent life/edge despawns, era-shift dissolve-vs-silent clear,
  retry clear + node frees, shuriken/chaser regressions, the 14-enemy cap in
  the drone era, and the rig/material scene data (octahedron vertices, torus
  mapping, linear-space colors, emission energies) — 198/198, then deleted.
  Windowed screenshots: the drone rig + orange bullet over the arena, and the
  AÑO 3026 shift sign with the cyan dissolve poof.
- **Code-review pass:** both axes clean — no hard violations, no missing
  requirements, no scope creep. The spawn/aim shape duplication stays inline
  per the repo's own precedent (ticket 04: inline until a third earns the
  helper; the per-kind RNG captures differ enough that a generic spawn hook
  would be speculative generality).