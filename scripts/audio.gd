extends Node
## Synthesized audio (ticket 10) — every cue the web reference synthesizes
## through WebAudio is synthesized here at startup into AudioStreamWAV PCM,
## so the project stays self-contained with zero external audio files (the
## spec's Audio module).
##
## The web builds its sounds live: `sound()` is an OscillatorNode whose
## frequency slides exponentially (`exponentialRampToValueAtTime`) under a
## gain that decays exponentially to 0.0001, and `noise()` is white noise
## through a lowpass BiquadFilterNode under that same decay. `_tone()` and
## `_noise()` below port those two shapes; `_build_cues()` synthesizes each
## cue ONCE at boot into a 16-bit mono AudioStreamWAV at the project's rate,
## and `play()` fires the streams from a small pool of AudioStreamPlayers —
## the native counterpart of the web's fresh-node-per-sound.
##
## The cues, each quoted from the web call it ports:
## - slip whoosh down/up — `sound(980, 0.6, 'sine', 120, 0.14)` +
##   `noise(0.3, 0.1, 800)` on activation, `sound(180, 0.35, 'sine', 760,
##   0.1)` on end (web: `startSlip()` / the slip countdown's end).
## - pickup chime — two notes scaled by the streak, `f = 620·(1+min(streak,
##   8)·0.12)`: `sound(f, 0.09, 'triangle', f·1.5, 0.12)` + `sound(f·1.5,
##   0.14, 'triangle', f·2, 0.09)` (web: `updateShards()`'s pickup branch).
##   Eight variants are pre-synthesized — the cap makes every streak ≥ 8
##   share the top one.
## - hit — `noise(0.35, 0.3, 400)` + `sound(200, 0.4, 'sawtooth', 55, 0.22)`
##   (web: `hurt()`).
## - era chord — 330 and 415 held 0.5 s + 494→622 over 0.6 s, triangles
##   (web: `nextEra()`).
## - drone shot — `sound(1200, 0.08, 'square', 300, 0.04)` (web:
##   `fireBullet()`).
## - fragment shimmer — `sound(1560, 0.12, 'sine', 2080, 0.05)` (web:
##   `spawnShard()`).
##
## Wiring: the run's signals carry the cues (`slip_started`, `slip_ended`,
## `era_changed`, `fragment_collected`, `hit_landed` — this autoload listens);
## the spawner calls `drone_shot()` and `shimmer()` where the web fires them
## (`fireBullet()` / `spawnShard()`).
##
## Unlock (web parity): the web's AudioContext only runs after a gesture —
## `_unlockSound()` on every keydown/pointerdown, and every cue returns early
## until then (`_audio?.state !== 'running'`). The native counterpart is the
## `unlocked` flag: the first touch flips it (`_input` runs before every
## screen, so the touch that starts the run from the title unlocks too —
## the web unlocks on keys and clicks as well, and so does this), and `play()`
## stands down until then. Mute (web: the M key, `_muted` read from
## localStorage): the `mute` action toggles `muted`, cues stand down while it
## is set, and the flag persists through the run's ConfigFile like the web's
## `saved.set('muted', ...)` — same file, own section, load-first writes so
## neither writer clobbers the other.
##
## Determinism: the noise layers draw from this autoload's private RNG, never
## `Run.rng` — a seeded run's spawn stream stays untouched (docs/03). The web
## redraws its noise per call (`Math.random()`); the port bakes it once at
## boot, which reads the same in play.

const SAMPLE_RATE := 44100 ## The project's default bus rate — every stream synthesizes 1:1, no resampling.
const RAMP_FLOOR := 0.0001 ## web: `sound()` and `noise()` both exponential-ramp their gain to 0.0001.

## The oscillator types the cues use (web: OscillatorNode `type`).
const WAVE_SINE := 0
const WAVE_SQUARE := 1
const WAVE_TRIANGLE := 2
const WAVE_SAWTOOTH := 3

