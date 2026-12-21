class_name AppIdCard
extends Control
## ID card presented by the current visitor: photo, name, ID, job title and birth date.

var _photo: Portrait
var _fields_label: Label

func build(window_size: Vector2) -> void:
	size = window_size
	_photo = Portrait.new()
	_photo.position = Vector2(6, 4)
	_photo.size = Vector2(52, 64)
	add_child(_photo)

	_fields_label = Label.new()
	_fields_label.position = Vector2(64, 4)
	_fields_label.size = Vector2(window_size.x - 68, window_size.y - 6)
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
	_fields_label.text = "Nome: %s\nID: %s\nCargo: %s\nNasc.: %s" % [identity["name"], identity["id"], identity["job_title"], identity["birth_date"]]
