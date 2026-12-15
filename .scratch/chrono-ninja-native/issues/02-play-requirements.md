---
Type: research
Status: resolved
---

# What Google Play requires in 2026 for a simple offline game

## Question

For a brand-new **personal** Google Play account publishing one offline Android game (no
permissions, no in-app billing, no ads; a landscape action game) in 2026, what are the current
requirements and gates?

Specifically:

- Account registration: fee, identity verification steps, how long setup can take.
- Target API level currently required for new apps/updates.
- AAB-only rule for new apps.
- Closed testing requirement for personal accounts: does it still exist in 2026, how many testers
  and for how long, and can internal testing or any other track bypass it?
- Data safety declaration for an offline game that collects no data.
- Listing requirements: title/description length, required graphics, adaptive icon rules.

Mode: AFK — resolved by a research subagent. Findings go in
`findings/02-play-requirements.md`, linked from here; the release-path decision
([03-release-path.md](03-release-path.md)) waits on this answer.

## Comments

- 2026-12-15 (research subagent): Resolved — all six question bullets answered against Google's
  own docs (checked 2026-12-15) in
  [findings/02-play-requirements.md](../findings/02-play-requirements.md). Gist: a brand-new
  personal account faces five hard gates — (1) closed testing with ≥12 testers opted in for 14
  continuous days, no bypass (the 20→12 change landed 2024-12-11; internal testing does NOT
  count); (2) physical non-rooted Android 10+ device verification via the Play Console mobile app;
  (3) AAB + Play App Signing (Google holds the app key — feeds ticket 03); (4) target API 36 since
  2026-08-31 plus 16 KB page-size alignment (Godot version choice matters); (5) a hosted privacy
  policy + in-app policy text even though the game collects no data (Data safety form still
  required, declared "no data collected"). Listing limits: name 30, short desc 80, full desc
  4,000 chars; icon 512×512 PNG, feature graphic 1024×500, ≥2 screenshots (≥3 at 1920×1080
  recommended for games); adaptive icons are an APK-side concern, not a Play upload. Realistic
  account→live timeline: ~3–4 weeks, dominated by the 14-day test and a ≤7-day production-access
  review.