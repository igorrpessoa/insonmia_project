class_name AppEmail
extends Control
## App E-mail: caixa de entrada que ganha mensagens novas a cada dia.

const DADOS := preload("res://scripts/data/dados.gd")

var _lista: ItemList
var _corpo: Label
var _indices: Array = []

func construir(tam: Vector2) -> void:
	size = tam
	_lista = ItemList.new()
	_lista.size = Vector2(88, tam.y)
	_lista.add_theme_font_size_override("font_size", 8)
	_lista.item_selected.connect(_on_item)
	add_child(_lista)

	_corpo = Label.new()
	_corpo.position = Vector2(94, 2)
	_corpo.size = Vector2(tam.x - 98, tam.y - 4)
	_corpo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_corpo.add_theme_font_size_override("font_size", 8)
	_corpo.add_theme_constant_override("line_spacing", 0)
	add_child(_corpo)
	atualizar()

func atualizar() -> void:
	_lista.clear()
	_indices = GameState.emails_visiveis()
	for i in _indices:
		_lista.add_item(_rotulo(i))
	if _indices.is_empty():
		_corpo.text = "Caixa de entrada vazia."
	elif _corpo.text.is_empty():
		_corpo.text = "Selecione um e-mail."

func _rotulo(i: int) -> String:
	var marca := "  " if GameState.email_lido(i) else "* "
	return marca + (DADOS.EMAILS[i]["assunto"] as String)

func _on_item(pos: int) -> void:
	var i: int = _indices[pos]
	var e: Dictionary = DADOS.EMAILS[i]
	GameState.ler_email(i)
	_lista.set_item_text(pos, _rotulo(i))
	_corpo.text = "De: %s\nDia %d\n\n%s" % [e["de"], e["dia"], e["corpo"]]
