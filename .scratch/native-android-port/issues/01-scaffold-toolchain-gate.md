# 01: Scaffold + toolchain gate on the phone

**What to build:** The Godot 4 project exists at the repo root and a minimal scene proves the whole machine→phone pipeline before any game code is written: the project imports headlessly, exports a debug APK through the pinned gradle pipeline, installs and launches on the real phone in landscape with a clean logcat, and the artifact passes the Play build gates. Project docs are split into the seven files the handoff defines (vision, rules, controls, Godot map, Android, powerups handoff, verification), in English.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] Godot 4.7.2 project at the repo root (`/home/gus/Work/ninja lost in time/`), with `docs/` holding the seven handoff docs in English and `scenes/`, `scripts/`, `assets/` present; `.scratch/` excluded from exports.
- [ ] Android export preset: package `com.apps77g.chrononinja`, landscape orientation, Godot's auto-generated debug keystore, no special permissions.
- [ ] The six pinned quirks from the toolchain proof are in place: temurin-21 JDK (not system OpenJDK 27), user-writable SDK root `~/Android/Sdk`, exports run with `ANDROID_HOME`/`ANDROID_SDK_ROOT` unset, `--install-android-build-template` passed together with the export flag, ETC2/ASTC texture compression + project icon set (export validation fails without them).
- [ ] A minimal test scene is exported as a debug APK reusing the proven commands from the toolchain-proof finding (prior art at `.scratch/chrono-ninja-native/toolchain-proof/`) — the pipeline is not re-derived.
- [ ] APK installs and launches on ZY32CC37X9; scene visible in landscape; package-filtered logcat clean (only expected noise: Motorola Gametime onboarding, preinstalled system-app noise, first-frame jank).
- [ ] Play gates re-verified on the debug artifact: targetSdkVersion 36, 64-bit native code, `zipalign -c -P 16` passes.

**Sources:** spec `.scratch/specs/01-native-android-port.md` (Android export section); handoff doc F1 + §4; finding `.scratch/chrono-ninja-native/findings/01-toolchain-proof.md` (copy-paste section).