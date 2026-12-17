class_name JanelaApp
extends Panel
## Janela do desktop: só pode ser movida (arrastando a barra de título) e fechada.

signal fechada(janela: JanelaApp)

const ALTURA_BARRA := 12

var conteudo: Control
var _arrastando := false
var _desloc := Vector2.ZERO

func montar(titulo: String, tamanho: Vector2) -> void:
	size = tamanho
	var badge_background := StyleBoxFlat.new()
	badge_background.bg_color = Color("1c2630")
	badge_background.border_color = Color("b45f06")
	badge_background.set_border_width_all(1)
	add_theme_stylebox_override("panel", badge_background)

	var window_bar := ColorRect.new()
	window_bar.color = Color("b45f06")
	window_bar.size = Vector2(tamanho.x, ALTURA_BARRA)
	window_bar.gui_input.connect(_on_barra_input)
	add_child(window_bar)

	var lbl := Label.new()
	lbl.text = titulo
	lbl.position = Vector2(3, 0)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window_bar.add_child(lbl)

	var x := ColorRect.new()
	x.color = Color("a03030")
	x.size = Vector2(10, 10)
	x.position = Vector2(tamanho.x - 12, 1)
	x.gui_input.connect(_on_fechar_input)
	window_bar.add_child(x)
	var lx := Label.new()
	lx.add_theme_font_size_override("font_size", 8)
	lx.text = "x"
	lx.position = Vector2(2, -1)
	lx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	x.add_child(lx)

	conteudo = Control.new()
	conteudo.position = Vector2(1, ALTURA_BARRA)
	conteudo.size = Vector2(tamanho.x - 2, tamanho.y - ALTURA_BARRA - 1)
	conteudo.clip_contents = true
	add_child(conteudo)

func fechar() -> void:
	fechada.emit(self)
	queue_free()

func _on_fechar_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		fechar()

func _on_barra_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		_arrastando = ev.pressed
		if ev.pressed:
			_desloc = get_local_mouse_position()
	elif ev is InputEventMouseMotion and _arrastando:
		var pai := get_parent() as Control
		var alvo := pai.get_local_mouse_position() - _desloc
		alvo.x = clampf(alvo.x, -size.x + 30.0, pai.size.x - 30.0)
		alvo.y = clampf(alvo.y, 0.0, pai.size.y - ALTURA_BARRA)
		position = alvo
