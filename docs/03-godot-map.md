# 03 — Godot implementation map

> Split from the handoff doc §3 into English per ticket 01. Module names and seams here are the
> stable anchors later tickets build on; the powerups handoff (ticket 16) depends on them staying
> intact.

- **Autoload `run.gd`**: run state (title/playing/paused/over), score, best
  (`ConfigFile` `user://chrono-ninja.cfg`), `elapsed`, era, `world_scale`, the time-slip
  machine (`slip_time`/`slip_cd`, `slip_state()` for the HUD meter, `slip_started`/
  `slip_ended` for the vignette and audio), seeded RNG (`RandomNumberGenerator`; optional
  seed via command line `--seed=N` for tests).
- **`player.gd`**: movement with real delta; reads the input vector from the touch control or the
  keyboard.
- **Enemies as scenes** — a plain `Node3D` + script: `shuriken.gd`, `chaser.gd`, `drone.gd`,
  `bullet.gd`. Contact is a manual xz squared-distance check against the player using the
  threshold in [01-rules.md](01-rules.md)'s collision table (shuriken: `dx²+dz² < 0.8`), **not**
  `Area3D` monitoring — the web reference runs the same distance test, and `Area3D` couldn't express
  a squared threshold without a manual check anyway. All multiply their delta by `run.world_scale`
  in `_physics_process`.
- **`spawner.gd`**: spawn and fragment timers per the formulas in [01-rules.md](01-rules.md);
  spawns at the edges; cap of 14.
- **`pickup.gd` (fragment)**: plain `Node3D` + a manual xz squared-distance pickup
  check (`dx²+dz² < 1.1`, the web's test — the same pattern as the enemies above, and the
  ninja has no physics body for an `Area3D` to monitor), life, blinking, streak and scoring
  via `run.gd`.
- **HUD `Control`** (`hud.gd` + `hud.tscn`): life rhombs (`Polygon2D` diamonds + `Line2D`
  off-outlines), score, era tag, MEJOR line, slip meter — visible on every screen, like
  the web. Paint order is the web's DOM order — hud < era banner < slip vignette <
  screens — so the HUD joins `main.tscn`'s Control tree **before** `EraBanner`/
  `SlipOverlay`. A `CanvasLayer`-based HUD (layer ≥ 1) paints over the vignette and the
  scene-level screens, breaking that stack; keep the whole UI in one stacking context
  unless the vignette and screens move onto `CanvasLayer`s around it.
