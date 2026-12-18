class_name AppFuncionarios
extends Control
## App Funcionários: tabela com ID, nome, cargo e data de nascimento.

const DADOS := preload("res://scripts/data/dados.gd")

var _filtro: LineEdit
var _tree: Tree
var _lista: Array = []

func construir(tam: Vector2) -> void:
	size = tam
	_lista = (DADOS.FUNCIONARIOS as Array).duplicate()
	_lista.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["id"] < b["id"])

	_filtro = LineEdit.new()
	_filtro.placeholder_text = "Filtrar..."
	_filtro.position = Vector2(2, 2)
	_filtro.size = Vector2(tam.x - 4, 16)
	_filtro.add_theme_font_size_override("font_size", 8)
	_filtro.text_changed.connect(_preencher)
	add_child(_filtro)

	_tree = Tree.new()
	_tree.position = Vector2(0, 22)
	_tree.size = Vector2(tam.x, tam.y - 22)
	_tree.columns = 4
	_tree.column_titles_visible = true
	_tree.hide_root = true
	_tree.select_mode = Tree.SELECT_ROW
	_tree.add_theme_font_size_override("font_size", 8)
	_tree.add_theme_font_size_override("title_button_font_size", 8)
	_tree.add_theme_constant_override("item_margin", 0)
	_tree.add_theme_constant_override("inner_item_margin_left", 1)
	_tree.add_theme_constant_override("inner_item_margin_right", 1)
	_tree.add_theme_constant_override("h_separation", 2)
	var titulos := ["ID", "Nome", "Cargo", "Nasc."]
	var larguras := [30, 62, 98, 48]
	for i in 4:
		_tree.set_column_title(i, titulos[i])
		_tree.set_column_custom_minimum_width(i, larguras[i])
		_tree.set_column_expand(i, i == 2)
	add_child(_tree)
	_preencher("")

func _preencher(filtro: String) -> void:
	_tree.clear()
	var raiz := _tree.create_item()
	var f := filtro.strip_edges().to_lower()
	for e in _lista:
		var linha := [e["id"], e["nome"], e["cargo"], e["nascimento"]]
		var bate := f.is_empty()
		for campo in linha:
			if (campo as String).to_lower().contains(f):
				bate = true
		if not bate:
			continue
		var item := _tree.create_item(raiz)
		for i in 4:
			item.set_text(i, linha[i])
