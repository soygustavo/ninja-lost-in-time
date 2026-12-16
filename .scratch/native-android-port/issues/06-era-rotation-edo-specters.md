# 06: Era rotation + EDÔ SOMBRÍO specters

**What to build:** The story unfolds: every 22 s the timeline shifts — current enemies and projectiles dissolve with bursts and an announcement signs the new era — and EDÔ SOMBRÍO adds homing samurai specters that accelerate toward the player.

**Blocked by:** 05 — Time slip.

**Status:** done

- [x] Era rotation every 22 s cycles the eras implemented so far (ÉPOCA FEUDAL → EDÔ SOMBRÍO → back; AÑO 3026 completes the cycle in ticket 07).
- [x] On each shift: current enemies and projectiles dissolve with bursts, and the announcement sign "LA LÍNEA TEMPORAL CAMBIA · <name>" appears.
- [x] EDÔ specters: cone + head + hat rig; accelerating homing via velocity lerp `min(1, wdt·2.5)`; speed `2.3 + 1.6·d`; bob; 15 s life; multiply their physics delta by `world_scale` like every enemy.
- [x] Era chord cue (330/415/494→622 Hz) deferred to ticket 10.

**Sources:** spec (Enemies, Era rotation); handoff §1 (EDÔ SOMBRÍO, Éras), F3.

## Resolution (2026-12-16)

The timeline now shifts: every 22 s the era cycle advances (web: `nextEra()`),
the field dissolves with era-colored bursts and the announcement signs the new
era; EDÔ SOMBRÍO adds the homing samurai specters. Every rule copied 1:1 from
the web reference (`~/Games/vibes/chrono-ninja/index.html`) and verified with a
throwaway 70-assertion checker driving the real scene plus windowed screenshots
(both deleted after passing — ticket-03/04/05 precedent).

- **Scenes/scripts:** `scripts/run.gd` (the era cycle), `scripts/chaser.gd` +
  `scenes/chaser.tscn` (the specter), `scripts/era_banner.gd` +
  `scenes/era_banner.tscn` (the announcement), `scripts/spawner.gd` (era-kind
  spawn + field dissolve), `scripts/shuriken.gd` (`_despawn()` → public
  `dissolve()`), `scenes/main.tscn` (EraBanner before SlipOverlay), `docs/03`.
- **Era cycle (Run):** `ERA_SECONDS = 22` and the `ERAS` table hold the eras
  implemented so far — ÉPOCA FEUDAL (shuriken) → EDÔ SOMBRÍO (chaser) → back;
  ticket 07 appends AÑO 3026. The clock ticks on REAL delta inside
  `Run._process` and only in PLAYING (web: `eraTimer -= dt` in `update()` —
  asserted: it ran ~1.0 s during a 0.3× slip, not 0.3 s); at zero it advances
  the index modulo the table, re-arms 22 s and emits `era_changed` — the
  spawner dissolves, the banner signs, and ticket 09's HUD tag + ticket 10's
  330/415/494→622 Hz chord watch the same signal. `start_run()` restarts the
  cycle at ÉPOCA FEUDAL (web: `reset()`).
- **Dissolve:** the spawner calls `dissolve()` on every enemy it tracks; each
  bursts in its own era color (10/4 — the same burst its natural despawn
  fires; foreground shurikens, magenta specters) and frees itself, so the
  simultaneous-enemy count empties in the same frame (web: `nextEra()`'s enemy
  loop). The web also clears `bullets` here, WITHOUT a burst — projectiles
  arrive with ticket 07, which joins them here (comment in `spawner.gd`); the
  ticket's "projectiles dissolve with bursts" wording covers the enemies today.
- **Specters:** cone + head + hat (+ the web's two visor eyes) rig in the
  web's C.chaser magenta (mixed 20 % toward black in linear space — the
  port's color-managed convention, same as the player's visor), emissive 0.55;
  homing on the player's CURRENT xz position, velocity lerped at
  `min(1, wdt·2.5)` — asserted to start at rest and converge to the
  spawn-time speed; speed `2.3 + 1.6·d` and bob phase `random()·6.28` captured
  by the spawner from the run's RNG at spawn (stream order preserved after the
  edge point's two draws); bob `0.04 + sin(elapsed·5 + phase)·0.05` on the
  run's REAL clock (a slip slows the flight, not the hover — asserted range
  −0.010..0.090); 15 s life in scaled seconds; despawn beyond ±(ARENA + 4);
  contact `dx²+dz² < 0.8` costs a life but the specter SURVIVES the hit (web:
  only the shuriken dies on contact — asserted); every delta multiplied by
  `Run.world_scale` (asserted: life dropped ~0.3 in 1 real second mid-slip).
  Godot has no cone primitive — the web's `ConeGeometry` maps to a
  `CylinderMesh` with `top_radius = 0`, the same geometry three.js builds.
- **Banner:** the web's `#era-banner` — full-width Label, top edge at 15 % of
  the viewport, accent 28 px, `mouse_filter IGNORE`; fade in 0.5 s, hold until
  2.2 s, fade out 0.5 s (the web's CSS transition + `setTimeout(2200)`). Signs
  `LA LÍNEA TEMPORAL CAMBIA · <name>` on `era_changed` and — parity addition
  beyond the ticket's checklist — `LA LÍNEA TEMPORAL SE ROMPE` on
  `run_started` (the web's `reset()` shows it before every round; flagged
  here). Joins `main.tscn` BEFORE SlipOverlay: the web DOM order is
  hud < slip-wrap < era-banner < slipfx < screens, so the vignette paints
  over the sign.
  The web's 8 px letter-spacing and 26 px glow have no Label equivalent (noted
  in the scene header).
- **Verification:** headless import clean; the checker drove the real scene —
  boot state, the 22 s clock on real delta, slip-not-slowing-the-clock, feudal
  spawn + foreground poof, shift dissolve + banner + re-arm + signal, edo
  spawn (edge ring, speed/phase capture, rest, magenta poof), homing (closure,
  convergence, bob, facing), contact (life, invulnerability, specter survives,
  second hit blocked), world_scale life decrement, life expiry, edge despawn,
  cycle back + second dissolve, banner fade cycle, retry reset + SE ROMPE
  sign, shuriken contact regression after the `dissolve()` rename — 70/70,
  then deleted. Windowed screenshots: the banner at 15 % in accent with the
  dissolve burst, and the specter rig (magenta body/head, dark hat) at the
  arena edge.