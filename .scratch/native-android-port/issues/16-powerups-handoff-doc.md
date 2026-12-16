# 16: Powerups handoff doc finalized

**What to build:** A future powerups agent can start from the doc alone: the handoff doc maps the five proposed powerups onto the shipped port's actual anchors — spawn timer, effect timers, pickup pattern — and states the constraints and what the port deliberately left untouched.

**Blocked by:** 13 — Device verification on ZY32CC37X9.

**Status:** done

- [x] The powerups handoff doc (stubbed in ticket 01's docs split) finalized against the shipped code: the separate powerup spawn timer anchor in the spawner (~12 s, one in field), the run effect timers consumed in hurt/score, and the fragment pickup pattern to copy.
- [x] The five proposed powerups documented (shield, temporal field, fragment magnet, score ×2, extra life) with their spawn rules and the HUD indicator requirement.
- [x] Constraints for the future agent recorded: one Godot project; don't touch input/HUD without coordination; use the run's seeded RNG; test on the real device with clean logcat; update the docs.
- [x] Anchors described by role, not line numbers; the doc states the port did not refactor the game loop.

**Sources:** spec (Out of Scope — powerups anchors); handoff §5, F8.

## Resolution (2026-12-16)

`docs/05-powerups-handoff.md` is finalized against the shipped code (commit 5117dbc); the doc is
the handoff F8 deliverable and a future powerups agent can start from it alone. Blocked-by 13 was
already done (device verification on ZY32CC37X9) when this ticket ran.

- **Anchors, described by role — and honest about what the port ships.** The port ships no powerup
  code; the doc says so and maps the five proposals onto the real seams: the spawner's two
  independent timers today (enemies: 2.2 s grace → `lerp(1.5, 0.55, d)`, cap 14; fragments: 2.0 s
  first → 3.2 s, cap 3; both on `delta * Run.world_scale`, both reset on `run_started`) — the
  powerup timer is the **third** independent timer joining them, ~12 s, one in field; the run
  effect-timer pattern (`slip_time`/`slip_cd`, `invincible`, `streak_timer`, `era_timer`: real-delta
  countdowns, wiped in `_reset_run_slate()`, broadcast via `Run` signals) with the consumption
  sites named — `hurt()` for the shield, the survival score line + `collect_fragment()` for the ×2,
  `world_scale` for the field (must compose with the slip, which is today its only writer), `lives`
  for the extra life; and the `pickup.gd` pattern to copy.
- **One correction to the handoff's wording:** pickup is **not** an `Area3D` — the port (like the
  web) uses a manual xz squared-distance check (`dx²+dz² < 1.1`), because the ninja has no physics
  body for an Area3D to monitor (docs/03 codified this in ticket 04). The doc flags the correction.
- **The five powerups** keep the handoff §5 rules verbatim (shield = next hit, not the web's timed
  bubble; field 0.5 for 3 s stackable to 0.3; magnet 5 s; ×2 for 8 s; extra life cap 5) plus the
  spawn rules and the HUD `#power-tag` indicator requirement (IGNORE mouse_filter so taps still
  fall through; portrait layout per the spec revision; extra lives above 3 need coordinated HUD
  work — the HUD paints exactly three rhombs).
- **The deliberate gaps are listed** where the code flags them: the ×2 scoring sites, the title
  chi hint, the help powers paragraph, the HUD power-tag, the reserved YELLOW palette entry. The
  web's own chi powers (KATANA/BARRERA/IMÁN/x2) are recorded as prior art only — a different set,
  never a source of authority for numbers.
- **Spec revision 2026-12-16 applied** where the doc touches orientation/controls: portrait-only
  and touch-adapted text rules (superseding the handoff's wording). Note for the orchestrator:
  `project.godot` (`window/handheld/orientation=4`) and `docs/04-android.md` still say landscape —
  the portrait switch is outside this doc-only ticket's scope.
- Code-review pass (standards + spec axes): no findings, no fix commits.