class_name Computador
extends CanvasLayer

signal saiu

const APPS := [
	{"id": "funcionarios", "nome": "Funcionários", "cor": Color("3a7bd5"), "tam": Vector2(258, 124)},
	{"id": "documentos", "nome": "Documentos", "cor": Color("d5a53a"), "tam": Vector2(258, 124)},
	{"id": "email", "nome": "E-mail", "cor": Color("3ad57b"), "tam": Vector2(258, 124)},
	{"id": "identidade", "nome": "Identidade", "cor": Color("d53a5a"), "tam": Vector2(200, 88)},
]
const WALLPAPER := "res://art/wallpaper.png"
const EMAIL := "res://art/app_email.png"

var _area: Control
var _janelas := {}
var _lbl_dia: Label
var _numero_visto := 0

func _ready() -> void:
	layer = 5
	visible = false

	var fundo := ColorRect.new()
	fundo.color = Color("0d2230")
	fundo.size = Vector2(320, 180)
	add_child(fundo)
	if ResourceLoader.exists(WALLPAPER):
		var papel := TextureRect.new()
		papel.texture = load(WALLPAPER)
		papel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		papel.stretch_mode = TextureRect.STRETCH_SCALE
		papel.size = Vector2(320, 180)
		papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fundo.add_child(papel)
	var y := 6.0
	for app in APPS:
		_criar_icone(fundo, app, Vector2(2, y))
		y += 38.0

	_area = Control.new()
	_area.size = Vector2(320, 164)
	_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.add_child(_area)

	var barra := ColorRect.new()
	barra.color = Color("081620")
	barra.position = Vector2(0, 164)
	barra.size = Vector2(320, 16)
	fundo.add_child(barra)
	_lbl_dia = _rotulo("Dia 1", Vector2(4, 2))
	barra.add_child(_lbl_dia)
	barra.add_child(_botao("Sair", Vector2(282, 2), Vector2(34, 12), Color("5a1f1f"), fechar))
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
	var info: Dictionary = {}
	for a in APPS:
		if a["id"] == id:
			info = a
	var j := JanelaApp.new()
	j.montar(info["nome"], info["tam"])
	var c = _criar_conteudo(id)
	c.construir(j.conteudo.size)
	j.conteudo.add_child(c)
	var n := _janelas.size()
	var pos := Vector2(62 + 8 * n, 10 + 10 * n)
	pos.x = minf(pos.x, _area.size.x - j.size.x)
	pos.y = minf(pos.y, _area.size.y - j.size.y)
	j.position = pos
	j.fechada.connect(_on_fechada.bind(id))
	_area.add_child(j)
	_janelas[id] = j

func _criar_conteudo(id: String) -> Control:
	match id:
		"funcionarios": return AppFuncionarios.new()
		"documentos": return AppDocumentos.new()
		"email": return AppEmail.new()
	return AppIdentidade.new()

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

func _criar_icone(pai: Control, app: Dictionary, pos: Vector2) -> void:
	var b := _botao("", pos, Vector2(56, 34), Color(1, 1, 1, 0.0), abrir_app.bind(app["id"]))
	var quadrado := ColorRect.new()
	quadrado.color = app["cor"]
	quadrado.position = Vector2(18, 3)
	quadrado.size = Vector2(20, 14)
	quadrado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(quadrado)
	var nome := _rotulo(app["nome"], Vector2(0, 19), Vector2(56, 12))
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(nome)
	pai.add_child(b)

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
