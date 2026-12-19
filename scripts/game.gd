extends Node2D
## Guarita: janela (visitante), crachá na bancada, monitor (abre o computador) e botões de decisão.

const TELA := preload("res://scripts/tela.gd")
## A cena da guarita foi desenhada em 320x180; ORIGEM a centraliza na tela atual,
## sobrando espaço em volta para novos elementos. Mexa nas posições abaixo à vontade.
const ORIGEM := Vector2((TELA.LARGURA - 320) / 2, (TELA.ALTURA - 180) / 2)

const JANELA := Rect2(10, 24, 120, 90)
const CRACHA := Rect2(150, 10, 84, 44)
const MONITOR := Rect2(150, 62, 90, 56)
const BTN_LIBERAR := Rect2(256, 40, 56, 24)
const BTN_NEGAR := Rect2(256, 76, 56, 24)

var texto: TextDisplay
var pc: Computador
var ocupado := false  # true durante transições (bloqueia decisões)
var fim := false      # fim do turno: um clique avança o dia
var _piscar := 0.0

func _ready() -> void:
	texto = TextDisplay.new()
	add_child(texto)
	pc = Computador.new()
	add_child(pc)
	add_child(MenuPausa.new())
	if get_viewport_rect().size != TELA.TAMANHO:
		push_warning("Resolução do projeto %s difere de tela.gd %s" % [get_viewport_rect().size, TELA.TAMANHO])
	GameState.visitante_chegou.connect(_on_visitante_chegou)
	GameState.decisao_registrada.connect(_on_decisao)
	GameState.fila_vazia.connect(_on_fim_do_dia)
	ocupado = true
	texto.mostrar("Dia %d. Turno da noite. A guarita está silenciosa." % GameState.dia)
	await get_tree().create_timer(2.5, false).timeout
	GameState.iniciar_dia()

func _on_visitante_chegou(v: Dictionary) -> void:
	ocupado = false
	texto.mostrar(v["fala"])
	queue_redraw()

func _on_decisao(liberou: bool, _correta: bool) -> void:
	ocupado = true
	var v: Dictionary = GameState.atual
	texto.mostrar(v["se_liberar"] if liberou else v["se_negar"])
	queue_redraw()
	await texto.texto_concluido
	await get_tree().create_timer(2.5, false).timeout
	GameState.chamar_proximo()

func _on_fim_do_dia() -> void:
	fim = true
	ocupado = true
	var final := "Algo entrou esta noite. Você ouve passos no andar de cima."
	if GameState.erros_dia == 0:
		final = "Ninguém passou pela porta que não devia. Por hoje."
	var cabecalho := "Fim do dia %d. Hoje: %d acertos e %d erros." % [GameState.dia, GameState.acertos_dia, GameState.erros_dia]
	var rodape := "(clique para o próximo dia)"
	if not GameState.tem_proximo_dia():
		cabecalho = "Fim do dia %d, o último. Total: %d acertos e %d erros." % [GameState.dia, GameState.acertos, GameState.erros]
		rodape = "(clique para voltar ao menu)"
	texto.mostrar("%s\n%s\n%s" % [cabecalho, final, rodape])
	queue_redraw()

func _proximo_dia() -> void:
	fim = false
	GameState.proximo_dia()
	texto.mostrar("Dia %d. Chegou e-mail novo." % GameState.dia)
	await get_tree().create_timer(2.5, false).timeout
	GameState.iniciar_dia()

func _process(delta: float) -> void:
	if _piscar <= 0.0 and randf() < 0.005:
		_piscar = 0.12
	_piscar = maxf(0.0, _piscar - delta)
	queue_redraw()

