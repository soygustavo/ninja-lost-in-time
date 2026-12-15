extends Node3D
## Arena atmosphere script (ticket 03). The floor, arena panel, emissive edges
## and the dust particle system are static scene content; the three orbiting
## vortex point-rings get their instance transforms here and rotate every frame.
##
## Ring config copied 1:1 from the web reference (`build()`): radii ARENA*0.8 /
## *0.55 / *0.3 carrying 110 / 80 / 50 points orbiting at +0.1 / −0.16 / +0.24
## rad/s (handoff §3, Vórtice).

# Ring config copied 1:1 from the web reference (`build()`): radii ARENA*0.8 /
# *0.55 / *0.3 carrying 110 / 80 / 50 points orbiting at +0.1 / −0.16 / +0.24
# rad/s (handoff §3, Vórtice). Keyed entries so radius/points/speed are
# self-describing at every use site.
const RINGS := [
	{"radius": 7.2, "points": 110, "speed": 0.1},
	{"radius": 4.95, "points": 80, "speed": -0.16},
	{"radius": 2.7, "points": 50, "speed": 0.24},
]
const RING_Y := 0.03 ## Rings sit just above the panel (web: vortex group at y = 0.03).

@onready var _rings: Array[MultiMeshInstance3D] = [$Vortex/Ring1, $Vortex/Ring2, $Vortex/Ring3]


func _ready() -> void:
	for i in _rings.size():
		var radius: float = RINGS[i].radius
		var count: int = RINGS[i].points
		var multimesh := _rings[i].multimesh
		var transform := Transform3D()
		for j in count:
			var angle := TAU * float(j) / float(count)
			transform.origin = Vector3(cos(angle) * radius, RING_Y, sin(angle) * radius)
			multimesh.set_instance_transform(j, transform)


func _process(delta: float) -> void:
	for i in _rings.size():
		var speed: float = RINGS[i].speed
		_rings[i].rotation.y += speed * delta