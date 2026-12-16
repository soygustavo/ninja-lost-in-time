extends TextureRect
## Time-slip vignette (ticket 05) — the web reference's `#slipfx`: a full-
## screen radial gradient (transparent center → accent #7aa2f7 at 30 % toward
## the edges) that marks the slip. The web fades it with a 0.3 s CSS opacity
## transition when `startSlip()` adds the `on` class and the slip ends removes
## it; `reset()` removes it too, so a fresh run never inherits a lit vignette.
##
## The gradient itself lives in the scene (a radial `GradientTexture2D` whose
## fill radius reaches the texture corners, so the stretched ellipse passes
## through the screen corners at any aspect — the web's farthest-corner
## ellipse); this script only owns the fade. It sits in `main.tscn` before the
## screens, so gameplay < vignette < screens, like the web's DOM order.

const FADE_SECONDS := 0.3 ## web: `#slipfx { transition: opacity 0.3s; }`.

var _tween: Tween


func _ready() -> void:
	Run.slip_started.connect(_fade_to.bind(1.0))
	Run.slip_ended.connect(_fade_to.bind(0.0))
	# web `reset()` drops the `on` class — a retry fades the frozen vignette
	# (lit if the run ended mid-slip) back out.
	Run.run_started.connect(_fade_to.bind(0.0))


## Kills any in-flight fade and tweens the vignette's alpha to `target` over
## the web's 0.3 s (a slip re-activated mid-fade never stacks tweens).
func _fade_to(target: float) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", target, FADE_SECONDS)