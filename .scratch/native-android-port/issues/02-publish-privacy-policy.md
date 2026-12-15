# 02: Publish the privacy policy page

**What to build:** The privacy policy Play requires is live: a dedicated GitHub repo under the user's account with GitHub Pages enabled serves the user-approved bilingual policy text, so the Console designated-field step has a URL when the human listing work begins. It must be done before the Play listing (the listing itself is a human step outside this tracker).

**Blocked by:** None (can start immediately). Parallel with any game ticket.

**Status:** done

- [x] Repo `soygustavo/chrononinja-privacy` created and Pages-enabled via `gh` (authenticated as soygustavo); public, active, no PDF, no geofencing — satisfies the Play designated-field rule.
- [x] The user-approved draft (`.scratch/chrono-ninja-native/drafts/04-privacy-policy.md`) published as the site's index page, verbatim — bilingual, Spanish block first, no contact email — with the "last updated" date refreshed to the publication day.
- [x] `https://soygustavo.github.io/chrononinja-privacy/` serves the policy over HTTPS.
- [x] No other change to the approved text.

**Sources:** spec (Privacy section); wayfinder resolution `.scratch/chrono-ninja-native/issues/04-privacy-policy.md`; finding `.scratch/chrono-ninja-native/findings/02-play-requirements.md`.

## Resolution (2026-12-15)

Published end-to-end via `gh` (authenticated as soygustavo); the live URL is ready for the
Console designated field (human step, together with the Data safety form — still out of scope).

- **Repo:** `soygustavo/chrononinja-privacy` created public and empty via
  `gh repo create`; `index.html` pushed to `main` (single commit, root commit `8424c91`).
  `gh repo view` confirms `visibility: PUBLIC`, not archived, default branch `main`.
- **Pages:** enabled via the API from `main` at path `/` →
  `https://soygustavo.github.io/chrononinja-privacy/`; build status polled to `built`;
  GitHub reports `https_enforced: true`. No geofencing (GitHub Pages has no regional
  restriction mechanism); the site is globally reachable.
- **Content:** the draft's approved "Page content" section converted to a single
  `index.html` (the draft front-matter's own instruction) — bilingual, Spanish block
  first, English under it, no contact email, no analytics/scripts/external resources.
  Draft front-matter, the "Facts this text is built on" section, and the draft title are
  process metadata, not page content; nothing else was added or changed.
- **Date:** the draft's "Última actualización: 15 de diciembre de 2026" /
  "Last updated: December 15, 2026" already equals the publication day (system date
  checked 2026-12-15), so the refresh was a no-op — the published date **is** the
  publication day.
- **Verbatim verification:** a normalized-text-diff checker (markdown/HTML formatting
  stripped, whitespace collapsed) compared the page's visible text against the draft's
  approved section; it passed against both the local file (pre-push gate) and the live
  URL. The checker was throwaway and deleted after the live check — the GitHub repo's
  `index.html` is the only copy; no script ships with the site. The one mismatch it
  caught pre-push was an extraction artifact (a space injected between `</code>` and
  the following period), fixed in the checker, not the page.
- **Live checks:** `curl -sI https://soygustavo.github.io/chrononinja-privacy/` →
  `HTTP/2 200`, `content-type: text/html; charset=utf-8` (not a PDF); plain
  `http://` → `301` to the HTTPS URL.
- **In-app element unchanged:** the static Spanish "Privacidad" line (no web link) remains
  a separate game ticket (09, handoff F4) — nothing in this ticket touched it.