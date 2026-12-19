class_name AppDocumentos
extends Control
## App Documentos: arquivos de texto e fotos cadastrais dos funcionários.

const DADOS := preload("res://scripts/data/dados.gd")

var _lista: ItemList
var _texto: Label
var _foto: Retrato
var _legenda: Label
var _arquivos: Array = []

func construir(tam: Vector2) -> void:
	size = tam
	for d in DADOS.DOCUMENTOS:
		_arquivos.append({"nome": d["nome"], "tipo": "texto", "conteudo": d["conteudo"]})
	var cadastro: Array = GameState.funcionarios.duplicate()
	cadastro.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["id"] < b["id"])
	for f in cadastro:
		_arquivos.append({"nome": "%s.png" % f["id"], "tipo": "foto", "foto": f["foto"], "legenda": "%s\n%s" % [f["nome"], f["id"]]})

	_lista = ItemList.new()
	_lista.size = Vector2(88, tam.y)
	_lista.add_theme_font_size_override("font_size", 8)
	for a in _arquivos:
		_lista.add_item(a["nome"])
	_lista.item_selected.connect(_on_item)
	add_child(_lista)

	_texto = Label.new()
	_texto.position = Vector2(94, 2)
	_texto.size = Vector2(tam.x - 98, tam.y - 4)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.add_theme_font_size_override("font_size", 8)
	_texto.add_theme_constant_override("line_spacing", 0)
	add_child(_texto)

	_foto = Retrato.new()
	_foto.position = Vector2(98, 6)
	_foto.size = Vector2(56, 70)
	_foto.visible = false
	add_child(_foto)

	_legenda = Label.new()
	_legenda.position = Vector2(98, 80)
	_legenda.add_theme_font_size_override("font_size", 8)
	_legenda.add_theme_constant_override("line_spacing", 0)
	add_child(_legenda)

	_texto.text = "Selecione um arquivo."

func _on_item(i: int) -> void:
	var a: Dictionary = _arquivos[i]
	var eh_foto: bool = a["tipo"] == "foto"
	_foto.visible = eh_foto
	_legenda.visible = eh_foto
	_texto.visible = not eh_foto
	if eh_foto:
		_foto.definir(a["foto"])
		_legenda.text = a["legenda"]
	else:
		_texto.text = a["conteudo"]
