# 05: Time slip (deslizamiento temporal)

**What to build:** The player's signature ability works: activating it slows the whole world to 30 % for 2.4 s, then an 8 s reload runs. The player moves at real speed — evasion is skill, not invulnerability — and a blue overlay + particle ring mark the activation.

**Blocked by:** 04 — First threat loop: spawner, shurikens, lives, game over.

**Status:** done

- [x] Activation trigger (keyboard for now): 2.4 s duration, 8 s reload.
- [x] `world_scale = 0.3` applied as a delta multiplier to enemies, projectiles and spawn timers only; the player uses real delta; no invulnerability is granted.
- [x] Blue vignette/overlay + particle ring on activation.
- [x] The slip state (active / reloading / ready) is exposed by the run state for the HUD ticket (09); verifiable now through the overlay and the slowed world.
- [x] Verified in the editor: enemies visibly move at 30 % during the slip and return to full speed after the reload. Slip cues (pitch-down 980→120 Hz / pitch-up 180→760 Hz) arrive with the synthesized-audio ticket (10).

**Sources:** spec (Time slip module); handoff §1 (Deslizamiento temporal), F3.

## Resolution (2026-12-15)

The signature move is built with every rule copied 1:1 from the web reference
(`~/Games/vibes/chrono-ninja/index.html`, living source of truth). A throwaway scripted
checker (53 assertions) and windowed screenshots verified it; both were deleted after
passing (ticket-03/04 precedent).

