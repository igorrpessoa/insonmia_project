class_name MenuPausa
extends CanvasLayer
## Menu de pausa (ESC na guarita): Continuar, Configurações e Sair para o menu.
## Pausa a árvore do jogo; este nó continua funcionando por ser PROCESS_MODE_ALWAYS.
## Dentro do computador o ESC só fecha o PC (o Computador consome o evento antes).

const TELA := preload("res://scripts/tela.gd")
const MENU := "res://menu.tscn"

var _lista: Control
var _opcoes: PainelOpcoes
var _botoes: Array = []
var _nav := NavBotoes.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	visible = false

	var raiz := Control.new()
	raiz.size = TELA.TAMANHO
	add_child(raiz)
	var escuro := ColorRect.new()
	escuro.color = Color(0, 0, 0, 0.94)
	escuro.size = TELA.TAMANHO
	raiz.add_child(escuro)

	_lista = Control.new()
	raiz.add_child(_lista)
	var titulo := UiPixel.rotulo(_lista, "PAUSA", 16, 70, TELA.LARGURA)
	titulo.add_theme_color_override("font_shadow_color", Color("5a0f14"))
	titulo.add_theme_constant_override("shadow_offset_x", 1)
	titulo.add_theme_constant_override("shadow_offset_y", 1)
	var b_cont := UiPixel.botao(_lista, "Continuar", 112)
	var b_conf := UiPixel.botao(_lista, "Configurações", 140)
	var b_sair := UiPixel.botao(_lista, "Sair para o menu", 168)
	b_cont.clicado.connect(fechar)
	b_conf.clicado.connect(_mostrar_opcoes)
	b_sair.clicado.connect(_sair_para_menu)
	_botoes = [b_cont, b_conf, b_sair]

	_opcoes = PainelOpcoes.new()
	raiz.add_child(_opcoes)
	_opcoes.voltar.connect(_mostrar_lista)
	_nav.conectar_mouse(_botoes + _opcoes.botoes)

func abrir() -> void:
	visible = true
	get_tree().paused = true
	_mostrar_lista()

func fechar() -> void:
	visible = false
	get_tree().paused = false

func _mostrar_lista() -> void:
	_lista.visible = true
	_opcoes.visible = false
	_nav.definir(_botoes)

func _mostrar_opcoes() -> void:
	_lista.visible = false
	_opcoes.visible = true
	_nav.definir(_opcoes.botoes)

func _sair_para_menu() -> void:
	visible = false
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU)

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		if event.is_action_pressed("ui_cancel"):
			abrir()
			get_viewport().set_input_as_handled()
		return
	if _nav.tratar(event):
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		if _opcoes.visible:
			_mostrar_lista()
		else:
			fechar()
		get_viewport().set_input_as_handled()
