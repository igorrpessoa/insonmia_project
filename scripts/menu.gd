extends Control
## Menu inicial: Novo jogo, Configurações e Sair. Mouse ou teclado (setas/W/S + Enter, ESC volta).

const TELA := preload("res://scripts/tela.gd")
const JOGO := "res://main.tscn"

var _principal: Control
var _opcoes: PainelOpcoes
var _titulo: Label
var _subtitulo: Label
var _botoes_principal: Array = []
var _nav := NavBotoes.new()
var _tempo := 0.0

func _ready() -> void:
	size = TELA.TAMANHO
	var fundo := ColorRect.new()
	fundo.color = Color("0b0b12")
	fundo.size = TELA.TAMANHO
	add_child(fundo)

	_titulo = UiPixel.rotulo(self, str(ProjectSettings.get_setting("application/config/name", "Jogo")).to_upper(), 24, 52, TELA.LARGURA)
	_titulo.add_theme_color_override("font_shadow_color", Color("5a0f14"))
	_titulo.add_theme_constant_override("shadow_offset_x", 2)
	_titulo.add_theme_constant_override("shadow_offset_y", 2)
	_subtitulo = UiPixel.rotulo(self, "turno da noite", 8, 92, TELA.LARGURA)
	_subtitulo.modulate = Color(1, 1, 1, 0.5)

	_principal = Control.new()
	add_child(_principal)
	var b_novo := UiPixel.botao(_principal, "Novo jogo", 140)
	var b_conf := UiPixel.botao(_principal, "Configurações", 168)
	var b_sair := UiPixel.botao(_principal, "Sair", 196)
	b_novo.clicado.connect(_novo_jogo)
	b_conf.clicado.connect(_mostrar_opcoes)
	b_sair.clicado.connect(func() -> void: get_tree().quit())
	_botoes_principal = [b_novo, b_conf, b_sair]

	_opcoes = PainelOpcoes.new()
	add_child(_opcoes)
	_opcoes.voltar.connect(_mostrar_principal)
	_nav.conectar_mouse(_botoes_principal + _opcoes.botoes)
	_mostrar_principal()

func _mostrar_principal() -> void:
	_principal.visible = true
	_subtitulo.visible = true
	_opcoes.visible = false
	_nav.definir(_botoes_principal)

func _mostrar_opcoes() -> void:
	_principal.visible = false
	_subtitulo.visible = false
	_opcoes.visible = true
	_nav.definir(_opcoes.botoes)

func _novo_jogo() -> void:
	GameState.reiniciar()
	get_tree().change_scene_to_file(JOGO)

func _unhandled_input(event: InputEvent) -> void:
	if _nav.tratar(event):
		return
	if event.is_action_pressed("ui_cancel") and _opcoes.visible:
		_mostrar_principal()

func _process(delta: float) -> void:
	# Título pisca de leve, como a luz da guarita.
	_tempo += delta
	_titulo.modulate.a = 0.35 if (fmod(_tempo, 4.7) > 4.55 or fmod(_tempo, 7.3) > 7.2) else 1.0
