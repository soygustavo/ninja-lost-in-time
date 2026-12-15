---
Type: grilling
Status: resolved
Assignee: opencode-session
---

# Privacy policy: where it lives, what the app says

## Question

Play requires a privacy policy for every published app — even one that collects no data
([findings §5](../findings/02-play-requirements.md)): an active, publicly accessible,
non-geofenced URL (no PDFs), linked both in the Console listing **and inside the app itself**, plus
the Data safety form still completed ("no data collected"). The handoff doc predates this
requirement and doesn't mention it. Decide:

- Where the policy is hosted — the user's preferred home for it (do they have a site/domain, or
  should the agent stand up a GitHub Pages page under their account? `gh` is installed).
- Language: Spanish only (the game's language), English too, or both.
- Content: the agent drafts it from the game's actual behavior (no permissions, no network, no
  analytics — a stock Godot 4 export ships no SDKs), and the user approves before it goes live.
- Record the execution consequence for the handoff: an in-app policy link (a menu or credits line)
  — a small scope addition to the F4/F6 milestones.

Out of the ticket's scope (human steps, already out of scope on the map): filling the Data safety
form and the listing's policy field in Play Console.

Mode: HITL — conversation with the user; the agent never answers for their side.

## Comments

- 2026-12-15 (opencode-session): commitments from the ticket-03 grilling session
  (user-confirmed): the user **will host** the privacy policy URL — the Console designated-field
  requirement is accepted, so publishing remains reachable. Still open here: where it lives, its
  language, its content. Decided elsewhere: the in-app form is a **static Spanish "Privacidad"
  text line** (credits/pause menu), **no web link inside the game** — recorded as an F4 scope
  addition in the handoff doc. See the resolution comment in [03-release-path.md](03-release-path.md).

- 2026-12-15 (opencode-session): **Resolved — HITL grilling; the frontier settled in one round
  and the user approved the draft as-is.** Decisions:

  1. **Hosting**: GitHub Pages under the user's account — dedicated repo
     `soygustavo/chrononinja-privacy` → `https://soygustavo.github.io/chrononinja-privacy/`.
     Not a user site (`soygustavo.github.io` does not exist yet; the namespace stays free for a
     future portfolio) and not a personal domain (none on record). `gh` is authenticated as
     `soygustavo` with repo scope, so the execution session creates the repo and enables Pages
     end-to-end. Public, active, no PDF, no geofencing — satisfies the Play designated-field
     rule ([findings §5](../findings/02-play-requirements.md)).
  2. **Language**: bilingual on one page — Spanish block first (game language: users and
     testers), English block under it (global Play reviewers).
  3. **Content**: agent-drafted from verified behavior, **approved by the user as-is
     (2026-12-15)**. Draft: [drafts/04-privacy-policy.md](../drafts/04-privacy-policy.md).
     Grounded in the proven manifest (zero `uses-permission`, `allowBackup=false`), the
     on-device-only `ConfigFile` high score, and the SDK-free stock Godot 4 export. **No
     contact email** (Play does not require one; avoids publishing a personal address). Refresh
     the "last updated" date on the day the page goes live.
  4. **Handoff consequences** (recorded with this resolution): the in-app element is unchanged —
     static Spanish "Privacidad" line, no web link in-game (ticket-03 decision; handoff §1 + F4).
     New execution task: publish the approved text as the repo's `index.html` **before** the Play
     listing; the URL goes in the Console designated field (human step, together with the Data
     safety form — out of scope here). Handoff doc §1 + §4 updated with the URL, the draft
     location, and the publish task.

  Bookkeeping done with this resolution: map Decisions-so-far entry added; **map closed** (this
  was its last open ticket — frontier empty, hands off to execution F1–F8); handoff doc §1
  Privacidad bullet and §4 release paragraph updated; draft asset marked approved.