# 04 — Android (export pipeline, release path, privacy)

> Split from the handoff doc §4 into English per ticket 01, plus the pinned toolchain facts from
> `.scratch/chrono-ninja-native/findings/01-toolchain-proof.md` (executed and observed on this
> machine, 2026-12-15). The full recipe lives in that finding — reuse it, do not re-derive it.

## Export preset (this repo's `export_presets.cfg`)

- SDK root: the **user-writable** `~/Android/Sdk` — **NOT** `/opt/android-sdk` (root-owned,
  read-only). The SDK path is pinned in the editor settings (`export/android/android_sdk_path`),
  and exports run with `env -u ANDROID_HOME -u ANDROID_SDK_ROOT`.
- Debug keystore: **Godot's auto-generated debug keystore**
  (`~/.local/share/godot/keystores/debug.keystore`, storepass `android`, created by the editor via
  keytool). No preset keystore config is needed for debug exports.
- Orientation: **portrait-only** via `display/window/handheld/orientation` — the spec revision
  of 2026-12-16 supersedes the handoff doc's landscape decision (ticket 17). This project uses
  `1` (Portrait → merged manifest `android:screenOrientation="portrait"`, int 1): the app never
  rotates to landscape when the device is rotated during play. The design resolution is the
  matching portrait `720×1280` (`window/size/viewport_*`), so on the 720-px-wide proof phone the
  canvas_items stretch stays 1:1 and the HUD keeps the sizes the device passes verified. (The
  toolchain proof ran `4`, Sensor Landscape → manifest 11, device rendering landscape 1600×720 —
  superseded.)
- Package: **`com.apps77g.chrononinja`** (decided 2026-12-15; replaces the never-published
  `dev.omarchy.chrononinja`, permanent from first publication).
- **No special permissions** (all permission options off).
- Gradle build enabled (`gradle_build/use_gradle_build=true`), APK format for debug
  (`gradle_build/export_format=0`), arm64-v8a only for the debug APK (the proof device is arm64).
- **Two presets** since ticket 14: **"Android"** (this debug APK, unchanged) and **"Android
  Release"** (the signed AAB, arm64-v8a + x86_64). The release build is a separate preset rather
  than a flipped flag because `gradle_build/export_format` applies to debug *and* release exports
  alike (engine behavior, read out of the 4.7.2-stable `export_plugin.cpp`): one preset cannot
  emit both the debug APK and the release AAB. See "Release signing and AAB" below.
- `version/code` is a plain incrementing integer from 1; `version/name` is semver (`1.0.0`, …).

## The six pinned quirks (every trap the pipeline hits)

1. **OpenJDK 27 does NOT work; pin JDK 21.** The system java (what the mise shim falls through
   to) kills the gradle 8.11.1 daemon (`Unsupported class file major version 71`). Fix: editor
   setting `export/android/java_sdk_path = "/home/gus/.local/share/mise/installs/java/temurin-21"`.
   Do not rely on `java` on PATH.
2. **`/opt/android-sdk` is read-only** and is Godot's default SDK path — gradle/AGP cannot
   provision there. Fix: user-writable root `~/Android/Sdk` (licenses accepted;
   `platform-tools`, `build-tools;35.0.0/36.0.0/36.1.0`, `platforms;android-36` preinstalled) and
   editor setting `export/android/android_sdk_path = "/home/gus/Android/Sdk"`. The NDK is **not**
   needed (the skeleton declares `ndkVersion 29.0.14206865` but standard Godot exports use
   prebuilt engine libs).
3. **SDK env-var conflict kills the build** (`ANDROID_HOME`/`ANDROID_SDK_ROOT` from two places
   point at different SDKs → AGP error). Fix: run the export as
   `env -u ANDROID_HOME -u ANDROID_SDK_ROOT godot …`.
4. **The gradle skeleton needs an explicit headless install step**:
   `--install-android-build-template` passed **together with** the export flag. Without it:
   `Android build template not installed in the project`. It extracts `android_source.zip` into
   `res://android/build/` (which carries its own `.gdignore`) and writes `android/.build_version`
   = `4.7.2.stable`.