- **Scenes/scripts:** `scripts/run.gd` (the slip machine: `slip_time`/`slip_cd`, the
  `SlipState` enum, `start_slip()`, `slip_started`/`slip_ended` signals, `time_slip`
  input), `scripts/slip_overlay.gd` + `scenes/slip_overlay.tscn` (the vignette),
  `scenes/main.tscn` (SlipOverlay wired between Spawner and GameOver), `project.godot`
  (the `time_slip` action — Space + Enter, the web's `action` keys), `scripts/spawner.gd`
  (comment recording the spawn-timer parity call). The slip cues (ticket 10) hook the
  `slip_started`/`slip_ended` signals.
- **Slip machine (`Run`):** `start_slip()` is public and guarded (PLAYING only, no slip
  active, no reload running) so ticket 11's tap can call it directly; it sets
  `slip_time = 2.4`, `slip_cd = 8`, `world_scale = 0.3`, emits `slip_started` and bursts
  the accent ring (`Run.spawn_burst(player, #7aa2f7, 20, 5)` — the web's
  `burst(player.position, PALETTE.accent, 20, 5)`). Both timers tick on real delta and
  only in PLAYING; when `slip_time` runs out, `world_scale` restores to 1.0 and
  `slip_ended` fires. The slip never touches `invincible` — contact during a slip still
  costs a life (asserted).
- **Reload semantics (ticket wording flagged):** the ticket says "then an 8 s reload
  runs", but the web sets `slipCd = 8` AT activation — the cooldown overlaps the 2.4 s
  slip, so the slip is ready again 8 s after the last activation, not 10.4 s after it.
  Web parity wins; asserted (`slip_cd > 7.5` right after activation, ~5.6 s left at slip
  end, re-arm exactly then).
- **Parity call (ticket 04's flag, resolved here):** the web does NOT scale its spawn
  timer (`spawnTimer -= dt` on real delta), but the approved spec lists "enemies,
  projectiles, and spawn timers". Per the spec, the spawner ticks `delta * world_scale` —
  spawns slow with the slip. `scripts/spawner.gd`'s comment records the decision.
- **Slip state for the HUD (ticket 09):** `slip_state()` returns READY/ACTIVE/RELOADING —
  the web meter's label ternary (`slipTime > 0 ? 'TIEMPO LENTO' : slipCd > 0 ?
  'RECARGANDO…' : 'TIEMPO LISTO — ESPACIO'`); the meter fill derives from `slip_time`/
  `slip_cd` and the two consts. (The "— ESPACIO" hint is desktop-key copy; ticket 09
  may drop it for touch — its call.) **Stacking note:** SlipOverlay sits between gameplay and screens
  (web DOM order `hud < slipfx < screens`; Controls paint in tree order), so ticket
  09's HUD must join `main.tscn` BEFORE SlipOverlay to keep that stack — recorded in
  main.tscn's header comment and in docs/03.
- **Vignette:** a radial `GradientTexture2D` (`FILL_RADIAL` — enum 1, not 2, which is
  `FILL_SQUARE`; see the code-review pass below; stops 0 / 0.42 / 1; accent #7aa2f7 at
  alpha 0 → 0 → 0.3; fill radius √2/2 in texture UV, so the stretched ellipse passes
  through the screen corners at any aspect — the web's farthest-corner ellipse) on a
  full-rect `TextureRect`, faded via `modulate:a` over the web's 0.3 s CSS transition
  with in-flight tweens killed before re-tweening (a re-activation mid-fade never
  stacks). `mouse_filter IGNORE` (web `pointer-events: none`) so ticket 11's tap falls
  through too. At game over a mid-slip vignette stays lit (web parity: `update()` stops
  but the class stays on) and `run_started` fades it out, so a retry never inherits a
  lit vignette.
- **Retry-key interaction (verified both directions):** game-over retry uses `ui_accept`
  (matches on `keycode`) and `time_slip` matches on `physical_keycode` (the project's
  convention); a real key sets both fields, so Space reaches both handlers at game over
  — but `start_slip()`'s PLAYING guard no-ops the slip side, and game_over.gd's
  `set_input_as_handled()` no-ops the retry side during PLAYING. No double-trigger
  (asserted: Space at game over retries without starting a slip; Space in play slips
  without retrying).
- **Engine facts settled while probing (so they aren't rediscovered):** a synthetic
  `InputEventKey` must set BOTH `keycode` and `physical_keycode` to mimic a real OS key
  — action matching is field-specific (the built-in `ui_accept` matches on `keycode`;
  this project's `physical_keycode` actions don't match a `keycode`-only event), and
  `Input.parse_input_event()` delivery is asynchronous (a frame or two), so scripted
  checks poll for the outcome instead of sleeping a fixed frame count.
- **Verification:** headless import clean; the 53-assertion checker drove the real scene
  through the real input path — resting state, Space/Enter activation, the overlapping
  reload, the ring burst (count + accent colour), overlay fade-in/out, the player's
  real-delta movement during the slip (dx 4.25 in 0.5 s, not ~1.3), shuriken flight at
  30 % and back to full speed, contact damage during the slip, the spawn-timer
  multiplier at both scales, `slip_ended` timing (~2.4 s), re-arm blocked during the
  reload and released after it, pause + game-over freezes, the retry reset and the
  retry-key no-slip guard — all passing, then deleted. Windowed screenshots confirmed
  the render path: the accent ring mid-burst at the ninja, the blue-cornered vignette
  (corner mean RGB (33.5, 44.7, 68.2) during the slip ≈ accent × 0.3 over black, vs
  (0, 0, 0) after), the clear frame after the slip, and shurikens flying back to full
  speed.
- **Code-review pass:** both axes independently caught the one real miss — the vignette
  shipped with `fill = 2`, which on Godot 4.7.2 is `FILL_SQUARE`, not the `FILL_RADIAL`
  every comment described: axis-aligned square falloff bands peaking at ~15 % accent in
  the corners instead of the web's farthest-corner ellipse reaching 30 %. Fixed to
  `fill = 1` and re-measured (gradient corner alpha 0.149 → 0.302; screenshot corner
  mean RGB above) — the original "is the corner blue?" screenshot check could not see
  it, so the fix's verification asserts corner *intensity*. Same pass: the comments
  quoted the web ready label as `TIEMPO LISTO`, dropping the web's `— ESPACIO` suffix —
  fixed in `run.gd` and `docs/01-rules.md`. Otherwise clean: every `## web:` quote
  verified against the reference, no missing requirements, no scope creep, and the
  burst-at-player shape's second occurrence (`start_slip()` mirroring `hurt()`) stays
  inline until a third earns the helper.