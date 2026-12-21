class_name AppWindow
extends Panel
## Desktop window that behaves like a normal program:
## - drag the title bar to move it;
## - drag any edge or corner to resize it;
## - the square button (or a double-click on the title bar) maximizes it to the whole desktop,
##   and restores it again. Dragging the title bar of a maximized window restores it too.
## The content uses anchors, so apps follow the window size by themselves (see app_template.gd).

signal closed(window: AppWindow)

const TITLE_BAR_HEIGHT := 12
## Smallest size when an app does not set "min_size" in the registry.
const DEFAULT_MIN_SIZE := Vector2(140, 60)
## Thickness of the invisible resize handles. They stick out of the window by half of it.
const RESIZE_GRIP := 4.0
## Each handle: which edges it moves (x: -1 left, 1 right; y: -1 top, 1 bottom) and its mouse cursor.
## Corners come last so they sit on top of the edges.
const RESIZE_HANDLES := [
	[Vector2i(-1, 0), Control.CURSOR_HSIZE], [Vector2i(1, 0), Control.CURSOR_HSIZE],
	[Vector2i(0, -1), Control.CURSOR_VSIZE], [Vector2i(0, 1), Control.CURSOR_VSIZE],
	[Vector2i(-1, -1), Control.CURSOR_FDIAGSIZE], [Vector2i(1, 1), Control.CURSOR_FDIAGSIZE],
	[Vector2i(1, -1), Control.CURSOR_BDIAGSIZE], [Vector2i(-1, 1), Control.CURSOR_BDIAGSIZE],
]

## Where an app puts its content.
var content: Control
var min_window_size := DEFAULT_MIN_SIZE
var is_maximized := false
var _restore_rect := Rect2()
var _is_dragging := false
var _grab_offset := Vector2.ZERO
var _resize_edges := Vector2i.ZERO  # edges being dragged; ZERO = not resizing
var _resize_start_rect := Rect2()
var _resize_start_mouse := Vector2.ZERO
var _resize_handles: Array[Control] = []
var _maximize_icon: Panel

func build(title: String, window_size: Vector2, minimum_size := DEFAULT_MIN_SIZE) -> void:
	size = window_size
	# The minimum can never be bigger than the size the window opens with.
	min_window_size = minimum_size.min(window_size)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("1c2630")
	panel_style.border_color = Color("4a8aa8")
	panel_style.set_border_width_all(1)
	add_theme_stylebox_override("panel", panel_style)

	var title_bar := ColorRect.new()
	title_bar.color = Color("2d6a8a")
	title_bar.set_anchor_and_offset(SIDE_RIGHT, 1.0, 0.0)
	title_bar.offset_bottom = TITLE_BAR_HEIGHT
	title_bar.gui_input.connect(_on_title_bar_input)
	add_child(title_bar)

	var title_label := Label.new()
	title_label.text = title
	title_label.position = Vector2(3, 0)
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_bar.add_child(title_label)

	var close_button := _create_title_button(title_bar, Color("a03030"), 12.0, close)
	var close_label := Label.new()
	close_label.text = "x"
	close_label.position = Vector2(2, -1)
	close_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	close_button.add_child(close_label)

	var maximize_button := _create_title_button(title_bar, Color("3d7a9a"), 24.0, toggle_maximized)
	_maximize_icon = Panel.new()
	var icon_style := StyleBoxFlat.new()
	icon_style.draw_center = false
	icon_style.border_color = Color.WHITE
	icon_style.set_border_width_all(1)
	_maximize_icon.add_theme_stylebox_override("panel", icon_style)
	_maximize_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	maximize_button.add_child(_maximize_icon)
	_update_maximize_icon()

	content = Control.new()
	content.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.offset_left = 1
	content.offset_top = TITLE_BAR_HEIGHT
	content.offset_right = -1
	content.offset_bottom = -1
	content.clip_contents = true
	add_child(content)

	for handle_info in RESIZE_HANDLES:
		_create_resize_handle(handle_info[0], handle_info[1])

## Size of the area apps can use, for a window of the current size.
func content_size() -> Vector2:
	return size - Vector2(2, TITLE_BAR_HEIGHT + 1)

func close() -> void:
	closed.emit(self)
	queue_free()

func toggle_maximized() -> void:
	set_maximized(not is_maximized)

func set_maximized(maximized: bool) -> void:
	if maximized == is_maximized:
		return
	is_maximized = maximized
	if maximized:
		_restore_rect = Rect2(position, size)
		position = Vector2.ZERO
		size = _desktop_area().size
	else:
		position = _restore_rect.position
		size = _restore_rect.size
	for handle in _resize_handles:
		handle.visible = not maximized
	_update_maximize_icon()

