---
Type: spec
Labels: ready-for-agent
Date: 2026-12-15
Updated: 2026-12-16
---

# Spec: Ninja del Tiempo → native Android port (Godot 4)

Synthesized from the closed wayfinder map [Chrono Ninja → native Android port (Godot 4)](../chrono-ninja-native/map.md), its four resolved tickets, the handoff doc (`/home/gus/.opencode/plan/chrono-ninja-native.md`), and the two research findings. Every decision below was already approved with the user; do not re-decide without asking. Revision 2026-12-16 (user change request): the game runs portrait-only, and the in-game text is updated for the mobile touch version — these two points supersede the handoff doc and map wording wherever they conflict.

## Problem Statement

The user has "Ninja del Tiempo", an arena-survival game that exists only as a browser game — a single HTML file with Three.js, played on the desktop through the Game Vibes launcher. It needs a keyboard and a desktop browser; there is no way to play it on an Android phone. The user wants the game on their phone and published on Google Play as a native Android app, keeping the story and the rules exactly as they are, so fans of the web version get the same game adapted to touch.

Google Play's 2026 requirements make this non-trivial: new apps must be AABs, target API 36, be 16 KB page-aligned, pass a 12-tester × 14-day closed test on a brand-new personal account, and carry a privacy policy even when they collect no data. The Godot toolchain on this machine was unproven until the wayfinder map proved it.

## Solution

A native Godot 4 Android port of the web game, built in this repo (`/home/gus/Work/ninja lost in time/`), exported as a signed AAB ready for Google Play:

- Same game: the same arena, the same three eras and their enemies, the same fragmentos (time fragments), vidas (lives), and deslizamiento temporal (time slip) — every rule copied 1:1 from the web reference, the living source of truth.
- New input layer only where the platform forces it: floating joystick for movement, quick tap anywhere on the screen for time slip, multitouch, back button → pause — all designed for one-thumb play in portrait.
- All in-game text in Spanish: the game's own wording copied 1:1 from the web version, and every control description rewritten for mobile touch (floating joystick, tap for time slip, pause/back — no keyboard or mouse references); fixed dark palette; audio synthesized in code (self-contained project); adaptive icon derived from the existing `icon.svg`.
- Release mechanics that satisfy Play's gates: a gradle pipeline emitting a signed AAB (arm64-v8a + x86_64) with targetSdk 36 and verified 16 KB alignment; the privacy policy published on GitHub Pages before the listing; a static in-app "Privacidad" line.

Every decision shaping this port was made in the closed wayfinder map: the toolchain was proven end-to-end on this machine and on the real device ([Prove the Godot → Android toolchain end-to-end](../chrono-ninja-native/issues/01-toolchain-proof.md)), the release path is locked ([Decide the release path](../chrono-ninja-native/issues/03-release-path.md)), the Play requirements are mapped ([What Google Play requires in 2026](../chrono-ninja-native/issues/02-play-requirements.md)), and the privacy policy is approved ([Privacy policy: where it lives, what the app says](../chrono-ninja-native/issues/04-privacy-policy.md)). Execution follows the handoff doc's F1–F8 checklist without re-deciding anything — except the two user-requested revisions of 2026-12-16 noted above (portrait-only orientation, touch-adapted in-game text). The one open item — light theme vs dark-only — is deliberately deferred to polish (F6): ask the user at polish time, never decide it silently.

## User Stories

Player (Android phone user):

