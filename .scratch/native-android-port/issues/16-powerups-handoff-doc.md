# 16: Powerups handoff doc finalized

**What to build:** A future powerups agent can start from the doc alone: the handoff doc maps the five proposed powerups onto the shipped port's actual anchors — spawn timer, effect timers, pickup pattern — and states the constraints and what the port deliberately left untouched.

**Blocked by:** 13 — Device verification on ZY32CC37X9.

**Status:** ready-for-agent

- [ ] The powerups handoff doc (stubbed in ticket 01's docs split) finalized against the shipped code: the separate powerup spawn timer anchor in the spawner (~12 s, one in field), the run effect timers consumed in hurt/score, and the fragment pickup pattern to copy.
- [ ] The five proposed powerups documented (shield, temporal field, fragment magnet, score ×2, extra life) with their spawn rules and the HUD indicator requirement.
- [ ] Constraints for the future agent recorded: one Godot project; don't touch input/HUD without coordination; use the run's seeded RNG; test on the real device with clean logcat; update the docs.
- [ ] Anchors described by role, not line numbers; the doc states the port did not refactor the game loop.

**Sources:** spec (Out of Scope — powerups anchors); handoff §5, F8.