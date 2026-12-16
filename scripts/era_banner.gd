extends Label
## Era announcement banner (ticket 06) — the web reference's `#era-banner`:
## a full-width, top-15 %-height sign in the accent color that announces every
## timeline shift. The web's `showBanner(text)` sets the text, adds the `show`
## class (a 0.5 s CSS opacity fade-in) and removes it after 2200 ms (a 0.5 s
## fade-out); this script owns that fade.
##
## Two signs (web parity): `LA LÍNEA TEMPORAL CAMBIA · <name>` on every era
## shift (`Run.era_changed`), and `LA LÍNEA TEMPORAL SE ROMPE` when a run
## starts (`run_started` — the web's `reset()` shows it before every round).
## The banner sits in `main.tscn` BEFORE SlipOverlay: the web's DOM order is
## hud < era-banner < slipfx < screens, so the vignette paints over the sign.

const FADE_SECONDS := 0.5 ## web: `#era-banner { transition: opacity 0.5s; }`.
const HOLD_SECONDS := 2.2 ## web: `bannerTimeout = setTimeout(..., 2200)` — from the show call, fade-in included.
const RUN_START_TEXT := "LA LÍNEA TEMPORAL SE ROMPE" ## web: `reset()`'s sign.

var _tween: Tween


func _ready() -> void:
	Run.era_changed.connect(_on_era_changed)
	Run.run_started.connect(_show_run_start)


func _on_era_changed(_era_index: int) -> void:
	_show("LA LÍNEA TEMPORAL CAMBIA · %s" % Run.era_name())


func _show_run_start() -> void:
	_show(RUN_START_TEXT)


## Shows `text` on the web's timeline: fade in over 0.5 s, hold until 2.2 s,
## fade out over 0.5 s (the web removes the `show` class at 2200 ms while the
## CSS transition runs). Kills any in-flight fade first — a retry sign during
## an era-shift sign never stacks tweens (the slip overlay's rule).
func _show(text: String) -> void:
	self.text = text
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, FADE_SECONDS)
	_tween.tween_interval(HOLD_SECONDS - FADE_SECONDS)
	_tween.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)