class_name Portrait
extends Control
## ID photo drawn from code (placeholder). Replace it with real textures once the art exists.
## photo = {"skin": hex, "hair": hex, "style": 0 short | 1 long | 2 bald} or {"blank": true}.

var photo: Dictionary = {}

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_photo(new_photo: Dictionary) -> void:
	photo = new_photo
	queue_redraw()

func _draw() -> void:
	draw_portrait(self, Rect2(Vector2.ZERO, size), photo)

## Draws a photo on any CanvasItem (call it from inside that item's _draw).
static func draw_portrait(canvas: CanvasItem, area: Rect2, photo_data: Dictionary) -> void:
	canvas.draw_rect(area, Color("56687a"))
	if photo_data.is_empty():
		return
	if photo_data.get("blank", false):
		canvas.draw_rect(area.grow(-area.size.x * 0.15), Color("2a3238"))
		return
	var skin := Color(str(photo_data.get("skin", "e0b48c")))
	var hair := Color(str(photo_data.get("hair", "222222")))
	var clothes := Color(str(photo_data.get("clothes", "2a3a5a")))
	var style: int = photo_data.get("style", 0)
	var center_x := area.position.x + area.size.x * 0.5
	var head_y := area.position.y + area.size.y * 0.42
	var head_radius := minf(area.size.x * 0.26, area.size.y * 0.2)
	# shoulders and neck
	canvas.draw_rect(Rect2(area.position.x + area.size.x * 0.1, area.end.y - area.size.y * 0.26, area.size.x * 0.8, area.size.y * 0.26), clothes)
	canvas.draw_rect(Rect2(center_x - head_radius * 0.35, head_y + head_radius * 0.7, head_radius * 0.7, head_radius * 0.9), skin.darkened(0.1))
	# long hair (behind the face)
	if style == 1:
		canvas.draw_rect(Rect2(center_x - head_radius - 1.5, head_y - head_radius * 0.4, head_radius * 2.0 + 3.0, head_radius * 2.1), hair)
	var face_y := head_y
	if style != 2:
		canvas.draw_circle(Vector2(center_x, head_y), head_radius + 1.0, hair)
		face_y = head_y + head_radius * 0.28
	canvas.draw_circle(Vector2(center_x, face_y), head_radius * (0.92 if style != 2 else 1.0), skin)
	# eyes and mouth
	var eye_color := Color("1a1a1a")
	canvas.draw_rect(Rect2(center_x - head_radius * 0.45 - 0.7, face_y - head_radius * 0.05, 1.4, 1.4), eye_color)
	canvas.draw_rect(Rect2(center_x + head_radius * 0.45 - 0.7, face_y - head_radius * 0.05, 1.4, 1.4), eye_color)
	canvas.draw_line(Vector2(center_x - head_radius * 0.25, face_y + head_radius * 0.5), Vector2(center_x + head_radius * 0.25, face_y + head_radius * 0.5), Color("5a2a2a"), 1.0)
