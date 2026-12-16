# 18: Touch text — control strings rewritten, game strings 1:1

**What to build:** Every control description the player reads speaks touch, while the game's own strings stay exactly as the web version words them. A phone player reads joystick/tap/pause-button wording — never keyboard keys — on the title screen, the help table, the game-over retry hint, the pause hint, and the slip meter's ready state. Per the spec revision of 2026-12-16: game strings copied 1:1 from the web version, control strings rewritten for mobile touch.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [x] Title screen describes touch controls (joystick to move, tap to start, help reachable by touch) — no arrow keys, WASD, or Espacio references.
- [x] Help screen is a touch controls table — every row maps to a touch gesture or an on-screen button (joystick = move; tap = time slip; pause button or back = pause; sound toggle only if it has a touch affordance) — and closes by touch ("Toca para cerrar", not "Pulsa cualquier tecla"). No keyboard-only rows remain.
- [x] Game-over retry and pause resume hints are touch-worded ("Toca…" / button names) — not "Pulsa Espacio" / "Pulsa Esc".
- [x] Slip meter ready state reads TIEMPO LISTO without the "— ESPACIO" suffix (spec story 8: TIEMPO LENTO / RECARGANDO… / TIEMPO LISTO) — both the scene's default text and the code-set label.
- [x] No keyboard references (ESPACIO, WASD, arrows, Esc, P, M, ?) remain in any player-visible string; dev-only keyboard input may stay for testing but is never displayed.
- [x] Game strings unchanged 1:1 from the web version: objective text, era names, LA LÍNEA TEMPORAL CAMBIA announcement, EL TIEMPO TE ATRAPÓ, ¡Nuevo récord!, continuar/salir, the Privacidad line.
- [x] Project docs that quote in-game strings match the shipped text (the rules doc's slip-meter states drop "— ESPACIO").
- [x] Windowed screenshots of all five screens (title, help, pause, game over, HUD) show the touch wording — ticket 09's precedent.

**Sources:** spec revision 2026-12-16 (story 8; story 16; Solution — text rule; language convention); handoff §2 (touch design — docs/02-controls.md already describes it).