class_name AppDocuments
extends Control
## Documents app: text files and the employees' registration photos.
## A text file with a "password" (see DOCUMENTS in game_data.gd) asks for it before showing its
## content. Once opened it stays open for the rest of the game (GameState remembers it).

const GAME_DATA := preload("res://scripts/data/game_data.gd")
const FILE_LIST_WIDTH := 124
const PASSWORD_LENGTH := 5

var _file_list: ItemList
var _text_label: Label
var _photo: Portrait
var _caption_label: Label
var _lock_panel: Control
var _password_field: LineEdit
var _lock_message: Label
var _files: Array = []
var _selected_index := -1

func build(window_size: Vector2) -> void:
	size = window_size
	for document in GAME_DATA.DOCUMENTS:
		_files.append({
			"name": document["name"], "type": "text", "content": document["content"],
			"password": str(document.get("password", "")),
		})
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

	_build_lock_panel(viewer_x)
	_text_label.text = "Selecione um arquivo."

## Password screen shown in the viewer area: a message, a 5-digit field and an "Abrir" button
## (Enter also works).
func _build_lock_panel(viewer_x: float) -> void:
	_lock_panel = Control.new()
	_lock_panel.offset_left = viewer_x
	_lock_panel.offset_top = 2
	_lock_panel.set_anchor_and_offset(SIDE_RIGHT, 1.0, -4.0)
	_lock_panel.set_anchor_and_offset(SIDE_BOTTOM, 1.0, -2.0)
	_lock_panel.visible = false
	add_child(_lock_panel)

	var title := Label.new()
	title.text = "Arquivo protegido.\nDigite a senha de %d dígitos:" % PASSWORD_LENGTH
	title.add_theme_constant_override("line_spacing", 0)
	_lock_panel.add_child(title)

	_password_field = LineEdit.new()
	_password_field.position = Vector2(0, 26)
	_password_field.size = Vector2(56, 18)
	_password_field.max_length = PASSWORD_LENGTH
	_password_field.placeholder_text = "_____"
	_password_field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	_password_field.text_changed.connect(_on_password_changed)
	_password_field.text_submitted.connect(func(_text: String) -> void: _try_password())
	_lock_panel.add_child(_password_field)

	var open_button := Button.new()
	open_button.text = "Abrir"
	open_button.position = Vector2(60, 26)
	open_button.size = Vector2(40, 18)
	open_button.focus_mode = Control.FOCUS_NONE
	open_button.pressed.connect(_try_password)
	_lock_panel.add_child(open_button)

	_lock_message = Label.new()
	_lock_message.position = Vector2(0, 48)
	_lock_message.add_theme_color_override("font_color", Color("e05050"))
	_lock_panel.add_child(_lock_message)

func _on_file_selected(index: int) -> void:
	_selected_index = index
	var file: Dictionary = _files[index]
	var is_photo: bool = file["type"] == "photo"
	var is_locked: bool = not is_photo and _is_locked(file)
	_photo.visible = is_photo
	_caption_label.visible = is_photo
	_text_label.visible = not is_photo and not is_locked
	_lock_panel.visible = is_locked
	if is_photo:
		_photo.set_photo(file["photo"])
		_caption_label.text = file["caption"]
	elif is_locked:
		_password_field.clear()
		_lock_message.text = ""
		_password_field.grab_focus()
	else:
		_text_label.text = file["content"]

func _is_locked(file: Dictionary) -> bool:
	return not (file["password"] as String).is_empty() and not GameState.is_document_unlocked(file["name"])

## Only digits can be typed.
func _on_password_changed(new_text: String) -> void:
	var digits := ""
	for character in new_text:
		if character >= "0" and character <= "9":
			digits += character
	if digits != new_text:
		_password_field.text = digits
		_password_field.caret_column = digits.length()
	# The message goes away once the player types again (clearing the field after an error must
	# not erase "Senha incorreta.").
	if not digits.is_empty():
		_lock_message.text = ""

func _try_password() -> void:
	if _selected_index < 0:
		return
	var file: Dictionary = _files[_selected_index]
	if _password_field.text.length() < PASSWORD_LENGTH:
		_lock_message.text = "A senha tem %d dígitos." % PASSWORD_LENGTH
		return
	if _password_field.text != file["password"]:
		_lock_message.text = "Senha incorreta."
		_password_field.clear()
		_password_field.grab_focus()
		return
	GameState.unlock_document(file["name"])
	_on_file_selected(_selected_index)
