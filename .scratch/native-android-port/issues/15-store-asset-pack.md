# 15: Store asset pack + listing drafts

**What to build:** Everything the human Play-setup steps need is ready on disk: store icon, feature graphic, per-era screenshots and title/description drafts within Play's text limits — so listing entry is fast once the account exists.

**Blocked by:** 19 — Device re-verification (portrait + touch texts) on ZY32CC37X9. Ticket 13 is done, but its landscape captures no longer qualify under the portrait-only revision (spec 2026-12-16).

**Status:** ready-for-agent

- [x] Flat 512×512 store icon: 32-bit PNG with alpha, ≤ 1024 KB. *(store-pack/icon-512.png — 512×512 sRGBA, alpha channel forced (PNG32), 10 KB; rendered from the web game's icon.svg with the corners squared into a flat full-bleed square.)*
- [x] Feature graphic 1024×500. *(store-pack/feature-graphic-1024x500.png — 24-bit PNG without alpha, 34 KB; fixed palette + the game's JetBrainsMono font + icon.svg tile + the in-game objective line, focal content centered.)*
- [x] Screenshots per era (feudal / edo / 3026) plus the game-over screen: portrait phone captures per the spec revision (≥ 3 recommended, e.g. 1080×1920) — reusing ticket 19's verified portrait captures, capturing fresh ones otherwise (the phone renders 720×1600 in portrait; note the resolution of whatever ships). *(5 verbatim copies of ticket 19's verified captures under store-pack/screenshots/ — 3 eras + 2 game-over variants, all 720×1600 portrait: the shipped resolution is noted in the pack README; meets Play's hard limits (sides 320–3840, ratio ≤ 2.3, ≤ 8 MB), below the 1080×1920 promo recommendation, nothing upscaled.)*
- [x] Title ≤ 30 chars, short description ≤ 80, full description ≤ 4000 — drafts in Spanish, matching the in-game title NINJA DEL TIEMPO. *(store-pack/README.md drafts: 16/30, 75/80, 1459/4000; the title matches the in-game title verbatim (scenes/title.tscn); alt texts included.)*
- [x] The pack is stored in the repo and its location noted for the human Play-setup steps. *(store-pack/ at the repo root, tracked in git with a .gdignore so it never ships in the AAB — verified on a rebuilt debug APK: zero store-pack paths; location + manifest noted in docs/04-android.md "Store asset pack".)*

**Sources:** spec (Store assets); finding `02-play-requirements.md` (Play text limits).