---
Type: findings
Ticket: 01-toolchain-proof
Date: 2026-12-15
---

# Toolchain proof — Godot 4 → Android debug APK on this machine

Answers [01-toolchain-proof.md](../issues/01-toolchain-proof.md). Everything below was executed and
observed on 2026-12-15, not read from docs. Community claims from
[02-play-requirements §9](02-play-requirements.md) were re-verified against the 4.7.2-stable source
and the built artifact where noted.

## Verdict

**PASS — the pipeline works end-to-end on this machine**, with six recorded pins/fixes (below). A
minimal Godot 4.7.2 project exported a debug APK through the gradle path, which installs and runs on
ZY32CC37X9 in landscape with a clean package-filtered logcat, and the artifact passes both Play build
gates on the debug build: **targetSdkVersion 36** (the 4.7.2 default, no override needed) and
**16 KB page alignment** (`zipalign -c -P 16` → Verification successful). No release build was
needed for the proof; release signing mechanics remain ticket 03's decision.

The proof project (kept as a reference, disposable): `.scratch/chrono-ninja-native/toolchain-proof/`
— `project.godot`, `main.tscn` (ColorRect + Label), `icon.png` (512×512, rendered from the web
game's `icon.svg` with `rsvg-convert`), `export_presets.cfg`, `android/build/` (installed gradle
skeleton), `build/proof-debug.apk` (80 MB).

## The chain, as proven

1. `sudo pacman -S --needed godot` → **4.7.2-2** (extra). Editor version string:
   `4.7.2.stable.arch_linux.ed1daf0bf`.
2. Export templates: no pacman package ships them; downloaded
   `Godot_v4.7.2-stable_export_templates.tpz` (1,281,349,702 bytes) from the GitHub 4.7.2-stable
   release and extracted to `~/.local/share/godot/export_templates/4.7.2.stable/` — **the .tpz
   extracts with a `templates/` prefix that must be stripped** (the editor expects the files flat in
   the version dir: `android_debug.apk`, `android_release.apk`, `android_source.zip`, …).
   The arch editor accepts the official `4.7.2.stable` template dir: the gradle skeleton's
   `.build_version` identifier is plain `4.7.2.stable`, arch suffix not included.
3. Minimal project headless-imported in 2.8 s (`godot --headless --editor --quit`).
4. Android debug APK via gradle (fixes 3–6 below required), 33.4 s warm.
5. `adb -s ZY32CC37X9 install -r` → Success, 8.4 s.
6. Launch via `monkey -c android.intent.category.LAUNCHER 1` → process alive, scene on screen in
   landscape, clean logcat (see Verification).

## Quirks and fixes — every trap the execution session will hit

1. **OpenJDK 27 does NOT work; pin JDK 21.** The system java (what the mise shim falls through to —
   `mise ls` shows temurin-21 installed but the shim resolves to `/usr/lib/jvm/java-27-openjdk`)
   starts the gradle 8.11.1 daemon, then the build dies at script compile:
   `BUG! exception in phase 'semantic analysis' in source unit '_BuildScript_' Unsupported class
   file major version 71` (71 = Java 27 class files; Gradle 8.11 supports ≤ 23). Fix: editor
   setting `export/android/java_sdk_path = "/home/gus/.local/share/mise/installs/java/temurin-21"`
   (stable symlink → `temurin-21.0.13.1+2.0.LTS`; gradle 8.11 + AGP 8.6.1 are happy, skeleton
   compiles at JavaVersion 17). Do not rely on `java` on PATH.
2. **`/opt/android-sdk` is root-owned and read-only** — and it is Godot's *default*
   `export/android/android_sdk_path`. It passes Godot's validation (has `platform-tools`/adb) but
   gradle/AGP cannot provision build-tools or platforms there. Fix: user-writable root
   `~/Android/Sdk` (licenses accepted, `platform-tools`, `build-tools;35.0.0`, `build-tools;36.0.0`,
   `platforms;android-36` preinstalled) and set
   `export/android/android_sdk_path = "/home/gus/Android/Sdk"`. AGP then auto-provisions whatever
   the skeleton asks for (it pulled `build-tools;36.1.0` during the successful build). Note:
   `sdkmanager` is deprecated here — the new "Android CLI" replaced it and, when initializing the
   root, pulled the whole bundle (~6 GB: NDK 26.1, emulator, system-images, cmake). **The NDK is not
   needed**: the skeleton declares `ndkVersion 29.0.14206865` but the successful build never
   downloaded it (standard Godot exports use prebuilt engine libs).
