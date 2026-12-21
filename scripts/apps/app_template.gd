extends Control
## APP TEMPLATE: copy this file, rename it (e.g. app_cameras.gd) and register it in registry.gd.
## build(window_size) is called once, when the window opens. window_size is the usable area.
## refresh() is optional: it is called every time the player opens the computer.

func build(window_size: Vector2) -> void:
	size = window_size
	var label := Label.new()
	label.text = "Novo app"
	label.position = Vector2(4, 4)
	add_child(label)

func refresh() -> void:
	pass
