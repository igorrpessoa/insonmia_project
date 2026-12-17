extends Node2D
## Jogo de terror em primeira pessoa, estilo point-and-click (Papers Please / Last Report).
## Cada "sala" é uma tela fixa com áreas clicáveis (hotspots).
## Para adicionar conteúdo, edite o dicionário ROOMS abaixo.

const ROOMS := {
	"corredor": {
		"cor": Color("1b1b24"),
		"entrada": "Você está num corredor escuro. A luz pisca.",
		"hotspots": [
			{"rect": Rect2(40, 30, 60, 100), "texto": "A porta está trancada. Há arranhões do lado de dentro.", "ir_para": ""},
			{"rect": Rect2(220, 30, 60, 100), "texto": "", "ir_para": "sala"},
		],
	},
	"sala": {
		"cor": Color("241616"),
		"entrada": "Cheiro de mofo. Algo se mexeu no canto.",
		"hotspots": [
			{"rect": Rect2(120, 60, 80, 50), "texto": "Uma mesa velha. Tem um bilhete: 'Não olhe para trás'.", "ir_para": ""},
			{"rect": Rect2(10, 30, 40, 100), "texto": "", "ir_para": "corredor"},
		],
	},
}

var sala_atual := ""
var texto: TextDisplay

func _ready() -> void:
	texto = TextDisplay.new()
	add_child(texto)
	ir_para_sala("corredor")

func ir_para_sala(nome: String) -> void:
	sala_atual = nome
	texto.mostrar(ROOMS[nome]["entrada"])
	queue_redraw()

func _process(_delta: float) -> void:
	queue_redraw()  # redesenha para mostrar o destaque ao passar o mouse

func _draw() -> void:
	if sala_atual == "":
		return
	var sala: Dictionary = ROOMS[sala_atual]
	draw_rect(Rect2(0, 0, 320, 180), sala["cor"])
	var mouse := get_local_mouse_position()
	for h in sala["hotspots"]:
		var r: Rect2 = h["rect"]
		# Placeholder: troque por sprites/pixel art depois
		draw_rect(r, Color(1, 1, 1, 0.06))
		if r.has_point(mouse):
			draw_rect(r, Color(1, 1, 1, 0.5), false, 1.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos := get_local_mouse_position()
		for h in ROOMS[sala_atual]["hotspots"]:
			if (h["rect"] as Rect2).has_point(pos):
				if h["ir_para"] != "":
					ir_para_sala(h["ir_para"])
				else:
					texto.mostrar(h["texto"])
				return
