# 06: Era rotation + EDÔ SOMBRÍO specters

**What to build:** The story unfolds: every 22 s the timeline shifts — current enemies and projectiles dissolve with bursts and an announcement signs the new era — and EDÔ SOMBRÍO adds homing samurai specters that accelerate toward the player.

**Blocked by:** 05 — Time slip.

**Status:** ready-for-agent

- [ ] Era rotation every 22 s cycles the eras implemented so far (ÉPOCA FEUDAL → EDÔ SOMBRÍO → back; AÑO 3026 completes the cycle in ticket 07).
- [ ] On each shift: current enemies and projectiles dissolve with bursts, and the announcement sign "LA LÍNEA TEMPORAL CAMBIA · <name>" appears.
- [ ] EDÔ specters: cone + head + hat rig; accelerating homing via velocity lerp `min(1, wdt·2.5)`; speed `2.3 + 1.6·d`; bob; 15 s life; multiply their physics delta by `world_scale` like every enemy.
- [ ] Era chord cue (330/415/494→622 Hz) deferred to ticket 10.

**Sources:** spec (Enemies, Era rotation); handoff §1 (EDÔ SOMBRÍO, Éras), F3.