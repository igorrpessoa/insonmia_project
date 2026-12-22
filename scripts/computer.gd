class_name Computer
extends CanvasLayer
## The computer desktop. Each icon opens a window that can be moved, resized, maximized, overlapped and closed.
## The apps themselves are listed in scripts/apps/registry.gd.

signal exited

const SCREEN := preload("res://scripts/screen.gd")
const APP_REGISTRY := preload("res://scripts/apps/registry.gd")
const WALLPAPER_PATH := "res://art/wallpaper.png"
const ICON_CELL_WIDTH := 72.0
const TASKBAR_HEIGHT := 16.0
const DESKTOP_HEIGHT := SCREEN.HEIGHT - TASKBAR_HEIGHT
const ID_CARD_APP_ID := "id_card"

var _desktop_area: Control
var _open_windows := {}  # app id -> AppWindow
var _day_label: Label
## Today's date, like a system clock, next to the "Sair" button.
var _date_label: Label
var _last_seen_visitor_number := 0
var _windows_start_x := 76.0

func _ready() -> void:
	layer = 5
	visible = false

	var background := ColorRect.new()
	background.color = Color("0d2230")
	background.size = SCREEN.SIZE
	add_child(background)

	if ResourceLoader.exists(WALLPAPER_PATH):
		var wallpaper := TextureRect.new()
		wallpaper.texture = load(WALLPAPER_PATH)
		wallpaper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		wallpaper.stretch_mode = TextureRect.STRETCH_SCALE
		wallpaper.size = SCREEN.SIZE
		wallpaper.mouse_filter = Control.MOUSE_FILTER_IGNORE
		background.add_child(wallpaper)

	# Icons go in a column; when they do not fit, they continue in the next column.
	var column_x := 2.0
	var next_y := 4.0
	for app in APP_REGISTRY.APPS:
		var icon := _create_icon(background, app, Vector2(column_x, next_y))
		if next_y > 4.0 and next_y + icon.size.y > DESKTOP_HEIGHT:
			column_x += ICON_CELL_WIDTH + 2.0
			next_y = 4.0
			icon.position = Vector2(column_x, next_y)
		next_y += icon.size.y + 6.0
	_windows_start_x = column_x + ICON_CELL_WIDTH + 4.0

	_desktop_area = Control.new()
	_desktop_area.size = Vector2(SCREEN.WIDTH, DESKTOP_HEIGHT)
	_desktop_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.add_child(_desktop_area)

	var taskbar := ColorRect.new()
	taskbar.color = Color("081620")
	taskbar.position = Vector2(0, DESKTOP_HEIGHT)
	taskbar.size = Vector2(SCREEN.WIDTH, TASKBAR_HEIGHT)
	background.add_child(taskbar)
	_day_label = _create_label("Dia 1", Vector2(4, 2))
	taskbar.add_child(_day_label)
	_date_label = _create_label("", Vector2(SCREEN.WIDTH - 136, 2))
	_date_label.size = Vector2(84, 12)
	_date_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	taskbar.add_child(_date_label)
	taskbar.add_child(_create_button("Sair", Vector2(SCREEN.WIDTH - 46, 2), Vector2(42, 12), Color("5a1f1f"), close))

func open() -> void:
	visible = true
	_day_label.text = "Dia %d" % GameState.day
	_date_label.text = GameState.current_date()
	for window in _open_windows.values():
		var app_content = (window as AppWindow).content.get_child(0)
		if app_content.has_method("refresh"):
			app_content.refresh()
	# A new visitor with an ID card: open the ID card window automatically (once per visitor).
	var visitor := GameState.current_visitor
	if visitor.has("identity") and GameState.visitor_number != _last_seen_visitor_number:
		_last_seen_visitor_number = GameState.visitor_number
		open_app(ID_CARD_APP_ID)

func close() -> void:
	visible = false
	exited.emit()