3. **SDK env-var conflict kills the build.** Shell env carries `ANDROID_HOME`/`ANDROID_SDK_ROOT`
   from two places (`~/.bashrc` → `~/Android/Sdk`; `/etc/profile.d/android-sdk-cmdline-tools-latest.sh`
   → `/opt/android-sdk`). Godot overrides `ANDROID_HOME` for the gradle subprocess from its editor
   setting, leaving `ANDROID_SDK_ROOT` pointing elsewhere → AGP:
   `Several environment variables and/or system properties contain different paths to the SDK`.
   Fix: run the export as `env -u ANDROID_HOME -u ANDROID_SDK_ROOT godot …`.
4. **Gradle skeleton needs an explicit headless install step**:
   `--install-android-build-template` passed together with `--export-debug`. Without it:
   `Android build template not installed in the project`. It extracts `android_source.zip` into
   `res://android/build/` and writes `android/.build_version` = `4.7.2.stable`.
5. **Two project settings are mandatory for any Android export** (validation errors otherwise):
   `textures/vram_compression/import_etc2_astc=true` ("ETC2/ASTC texture compression is required
   for Android export") and `application/config/icon` ("No project icon specified"). The proof used
   `icon.png` rendered from `~/Games/vibes/chrono-ninja/icon.svg` via `rsvg-convert -w 512 -h 512`
   (same source F6's adaptive icon will use).
6. **Orientation**: `display/window/handheld/orientation` enum (dumped live from the editor):
   `0 Landscape, 1 Portrait, 2 Reverse Landscape, 3 Reverse Portrait, 4 Sensor Landscape,
   5 Sensor Portrait, 6 Sensor`. Proof used 4 (Sensor Landscape) → manifest
   `android:screenOrientation="11"`; device renders landscape (1600×720 screencap).

## Skeleton facts (from `android_source.zip`, 4.7.2-stable)

Gradle **8.11.1** (wrapper-pinned, downloads ~130 MB on first run), AGP **8.6.1**, compileSdk **36**,
targetSdk **36**, minSdk **24**, `JavaVersion.VERSION_17`, NDK 29.0.14206865 (not required, see
quirk 2), buildTools **36.1.0**, Kotlin 2.1.21. Source-level confirmation of the Play-gate default:
`DEFAULT_TARGET_SDK_VERSION = 36` and `DEFAULT_MIN_SDK_VERSION = 24` in
`platform/android/export/export_plugin.cpp` (4.7.2-stable) — the community claim in
[02 §9](02-play-requirements.md) is correct, and an empty `gradle_build/target_sdk` override is the
right setting.

## Verification results (debug artifact)

- `aapt2 dump badging`: `package: name='dev.omarchy.chrononinja' versionCode='1' versionName='1.0'`,
  `targetSdkVersion:'36'`, `compileSdkVersion='36'`, `native-code: 'arm64-v8a'` (64-bit gate ✓),
  `minSdkVersion=24`, `debuggable=true`, `extractNativeLibs=false`.
- `zipalign -c -P 16 -v 4 build/proof-debug.apk` → **Verification successful** (16 KB gate ✓ on the
  bundled `lib/arm64-v8a/libgodot_android.so`, 76 MB).
- `apksigner verify --print-certs`: `CN=Godot, OU=Godot Engine, O=Stichting Godot, C=NL` — that is
  **Godot's auto-generated debug keystore** (`~/.local/share/godot/keystores/debug.keystore`,
  created by the editor via keytool, storepass `android`; source:
  `_create_editor_debug_keystore_if_needed`). No preset keystore config needed for debug exports.
  Release keystore/Play App Signing mechanics = ticket 03.
- Device ZY32CC37X9 (moto g30, **Android 12 / API 31**, arm64-v8a, no `su` → non-rooted): install
  Success; launch → `pidof` alive; package-filtered logcat
  (`droidlog dump -s ZY32CC37X9 -q 'package:dev.omarchy.chrononinja' -n 100 --json`) shows a clean
  boot: `Godot Engine v4.7.2.stable.official.ed1daf0bf` (runtime string from the official-built
  template; same commit as the arch editor), `renderingDevice: opengl3`, `renderer:
  gl_compatibility`, `Godot native layer initialization completed: true`, OpenGL ES 3.2
  Compatibility on Adreno. First-frame jank only (`Davey! 752 ms`, `Skipped 49 frames`) — normal.
  No crashes/stack traces from our package; the only ERROR/stacktrace entries in the whole buffer
  belong to preinstalled system apps (`info.kfsoft.android.TrafficIndicator`, PhoneInterfaceManager
  "No UICC"). Screencap shows the proof scene in landscape.
- **Android 16 back gesture (Godot #117653)**: PR merged 2026-04-07; shipped in **4.6.3**
  (changelog: "Input: Android: Fix handling of back navigation when targeting API level 36") and
  therefore in **4.7.x** — present in the engine used here. Caveat: the proof device is Android 12,
  so the predictive-back path (where `onBackPressed`/`KEYCODE_BACK` are no longer dispatched) cannot
  be exercised on it; F5's back-button→pause must be re-checked on an Android 16 device if one is
  available.
- Device-side noise to expect: Motorola **Gametime** (game-mode) shows a first-launch onboarding
  dialog over the game on first launch; dismiss by tapping "Tal vez más". Not our app.

## Timings (this machine, 2026-12-15)

| Step | Time |
|---|---|
| `pacman -S godot` (75 MB + deps) | minutes, unmeasured |
| templates .tpz download (1.28 GB) | ~6 min, unmeasured precisely |
| headless editor import | 2.8 s |
| export attempt 1 — JDK 27, incl. gradle 8.11.1 wrapper download | 14.4 s (failed: class v71) |
| export attempt 2 — JDK 21, SDK env conflict | 33.9 s (failed) |
| export attempt 3 — success (warm daemon, AGP deps already cached in `~/.gradle`) | 33.4 s |
| `adb install -r` (80 MB) | 8.4 s |

A cold machine (no `~/.gradle` cache) will add the wrapper + AGP/dependency downloads to attempt-3
time; nothing else changes. The gradle daemon from a failed JDK-27 attempt is simply reported
incompatible and a fresh one starts — no cleanup needed.

## Copy-paste for the execution session (F1)

```sh
# one-time editor settings (~/.config/godot/editor_settings-4.7.tres):
#   export/android/java_sdk_path   = "/home/gus/.local/share/mise/installs/java/temurin-21"
#   export/android/android_sdk_path = "/home/gus/Android/Sdk"

cd <project-dir>
env -u ANDROID_HOME -u ANDROID_SDK_ROOT godot --headless \
  --install-android-build-template --export-debug Android "$PWD/build/<name>-debug.apk"

ADB=~/Android/Sdk/platform-tools/adb   # 37.0.3, same version as /opt's; no server conflict
$ADB -s ZY32CC37X9 install -r build/<name>-debug.apk
$ADB -s ZY32CC37X9 shell monkey -p dev.omarchy.chrononinja -c android.intent.category.LAUNCHER 1
droidlog dump -s ZY32CC37X9 -q 'package:dev.omarchy.chrononinja' -n 100 --json
# note: droidlog's -p flag only defines `package:mine`; pass an explicit package: query
```

## Open items handed onward (not decided here)

- Release keystore + Play App Signing + AAB: ticket [03-release-path](../issues/03-release-path.md)
  (unblocked now that 02 is resolved).
- x86_64 ABI: proof shipped arm64-only (device is arm64). Add x86_64 only if emulator testing is
  wanted.
- Adaptive/store icons, splash: F6 (proof used a plain project icon; Godot falls back to its
  default launcher icon when `launcher_icons/*` are empty).
- The proof project packs everything (`export_filter="all_resources"`), including the throwaway
  `dump_orient.gd` helper — harmless; the execution project should set its own filters.