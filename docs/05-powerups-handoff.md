# 05 — Powerups handoff (for another agent, after the port)

> Split from the handoff doc §5 into English per ticket 01; finalized in ticket 16 against the
> shipped code (this doc is the handoff F8 deliverable). Powerups enter **when the touch port is
> already in the project**, to avoid fighting over the same code. The port does **not** refactor
> the game loop: it leaves stable anchors. Everything a future powerups agent needs to start from
> this doc alone: the anchors, the five proposed powerups, and the constraints.

## What the port shipped (and what it deliberately did not)

The port ships **no powerup code** — no spawn timer, no effect timers, no powerup scene. What it
ships are the anchors below: the places and patterns a powerups pass extends. The game loop was
**not** refactored — no new loop structure, no abstraction layer over the update functions.
Powerups plug into the existing anchors; they do not restructure around them.

The gaps are deliberate, and each is flagged in a code comment pointing here, waiting to be
filled:

- `run.gd`: both scoring sites note the web's ×2 multiplier is out of scope.
- `title.gd`: the web's chi hint ("Fragmentos de chi brillan junto al peligro…") is deliberately
  not copied — a title promising powers the game does not have would mislead.
- `help.gd`: the web's "Poderes:" paragraph is deliberately out.
- `hud.gd`: the web's `#power-tag` (remaining time of the active effect) waits for you.
- `palette.gd`: YELLOW (`#e0af68`) — the web's powerup color — is kept so the palette is
  complete.

Prior art: the living web reference (`~/Games/vibes/chrono-ninja/index.html`) already implements
its own chi powers — KATANA, BARRERA, IMÁN, x2 — with a separate `powerTimer` (first power 9 s
into a run, then `12 + random()·6`, one in field), a 10 s power life, and spawns beside enemies
("risky spots, risky rewards"). That set is **not** the five below (it has a katana; no temporal
field, no extra life): the handoff's five are the port's proposal. The web is a reference for
feel and mechanics, never a source of authority for numbers — and it is never edited.

## The five proposed powerups

1. **Escudo (shield):** absorbs the next hit (no life lost), with a flash. The handoff rule is
   "the next hit" — not the web's timed 4.5 s bubble. Consumed in `Run.hurt()` (see the
   anchors); the flash can reuse the burst pool (`Run.spawn_burst`).
2. **Campo temporal (time field):** `world_scale` to 0.5 for 3 s (stackable down to 0.3).
   `Run.world_scale` is written today only by the time slip (0.3 for 2.4 s, restored to 1.0 at
   expiry and on run reset); the field must **compose** with the slip, not overwrite it — decide
   the interaction (e.g. the effective scale is the lower of the two), recompute `world_scale`
   at activate/expire/reset, and keep it the single knob the enemies and the spawn timers read.
3. **Imán de fragmentos (fragment magnet):** attracts fragments toward the player for 5 s.
   Fragments currently own their own position (the bob) and run their own pickup check, while
   the spawner owns the field array. The magnet moves the fragment nodes toward the ninja (web:
   9 u/s within 8 u, real delta); pickup must still fire through the fragment's own distance
   check so the burst/scoring/streak seams stay intact.
4. **Puntuación ×2 (score ×2):** for 8 s. Consumed at both scoring sites — the survival line
   (`score += delta * SCORE_PER_SECOND`) and `Run.collect_fragment()` (pickup points); the web
   doubles both.
5. **Vida extra (extra life):** +1 life (cap 5), very rare. Consumed at `Run.lives` + the
   `lives_changed` signal — but the HUD paints exactly three life rhombs, so any life above 3 is
   coordinated HUD work (see the constraints).

## Spawn rules

- **A separate powerup timer in the spawner** (`spawner.gd`). The spawner holds two independent
  timers today — enemies (2.2 s grace, then `lerp(1.5, 0.55, d)`, cap 14) and fragments (first at
  2.0 s, then every 3.2 s, cap 3). Both tick on `delta * Run.world_scale` in `_process`, gated on
  PLAYING, and both reset on `Run.run_started` (which also clears the field). The powerup timer
  is the **third** independent timer here — its own countdown, its own interval, its own field
  array — never folded into the enemy or fragment blocks.
- **~12 s, one in field** (handoff §5). The web's prior art — first power at 9 s, then
  `12 + random()·6`, cap 1 — is the natural source for the exact numbers; the handoff's "~12 s,
  one in field" is the rule as written.
- **Its own silhouette and color** (a mix of the palette), emissive to stand out (the bloom is
  tuned so only emissives bloom); YELLOW is kept in the palette for this.
- **Copy the fragment spawn pattern** (`spawner.gd::_spawn_fragment()`): instantiate the scene,
  `add_child`, set `global_position` **after** the add (the tree must exist first), draw the
  launch randomness (position, phase) from the run's RNG in a fixed order inside the spawn
  function, and connect the `despawned` signal to erase the node from the field array. Fragment
  positions retry until ≥ 3 u from the ninja (max 20 draws); the web's powers instead spawn beside
  a random enemy 85 % of the time (ring of 1–2.6 u) — the handoff mandates neither; decide and
  document.
- **Life and expiry:** follow the fragment — real-delta life, silent expiry (the fragment just
  fades from this timeline, no burst). The web's power life is 10 s.
- **Pickup:** copy the fragment pickup pattern — see the anchors. It is **not** `Area3D`, despite
  the handoff's wording.