5. **Two project settings are mandatory for any Android export** (validation errors otherwise):
   `textures/vram_compression/import_etc2_astc=true` and `application/config/icon`. This project:
   ETC2/ASTC on in `project.godot`; icon at `assets/icon.png` (512×512, rendered from the web
   game's `icon.svg` with `rsvg-convert`).
6. **Orientation enum** (`display/window/handheld/orientation`): `0 Landscape, 1 Portrait,
   2 Reverse Landscape, 3 Reverse Portrait, 4 Sensor Landscape, 5 Sensor Portrait, 6 Sensor`
   (4.7.2-stable `servers/display/display_server_enums.h`; the gradle exporter maps each to its
   manifest int in `platform/android/export/gradle_export_util.cpp` — Portrait → 1, Sensor
   Landscape → 11). This project uses `1` (Portrait; spec revision 2026-12-16 — see above); the
   toolchain proof used `4`.

## The proven commands (copy-paste, adapted from the finding)

```sh
# one-time editor settings (~/.config/godot/editor_settings-4.7.tres):
#   export/android/java_sdk_path   = "/home/gus/.local/share/mise/installs/java/temurin-21"
#   export/android/android_sdk_path = "/home/gus/Android/Sdk"

cd "/home/gus/Work/ninja lost in time"

# headless import (also verifies the project loads):
godot --headless --editor --quit

# debug APK through the pinned gradle pipeline (template install on first run):
env -u ANDROID_HOME -u ANDROID_SDK_ROOT godot --headless \
  --install-android-build-template --export-debug Android "$PWD/build/chrononinja-debug.apk"

ADB=~/Android/Sdk/platform-tools/adb   # same version as /opt's; no server conflict
$ADB -s ZY32CC37X9 install -r build/chrononinja-debug.apk
$ADB -s ZY32CC37X9 shell monkey -p com.apps77g.chrononinja -c android.intent.category.LAUNCHER 1
droidlog dump -s ZY32CC37X9 -q 'package:com.apps77g.chrononinja' -n 100 --json
# note: droidlog's -p flag only defines `package:mine`; pass an explicit package: query
```

Toolchain versions (from the proven build): gradle **8.11.1** (wrapper-pinned), AGP **8.6.1**,
compileSdk **36**, targetSdk **36** (the 4.7.2 default — an empty `gradle_build/target_sdk`
override is the correct setting), minSdk **24**, `JavaVersion.VERSION_17`, build-tools 36.1.0,
Kotlin 2.1.21. A warm export takes ~35 s; `adb install -r` of the ~80 MB APK ~8 s.

## What the export packs (and what it excludes)

The Godot editor's filesystem scan **skips hidden entries and every dot-prefixed directory**
(`.scratch/`, `.git/`, `.godot/`), so nothing under `.scratch/` is ever imported or exported
(source-verified in 4.7.2 `editor_file_system.cpp::_scan_new_dir`; the include/exclude-filter walk
skips dot directories too). The gradle skeleton's `android/build/` carries its own `.gdignore`.
Verified on the built APK with `unzip -l`: no `.scratch` paths, no `export_presets.cfg` (relevant
once it will hold the release keystore password), no docs. What ships: the project binary, the
scene, the icon, engine caches (compiled scripts join once the project has any).

The toolchain proof's finding warned that "the execution project sets its own export filters"
(the proof packed everything, including throwaway helpers). The scaffold currently ships the
preset defaults (`export_filter="all_resources"`, empty include/exclude) because there is nothing
to filter yet — set `include_filter`/`exclude_filter` (comma-separated, case-insensitive globs;
`*` crosses `/`) as soon as throwaway scripts or non-resource files first appear in the project.

## Icons and splash (polish, F6)

Adaptive icon generated from `~/Games/vibes/chrono-ninja/icon.svg` with `magick`
(foreground/background per density mipmap); dark-theme splash. The scaffold uses the plain
512×512 project icon rendered from the same source.

## Release signing and AAB (locked by the release-path decision; implemented by ticket 14)

The signed AAB comes out of the **same proven gradle pipeline** through the second export
preset, **"Android Release"** (`[preset.1]` in `export_presets.cfg`):
`gradle_build/use_gradle_build=true`, `gradle_build/export_format=1` (AAB), architectures
**arm64-v8a + x86_64**, `version/code=1` (plain incrementing integer — one bump per Play
upload), `version/name="1.0.0"` (semver), package `com.apps77g.chrononinja`, `package/signed=true`,
and the same icons/permissions/screen options as the debug preset.

**Secret handling — the env-var branch of the decision.** This repo has an `origin` remote, so
the release password never lives in `export_presets.cfg`: the preset carries only
`keystore/release` (path) and `keystore/release_user` (`upload`), with
`keystore/release_password=""`. Godot 4.7 reads those fields through `get_or_env`, so the
password reaches the headless export via **`GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`** (with
optional `GODOT_ANDROID_KEYSTORE_RELEASE_PATH` / `…_USER` overrides). The presets file stays
tracked and secret-free; the keystore itself lives **outside the project**.

**Human step — the upload keystore** (the user, in their own terminal; the password never passes
through an agent session). Play App Signing: Google holds the app signing key and can reset a lost
upload key, so losing the keystore file does not lose the app:

```sh
mkdir -p ~/.private/chrononinja && cd ~/.private/chrononinja
keytool -genkeypair -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
```

Alphanumeric password only (special characters can break exports); keystore password = key
password (a Godot requirement); stored only in the user's password manager. Until that file
exists, `--export-release "Android Release"` fails during preset validation — no artifact can be
produced from a missing or half-configured keystore (verified 2026-12-16).

**The release export** (user's terminal; the same env pattern as the debug exports):

```sh
cd "/home/gus/Work/ninja lost in time"
read -rs GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD && export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
env -u ANDROID_HOME -u ANDROID_SDK_ROOT godot --headless \
  --export-release "Android Release" "$PWD/build/chrononinja-release.aab"
unset GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
```

(`read -rs` keeps the password out of the shell history.) The gradle skeleton wires
`signingConfigs.release` into the release build type, so the bundle comes out signed with the
upload key — Play requires the uploaded AAB itself to be signed (unsigned bundles are rejected
with "All uploaded bundles must be signed").

**Re-verify, don't trust**: signature / targetSdk 36 / package / 64-bit code / 16 KB alignment
are checked on the built artifact — the full command list lives in
[06-verification.md](06-verification.md). The pipeline was proven end-to-end on 2026-12-16 with
a throwaway keystore supplied through the three env vars: the AAB built (~1 min warm, two ABIs),
its embedded signature verified and fingerprint-matched against the keystore, and bundletool
generated installable, 16 KB-aligned APKs from it (details in 06-verification.md). Play Console
account registration happens **after** the port is built; the closed test (14 days, ~15 testers)
is a human to-do. Full resolution: `.scratch/chrono-ninja-native/issues/03-release-path.md`.

## Privacy (hosted + in-app)

The privacy policy is published **before** the listing: create the repo
`soygustavo/chrononinja-privacy` with GitHub Pages, publish the approved text from
`.scratch/chrono-ninja-native/drafts/04-privacy-policy.md` as `index.html` (refresh the
"last updated" date), and use its URL in the Play Console designated field (human step, together
with the Data safety form). In-app element: a static Spanish "Privacidad" text line — **no web
link inside the game**.

## Store asset pack (ticket 15)

The listing material for the human Play steps lives on disk in **`store-pack/`** at the repo root:
flat 512×512 store icon (32-bit PNG with alpha), 1024×500 feature graphic (24-bit PNG, no alpha),
per-era + game-over screenshots, and the Spanish title/short/full description drafts within
Play's 30/80/4000 limits. `store-pack/README.md` holds the manifest (file → Play Console field),
the verified specs, the screenshot provenance and resolution note, the alt texts, and the
copy-paste drafts. The directory carries a `.gdignore`, so Godot never imports or exports the
pack — repo material for the Console, never shipped inside the AAB. **Screenshot resolution:**
720×1600 portrait is the proof phone's portrait render (ticket 19's verified captures, reused
verbatim) — it meets Play's hard limits (every side 320–3840 px, ratio ≤ 2.3, ≤ 8 MB each) and
sits below the 1080×1920 recommendation for promotional placement; nothing is upscaled. Account
registration and listing entry remain human steps.