func _draw() -> void:
	var fonte := ThemeDB.fallback_font
	var mouse := get_local_mouse_position() - ORIGEM
	var tem_visitante := not GameState.atual.is_empty() and not ocupado
	draw_rect(Rect2(Vector2.ZERO, TELA.TAMANHO), Color("14141c"))
	draw_rect(Rect2(0, ORIGEM.y + 120, TELA.LARGURA, 20), Color("2a2018"))  # bancada
	draw_set_transform(ORIGEM)

	# Janela e visitante
	draw_rect(JANELA, Color("0a0a10"))
	if tem_visitante:
		var estranho: bool = GameState.atual["estranho"]
		var cor := Color("3a3a4a") if not estranho else Color("22222c")
		draw_circle(Vector2(70, 56), 12 if not estranho else 9, cor)
		draw_rect(Rect2(50, 68, 40, 46) if not estranho else Rect2(58, 64, 24, 50), cor)
		if estranho:
			draw_circle(Vector2(66, 55), 1.5, Color.WHITE)
			draw_circle(Vector2(74, 55), 1.5, Color.WHITE)
	draw_rect(JANELA, Color("8a8a9a") if JANELA.has_point(mouse) else Color("4a4a5a"), false, 2.0)

	# Crachá do visitante na bancada
	if tem_visitante:
		var ident: Dictionary = GameState.atual["identidade"]
		draw_rect(CRACHA, Color("d8d2c0") if CRACHA.has_point(mouse) else Color("b8b2a0"))
		Retrato.desenhar(self, Rect2(CRACHA.position + Vector2(3, 3), Vector2(26, 38)), ident["foto"])
		draw_string(fonte, CRACHA.position + Vector2(33, 16), ident["nome"], HORIZONTAL_ALIGNMENT_LEFT, 50, 8, Color("20202a"))
		draw_string(fonte, CRACHA.position + Vector2(33, 28), ident["id"], HORIZONTAL_ALIGNMENT_LEFT, 50, 8, Color("20202a"))

	# Bancada e monitor
	draw_rect(MONITOR, Color("202028"))
	draw_rect(MONITOR.grow(-4), Color("1d4a5a") if MONITOR.has_point(mouse) else Color("123440"))
	draw_string(fonte, MONITOR.position + Vector2(0, 32), "COMPUTADOR", HORIZONTAL_ALIGNMENT_CENTER, MONITOR.size.x, 8, Color(1, 1, 1, 0.7))
	if GameState.novos_emails() > 0:
		draw_circle(MONITOR.position + Vector2(MONITOR.size.x - 7, 7), 3.0, Color("e03030"))

	# Botões
	_botao(fonte, BTN_LIBERAR, "LIBERAR", Color("1f4a2a"), mouse)
	_botao(fonte, BTN_NEGAR, "NEGAR", Color("5a1f1f"), mouse)

	# Luz piscando
	draw_set_transform(Vector2.ZERO)
	if _piscar > 0.0:
		draw_rect(Rect2(Vector2.ZERO, TELA.TAMANHO), Color(0, 0, 0, 0.7))

func _botao(fonte: Font, r: Rect2, rotulo: String, cor: Color, mouse: Vector2) -> void:
	draw_rect(r, cor.lightened(0.2) if r.has_point(mouse) else cor)
	draw_rect(r, Color(1, 1, 1, 0.4), false, 1.0)
	draw_string(fonte, r.position + Vector2(0, 15), rotulo, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 8)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if texto.esta_digitando():
		texto.pular()
		return
	if fim:
		if GameState.tem_proximo_dia():
			_proximo_dia()
		else:
			get_tree().change_scene_to_file("res://menu.tscn")
		return
	if ocupado:
		return
	var pos := get_local_mouse_position() - ORIGEM
	if MONITOR.has_point(pos) or (CRACHA.has_point(pos) and not GameState.atual.is_empty()):
		pc.abrir()
	elif JANELA.has_point(pos):
		if GameState.atual.is_empty():
			texto.mostrar("Ninguém na janela.")
		else:
			texto.mostrar(GameState.atual["fala"])
	elif BTN_LIBERAR.has_point(pos):
		GameState.decidir(true)
	elif BTN_NEGAR.has_point(pos):
		GameState.decidir(false)
