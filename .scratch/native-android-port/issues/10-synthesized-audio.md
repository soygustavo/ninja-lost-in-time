# 10: Synthesized audio + first-touch unlock

**What to build:** The game sounds like the web version with zero external assets: every cue is synthesized in code at startup — slip whoosh down/up, streak-scaled pickup chime, hit noise, era chord, drone shot, fragment shimmer — and audio unlocks on the first touch despite Android's restrictions.

**Blocked by:** 09 — HUD + Spanish screens + Privacidad line.

**Status:** done

- [x] All cues synthesized at startup into AudioStreamWAV PCM in code: pickup two-note tone scaled by streak (`620·(1 + min(streak,8)·0.12)`), hit noise (0.35 s) + sawtooth 200→55 Hz, slip pitch-down 980→120 Hz / pitch-up 180→760 Hz, era chord 330/415/494→622 Hz, drone shot, fragment shimmer.
- [x] No external audio asset files — the project stays self-contained.
- [x] Audio unlocks on the first touch.
- [x] Each cue is wired to its mechanic (verified in the editor).

**Sources:** spec (Audio module); handoff §1 (audio cues), §3 (Audio), F4.

## Resolution (2026-12-16)

Every cue is synthesized at startup into 16-bit mono AudioStreamWAV PCM by
the new `Audio` autoload (`scripts/audio.gd`), wired to its mechanic through
the seams earlier tickets left, and unlocked on the first touch; verified
with a throwaway 108-assertion checker driving the real scene headlessly
plus a windowed screenshot of the help screen (both deleted after passing —
tickets 03–09 precedent). Audible/device verification stays with ticket 13
per the spec's testing decision (no code-level test seam).

- **Synthesis:** `_tone()` ports the web's `sound()` (OscillatorNode +
  GainNode: exponential frequency slide under an exponential gain decay to
  0.0001) and `_noise()` ports `noise()` (white noise through an RBJ
  lowpass BiquadFilter at the node's default Q under the same decay);
  `_build_cues()` bakes each cue once at boot — slip whoosh down
  (980→120 Hz sine 0.6 s + noise(0.3, 0.1, 800)) / up (180→760 Hz), the
  streak-scaled pickup chime `620·(1+min(streak,8)·0.12)` in eight
  pre-made two-note variants (the cap makes every streak ≥ 8 share the
  top), the hit (noise(0.35, 0.3, 400) + sawtooth 200→55 Hz), the era
  chord (330/415 held + 494→622), the drone shot (1200→300 Hz square),
  the fragment shimmer (1560→2080 Hz sine). A 12-voice player pool plays
  them, so overlapping cues each get a voice like the web's fresh nodes.
  The noise layers draw from a private RNG — a seeded run's spawn stream
  stays untouched (docs/03).
- **Wiring:** the run's signals carry the cues (`slip_started`,
  `slip_ended`, `era_changed`, `fragment_collected`, and the new
  `hit_landed` seam emitted in `hurt()` after its guards, like the web's
  cue inside `hurt()`); the spawner calls `Audio.drone_shot()` /
  `Audio.shimmer()` where the web fires them (`fireBullet()` /
  `spawnShard()`).
- **Unlock:** the web's AudioContext only runs after a gesture
  (`_unlockSound()` on keydown/pointerdown; every cue returns early until
  then); the native counterpart is the `unlocked` flag flipped by the first
  touch in `_input` — before every screen, so the title's start gesture
  unlocks too — with keys and clicks unlocking as on the web. Cues stand
  down until then.
- **Mute (scope note):** the web's M-key mute (`saved.get('muted')`) and
  its help-table row, which ticket 09 deferred to this ticket ("audio is
  ticket 10"): the `mute` action (M) toggles `muted`, cues stand down while
  set, the flag persists in the run's ConfigFile (own section, load-first
  writes so neither writer clobbers the record) like the web's localStorage
  entry, and the help table's "M / Sonido activado o no" row is back in the
  web's order. Beyond the ticket's four checkboxes — flagged here and in
  the commit; the powers paragraph stays out with the powerups (ticket 16).
- **Self-contained:** no audio asset files anywhere — the checker walks the
  project source for wav/ogg/opus/mp3/flac/aiff and finds none; every
  stream is synthesized PCM in code.
- **Engine facts settled while probing:** `Input.parse_input_event`
  delivers on the NEXT frame headlessly and a synthetic touch also raises
  the emulated mouse event; `DirAccess.remove_absolute` rejects `user://`
  paths silently (the checker's cleanup uses `DirAccess.open("user://")`);
  the headless editor import generates the script's `.uid`.
- **Code-review pass:** no hard standards violations and no missing
  criteria; the judgement calls left unfixed (the exponential-decay
  expression repeated in `_tone`/`_noise`, int wave constants where run.gd
  uses enums for closed sets, the public `play()`/`cues` seam) are noted
  here rather than churned.