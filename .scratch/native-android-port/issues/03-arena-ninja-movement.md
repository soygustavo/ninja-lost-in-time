# 03: Arena + ninja + movement

**What to build:** A player can run the arena: a fixed dark arena with orbiting vortex rings and ambient dust, an articulated ninja that moves at analog speed with run animation and damped orientation, framed by a fixed tilted camera. Verified in the editor with keyboard movement — touch arrives in ticket 11.

**Blocked by:** 01 — Scaffold + toolchain gate on the phone.

**Status:** ready-for-agent

- [ ] Arena: square floor of half-width 9 units, border panels + emissive edges; 3 orbiting vortex point-rings on the ground (speeds +0.1 / −0.16 / +0.24; 110/80/50 points); ~130 rising ambient dust particles.
- [ ] Ninja rig (~1.45 scale, ~3.2 u tall): capsule body, sphere head, torus headband + scarf (emissive), light visor, katana on the back, ribbons hanging from the headband.
- [ ] Movement: analog 8.5 u/s on real delta, clamped to the arena (half-width minus 0.6); orientation toward the movement direction with damped wrap-around-angle; run bob `|sin(t·11)|·0.08`, opposite-phase legs `sin(t·12)·0.7` / arms `·0.55`, ribbons flutter with speed.
- [ ] Keyboard input for development drives the ninja; fixed tilted camera frames the whole arena.
- [ ] Fixed dark palette applied (background #1a1b26, foreground #a9b1d6, accent #7aa2f7). The light theme is NOT decided here — that question belongs to ticket 12.

**Sources:** spec (Player module, Atmosphere); handoff §1 (Mundo, Jugador), §3, F2.