1. As a phone player, I want to launch the game from my Android home screen, so that I can play without a browser or a desktop.
2. As a player, I want the game to run fully offline with zero Android permissions, so that I can play anywhere and know nothing about me leaves the device.
3. As a player, I want a floating joystick that anchors where I touch, so that I can move my thumb without hunting for a fixed control.
4. As a player, I want analog movement (the stick's magnitude counts), so that I can creep to dodge precisely instead of always running at full speed.
5. As a player, I want a quick tap anywhere on the screen to trigger time slip, so that I can use my ability without moving my movement thumb.
6. As a player, I want multitouch (move with one finger, tap with another), so that controls never fight each other in intense moments.
7. As a player, I want time slip to slow the world to 30 % for 2.4 s with an 8 s reload, so that dodging is a limited skill, not invulnerability.
8. As a player, I want a slip meter showing TIEMPO LENTO / RECARGANDO… / TIEMPO LISTO, so that I always know when my ability is ready.
9. As a player, I want the world to shift through three eras every 22 s — ÉPOCA FEUDAL, EDÔ SOMBRÍO, AÑO 3026 — so that the "ninja lost in time" story unfolds while I play.
10. As a player, I want an on-screen announcement when the timeline changes (LA LÍNEA TEMPORAL CAMBIA · <name>), so that I understand the threat I face has changed.
11. As a player, I want era-specific threats — shurikens from the edges, homing samurai specters, orbiting drones that fire — so that each era demands different counterplay.
12. As a player, I want time fragments to appear in the field (up to 3, with a pickup streak bonus), so that I have a scoring goal beyond surviving.
13. As a player, I want 3 lives with 1.6 s of blinking invulnerability after a hit, so that I get fair recovery time instead of instant chain-deaths.
14. As a player, I want a game-over screen — EL TIEMPO TE ATRAPÓ — with my survival time, fragments collected, the record, and a retry, so that I understand how I lost and want another run.
15. As a player, I want my best score saved locally on the device, so that my record persists across sessions without an account.
16. As a player, I want every screen's text in Spanish — the game's wording exactly as the web version words it, and the control descriptions rewritten for touch (joystick, tap, pause) — so that the native port feels like the same game played on a phone.
17. As a player, I want the Android back button to open pause rather than quit, so that I never lose a run by accident.
18. As a player, I want a pause screen with continuar/salir, so that I can stop a run safely and deliberately.
19. As a player, I want synthesized audio cues — slip whoosh down/up, pickup chime that rises with the streak, hit noise, era chord, drone shot — so that the game gives me the same feedback as the web version.
20. As a player, I want the game locked to portrait orientation — it must never rotate to landscape — and a HUD readable at phone size (life rhombs, score, era, slip meter under my thumb), so that I can play comfortably one-handed in portrait.
21. As a player, I want a static "Privacidad" line stating the game collects no personal data, so that I am informed and the store requirement is met in-app.
22. As a player, I want smooth performance on my phone — no FPS drop over a 10-minute session — so that the game is fun rather than frustrating.
23. As a player, I want audio to unlock on the first touch, so that sound works the first time I play despite Android's audio restrictions.

Developer (the agent executing the port):

24. As the developer executing this port, I want a toolchain already proven on this machine (Godot 4.7.2, pinned JDK/SDK/env quirks, test-triangle build validated on the phone), so that I don't re-debug the build pipeline before writing gameplay.
25. As the developer, I want every game rule extracted from the web reference with exact formulas, so that parity is verifiable rather than guessed.
26. As the developer, I want a seeded run RNG (optional `--seed=N` command line), so that runs are reproducible for testing and debugging.
27. As the developer, I want all audio synthesized at startup in code, so that the project stays self-contained with no external asset files.
28. As the developer, I want stable anchors for a future powerups pass (separate powerup spawn timer, run effect timers consumed in hurt/score), so that a later agent can extend the game without refactoring the port's loop.
29. As the developer, I want the release artifact to verify itself (signature, targetSdk, 16 KB alignment on the built AAB), so that I never ship a Play gate failure on trust.

Store owner (the user):

30. As the store owner, I want a signed release AAB built from my own upload keystore (which lives outside the project, with its password only in my password manager), so that I can submit under Play App Signing without exposing secrets to any session.
31. As the store owner, I want incrementing versionCode from 1 and semver versionName, so that every future Play upload is unambiguous.
32. As the store owner, I want a listing asset pack — adaptive icon from `icon.svg`, 512×512 store icon, feature graphic, per-era screenshots, title/description drafts — so that Play app setup is fast.
33. As the store owner, I want the privacy policy published on GitHub Pages (approved text, refreshed date) before the listing, so that the Console designated field is satisfied.
34. As the store owner, I want the calendar mapped — build → account registration → 14-day closed test → production application → live — so that I know what comes next and when the app can go live.

Closed-test tester:

35. As a closed-test tester, I want an installable test build on my own phone, so that I can play genuinely during the 14-day testing window.

Future powerups agent:

36. As the future powerups agent, I want the port's input and HUD left intact and the anchors documented, so that I can add the five proposed powerups without conflicts.

## Implementation Decisions

Engine, project, and scope

- Godot 4 (pacman `godot` 4.7.2-2 + official 4.7.2-stable export templates); Unity rejected on account/license/weight grounds; native port, not WebView.
- Project root is this repo (`/home/gus/Work/ninja lost in time/`); the handoff doc's original `/home/gus/Work/chrono-ninja/` is superseded. The web game (`~/Games/vibes/chrono-ninja/`) is the living reference for the rules and is never edited in this effort.
- Story and rules preserved 1:1; only the input layer and the skin change. In-game text is Spanish: the game's wording copied 1:1 from the web version, and all control text rewritten for mobile touch (no keyboard/mouse references anywhere). Project docs are split into a `docs/` folder per handoff F1 (vision, rules, controls, Godot map, Android, powerups handoff, verification).

Game modules (built in the handoff's F2–F4 order)

- Run-state autoload: state machine (title/playing/paused/over), score, best score in a ConfigFile under `user://`, elapsed time, current era, `world_scale`, seeded RNG — all spawns draw from the run's RNG for determinism; optional `--seed=N` command line for testable seeds.
- Player: 8.5 u/s analog movement on real delta, clamped to the arena (half-width 9 units, minus 0.6); damped wrap-around-angle orientation toward movement; run bob, opposite-phase legs/arms, fluttering headband ribbons; capsule/sphere/torus rig with emissive headband + scarf, light visor, katana on the back; ground aura ring + following point light; 1.6 s blinking invulnerability after a hit.
- Time slip: 2.4 s duration, 8 s reload; applies `world_scale = 0.3` as a delta multiplier to enemies, projectiles, and spawn timers only (the player uses real delta); grants no invulnerability — evasion is skill; blue vignette/overlay + particle ring on activation; meter label states; synthesized pitch-down (980→120 Hz) on activation and pitch-up (180→760 Hz) on end.
- Enemies as Area3D scenes, each multiplying its physics delta by `world_scale`: shurikens (straight flight from an edge toward the spawn-time player position with decreasing spread, 16 rad/s spin, 12 s life), Edo specters (accelerating homing with velocity lerp, bob, 15 s life), 3026 drones (float at y ≈ 1.7, keep a 5–8 unit distance band with lateral orbit, fire every 2.1 − 0.8·d + rand·0.6 s when within 13 units, 20-unit life) plus emissive orange bullets (speed 6 + 2.5·d, 5 s life). All formulas per handoff §1.
- Spawner: difficulty `d = min(1, elapsed/100)`; spawn interval `lerp(1.5, 0.55, d)`; 2.2 s opening grace; simultaneous-enemy cap 14; despawn beyond arena + 4; fragments spawn every 3.2 s at random positions > 3 u from the player, max 3 in field, 9 s life with blinking in the last 2 s.
- Fragmentos (scoring): survival +10 points/second; pickup scoring `40 + 15 · min(streak, 8)` with a 4 s streak window, two-note tone scaled by streak, cyan burst; record persisted through the run autoload.
- Era rotation every 22 s: dissolve current enemies and projectiles with bursts, announcement sign, 330/415/494→622 Hz chord.
- Damage: −1 life, camera shake 0.5, red burst, 0.35 s noise + sawtooth 200→55 Hz; at 0 lives the game-over screen with stats + record (+ ¡Nuevo récord! when beaten).
- Collisions are xz-only: enemy hit distance < 0.8, projectile < 0.42; the shuriken and the projectile are destroyed on hit.
- HUD (CanvasLayer Control): life rhombs, score, era name, slip meter — laid out for portrait. Screens as Control panels: title (objective + touch controls), pause (continuar/salir), game over, help (touch controls table: joystick to move, tap for time slip, pause/back button) — all Spanish text: web wording for the game's own strings, touch-adapted wording for controls.
- Atmosphere: 3 orbiting vortex point-rings on the ground (speeds +0.1 / −0.16 / +0.24; 110/80/50 points) via MultiMesh or GPUParticles3D; ~130 rising ambient dust particles; a reusable pool of one-shot GPUParticles3D bursts.
- Audio: every cue synthesized at startup into AudioStreamWAV PCM in GDScript (pickup with streak tone, hit, slip down/up, era chord, drone shot, fragment shimmer); no external files; audio unlocked on first touch.
- Rendering: fixed dark palette (background #1a1b26, foreground #a9b1d6, accent #7aa2f7, plus the red/green/yellow/magenta/cyan/orange listed in handoff §1); WorldEnvironment glow (threshold ~0.78, strength ~0.6) so only emissives bloom. The light theme (system-following, ~#eceff4 background) is deferred: ask the user at polish (F6), never decide it silently.

Touch input (design approved, handoff §2)

- Floating joystick: a touch that moves more than ~24 px anchors the stick at that point; analog 0..1 vector (magnitude counts — no full-speed running by accident); releasing returns it to 0.
- Tap = time slip: a touch under ~200 ms without movement, anywhere in the play area; distinguished from the joystick by movement and time thresholds.
- Multitouch: moving with one finger while tapping with another (independent touch IDs).
- UI buttons (pause, top-right) consume their own touch and never trigger slip.
- Android back button and the pause button both open pause (never direct exit); the pause screen offers continuar/salir.
- Implemented via InputEventScreenTouch/ScreenDrag in unhandled input; system gestures disabled in the play area; viewport scaling for high DPI.
- The Android 16 predictive-back fix (Godot #117653) is present in 4.7, but the proof device (Android 12) cannot exercise that path — re-check back-button behavior on an Android 16 device if one becomes available.

Android export — the proven pipeline (six pinned quirks from the toolchain proof)

- Editor settings: JDK is temurin-21 (`/home/gus/.local/share/mise/installs/java/temurin-21`); the system OpenJDK 27 kills gradle 8.11.1. SDK root is the user-writable `~/Android/Sdk` (licenses accepted; `/opt/android-sdk` is read-only). Exports run as `env -u ANDROID_HOME -u ANDROID_SDK_ROOT godot --headless …`.
- The gradle skeleton is installed headlessly with `--install-android-build-template` passed together with the export flag.
- Mandatory project settings: ETC2/ASTC texture compression on, project icon set — the Android export fails validation otherwise.
- Orientation: portrait only — the game must never rotate to landscape (project setting `display/window/handheld/orientation = portrait`). Note: the toolchain proof used Sensor Landscape, so this setting is changed for this port.
- Debug build: Godot's auto-generated debug keystore; package `com.apps77g.chrononinja` (renamed from the never-published `dev.omarchy.chrononinja`; permanent from first publication), no special permissions, portrait-only.

Release signing and AAB (locked by the release-path decision)

- The gradle pipeline emits the signed AAB directly: gradle build enabled, AAB export format, architectures arm64-v8a + x86_64; headless release export under the same env pattern as debug.
- Upload keystore at `~/.private/chrononinja/upload-keystore.jks` (outside the project; alias `upload`; RSA 2048; validity 10000 days), generated by the user in their own terminal so no password passes through an agent session; alphanumeric password (keystore password = key password, a Godot requirement), stored only in the user's password manager; it reaches headless exports via the export preset. If a git remote is ever added, gitignore the presets file or switch to the keystore-password environment variable.
- Play App Signing: Google holds the app signing key; the upload key is resettable via Console identity verification — losing the keystore file does not lose the app.
- Versioning: versionCode is a plain incrementing integer from 1 (one bump per Play upload); versionName is semver (1.0.0, 1.1.0, …).
- Play gates satisfied by the 4.7.2 toolchain: targetSdk 36 (the skeleton's default; an empty override is the correct setting), 16 KB alignment, 64-bit native code, minSdk 24.

Privacy (hosting + in-app, locked by the privacy-policy decision)

- Hosted policy: dedicated GitHub Pages repo `soygustavo/chrononinja-privacy` → `https://soygustavo.github.io/chrononinja-privacy/`, created and Pages-enabled via `gh` (authenticated as soygustavo) by the execution session; public, active, no PDF, no geofencing — satisfies the Play designated-field rule.
- Content: the user-approved draft (bilingual, Spanish block first, no contact email) published as the repo's `index.html`; refresh the "last updated" date on the day of publication; publishing happens before the Play listing.
- In-app element: a static Spanish "Privacidad" text line (credits or pause menu) stating that no personal data is collected — no web link inside the game (Play accepts "a privacy policy link or text").
- The Console designated field and the Data safety form ("no data collected") remain human steps.

Store assets

- Adaptive icon from the web game's `icon.svg` (magick/rsvg-convert): adaptive foreground/background ≥ 432×432 and main icon ≥ 192×192, keeping critical artwork inside the 66 dp safe-zone circle; a separate flat 512×512 store icon (32-bit PNG with alpha, ≤ 1024 KB); dark-theme splash; feature graphic 1024×500; portrait phone screenshots per era (≥ 3 recommended, e.g., 1080×1920) plus the game-over screen; title/description drafts within Play's text limits (30 / 80 / 4000 chars).

## Testing Decisions

What makes a good test here: external behavior only. A test passes when the packaged game does the right thing on a real phone, or when the shipped artifact meets a Play gate — never by inspecting implementation internals. There is deliberately no code-level test seam: the rules are copied 1:1 from the web reference, so unit-testing a copied formula would test the copy, not parity. Parity is verified against the living web version at the device seam.

- Primary seam (the only gameplay seam): the packaged app on the real device ZY32CC37X9 (moto g30, Android 12, non-rooted, arm64). Flow: `adb -s ZY32CC37X9 install -r`, launch via monkey, package-filtered logcat through the `droidlog` skill (pass an explicit `package:` query — droidlog's `-p` flag only defines `package:mine`), manual play.
- Toolchain gate before gameplay investment (F1): a minimal test-triangle build exported through the pinned pipeline, installed and launched on the device with clean logcat — validates the machine end-to-end before any game code exists.
- Parity checklist against the web reference (handoff §6): the three eras and their enemies, slip with reload + meter, fragmentos with streak, 3 lives + invulnerability, record, pause/exit, Spanish texts (game strings 1:1 from the web version; control strings touch-adapted).
- Device checklist (handoff §6): APK installs and launches; screen stays locked to portrait (never rotates to landscape during play); audio unlocks on first touch; floating joystick responds analog; multitouch move + slip together; tap-anywhere triggers slip and UI taps don't; back button and pause open pause, and pause offers continuar/salir; a ~10-minute session with no FPS drop (Godot overlay) and no errors in the package-filtered logcat; screenshots per era (feudal/edo/3026) + the game-over screen; HUD legible at phone size in portrait layout with the slip meter under the thumb.
- Determinism: the seeded run RNG (optional `--seed=N`) makes runs reproducible for debugging and for comparing against the web version's behavior.
- Artifact verification on the release AAB (verify, don't trust): apksigner signature check; aapt2/bundletool on the merged manifest for targetSdkVersion 36, package `com.apps77g.chrononinja`, and 64-bit code; 16 KB page alignment via bundletool config dump and `zipalign -c -P 16`. The same checks were re-run on the debug build during the toolchain proof and passed.
- Prior art: the toolchain-proof project (`.scratch/chrono-ninja-native/toolchain-proof/`) executed this exact pipeline end-to-end on 2026-12-15 — install, launch, logcat, and artifact checks all passed there; the execution session reuses the proven commands rather than rediscovering them.
- Expectations, not failures: the Motorola Gametime first-launch onboarding dialog appears over the game on first launch (dismiss with "Tal vez más"); preinstalled system-app logcat noise (TrafficIndicator, PhoneInterfaceManager) is not the game's; first-frame jank (Davey/skipped frames) at launch is normal.

## Out of Scope

- Powerups implementation (handoff §5): a separate later effort/agent, after the port. This spec delivers only stable anchors — a separate powerup spawn timer in the spawner, run effect timers consumed in hurt/score, and the fragment pickup pattern to copy. The port does not refactor the game loop.
- Play Console account registration, listing entry, the Data safety form, and tester recruitment: human-only steps after the port is built (account registration deliberately starts after the build, per the user's decision).
- Any change to the web/desktop version (`~/Games/vibes/chrono-ninja/`): it stays untouched as the living reference.
- Non-Android platforms: this effort is the Android-native port, nothing else.
- The light-theme implementation decision: deferred to polish (F6) by design — ask the user at polish time, never decide it silently.
- An in-game web link for the privacy policy: ruled out by decision; the in-app element is a static text line only.
- Analytics/ads/crash SDKs: none, ever — the "no data collected" declaration depends on a stock, SDK-free export.

## Further Notes

- Sources of truth, in order: the handoff doc (`/home/gus/.opencode/plan/chrono-ninja-native.md` — every decision in it is user-approved; do not re-decide without asking), the closed wayfinder map (`.scratch/chrono-ninja-native/map.md`) and its four resolved tickets, the two findings (toolchain proof; Play requirements 2026), and the approved privacy draft (`.scratch/chrono-ninja-native/drafts/04-privacy-policy.md`).
- Execution sequence: handoff F1–F8 — toolchain + scaffold → arena + player → enemies/spawner/fragmentos/lives/slip/score → HUD + Spanish screens + synthesized audio + seeded RNG → touch controls → polish → device verification → powerups handoff docs. The map resolved nothing further; an execution session runs the checklist straight through.
- Path note: handoff F1 still says to create `/home/gus/Work/chrono-ninja/`; the map's Notes supersede it — the project lives in this repo.
- Language convention: spec/map/docs in English; all in-game text in Spanish — the game's wording copied 1:1 from the web version, control descriptions rewritten for mobile touch. The in-game title stays NINJA DEL TIEMPO — the repo folder name is not branding.
- Calendar after execution: build → account registration (hours–days, no SLA; $25 fee, gov ID) → app setup + 14-day closed test with ~15 testers (a named human to-do; dropouts silently reset the clock, so buffer over the 12 minimum) → production application (usually ≤ ~7 days) → live. Realistically ~5–6 weeks after execution ends. Device verification is already satisfied by ZY32CC37X9 (real, non-rooted, Android 12).
- The x86_64 ABI ships in the AAB per the release decision even though the proof device is arm64-only (AABs split per device — no download bloat).
- The toolchain proof's export packed everything, including throwaway helpers; the execution project sets its own export filters.