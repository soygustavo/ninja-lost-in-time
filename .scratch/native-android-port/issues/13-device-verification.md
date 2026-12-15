# 13: Device verification on ZY32CC37X9

**What to build:** The packaged game is proven on the real phone: the full parity checklist against the living web version and the full device checklist pass — controls, audio, a 10-minute stable session, clean logcat — and screenshots per era plus the game-over screen are captured for the store pack (ticket 15) to reuse.

**Blocked by:** 12 — Polish pass.

**Status:** ready-for-agent

- [ ] Parity checklist vs the web reference: three eras and their enemies, slip with reload + meter, fragmentos with streak, 3 lives + invulnerability, record, pause/exit, Spanish texts.
- [ ] Device checklist: APK installs and launches; audio unlocks on first touch; floating joystick responds analog; multitouch move + slip together; tap-anywhere triggers slip and UI taps don't; back button and pause open pause with continuar/salir.
- [ ] A ~10-minute session: no FPS drop (Godot overlay) and no errors in the package-filtered logcat.
- [ ] HUD legible at phone size; slip meter under the thumb.
- [ ] Screenshots captured: per era (feudal / edo / 3026) and the game-over screen.
- [ ] Known expectations respected, not treated as failures: Motorola Gametime first-launch onboarding (dismiss with "Tal vez más"), preinstalled system-app logcat noise, first-frame jank at launch.
- [ ] Any failure is fixed and re-verified before this ticket closes — ticket 14 builds its release AAB from this verified code.

**Sources:** spec (Testing Decisions); handoff §6.