const PLAYER_COUNT := 12 ## Voices in the pool — overlapping cues (two pickups in a frame, a hit inside an era chord) each get one, like the web's fresh nodes.

## The mute flag's home — the run's ConfigFile (run.gd's RECORD_PATH), own
## section. Both writers load first, so the record and the mute survive each
## other's writes (run.gd's `_save_record()` rule, mirrored here).
const MUTE_PATH := "user://chrono-ninja.cfg"
const MUTE_SECTION := "audio"
const MUTE_KEY := "muted"

## The synthesized cues, by name — filled once at boot by `_build_cues()`.
## `pickup` is an Array[AudioStreamWAV] of the eight streak variants
## (index = min(streak, 8) − 1).
var cues: Dictionary = {}

## The first-touch unlock flag (web: the AudioContext's running state) and
## the mute flag (web: `_muted`).
var unlocked := false
var muted := false

var _players: Array[AudioStreamPlayer] = []
var _round_robin := 0
## The noise layers' private source — never the run's seeded RNG (docs/03).
var _noise_rng := RandomNumberGenerator.new()


func _ready() -> void:
	_noise_rng.randomize()
	for i in PLAYER_COUNT:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	_build_cues()
	_load_mute()
	# The run's seams (run.gd flags each one for this ticket).
	Run.slip_started.connect(_on_slip_started)
	Run.slip_ended.connect(_on_slip_ended)
	Run.era_changed.connect(_on_era_changed)
	Run.fragment_collected.connect(_on_fragment_collected)
	Run.hit_landed.connect(_on_hit_landed)


## Unlock + mute (web: `_unlockSound()` on every keydown/pointerdown,
## `wasPressed('mute')` toggled every frame regardless of state — even while
## help is open). `_input` runs before every screen, so the first gesture is
## seen even when a screen consumes it to act (the title's start click, the
## pause buttons).
func _input(event: InputEvent) -> void:
	if not unlocked and _is_gesture(event):
		unlocked = true
	if event.is_action_pressed(&"mute"):
		muted = not muted
		_save_mute()


