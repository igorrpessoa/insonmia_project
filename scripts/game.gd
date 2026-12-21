extends Node2D
## The security booth: window (visitor), ID card on the desk, monitor (opens the computer)
## and the two decision buttons.

const SCREEN := preload("res://scripts/screen.gd")
const GAME_FONTS := preload("res://scripts/game_fonts.gd")
const MAIN_MENU_SCENE := "res://menu.tscn"

## The booth is 432x180 (window on the left, card/monitor and buttons on the right). BOOTH_ORIGIN
## centers it horizontally, 5 px below the top of the screen; the desk is drawn under the window,
## above the text box. Feel free to move the rectangles below (they are relative to BOOTH_ORIGIN).
const BOOTH_ORIGIN := Vector2((SCREEN.WIDTH - 432) / 2, 5)
const WINDOW_RECT := Rect2(0, 0, 250, 180)
const ID_CARD_RECT := Rect2(270, 70, 84, 44)
const MONITOR_RECT := Rect2(270, 122, 90, 56)
const ALLOW_BUTTON_RECT := Rect2(376, 100, 56, 24)
const DENY_BUTTON_RECT := Rect2(376, 136, 56, 24)

const MESSAGE_PAUSE_SECONDS := 2.5
## How long a visitor takes to fade in when they arrive and to fade out when they leave.
const FADE_SECONDS := 0.5
## Pause after a talk-only visitor has faded out, before the next one arrives.
const GAP_BETWEEN_VISITORS_SECONDS := 0.3

enum Hotspot { NONE, WINDOW, ID_CARD, MONITOR, ALLOW_BUTTON, DENY_BUTTON }

var text_display: TextDisplay
var computer: Computer
## True while something is happening that blocks decisions (outcome text, visitor leaving...).
var is_busy := false
## True after the last visitor of the day: the next press starts the next day.
var is_day_over := false
## 0 = invisible, 1 = fully visible. Animated by _fade_visitor() and used when drawing the visitor.
var visitor_alpha := 0.0
var _fade_tween: Tween
var _flicker_time_left := 0.0
var _sprite_cache := {}  # path -> Texture2D (or null when the file does not exist)

func _ready() -> void:
	text_display = TextDisplay.new()
	add_child(text_display)
	computer = Computer.new()
	add_child(computer)
	add_child(PauseMenu.new())
	if get_viewport_rect().size != SCREEN.SIZE:
		push_warning("Project resolution %s differs from screen.gd %s" % [get_viewport_rect().size, SCREEN.SIZE])
	GameState.visitor_arrived.connect(_on_visitor_arrived)
	GameState.decision_recorded.connect(_on_decision_recorded)
	GameState.queue_emptied.connect(_on_queue_emptied)
	is_busy = true
	text_display.show_text("Dia %d. Turno da noite. A guarita está silenciosa." % GameState.day)
	await get_tree().create_timer(MESSAGE_PAUSE_SECONDS, false).timeout
	GameState.start_day()

func _on_visitor_arrived(visitor: Dictionary) -> void:
	# The visitor fades in first; the dialogue only starts once they are fully there.
	# Decisions stay blocked meanwhile.
	is_busy = true
	text_display.clear()
	visitor_alpha = 0.0
	_fade_visitor(1.0)
	queue_redraw()
	await get_tree().create_timer(FADE_SECONDS, false).timeout
	is_busy = false
	text_display.show_text(visitor["dialogue"], not visitor["requires_decision"])

func _on_decision_recorded(allowed: bool, _was_correct: bool) -> void:
	is_busy = true
	var visitor := GameState.current_visitor
	_fade_visitor(0.0)  # the visitor leaves while the outcome text plays
	text_display.show_text(visitor["outcome_if_allowed"] if allowed else visitor["outcome_if_denied"])
	queue_redraw()
	await text_display.text_finished
	await get_tree().create_timer(MESSAGE_PAUSE_SECONDS, false).timeout
	GameState.call_next_visitor()

func _on_queue_emptied() -> void:
	is_day_over = true
	is_busy = true
	var closing_line := "Algo entrou esta noite. Você ouve passos no andar de cima."
	if GameState.day_mistakes == 0:
		closing_line = "Ninguém passou pela porta que não devia. Por hoje."
	var summary := "Fim do dia %d. Hoje: %d acertos e %d erros." % [GameState.day, GameState.day_correct, GameState.day_mistakes]
	if not GameState.has_next_day():
		summary = "Fim do dia %d, o último. Total: %d acertos e %d erros." % [GameState.day, GameState.total_correct, GameState.total_mistakes]
	text_display.show_text(summary + "\n" + closing_line, true)
	queue_redraw()

