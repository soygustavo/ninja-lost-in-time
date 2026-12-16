# 15: Store asset pack + listing drafts

**What to build:** Everything the human Play-setup steps need is ready on disk: store icon, feature graphic, per-era screenshots and title/description drafts within Play's text limits — so listing entry is fast once the account exists.

**Blocked by:** 19 — Device re-verification (portrait + touch texts) on ZY32CC37X9. Ticket 13 is done, but its landscape captures no longer qualify under the portrait-only revision (spec 2026-12-16).

**Status:** ready-for-agent

- [ ] Flat 512×512 store icon: 32-bit PNG with alpha, ≤ 1024 KB.
- [ ] Feature graphic 1024×500.
- [ ] Screenshots per era (feudal / edo / 3026) plus the game-over screen: portrait phone captures per the spec revision (≥ 3 recommended, e.g. 1080×1920) — reusing ticket 19's verified portrait captures, capturing fresh ones otherwise (the phone renders 720×1600 in portrait; note the resolution of whatever ships).
- [ ] Title ≤ 30 chars, short description ≤ 80, full description ≤ 4000 — drafts in Spanish, matching the in-game title NINJA DEL TIEMPO.
- [ ] The pack is stored in the repo and its location noted for the human Play-setup steps.

**Sources:** spec (Store assets); finding `02-play-requirements.md` (Play text limits).