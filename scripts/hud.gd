extends Control
## HUD (ticket 09) — the web reference's `#hud` + `#slip-wrap` (index.html
## lines 11, 21–30 and 42–43), mirrored 1:1: three life rhombs, the score and
## the era tag top-left, the MEJOR line top-right, the slip meter bottom-
## center. The web HUD is visible on every screen (the title screen sits over
## it under its 45 % dim), so this never hides.
##
## Update cadence follows the web: lives ride the `lives_changed` signal (a
## discrete event — the repo's seam convention, like era_banner.gd); score,
## MEJOR, the era tag and the meter re-read `Run` every frame, like the web's
## `draw()` does (the score ticks every real frame), each write guarded so an
## unchanged value never churns the Label.
##
## Ticket 11 adds the run's one control: the on-screen pause button top-right
## (48 px at a 16 px inset), visible only while PLAYING. Its STOP mouse_filter
## consumes its own touch, so the pause tap never falls through to the world as
## a slip (handoff §2); the Best line shifts left to keep clear of it.
##
## Deliberate gaps, all flagged for later tickets: the web's glow (rhombs'
## 10 px box-shadow, the ready/active fill's 12 px glow) is bloom territory
## (ticket 12); letter-spacing (era tag 3 px, meter 2 px) has no Label
## equivalent (era_banner.tscn's note); `#power-tag` waits for the powerups
## (docs/05, ticket 16); the rhombs' 3 px corner radius has no Polygon2D
## equivalent (sharp diamonds).

const ACTIVE_FILL := Pal.UI_ACCENT ## accent #7aa2f7 — web `.active #slip-fill`.
const READY_FILL := Pal.UI_GREEN ## green #9ece6a — web `.ready #slip-fill` (needs `state === 'playing'`).
const IDLE_FILL := Pal.UI_MUTED ## muted #414868 — web `#slip-fill` default: the reload, and ready off-play (title/over/pause).
const BAR_WIDTH := 230.0 ## web `#slip-wrap { width: 230px; }`.

@onready var _score: Label = $TopLeft/Score
@onready var _best: Label = $Best
@onready var _era_tag: Label = $TopLeft/EraGap/EraTag
@onready var _slip_label: Label = $Slip/SlipLabel
@onready var _slip_fill: Panel = $Slip/SlipBar/SlipFill
@onready var _fill_style: StyleBoxFlat = _slip_fill.get_theme_stylebox("panel")
@onready var _pause_button: Button = $PauseButton

var _diamonds: Array[Node2D] = []
var _rings: Array[Node2D] = []


func _ready() -> void:
	Run.lives_changed.connect(_on_lives_changed)
	for life in $TopLeft/Lives.get_children():
		_diamonds.append(life.get_node("Diamond") as Node2D)
		_rings.append(life.get_node("Ring") as Node2D)
	_refresh_lives(Run.lives)
	_refresh_text()
	_pause_button.pressed.connect(_on_pause_pressed)


func _process(_delta: float) -> void:
	_refresh_text()


## The per-frame reads (web: `draw()`'s tail updates score, meter, era tag
## every frame). Each write is guarded — an unchanged value never touches the
## Label.
func _refresh_text() -> void:
	# Score (web: `$('score').textContent = formatScore(score)` in `frame()`).
	_set_text(_score, Run.format_score(Run.score))
	# MEJOR (web: `best === null ? '—' : formatScore(best)` — the em dash until
	# the first record is set; `has_record` tracks that, ticket 08's strict `>`).
	_set_text(_best, "MEJOR " + (Run.format_score(Run.best) if Run.has_record else "—"))
	# Era tag (web: `updateEraTag()` on reset/nextEra — read every frame so the
	# retry/exit resets need no second listener).
	_set_text(_era_tag, Run.era_name())
	# The pause button lives only while the run runs (ticket 11): off-play the
	# screens' own buttons take over, and a stray tap must never pause blindly.
	_pause_button.visible = Run.state == Run.State.PLAYING
	_refresh_slip_meter()


## web `updateLives()`: `el.classList.toggle('off', i >= hearts)` — an on
## rhombus is the red Polygon2D diamond, an off one the fg-35 % Line2D
## outline.
func _refresh_lives(lives: int) -> void:
	for i in _diamonds.size():
		_diamonds[i].visible = i < lives
		_rings[i].visible = i >= lives


## The slip meter (web: `draw()`'s meter block): the label ternary, the fill
## width ternary, and the ready/active classes — ready only while playing, so
## off-play a full meter stays muted (the label still reads TIEMPO LISTO at
## zero cooldown — ticket 18 dropped the web's "— ESPACIO" suffix: the meter
## speaks touch, and the spec story 8 names the states TIEMPO LENTO /
## RECARGANDO… / TIEMPO LISTO). The 12 px glow on ready/active is bloom
## (ticket 12).
func _refresh_slip_meter() -> void:
	var state := Run.slip_state()
	var label := "TIEMPO LISTO"
	var fill := 1.0
	var color := IDLE_FILL
	match state:
		Run.SlipState.ACTIVE:
			label = "TIEMPO LENTO"
			fill = Run.slip_time / Run.SLIP_SECONDS
			color = ACTIVE_FILL
		Run.SlipState.RELOADING:
			label = "RECARGANDO…"
			fill = 1.0 - Run.slip_cd / Run.SLIP_CD
		_:
			if Run.state == Run.State.PLAYING:
				color = READY_FILL
	_set_text(_slip_label, label)
	_slip_fill.offset_right = -BAR_WIDTH * (1.0 - clampf(fill, 0.0, 1.0))
	_fill_style.bg_color = color


func _on_lives_changed(lives: int) -> void:
	_refresh_lives(lives)


## The pause button's tap (ticket 11) — the button's STOP filter consumed the
## touch, so no slip rides it (handoff §2: UI buttons never trigger slip).
func _on_pause_pressed() -> void:
	Run.pause()


func _set_text(label: Label, text: String) -> void:
	if label.text != text:
		label.text = text