func open_app(app_id: String) -> void:
	if _open_windows.has(app_id):
		_desktop_area.move_child(_open_windows[app_id], -1)
		return
	var app: Dictionary = APP_REGISTRY.find(app_id)
	if app.is_empty():
		push_warning("App is not registered: " + app_id)
		return
	var window := AppWindow.new()
	window.build(app["name"], app["size"], app.get("min_size", AppWindow.DEFAULT_MIN_SIZE))
	var app_content = app["script"].new()
	app_content.build(window.content_size())
	window.content.add_child(app_content)
	# The app fills the window and follows it when the window is resized or maximized.
	app_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cascade_step := _open_windows.size()
	var position_in_desktop := Vector2(_windows_start_x + 8 * cascade_step, 10 + 10 * cascade_step)
	position_in_desktop.x = minf(position_in_desktop.x, _desktop_area.size.x - window.size.x)
	position_in_desktop.y = minf(position_in_desktop.y, _desktop_area.size.y - window.size.y)
	window.position = position_in_desktop
	window.closed.connect(_on_window_closed.bind(app_id))
	_desktop_area.add_child(window)
	_open_windows[app_id] = window

func _on_window_closed(_window: AppWindow, app_id: String) -> void:
	_open_windows.erase(app_id)

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
		return
	# Clicking anywhere on a window brings it to the front.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_position := _desktop_area.get_local_mouse_position()
		for i in range(_desktop_area.get_child_count() - 1, -1, -1):
			var window := _desktop_area.get_child(i) as AppWindow
			if window and Rect2(window.position, window.size).has_point(mouse_position):
				_desktop_area.move_child(window, -1)
				break

## Desktop icon: the app's PNG (see the "icon" field in the registry), or a colored square if the file is missing.
func _create_icon(parent: Control, app: Dictionary, icon_position: Vector2) -> ColorRect:
	var texture: Texture2D = null
	var icon_path: String = APP_REGISTRY.icon_path(app)
	if ResourceLoader.exists(icon_path):
		texture = load(icon_path)
	var icon_size := texture.get_size() if texture else Vector2(20, 14)
	var cell_width := maxf(ICON_CELL_WIDTH, icon_size.x + 4.0)
	var button := _create_button("", icon_position, Vector2(cell_width, icon_size.y + 18.0), Color(1, 1, 1, 0.0), open_app.bind(app["id"]))
	var picture: Control
	if texture:
		var texture_rect := TextureRect.new()
		texture_rect.texture = texture
		picture = texture_rect
	else:
		var placeholder := ColorRect.new()
		placeholder.color = app["color"]
		picture = placeholder
	picture.position = Vector2((cell_width - icon_size.x) * 0.5, 2)
	picture.size = icon_size
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(picture)
	var name_label := _create_label(app["name"], Vector2(0, icon_size.y + 4.0))
	name_label.size = Vector2(cell_width, 11)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Dark shadow keeps the name readable over any wallpaper.
	name_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	name_label.add_theme_constant_override("shadow_offset_x", 1)
	name_label.add_theme_constant_override("shadow_offset_y", 1)
	button.add_child(name_label)
	parent.add_child(button)
	return button

func _create_label(text: String, label_position: Vector2) -> Label:
	var label := Label.new()
	label.text = text
	label.position = label_position
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _create_button(caption: String, button_position: Vector2, button_size: Vector2, color: Color, on_click: Callable) -> ColorRect:
	var button := ColorRect.new()
	button.color = color
	button.position = button_position
	button.size = button_size
	var label := _create_label(caption, Vector2.ZERO)
	label.size = button_size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	button.add_child(label)
	var hover_color := color.lightened(0.25)
	hover_color.a = maxf(color.a, 0.25)
	button.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			on_click.call())
	button.mouse_entered.connect(func() -> void: button.color = hover_color)
	button.mouse_exited.connect(func() -> void: button.color = color)
	return button
