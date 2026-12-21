extends Control
## APP TEMPLATE: copy this file, rename it (e.g. app_cameras.gd) and register it in registry.gd.
## build(window_size) is called once, when the window opens. window_size is the usable area
## at that moment, but the player can resize or maximize the window later: lay out the children
## with anchors (anchor_* / offset_*, or set_anchor_and_offset) instead of a fixed size, so they
## follow the window. Example: a list glued to the left, full height:
##     list.offset_right = 120
##     list.set_anchor_and_offset(SIDE_BOTTOM, 1.0, 0.0)
## refresh() is optional: it is called every time the player opens the computer.

func build(window_size: Vector2) -> void:
	size = window_size
	var label := Label.new()
	label.text = "Novo app"
	label.position = Vector2(4, 4)
	add_child(label)

func refresh() -> void:
	pass
