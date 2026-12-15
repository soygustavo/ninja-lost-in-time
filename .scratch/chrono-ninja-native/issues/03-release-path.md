---
Type: grilling
Status: resolved
Blocked by: 02
Assignee: opencode-session
---

# Decide the release path: keystore, AAB, and the publishing gate

## Question

Given the requirements surfaced by [02-play-requirements.md](02-play-requirements.md) (detail:
[findings §9](../findings/02-play-requirements.md)), decide the release mechanics for the
"signed AAB + listing asset pack" end state:

- Signing keys under Play App Signing (mandatory): Google holds the app signing key; the user keeps
  only an **upload key**. So decide where the upload keystore lives (outside the repo), who holds
  its passwords, and the recovery path if it is lost (Google can reset it) — the old "lose the
  keystore, lose the app" fear is reframed by Play App Signing.
- AAB confirmed as the artifact, and how the signed build is produced from the Godot export
  pipeline proven by [01-toolchain-proof.md](01-toolchain-proof.md).
- Versioning scheme (versionCode / versionName) going forward.
- Package-name permanence: `dev.omarchy.chrononinja` becomes a permanent Play identity once
  published — confirm it, or rename before it hardens.
- The publishing gate: closed testing is 12+ testers opted in for 14 continuous days, no bypass for
  personal accounts (internal testing does not count; dropouts reset the clock, so recruit ~15),
  and it must start the moment a testable build exists. Account registration is the long-lead human
  step ($25, gov ID, identity review with no SLA) — decide when it starts. Also verify ZY32CC37X9
  satisfies device verification (real, non-rooted, Android 10+) as part of the session.
- Cross-reference: privacy-policy hosting is decided separately in
  [04-privacy-policy.md](04-privacy-policy.md); note its in-app-link consequence for the handoff.

Mode: HITL — conversation with the user; the agent never answers for their side.

## Comments

- 2026-12-15 (opencode-session): **Resolved — HITL grilling, every branch settled with the user
  and confirmed.** Decisions:

  1. **Package renamed**: `com.apps77g.chrononinja` replaces `dev.omarchy.chrononinja` — free to
     change now, permanent after first publication. Map Notes and handoff doc §4 corrected.
  2. **Upload keystore** (Play App Signing: Google holds the app signing key; this file is only
     the upload key, and Google can reset it if lost — nothing here is "lose the file, lose the
     app"): lives at `~/.private/chrononinja/upload-keystore.jks` (outside the project, mode 700),
     alias `upload`, RSA 2048, validity 10000 days. The **user** generates it in their own terminal
     so the password never passes through an agent session:

     ```sh
     mkdir -p ~/.private/chrononinja && cd ~/.private/chrononinja
     keytool -genkeypair -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 \
       -validity 10000 -alias upload
     ```

     Password: alphanumeric only (Godot warns special characters can break exports), keystore
     password = key password (Godot requirement), stored only in the user's password manager. This
     resolution records path + alias + recovery, never the password. Recovery: Play Console
     upload-key reset (identity verification); the app itself is unaffected because Google holds
     the app signing key.
  3. **Build-time secret handling**: the release password goes in `export_presets.cfg` inside the
     project (this repo has no VCS; Google's own documented flow; the execution agent can export
     unattended without ever seeing the password); the keystore itself stays outside the repo.
     Caveat: if the project ever gets a git remote, gitignore `export_presets.cfg` or switch to
     `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`.
  4. **Versioning**: `version/code` = plain incrementing integer from 1 (one bump per Play
     upload); `version/name` = semver (`1.0.0`, `1.1.0`, …).
  5. **AAB production** (facts verified against the proven pipeline + the 4.7 docs): the gradle
     path exports the signed AAB directly — export preset `gradle_build/use_gradle_build=true` +
     `gradle_build/export_format=1` (AAB), `keystore/release*` filled, architectures arm64-v8a +
     x86_64 (Google submission guidance; AABs split per-device, no download bloat), headless
     export under the ticket-01 pattern:
     `env -u ANDROID_HOME -u ANDROID_SDK_ROOT godot --headless --export-release Android
     "$PWD/build/<name>-release.aab"`. The build session re-verifies the artifact (apksigner
     signature, targetSdk 36, 16 KB alignment via bundletool/zipalign) rather than trusting it.
  6. **Account registration timing** (user chose b): register the Play account **after** the port
     is built. The calendar stacks: execution F1–F8 → registration (hours–days, no SLA) → app
     setup + 14-day closed test → production application (≤~7 days) → live. Realistically ~5–6
     weeks after execution ends.
  7. **Closed testing**: recruiting ~15 testers (buffer over the 12 minimum; dropouts silently
     reset the clock) is a named human to-do; the user sources them once the account exists.
  8. **Device verification**: already satisfied — ZY32CC37X9 is a real, non-rooted Android 12
     phone (fact from [01-toolchain-proof.md](01-toolchain-proof.md)); verification takes under a
     minute via the Play Console mobile app at publish time.
  9. **Privacy cross-ref** ([04-privacy-policy.md](04-privacy-policy.md) decides the rest): the
     user **will host** the policy URL (the Console designated field requires it; no exemption,
     even for zero-data apps). In-app form decided: a **static Spanish "Privacidad" text line**
     (credits/pause menu) stating no personal data is collected — **no web link inside the game**
     (Play accepts "a privacy policy link or text"). Recorded as an F4 scope addition in handoff
     doc §1 + §7.

  Bookkeeping done with this resolution: map Decisions-so-far entry added, Notes package line and
  end-state in-app line corrected; handoff doc §4 package, §1 Privacidad text line, §7 F4
  parenthetical; ticket 04 commented with the commitments above.