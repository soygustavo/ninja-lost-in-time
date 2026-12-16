# 01 — Rules (port 1:1 from the web version)

> Split from the handoff doc §1 into English per ticket 01. Every formula below was extracted from
> the web reference (`~/Games/vibes/chrono-ninja/index.html`, section `THE GAME`) — the living
> source of truth. Copy these rules exactly; parity is verified against the web version, not
> re-derived. All UI strings quoted here stay in Spanish — game strings copied 1:1 from the web,
> control strings touch-adapted per the spec revision of 2026-12-16 (ticket 18).

## World

Square arena of half-width `ARENA = 9` units. A zenith-leaning camera frames the whole arena (in
Godot: a fixed `Camera3D` with equivalent framing, or a 3D project with clear bounds).

## Player (ninja)

- Movement speed **8.5 u/s analog** (0..1), clamped to `±(ARENA - 0.6)`.
- Orientation toward the movement direction with damping (damp/lerp of the wrapped angle).
- Animation: vertical bob while running (`|sin(t*11)| * 0.08`), legs/arms in opposite phase
  (`speedNorm * sin(t*12) * 0.7` legs, `* 0.55` arms — the swing amplitude scales with the
  damped speed so limbs settle when idle), headband ribbons fluttering
  (`0.45 + speedNorm*0.75 + sin(t*9)*0.12*(0.4+speedNorm)`).
- Rig: capsule body, sphere head, torus headband + scarf (emissive), light visor, ribbons hanging
  from the headband, katana on the back. Visual scale ~1.45 (height ~3.2 u).
- Aura: emissive ring on the ground under the player + a point light that follows
  (intensity ~30 in the dark theme, ~8 in the light theme, range ~10, decay 2).
- Invulnerability after a hit: **1.6 s** with blinking (visible in ~16 Hz ticks).

## Time slip (deslizamiento temporal — the main ability)

- Activation: key/button/tap. Duration **2.4 s**; reload **8 s**.
- Effect: **the world at 30 %** (`world_scale = 0.3` applied as a delta multiplier to enemies,
  projectiles, and spawn timers); the player uses real delta.
- Grants **no** invulnerability (it only slows; dodging is skill).
- Visual: bluish vignette/overlay + particle ring on activation; meter label states
  (`TIEMPO LENTO` / `RECARGANDO…` / `TIEMPO LISTO`) — the port drops the web's "— ESPACIO"
  suffix from the ready state (ticket 18, spec revision 2026-12-16: the meter speaks touch).
- Audio: pitch-down 980→120 Hz sine 0.6 s + short noise on activation; pitch-up 180→760 Hz on end.

## Lives and damage

- **3 lives**; a hit = −1 life, invulnerability 1.6 s, camera shake 0.5, red burst,
  noise(0.35 s, 0.3, 400 Hz) + sawtooth tone 200→55 Hz.
- At 0 lives: end of run, screen **EL TIEMPO TE ATRAPÓ** + detail
  `Sobreviviste N segundos · M fragmentos recogidos` + record.

## Time fragments (fragmentos — scoring)

- Survival: **+10 points/second**.
- Fragment: up to **3 in field**; spawn every **3.2 s** at a random position **> 3 u** from the
  player; life **9 s** (blinking in the last 2 s); picked up at xz distance **< ~1.05**.
- Points: `40 + 15 * min(streak, 8)`; streak if picked up within **4 s** of the previous one; tone
  `620 * (1 + min(streak,8)*0.12)` in two notes; cyan burst.
- Record saved (web: localStorage; native: `ConfigFile` under `user://`).

## Eras (story: ninja lost in time)

Rotation every **22 s**; on change: current enemies and projectiles dissolve (bursts), sign
**LA LÍNEA TEMPORAL CAMBIA · <NAME>**, chord 330/415/494→622 Hz.

1. **ÉPOCA FEUDAL** — shurikens: leave from an edge, fly straight toward the player position at
   spawn time, with spread `(random-0.5)*(0.9 - 0.4*min(1,elapsed/30))` rad; speed
   `(4.8 + 2.7*d) * (0.75 + 0.25*min(1,elapsed/25))`; y = 0.9; spin 16 rad/s; life 12 s.
2. **EDÔ SOMBRÍO** — chasers (samurai specters): cone + head + hat; accelerate toward the player
   (`lerp` of velocity `min(1, wdt*2.5)`), speed `2.3 + 1.6*d`; bob; life 15 s.
3. **AÑO 3026** — drones: octahedron + emissive ring; float at y ≈ 1.7 ± 0.15; distance band
   5–8 u (> 8: approach at 3.2 u/s, < 5: retreat at 2.6, always lateral orbit ±2.2); fire every
   `2.1 - 0.8*d + rand*0.6` s when within 13 u; life 20 s.
   Projectiles: emissive orange sphere, speed `6 + 2.5*d`, y = 1.1, life 5 s.

> Note: the handoff writes the drone life as "vida 20 u"; the web reference (`index.html`) sets
> `life: 20` and decrements it in scaled seconds like every other lifetime (shuriken 12, specter
> 15, bullet 5), so this doc states 20 s — a flagged normalization, verified against
> `~/Games/vibes/chrono-ninja/index.html` on 2026-12-15.

## Difficulty and spawns

- `d = min(1, elapsed/100)`.
- Spawn interval: `lerp(1.5, 0.55, d)`; first spawn at **2.2 s** (grace).
- Simultaneous-enemy cap: **14**. Despawn beyond `±(ARENA + 4)`.
- Collisions (xz only): enemy `< 0.8` (r ≈ 0.89), projectile `< 0.42` (r ≈ 0.65); the shuriken is
  destroyed on hit; the projectile is destroyed on hit.

## Colors (fixed palette for native; on the web it came from the desktop theme)

| Role | Hex |
|---|---|
| Background | `#1a1b26` |
| Foreground | `#a9b1d6` |
| Accent | `#7aa2f7` |
| Muted | `#414868` |
| Red | `#f7768e` |
| Green | `#9ece6a` |
| Yellow | `#e0af68` |
| Blue | `#7aa2f7` |
| Magenta | `#ad8ee6` |
| Cyan | `#449dab` |
| Orange | `#eb927b` |

Optional: a light theme following the system (background ~`#eceff4`); decide at polish — never
silently (see [00-vision.md](00-vision.md)).

## Screen texts (Spanish — game strings 1:1 from the web, control strings touch-adapted)

- Title: `NINJA DEL TIEMPO` + objective + controls.
- Pause: `PAUSA` + continuar + salir.
- End: `EL TIEMPO TE ATRAPÓ` + detail + record (`¡Nuevo récord!`) + retry.
- Help: controls table.
- HUD: lives (rhombs), score, current era, slip meter.
- Privacidad: a static text line (credits or pause menu) stating the game collects no personal
  data — **no web link inside the game** (a Play requirement even for zero-data games; decided
  2026-12-15 in wayfinder ticket 03). The hosted policy was decided the same day (wayfinder ticket
  04; resolution in `.scratch/chrono-ninja-native/issues/04-privacy-policy.md`): GitHub Pages
  `soygustavo/chrononinja-privacy` → `https://soygustavo.github.io/chrononinja-privacy/`,
  bilingual (Spanish first), no contact email. The user-approved text is in
  `.scratch/chrono-ninja-native/drafts/04-privacy-policy.md` — publish it as-is, refreshing the
  "last updated" date on the day of publication.