func _start_next_day() -> void:
	is_day_over = false
	GameState.advance_day()
	text_display.show_text("Dia %d. Chegou e-mail novo." % GameState.day)
	await get_tree().create_timer(MESSAGE_PAUSE_SECONDS, false).timeout
	GameState.start_day()

## A visitor who only talks (no ID card, no decision) fades out and walks away.
func _dismiss_talk_only_visitor() -> void:
	is_busy = true
	text_display.clear()
	_fade_visitor(0.0)
	queue_redraw()
	await get_tree().create_timer(FADE_SECONDS + GAP_BETWEEN_VISITORS_SECONDS, false).timeout
	GameState.call_next_visitor()

## Animates visitor_alpha to target_alpha (1 = fade in, 0 = fade out).
func _fade_visitor(target_alpha: float) -> void:
	if _fade_tween:
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "visitor_alpha", target_alpha, FADE_SECONDS)

## The character's art (the "sprite" field in game_data.gd), or null if it has none / the file is missing.
func _sprite_for(visitor: Dictionary) -> Texture2D:
	var path: String = visitor.get("sprite", "")
	if path.is_empty():
		return null
	if not _sprite_cache.has(path):
		_sprite_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _sprite_cache[path]

func _process(delta: float) -> void:
	if _flicker_time_left <= 0.0 and randf() < 0.005:
		_flicker_time_left = 0.12
	_flicker_time_left = maxf(0.0, _flicker_time_left - delta)
	queue_redraw()

func _draw() -> void:
	var font := GAME_FONTS.REGULAR
	var mouse_position := get_local_mouse_position() - BOOTH_ORIGIN
	var visitor := GameState.current_visitor
	var is_visitor_visible := not visitor.is_empty() and visitor_alpha > 0.0
	draw_rect(Rect2(Vector2.ZERO, SCREEN.SIZE), Color("14141c"))
	draw_rect(Rect2(0, BOOTH_ORIGIN.y + WINDOW_RECT.end.y, SCREEN.WIDTH, 20), Color("2a2018"))  # desk
	draw_set_transform(BOOTH_ORIGIN)

	# Window and visitor
	draw_rect(WINDOW_RECT, Color("0a0a10"))
	if is_visitor_visible:
		var sprite := _sprite_for(visitor)
		if sprite:
			# Character art: drawn at its real size, centered at the bottom of the window.
			var sprite_position := Vector2(WINDOW_RECT.position.x + (WINDOW_RECT.size.x - sprite.get_width()) / 2.0, WINDOW_RECT.end.y - sprite.get_height())
			draw_texture(sprite, sprite_position, Color(1, 1, 1, visitor_alpha))
		else:
			# Generic silhouette (for characters without art), standing on the bottom edge of the window.
			var is_uncanny: bool = visitor["uncanny"]
			var silhouette_color := Color("22222c") if is_uncanny else Color("3a3a4a")
			silhouette_color.a = visitor_alpha
			var center_x := WINDOW_RECT.position.x + WINDOW_RECT.size.x / 2.0
			var head_radius := 9.0 if is_uncanny else 14.0
			var body_rect := Rect2(center_x - 12, WINDOW_RECT.end.y - 62, 24, 62) if is_uncanny \
				else Rect2(center_x - 24, WINDOW_RECT.end.y - 52, 48, 52)
			var head_center := Vector2(center_x, body_rect.position.y - head_radius + 2.0)
			draw_circle(head_center, head_radius, silhouette_color)
			draw_rect(body_rect, silhouette_color)
			if is_uncanny:
				draw_circle(head_center + Vector2(-4, -1), 1.5, Color(1, 1, 1, visitor_alpha))
				draw_circle(head_center + Vector2(4, -1), 1.5, Color(1, 1, 1, visitor_alpha))
	draw_rect(WINDOW_RECT, Color("8a8a9a") if WINDOW_RECT.has_point(mouse_position) else Color("4a4a5a"), false, 2.0)

	# Visitor's ID card on the desk (talk-only visitors have none). It fades with the visitor.
	if is_visitor_visible and visitor.has("identity"):
		var identity: Dictionary = visitor["identity"]
		var ink := Color(0.125, 0.125, 0.165, visitor_alpha)
		var card_color := Color("d8d2c0") if ID_CARD_RECT.has_point(mouse_position) else Color("b8b2a0")
		card_color.a = visitor_alpha
		var text_origin := ID_CARD_RECT.position + Vector2(33, 0)
		draw_rect(ID_CARD_RECT, card_color)
		Portrait.draw_portrait(self, Rect2(ID_CARD_RECT.position + Vector2(3, 3), Vector2(26, 38)), identity["photo"], visitor_alpha)
		# The name takes two lines (first name / the rest) so it fits next to the photo.
		var name_parts: PackedStringArray = (identity["name"] as String).split(" ", false, 1)
		draw_string(font, text_origin + Vector2(0, 15), name_parts[0], HORIZONTAL_ALIGNMENT_LEFT, 48, GAME_FONTS.BASE_SIZE, ink)
		if name_parts.size() > 1:
			draw_string(font, text_origin + Vector2(0, 26), name_parts[1], HORIZONTAL_ALIGNMENT_LEFT, 48, GAME_FONTS.BASE_SIZE, ink)
		draw_string(font, text_origin + Vector2(0, 37), identity["id"], HORIZONTAL_ALIGNMENT_LEFT, 48, GAME_FONTS.BASE_SIZE, ink)

	# Monitor
	draw_rect(MONITOR_RECT, Color("202028"))
	draw_rect(MONITOR_RECT.grow(-4), Color("1d4a5a") if MONITOR_RECT.has_point(mouse_position) else Color("123440"))
	draw_string(font, MONITOR_RECT.position + Vector2(0, 32), "COMPUTADOR", HORIZONTAL_ALIGNMENT_CENTER, MONITOR_RECT.size.x, GAME_FONTS.BASE_SIZE, Color(1, 1, 1, 0.7))
	if GameState.unread_email_count() > 0:
		draw_circle(MONITOR_RECT.position + Vector2(MONITOR_RECT.size.x - 7, 7), 3.0, Color("e03030"))

	# Decision buttons
	_draw_button(font, ALLOW_BUTTON_RECT, "LIBERAR", Color("1f4a2a"), mouse_position)
	_draw_button(font, DENY_BUTTON_RECT, "NEGAR", Color("5a1f1f"), mouse_position)

	# Flickering light
	draw_set_transform(Vector2.ZERO)
	if _flicker_time_left > 0.0:
		draw_rect(Rect2(Vector2.ZERO, SCREEN.SIZE), Color(0, 0, 0, 0.7))

