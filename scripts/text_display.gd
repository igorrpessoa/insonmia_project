class_name TextDisplay
extends CanvasLayer
## Responsável por toda a exibição de texto do jogo:
## caixa de texto, fonte, posição e efeito de máquina de escrever.

signal texto_concluido

const TELA := preload("res://scripts/tela.gd")

@export var posicao := Vector2(8, TELA.ALTURA - 40)
@export var tamanho := Vector2(TELA.LARGURA - 16, 36)
@export var tamanho_fonte := 8
@export var segundos_por_caractere := 0.03

var _label: Label
var _tween: Tween

func _ready() -> void:
	_label = Label.new()
	_label.position = posicao
	_label.size = tamanho
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", tamanho_fonte)
	add_child(_label)

## Mostra o texto com efeito de máquina de escrever.
func mostrar(texto: String) -> void:
	_parar_animacao()
	_label.text = texto
	_label.visible_ratio = 0.0
	if texto.is_empty():
		texto_concluido.emit()
		return
	_tween = create_tween()
	_tween.tween_property(_label, "visible_ratio", 1.0, texto.length() * segundos_por_caractere)
	_tween.finished.connect(texto_concluido.emit)

## Mostra o texto inteiro de uma vez, sem animação.
func mostrar_instantaneo(texto: String) -> void:
	_parar_animacao()
	_label.text = texto
	_label.visible_ratio = 1.0
	texto_concluido.emit()

## Completa a animação atual imediatamente.
func pular() -> void:
	if esta_digitando():
		mostrar_instantaneo(_label.text)

func esta_digitando() -> bool:
	return _tween != null and _tween.is_running()

func limpar() -> void:
	mostrar_instantaneo("")

func _parar_animacao() -> void:
	if _tween:
		_tween.kill()
