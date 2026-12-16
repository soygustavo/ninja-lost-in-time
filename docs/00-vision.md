# 00 — Vision

> Split from the handoff doc (`/home/gus/.opencode/plan/chrono-ninja-native.md`) §0, and the spec
> `.scratch/specs/01-native-android-port.md`, into English per ticket 01. Every decision recorded
> here was already approved with the user — do not re-decide without asking.

## The game

**Ninja del Tiempo** is an arena-survival game. The story: a ninja lost in time. The world shifts
through three eras — **ÉPOCA FEUDAL**, **EDÔ SOMBRÍO**, **AÑO 3026** — each with its own threats.
The player survives as long as possible, collecting **fragmentos** (time fragments) for score, with
**vidas** (lives) as the fail state and the **deslizamiento temporal** (time slip) as the signature
ability that slows the world to dodge.

It exists today only as a browser game: a single HTML file with Three.js at
`~/Games/vibes/chrono-ninja/`, played on the desktop through the Game Vibes launcher. It needs a
keyboard and a desktop browser; there is no way to play it on an Android phone.

## The goal

A native Godot 4 Android port of the web game, built in this repo, exported as a signed AAB ready
for Google Play:

- **Same game**: the same arena, the same three eras and their enemies, the same fragmentos, vidas,
  and deslizamiento temporal — every rule copied 1:1 from the web reference, the living source of
  truth (see [01-rules.md](01-rules.md)).
- **New input layer only where the platform forces it**: floating joystick for movement, quick tap
  anywhere on the screen for time slip, multitouch, back button → pause (see
  [02-controls.md](02-controls.md)).
- All in-game text in Spanish — the game's wording copied 1:1 from the web version, control
  descriptions rewritten for touch (spec revision 2026-12-16); fixed dark palette; audio
  synthesized in code (self-contained project); adaptive icon derived from the existing `icon.svg`.
- Release mechanics that satisfy Play's gates: a gradle pipeline emitting a signed AAB (arm64-v8a +
  x86_64) with targetSdk 36 and verified 16 KB alignment; the privacy policy published on GitHub
  Pages before the listing; a static in-app "Privacidad" line (see
  [04-android.md](04-android.md)).

## Approved decisions (do not re-decide without asking the user)

1. **Native port, not WebView.** Engine: **Godot 4** (pacman `godot` 4.7.2 + official 4.7.2-stable
   export templates). Unity rejected on account/license/weight grounds.
2. **Touch controls**: floating joystick (a touch that moves) + quick tap anywhere on the screen =
   time slip (not only on one side).
3. **Story and rules preserved 1:1**; only the input layer and the "skin" change.
4. **Project root is this repo** (`/home/gus/Work/ninja lost in time/`) — the map's Notes supersede
   the handoff's original `/home/gus/Work/chrono-ninja/`. The folder name is **not** branding: the
   in-game title stays **NINJA DEL TIEMPO**.
5. **Package**: `com.apps77g.chrononinja` — permanent from first publication; replaces the never
   published `dev.omarchy.chrononinja`.
6. **Language**: project docs in English; all in-game text in Spanish — the game's wording
   copied 1:1 from the web version, control descriptions rewritten for touch (spec revision
   2026-12-16; ticket 18).
7. **Fixed dark palette** (see [01-rules.md](01-rules.md)). The light theme (system-following) is
   deferred to polish (F6): **ask the user at polish time, never decide it silently.**
8. **Audio synthesized in code** at startup — no external audio files; the project stays
   self-contained.
9. **No analytics/ads/crash SDKs — ever.** The "no data collected" Play declaration depends on a
   stock, SDK-free export.
10. **Privacy**: a static Spanish "Privacidad" text line in-app (credits or pause menu), **no web
    link inside the game**; the hosted policy is published before the Play listing.

## The living reference

`~/Games/vibes/chrono-ninja/` (`index.html` single file + `icon.svg` + sibling `three.min.js`) is
the living source of truth for the rules. **It is never edited in this effort** — it stays as the
reference and the desktop version.

## Sources of truth, in order

1. The handoff doc (`/home/gus/.opencode/plan/chrono-ninja-native.md`) — every decision in it is
   user-approved; do not re-decide without asking.
2. The closed wayfinder map (`.scratch/chrono-ninja-native/map.md`) and its four resolved tickets.
3. The two findings: `.scratch/chrono-ninja-native/findings/01-toolchain-proof.md` (the proven
   build pipeline) and `02-play-requirements.md` (Play's 2026 gates).
4. The approved privacy draft: `.scratch/chrono-ninja-native/drafts/04-privacy-policy.md`.

## Execution

The handoff's F1–F8 checklist is the execution sequence, tracked as 16 tickets in
`.scratch/native-android-port/issues/` (dependency order): toolchain + scaffold → arena + player →
enemies/spawner/fragmentos/lives/slip/score → HUD + Spanish screens + synthesized audio + seeded
RNG → touch controls → polish → device verification → powerups handoff docs. The one open item —
light theme vs dark-only — is deliberately deferred to polish (F6).

## Google Play's 2026 gates (context)

New apps must be **AABs**, **target API 36**, be **16 KB page-aligned**, pass a **12-tester ×
14-day closed test** on a brand-new personal account, and carry a **privacy policy even when they
collect no data**. The Godot toolchain on this machine was unproven until the wayfinder map proved
it end-to-end (see [04-android.md](04-android.md) and the toolchain-proof finding).