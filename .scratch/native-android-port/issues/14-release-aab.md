# 14: Signed release AAB + artifact verification

**What to build:** The Play-ready artifact exists and verifies itself: a signed AAB built from the verified game through the same proven gradle pipeline, with every Play gate — signature, targetSdk 36, 16 KB alignment, 64-bit code, package — checked on the artifact rather than trusted. Includes the human step: the user generates the upload keystore in their own terminal, and no password passes through the session.

**Blocked by:** 13 — Device verification on ZY32CC37X9.

**Status:** blocked-on-user — every agent-side piece is done and dry-run proven; the upload keystore is a human step by the ticket's own security rule (no password passes through a session), and the signed artifact + its verification are blocked until it exists (see Resolution).

- [ ] Human step: the user generates the upload keystore in their own terminal at `~/.private/chrononinja/upload-keystore.jks` (alias `upload`, RSA 2048, validity 10000 days), alphanumeric password with keystore password = key password (a Godot requirement), stored only in their password manager; the keystore stays outside the project.
- [x] The password reaches headless exports only via the export preset; if a git remote is ever added, the presets file is gitignored or the keystore-password environment variable is used instead.
- [ ] Headless release export through the proven pipeline: gradle build enabled, AAB format, arm64-v8a + x86_64, versionCode a plain incrementing integer from 1, semver versionName, same env pattern as the debug exports.
- [ ] Artifact verified, not trusted: apksigner signature check; targetSdkVersion 36, package `com.apps77g.chrononinja` and 64-bit code via aapt2/bundletool on the merged manifest; 16 KB page alignment via bundletool config dump and `zipalign -c -P 16`.
- [ ] Built from the code that passed ticket 13; if any fix landed after verification, rebuild and re-verify.

**Sources:** spec (Release signing and AAB); wayfinder resolution `.scratch/chrono-ninja-native/issues/03-release-path.md`; finding `01-toolchain-proof.md`; handoff §4.

## Resolution (2026-12-16)

Commit `07a81a1` (implementation). Everything an agent can do is done and **proven end-to-end
with a throwaway keystore**; the only open lines are the ticket's own human step and the
artifact gates that hang off it.

**What landed.**

- `export_presets.cfg`: second preset **"Android Release"** (`[preset.1]`) — gradle build on,
  `export_format=1` (AAB), arm64-v8a + x86_64, `version/code=1`, `version/name="1.0.0"`,
  package `com.apps77g.chrononinja`, `keystore/release` = the decided path, `release_user=upload`,
  `release_password=""`. A separate preset (not a flipped flag) because `export_format` applies
  to debug *and* release exports alike — read out of the 4.7.2-stable `export_plugin.cpp` — so
  one preset cannot emit both the debug APK and the release AAB. The debug "Android" preset is
  byte-identical to before (diff-verified); the headless import parses both.
- **Secret handling takes the decision's remote-exists branch** (criterion 2): the repo has an
  `origin` remote, so the password never enters the tracked presets file — it reaches headless
  exports via `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` (Godot reads the keystore fields through
  `get_or_env`; confirmed in source and in the arch binary's strings). The keystore stays outside
  the project. docs/04-android.md records the human keystore step and the user's export command
  (`read -rs` keeps the password out of shell history; same `env -u` pattern as debug).
- docs/06-verification.md carries the full release-AAB verification recipe + the bundletool
  tool path (`~/Android/Sdk/bundletool/bundletool.jar` 1.18.1, installed for this ticket).

**The pipeline was proven, not assumed** (throwaway keystore in `/tmp/opencode`, three env vars,
artifact deleted afterwards — `build/` only ever held the debug APK):

- **Guard first:** `--export-release "Android Release"` without the keystore fails loudly at
  preset validation ("Either Release Keystore, Release User AND Release Password settings must be
  configured OR none of them") — no artifact can come from a missing/half-configured keystore.
- **Dry-run export** from the ticket-13-verified HEAD (no game code changed since — this ticket
  touched config/docs only): AAB built in ~1 min warm, both ABIs.
- **Every gate passed on that AAB:** `bundletool dump manifest` → package
  `com.apps77g.chrononinja`, versionCode 1, versionName 1.0.0, `targetSdkVersion="36"`,
  minSdk 24; `bundletool dump config` → `uncompressNativeLibraries: enabled, alignment:
  PAGE_ALIGNMENT_16K` (the ticket's "bundletool config dump"); `zipalign -c -P 16` → Verification
  successful; `unzip -l` → `base/lib/arm64-v8a/` + `base/lib/x86_64/`, zero junk;
  `bundletool validate` → valid. Signature: `jarsigner -verify` → `jar verified` and
  `keytool -printcert -jarfile` fingerprints matched the keystore's; `bundletool build-apks` →
  `apksigner verify --print-certs` on a generated split APK showed the upload cert, and that
  APK's `.so` entries are stored **uncompressed and 16 KB aligned** (the final installable form).

**One forced adaptation, documented in docs/06:** `apksigner` cannot open an AAB directly (it
expects the APK layout — "Missing AndroidManifest.xml", observed), so the signature gate runs as
Google's docs prescribe: jarsigner/keytool fingerprint match on the bundle itself, and apksigner
on the APKs bundletool generates from it. Same for "64-bit code on the merged manifest" — the
manifest carries no ABI info; ABIs are checked via `unzip -l` on the bundle and `aapt2 dump
badging` on a generated split. Every gate the criterion names is covered; only the literal tool
assignment moved where the tools required.

**What remains (the blocked lines):**

1. **Human step** — the user, in their own terminal (docs/04-android.md has the verbatim
   commands): `keytool -genkeypair … upload-keystore.jks` (alias `upload`, RSA 2048, validity
   10000, alphanumeric password = keystore password, into their password manager only), then the
   release export with `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` set via `read -rs`.
2. **The artifact gates** (criteria 3–5) re-run on the real signed AAB with the docs/06 recipe —
   the user can run them, or a follow-up agent session can run the password-free ones (manifest,
   config dump, zipalign, ABI/junk, jarsigner/keytool) once `build/chrononinja-release.aab`
   exists; only the apksigner-via-build-apks step needs the password.
3. If any game-code fix lands between the keystore step and the real build, criterion 5's
   rebuild-and-re-verify applies (nothing has landed since ticket 13's verification).