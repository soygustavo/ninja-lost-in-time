extends Control
## Help overlay (ticket 09) — the web reference's `#help` (index.html
## 68–79, 1153–1157): opens on `?` (the `help` action — physical Slash,
## layout-independent like the web's `event.code === 'Slash'`) whenever the
## run is NOT playing, and closes on any key.
##
## The web swaps the screen underneath out while help is up (`show('help')`
## toggles exactly one `.show` class), so the native overlay hides its sibling
## screens on open and restores the one for the current state on close — one
## dim at a time, like the web. State cannot move while help swallows every
## key (run.gd's modal guards + this root's STOP filter keep the run frozen),
## so the state at close is the state help was open from (the web's
## `_helpFrom`).
##
## Table rows 1:1 except one deliberate drop and the powerups paragraph, both
## flagged in the resolution: the "Esc / P" row loses "volver a todos los
## juegos" (a Game Vibes trip the native port has no launcher for). The "M /
## Sonido" row returned with ticket 10's audio (the `mute` action). The powers
## paragraph stays out with the powerups (docs/05, ticket 16).
##
## Modal: the root is a full-rect mouse_filter STOP while visible — it blocks
## the GUI underneath (a deliberate divergence from the web's
## pointer-events:none quirk, through which a click reaches the pause buttons
## behind the help) — and the screen joins/leaves the "modal" group so
## run.gd's state keys and the other screens stand down regardless of input
## order (this node, last in main.tscn, sees a key first; run.gd's
## `_unhandled_input` runs last).

func _ready() -> void:
	visible = false
	add_to_group(&"screen")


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
		_open()
		get_viewport().set_input_as_handled()


func _open() -> void:
	visible = true
	add_to_group(&"modal")
	# web show('help'): the screen underneath loses its .show.
	var screens: Array = get_tree().get_nodes_in_group(&"screen")
	for screen in screens:
		if screen != self:
			screen.visible = false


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
