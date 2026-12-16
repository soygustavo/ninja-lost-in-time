# 04: First threat loop — spawner, shurikens, lives, game over

**What to build:** A complete dodge-or-die loop: shurikens spawn from the arena edges toward the player on a difficulty curve, hits cost lives with blinking invulnerability and feedback, and at zero lives the game-over screen tells the player how long they survived and offers a retry. All spawns draw from a seeded run RNG so runs are reproducible for testing.

**Blocked by:** 03 — Arena + ninja + movement.

**Status:** done

- [x] Run-state autoload: state machine (title/playing/paused/over), elapsed time, seeded RNG — every spawn draws from the run's RNG; optional `--seed=N` command line makes runs reproducible.
- [x] Spawner: difficulty `d = min(1, elapsed/100)`; spawn interval `lerp(1.5, 0.55, d)`; 2.2 s opening grace; simultaneous-enemy cap 14; despawn beyond arena + 4.
- [x] Shurikens: straight flight from an edge toward the spawn-time player position; spread `(random−0.5)·(0.9 − 0.4·min(1, elapsed/30))` rad; speed `(4.8 + 2.7·d)·(0.75 + 0.25·min(1, elapsed/25))`; y = 0.9; 16 rad/s spin; 12 s life.
- [x] Damage: xz-only hit distance < 0.8 destroys the shuriken, −1 life, 1.6 s blinking invulnerability (~16 Hz ticks), camera shake 0.5, red burst.
- [x] At 0 lives: game-over screen "EL TIEMPO TE ATRAPÓ" with survival time and a retry that restarts the run. (The full screen suite arrives in ticket 09.)

**Sources:** spec (Spawner, Enemies, Damage); handoff §1 (ÉPOCA FEUDAL, Dificultad y spawns, Vidas y daño), F3.

## Resolution (2026-12-15)

The full dodge-or-die loop is built with every formula and constant copied 1:1 from the web
reference (`~/Games/vibes/chrono-ninja/index.html`, living source of truth). A throwaway
scripted checker (88 assertions) and windowed screenshots verified it; both were deleted after
passing (ticket-03 precedent).

