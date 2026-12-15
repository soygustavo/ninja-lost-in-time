---
Labels: wayfinder:map
Status: closed
---

# Chrono Ninja → native Android port (Godot 4)

## Destination

The way to the native port is clear: every decision that shapes it — proof that the Godot →
Android toolchain works on this machine, and the mechanics of the signed-release path — is
resolved, so an execution session can run F1–F8 of the handoff doc straight through to a signed
release AAB + listing asset pack without re-deciding anything. This map produces decisions, not
deliverables: it closes, then hands off.

## Notes

- Domain: native Android port (Godot 4) of the web game "Ninja del Tiempo". The living reference
  for the rules is `~/Games/vibes/chrono-ninja/index.html` — untouched, never edited in this effort.
- Spec: `/home/gus/.opencode/plan/chrono-ninja-native.md` (handoff doc, 2026-12-15). Every decision
  in it was already approved with the user; do not re-decide without asking. Its F1–F8 checklist is
  the execution milestones this map hands off to.
- Project root: this repo, `/home/gus/Work/ninja lost in time/` (user's choice 2026-12-15,
  supersedes the handoff's `/home/gus/Work/chrono-ninja/`). The folder name is not branding: the
  in-game title stays `NINJA DEL TIEMPO` and the package is `com.apps77g.chrononinja` (renamed
  2026-12-15 in [Decide the release path](issues/03-release-path.md); the old
  `dev.omarchy.chrononinja` was never published).
- Language: map and tickets in English; all in-game text in Spanish, copied 1:1 from the web version.
- End state (of execution, not of this map): debug build verified on the real device ZY32CC37X9
  (adb; logcat via the `droidlog` skill), then a signed release AAB + listing asset pack (adaptive
  icon from `icon.svg`, screenshots, draft title/description) plus the hosted privacy policy and
  its in-app text line (static, no web link in-game — decided 2026-12-15) that Play requires even
  for a zero-data game. The Play Console account does not exist yet; registering it (after the
  port is built — decided 2026-12-15) and entering the listing are human steps after this map
  closes.
- Plan, don't do: this map resolves decisions only (user's choice, 2026-12-15).
- Tracker: local markdown under `.scratch/`; this repo has no git. Adaptation: research findings
  live in `findings/<NN>-<slug>.md` linked from the ticket, not on a throwaway branch.
- Skills a session should consult: `grilling` + `domain-modeling` for HITL tickets; `research` for
  research tickets; `droidlog` for device work.
- **Closed 2026-12-15**: all four tickets resolved, frontier empty — the map hands off to
  execution. Run F1–F8 of the handoff doc; the privacy page (ticket 04) is published there
  before the listing. One open item stays deferred by design: the light-theme choice at F6 —
  ask the user at polish time, never decide it silently.

## Decisions so far

<!-- the index: one line per closed ticket, enough to judge relevance, then zoom the link for the detail -->

- [Privacy policy: where it lives, what the app says](issues/04-privacy-policy.md):
  hosted on GitHub Pages under the user's account — dedicated repo
  `soygustavo/chrononinja-privacy`, URL `https://soygustavo.github.io/chrononinja-privacy/`
  (public, active, no PDF — satisfies the Play designated-field rule). Bilingual, Spanish
  first; no contact email. Content agent-drafted from verified behavior (zero permissions,
  offline, local-only high score, no SDKs) and **approved by the user as-is** — draft at
  [drafts/04-privacy-policy.md](drafts/04-privacy-policy.md); refresh the "last updated"
  date when publishing. In-app element unchanged: static Spanish "Privacidad" line, no web
  link in-game (F4). Publishing is an execution task, before the listing; the Console field
  and the Data safety form stay human steps. Detail: the resolution comment in the ticket.
- [What Google Play requires in 2026 for a simple offline game](issues/02-play-requirements.md):
  five hard gates for a new personal account — a 12-tester × 14-day closed test (no bypass;
  internal testing doesn't count), device verification on a real non-rooted phone, AAB + Play App
  Signing (the user keeps only an upload key), target API 36 + 16 KB alignment (Godot 4.7.2 is
  community-reported on the right side — verify on the build, not on trust), and a hosted privacy
  policy + in-app text despite zero data collection. Realistic account→live floor: ~3–4 weeks;
  account registration and tester recruitment are the long-lead human steps. Detail:
  [findings/02-play-requirements.md](findings/02-play-requirements.md).
- [Prove the Godot → Android toolchain end-to-end](issues/01-toolchain-proof.md): the pipeline
  works on this machine — pacman godot 4.7.2-2 + official templates → gradle debug APK with
  targetSdk 36 (default) and 16 KB alignment, both verified on the artifact → installs and runs on
  ZY32CC37X9 (Android 12, non-rooted) in landscape with clean logcat. Six pinned quirks recorded,
  no pivot needed: JDK temurin-21 (system OpenJDK 27 kills gradle 8.11.1), user-writable SDK root
  `~/Android/Sdk` (`/opt/android-sdk` is read-only), `env -u ANDROID_HOME -u ANDROID_SDK_ROOT`,
  `--install-android-build-template`, ETC2 + icon settings mandatory, orientation enum. Back-gesture
  fix #117653 present in 4.7 (device too old to exercise it). Detail:
  [findings/01-toolchain-proof.md](findings/01-toolchain-proof.md).
- [Decide the release path: keystore, AAB, and the publishing gate](issues/03-release-path.md):
  package renamed to `com.apps77g.chrononinja` (permanent from first publication; replaces
  `dev.omarchy.chrononinja`, never published). Upload keystore at
  `~/.private/chrononinja/upload-keystore.jks` (alias `upload`, RSA 2048, validity 10000),
  generated by the user in their own terminal; password (alphanumeric, keystore = key) lives only
  in their password manager and reaches headless exports via `export_presets.cfg` — gitignore the
  presets file if a remote is ever added. Versioning: incrementing versionCode from 1 + semver
  versionName. The proven gradle pipeline emits the signed AAB directly (`export_format=1`,
  arm64-v8a + x86_64; artifact re-verified, not trusted). Account registration happens **after**
  the port is built (user's choice), so the calendar stacks: execution → registration → 14-day
  closed test (~15 testers, a named human to-do) → production application (≤~7 days) → live;
  device verification already satisfied by ZY32CC37X9. Privacy: policy URL will be hosted (home =
  ticket 04); in-app element is a static Spanish "Privacidad" text line — no web link in-game
  (recorded as an F4 scope addition in the handoff). Detail: the resolution comment in the ticket.

## Not yet specified

- Light theme: follow-the-system light theme (background `#eceff4`-like) or dark-only — the user
  deferred this to the polish phase (F6). The map closed (2026-12-15) with this as its only
  remaining open item, deliberately not ticketed: it is an F6 execution decision — ask the user
  at polish time, never decide it silently.

## Out of scope

- Powerups implementation (handoff §5): a separate later effort/agent, after the port. Not a
  decision on this route.
- Play Console account registration and listing entry: human-only steps after this map closes;
  the map decides requirements and mechanics only.
- Any change to the web/desktop version (`~/Games/vibes/chrono-ninja/`): it stays untouched as the
  living reference.
- Non-Android platforms: this effort is the Android-native port, nothing else.