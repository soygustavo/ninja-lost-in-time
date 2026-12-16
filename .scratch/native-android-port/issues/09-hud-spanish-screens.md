# 09: HUD + Spanish screens + Privacidad line

**What to build:** The game speaks Spanish exactly as the web version does: a HUD with life rhombs, score, era name and slip meter; title, pause and help screens with web-verbatim text; and a static "Privacidad" line that satisfies Play's in-app privacy requirement without any web link.

**Blocked by:** 08 — Fragmentos, scoring, streak, record.

**Status:** ready-for-agent

- [ ] HUD: life rhombs, score, current era name (ÉPOCA FEUDAL / EDÔ SOMBRÍO / AÑO 3026), slip meter with the TIEMPO LENTO / RECARGANDO… / TIEMPO LISTO states.
- [ ] Screens: title (NINJA DEL TIEMPO + objective + controls), pause (PAUSA + continuar/salir), game over, help (controls table) — all Spanish text copied 1:1 from the web version.
- [ ] Static Spanish "Privacidad" line (credits or pause menu) stating the game collects no personal data — no web link inside the game.
- [ ] Pause reachable (keyboard for dev; the Android back button arrives in ticket 11); continuar resumes the run, salir exits to the title.

Note (ticket 06 review): the port boots straight into PLAYING without a
`start_run()`, so the first round shows no "LA LÍNEA TEMPORAL SE ROMPE" sign
(the web's `reset()` shows it at load); retries do. The title screen
transitioning through `start_run()` restores it — verify it fires there.

**Sources:** spec (HUD, screens, Privacy in-app element); handoff §1 (Texto de pantallas), F4.