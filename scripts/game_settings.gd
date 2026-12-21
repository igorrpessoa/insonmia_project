extends Node
## Autoload "GameSettings": video settings, saved to user://config.cfg and applied at startup.
## - fullscreen: also toggled with F11
## - integer_scaling: true  = "pixel perfect" (every game pixel becomes an exact square, borders may remain)
##                    false = "fill the screen" (uses as much screen as possible; some pixels get bigger than others)
## - window_scale: window size as an exact multiple of the game resolution (2x, 3x, 4x...), which
##                 removes the borders in windowed mode. Only multiples that fit the monitor are offered.

const SCREEN := preload("res://scripts/screen.gd")
const CONFIG_PATH := "user://config.cfg"
## Space taken by the window title bar and OS borders.
const WINDOW_DECORATION_HEIGHT := 40

var fullscreen := false
var integer_scaling := true
var window_scale := 3

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # F11 also works while the game is paused
	load_settings()
	apply_settings()

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		return
	fullscreen = config.get_value("video", "fullscreen", false)
	integer_scaling = config.get_value("video", "integer_scaling", true)
	window_scale = config.get_value("video", "window_scale", 3)

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("video", "fullscreen", fullscreen)
	config.set_value("video", "integer_scaling", integer_scaling)
	config.set_value("video", "window_scale", window_scale)
	config.save(CONFIG_PATH)

## Multiples of the game resolution that fit the current monitor in windowed mode.
func available_window_scales() -> Array:
	var usable_area := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	if usable_area.size.x <= 0 or usable_area.size.y <= 0:
		return [2, 3, 4]
	var scales: Array = []
	var scale := 2
	while scale * SCREEN.WIDTH <= usable_area.size.x and scale * SCREEN.HEIGHT <= usable_area.size.y - WINDOW_DECORATION_HEIGHT:
		scales.append(scale)
		scale += 1
	return scales if not scales.is_empty() else [1]

## The chosen window scale, or the biggest available one below it if the monitor cannot fit it.
func valid_window_scale() -> int:
	var scales := available_window_scales()
	var best: int = scales[0]
	for scale in scales:
		if scale <= window_scale:
			best = scale
	return best

## resize_window: set the window size again. Do not do it when only the scaling mode changes,
## so a manual resize by the player is not undone.
func apply_settings(resize_window := true) -> void:
	get_window().content_scale_stretch = \
		Window.CONTENT_SCALE_STRETCH_INTEGER if integer_scaling else Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	if resize_window:
		var scale := valid_window_scale()
		var window_size := Vector2i(SCREEN.WIDTH * scale, SCREEN.HEIGHT * scale)
		var usable_area := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		DisplayServer.window_set_size(window_size)
		if usable_area.size.x > 0:
			DisplayServer.window_set_position(usable_area.position + (usable_area.size - window_size) / 2)

func toggle_fullscreen() -> void:
	fullscreen = not fullscreen
	apply_settings()
	save_settings()

func toggle_scaling_mode() -> void:
	integer_scaling = not integer_scaling
	apply_settings(false)
	save_settings()

## Moves to the next available window size (wraps back to the smallest after the biggest).
func cycle_window_scale() -> void:
	var scales := available_window_scales()
	var index := scales.find(valid_window_scale())
	window_scale = scales[(index + 1) % scales.size()]
	apply_settings()
	save_settings()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		toggle_fullscreen()
		get_viewport().set_input_as_handled()
