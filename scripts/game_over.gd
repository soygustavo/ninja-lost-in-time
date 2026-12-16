extends Control
## Game over screen (ticket 04, completed by ticket 08) — "EL TIEMPO TE
## ATRAPÓ" + the whole story the run tells: `Sobreviviste N segundos · M
## fragmentos recogidos`, the record (`MEJOR n`), and "¡Nuevo récord!" when
## the run beats it. The screen suite around it (title/pause/help, ticket 09)
## restores this screen through `shows_state()` when the help overlay closes
## on the over state.
##
## The retry hint speaks touch (ticket 18, spec revision 2026-12-16): "Toca
## para volver a intentarlo" replaces the web's "Pulsa Espacio para volver a
## intentarlo". The retry itself mirrors the web: a tap anywhere (touch
## arrives as the emulated mouse — ticket 11) or the dev keyboard's
## Espacio/Enter (the web's `action`) restarts the run through
## `Run.start_run()`. Everything here is mouse_filter IGNORE so taps fall
## through to this handler.
##
## The record line is a deliberate addition over the web's over screen, which
## keeps the record number on the HUD (`MEJOR <best>` — the native HUD,
## ticket 09, carries it too) and shows only the "¡Nuevo récord!" cheer here;
## the web's own words carry both lines.

@onready var _detail: Label = $Center/Panel/VBox/Detail
@onready var _record: Label = $Center/Panel/VBox/Record
@onready var _new_record: Label = $Center/Panel/VBox/NewRecord


func _ready() -> void:
	visible = false
	add_to_group(&"screen")
	Run.game_over.connect(_on_game_over)
	Run.run_started.connect(_on_run_started)


## The screen help.gd restores when the overlay closes on this state — the
## story labels keep the data the `game_over` signal cached.
func shows_state(state: int) -> bool:
	return state == Run.State.OVER


func _on_game_over(survived_seconds: float, fragments_taken: int, best: float, new_record: bool) -> void:
	# web: `Sobreviviste ${Math.floor(elapsed)} segundos · ${shardsTaken}
	# fragmentos recogidos` — `best` arrives already updated (the run's `hurt()`
	# writes the record before emitting), so the line shows the new record when
	# one was set. The numbers go through `Run.format_score` — the web's
	# `formatScore` minus the locale grouping (the ticket-08/09 decision: the
	# plain integer, so the HUD and this screen read the same).
	_detail.text = "Sobreviviste %d segundos · %d fragmentos recogidos" % [floori(survived_seconds), fragments_taken]
	_record.text = "MEJOR %s" % Run.format_score(best)
	_new_record.visible = new_record
	visible = true


func _on_run_started() -> void:
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	# The modal check is the belt-and-braces for help.gd's input order: while
	# the help overlay is open it hides this screen AND swallows every key, so
	# a retry never fires through it (ticket 09).
	if not visible or Run.ui_is_modal():
		return
	var retry := event.is_action_pressed(&"ui_accept")
	if event is InputEventMouseButton:
		retry = retry or (event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if retry:
		Run.start_run()
		get_viewport().set_input_as_handled()