class_name AppEmail
extends Control
## E-mail app: an inbox that receives new messages every day.

const GAME_DATA := preload("res://scripts/data/game_data.gd")
const GENERATOR := preload("res://scripts/generator.gd")
const MESSAGE_LIST_WIDTH := 108

var _message_list: ItemList
var _body_label: Label
var _email_indices: Array = []

func build(window_size: Vector2) -> void:
	size = window_size
	_message_list = ItemList.new()
	# Fixed width on the left, full height.
	_message_list.offset_right = MESSAGE_LIST_WIDTH
	_message_list.set_anchor_and_offset(SIDE_BOTTOM, 1.0, 0.0)
	_message_list.item_selected.connect(_on_message_selected)
	add_child(_message_list)

	var body_x := MESSAGE_LIST_WIDTH + 6
	_body_label = Label.new()
	# Fills the rest of the window.
	_body_label.offset_left = body_x
	_body_label.offset_top = 2
	_body_label.set_anchor_and_offset(SIDE_RIGHT, 1.0, -4.0)
	_body_label.set_anchor_and_offset(SIDE_BOTTOM, 1.0, -2.0)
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
	_body_label.text = "De: %s\nData: %s\n\n%s" % [email["from"], GENERATOR.date_for_day(email["day"]), email["body"]]
