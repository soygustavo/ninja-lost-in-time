extends Control
## The floating joystick's visual (ticket 11) — the anchor ring and the knob,
## drawn where the thumb is. Pure feedback: the stick's state lives in the
## Touch autoload (touch.gd), which this re-reads every frame (the HUD's
## re-read pattern for Run) — the node holds no input state and stays
## mouse_filter IGNORE so every tap falls through to the world. It joins
## main.tscn after SlipOverlay: the stick paints over the vignette (crisp
## during a slip) and under the screens (which are hidden while playing
## anyway). Colors are the palette's foreground #a9b1d6 at low alpha — the
## HUD scene's convention; the glow/polish is ticket 12.

const RING_COLOR := Color(Pal.UI_FG.r, Pal.UI_FG.g, Pal.UI_FG.b, 0.30) ## foreground #a9b1d6 at 30 % — the stick's reach.
const KNOB_COLOR := Color(Pal.UI_FG.r, Pal.UI_FG.g, Pal.UI_FG.b, 0.55) ## foreground #a9b1d6 at 55 % — the thumb's clamped position.
const RING_WIDTH := 3.0
const KNOB_RADIUS := 18.0

var _was_active := false


func _process(_delta: float) -> void:
	# Redraw while the stick lives, plus one frame after it dies so the clear
	# erases the last drawn ring.
	if Touch.stick_active or _was_active:
		queue_redraw()
		_was_active = Touch.stick_active


func _draw() -> void:
	if not Touch.stick_active:
		return
	draw_arc(Touch.stick_anchor, Touch.STICK_RADIUS, 0.0, TAU, 64, RING_COLOR, RING_WIDTH)
	draw_circle(Touch.stick_knob, KNOB_RADIUS, KNOB_COLOR)