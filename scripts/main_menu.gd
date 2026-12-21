extends Control
## Main menu: New game, Settings and Quit. Mouse or keyboard (arrows/W/S + Enter, ESC goes back).

const SCREEN := preload("res://scripts/screen.gd")
const GAME_SCENE := "res://main.tscn"

var _main_panel: Control
var _settings_panel: SettingsPanel
var _title: Label
var _subtitle: Label
var _main_buttons: Array = []
var _navigator := ButtonNavigator.new()
var _elapsed := 0.0

func _ready() -> void:
	size = SCREEN.SIZE
	var background := ColorRect.new()
	background.color = Color("0b0b12")
	background.size = SCREEN.SIZE
	add_child(background)

	var game_name := str(ProjectSettings.get_setting("application/config/name", "Game")).to_upper()
	_title = PixelUI.title(self, game_name, 24, 52)
	_title.add_theme_color_override("font_shadow_color", Color("5a0f14"))
	_title.add_theme_constant_override("shadow_offset_x", 2)
	_title.add_theme_constant_override("shadow_offset_y", 2)
	_subtitle = PixelUI.label(self, "turno da noite", 92)
	_subtitle.modulate = Color(1, 1, 1, 0.5)

	_main_panel = Control.new()
	add_child(_main_panel)
	var new_game_button := PixelUI.button(_main_panel, "Novo jogo", 140)
	var settings_button := PixelUI.button(_main_panel, "Configurações", 168)
	var quit_button := PixelUI.button(_main_panel, "Sair", 196)
	new_game_button.pressed.connect(_start_new_game)
	settings_button.pressed.connect(_show_settings)
	quit_button.pressed.connect(func() -> void: get_tree().quit())
	_main_buttons = [new_game_button, settings_button, quit_button]

	_settings_panel = SettingsPanel.new()
	add_child(_settings_panel)
	_settings_panel.back_requested.connect(_show_main_panel)
	_navigator.connect_mouse(_main_buttons + _settings_panel.buttons)
	_show_main_panel()

func _show_main_panel() -> void:
	_main_panel.visible = true
	_subtitle.visible = true
	_settings_panel.visible = false
	_navigator.set_buttons(_main_buttons)

func _show_settings() -> void:
	_main_panel.visible = false
	_subtitle.visible = false
	_settings_panel.visible = true
	_navigator.set_buttons(_settings_panel.buttons)

func _start_new_game() -> void:
	GameState.new_game()
	get_tree().change_scene_to_file(GAME_SCENE)

func _unhandled_input(event: InputEvent) -> void:
	if _navigator.handle_input(event):
		return
	if event.is_action_pressed("ui_cancel") and _settings_panel.visible:
		_show_main_panel()

func _process(delta: float) -> void:
	# The title flickers slightly, like the booth light.
	_elapsed += delta
	_title.modulate.a = 0.35 if (fmod(_elapsed, 4.7) > 4.55 or fmod(_elapsed, 7.3) > 7.2) else 1.0
