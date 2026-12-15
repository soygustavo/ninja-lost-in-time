# 05: Time slip (deslizamiento temporal)

**What to build:** The player's signature ability works: activating it slows the whole world to 30 % for 2.4 s, then an 8 s reload runs. The player moves at real speed — evasion is skill, not invulnerability — and a blue overlay + particle ring mark the activation.

**Blocked by:** 04 — First threat loop: spawner, shurikens, lives, game over.

**Status:** ready-for-agent

- [ ] Activation trigger (keyboard for now): 2.4 s duration, 8 s reload.
- [ ] `world_scale = 0.3` applied as a delta multiplier to enemies, projectiles and spawn timers only; the player uses real delta; no invulnerability is granted.
- [ ] Blue vignette/overlay + particle ring on activation.
- [ ] The slip state (active / reloading / ready) is exposed by the run state for the HUD ticket (09); verifiable now through the overlay and the slowed world.
- [ ] Verified in the editor: enemies visibly move at 30 % during the slip and return to full speed after the reload. Slip cues (pitch-down 980→120 Hz / pitch-up 180→760 Hz) arrive with the synthesized-audio ticket (10).

**Sources:** spec (Time slip module); handoff §1 (Deslizamiento temporal), F3.