class_name PixelUI
extends RefCounted
## Helpers to build menu screens. Text uses the project theme (Silkscreen, size 8).

const SCREEN := preload("res://scripts/screen.gd")
const GAME_FONTS := preload("res://scripts/game_fonts.gd")

## A horizontally centered, single-line label at the given y.
static func label(parent: Control, text: String, y: float, width: float = SCREEN.WIDTH) -> Label:
	var new_label := Label.new()
	new_label.text = text
	new_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	new_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	new_label.size = Vector2(width, new_label.get_minimum_size().y)
	new_label.position = Vector2(0, y)
	parent.add_child(new_label)
	return new_label

## A big title in the bold font. font_size should be a multiple of 8.
static func title(parent: Control, text: String, font_size: int, y: float) -> Label:
	var new_title := label(parent, text, y)
	new_title.add_theme_font_override("font", GAME_FONTS.BOLD)
	new_title.add_theme_font_size_override("font_size", font_size)
	new_title.size.y = new_title.get_minimum_size().y
	return new_title

## Multi-line text, centered, 380 px wide.
static func centered_text(parent: Control, y: float, height: float) -> Label:
	var text_label := label(parent, "", y, 380)
	text_label.position.x = (SCREEN.WIDTH - 380) / 2.0
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.size = Vector2(380, height)
	return text_label

static func button(parent: Control, caption: String, y: float) -> PixelButton:
	var new_button := PixelButton.new(caption, Vector2(180, 22))
	new_button.position = Vector2((SCREEN.WIDTH - 180) / 2.0, y)
	parent.add_child(new_button)
	return new_button
