extends Camera3D
## Fixed tilted camera framing the whole arena (ticket 03) — the Godot equivalent
## of the web reference's `fitCamera(ARENA*2+2, ARENA*2+2, {tilt: 1.05, margin:
## 0.95})` (handoff §1, Mundo): tilt 1.05 rad from horizontal, vertical fov 50°,
## binary-searched distance so all four corners of the 20×20 arena area project
## inside |ndc| ≤ 0.95. Refits on viewport resize only — it never follows the
## player, so the framing stays fixed during play.
##
## Ticket 04 adds the hit shake (web: `shake = 0.5`): a decaying random jitter
## on the camera's x/y, applied on top of the fitted position.

const AREA := 20.0 ## Framed area side: ARENA * 2 + 2 (web: `resized()`).
const TILT := 1.05 ## Radians from horizontal (web: `tilt: 1.05`).
const MARGIN := 0.95 ## Corners must project inside |ndc| ≤ MARGIN (web: `margin`).
const FOV := 50.0 ## Vertical field of view in degrees, matching the web reference.
const FIT_ITERATIONS := 40 ## Binary-search steps (web: `fitCamera` loop).

var _base_position := Vector3.ZERO
var _shake := 0.0


func _ready() -> void:
	add_to_group(&"camera")
	fov = FOV
	current = true
	_fit()
	get_viewport().size_changed.connect(_fit)


## Sets the shake strength (web assigns, it does not accumulate: `shake = 0.5`).
## The web jitters with unseeded `Math.random()` — the shake is cosmetic, so
## this stays unseeded too and never touches the run's RNG stream.
func shake(strength: float) -> void:
	_shake = strength


func _process(delta: float) -> void:
	if _shake <= 0.0:
		return
	_shake = maxf(0.0, _shake - delta)
	position = _base_position + Vector3((randf() - 0.5) * _shake, (randf() - 0.5) * _shake, 0.0)


## Binary-searches the camera distance so every arena corner is on screen with
## the margin, then places the camera at that distance (web: `fitCamera`).
func _fit() -> void:
	var half := AREA * 0.5
	var corners: Array[Vector3] = [
		Vector3(-half, 0.0, -half), Vector3(half, 0.0, -half),
		Vector3(-half, 0.0, half), Vector3(half, 0.0, half),
	]
	var near := 0.5
	var far := 100.0
	for _i in FIT_ITERATIONS:
		var distance := (near + far) * 0.5
		_place(distance)
		if _fits(corners):
			far = distance
		else:
			near = distance
	_place(far)
	_base_position = position


## Puts the camera on the +Z side, `distance` away along the tilt direction,
## looking down at the origin.
func _place(distance: float) -> void:
	position = Vector3(0.0, distance * sin(TILT), distance * cos(TILT))
	rotation.x = -TILT


## True when all corners are in front of the camera and project within MARGIN.
func _fits(corners: Array[Vector3]) -> bool:
	var viewport_size := get_viewport().get_visible_rect().size
	var forward := -global_transform.basis.z
	for corner in corners:
		if (corner - global_position).dot(forward) <= 0.0:
			return false
		var screen: Vector2 = unproject_position(corner)
		var ndc := Vector2(
			screen.x / viewport_size.x * 2.0 - 1.0,
			screen.y / viewport_size.y * 2.0 - 1.0,
		)
		if absf(ndc.x) > MARGIN or absf(ndc.y) > MARGIN:
			return false
	return true