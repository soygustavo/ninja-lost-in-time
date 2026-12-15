# 11: Touch controls

**What to build:** The game is fully playable on the phone: a floating joystick that anchors where the thumb lands and gives analog movement, a quick tap anywhere that triggers time slip without fighting the movement finger, and pause reachable via the Android back button or an on-screen button — never an accidental exit. This is the first phone-playable build.

**Blocked by:** 10 — Synthesized audio + first-touch unlock.

**Status:** ready-for-agent

- [ ] Floating joystick: a touch that moves more than ~24 px anchors the stick at that point; analog 0..1 vector (magnitude counts — no accidental full-speed running); releasing returns it to 0.
- [ ] Tap = time slip: a touch under ~200 ms without movement, anywhere in the play area; distinguished from the joystick by movement and time thresholds.
- [ ] Multitouch: moving with one finger while tapping with another (independent touch IDs).
- [ ] UI buttons (pause, top-right) consume their own touch and never trigger slip.
- [ ] Android back button and the pause button both open pause, never direct exit; the pause screen offers continuar/salir.
- [ ] System gestures disabled in the play area; viewport scaling for high DPI.
- [ ] Verified on ZY32CC37X9: debug build installed, a full run played by touch only, back button opens pause. (The Android 16 predictive-back path can't be exercised on this device — re-check if an Android 16 device becomes available, per the spec.)

**Sources:** spec (Touch input); handoff §2, F5.