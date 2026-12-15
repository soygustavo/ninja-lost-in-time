# 08: Fragmentos, scoring, streak, record

**What to build:** The scoring goal beyond surviving: time fragments appear in the field, picking them up awards streak-scaled points with a 4 s streak window, survival adds points per second, and the best score persists on the device across sessions. The game-over screen now tells the whole story — time, fragments, record, ¡Nuevo récord!

**Blocked by:** 07 — AÑO 3026: drones + bullets.

**Status:** ready-for-agent

- [ ] Fragmentos: spawn every 3.2 s at a random position > 3 u from the player; max 3 in field; 9 s life with blinking in the last 2 s; pickup at xz distance < ~1.05.
- [ ] Scoring: survival +10 points/second; pickup `40 + 15·min(streak, 8)`; streak continues when a pickup lands within 4 s of the previous one; cyan burst on pickup. (The two-note streak tone arrives with ticket 10.)
- [ ] Record saved in a ConfigFile under `user://` (the native counterpart of the web's localStorage) and shown on the game-over screen.
- [ ] Game over shows "Sobreviviste N segundos · M fragmentos recogidos", the record, and "¡Nuevo récord!" when beaten.

**Sources:** spec (Fragmentos/scoring); handoff §1 (Fragmentos de tiempo), F3.