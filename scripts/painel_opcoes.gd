class_name PainelOpcoes
extends Control
## Painel de configurações (tela cheia, tamanho da janela e escala). Usado no menu inicial
## e no menu de pausa. "botoes" serve para a navegação por teclado de quem o hospeda.

signal voltar

const TELA := preload("res://scripts/tela.gd")

var botoes: Array = []
var _btn_tela: BotaoPixel
var _btn_janela: BotaoPixel
var _btn_escala: BotaoPixel
var _desc: Label
var _status: Label

func _ready() -> void:
	size = TELA.TAMANHO
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiPixel.rotulo(self, "CONFIGURAÇÕES", 8, 94, TELA.LARGURA)
	_btn_tela = UiPixel.botao(self, "", 112)
	_btn_janela = UiPixel.botao(self, "", 138)
	_btn_escala = UiPixel.botao(self, "", 164)
	var b_voltar := UiPixel.botao(self, "Voltar", 226)
	_btn_tela.clicado.connect(Opcoes.alternar_tela_cheia)
	_btn_janela.clicado.connect(Opcoes.proxima_escala_janela)
	_btn_escala.clicado.connect(Opcoes.alternar_escala)
	b_voltar.clicado.connect(func() -> void: voltar.emit())
	botoes = [_btn_tela, _btn_janela, _btn_escala, b_voltar]
	_desc = UiPixel.texto_central(self, 192, 24)
	_status = UiPixel.texto_central(self, 206, 12)
	_status.modulate = Color(1, 1, 1, 0.55)
	UiPixel.rotulo(self, "F11 alterna a tela cheia em qualquer momento", 8, 254, TELA.LARGURA).modulate = Color(1, 1, 1, 0.45)
	_atualizar()

func _process(_delta: float) -> void:
	if visible:
		_atualizar()

func _atualizar() -> void:
	var n := Opcoes.escala_janela_valida()
	_btn_tela.texto = "Tela cheia: " + ("Sim" if Opcoes.tela_cheia else "Não")
	_btn_janela.texto = "Janela: %d× (%d×%d)" % [n, TELA.LARGURA * n, TELA.ALTURA * n]
	_btn_escala.texto = "Escala: " + ("Pixel perfeito" if Opcoes.escala_inteira else "Preencher a tela")
	if Opcoes.escala_inteira:
		_desc.text = "Pixel perfeito: cada pixel do jogo vira um quadrado exato. Pode sobrar borda preta."
	else:
		_desc.text = "Preencher: usa o máximo da tela, mas alguns pixels ficam maiores que outros."
	_status.text = texto_status()

## Resume o que o jogador está vendo: tamanho da janela, escala e borda resultantes.
func texto_status() -> String:
	var tam := get_window().size
	var e := minf(float(tam.x) / TELA.LARGURA, float(tam.y) / TELA.ALTURA)
	if Opcoes.escala_inteira:
		e = maxf(floorf(e), 1.0)
	var bx := maxi(0, roundi((tam.x - TELA.LARGURA * e) / 2.0))
	var by := maxi(0, roundi((tam.y - TELA.ALTURA * e) / 2.0))
	var txt_e := ("%d" % int(e)) if Opcoes.escala_inteira else ("%.2f" % e)
	return "Área %d×%d · escala %s× · borda: %d px (lados) e %d px (cima/baixo)" % [tam.x, tam.y, txt_e, bx, by]
