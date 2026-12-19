extends Node
## Autoload "Opcoes": configurações de vídeo, salvas em user://config.cfg e aplicadas ao iniciar.
## - tela_cheia: alterna também com F11
## - escala_inteira: true = "pixel perfeito" (cada pixel vira um quadrado exato, pode sobrar borda)
##                   false = "preencher" (ocupa o máximo da tela; alguns pixels ficam maiores que outros)
## - escala_janela: tamanho da janela como múltiplo exato da resolução do jogo (2x, 3x, 4x...),
##                  o que elimina as bordas no modo janela. Só aparecem os que cabem no monitor.

const TELA := preload("res://scripts/tela.gd")
const CAMINHO := "user://config.cfg"
const MARGEM_JANELA := 40  # barra de título e bordas do sistema

var tela_cheia := false
var escala_inteira := true
var escala_janela := 3

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # F11 funciona também com o jogo pausado
	carregar()
	aplicar()

func carregar() -> void:
	var cf := ConfigFile.new()
	if cf.load(CAMINHO) != OK:
		return
	tela_cheia = cf.get_value("video", "tela_cheia", false)
	escala_inteira = cf.get_value("video", "escala_inteira", true)
	escala_janela = cf.get_value("video", "escala_janela", 3)

func salvar() -> void:
	var cf := ConfigFile.new()
	cf.set_value("video", "tela_cheia", tela_cheia)
	cf.set_value("video", "escala_inteira", escala_inteira)
	cf.set_value("video", "escala_janela", escala_janela)
	cf.save(CAMINHO)

## Múltiplos da resolução do jogo que cabem no monitor atual (em modo janela).
func escalas_disponiveis() -> Array:
	var area := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	if area.size.x <= 0 or area.size.y <= 0:
		return [2, 3, 4]
	var r: Array = []
	var n := 2
	while n * TELA.LARGURA <= area.size.x and n * TELA.ALTURA <= area.size.y - MARGEM_JANELA:
		r.append(n)
		n += 1
	return r if not r.is_empty() else [1]

## A escala escolhida, ou a maior disponível abaixo dela se o monitor não comportar.
func escala_janela_valida() -> int:
	var disp := escalas_disponiveis()
	var melhor: int = disp[0]
	for n in disp:
		if n <= escala_janela:
			melhor = n
	return melhor

## redimensionar: reaplica o tamanho da janela (não faça isso ao mudar só o modo de escala,
## para não desfazer um redimensionamento manual do jogador).
func aplicar(redimensionar := true) -> void:
	get_window().content_scale_stretch = \
		Window.CONTENT_SCALE_STRETCH_INTEGER if escala_inteira else Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	if tela_cheia:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	if redimensionar:
		var n := escala_janela_valida()
		var tam := Vector2i(TELA.LARGURA * n, TELA.ALTURA * n)
		var area := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		DisplayServer.window_set_size(tam)
		if area.size.x > 0:
			DisplayServer.window_set_position(area.position + (area.size - tam) / 2)

func alternar_tela_cheia() -> void:
	tela_cheia = not tela_cheia
	aplicar()
	salvar()

func alternar_escala() -> void:
	escala_inteira = not escala_inteira
	aplicar(false)
	salvar()

## Passa para o próximo tamanho de janela disponível (volta ao menor depois do maior).
func proxima_escala_janela() -> void:
	var disp := escalas_disponiveis()
	var i := disp.find(escala_janela_valida())
	escala_janela = disp[(i + 1) % disp.size()]
	aplicar()
	salvar()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		alternar_tela_cheia()
		get_viewport().set_input_as_handled()