func _draw_button(font: Font, rect: Rect2, caption: String, color: Color, mouse_position: Vector2) -> void:
	draw_rect(rect, color.lightened(0.2) if rect.has_point(mouse_position) else color)
	draw_rect(rect, Color(1, 1, 1, 0.4), false, 1.0)
	draw_string(font, rect.position + Vector2(0, 16), caption, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, GAME_FONTS.BASE_SIZE)

## "Any button" confirms: mouse buttons and keys (ESC is left to the pause menu).
func _is_confirm_press(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		return event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]
	if event is InputEventKey:
		return event.pressed and not event.echo and event.keycode != KEY_ESCAPE
	return false

## Which clickable part of the booth was clicked (uses the click's own position).
func _hotspot_at_click(event: InputEvent) -> Hotspot:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return Hotspot.NONE
	var click_position: Vector2 = (make_input_local(event) as InputEventMouseButton).position - BOOTH_ORIGIN
	if MONITOR_RECT.has_point(click_position):
		return Hotspot.MONITOR
	if ID_CARD_RECT.has_point(click_position) and GameState.current_visitor.has("identity"):
		return Hotspot.ID_CARD
	if WINDOW_RECT.has_point(click_position):
		return Hotspot.WINDOW
	if ALLOW_BUTTON_RECT.has_point(click_position):
		return Hotspot.ALLOW_BUTTON
	if DENY_BUTTON_RECT.has_point(click_position):
		return Hotspot.DENY_BUTTON
	return Hotspot.NONE

func _unhandled_input(event: InputEvent) -> void:
	if not _is_confirm_press(event) or computer.visible:
		return
	# First, any button press goes to the text: it completes the sentence being typed,
	# or starts the next one. Only when all the text was read does the press do anything else.
	if text_display.advance():
		return
	if is_day_over:
		is_day_over = false
		if GameState.has_next_day():
			_start_next_day()
		else:
			get_tree().change_scene_to_file(MAIN_MENU_SCENE)
		return
	if is_busy:
		return

	var visitor := GameState.current_visitor
	var is_talk_only: bool = not visitor.is_empty() and not visitor["requires_decision"]
	match _hotspot_at_click(event):
		Hotspot.MONITOR, Hotspot.ID_CARD:
			computer.open()
		Hotspot.WINDOW:
			if visitor.is_empty():
				text_display.show_text("Ninguém na janela.")
			else:
				text_display.show_text(visitor["dialogue"], is_talk_only)
		Hotspot.ALLOW_BUTTON:
			GameState.decide(true)
		Hotspot.DENY_BUTTON:
			GameState.decide(false)
		Hotspot.NONE:
			if is_talk_only:
				_dismiss_talk_only_visitor()
