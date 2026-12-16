extends Control
## Game over screen (ticket 04, completed by ticket 08) — "EL TIEMPO TE
## ATRAPÓ" + the whole story the run tells: `Sobreviviste N segundos · M
## fragmentos recogidos`, the record (`MEJOR n`), and "¡Nuevo récord!" when
## the run beats it. The full screen suite (title/pause/help, web typography)
## arrives in ticket 09.
##
## Retry mirrors the web: Espacio/Enter (the web's `action`) or a click
## anywhere restarts the run through `Run.start_run()`. Everything here is
## mouse_filter IGNORE so clicks fall through to this handler.
##
## The record line is a deliberate addition over the web's over screen, which
## keeps the record number on the HUD (`MEJOR <best>`) and shows only the
## "¡Nuevo récord!" cheer here; ticket 08 owes the record on this screen (the
## native HUD lands in ticket 09), and the web's own words carry both lines.

@onready var _detail: Label = $Center/Panel/VBox/Detail
@onready var _record: Label = $Center/Panel/VBox/Record
@onready var _new_record: Label = $Center/Panel/VBox/NewRecord


func _ready() -> void:
	visible = false
	Run.game_over.connect(_on_game_over)
	Run.run_started.connect(_on_run_started)


func _on_game_over(survived_seconds: float, fragments_taken: int, best: float, new_record: bool) -> void:
	# web: `Sobreviviste ${Math.floor(elapsed)} segundos · ${shardsTaken}
	# fragmentos recogidos` — `best` arrives already updated (the run's `hurt()`
	# writes the record before emitting), so the line shows the new record when
	# one was set. The web floors with `Math.floor` and groups thousands by
	# locale (`formatScore`); Godot has no locale-aware grouping, so the native
	# line prints the plain integer (flagged in the ticket-08 resolution).
	_detail.text = "Sobreviviste %d segundos · %d fragmentos recogidos" % [floori(survived_seconds), fragments_taken]
	_record.text = "MEJOR %d" % floori(best)
	_new_record.visible = new_record
	visible = true


func _on_run_started() -> void:
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var retry := event.is_action_pressed(&"ui_accept")
	if event is InputEventMouseButton:
		retry = retry or (event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if retry:
		Run.start_run()
		get_viewport().set_input_as_handled()