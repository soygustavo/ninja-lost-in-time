# 12: Polish pass

**What to build:** The port looks like the web version: the fixed dark palette everywhere, glow that makes only emissives bloom, player aura + light, particle bursts where the web bursts, an adaptive launcher icon derived from the web game's icon, and a dark splash. Carries the one deferred decision — light theme vs dark-only — which must be asked, never decided silently.

**Blocked by:** 11 — Touch controls.

**Status:** ready-for-agent

- [ ] HITL: the user is asked light-theme (follow-the-system, ~#eceff4 background) vs dark-only BEFORE implementing it; the answer is recorded.
- [ ] Fixed dark palette consistent everywhere: background #1a1b26, foreground #a9b1d6, accent #7aa2f7, muted #414868, red #f7768e, green #9ece6a, yellow #e0af68, blue #7aa2f7, magenta #ad8ee6, cyan #449dab, orange #eb927b.
- [ ] WorldEnvironment glow (threshold ~0.78, strength ~0.6): only emissives bloom.
- [ ] Player ground aura ring + following point light (intensity ~30 dark theme, ~8 if the light theme was chosen; range ~10, decay 2).
- [ ] Reusable pool of one-shot GPUParticles3D bursts, used by hits, pickups, era dissolves and the slip ring.
- [ ] Adaptive icon derived from the web game's `icon.svg` (adaptive foreground/background ≥ 432×432, critical artwork inside the 66 dp safe-zone circle); dark-theme splash; the project sets its own export filters instead of packing everything.

**Sources:** spec (Rendering, Store assets, Out of Scope — light theme); handoff §1 (Colores), F6.