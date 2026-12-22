extends Node2D
## The security booth: window (visitor), ID card on the desk, monitor (opens the computer)
## and the two decision buttons.

const SCREEN := preload("res://scripts/screen.gd")
const GAME_FONTS := preload("res://scripts/game_fonts.gd")
const MAIN_MENU_SCENE := "res://menu.tscn"

## The booth is 442x180 (window on the left, card/computer and buttons on the right). BOOTH_ORIGIN
## centers it horizontally, 5 px below the top of the screen; the desk is drawn under the window,
## above the text box. Feel free to move the rectangles below (they are relative to BOOTH_ORIGIN).
const BOOTH_ORIGIN := Vector2((SCREEN.WIDTH - 442) / 2, 5)
const WINDOW_RECT := Rect2(0, 0, 250, 180)
const ID_CARD_RECT := Rect2(275, 50, 84, 44)
const ALLOW_BUTTON_RECT := Rect2(386, 110, 56, 24)
const DENY_BUTTON_RECT := Rect2(386, 146, 56, 24)

## Computer art (monitor + stand + keyboard, 120x100), drawn with its top-left corner at PC_POSITION
## so the keyboard rests on the desk. If you redraw it, update the two rects below: they are the
## monitor (the clickable area) and its glass (the part that glows), both in booth coordinates
## (PC_POSITION + the pixel position inside pc.png).
const PC_TEXTURE_PATH := "res://art/pc.png"
const PC_POSITION := Vector2(262, 102)
const MONITOR_RECT := Rect2(267, 113, 105, 57)        # pc.png pixels (5, 11) to (109, 67)
const MONITOR_GLASS_RECT := Rect2(271, 117, 97, 49)   # pc.png pixels (9, 15) to (105, 63)

## Lights (see booth_lighting.gd), in booth coordinates. The lamp hangs from the ceiling.
const LAMP_RECT := Rect2(292, -5, 24, 4)
const LAMP_LIGHT_POSITION := Vector2(304, 20)
const WINDOW_LIGHT_POSITION := Vector2(125, 75)

## Quiet pause between the booth fading in and the first visitor of the day.
const DAY_START_PAUSE_SECONDS := 1.0
## Quiet pause after the last visitor of a day, before the booth fades to black.
## (Fade and "Dia X" title timings are in day_transition.gd.)
const DAY_END_PAUSE_SECONDS := 1.5
## How long a visitor takes to fade in when they arrive and to fade out when they leave.
const FADE_SECONDS := 0.5
## Pause after a visitor has faded out, before the next one arrives.
const GAP_BETWEEN_VISITORS_SECONDS := 0.3

enum Hotspot { NONE, WINDOW, ID_CARD, MONITOR, ALLOW_BUTTON, DENY_BUTTON }

var text_display: TextDisplay
var computer: Computer
## True while something is happening that blocks decisions (visitor arriving or leaving, day change...).
var is_busy := false
## 0 = invisible, 1 = fully visible. Animated by _fade_visitor() and used when drawing the visitor.
var visitor_alpha := 0.0
var _fade_tween: Tween
var _sprite_cache := {}  # path -> Texture2D (or null when the file does not exist)
var _pc_texture: Texture2D
var _lighting: BoothLighting
## Things that give off light (monitor glass, lamp bulb) are drawn here, on a layer above the
## darkness, so they are not darkened themselves.
var _glow: Node2D
var _day_transition: DayTransition

func _ready() -> void:
	if ResourceLoader.exists(PC_TEXTURE_PATH):
		_pc_texture = load(PC_TEXTURE_PATH)
	_lighting = BoothLighting.new()
	add_child(_lighting)
	_lighting.setup(BOOTH_ORIGIN + LAMP_LIGHT_POSITION, BOOTH_ORIGIN + MONITOR_GLASS_RECT.get_center(), BOOTH_ORIGIN + WINDOW_LIGHT_POSITION)
	var glow_layer := CanvasLayer.new()
	add_child(glow_layer)
	_glow = Node2D.new()
	_glow.position = BOOTH_ORIGIN
	_glow.draw.connect(_draw_glow)
	glow_layer.add_child(_glow)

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
	_day_transition = DayTransition.new()
	add_child(_day_transition)
	_day_transition.set_black()
	_begin_day()

## Start of every day: on a black screen the big "Dia X" title shows up and goes away, the booth
## fades in, and after a short quiet pause the first visitor arrives.
func _begin_day() -> void:
	is_busy = true
	text_display.clear()
	await _day_transition.show_day_title(GameState.day)
	await _day_transition.fade_from_black()
	await get_tree().create_timer(DAY_START_PAUSE_SECONDS, false).timeout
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

