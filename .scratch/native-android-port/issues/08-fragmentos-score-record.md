# 08: Fragmentos, scoring, streak, record

**What to build:** The scoring goal beyond surviving: time fragments appear in the field, picking them up awards streak-scaled points with a 4 s streak window, survival adds points per second, and the best score persists on the device across sessions. The game-over screen now tells the whole story — time, fragments, record, ¡Nuevo récord!

**Blocked by:** 07 — AÑO 3026: drones + bullets.

**Status:** done

- [x] Fragmentos: spawn every 3.2 s at a random position > 3 u from the player; max 3 in field; 9 s life with blinking in the last 2 s; pickup at xz distance < ~1.05.
- [x] Scoring: survival +10 points/second; pickup `40 + 15·min(streak, 8)`; streak continues when a pickup lands within 4 s of the previous one; cyan burst on pickup. (The two-note streak tone arrives with ticket 10.)
- [x] Record saved in a ConfigFile under `user://` (the native counterpart of the web's localStorage) and shown on the game-over screen.
- [x] Game over shows "Sobreviviste N segundos · M fragmentos recogidos", the record, and "¡Nuevo récord!" when beaten.

**Sources:** spec (Fragmentos/scoring); handoff §1 (Fragmentos de tiempo), F3.

## Resolution (2026-12-16)

The scoring goal beyond surviving is built with every rule copied 1:1 from
the web reference (`~/Games/vibes/chrono-ninja/index.html`, living source of
truth — `spawnShard()`, `updateShards()`, `draw()`'s shard loop, `update()`'s
score/streak lines, `endRound()`, `reset()`) and verified with a throwaway
68-assertion checker driving the real scene plus windowed screenshots (both
deleted after passing — ticket-03..07 precedent).

- **Scenes/scripts:** `scripts/pickup.gd` + `scenes/pickup.tscn` (the
  fragment), `scripts/run.gd` (score/best/streak + the record ConfigFile +
  the widened `game_over` signal + the `fragment_collected` seam),
  `scripts/spawner.gd` (the fragment timer and spawns), `scripts/game_over.gd`
  + `scenes/game_over.tscn` (the whole story on the loss screen),
  `docs/03-godot-map.md` (the pickup.gd line codified to the pattern that
  works — ticket-04 precedent).
- **Fragment:** octahedron-0.38 rig in the web's C.shard material (cyan
  #449dab albedo + emission at 1.4, roughness 0.2) — the drone's two-pyramid
  mapping (ticket 07), single mesh, no ring/pivot. Behavior: 9 s life on the
  REAL clock (web: `updateShards(dt)` — a slip never extends a fragment,
  asserted mid-slip), 8 Hz blink in the last 2 s (`life > 2 || floor(t·8) % 2`,
  tick-0 visible), spin 2.2 rad/s + bob 0.15 @ 2.5 on the real clock, silent
  life expiry (web: the mesh just leaves). Pickup is the manual xz squared
  check `dx²+dz² < 1.1` (r ≈ 1.05 — the web's test; the enemies' pattern, and
  the ninja has no physics body for an Area3D to monitor anyway — docs/03
  amended); on pickup the cyan 16/4.5 burst fires at the fragment's spot and
  `Run.collect_fragment()` takes the state. The spawn shimmer
  (`sound(1560, 0.12, 'sine', 2080, 0.05)`) and the two-note streak tone ride
  the `fragment_collected(streak)` seam into ticket 10.
- **Spawns:** 3.2 s cadence after a 2 s opening (web: `reset()` sets
  `shardTimer = 2` — the first fragment beats the first shuriken's 2.2 s
  grace); max 3 in field with the timer resetting whether or not the cap
  blocked (same rule as the enemies); position = the web's retry loop — two
  RNG draws per try inside ±(ARENA − 1.5), redrawn while xz distance² < 9
  (the "> 3 u"), at most 20 tries with the last spot standing — then the bob
  phase draw AFTER the loop, in web stream order (seeded reproduction
  asserted). The timer multiplies `Run.world_scale` like the enemy timer —
  the ticket-05 parity call ("spawn timers" scale with the slip; the web
  itself does not scale them). The era shift does NOT touch fragments (web:
  `nextEra()` clears enemies + bullets only) and a retry clears them silently
  (web: `reset()` removes the shard meshes) — both asserted.
- **Scoring/streak (run.gd):** survival +10/second and the 4 s streak window
  tick on real delta (web: both live in `update()`'s real-dt path; the spec's
  slip list scales enemies, projectiles and spawn timers, not the score —
  asserted). Pickup = `40 + 15·min(streak, 8)`; the streak continues when a
  pickup lands within 4 s of the previous one, else restarts at 1 (web:
  `streak = streakTimer > 0 ? streak + 1 : 1`); the bonus caps at 8 while the
  streak keeps counting (web: `Math.min(streak, 8)`). `start_run()` wipes
  score/streak/window/fragments (web: `reset()`); `best` survives (web:
  `reset()` never touches it).
- **Record:** a ConfigFile at `user://chrono-ninja.cfg` (docs/03's path),
  section `record`, key `best` — the native counterpart of the web's
  localStorage `saved` helper. Loaded at boot, written only when a run beats
  it (`score > best`, strict — the web's "a first round that scored nothing
  sets no best worth cheering", asserted at 0 > 0). Junk tolerance matches
  the web's `saved` ("storage can fail or hold junk; the game must still
  run"): missing file → no record; malformed file → key-less parse → 0.0;
  wrong-typed value → ignored. **Engine fact settled while probing:** Godot
  4.7.2's `ConfigFile.get_value` does NOT enforce the default's type — a
  stored string comes back as a string — so the load type-guards
  (`value is float or value is int`); an int stored by an older build reads
  fine via `float(value)`.
- **Game-over screen:** "EL TIEMPO TE ATRAPÓ" + `Sobreviviste N segundos · M
  fragmentos recogidos` (web verbatim) + `MEJOR n` + the accent "¡Nuevo
  récord!" when beaten + the retry line. The `MEJOR n` line is a deliberate
  addition over the web's over screen, which keeps the record number on the
  HUD (`MEJOR <best>`) and shows only the cheer here — ticket 08 owes the
  record on this screen and the native HUD lands in ticket 09; the web's own
  words carry both lines. The `game_over` signal widened to
  `(survived, fragments_taken, best, new_record)` so the screen stays a pure
  renderer. **Divergence flagged:** the web groups thousands by locale
  (`formatScore`); Godot has no locale-aware grouping, so the native line
  prints the plain integer — ticket 09's HUD faces the same choice.
- **Verification:** headless import clean; the 68-assertion checker drove the
  real scene — record load/int/junk/malformed/missing, survival +10/s, the
  streak window and cap, `fragment_collected`, the 2 s opening / 3.2 s
  cadence / cap-3-with-re-arm / ±7.5 span / >3 u distance, the pickup
  boundary both sides (dx² = 1.09 vs 1.11) with the cyan 16/4.5 burst at the
  fragment's spot (+0.4 y, the web pool's offset), pickup through
  invulnerability, life at real delta mid-slip + the scaled spawn timer, the
  blink parity, silent expiry, the game-over story + ConfigFile write +
  retry wipe + the no-record and zero-score paths, era-shift survival, retry
  clear + re-arm, seeded spawn reproducibility, and the rig/material scene
  data (float32-exact radii/offsets/emission) — 68/68, then deleted.
  Windowed screenshots confirmed the render path: three cyan octahedra over
  the arena, and the loss screen with the detail line, `MEJOR`, and the
  accent "¡Nuevo récord!".
- **Code-review pass:** both axes clean — no hard violations, no missing
  requirements, no scope creep. Judgment notes, all no-action: the xz
  squared-distance check's fourth occurrence stays inline per repo precedent
  (thresholds and consequences differ); the listener-less
  `fragment_collected` signal follows the repo's seam convention and the
  ticket's ticket-10 deferral. Two stale-doc notes for later tickets:
  `docs/05`'s "picked up via `Area3D` like the fragments" line is finalized
  against shipped code by ticket 16; the locale-grouping question belongs
  with ticket 09's HUD (or polish).