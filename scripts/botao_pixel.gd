class_name BotaoPixel
extends ColorRect
## Botão simples e reutilizável (menus). Emite "clicado" e "sobre" (mouse em cima).

signal clicado
signal sobre

var texto := "":
	set(v):
		texto = v
		if _rotulo:
			_rotulo.text = v
var selecionado := false:
	set(v):
		selecionado = v
		_atualizar_cor()

var _cor_base := Color("1f2a38")
var _rotulo: Label

func _init(t := "", tam := Vector2(140, 22), cor := Color("1f2a38")) -> void:
	size = tam
	_cor_base = cor
	color = cor
	texto = t

func _ready() -> void:
	# O Label é criado já dentro da árvore para calcular o tamanho com a fonte certa.
	_rotulo = Label.new()
	add_child(_rotulo)
	_rotulo.add_theme_font_size_override("font_size", 8)
	_rotulo.text = texto
	_rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rotulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_rotulo.reset_size()
	_rotulo.size = size
	mouse_entered.connect(func() -> void: sobre.emit())

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicado.emit()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.9 if selecionado else 0.25), false, 1.0)

func _atualizar_cor() -> void:
	color = _cor_base.lightened(0.3) if selecionado else _cor_base
	queue_redraw()
