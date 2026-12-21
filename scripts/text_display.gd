class_name TextDisplay
extends CanvasLayer
## Shows all dialogue and narration of the game in a typewriter text box.
##
## A text can hold several sentences separated by line breaks. Each sentence is shown on its own,
## and the box starts over for every sentence:
##   - a sentence is typed out normally;
##   - advance() while it is typing   -> the whole sentence appears at once;
##   - advance() once it is complete  -> the next sentence starts typing.
## When the last sentence is complete, text_finished is emitted.

signal text_finished

const SCREEN := preload("res://scripts/screen.gd")

@export var box_position := Vector2(8, SCREEN.HEIGHT - 40)
@export var box_size := Vector2(SCREEN.WIDTH - 16, 36)
@export var seconds_per_character := 0.03

var _label: Label
var _continue_indicator: ContinueIndicator
var _sentences: PackedStringArray = []
var _sentence_index := -1
var _tween: Tween
var _hint_after_last_sentence := false

func _ready() -> void:
	_label = Label.new()
	_label.position = box_position
	_label.size = box_size
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_constant_override("line_spacing", 0)
	add_child(_label)

	_continue_indicator = ContinueIndicator.new()
	_continue_indicator.position = box_position + box_size - Vector2(8, 5)
	_continue_indicator.visible = false
	add_child(_continue_indicator)

func _process(_delta: float) -> void:
	_continue_indicator.visible = not is_typing() and not _sentences.is_empty() \
		and (has_pending_sentences() or _hint_after_last_sentence)

## Starts showing a text. Every line break starts a new sentence.
## hint_after_last_sentence: keep the blinking "continue" arrow after the last sentence too
## (use it when the player needs to press something to move on).
func show_text(text: String, hint_after_last_sentence := false) -> void:
	_stop_typing()
	_hint_after_last_sentence = hint_after_last_sentence
	_sentences = _split_sentences(text)
	_sentence_index = -1
	if _sentences.is_empty():
		_label.text = ""
		text_finished.emit.call_deferred()
		return
	_start_next_sentence()

## To be called when the player presses any button. Returns true if the press was used by the text
## (it completed a sentence or started the next one), false if there was nothing left to show.
func advance() -> bool:
	if is_typing():
		_complete_current_sentence()
		return true
	if has_pending_sentences():
		_start_next_sentence()
		return true
	return false

func is_typing() -> bool:
	return _tween != null and _tween.is_running()

func has_pending_sentences() -> bool:
	return _sentence_index < _sentences.size() - 1

func clear() -> void:
	_stop_typing()
	_sentences = []
	_sentence_index = -1
	_label.text = ""

## Splits on line breaks, trims indentation and drops empty lines.
func _split_sentences(text: String) -> PackedStringArray:
	var sentences := PackedStringArray()
	for line in text.split("\n"):
		var sentence := line.strip_edges()
		if not sentence.is_empty():
			sentences.append(sentence)
	return sentences

func _start_next_sentence() -> void:
	_sentence_index += 1
	var sentence := _sentences[_sentence_index]
	_label.text = sentence
	_label.visible_ratio = 0.0
	_tween = create_tween()
	_tween.tween_property(_label, "visible_ratio", 1.0, sentence.length() * seconds_per_character)
	_tween.finished.connect(_on_sentence_typed)

func _complete_current_sentence() -> void:
	_stop_typing()
	_label.visible_ratio = 1.0
	_on_sentence_typed()

func _on_sentence_typed() -> void:
	if not has_pending_sentences():
		text_finished.emit()

func _stop_typing() -> void:
	if _tween:
		_tween.kill()
		_tween = null

## Small blinking arrow in the corner of the box: "press a button to continue".
class ContinueIndicator extends Control:
	var _elapsed := 0.0

	func _process(delta: float) -> void:
		_elapsed += delta
		queue_redraw()

	func _draw() -> void:
		if int(_elapsed * 2.0) % 2 == 0:
			draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(7, 0), Vector2(3.5, 4)]), Color.WHITE)
