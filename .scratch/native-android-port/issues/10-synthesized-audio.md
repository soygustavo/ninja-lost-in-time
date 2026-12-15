# 10: Synthesized audio + first-touch unlock

**What to build:** The game sounds like the web version with zero external assets: every cue is synthesized in code at startup — slip whoosh down/up, streak-scaled pickup chime, hit noise, era chord, drone shot, fragment shimmer — and audio unlocks on the first touch despite Android's restrictions.

**Blocked by:** 09 — HUD + Spanish screens + Privacidad line.

**Status:** ready-for-agent

- [ ] All cues synthesized at startup into AudioStreamWAV PCM in code: pickup two-note tone scaled by streak (`620·(1 + min(streak,8)·0.12)`), hit noise (0.35 s) + sawtooth 200→55 Hz, slip pitch-down 980→120 Hz / pitch-up 180→760 Hz, era chord 330/415/494→622 Hz, drone shot, fragment shimmer.
- [ ] No external audio asset files — the project stays self-contained.
- [ ] Audio unlocks on the first touch.
- [ ] Each cue is wired to its mechanic (verified in the editor).

**Sources:** spec (Audio module); handoff §1 (audio cues), §3 (Audio), F4.