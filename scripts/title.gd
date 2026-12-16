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
## Ticket 18 (spec revision 2026-12-16): the objective stays web-verbatim;
## the controls line and the hint speak touch — "Joystick para moverte · Toca
## para empezar" and "Toca ? para todos los controles" — and the "?" hint
## gains its touch affordance: the HelpButton (the screen's one STOP node, the
## HUD's pause-button pattern), which opens the help overlay through its
## public `open()`. The web's key references (←↑↓→ / WASD / Espacio / ?) leave
## every player-visible string; the keyboard paths below stay for dev testing
## only and are never displayed.
##
## Starts the run on a tap or click anywhere (touch arrives as the emulated
## mouse — ticket 11 — beside the dev keyboard's Space/Enter, the built-in
## `ui_accept`), through `Run.start_run()` — which broadcasts `run_started`,
## so the banner signs "LA LÍNEA TEMPORAL SE ROMPE" (the ticket-06 review
## note: the title transition restores the first-round sign). Every node is
## mouse_filter IGNORE so the start tap falls through to this handler
## (game_over.gd's pattern), and the run-start key is consumed here, so it
## never doubles as a slip (run.gd's `_unhandled_input` runs last and never
## sees it).

@onready var _help_button: Button = $HelpButton


func _ready() -> void:
	visible = false
	add_to_group(&"screen")
	Run.state_changed.connect(_on_state_changed)
	_help_button.pressed.connect(_on_help_pressed)
	_on_state_changed(Run.state)


## The screen help.gd restores when the overlay closes on this state.
func shows_state(state: int) -> bool:
	return state == Run.State.TITLE


func _on_state_changed(state: int) -> void:
	visible = state == Run.State.TITLE


## The "?" touch affordance (ticket 18): opens the help overlay — the title's
## entry point to the touch controls table (the dev `help` key action stays
## in help.gd). The overlay is found through its group — the same seam
## help.gd uses to restore the screens. Its own tap is consumed by the
## button's STOP filter, so it never falls through as a run-start tap.
func _on_help_pressed() -> void:
	var help := get_tree().get_first_node_in_group(&"help_overlay") as Control
	if help != null:
		help.open()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or Run.ui_is_modal():
		return
	var start := event.is_action_pressed(&"ui_accept")
	if event is InputEventMouseButton:
		start = start or (event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if start:
		Run.start_run()
		get_viewport().set_input_as_handled()
