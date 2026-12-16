extends RefCounted
class_name Pal
## The fixed dark palette — the single source of truth for every color in the
## port (docs/01-rules.md, Colors; the web reference's `PALETTE`,
## `~/Games/vibes/chrono-ninja/index.html` lines 90–94).
##
## Two spellings per color, the convention tickets 03–11 established and the
## ticket-12 audit verified against every literal in the project:
##
## - the bare constants are LINEAR-space floats — what 3D materials and lights
##   consume (StandardMaterial3D albedo/emission, OmniLight3D light_color,
##   particle process colors);
## - the `UI_*` constants are sRGB components — what 2D code consumes
##   (StyleBoxFlat fills, font colors, drawn shapes), matching the scene
##   files' `theme_override_colors` literals.
##
## Scene files (.tscn) carry the same values as literals — a scene cannot
## reference a script constant — so the palette lives in two places by
## necessity; this table is the one to audit against. Scripts reference it
## (`const RED := Pal.RED`) instead of re-spelling hexes.
##
## The light theme was the port's one deferred decision (spec, Out of Scope /
## Rendering): the web ships a light theme at ~#eceff4 and ticket 12 had to
## ASK before implementing it — never decide it silently. Asked via the
## orchestrator, the user answered **Dark-only** on 2026-12-16: no light theme
## ships, every constant here is the dark value, and there is no theme switch.

## Background #1a1b26 — the world's base dark (arena floor neighbor, boot/splash dark).
const BG := Color(0.0103, 0.011, 0.0194)
## Foreground #a9b1d6 — text, the shuriken era color, the joystick's ink.
const FG := Color(0.3967, 0.4397, 0.6724)
## Accent #7aa2f7 — the ninja's glow (band, scarf, ribbons), the slip ring,
## the player light, the UI's key color.
const ACCENT := Color(0.1946, 0.3613, 0.9301)
## Muted #414868 — the cloth, the idle meter fill.
const MUTED := Color(0.0529, 0.0648, 0.1385)
## Red #f7768e — the hit burst, the life rhombs.
const RED := Color(0.9301, 0.1812, 0.2705)
## Green #9ece6a — the ready meter fill.
const GREEN := Color(0.3419, 0.6172, 0.1442)
## Yellow #e0af68 — the web's powerup color (powerups are post-port, docs/05);
## kept so the palette is complete.
const YELLOW := Color(0.7454, 0.4287, 0.1385)
## Blue #7aa2f7 — the web's `blue`, the same value as accent.
const BLUE := ACCENT
## Magenta #ad8ee6 — the chaser era color.
const MAGENTA := Color(0.4179, 0.2705, 0.7913)
## Cyan #449dab — the drone era color, the fragment burst.
const CYAN := Color(0.0578, 0.3372, 0.4072)
## Orange #eb927b — the drone bullet's hit burst.
const ORANGE := Color(0.8308, 0.2874, 0.1981)

## The same palette as sRGB components — the 2D/UI spelling (see the header).
const UI_BG := Color(0.102, 0.106, 0.149)
const UI_FG := Color(0.663, 0.694, 0.839)
const UI_ACCENT := Color(0.478, 0.635, 0.969)
const UI_MUTED := Color(0.255, 0.282, 0.408)
const UI_RED := Color(0.969, 0.463, 0.557)
const UI_GREEN := Color(0.620, 0.808, 0.416)
const UI_YELLOW := Color(0.878, 0.686, 0.408)
const UI_BLUE := UI_ACCENT
const UI_MAGENTA := Color(0.678, 0.557, 0.902)
const UI_CYAN := Color(0.267, 0.616, 0.671)
const UI_ORANGE := Color(0.922, 0.573, 0.482)