- **HUD indicator:** the active effect's remaining time in the HUD (the web's `#power-tag`, e.g.
  "BARRERA 4s") — see the anchors and the constraints.

## Anchors in the native code

Anchors are described by role — the names below are the seams; line numbers move.

- **`spawner.gd` — the spawn director and the timers' home.** The powerup anchor: a third
  independent timer in the `_process` timer block, a field array, a spawn function shaped like
  `_spawn_fragment()`, and a reset in the `run_started` handler (which clears the field). The
  era-shift handler dissolves enemies and bullets but leaves fragments — decide whether powers
  survive the timeline shift (the web leaves them).
- **`run.gd` — the run's brain; the effect timers live here.** The existing effect-timer pattern
  to extend: `slip_time`/`slip_cd`, `invincible`, `streak_timer`, `era_timer` — real-delta
  countdowns in `_process`, frozen outside PLAYING, wiped in the run-reset slate
  (`_reset_run_slate()`). The powerup effect timers (shield active, magnet, ×2, field) follow
  this shape and broadcast through new `Run` signals — the repo's seam convention: the HUD and
  the audio autoload listen to signals (`slip_started`/`slip_ended`, `fragment_collected`,
  `hit_landed`, …). The consumption sites: `hurt()` for the shield (the guard block before the
  life decrement — the web returns from `hurt()` while the bubble is up, "the bubble takes it
  instead"), the survival score line and `collect_fragment()` for the ×2, `world_scale` for the
  field, `lives` for the extra life.
- **`pickup.gd` — the pickup pattern to copy.** Correction to the handoff's wording: pickup is
  **not** an `Area3D`. The port (like the web) uses a manual xz squared-distance check against
  `Run.player_node()` — `dx²+dz² < 1.1` for fragments — because the ninja is a plain `Node3D`
  with no physics body for an `Area3D` to monitor. The pattern: a plain `Node3D` + script; a
  real-delta life with a blink during the last 2 s; the manual distance check in
  `_physics_process`; on pickup, fire the burst at the spot via
  `Run.spawn_burst(get_parent(), …)` (the parent is the spawner — a child would die with the
  pickup), hand the state change to a `Run` function, emit `despawned`, then `queue_free()`. The
  spawner draws the launch parameters (position, phase) from the run's RNG; the scene owns life,
  pickup and animation. (The web's powers use squared distance < 1.44 and their own 10 s life.)
- **`hud.gd` + `hud.tscn` — the indicator's home.** The web's `#power-tag` waits here; the HUD
  re-reads `Run` every frame in `_refresh_text()` and rides discrete events on signals
  (`lives_changed`). Two hard rules: every HUD node is `mouse_filter IGNORE` except the pause
  button (STOP) — the indicator must stay IGNORE so taps keep falling through to the world (tap =
  slip; only UI buttons consume their own touch) — and the HUD stays in the single Control
  stacking context (docs/03). The game is **portrait-only** (spec revision 2026-12-16): lay the
  indicator out for portrait.
- **`audio.gd` — the cue convention.** Run signals carry cues into the autoload; the spawner
  calls `Audio.*` directly at its spawn sites (`drone_shot`, `shimmer`). A powerup cue follows
  one of the two (the web: an 880→1320 Hz sine at spawn).
- **`palette.gd` — YELLOW** (`#e0af68`) is reserved for the powerup color.

## What the port deliberately left untouched

- **The game loop: not refactored.** The port keeps the update shape the web established — the
  web's `update()` steps live on in `Run._process` and the enemies'/pickups' `_physics_process` —
  with no new loop structure or dispatch layer. Powerups add to the anchors above; they do not
  restructure them.
- No powerup code of any kind; the ×2 multiplier is deliberately absent from both scoring sites;
  the title's chi hint and the help's powers paragraph are deliberately out; the HUD has no
  power-tag — all flagged in code comments pointing here.
- The input layer (`touch.gd`, `joystick.gd`) and the HUD's stacking/touch rules are the port's;
  they stay untouched without coordination.
- The shipped, device-verified rules (threat loop, era cycle, slip, fragments, lives, scoring)
  stay as they are: powerups **add**, they do not modify.

## Restrictions for the powerups agent

- **One Godot project** — this repo's root. Do not touch `input`/HUD owned by the port without
  coordinating (the touch autoload, the joystick, the pause button, the HUD's mouse_filter and
  stacking rules).
- **Use the run's seeded RNG** (`Run.rng`) for every spawn random draw — `--seed=N` reproduces a
  run. Keep the spawner's draw order fixed and document it (enemies: edge point → aim/phase;
  fragments: position retries → phase); your timer block's draws interleave with those. Note the
  stream is **not** re-seeded between retries (web parity), so a seeded session's powerup
  sequence continues across retries.
- **Test on the real device** (ZY32CC37X9) with `adb` and a clean, package-filtered logcat — the
  proven commands are in [04-android.md](04-android.md).
- **Update `docs/`** with what you add: this doc, [03-godot-map.md](03-godot-map.md) (the new
  module), [01-rules.md](01-rules.md) if formulas change, and the title/help texts you restore.
- **Text rules** (spec revision 2026-12-16): in-game text stays Spanish — the game's own wording
  copied 1:1 from the web, any new control description touch-adapted (no keyboard/mouse
  references); the game is portrait-only, never landscape.
- **Never edit the web reference** (`~/Games/vibes/chrono-ninja/`).