# 02 — Controls (touch, approved design)

> Split from the handoff doc §2 into English per ticket 01. The design was approved with the user;
> do not re-decide without asking.

- **Floating joystick**: a touch that **moves** more than ~24 px anchors the stick at that point;
  analog vector 0..1 (magnitude counts — no accidental full-speed running). On release it returns
  to 0.
- **Tap = time slip**: a quick touch (**< ~200 ms**) **without moving**, anywhere in the play
  area. It must be distinguished from the joystick by movement and time thresholds.
- **Multitouch**: moving with one finger + tapping with another must work (independent touch IDs).
- **UI buttons** (pause, top-right) consume their own touch and do **not** trigger slip.
- **Android back button** and the pause button → open pause (never direct exit); the pause screen
  offers continuar/salir.
- In Godot: `InputEventScreenTouch`/`InputEventScreenDrag` via `_unhandled_input`; disable system
  gestures in the play area; viewport scaling for high DPI.

## Note: Android 16 predictive back

The Android 16 predictive-back fix (Godot #117653) is present in 4.7, but the proof device
(ZY32CC37X9, Android 12) cannot exercise that path — re-check back-button behavior on an Android 16
device if one becomes available.