class_name AppWindow
extends Panel
## Desktop window: it can only be moved (drag the title bar) and closed.

signal closed(window: AppWindow)

const TITLE_BAR_HEIGHT := 12

## Where an app puts its content.
var content: Control
var _is_dragging := false
var _grab_offset := Vector2.ZERO

func build(title: String, window_size: Vector2) -> void:
	size = window_size
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("1c2630")
	panel_style.border_color = Color("4a8aa8")
	panel_style.set_border_width_all(1)
	add_theme_stylebox_override("panel", panel_style)

	var title_bar := ColorRect.new()
	title_bar.color = Color("2d6a8a")
	title_bar.size = Vector2(window_size.x, TITLE_BAR_HEIGHT)
	title_bar.gui_input.connect(_on_title_bar_input)
	add_child(title_bar)

	var title_label := Label.new()
	title_label.text = title
	title_label.position = Vector2(3, 0)
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_bar.add_child(title_label)

	var close_button := ColorRect.new()
	close_button.color = Color("a03030")
	close_button.size = Vector2(10, 10)
	close_button.position = Vector2(window_size.x - 12, 1)
	close_button.gui_input.connect(_on_close_button_input)
	title_bar.add_child(close_button)
	var close_label := Label.new()
	close_label.text = "x"
	close_label.position = Vector2(2, -1)
	close_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	close_button.add_child(close_label)

	content = Control.new()
	content.position = Vector2(1, TITLE_BAR_HEIGHT)
	content.size = Vector2(window_size.x - 2, window_size.y - TITLE_BAR_HEIGHT - 1)
	content.clip_contents = true
	add_child(content)

func close() -> void:
	closed.emit(self)
	queue_free()

func _on_close_button_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		close()

func _on_title_bar_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_is_dragging = event.pressed
		if event.pressed:
			_grab_offset = get_local_mouse_position()
	elif event is InputEventMouseMotion and _is_dragging:
		var desktop_area := get_parent() as Control
		var target := desktop_area.get_local_mouse_position() - _grab_offset
		target.x = clampf(target.x, -size.x + 30.0, desktop_area.size.x - 30.0)
		target.y = clampf(target.y, 0.0, desktop_area.size.y - TITLE_BAR_HEIGHT)
		position = target