- **Scenes/scripts:** `scripts/run.gd` (new autoload `Run` — the run's brain), `scripts/spawner.gd`
  + (spawns shurikens), `scripts/shuriken.gd` + `scenes/shuriken.tscn` (the threat),
  `scripts/burst.gd` + `scenes/burst.tscn` (one-shot particle burst), `scripts/game_over.gd` +
  `scenes/game_over.tscn` (minimal loss screen). `scripts/player.gd` gains the group tag, the
  PLAYING movement gate, the invulnerability blink and the run-reset; `scripts/camera.gd` gains the
  hit shake; `scenes/main.tscn` adds the Spawner + GameOver nodes; `project.godot` registers the
  `Run` autoload.
- **Run state (`Run`):** state machine `TITLE/PLAYING/PAUSED/OVER` (starts PLAYING — the title
  screen is ticket 09), `elapsed` (real survival clock, advances only in PLAYING), `lives` (3),
  `invincible` (decays in PLAYING), `world_scale` (the ticket-05 time-slip anchor, default 1.0),
  and the seeded `rng`. `hurt()` ports the web `hurt()` exactly: −1 life, 1.6 s invulnerability,
  camera shake 0.5 via the `camera` group, red burst at the ninja, `game_over(survived)` at 0
  lives; the invuln guard makes overlapping shurikens harmless. `start_run()` is the retry anchor
  (ticket 09's title screen will call it too). **Seed:** `--seed=N` is read from both command-line
  channels — engine args (before `--`) and user args (after `--`) — so `godot --path . --seed=7`
  and `godot --path . -- --seed=7` both work; the seed is masked to uint32 (web parity
  `Number(...) >>> 0`), so a negative wraps to a valid seed and junk parses to 0. The RNG stream is
  **not** re-seeded between retries (web parity: `reset()` never re-seeds), so a seeded session's
  spawn sequence *continues* across retries — a retry draws from the continuing stream, it does not
  replay run one.
- **Spawner:** difficulty `d = min(1, elapsed/100)`; interval `lerp(1.5, 0.55, d)`; 2.2 s opening
  grace; cap 14 (the interval resets whether or not the cap blocked); despawn beyond ±(ARENA+4).
  `edgePoint()` draws side-then-t in that RNG order; `_aim_at_player()` draws the spread **after**
  the edge draws to keep the stream order, so `--seed=N` reproduces a run exactly (verified).
- **Shuriken:** straight flight at constant velocity toward the spawn-time player position (xz),
  y = 0.9, 16 rad/s spin about Y, 12 s life; contact is an xz-only squared distance < 0.8 that
  destroys it and calls `Run.hurt()`. Contact is a manual xz distance check on a plain `Node3D`,
  **not** an `Area3D` — it matches the web's `dx*dx + dz*dz < 0.8` exactly and avoids Area3D
  monitoring overhead for a check this simple. `docs/03-godot-map.md` was amended (code-review fix)
  to codify this enemy pattern — Node3D + manual xz check per docs/01's collision table — so
  tickets 06/07 build chaser/drone/bullet on the pattern that actually works.
- **Blink / shake / burst:** while `Run.invincible` the ninja blinks in ~16 Hz ticks (web:
  `Math.floor(animTime * 16) % 2`); the camera shake is a decaying unseeded jitter on the fitted
  position (the web jitters with unseeded `Math.random()`, so it never touches the run RNG); the
  red burst is `burst(player, #f7768e, 22, 5.5)`.
- **Burst particle system:** one `GPUParticles3D` per event (the web shares one 300-point pool;
  ticket 12 can pool if profiling asks), gravity −6, friction-mode damping 1.5, lifetime
  0.65 ± randomness, unshaded 0.16-unit points (the web `PointsMaterial` size) at 0.95 opacity.
  Stream note: the web's CPU pool spends seeded `random()` draws per particle, so its stream
  advances between spawns; these GPU bursts never touch `Run.rng`, so the port's stream advances
  only on spawn draws — same-seed runs stay internally reproducible but diverge from the web's
  spawn positions after the first burst.
- **Game-over screen:** dim overlay + centered panel, "EL TIEMPO TE ATRAPÓ" (accent),
  `Sobreviviste N segundos` (the fragment half of the web string arrives with ticket 08), and the
  web's retry line; Espacio/Enter (`ui_accept`) or a click anywhere restarts via `Run.start_run()`.
  Every node is `mouse_filter IGNORE` so clicks fall through to the screen handler.
- **SPEC/WEB discrepancy (flagged, not resolved — ticket 05 owns the call):** the spec's time-slip
  list says `world_scale` scales "enemies, projectiles, and spawn timers", but the web source does
  **not** scale its spawn timer (`spawnTimer -= dt` on real delta). Per the spec, the spawn timer
  **is** multiplied by `Run.world_scale` (default 1.0, so no behaviour change today); this is the
  one-line seam ticket 05 flips when time slip lands. `scripts/spawner.gd` carries a comment noting
  the divergence.
- **Engine facts settled while probing (so they aren't rediscovered):** `ParticleProcessMaterial`
  has no scalar `damping` — drag is `set_param(PARAM_DAMPING, Vector2(min, max))` plus
  `particle_flag_damping_as_friction` for the web's multiplicative drag; `lifetime_randomness`
  lives on the process material, not the `GPUParticles3D` node; a `global_position` set before
  `add_child` is silently dropped (the node isn't in the tree yet); and — the one that cost a
  debug cycle — a process material's `color` only reaches the screen if the draw-pass material has
  `vertex_color_use_as_albedo = true` (on a `StandardMaterial3D`; `BaseMaterial3D` is abstract in
  Godot 4), otherwise particles render default-gray regardless of the configured color.
- **Verification:** headless import clean; an 88-assertion scripted check (seed parse + RNG
  reproducibility, difficulty curve, hurt/invuln/game-over guards, run reset, spawner grace /
  interval / cap / world_scale / despawn, shuriken spawn geometry + speed + spread + flight +
  contact, player blink + movement gate, game-over screen show/hide/retry, spawn determinism, and
  a full dodge-or-die loop to game over) — all passing, then deleted. Windowed screenshots
  confirmed the render path: shuriken blades, spawn poofs, the red hit burst, the blink (ninja
  hidden on odd ticks), the camera shake, and the game-over screen with its exact strings.
- **Code-review pass:** the two-axis review (standards + spec) found no missing requirements and no
  scope creep; its fixes — the both-forms/uint32 seed parse above, amending docs/03's enemy pattern
  to the Node3D + manual-xz contact, a shared `Run.spawn_burst()` helper replacing the three
  instantiate→add_child→fire copies, and `## web:` provenance on the remaining constants — landed
  in a follow-up commit.