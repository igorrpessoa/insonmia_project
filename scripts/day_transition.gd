class_name DayTransition
extends CanvasLayer
## Black screen used between days: fades the booth to black / back from black and shows a big
## "Dia X" title in the middle of the screen. It sits above the booth and the computer, below the
## pause menu. Every function is awaitable:
##     await transition.fade_to_black()
##     await transition.show_day_title(2)
##     await transition.fade_from_black()

const SCREEN := preload("res://scripts/screen.gd")

## Seconds of the fade to black and back.
const FADE_SECONDS := 1.0
## Title: fades in, stays, fades out (seconds).
const TITLE_FADE_SECONDS := 0.6
const TITLE_HOLD_SECONDS := 1.6
## Silkscreen must be used at a multiple of 8.
const TITLE_FONT_SIZE := 48

var _black: ColorRect
var _title: Label

func _ready() -> void:
	layer = 10
	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.size = SCREEN.SIZE
	# Blocks the mouse while it is (partly) visible, so nothing behind it can be clicked.
	_black.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_black)

	_title = Label.new()
	_title.size = SCREEN.SIZE
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", TITLE_FONT_SIZE)
	_title.modulate.a = 0.0
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_title)

## Instantly black (used before the very first day).
func set_black() -> void:
	_black.modulate.a = 1.0
	_black.visible = true

func fade_to_black() -> void:
	_black.visible = true
	await _tween(_black, 1.0, FADE_SECONDS)

func fade_from_black() -> void:
	await _tween(_black, 0.0, FADE_SECONDS)
	_black.visible = false

## Shows "Dia X" on the black screen: fade in, hold, fade out.
func show_day_title(day: int) -> void:
	_title.text = "Dia %d" % day
	await _tween(_title, 1.0, TITLE_FADE_SECONDS)
	await get_tree().create_timer(TITLE_HOLD_SECONDS, false).timeout
	await _tween(_title, 0.0, TITLE_FADE_SECONDS)

func _tween(item: CanvasItem, alpha: float, seconds: float) -> void:
	var tween := create_tween()
	tween.tween_property(item, "modulate:a", alpha, seconds)
	await tween.finished
