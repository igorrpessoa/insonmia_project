class_name SettingsPanel
extends Control
## Settings panel (fullscreen, window size and scaling). Used by the main menu and the pause menu.
## "buttons" lets the host screen handle keyboard navigation.

signal back_requested

const SCREEN := preload("res://scripts/screen.gd")

var buttons: Array = []
var _fullscreen_button: PixelButton
var _window_size_button: PixelButton
var _scaling_button: PixelButton
var _description_label: Label
var _status_label: Label

func _ready() -> void:
	size = SCREEN.SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	PixelUI.label(self, "CONFIGURAÇÕES", 84)
	_fullscreen_button = PixelUI.button(self, "", 102)
	_window_size_button = PixelUI.button(self, "", 128)
	_scaling_button = PixelUI.button(self, "", 154)
	var back_button := PixelUI.button(self, "Voltar", 222)
	_fullscreen_button.pressed.connect(GameSettings.toggle_fullscreen)
	_window_size_button.pressed.connect(GameSettings.cycle_window_scale)
	_scaling_button.pressed.connect(GameSettings.toggle_scaling_mode)
	back_button.pressed.connect(func() -> void: back_requested.emit())
	buttons = [_fullscreen_button, _window_size_button, _scaling_button, back_button]
	_description_label = PixelUI.centered_text(self, 182, 12)
	_status_label = PixelUI.centered_text(self, 196, 12)
	_status_label.modulate = Color(1, 1, 1, 0.55)
	PixelUI.label(self, "F11 alterna a tela cheia", 252).modulate = Color(1, 1, 1, 0.45)
	_refresh()

func _process(_delta: float) -> void:
	if visible:
		_refresh()

func _refresh() -> void:
	var scale := GameSettings.valid_window_scale()
	_fullscreen_button.caption = "Tela cheia: " + ("Sim" if GameSettings.fullscreen else "Não")
	_window_size_button.caption = "Janela: %d× (%d×%d)" % [scale, SCREEN.WIDTH * scale, SCREEN.HEIGHT * scale]
	_scaling_button.caption = "Escala: " + ("Pixel perfeito" if GameSettings.integer_scaling else "Preencher a tela")
	if GameSettings.integer_scaling:
		_description_label.text = "Pixel perfeito: pixels exatos, pode sobrar borda."
	else:
		_description_label.text = "Preencher: ocupa a tela, pixels de tamanhos diferentes."
	_status_label.text = status_text()

## Summarizes what the player is seeing: window size, scale and the resulting borders.
func status_text() -> String:
	var window_size := get_window().size
	var scale := minf(float(window_size.x) / SCREEN.WIDTH, float(window_size.y) / SCREEN.HEIGHT)
	if GameSettings.integer_scaling:
		scale = maxf(floorf(scale), 1.0)
	var side_border := maxi(0, roundi((window_size.x - SCREEN.WIDTH * scale) / 2.0))
	var top_border := maxi(0, roundi((window_size.y - SCREEN.HEIGHT * scale) / 2.0))
	var scale_text := ("%d" % int(scale)) if GameSettings.integer_scaling else ("%.2f" % scale)
	return "Área %d×%d · escala %s× · borda: lados %d px, topo %d px" % [window_size.x, window_size.y, scale_text, side_border, top_border]
