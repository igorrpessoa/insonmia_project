class_name PixelButton
extends ColorRect
## Simple reusable menu button. Emits "pressed" on click and "hovered" when the mouse enters it.

signal pressed
signal hovered

var caption := "":
	set(value):
		caption = value
		if _label:
			_label.text = value
var selected := false:
	set(value):
		selected = value
		_refresh_look()

var _base_color := Color("1f2a38")
var _label: Label

func _init(initial_caption := "", button_size := Vector2(140, 22), base_color := Color("1f2a38")) -> void:
	size = button_size
	_base_color = base_color
	color = base_color
	caption = initial_caption

func _ready() -> void:
	_label = Label.new()
	_label.text = caption
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.size = size
	add_child(_label)
	mouse_entered.connect(func() -> void: hovered.emit())

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed.emit()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.9 if selected else 0.25), false, 1.0)

func _refresh_look() -> void:
	color = _base_color.lightened(0.3) if selected else _base_color
	queue_redraw()
