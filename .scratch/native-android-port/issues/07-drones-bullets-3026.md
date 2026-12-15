# 07: AÑO 3026 — drones + bullets

**What to build:** The final era's threat: orbiting drones keep a distance band, strafe laterally and fire emissive orange bullets at the player. The era cycle completes across all three eras.

**Blocked by:** 06 — Era rotation + EDÔ SOMBRÍO specters.

**Status:** ready-for-agent

- [ ] Drones: octahedron + emissive ring; float at y ≈ 1.7 ± 0.15; distance band 5–8 u (>8 approach at 3.2 u/s, <5 retreat at 2.6, always lateral orbit ±2.2); fire every `2.1 − 0.8·d + rand·0.6` s when within 13 u; 20 s life; `world_scale`-aware.
- [ ] Bullets: emissive orange sphere, speed `6 + 2.5·d`, y = 1.1, 5 s life; `world_scale`-aware; xz hit < 0.42 and the bullet is destroyed on hit.
- [ ] Era cycle now completes: feudal → edo → 3026 → feudal.
- [ ] Drone shot cue deferred to ticket 10.

**Sources:** spec (Enemies — drones); handoff §1 (AÑO 3026), F3.