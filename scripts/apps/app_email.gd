class_name AppEmail
extends Control
## E-mail app: an inbox that receives new messages every day.

const GAME_DATA := preload("res://scripts/data/game_data.gd")
const MESSAGE_LIST_WIDTH := 108

var _message_list: ItemList
var _body_label: Label
var _email_indices: Array = []

func build(window_size: Vector2) -> void:
	size = window_size
	_message_list = ItemList.new()
	_message_list.size = Vector2(MESSAGE_LIST_WIDTH, window_size.y)
	_message_list.item_selected.connect(_on_message_selected)
	add_child(_message_list)

	var body_x := MESSAGE_LIST_WIDTH + 6
	_body_label = Label.new()
	_body_label.position = Vector2(body_x, 2)
	_body_label.size = Vector2(window_size.x - body_x - 4, window_size.y - 4)
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_label.add_theme_constant_override("line_spacing", 0)
	add_child(_body_label)
	refresh()

func refresh() -> void:
	_message_list.clear()
	_email_indices = GameState.visible_email_indices()
	for email_index in _email_indices:
		_message_list.add_item(_list_caption(email_index))
	if _email_indices.is_empty():
		_body_label.text = "Caixa de entrada vazia."
	elif _body_label.text.is_empty():
		_body_label.text = "Selecione um e-mail."

## Unread messages are marked with a "*".
func _list_caption(email_index: int) -> String:
	var marker := "  " if GameState.is_email_read(email_index) else "* "
	return marker + (GAME_DATA.EMAILS[email_index]["subject"] as String)

func _on_message_selected(list_position: int) -> void:
	var email_index: int = _email_indices[list_position]
	var email: Dictionary = GAME_DATA.EMAILS[email_index]
	GameState.mark_email_read(email_index)
	_message_list.set_item_text(list_position, _list_caption(email_index))
	_body_label.text = "De: %s\nDia %d\n\n%s" % [email["from"], email["day"], email["body"]]
