class_name ButtonNavigator
extends RefCounted
## Selects buttons with the keyboard (arrows or W/S + Enter) and with the mouse (hovering).

var buttons: Array = []
var selected_index := 0

func set_buttons(button_list: Array) -> void:
	buttons = button_list
	select(0)

func select(index: int) -> void:
	if buttons.is_empty():
		return
	selected_index = clampi(index, 0, buttons.size() - 1)
	for i in buttons.size():
		buttons[i].selected = (i == selected_index)

## Hooks the mouse to every button: hovering selects it (only if it is in the active list).
func connect_mouse(all_buttons: Array) -> void:
	for button in all_buttons:
		button.hovered.connect(func() -> void:
			var index := buttons.find(button)
			if index >= 0:
				select(index))

## Returns true if the event was used (navigation or confirmation).
func handle_input(event: InputEvent) -> bool:
	if buttons.is_empty():
		return false
	if event.is_action_pressed("ui_down"):
		select((selected_index + 1) % buttons.size())
	elif event.is_action_pressed("ui_up"):
		select((selected_index - 1 + buttons.size()) % buttons.size())
	elif event.is_action_pressed("ui_accept"):
		buttons[selected_index].pressed.emit()
	else:
		return false
	return true
