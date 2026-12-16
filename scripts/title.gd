extends Control
## Title screen (ticket 09) — the web reference's `#title` (index.html
## 47–53): "NINJA DEL TIEMPO" + the objective + the controls line, shown over
## the fresh world and the always-on HUD while the run sits in TITLE (the web
## boots into `state = 'title'` with this screen `.show`).
##
## The web's chi-powerups hint ("Fragmentos de chi brillan junto al peligro…")
## is deliberately NOT copied: the powerups are out of the port's scope
## (docs/05 — they arrive after the touch port, ticket 16), and a title
## promising katana/barrera/imán/x2 the game does not have would mislead. The
## ticket-16 agent adds the line back with the powerups. Flagged in the
## resolution.
##
## Starts the run on the web's `action` (Space/Enter — the built-in `ui_accept`)
## or a left click anywhere (web: `wasClicked(0)` in the title branch),
## through `Run.start_run()` — which broadcasts `run_started`, so the banner
## signs "LA LÍNEA TEMPORAL SE ROMPE" (the ticket-06 review note: the title
## transition restores the first-round sign). Every node is mouse_filter
## IGNORE so the click falls through to this handler (game_over.gd's pattern),
## and the run-start key is consumed here, so it never doubles as a slip
## (run.gd's `_unhandled_input` runs last and never sees it).

func _ready() -> void:
	visible = false
	add_to_group(&"screen")
	Run.state_changed.connect(_on_state_changed)
	_on_state_changed(Run.state)


## The screen help.gd restores when the overlay closes on this state.
func shows_state(state: int) -> bool:
	return state == Run.State.TITLE


func _on_state_changed(state: int) -> void:
	visible = state == Run.State.TITLE


func _unhandled_input(event: InputEvent) -> void:
	if not visible or Run.ui_is_modal():
		return
	var start := event.is_action_pressed(&"ui_accept")
	if event is InputEventMouseButton:
		start = start or (event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if start:
		Run.start_run()
		get_viewport().set_input_as_handled()
