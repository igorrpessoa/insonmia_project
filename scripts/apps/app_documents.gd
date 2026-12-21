class_name AppDocuments
extends Control
## Documents app: text files and the employees' registration photos.

const GAME_DATA := preload("res://scripts/data/game_data.gd")
const FILE_LIST_WIDTH := 124

var _file_list: ItemList
var _text_label: Label
var _photo: Portrait
var _caption_label: Label
var _files: Array = []

func build(window_size: Vector2) -> void:
	size = window_size
	for document in GAME_DATA.DOCUMENTS:
		_files.append({"name": document["name"], "type": "text", "content": document["content"]})
	var employees_by_id: Array = GameState.employees.duplicate()
	employees_by_id.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["id"] < b["id"])
	for employee in employees_by_id:
		_files.append({
			"name": "%s.png" % employee["id"], "type": "photo", "photo": employee["photo"],
			"caption": "%s\n%s" % [employee["name"], employee["id"]],
		})

	_file_list = ItemList.new()
	# Fixed width on the left, full height.
	_file_list.offset_right = FILE_LIST_WIDTH
	_file_list.set_anchor_and_offset(SIDE_BOTTOM, 1.0, 0.0)
	for file in _files:
		_file_list.add_item(file["name"])
	_file_list.item_selected.connect(_on_file_selected)
	add_child(_file_list)

	var viewer_x := FILE_LIST_WIDTH + 6
	_text_label = Label.new()
	# Fills the rest of the window.
	_text_label.offset_left = viewer_x
	_text_label.offset_top = 2
	_text_label.set_anchor_and_offset(SIDE_RIGHT, 1.0, -4.0)
	_text_label.set_anchor_and_offset(SIDE_BOTTOM, 1.0, -2.0)
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.add_theme_constant_override("line_spacing", 0)
	add_child(_text_label)

	_photo = Portrait.new()
	_photo.position = Vector2(viewer_x + 4, 6)
	_photo.size = Vector2(56, 70)
	_photo.visible = false
	add_child(_photo)

	_caption_label = Label.new()
	_caption_label.position = Vector2(viewer_x + 4, 80)
	_caption_label.add_theme_constant_override("line_spacing", 0)
	add_child(_caption_label)

	_text_label.text = "Selecione um arquivo."

func _on_file_selected(index: int) -> void:
	var file: Dictionary = _files[index]
	var is_photo: bool = file["type"] == "photo"
	_photo.visible = is_photo
	_caption_label.visible = is_photo
	_text_label.visible = not is_photo
	if is_photo:
		_photo.set_photo(file["photo"])
		_caption_label.text = file["caption"]
	else:
		_text_label.text = file["content"]
