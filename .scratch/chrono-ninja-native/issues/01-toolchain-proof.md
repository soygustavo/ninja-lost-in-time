---
Type: task
Status: resolved
Assignee: opencode-session
---

# Prove the Godot → Android toolchain end-to-end

## Question

Does the pipeline the whole port rests on actually work on this machine? Prove it end-to-end, in
order: pacman `godot` (4.7.2 in `extra`) → export templates acquired → a minimal Godot 4 project in
this workspace → Android **debug** APK export using `/opt/android-sdk` (OpenJDK 27 via the mise
shim, gradle under the hood) → `adb -s ZY32CC37X9 install -r` → the app launches on the phone with
clean logcat (via the `droidlog` skill).

Resolution records what it took — template acquisition, JDK/gradle quirks, whether OpenJDK 27 works
as-is or a pinned older JDK is needed, build and install timings — so the execution session (handoff
F1) never has to rediscover them. If it fails: record exactly where it broke and what a fix would
require; the fix-or-pivot decision then graduates from the map's fog into a ticket.

The proof must also check the exported artifact against the two Play build gates
([findings §9](../findings/02-play-requirements.md)) rather than trust community claims: the merged
manifest's `targetSdkVersion` (36 required since 2026-08-31; Godot 4.5 templates reportedly default
to 35 — a rejected build — while 4.6.3+/4.7 default to 36, and pacman ships 4.7.2), and 16 KB
page-size alignment of the bundled native libs (`zipalign -c -P 16` on the APK, or `bundletool` on
an AAB; NDK r28+ produces this by default). Also note the Android 16 back-gesture fix (Godot issue
#117653, in 4.6.3+/4.7) — the port's back-button → pause behavior depends on it. Both checks run on
the debug artifact; no release build is needed for the proof.

Mode: AFK — the agent drives this alone.

## Comments

- 2026-12-15 (opencode-session): **Resolved — PASS end-to-end.** Every step of the question ran on
  this machine: pacman godot 4.7.2-2 → official 4.7.2.stable templates (manually fetched; the .tpz
  needs its `templates/` prefix stripped) → minimal project → gradle debug APK → install + launch on
  ZY32CC37X9 with a clean package-filtered logcat and a landscape screenshot of the proof scene.
  Both Play build gates verified on the debug artifact: targetSdkVersion 36 (the 4.7.2 default,
  `DEFAULT_TARGET_SDK_VERSION = 36` confirmed in source) and 16 KB alignment (`zipalign -c -P 16`
  successful). No release build needed. The fix-or-pivot fog did not materialize as a pivot: the
  blockers that surfaced all had in-session fixes, recorded as six pinned quirks (JDK 21 pin —
  system OpenJDK 27 breaks gradle 8.11.1 with "Unsupported class file major version 71";
  user-writable SDK root because /opt/android-sdk is read-only; `env -u ANDROID_HOME
  -u ANDROID_SDK_ROOT`; `--install-android-build-template`; ETC2 + icon project settings;
  orientation enum). Back-gesture fix #117653 confirmed present (4.6.3+/4.7); device is Android 12
  so the predictive-back path can't be exercised here. Full detail, timings, and copy-paste
  commands: [findings/01-toolchain-proof.md](../findings/01-toolchain-proof.md).