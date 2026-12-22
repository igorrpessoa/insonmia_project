class_name AppIdCard
extends Control
## ID card presented by the current visitor: photo, name, ID and job title.
## The birth date is NOT on the card: it only exists in the employee database.

var _photo: Portrait
var _fields_label: Label

func build(window_size: Vector2) -> void:
	size = window_size
	_photo = Portrait.new()
	_photo.position = Vector2(6, 4)
	_photo.size = Vector2(52, 64)
	add_child(_photo)

	_fields_label = Label.new()
	# Fills the space to the right of the photo.
	_fields_label.offset_left = 64
	_fields_label.offset_top = 4
	_fields_label.set_anchor_and_offset(SIDE_RIGHT, 1.0, -4.0)
	_fields_label.set_anchor_and_offset(SIDE_BOTTOM, 1.0, -2.0)
	_fields_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fields_label.add_theme_constant_override("line_spacing", 0)
	add_child(_fields_label)
	refresh()

func refresh() -> void:
	var visitor := GameState.current_visitor
	if not visitor.has("identity"):
		_photo.set_photo({})
		_fields_label.text = "Nenhuma identidade\nna bancada."
		return
	var identity: Dictionary = visitor["identity"]
	_photo.set_photo(identity["photo"])
	_fields_label.text = "Nome: %s\nID: %s\nCargo: %s" % [identity["name"], identity["id"], identity["job_title"]]