## Square = maximize; smaller square = restore.
func _update_maximize_icon() -> void:
	if is_maximized:
		_maximize_icon.position = Vector2(3, 3)
		_maximize_icon.size = Vector2(4, 4)
	else:
		_maximize_icon.position = Vector2(2, 2)
		_maximize_icon.size = Vector2(6, 6)

func _desktop_area() -> Control:
	return get_parent() as Control

func _desktop_mouse() -> Vector2:
	return _desktop_area().get_local_mouse_position()

## 10x10 button glued to the right side of the title bar, "right_margin" pixels from the edge.
func _create_title_button(title_bar: Control, color: Color, right_margin: float, on_click: Callable) -> ColorRect:
	var button := ColorRect.new()
	button.color = color
	# push_opposite = true: otherwise Godot refuses a left anchor (1.0) past the right one (0.0).
	button.set_anchor_and_offset(SIDE_LEFT, 1.0, -right_margin, true)
	button.set_anchor_and_offset(SIDE_RIGHT, 1.0, -right_margin + 10.0)
	button.offset_top = 1
	button.offset_bottom = 11
	button.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			on_click.call())
	title_bar.add_child(button)
	return button

func _create_resize_handle(edges: Vector2i, cursor: Control.CursorShape) -> void:
	var handle := Control.new()
	handle.mouse_default_cursor_shape = cursor
	_place_handle_on_axis(handle, edges.x, SIDE_LEFT, SIDE_RIGHT)
	_place_handle_on_axis(handle, edges.y, SIDE_TOP, SIDE_BOTTOM)
	handle.gui_input.connect(_on_resize_handle_input.bind(edges))
	add_child(handle)
	_resize_handles.append(handle)

## On one axis, a handle either straddles one side (edge = -1 or 1) or spans the whole side between
## the corners (edge = 0).
func _place_handle_on_axis(handle: Control, edge: int, start_side: Side, end_side: Side) -> void:
	var half := RESIZE_GRIP / 2.0
	if edge == 0:
		handle.set_anchor_and_offset(start_side, 0.0, half)
		handle.set_anchor_and_offset(end_side, 1.0, -half)
	else:
		var anchor := 0.0 if edge == -1 else 1.0
		# push_opposite = true: otherwise Godot refuses a start anchor (1.0) past the end one (0.0).
		handle.set_anchor_and_offset(start_side, anchor, -half, true)
		handle.set_anchor_and_offset(end_side, anchor, half)

func _on_resize_handle_input(event: InputEvent, edges: Vector2i) -> void:
	if is_maximized:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_resize_edges = edges
			_resize_start_rect = Rect2(position, size)
			_resize_start_mouse = _desktop_mouse()
			get_parent().move_child(self, -1)
		else:
			_resize_edges = Vector2i.ZERO
	elif event is InputEventMouseMotion and _resize_edges != Vector2i.ZERO:
		_resize_by((_desktop_mouse() - _resize_start_mouse).round())

## Moves the dragged edges by "delta", keeping the minimum size and the desktop bounds
## (a window that was already partly off the desktop is not pulled back in).
func _resize_by(delta: Vector2) -> void:
	var start := _resize_start_rect
	var bounds := _desktop_area().size
	var left := start.position.x
	var top := start.position.y
	var right := start.end.x
	var bottom := start.end.y
	if _resize_edges.x == -1:
		left = clampf(left + delta.x, minf(0.0, left), right - min_window_size.x)
	elif _resize_edges.x == 1:
		right = clampf(right + delta.x, left + min_window_size.x, maxf(bounds.x, right))
	if _resize_edges.y == -1:
		top = clampf(top + delta.y, minf(0.0, top), bottom - min_window_size.y)
	elif _resize_edges.y == 1:
		bottom = clampf(bottom + delta.y, top + min_window_size.y, maxf(bounds.y, bottom))
	position = Vector2(left, top)
	size = Vector2(right - left, bottom - top)

func _on_title_bar_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and event.double_click:
			_is_dragging = false
			toggle_maximized()
			return
		_is_dragging = event.pressed
		if event.pressed:
			_grab_offset = get_local_mouse_position()
	elif event is InputEventMouseMotion and _is_dragging:
		if is_maximized:
			# Like a normal program: dragging a maximized window restores it under the mouse.
			var grab_ratio := _grab_offset.x / size.x
			set_maximized(false)
			_grab_offset.x = roundf(size.x * grab_ratio)
		var desktop_area := _desktop_area()
		var target := (desktop_area.get_local_mouse_position() - _grab_offset).round()
		target.x = clampf(target.x, -size.x + 30.0, desktop_area.size.x - 30.0)
		target.y = clampf(target.y, 0.0, desktop_area.size.y - TITLE_BAR_HEIGHT)
		position = target
