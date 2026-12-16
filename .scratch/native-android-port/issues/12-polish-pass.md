# 12: Polish pass

**What to build:** The port looks like the web version: the fixed dark palette everywhere, glow that makes only emissives bloom, player aura + light, particle bursts where the web bursts, an adaptive launcher icon derived from the web game's icon, and a dark splash. Carries the one deferred decision — light theme vs dark-only — which must be asked, never decided silently.

**Blocked by:** 11 — Touch controls.

**Status:** blocked-on-user — every criterion below the HITL line is done; the light-theme question is asked in the 2026-12-16 report and its answer is still pending (see Resolution).

- [ ] HITL: the user is asked light-theme (follow-the-system, ~#eceff4 background) vs dark-only BEFORE implementing it; the answer is recorded.
- [x] Fixed dark palette consistent everywhere: background #1a1b26, foreground #a9b1d6, accent #7aa2f7, muted #414868, red #f7768e, green #9ece6a, yellow #e0af68, blue #7aa2f7, magenta #ad8ee6, cyan #449dab, orange #eb927b.
- [x] WorldEnvironment glow (threshold ~0.78, strength ~0.6): only emissives bloom.
- [x] Player ground aura ring + following point light (intensity ~30 dark theme, ~8 if the light theme was chosen; range ~10, decay 2).
- [x] Reusable pool of one-shot GPUParticles3D bursts, used by hits, pickups, era dissolves and the slip ring.
- [x] Adaptive icon derived from the web game's `icon.svg` (adaptive foreground/background ≥ 432×432, critical artwork inside the 66 dp safe-zone circle); dark-theme splash; the project sets its own export filters instead of packing everything.

**Sources:** spec (Rendering, Store assets, Out of Scope — light theme); handoff §1 (Colores), F6.

## Resolution (2026-12-16)

Commits `ac2d5a2` (polish pass) + `d0b32f0` (code-review fix). Verified with a
throwaway headless checker (deleted after running, tickets 03–11 precedent), a
`DISPLAY=:0` run + window screenshots, and an `unzip -l` inspection of a debug
APK exported with the docs/04 command.

- **Palette** — `scripts/palette.gd` (`class_name Pal`) is the single source of
  truth: every color twice, linear floats for 3D materials/lights and sRGB
  components for 2D code (the convention tickets 03–11 established). All script
  color constants now lift from it (run, spawner, shuriken, chaser, drone,
  bullet, pickup, hud, joystick); an audit of every `Color(` literal in scenes
  and scripts found them all already on-palette (worst delta: the cloth's
  0.1384 vs 0.1385, a 0.0001 float rounding). Scenes keep literals because a
  `.tscn` cannot reference a script constant; the header documents that the
  table is the audit source. Yellow/blue stay in the table although unused —
  docs/01-rules.md's palette lists them and the table is meant to be complete.
- **Glow** — `glow_enabled`, `glow_hdr_threshold = 0.78`, `glow_intensity = 0.6`.
  On the gl_compatibility renderer `glow_strength` is a documented no-op, so
  intensity is the strength knob that works (scene comment says so). `glow_bloom`
  stays 0: below threshold, nothing glows. Screenshots confirm: band/visor/edges
  (emissives) bloom, HUD and UI stay crisp (every UI palette color sits below
  0.78 luminance in both spaces).
- **Player** — scene split like the web: `Rig` (carries the 1.45 scale, the bob
  and the invincibility blink) + `Aura` (flattened torus 0.75–0.95, unshaded
  accent α0.3, xz-only pulse `1 + sin(t*3)*0.06`; flattened to y 0.2 and lifted
  to 0.03 so the torus tube never dips under the floor) + `PlayerLight`
  (OmniLight3D accent, energy 30, range 10, `omni_attenuation = 2.0` = the
  web's decay-2 inverse square, y 2.4). Neither bobs nor blinks, like the web's
  scene-level aura/light. The floor is unshaded by design (web parity), so the
  light reads on the shaded rig and enemies, not as a floor pool.
- **Burst pool** — Run owns `_burst_pool`; `spawn_burst()` keeps its API (all
  eight call sites untouched: hits, pickups, spawn/despawn poofs, era
  dissolves, slip ring). Fired nodes return via a recycle callback once their
  particles are gone and re-fire through `restart()`; a node that left the tree
  is skipped, and a freed pool ref is popped as an untyped Variant because
  assigning one to a typed variable errors before any validity check. The pool
  grows to the peak concurrent burst count (era dissolve clears ≤14 enemies)
  and holds those nodes for the session — no cap needed.
- **Icon + splash + filters** — adaptive foreground 432×432 from the web
  `icon.svg`: background rect dropped, eyes cut as true holes via an SVG mask
  (so the monochrome/themed derivation is correct), art trimmed and fit to
  240×240 centered — critical art's furthest pixel sits ~128 px from center,
  inside the 66 dp (= 264 px) safe circle. Adaptive background is solid
  #232741; legacy icon is the full art at 192×192. APK inspection shows the
  whole chain: 48dp mipmaps, adaptive fg/bg/monochrome, themed-icon xml,
  432×432 splash icon on the #232741 background. Godot's boot splash uses
  `application/boot_splash/bg_color = #232741` + `image = res://assets/icon.png`
  — icon.png already *is* the 512×512 render of icon.svg, so no duplicate
  splash asset was added. `exclude_filter = "docs/*,.scratch/*,build/*,android/*"`
  now states the intent explicitly; `.scratch/*` is a no-op today (the export
  walk skips dot-dirs) and the APK confirms zero junk (no docs, .md, APK or
  template files) while all game resources ship. `export_filter` stays
  `all_resources`: the game ships all its resources; the explicit excludes are
  the "own filters" the ticket asks for.
- **HITL (the one open line)** — asked in the 2026-12-16 report, verbatim:
  "Ship dark-only, or add the light theme (follow-the-system, ~#eceff4
  background) the web carries?" Answer: pending. Nothing light-theme was
  implemented — dark-only is the shipped theme, and `scripts/palette.gd`'s
  header records that a light variant would be a parallel set plus a theme
  switch once the answer lands. Per the ticket's own rule the decision was
  never made silently; the Status stays `blocked-on-user` until it is recorded.