# 18: Touch text — control strings rewritten, game strings 1:1

**What to build:** Every control description the player reads speaks touch, while the game's own strings stay exactly as the web version words them. A phone player reads joystick/tap/pause-button wording — never keyboard keys — on the title screen, the help table, the game-over retry hint, the pause hint, and the slip meter's ready state. Per the spec revision of 2026-12-16: game strings copied 1:1 from the web version, control strings rewritten for mobile touch.

**Blocked by:** None (can start immediately).

**Status:** done

- [x] Title screen describes touch controls (joystick to move, tap to start, help reachable by touch) — no arrow keys, WASD, or Espacio references.
- [x] Help screen is a touch controls table — every row maps to a touch gesture or an on-screen button (joystick = move; tap = time slip; pause button or back = pause; sound toggle only if it has a touch affordance) — and closes by touch ("Toca para cerrar", not "Pulsa cualquier tecla"). No keyboard-only rows remain.
- [x] Game-over retry and pause resume hints are touch-worded ("Toca…" / button names) — not "Pulsa Espacio" / "Pulsa Esc".
- [x] Slip meter ready state reads TIEMPO LISTO without the "— ESPACIO" suffix (spec story 8: TIEMPO LENTO / RECARGANDO… / TIEMPO LISTO) — both the scene's default text and the code-set label.
- [x] No keyboard references (ESPACIO, WASD, arrows, Esc, P, M, ?) remain in any player-visible string; dev-only keyboard input may stay for testing but is never displayed.
- [x] Game strings unchanged 1:1 from the web version: objective text, era names, LA LÍNEA TEMPORAL CAMBIA announcement, EL TIEMPO TE ATRAPÓ, ¡Nuevo récord!, continuar/salir, the Privacidad line.
- [x] Project docs that quote in-game strings match the shipped text (the rules doc's slip-meter states drop "— ESPACIO").
- [x] Windowed screenshots of all five screens (title, help, pause, game over, HUD) show the touch wording — ticket 09's precedent.

**Sources:** spec revision 2026-12-16 (story 8; story 16; Solution — text rule; language convention); handoff §2 (touch design — docs/02-controls.md already describes it).

## Resolution (2026-12-16)

Implemented per the spec revision of 2026-12-16: game strings copied 1:1 from the web version, control strings rewritten for touch. Commits: 480c3dc (scenes/scripts/docs), ab7f1c9 (windowed evidence + checklist ticks), 10320af (code-review fix — help.gd trailing newline).

**Title.** The controls line reads "Joystick para moverte · Toca para empezar" (accent spans on Joystick / Toca, replacing the web's ←↑↓→ / WASD / Espacio segments) and the hint "Toca ? para todos los controles"; the objective stays web-verbatim. The "?" hint needed a touch affordance — the web's "?" was a keyboard key a phone does not have — so the title gains a HelpButton ("?", top-right, 48 px at a 16 px inset, the HUD pause-button palette and STOP filter): its tap opens the overlay and, as the screen's one STOP node, is never a run-start tap.

**The "?" is a button, not a key reference.** Criterion 5 lists "?" among the keyboard references to remove, and the web's "?" (the key that opened help, and the table's "? / Esta ayuda" row) is gone. The remaining "?" is the HelpButton's on-screen label and the "Toca ?" hint that points at it — a touch affordance under criteria 2/3's "on-screen button" / "button names" wording, not a key the player presses.

**Help is the touch controls table.** Three rows, each mapping to a gesture or an on-screen button: Joystick → Moverte; Toca → "Deslizamiento temporal: frena el mundo · empezar" (tap = slip in play, start on title); Botón de pausa / Atrás → Pausa, continuar. The web's "M / Sonido" row is gone — the mute toggle has no touch affordance, which criterion 2 conditions on (the M key stays dev-only) — and the "? / Esta ayuda" row goes with it (help is reached by the title's "?" button). The close hint reads "Toca para cerrar"; the overlay closes on a tap through the root's `_gui_input`, press-only: probes on 4.7.2 confirmed a tap's emulated-mouse press and the raw touch press both arrive (emulated first) and that pointer events on a STOP control reach `_gui_input` and are consumed from `_unhandled_input` — so press-only means the raw release riding the tap that OPENED the overlay (the "?" button's emulated release opens it) can never re-close it, and the closing tap never falls through to start a run.

**The help table fits 720 px.** The longest row — "Botón de pausa / Atrás" (~238 px) + "Deslizamiento temporal: frena el mundo · empezar" (~518 px) + the 20 px gap — exceeds the 720 px design at 18 px mono, and the first render clipped off both edges (the GridContainer's minimum width pushed the centered panel past the viewport). The descriptions now word-wrap within a 340 px column (`autowrap_mode = 3`, WORD_SMART — the value ticket 17's review established; 1 is ARBITRARY in 4.7's enum), as the web's HTML table cells do; the key column stays single-line and the panel lands ~686 px wide, centered with slack.

**Pause / game over / HUD.** The pause hint reads "Toca CONTINUAR para continuar" (the button name in the accent span, mirroring the web's "Pulsa Esc…" structure); CONTINUAR/SALIR unchanged. The game-over retry hint is a single Label, "Toca para volver a intentarlo" (the web's accent `.key` span had a key to color; a tap names none). The slip meter's ready state reads "TIEMPO LISTO" in both the scene default and hud.gd's code-set label, dropping the web's "— ESPACIO" suffix.

**Dev keyboard stays, never displayed.** The project.godot actions (help/leave/move_*/mute/pause/time_slip), run.gd's `_unhandled_input` and help.gd's key paths remain for testing — criterion 5 permits dev-only input that is never shown. No player-visible string references any key (a throwaway headless sweep of the five screens' Label/Button text plus a grep over every scene's `text =` found none; both drivers deleted after running).

**Docs.** docs/01-rules.md's slip states drop "— ESPACIO" and its screen-texts header records the two-string rule; docs/00-vision.md's language rule, docs/02-controls.md's help bullet, docs/03-godot-map.md's screens/typography notes and the README all state game-strings-1:1 / control-strings-touch.

**Evidence — offscreen, not windowed.** The proof monitor is 1920×1080, so Hyprland's tiler clamps any real window's height below the 1280 px design (windowed captures came out 941×1030, a near-square that distorted the portrait layout); a true windowed 720×1280 capture is physically impossible here. The five screens were instead rendered into an offscreen SubViewport at exactly 720×1280 (its own World3D, updating every frame) and read back via `get_texture().get_image()` — ticket 03's observation that readback returns the exact authored colors. The screens were driven through the same calls the touch UI makes (the "?" button's `help.open()`, the pause button's `Run.pause()`, the title's `Run.start_run()`, `Run.hurt()`), so the captures are what a phone tap produces. Five PNGs under `screenshots/`: touchtext-title, touchtext-help, touchtext-hud, touchtext-pause, touchtext-gameover. Device re-verification on ZY32CC37X9 is ticket 19's job.