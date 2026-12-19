class_name Computador
extends CanvasLayer
## Desktop do computador. Cada ícone abre uma janela que pode ser movida, sobreposta e fechada.

signal saiu

const WALLPAPER := "res://art/wallpaper.png"

const REG := preload("res://scripts/apps/registro.gd")
const CELULA_LARGURA := 56.0
const TELA := preload("res://scripts/tela.gd")
const BARRA_ALTURA := 16.0
const AREA_ALTURA := TELA.ALTURA - BARRA_ALTURA

var _area: Control
var _janelas := {}
var _lbl_dia: Label
var _numero_visto := 0
var _x_janelas := 62.0

func _ready() -> void:
	layer = 5
	visible = false

	var fundo := ColorRect.new()
	fundo.color = Color("0d2230")
	fundo.size = TELA.TAMANHO
	add_child(fundo)

	if ResourceLoader.exists(WALLPAPER):
		var papel := TextureRect.new()
		papel.texture = load(WALLPAPER)
		papel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		papel.stretch_mode = TextureRect.STRETCH_SCALE
		papel.size = TELA.TAMANHO
		papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fundo.add_child(papel)

	# Ícones em coluna; quando não cabem, seguem para a próxima coluna.
	var x := 2.0
	var y := 4.0
	for app in REG.APPS:
		var icone := _criar_icone(fundo, app, Vector2(x, y))
		if y > 4.0 and y + icone.size.y > AREA_ALTURA:
			x += CELULA_LARGURA + 2.0
			y = 4.0
			icone.position = Vector2(x, y)
		y += icone.size.y + 6.0
	_x_janelas = x + CELULA_LARGURA + 4.0

	_area = Control.new()
	_area.size = Vector2(TELA.LARGURA, AREA_ALTURA)
	_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.add_child(_area)

	var barra := ColorRect.new()
	barra.color = Color("081620")
	barra.position = Vector2(0, AREA_ALTURA)
	barra.size = Vector2(TELA.LARGURA, BARRA_ALTURA)
	fundo.add_child(barra)
	_lbl_dia = _rotulo("Dia 1", Vector2(4, 2))
	barra.add_child(_lbl_dia)
	barra.add_child(_botao("Sair", Vector2(TELA.LARGURA - 38, 2), Vector2(34, 12), Color("5a1f1f"), fechar))
	_corrigir_rotulos(fundo)

func _corrigir_rotulos(raiz: Node) -> void:
	for n in raiz.find_children("*", "Label", true, false):
		var l := n as Label
		l.reset_size()
		var tam: Vector2 = l.get_meta("tam", Vector2.ZERO)
		if tam != Vector2.ZERO:
			l.size = tam

func abrir() -> void:
	visible = true
	_lbl_dia.text = "Dia %d" % GameState.dia
	for j in _janelas.values():
		var c = (j as JanelaApp).conteudo.get_child(0)
		if c.has_method("atualizar"):
			c.atualizar()
	if not GameState.atual.is_empty() and GameState.numero_visitante != _numero_visto:
		_numero_visto = GameState.numero_visitante
		abrir_app("identidade")

func fechar() -> void:
	visible = false
	saiu.emit()

func abrir_app(id: String) -> void:
	if _janelas.has(id):
		_area.move_child(_janelas[id], -1)
		return
	var info: Dictionary = REG.buscar(id)
	if info.is_empty():
		push_warning("App não registrado: " + id)
		return
	var j := JanelaApp.new()
	j.montar(info["nome"], info["tam"])
	var c = _criar_conteudo(id)
	c.construir(j.conteudo.size)
	j.conteudo.add_child(c)
	var n := _janelas.size()
	var pos := Vector2(_x_janelas + 8 * n, 10 + 10 * n)
	pos.x = minf(pos.x, _area.size.x - j.size.x)
	pos.y = minf(pos.y, _area.size.y - j.size.y)
	j.position = pos
	j.fechada.connect(_on_fechada.bind(id))
	_area.add_child(j)
	_janelas[id] = j

func _criar_conteudo(id: String) -> Control:
	return REG.buscar(id)["script"].new()

func _on_fechada(_janela: JanelaApp, id: String) -> void:
	_janelas.erase(id)

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		fechar()
		get_viewport().set_input_as_handled()
		return
	# Clicar em qualquer ponto de uma janela a traz para a frente.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var p := _area.get_local_mouse_position()
		for i in range(_area.get_child_count() - 1, -1, -1):
			var j := _area.get_child(i) as JanelaApp
			if j and Rect2(j.position, j.size).has_point(p):
				_area.move_child(j, -1)
				break

## Cria o ícone do app. Usa o PNG de res://art/icons/<id>.png; se não existir, um quadrado colorido.
func _criar_icone(pai: Control, app: Dictionary, pos: Vector2) -> ColorRect:
	var tex: Texture2D = null
	var caminho: String = REG.caminho_icone(app)
	if ResourceLoader.exists(caminho):
		tex = load(caminho)
	var tam_icone := tex.get_size() if tex else Vector2(20, 14)
	var largura := maxf(CELULA_LARGURA, tam_icone.x + 4.0)
	var b := _botao("", pos, Vector2(largura, tam_icone.y + 18.0), Color(1, 1, 1, 0.0), abrir_app.bind(app["id"]))
	var figura: Control
	if tex:
		var tr := TextureRect.new()
		tr.texture = tex
		figura = tr
	else:
		var cr := ColorRect.new()
		cr.color = app["cor"]
		figura = cr
	figura.position = Vector2((largura - tam_icone.x) * 0.5, 2)
	figura.size = tam_icone
	figura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(figura)
	var nome := _rotulo(app["nome"], Vector2(0, tam_icone.y + 4.0), Vector2(largura, 12))
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Sombra escura para o nome continuar legível sobre qualquer wallpaper.
	nome.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	nome.add_theme_constant_override("shadow_offset_x", 1)
	nome.add_theme_constant_override("shadow_offset_y", 1)
	b.add_child(nome)
	pai.add_child(b)
	return b

## Rótulos fora da árvore calculam o tamanho mínimo com a fonte padrão (16px).
## Por isso o tamanho desejado fica em meta e é aplicado em _corrigir_rotulos(), já na árvore.
func _rotulo(texto: String, pos: Vector2, tam := Vector2.ZERO) -> Label:
	var l := Label.new()
	l.set_meta("tam", tam)
	l.add_theme_font_size_override("font_size", 8)  # antes do texto, senão o Label nasce no tamanho da fonte padrão
	l.text = texto
	l.position = pos
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _botao(texto: String, pos: Vector2, tam: Vector2, cor: Color, acao: Callable) -> ColorRect:
	var b := ColorRect.new()
	b.color = cor
	b.position = pos
	b.size = tam
	var l := _rotulo(texto, Vector2.ZERO, tam)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_child(l)
	var hover := cor.lightened(0.25)
	hover.a = maxf(cor.a, 0.25)
	b.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			acao.call())
	b.mouse_entered.connect(func() -> void: b.color = hover)
	b.mouse_exited.connect(func() -> void: b.color = cor)
	return b