- **Slip vignette (`slip_overlay.gd` + `slip_overlay.tscn`)**: full-screen radial-gradient
  `TextureRect` (transparent center → accent 30 % at the corners; the web's `#slipfx`),
  faded over 0.3 s by `Run.slip_started`/`slip_ended`/`run_started`, `mouse_filter IGNORE`
  so taps fall through. Sits between gameplay and the screens.
- **Era banner (`era_banner.gd` + `era_banner.tscn`)**: the web's `#era-banner` announcement —
  a full-width Label whose top edge sits at 15 % of the viewport height (the web's `top: 15%`),
  accent text, `mouse_filter IGNORE`. Shows "LA LÍNEA TEMPORAL CAMBIA · <name>" on
  `Run.era_changed` and "LA LÍNEA TEMPORAL SE ROMPE" on `run_started` (the web's `reset()`
  sign before every round), fading in over the web's 0.5 s, holding until its 2.2 s timeout,
  then fading out. It joins `main.tscn` **before** SlipOverlay — the web DOM order is
  hud < era-banner < slipfx < screens, so the vignette paints over the sign.
- **Screens** as `Control` panels — `title`, `pause`, `game_over`, `help` — with the
  Spanish texts of [01-rules.md](01-rules.md) (game strings web-verbatim; control strings
  touch-adapted — ticket 18, spec revision 2026-12-16), added after `SlipOverlay` so
  they paint above it (help last = topmost). Each screen joins the `screen` group and
  answers `shows_state(state)`; the help overlay joins the `modal` group while open (its
  root is the suite's only `mouse_filter STOP`) and hides its siblings, restoring the
  state's screen on close — the web's `show()` keeps exactly one screen up. The pause
  screen carries the static Privacidad line (the spec's in-app privacy element — no web
  link). Input: on touch the title starts the run on a tap/click, and the help overlay
  opens from the title's "?" button (ticket 18) when the run is not playing and closes on
  a tap; the dev keyboard paths stay (`pause` Esc/P and `leave` Q in `run.gd`,
  `ui_accept` start, `help` Slash open / any key close).
- **Typography**: `assets/fonts/JetBrainsMonoNerdFont-Regular.ttf` (OFL — license beside
  it) as `gui/theme/custom_font`: the web's `ui-monospace` stack resolves to that face;
  it originally also carried the `←↑↓→` arrow glyphs, which left the UI with ticket 18's
  touch text.
- **Vortex**: 3 point-rings on the ground orbiting (speeds +0.1, −0.16, +0.24; 110/80/50 points)
  with `MultiMeshInstance3D` or `GPUParticles3D`; ambient dust (`GPUParticles3D`, ~130 rising
  particles).
- **Particle bursts**: a pool of reusable one-shot `GPUParticles3D` (one per event).
- **Audio** (`audio.gd` autoload): synthesize at startup in GDScript (`AudioStreamWAV` filling
  PCM) the cues of [01-rules.md](01-rules.md) (pickup with streak tone, hit, slip down/up, era
  chord, drone shot, fragment shimmer). No external files: self-contained project. The run's
  signals (`slip_started`/`slip_ended`/`era_changed`/`fragment_collected`/`hit_landed`) carry the
  cues; the spawner calls `Audio.drone_shot()`/`Audio.shimmer()` where the web fires them. Audio
  unlocks on the first touch (the web's AudioContext gesture gate — keys and clicks unlock too)
  and the `mute` action (M) toggles mute, persisted in the run's ConfigFile like the web's
  localStorage entry.
- **Bloom**: `WorldEnvironment` with glow tuned (high threshold ~0.78, strength ~0.6) so only
  emissives bloom.
- **Touch controls** (`touch.gd` autoload + `joystick.gd` visual, ticket 11): the phone input
  layer of [02-controls.md](02-controls.md) — a floating joystick (a touch that moves more than
  24 px anchors the stick at the thumb's landing point; analog 0..1 vector = dist/64 clamped,
  zero on release) and a tap-anywhere time slip (<200 ms, never past the anchor threshold), each
  touch tracked by its own index so one finger steers while another taps; tracking lives only
  while PLAYING and `state_changed` wipes the slate. The run-starting finger is slip-immune: the
  engine delivers the emulated mouse that started the run **before** the raw touch that spawned
  it (4.7.2 input.cpp `_parse_input_event_impl`), so that finger's raw down lands after
  `start_run()` — it may steer, but its release is never a slip. `player.gd` reads
  `Touch.move_vector()` ahead of the keyboard. The joystick visual re-reads the autoload every
  frame and joins `main.tscn` between SlipOverlay and the screens (`mouse_filter IGNORE`); the
  HUD's pause button (top-right, STOP) consumes its own touch. The Android back button arrives
  as `NOTIFICATION_WM_GO_BACK_REQUEST` (propagated to every node; `quit_on_go_back` off) and
  opens pause, never exiting a run. Android fullscreen (`window_set_mode`) is the immersive
  "no system gestures in the play area" contract. `window/stretch` canvas_items + expand keeps
  the thresholds and the UI scaled on high-DPI phones — input coords arrive in stretched
  viewport space (viewport.cpp `_make_input_local`). The design resolution is portrait
  `720×1280` (ticket 17, spec revision 2026-12-16), so on the proof phone the stretch is 1:1 and
  the touch thresholds and HUD labels keep the pixel sizes the device passes verified.
- **RNG**: every spawn uses the run's RNG (determinism for seeded tests).