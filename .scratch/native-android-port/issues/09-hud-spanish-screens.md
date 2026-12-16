# 09: HUD + Spanish screens + Privacidad line

**What to build:** The game speaks Spanish exactly as the web version does: a HUD with life rhombs, score, era name and slip meter; title, pause and help screens with web-verbatim text; and a static "Privacidad" line that satisfies Play's in-app privacy requirement without any web link.

**Blocked by:** 08 — Fragmentos, scoring, streak, record.

**Status:** done

- [x] HUD: life rhombs, score, current era name (ÉPOCA FEUDAL / EDÔ SOMBRÍO / AÑO 3026), slip meter with the TIEMPO LENTO / RECARGANDO… / TIEMPO LISTO states.
- [x] Screens: title (NINJA DEL TIEMPO + objective + controls), pause (PAUSA + continuar/salir), game over, help (controls table) — all Spanish text copied 1:1 from the web version.
- [x] Static Spanish "Privacidad" line (credits or pause menu) stating the game collects no personal data — no web link inside the game.
- [x] Pause reachable (keyboard for dev; the Android back button arrives in ticket 11); continuar resumes the run, salir exits to the title.

Note (ticket 06 review): the port boots straight into PLAYING without a
`start_run()`, so the first round shows no "LA LÍNEA TEMPORAL SE ROMPE" sign
(the web's `reset()` shows it at load); retries do. The title screen
transitioning through `start_run()` restores it — verify it fires there.

**Sources:** spec (HUD, screens, Privacy in-app element); handoff §1 (Texto de pantallas), F4.

## Resolution (2026-12-16)

The Spanish suite is built with every string and style copied 1:1 from the web
reference (`~/Games/vibes/chrono-ninja/index.html`, living source of truth —
`#hud`/`#slip-wrap` lines 11/21–30/42–43, the screens 47–79, the `.screen`
styles 12–18, `updateHud`/`draw()`'s tail, `reset()`) and verified with a
throwaway 159-assertion checker driving the real scene plus windowed
screenshots of all five screens (both deleted after passing — tickets 03–08
precedent).

- **Scenes/scripts:** `scripts/hud.gd` + `scenes/hud.tscn` (the HUD),
  `scripts/title.gd` + `scenes/title.tscn`, `scripts/pause.gd` +
  `scenes/pause.tscn`, `scripts/help.gd` + `scenes/help.tscn`,
  `scripts/run.gd` (TITLE boot, `has_record`, `format_score`,
  `exit_to_title`, `resume`, `_toggle_pause`, `ui_is_modal`, the state keys),
  `scripts/game_over.gd` + `scenes/game_over.tscn` (format_score, modal
  guard, `shows_state`, the screen group, the retry line's accent key),
  `scenes/main.tscn` (paint order Hud < EraBanner < SlipOverlay < GameOver <
  Title < Pause < Help), `project.godot` (pause/leave/help actions + the
  project font), `docs/03-godot-map.md` (HUD/screens/typography bullets).
- **HUD:** lives ride `lives_changed` (rhombs on/off — the web's
  `updateLives()`); score/MEJOR/era tag/meter re-read `Run` per frame like
  the web's `draw()` tail, each write guarded. Meter fill
  `-230·(1-fill)` with accent while ACTIVE, green when READY **and** playing
  (the web's `.ready` class needs `state === 'playing'`), muted otherwise.
  The rhombs' 10 px box-shadow, the fill's 12 px glow and the power tag wait
  for tickets 12/16; letter-spacing has no Label equivalent (era_banner's
  note).
- **MEJOR / format_score:** the ticket-08 resolution deferred the locale
  question here — settled as the plain integer (`str(floori(value))`, the
  web's `Math.floor` minus `toLocaleString()`), so the HUD and the game-over
  record line read the same; `has_record` keeps the em dash until a record
  exists (web: `best === null`).
- **Title:** starts the run on the web's action (Space/Enter via `ui_accept`,
  or a left click) and consumes it, so it never doubles as a slip; the panel
  is full-width with two expanding spacers because the web's `.screen > div`
  is fit-content clamped to the viewport and the objective's max-content
  (~1400 px) exceeds every target window — the web panel is viewport-wide
  there and wraps inside it, and so is this one, on any window. The banner
  note verified: title→`start_run()` signs "LA LÍNEA TEMPORAL SE ROMPE"
  behind the fresh world like the web's `reset()`.
- **Pause:** PAUSA + the web's hint + the handoff §2 CONTINUAR/SALIR buttons
  (palette-styled, `focus_mode NONE` so a stray Space never re-triggers one)
  + the static Privacidad line (13 px dim, wording from the approved policy
  draft, **no web link** — the spec's in-app privacy element).
- **Help:** opens on `?` whenever the run is not playing, closes on any key
  (echoes ignored — web `KEY_REPEAT = false`); joins the `screen` + `modal`
  groups, hides the sibling screen while open and restores the state's screen
  on close (the web's `show()` keeps exactly one `.show`). Its root is the
  suite's only `mouse_filter STOP` — a deliberate divergence from the web's
  `pointer-events: none` quirk, through which a click reaches the pause
  buttons behind the help.
- **Deliberate string exclusions, all flagged in the scripts:** the title's
  chi-powerups paragraph and the help's powers paragraph (powerups are
  docs/05, ticket 16); the help's "M / Sonido" row (audio is ticket 10); the
  help's "volver a todos los juegos" and the pause's "Pulsa Q para volver a
  Game Vibes" (a Game Vibes trip the native port has no launcher for — the
  web hides the Q line at `history.length <= 1`; salir lands on the title).
- **Typography:** `assets/fonts/JetBrainsMonoNerdFont-Regular.ttf` (+ OFL.txt)
  as `gui/theme/custom_font` — the built-in font lacks the `←↑↓→` glyphs the
  web texts use and `fc-match monospace` resolves to that face, matching the
  web's `ui-monospace` stack. The web's inline `.key` accent spans are one
  centered HBox of per-segment Labels: **a Label has no BBCode** (`bbcode_enabled`
  is RichTextLabel-only and silently ignored in a scene), and an **HBox
  defaults to `mouse_filter PASS`**, so the screen HBoxes say IGNORE explicitly
  like every other screen node.
- **Engine facts settled while probing:** `_unhandled_input` propagates in
  reverse tree order (Help sees a key first, the Run autoload last — a screen
  that acts consumes it, so the start key never doubles as a slip; `ui_is_modal()`
  is the belt-and-braces); `push_input` is synchronous; the built-in
  `ui_accept` matches on `keycode` while the project's custom actions match on
  `physical_keycode`.
- **Code-review pass:** no hard standards violations and no missing criteria;
  the judgement calls left unfixed (scene scaffolding/PanelBg duplication
  across the four screen scenes, `shows_state(state: int)` against the
  untyped screen-group contract, help's `has_method` guard) are noted in the
  review.