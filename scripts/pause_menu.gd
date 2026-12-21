class_name PauseMenu
extends CanvasLayer
## Pause menu (ESC in the booth): Continue, Settings and Quit to menu.
## It pauses the game tree; this node keeps working because it is PROCESS_MODE_ALWAYS.
## Inside the computer, ESC only closes the computer (Computer consumes the event first).

const SCREEN := preload("res://scripts/screen.gd")
const MAIN_MENU_SCENE := "res://menu.tscn"

var _list_panel: Control
var _settings_panel: SettingsPanel
var _list_buttons: Array = []
var _navigator := ButtonNavigator.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	visible = false

	var root := Control.new()
	root.size = SCREEN.SIZE
	add_child(root)
	var dimmer := ColorRect.new()
	dimmer.color = Color(0, 0, 0, 0.94)
	dimmer.size = SCREEN.SIZE
	root.add_child(dimmer)

	_list_panel = Control.new()
	root.add_child(_list_panel)
	var title := PixelUI.title(_list_panel, "PAUSA", 16, 70)
	title.add_theme_color_override("font_shadow_color", Color("5a0f14"))
	title.add_theme_constant_override("shadow_offset_x", 1)
	title.add_theme_constant_override("shadow_offset_y", 1)
	var continue_button := PixelUI.button(_list_panel, "Continuar", 112)
	var settings_button := PixelUI.button(_list_panel, "Configurações", 140)
	var quit_button := PixelUI.button(_list_panel, "Sair para o menu", 168)
	continue_button.pressed.connect(resume)
	settings_button.pressed.connect(_show_settings)
	quit_button.pressed.connect(_quit_to_main_menu)
	_list_buttons = [continue_button, settings_button, quit_button]

	_settings_panel = SettingsPanel.new()
	root.add_child(_settings_panel)
	_settings_panel.back_requested.connect(_show_list)
	_navigator.connect_mouse(_list_buttons + _settings_panel.buttons)

func open() -> void:
	visible = true
	get_tree().paused = true
	_show_list()

func resume() -> void:
	visible = false
	get_tree().paused = false

func _show_list() -> void:
	_list_panel.visible = true
	_settings_panel.visible = false
	_navigator.set_buttons(_list_buttons)

func _show_settings() -> void:
	_list_panel.visible = false
	_settings_panel.visible = true
	_navigator.set_buttons(_settings_panel.buttons)

func _quit_to_main_menu() -> void:
	visible = false
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		if event.is_action_pressed("ui_cancel"):
			open()
			get_viewport().set_input_as_handled()
		return
	if _navigator.handle_input(event):
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		if _settings_panel.visible:
			_show_list()
		else:
			resume()
		get_viewport().set_input_as_handled()
