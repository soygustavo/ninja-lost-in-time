# 01: Scaffold + toolchain gate on the phone

**What to build:** The Godot 4 project exists at the repo root and a minimal scene proves the whole machine→phone pipeline before any game code is written: the project imports headlessly, exports a debug APK through the pinned gradle pipeline, installs and launches on the real phone in landscape with a clean logcat, and the artifact passes the Play build gates. Project docs are split into the seven files the handoff defines (vision, rules, controls, Godot map, Android, powerups handoff, verification), in English.

**Blocked by:** None (can start immediately).

**Status:** done

- [x] Godot 4.7.2 project at the repo root (`/home/gus/Work/ninja lost in time/`), with `docs/` holding the seven handoff docs in English and `scenes/`, `scripts/`, `assets/` present; `.scratch/` excluded from exports.
- [x] Android export preset: package `com.apps77g.chrononinja`, landscape orientation, Godot's auto-generated debug keystore, no special permissions.
- [x] The six pinned quirks from the toolchain proof are in place: temurin-21 JDK (not system OpenJDK 27), user-writable SDK root `~/Android/Sdk`, exports run with `ANDROID_HOME`/`ANDROID_SDK_ROOT` unset, `--install-android-build-template` passed together with the export flag, ETC2/ASTC texture compression + project icon set (export validation fails without them).
- [x] A minimal test scene is exported as a debug APK reusing the proven commands from the toolchain-proof finding (prior art at `.scratch/chrono-ninja-native/toolchain-proof/`) — the pipeline is not re-derived.
- [x] APK installs and launches on ZY32CC37X9; scene visible in landscape; package-filtered logcat clean (only expected noise: Motorola Gametime onboarding, preinstalled system-app noise, first-frame jank).
- [x] Play gates re-verified on the debug artifact: targetSdkVersion 36, 64-bit native code, `zipalign -c -P 16` passes.

**Sources:** spec `.scratch/specs/01-native-android-port.md` (Android export section); handoff doc F1 + §4; finding `.scratch/chrono-ninja-native/findings/01-toolchain-proof.md` (copy-paste section).

## Resolution (2026-12-15)

Scaffold built at the repo root and the whole machine→phone pipeline re-proven on it, reusing the
finding's commands verbatim (`env -u ANDROID_HOME -u ANDROID_SDK_ROOT godot --headless
--install-android-build-template --export-debug Android …`).

- **Project:** `project.godot` (name "Ninja del Tiempo", features `4.7`+`Mobile`, gl_compatibility
  renderer + mobile, ETC2/ASTC on, viewport 1280×720, `display/window/handheld/orientation=4` —
  the Sensor Landscape value proven end-to-end on the device), `scenes/main.tscn` (ColorRect +
  Label test scene in the project palette), `scripts/`, `assets/icon.png` (the proof's 512×512
  icon rendered from the web game's `icon.svg`), `docs/` with the seven handoff docs in English
  (`00-vision` … `06-verification`; English filenames per the spec's docs-in-English convention,
  each doc mapping to its handoff section). Headless import: clean, 3.0 s.
- **Preset:** copied from the proven one; only `package/unique_name=com.apps77g.chrononinja` and
  `version/name="1.0.0"` (semver per the release decision) changed. Debug APK, arm64-v8a only
  (device ABI; the release AAB adds x86_64 in ticket 14), gradle build on, keystore fields empty
  (= Godot's auto-generated debug keystore), zero permissions.
- **`.scratch/` exclusion:** the engine's filesystem scan skips every dot-prefixed directory
  (source-verified in 4.7.2 `editor_file_system.cpp::_scan_new_dir`; the include/exclude-filter
  walk skips them too), so no preset filter is needed or effective there. The spec's note that
  "the execution project sets its own export filters" (findings, open items) is recorded in
  `docs/04-android.md`: filters get set when the first throwaway script appears. Verified on the
  built APK: `unzip -l` shows no `.scratch` paths, no `export_presets.cfg`, no docs — only the
  project binary, scene, icon, engine caches.
- **Device gate (ZY32CC37X9):** `install -r` Success (8.9 s); monkey launch; process alive;
  screencap 1600×720 landscape with the scene visible; the Motorola Gametime onboarding dialog
  from the expected-noise list did not appear this launch;
  package-filtered logcat clean: `Godot Engine v4.7.2.stable.official.ed1daf0bf`,
  `renderingDevice: opengl3` / `gl_compatibility`, native layer init completed,
  `OnGodotMainLoopStarted`, expected first-frame `Davey!` jank. Two additional platform entries
  documented as expected noise (added to `docs/06-verification.md`): `E AudioSystem | invalid
  attributes` and `W RegularContextFactory | creating OpenGL ES 3.0 context` — both fire inside
  engine startup before any project code runs (this project has no scripts), reproducible on a
  fresh launch; not a project defect.
- **Play gates on the debug artifact:** `aapt2 dump badging` → package
  `com.apps77g.chrononinja`, `targetSdkVersion:'36'`, `minSdkVersion:'24'`, `native-code:
  'arm64-v8a'`, no `uses-permission` lines; `zipalign -c -P 16 -v 4` → Verification successful;
  `apksigner verify --print-certs` → `CN=Godot, OU=Godot Engine, O=Stichting Godot, C=NL`
  (Godot's auto-generated debug keystore).
- **Repo hygiene:** `.gitignore` adds `/android/` (the regenerable gradle skeleton); README links
  `docs/`. `export_presets.cfg` is committed with empty keystore fields (no secrets yet); ticket
  14 must handle the keystore-password/remote rule then.