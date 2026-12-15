# 03: Arena + ninja + movement

**What to build:** A player can run the arena: a fixed dark arena with orbiting vortex rings and ambient dust, an articulated ninja that moves at analog speed with run animation and damped orientation, framed by a fixed tilted camera. Verified in the editor with keyboard movement — touch arrives in ticket 11.

**Blocked by:** 01 — Scaffold + toolchain gate on the phone.

**Status:** done

- [x] Arena: square floor of half-width 9 units, border panels + emissive edges; 3 orbiting vortex point-rings on the ground (speeds +0.1 / −0.16 / +0.24; 110/80/50 points); ~130 rising ambient dust particles.
- [x] Ninja rig (~1.45 scale, ~3.2 u tall): capsule body, sphere head, torus headband + scarf (emissive), light visor, katana on the back, ribbons hanging from the headband.
- [x] Movement: analog 8.5 u/s on real delta, clamped to the arena (half-width minus 0.6); orientation toward the movement direction with damped wrap-around-angle; run bob `|sin(t·11)|·0.08`, opposite-phase legs `sin(t·12)·0.7` / arms `·0.55`, ribbons flutter with speed.
- [x] Keyboard input for development drives the ninja; fixed tilted camera frames the whole arena.
- [x] Fixed dark palette applied (background #1a1b26, foreground #a9b1d6, accent #7aa2f7). The light theme is NOT decided here — that question belongs to ticket 12.

**Sources:** spec (Player module, Atmosphere); handoff §1 (Mundo, Jugador), §3, F2.

## Resolution (2026-12-15)

Arena, rig, movement and camera built with every rule and coordinate copied 1:1 from the web
reference (`~/Games/vibes/chrono-ninja/index.html`, living source of truth); the throwaway
scaffold scene is replaced by the real `scenes/main.tscn`.

- **Scenes/scripts:** `scenes/main.tscn` (WorldEnvironment + Sun + Camera + instances of the two
  new scenes), `scenes/arena.tscn` + `scripts/arena.gd` (static floor/panel/edges/dust, ring
  transforms + orbit in code), `scenes/player.tscn` + `scripts/player.gd` (rig + movement +
  animation), `scripts/camera.gd` (fixed fit). `project.godot` gains the four `move_*` actions
  (arrows + WASD as physical keycodes) as the keyboard dev-input seam.
- **Arena:** 90×90 unshaded background floor; 19.5×19.5 panel (ARENA·2+1.5) at y=0.004; four
  emissive edge boxes (18.3×0.12×0.16 at y=0.06) on the ±9 borders; three MultiMesh point-rings
  (110/80/50 dots, radii 7.2/4.95/2.7, y=0.03) orbiting at +0.1/−0.16/+0.24 rad/s; GPUParticles3D
  dust: 130 motes in a box column spanning y 0..6.5 (±12 horizontal, centered y=3.25 — the web's
  motes start in [0,6] and recycle at 6.5), rising 0.1–0.22 u/s with `preprocess = 40` so the
  field is full from frame one. Floor and panel are unshaded flat palette colors (the web's
  `MeshBasicMaterial` equivalents); the edges are shaded emissive accent, matching the web's lit
  `MeshStandardMaterial` edge. The web's rise speeds are a deterministic per-mote set
  {0.1, 0.13, 0.16, 0.19, 0.22} (`i % 5`); the port uses a continuous 0.1–0.22 — same range,
  visually equivalent, and per-mote determinism would cost five particle systems.
- **Ninja:** every rig coordinate mirrored from the web `build()` (legs capsule r0.13 h0.56 at
  (∓0.17, 0.62, 0), arms r0.1 h0.52 at (∓0.48, 1.35, 0) tilted ±0.3 rad, body capsule r0.4 h1.35,
  head sphere r0.34, headband/scarf tori, visor box, ribbons on headband pivots, katana blade +
  hilt on the back); root scale 1.45 → rig top ≈ 3.18 u ("~3.2 u"). Limb and ribbon pivots are
  Node3D parents so the script swings them from hip/shoulder/headband like the web's translated
  geometries. Godot's torus lies in XZ by default, so the web's `rotation.x = π/2` is intentionally
  not ported. (Capsule heights are Godot total heights: the web's `CapsuleGeometry(r, length)`
  totals are length + 2r — 0.56 legs, 0.52 arms, 1.35 body.)
- **Movement/animation:** `_physics_process` on the real delta at 8.5 u/s (player is never scaled
  by time slip), clamped to ±(9−0.6), orientation damped (λ=14) toward `atan2` of the input with
  wrap-around the short way over ±π; `_process` run bob `|sin(t·11)|·0.08` (settles to 0 when idle,
  λ=10), legs `sin(t·12)·0.7` / arms `·0.55` in opposite phase, ribbons fluttering with a
  speed-weighted swing. `_input_vector()` is the single input seam — the ticket-11 joystick plugs
  in with the same analog 0..1 axes.
- **Camera:** `scripts/camera.gd` ports the web `fitCamera` (20×20 framed area, tilt 1.05 rad,
  margin 0.95, vertical fov 50, 40-step binary search on distance via `unproject_position`),
  refits on viewport resize only — static during play, framing the whole arena. The script is the
  single owner of `fov` and `current` (the scene node sets only `near`/`far`), so the two can't
  silently diverge.
- **Palette:** fixed dark palette written as linear-space literals with comments (three.js 0.180
  color management mixes hex colors in linear space, so `mix(bg,fg,0.06)` etc. are ported as
  linear lerps); environment background #1a1b26, tonemap LINEAR (= the web's `NoToneMapping`),
  ambient from a color source at 0.9 — the web dark theme's `HemisphereLight` intensity (0.7 is
  the LIGHT theme's, which is not decided yet), glow deliberately off (ticket 12), sun shadows off
  this ticket (mobile budget; the flat unshaded floor matches the reference exactly — revisit in
  12). The palette literals are hand-copied across the three scene files; when ticket 12 decides
  the light theme they get hoisted into shared materials/constants instead of retyped.
- **Deferred from the web reference (recorded so nothing gets lost):** the arena `GridHelper`
  (muted, opacity 0.5, y=0.012) and `Fog(background, 30, 70)` are not ported — the grid is not in
  any ticket checklist or the handoff's Mundo section, and the fog is invisible here because the
  floor color equals the background color. If the polish pass (ticket 12) wants full visual
  parity with the web, the grid is the one visible gap.
- **Verification:** headless import clean; a 73-assertion scripted check (run windowed) covers
  input map, environment/sun/camera framing, arena geometry, ring point transforms + orbit rates,
  dust config, rig dimensions and materials, clamp/orientation/diagonal-normalization/idle/bob/
  limb-phase/ribbon/swing amplitudes, the ±π wrap, and a keyboard end-to-end run in the main scene
  — all passing. The checker was a throwaway script, deleted after passing (ticket-02 precedent:
  the repo's scenes and the published web reference are the only copies). Two engine facts settled
  while probing: headless MultiMesh instance readback returns zeros (dummy renderer), so ring
  checks must run windowed; and mesh/material properties store float32, so assertions use
  tolerances. The code-review fixes (arm height, dust column, ambient, edge-material claim) were
  re-checked against the web source lines they cite before committing.
- **Observation for ticket 13:** on this desktop the compositor (Hyprland) captures Godot 3D
  surfaces with a color-management shift — non-emissive surfaces read darker than authored in
  window screenshots, on both X11 and Wayland drivers — while viewport readback returns the exact
  authored linear values (unshaded 0.5-gray albedo reads 0.502). Scene data is therefore verified
  correct at the source; on-device palette parity is part of the ticket-13 device pass.