## The web's unlocking gestures: a pointerdown or a keydown (echoes don't
## re-trigger — the web's `_pressed` never re-adds a held key). On Android the
## first touch is the gesture that matters; keys and clicks cover the editor
## and desktop, exactly like the web's `pointerdown` + `keydown` pair.
static func _is_gesture(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		return event.pressed
	if event is InputEventKey:
		return event.pressed and not event.echo
	if event is InputEventMouseButton:
		return event.pressed
	return false


## Plays `stream` — the native `sound()` call. Stands down while muted or
## locked (web: `if (_muted || _audio?.state !== 'running') return;`). The
## pool prefers an idle voice and falls back to stealing the round-robin
## slot, so a cue never waits on another.
func play(stream: AudioStreamWAV) -> void:
	if muted or not unlocked or stream == null:
		return
	var player := _players[_round_robin]
	for candidate in _players:
		if not candidate.playing:
			player = candidate
			break
	player.stream = stream
	player.play()
	_round_robin = (_round_robin + 1) % _players.size()


## The drone shot (web: `fireBullet()`'s `sound(1200, 0.08, 'square', 300,
## 0.04)`) — the spawner calls it where the web fires it.
func drone_shot() -> void:
	play(cues.drone_shot)


## The fragment shimmer (web: `spawnShard()`'s `sound(1560, 0.12, 'sine',
## 2080, 0.05)`) — the spawner calls it where the web plays it.
func shimmer() -> void:
	play(cues.shimmer)


func _on_slip_started() -> void:
	play(cues.slip_down)


func _on_slip_ended() -> void:
	play(cues.slip_up)


func _on_era_changed(_era_index: int) -> void:
	play(cues.era_chord)


func _on_fragment_collected(streak: int) -> void:
	# The cap: every streak ≥ 8 shares the top variant (web:
	# `Math.min(streak, 8)`), and streaks start at 1 (run.gd).
	play(cues.pickup[mini(streak, 8) - 1])


func _on_hit_landed() -> void:
	play(cues.hit)


## Synthesizes every cue at boot (the spec: "every cue synthesized at startup
## into AudioStreamWAV PCM in code"). Each layer quotes the web call it ports;
## the numbers are the web's, unchanged.
func _build_cues() -> void:
	# web startSlip(): sound(980, 0.6, 'sine', 120, 0.14) + noise(0.3, 0.1, 800).
	cues.slip_down = _mix([
		_tone(980.0, 120.0, 0.6, 0.14, WAVE_SINE),
		_noise(0.3, 0.1, 800.0, _noise_rng),
	])
	# web slip countdown end: sound(180, 0.35, 'sine', 760, 0.1).
	cues.slip_up = _mix([
		_tone(180.0, 760.0, 0.35, 0.1, WAVE_SINE),
	])
	# web hurt(): noise(0.35, 0.3, 400) + sound(200, 0.4, 'sawtooth', 55, 0.22).
	cues.hit = _mix([
		_noise(0.35, 0.3, 400.0, _noise_rng),
		_tone(200.0, 55.0, 0.4, 0.22, WAVE_SAWTOOTH),
	])
	# web nextEra(): sound(330, 0.5, 'triangle', 330, 0.09) +
	# sound(415, 0.5, 'triangle', 415, 0.09) + sound(494, 0.6, 'triangle', 622, 0.11).
	cues.era_chord = _mix([
		_tone(330.0, 330.0, 0.5, 0.09, WAVE_TRIANGLE),
		_tone(415.0, 415.0, 0.5, 0.09, WAVE_TRIANGLE),
		_tone(494.0, 622.0, 0.6, 0.11, WAVE_TRIANGLE),
	])
	# web fireBullet(): sound(1200, 0.08, 'square', 300, 0.04).
	cues.drone_shot = _mix([
		_tone(1200.0, 300.0, 0.08, 0.04, WAVE_SQUARE),
	])
	# web spawnShard(): sound(1560, 0.12, 'sine', 2080, 0.05).
	cues.shimmer = _mix([
		_tone(1560.0, 2080.0, 0.12, 0.05, WAVE_SINE),
	])
	# web updateShards() pickup: f = 620·(1+min(streak,8)·0.12);
	# sound(f, 0.09, 'triangle', f·1.5, 0.12) + sound(f·1.5, 0.14, 'triangle', f·2, 0.09).
	# Eight variants — the cap makes every streak ≥ 8 share the top one.
	var pickup_streams: Array[AudioStreamWAV] = []
	for streak in range(1, 9):
		var f := 620.0 * (1.0 + float(streak) * 0.12)
		pickup_streams.append(_mix([
			_tone(f, f * 1.5, 0.09, 0.12, WAVE_TRIANGLE),
			_tone(f * 1.5, f * 2.0, 0.14, 0.09, WAVE_TRIANGLE),
		]))
	cues.pickup = pickup_streams


## One synthesized tone — the port of the web's `sound()`: an oscillator whose
## frequency slides exponentially from `freq_from` to `freq_to` over
## `seconds` (`exponentialRampToValueAtTime`), under a gain that decays
## exponentially from `volume` to RAMP_FLOOR over the same span. The slide's
## instantaneous frequency is integrated per sample into the phase (the
## oscillator); equal endpoints hold a constant frequency, like the web's
## ramp-to-same-value.
static func _tone(freq_from: float, freq_to: float, seconds: float, volume: float, wave: int) -> PackedFloat32Array:
	var count := int(ceil(SAMPLE_RATE * seconds))
	var out := PackedFloat32Array()
	out.resize(count)
	var phase := 0.0
	var decay := log(RAMP_FLOOR / volume) / seconds
	for i in count:
		var t := float(i) / SAMPLE_RATE
		var freq := freq_from
		if not is_equal_approx(freq_from, freq_to):
			freq = freq_from * pow(freq_to / freq_from, t / seconds)
		phase += TAU * freq / SAMPLE_RATE
		out[i] = volume * exp(decay * t) * _wave_sample(wave, phase)
	return out


## The port of the web's `noise()`: white noise through a lowpass
## BiquadFilterNode (RBJ coefficients at the node's default Q = 1) under the
## same exponential gain decay. The cutoff is the web's `tone` — lower sounds
## duller (handoff §1). The noise draws from the caller's RNG — the autoload
## passes its private one, never the run's seeded stream (docs/03).
static func _noise(seconds: float, volume: float, cutoff: float, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var count := int(ceil(SAMPLE_RATE * seconds))
	var out := PackedFloat32Array()
	out.resize(count)
	# RBJ lowpass coefficients, normalized by a0 (direct-form I below).
	var w0 := TAU * cutoff / SAMPLE_RATE
	var alpha := sin(w0) / 2.0 # Q = 1: sin(w0)/(2Q)
	var cos_w0 := cos(w0)
	var b0 := (1.0 - cos_w0) / 2.0
	var b1 := 1.0 - cos_w0
	var b2 := b0
	var a0 := 1.0 + alpha
	var a1 := -2.0 * cos_w0
	var a2 := 1.0 - alpha
	b0 /= a0
	b1 /= a0
	b2 /= a0
	a1 /= a0
	a2 /= a0
	var x1 := 0.0
	var x2 := 0.0
	var y1 := 0.0
	var y2 := 0.0
	var decay := log(RAMP_FLOOR / volume) / seconds
	for i in count:
		var t := float(i) / SAMPLE_RATE
		var x := rng.randf_range(-1.0, 1.0)
		var y := b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
		x2 = x1
		x1 = x
		y2 = y1
		y1 = y
		out[i] = volume * exp(decay * t) * y
	return out


## Mixes layers into one stream — the web plays them as separate nodes
## starting together, so the sum is what reaches the speaker. Clamped at full
## scale in `_to_stream()`; no cue here comes close (the era chord peaks near
## 0.29).
static func _mix(layers: Array[PackedFloat32Array]) -> AudioStreamWAV:
	var length := 0
	for layer in layers:
		length = maxi(length, layer.size())
	var out := PackedFloat32Array()
	out.resize(length)
	for layer in layers:
		for i in layer.size():
			out[i] += layer[i]
	return _to_stream(out)


## Float samples → a 16-bit mono AudioStreamWAV at SAMPLE_RATE — little-endian
## PCM, the format AudioStreamWAV expects (the web's float buffer quantized
## to 16 bits, same as every WAV encoder).
static func _to_stream(samples: PackedFloat32Array) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		var v := int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF
	stream.data = data
	return stream


## One oscillator sample — the web's OscillatorNode types as the cues use
## them: sine; square (±1, +1 first half); triangle ((2/π)·asin(sin), rising
## from zero like the node); sawtooth (rising −1→1, like the node).
static func _wave_sample(wave: int, phase: float) -> float:
	match wave:
		WAVE_SINE:
			return sin(phase)
		WAVE_SQUARE:
			return 1.0 if sin(phase) >= 0.0 else -1.0
		WAVE_TRIANGLE:
			return (2.0 / PI) * asin(sin(phase))
		_:
			return 2.0 * fmod(phase, TAU) / TAU - 1.0


## Loads the mute flag at boot (web: `saved.get('muted', false)`). A missing
## file reads as unmuted; a wrong-typed value — junk — is ignored, like the
## record's junk guard (run.gd).
func _load_mute() -> void:
	var config := ConfigFile.new()
	if config.load(MUTE_PATH) != OK:
		return
	var value: Variant = config.get_value(MUTE_SECTION, MUTE_KEY, false)
	if value is bool:
		muted = value


## Writes the mute flag on every toggle (web: `saved.set('muted', _muted)`).
## Loads first so the record section survives the shared-file write.
func _save_mute() -> void:
	var config := ConfigFile.new()
	config.load(MUTE_PATH)
	config.set_value(MUTE_SECTION, MUTE_KEY, muted)
	config.save(MUTE_PATH)
