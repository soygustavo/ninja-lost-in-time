# 14: Signed release AAB + artifact verification

**What to build:** The Play-ready artifact exists and verifies itself: a signed AAB built from the verified game through the same proven gradle pipeline, with every Play gate — signature, targetSdk 36, 16 KB alignment, 64-bit code, package — checked on the artifact rather than trusted. Includes the human step: the user generates the upload keystore in their own terminal, and no password passes through the session.

**Blocked by:** 13 — Device verification on ZY32CC37X9.

**Status:** ready-for-agent

- [ ] Human step: the user generates the upload keystore in their own terminal at `~/.private/chrononinja/upload-keystore.jks` (alias `upload`, RSA 2048, validity 10000 days), alphanumeric password with keystore password = key password (a Godot requirement), stored only in their password manager; the keystore stays outside the project.
- [ ] The password reaches headless exports only via the export preset; if a git remote is ever added, the presets file is gitignored or the keystore-password environment variable is used instead.
- [ ] Headless release export through the proven pipeline: gradle build enabled, AAB format, arm64-v8a + x86_64, versionCode a plain incrementing integer from 1, semver versionName, same env pattern as the debug exports.
- [ ] Artifact verified, not trusted: apksigner signature check; targetSdkVersion 36, package `com.apps77g.chrononinja` and 64-bit code via aapt2/bundletool on the merged manifest; 16 KB page alignment via bundletool config dump and `zipalign -c -P 16`.
- [ ] Built from the code that passed ticket 13; if any fix landed after verification, rebuild and re-verify.

**Sources:** spec (Release signing and AAB); wayfinder resolution `.scratch/chrono-ninja-native/issues/03-release-path.md`; finding `01-toolchain-proof.md`; handoff §4.