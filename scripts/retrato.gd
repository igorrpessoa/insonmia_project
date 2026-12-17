class_name Retrato
extends Control
## Foto 3x4 desenhada por código (placeholder). Troque por texturas reais quando tiver a arte.
## "foto" = {"pele": hex, "cabelo": hex, "estilo": 0 curto | 1 longo | 2 careca} ou {"vazio": true}.

var foto: Dictionary = {}

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func definir(f: Dictionary) -> void:
	foto = f
	queue_redraw()

func _draw() -> void:
	desenhar(self, Rect2(Vector2.ZERO, size), foto)

## Desenha a foto em qualquer CanvasItem (chame de dentro do _draw dele).
static func desenhar(ci: CanvasItem, r: Rect2, f: Dictionary) -> void:
	ci.draw_rect(r, Color("56687a"))
	if f.is_empty():
		return
	if f.get("vazio", false):
		ci.draw_rect(r.grow(-r.size.x * 0.15), Color("2a3238"))
		return
	var pele := Color(str(f.get("pele", "e0b48c")))
	var cabelo := Color(str(f.get("cabelo", "222222")))
	var roupa := Color(str(f.get("roupa", "2a3a5a")))
	var estilo: int = f.get("estilo", 0)
	var cx := r.position.x + r.size.x * 0.5
	var cy := r.position.y + r.size.y * 0.42
	var raio := minf(r.size.x * 0.26, r.size.y * 0.2)
	# ombros e pescoço
	ci.draw_rect(Rect2(r.position.x + r.size.x * 0.1, r.end.y - r.size.y * 0.26, r.size.x * 0.8, r.size.y * 0.26), roupa)
	ci.draw_rect(Rect2(cx - raio * 0.35, cy + raio * 0.7, raio * 0.7, raio * 0.9), pele.darkened(0.1))
	# cabelo (atrás do rosto)
	if estilo == 1:
		ci.draw_rect(Rect2(cx - raio - 1.5, cy - raio * 0.4, raio * 2.0 + 3.0, raio * 2.1), cabelo)
	var fy := cy
	if estilo != 2:
		ci.draw_circle(Vector2(cx, cy), raio + 1.0, cabelo)
		fy = cy + raio * 0.28
	ci.draw_circle(Vector2(cx, fy), raio * (0.92 if estilo != 2 else 1.0), pele)
	# olhos e boca
	var olho := Color("1a1a1a")
	ci.draw_rect(Rect2(cx - raio * 0.45 - 0.7, fy - raio * 0.05, 1.4, 1.4), olho)
	ci.draw_rect(Rect2(cx + raio * 0.45 - 0.7, fy - raio * 0.05, 1.4, 1.4), olho)
	ci.draw_line(Vector2(cx - raio * 0.25, fy + raio * 0.5), Vector2(cx + raio * 0.25, fy + raio * 0.5), Color("5a2a2a"), 1.0)
