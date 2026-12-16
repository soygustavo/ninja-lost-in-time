extends Control
## Help overlay (ticket 09; touch-worded by ticket 18, spec revision
## 2026-12-16) — the web reference's `#help` (index.html 68–79, 1153–1157).
## The table is the touch controls table: every row maps to a touch gesture or
## an on-screen button (Joystick = moverte, Toca = deslizamiento temporal,
## Botón de pausa / Atrás = pausa, continuar). The web's "M / Sonido" row is
## gone — the mute toggle has no touch affordance (the M key stays dev-only,
## audio.gd) — and the "? / Esta ayuda" row goes with it: help is reached by
## the title's "?" button (title.tscn's HelpButton, which calls the public
## `open()` below), or for dev by the `help` key action (physical Slash,
## layout-independent like the web's `event.code === 'Slash'`), whenever the
## run is NOT playing. It closes on a tap — the root's STOP filter delivers
## the tap's pointer events to `_gui_input` below (press-only, so the raw
## release riding the tap that opened it can never close it again) — or, for
## dev, on any key (the web closes on any key too).
##
## The web swaps the screen underneath out while help is up (`show('help')`
## toggles exactly one `.show` class), so the native overlay hides its sibling
## screens on open and restores the one for the current state on close — one
## dim at a time, like the web. State cannot move while help swallows every
## input (run.gd's modal guards + this root's STOP filter keep the run
## frozen), so the state at close is the state help was open from (the web's
## `_helpFrom`).
##
## Modal: the root is a full-rect mouse_filter STOP while visible — it blocks
## the GUI underneath (a deliberate divergence from the web's
## pointer-events:none quirk, through which a click reaches the pause buttons
## behind the help) — and the screen joins/leaves the "modal" group so
## run.gd's state keys and the other screens stand down regardless of input
## order (this node, last in main.tscn, sees a key first; run.gd's
## `_unhandled_input` runs last).

const HELP_OVERLAY_GROUP := &"help_overlay" ## The group title.gd's "?" button finds the overlay through — the touch entry point (ticket 18).


func _ready() -> void:
	visible = false
	add_to_group(&"screen")
	add_to_group(HELP_OVERLAY_GROUP)


## Opens the overlay — public: the title's "?" button (ticket 18) calls it,
## and the dev `help` key action below lands here too. Guarded, so a second
## open while visible is a no-op.
func open() -> void:
	if visible:
		return
	visible = true
	add_to_group(&"modal")
	# web show('help'): the screen underneath loses its .show.
	var screens: Array = get_tree().get_nodes_in_group(&"screen")
	for screen in screens:
		if screen != self:
			screen.visible = false


## Closes on a tap (ticket 18): the root's STOP filter delivers pointer
## events here — the emulated mouse press of a tap and the raw touch press
## both arrive (the engine dispatches the emulated mouse first — touch.gd's
## note), and press-only means the raw release riding the tap that OPENED the
## overlay (the "?" button's emulated-mouse release opens it) never closes it
## again. The web closes on any key — that key path stays in
## `_unhandled_input` for dev.
func _gui_input(event: InputEvent) -> void:
	if not visible:
		return
	var press: bool = (event is InputEventMouseButton and event.pressed) \
		or (event is InputEventScreenTouch and event.pressed)
	if press:
		_close()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		# web: KEY_REPEAT = false — a held key never re-triggers (echoes never
		# re-add to `_pressed`), so an echo must not close or reopen the help.
		return
	if visible:
		# web frame(): `state === 'help'` → any pressed key → show(_helpFrom).
		if event is InputEventKey and event.pressed:
			_close()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"help") and Run.state != Run.State.PLAYING:
		open()
		get_viewport().set_input_as_handled()


func _close() -> void:
	visible = false
	remove_from_group(&"modal")
	# Restore the screen for the current state — each screen owns the answer
	# through its `shows_state()` (the has_method check keeps the contract
	# optional for future screens that join the group). The array stays
	# untyped so the duck-typed call resolves at runtime.
	var screens: Array = get_tree().get_nodes_in_group(&"screen")
	for screen in screens:
		if screen != self and screen.has_method(&"shows_state"):
			screen.visible = screen.shows_state(Run.state)
