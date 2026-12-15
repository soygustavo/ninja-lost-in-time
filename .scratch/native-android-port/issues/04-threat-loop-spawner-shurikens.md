# 04: First threat loop — spawner, shurikens, lives, game over

**What to build:** A complete dodge-or-die loop: shurikens spawn from the arena edges toward the player on a difficulty curve, hits cost lives with blinking invulnerability and feedback, and at zero lives the game-over screen tells the player how long they survived and offers a retry. All spawns draw from a seeded run RNG so runs are reproducible for testing.

**Blocked by:** 03 — Arena + ninja + movement.

**Status:** ready-for-agent

- [ ] Run-state autoload: state machine (title/playing/paused/over), elapsed time, seeded RNG — every spawn draws from the run's RNG; optional `--seed=N` command line makes runs reproducible.
- [ ] Spawner: difficulty `d = min(1, elapsed/100)`; spawn interval `lerp(1.5, 0.55, d)`; 2.2 s opening grace; simultaneous-enemy cap 14; despawn beyond arena + 4.
- [ ] Shurikens: straight flight from an edge toward the spawn-time player position; spread `(random−0.5)·(0.9 − 0.4·min(1, elapsed/30))` rad; speed `(4.8 + 2.7·d)·(0.75 + 0.25·min(1, elapsed/25))`; y = 0.9; 16 rad/s spin; 12 s life.
- [ ] Damage: xz-only hit distance < 0.8 destroys the shuriken, −1 life, 1.6 s blinking invulnerability (~16 Hz ticks), camera shake 0.5, red burst.
- [ ] At 0 lives: game-over screen "EL TIEMPO TE ATRAPÓ" with survival time and a retry that restarts the run. (The full screen suite arrives in ticket 09.)

**Sources:** spec (Spawner, Enemies, Damage); handoff §1 (ÉPOCA FEUDAL, Dificultad y spawns, Vidas y daño), F3.