## After a decision the visitor just leaves (there is no narration of what happened).
func _on_decision_recorded(_allowed: bool, _was_correct: bool) -> void:
	is_busy = true
	text_display.clear()
	_fade_visitor(0.0)
	queue_redraw()
	await get_tree().create_timer(FADE_SECONDS + GAP_BETWEEN_VISITORS_SECONDS, false).timeout
	GameState.call_next_visitor()

## The last visitor left: after a quiet pause the booth fades to black and the next day starts by
## itself (or, after the last day, the game goes back to the main menu).
func _on_queue_emptied() -> void:
	is_busy = true
	text_display.clear()
	queue_redraw()
	await get_tree().create_timer(DAY_END_PAUSE_SECONDS, false).timeout
	await _day_transition.fade_to_black()
	if computer.visible:
		computer.close()
	if not GameState.has_next_day():
		get_tree().change_scene_to_file(MAIN_MENU_SCENE)
		return
	GameState.advance_day()
	_begin_day()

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

func _process(_delta: float) -> void:
	queue_redraw()
	_glow.queue_redraw()

func _draw() -> void:
	var font := GAME_FONTS.REGULAR
	var mouse_position := get_local_mouse_position() - BOOTH_ORIGIN
	var visitor := GameState.current_visitor
	var is_visitor_visible := not visitor.is_empty() and visitor_alpha > 0.0
	# Wall and desk. They are fairly light on purpose: the darkness (booth_lighting.gd) tones them down,
	# and only what a light reaches keeps its color.
	draw_rect(Rect2(Vector2.ZERO, SCREEN.SIZE), Color("4a4652"))
	draw_rect(Rect2(0, BOOTH_ORIGIN.y + WINDOW_RECT.end.y, SCREEN.WIDTH, 20), Color("6a4a32"))  # desk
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

	# Computer (its glowing glass is drawn in _draw_glow)
	if _pc_texture:
		draw_texture(_pc_texture, PC_POSITION)
	else:
		draw_rect(MONITOR_RECT, Color("424042"))

	# Ceiling lamp (its bulb is drawn in _draw_glow)
	draw_rect(Rect2(LAMP_RECT.get_center().x - 1, -BOOTH_ORIGIN.y, 2, LAMP_RECT.position.y + BOOTH_ORIGIN.y), Color("2a2a30"))
	draw_rect(LAMP_RECT, Color("3a3a40"))

	# Decision buttons
	_draw_button(font, ALLOW_BUTTON_RECT, "LIBERAR", Color("1f4a2a"), mouse_position)
	_draw_button(font, DENY_BUTTON_RECT, "NEGAR", Color("5a1f1f"), mouse_position)

## Drawn above the darkness (booth coordinates): whatever gives off light.
func _draw_glow() -> void:
	var mouse_position := _glow.get_local_mouse_position()
	# Monitor glass: a cold glow, brighter when the mouse is over the monitor.
	var glass_color := Color("2a6a8a", 0.55) if MONITOR_RECT.has_point(mouse_position) else Color("1a4a62", 0.4)
	_glow.draw_rect(MONITOR_GLASS_RECT, glass_color)
	if GameState.unread_email_count() > 0:
		_glow.draw_rect(Rect2(MONITOR_GLASS_RECT.end.x - 8, MONITOR_GLASS_RECT.position.y + 3, 5, 5), Color("e03030"))
	# Lamp bulb: follows the flicker.
	var bulb_color := Color("3a3a40").lerp(Color("ffe8b8"), _lighting.lamp_level)
	_glow.draw_rect(Rect2(LAMP_RECT.position.x + 2, LAMP_RECT.end.y, LAMP_RECT.size.x - 4, 2), bulb_color)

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
	if is_busy:
		return

	var visitor := GameState.current_visitor
	var is_talk_only: bool = not visitor.is_empty() and not visitor["requires_decision"]
	match _hotspot_at_click(event):
		Hotspot.MONITOR, Hotspot.ID_CARD:
			computer.open()
		Hotspot.WINDOW:
			# Clicking the window repeats what the visitor said (an empty window does nothing).
			if not visitor.is_empty():
				text_display.show_text(visitor["dialogue"], is_talk_only)
		Hotspot.ALLOW_BUTTON:
			GameState.decide(true)
		Hotspot.DENY_BUTTON:
			GameState.decide(false)
		Hotspot.NONE:
			if is_talk_only:
				_dismiss_talk_only_visitor()
