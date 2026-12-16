extends Control
## Pause screen (ticket 09) — the web reference's `#paused` (index.html
## 55–59): "PAUSA" + the resume hint, shown while the run sits in PAUSED.
## Ticket 18 (spec revision 2026-12-16) touch-words the hint: "Toca CONTINUAR
## para continuar" — the web's "Pulsa Esc para continuar" key hint is gone,
## and the button name wears the accent span like the key did. The web's
## second line ("Pulsa Q para volver a Game Vibes") is hidden on the web
## whenever the history holds no launcher (`history.length <= 1`); the native
## port has no launcher at all, so that line is absent here — and salir lands
## on the title, not Game Vibes.
##
## The handoff §2 (approved) adds the touch-ready buttons: CONTINUAR resumes
## the run (`Run.resume()`), SALIR exits to the title (`Run.exit_to_title()`).
## The dev keyboard paths stay in run.gd (Esc/P toggles pause, Q leaves — both
## guarded against the modal help overlay). The static Privacidad line is the
## Play in-app privacy element (spec: "a static Spanish 'Privacidad' text line
## … stating that no personal data is collected — no web link inside the
## game"); its wording follows the approved policy draft ("La app no recopila…
## ningún dato personal").
##
## The buttons are focus_mode NONE so a stray Space (the run-start/slip key)
## can never re-trigger a focused button.

@onready var _continue: Button = $Center/Panel/VBox/Buttons/Continue
@onready var _exit: Button = $Center/Panel/VBox/Buttons/Exit


func _ready() -> void:
	visible = false
	add_to_group(&"screen")
	Run.state_changed.connect(_on_state_changed)
	_continue.pressed.connect(_on_continue)
	_exit.pressed.connect(_on_exit)


## The screen help.gd restores when the overlay closes on this state.
func shows_state(state: int) -> bool:
	return state == Run.State.PAUSED


func _on_state_changed(state: int) -> void:
	visible = state == Run.State.PAUSED


func _on_continue() -> void:
	Run.resume()


func _on_exit() -> void:
	Run.exit_to_title()
