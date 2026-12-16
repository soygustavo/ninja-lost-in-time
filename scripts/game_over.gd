extends Control
## Minimal game over screen (ticket 04) — "EL TIEMPO TE ATRAPÓ" + survival
## time + retry. The full screen suite (title/pause/help, web typography, the
## record line) arrives in ticket 09; this screen carries only what ticket 04
## owes: the loss title, `Sobreviviste N segundos`, and a way back into the
## run.
##
## Retry mirrors the web: Espacio/Enter (the web's `action`) or a click
## anywhere restarts the run through `Run.start_run()`. Everything here is
## mouse_filter IGNORE so clicks fall through to this handler.

@onready var _detail: Label = $Center/Panel/VBox/Detail


func _ready() -> void:
	visible = false
	Run.game_over.connect(_on_game_over)
	Run.run_started.connect(_on_run_started)


func _on_game_over(survived_seconds: float) -> void:
	# web: `Sobreviviste ${Math.floor(elapsed)} segundos · ${shardsTaken}
	# fragmentos recogidos` — the fragment half arrives with ticket 08.
	_detail.text = "Sobreviviste %d segundos" % floori(survived_seconds)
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