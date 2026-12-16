# 15: Store asset pack + listing drafts

**What to build:** Everything the human Play-setup steps need is ready on disk: store icon, feature graphic, per-era screenshots and title/description drafts within Play's text limits — so listing entry is fast once the account exists.

**Blocked by:** 19 — Device re-verification (portrait + touch texts) on ZY32CC37X9. Ticket 13 is done, but its landscape captures no longer qualify under the portrait-only revision (spec 2026-12-16).

**Status:** done

- [x] Flat 512×512 store icon: 32-bit PNG with alpha, ≤ 1024 KB. *(store-pack/icon-512.png — 512×512 sRGBA, alpha channel forced (PNG32), 10 KB; rendered from the web game's icon.svg with the corners squared into a flat full-bleed square.)*
- [x] Feature graphic 1024×500. *(store-pack/feature-graphic-1024x500.png — 24-bit PNG without alpha, 34 KB; fixed palette + the game's JetBrainsMono font + icon.svg tile + the in-game objective line, focal content centered.)*
- [x] Screenshots per era (feudal / edo / 3026) plus the game-over screen: portrait phone captures per the spec revision (≥ 3 recommended, e.g. 1080×1920) — reusing ticket 19's verified portrait captures, capturing fresh ones otherwise (the phone renders 720×1600 in portrait; note the resolution of whatever ships). *(5 verbatim copies of ticket 19's verified captures under store-pack/screenshots/ — 3 eras + 2 game-over variants, all 720×1600 portrait: the shipped resolution is noted in the pack README; meets Play's hard limits (sides 320–3840, ratio ≤ 2.3, ≤ 8 MB), below the 1080×1920 promo recommendation, nothing upscaled.)*
- [x] Title ≤ 30 chars, short description ≤ 80, full description ≤ 4000 — drafts in Spanish, matching the in-game title NINJA DEL TIEMPO. *(store-pack/README.md drafts: 16/30, 75/80, 1459/4000; the title matches the in-game title verbatim (scenes/title.tscn); alt texts included.)*
- [x] The pack is stored in the repo and its location noted for the human Play-setup steps. *(store-pack/ at the repo root, tracked in git with a .gdignore so it never ships in the AAB — verified on a rebuilt debug APK: zero store-pack paths; location + manifest noted in docs/04-android.md "Store asset pack".)*

**Sources:** spec (Store assets); finding `02-play-requirements.md` (Play text limits).

## Resolution (2026-12-16)

Pack assembled at the repo root under **`store-pack/`** (tracked in git; its `.gdignore` keeps it
out of the Godot import/export, verified on a rebuilt debug APK: zero `store-pack` paths in
`unzip -l`, and a headless import scan leaves no `.import` entries for the pack). Commits: 12241b5
(pack + docs/04 note + ticks), 3cfc0f6 (review fix), and this done-mark. The code-review pass over
12241b5 found one standards fix (the README table's screenshot-size range, now exact bytes) and no
spec violations. No code changed; the spec's Testing Decisions keep code-level test seams out, so
verification ran on the artifacts instead: `magick identify` on every shipped image, python char
counts on the drafts, the export + `unzip -l` junk check above.

**Store icon.** `store-pack/icon-512.png` — 512×512, sRGBA (32-bit with alpha; the alpha channel
is forced to PNG32 because rsvg-convert drops the alpha of a fully-opaque render), 10,397 bytes
≤ 1024 KB. Rendered from the web game's `icon.svg` (the same source as the launcher icon) with the
corners squared (`rx` dropped) into a flat full-bleed square — the rounded corners are the
launcher mask, not a store requirement; no badges/text per Play's icon spec.

**Feature graphic.** `store-pack/feature-graphic-1024x500.png` — 1024×500, 24-bit PNG without
alpha (finding 02 §6: JPEG or 24-bit PNG, no alpha), 34,309 bytes. Composed on this machine from
the fixed palette (docs/01: `#1a1b26` bg, `#7aa2f7` accent, `#a9b1d6` foreground, `#f7768e`
headband red), the game's own JetBrainsMono font, an `icon.svg` tile and the in-game objective
line verbatim; focal content centered for the graphic's cutoff zones.

**Screenshots.** Five verbatim copies of ticket 19's verified portrait captures under
`store-pack/screenshots/`: `era-feudal` / `era-edo` / `era-3026` / `gameover` /
`gameover-fragments` ← the matching `t19-*.png` (the per-era + game-over captures ticket 19
designated as feeding this ticket, plus the second verified game-over variant from that session).
All 720×1600 portrait — the shipped resolution, noted in the pack README, docs/04 and the ticks
above: inside Play's hard limits (every side 320–3840 px, ratio 2.222 ≤ 2.3, 43,176–62,964 bytes
≤ 8 MB) and below the 1080×1920 promo-placement recommendation by the phone's portrait render
resolution; nothing upscaled. Ticket 13's landscape captures stay excluded per the portrait-only
revision. Recommended upload order and Spanish alt texts in the README; the two game-over variants
give the human a choice (Play accepts up to 8 phone shots).

**Listing drafts.** In `store-pack/README.md`, counts computed not eyeballed: title
`NINJA DEL TIEMPO` (16/30 — verbatim the in-game title, `scenes/title.tscn`), short description
75/80, full description 1459/4000. Spanish throughout; metadata-policy clean (no promo/ranking
wording, no keyword spam); the privacy line matches the Data safety declaration ("no data
collected") and the hosted-policy decision in docs/04.

**Location note for the human steps.** docs/04-android.md "Store asset pack (ticket 15)" points at
`store-pack/` and its README (manifest file → Play Console field, verified specs, provenance,
drafts). Account registration, listing entry and the Data safety form remain human steps, as the
spec's Out of Scope fixes them.