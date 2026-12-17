class_name AppIdentidade
extends Control
## Identidade apresentada pelo visitante: foto, nome, ID, cargo e nascimento.

var _foto: Retrato
var _campos: Label

func construir(tam: Vector2) -> void:
	size = tam
	_foto = Retrato.new()
	_foto.position = Vector2(6, 4)
	_foto.size = Vector2(52, 64)
	add_child(_foto)

	_campos = Label.new()
	_campos.position = Vector2(64, 4)
	_campos.size = Vector2(tam.x - 68, tam.y - 6)
	_campos.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_campos.add_theme_font_size_override("font_size", 8)
	_campos.add_theme_constant_override("line_spacing", 0)
	add_child(_campos)
	atualizar()

func atualizar() -> void:
	if GameState.atual.is_empty():
		_foto.definir({})
		_campos.text = "Nenhuma identidade\nna bancada."
		return
	var i: Dictionary = GameState.atual["identidade"]
	_foto.definir(i["foto"])
	_campos.text = "Nome: %s\nID: %s\nCargo: %s\nNasc.: %s" % [i["nome"], i["id"], i["cargo"], i["nascimento"]]
