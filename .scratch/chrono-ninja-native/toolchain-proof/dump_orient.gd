extends SceneTree

func _init() -> void:
	for p in ProjectSettings.get_property_list():
		if String(p.name) == "display/window/handheld/orientation":
			print("PROP: ", JSON.stringify(p))
	quit(0)