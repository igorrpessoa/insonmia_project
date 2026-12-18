extends Control
## MODELO DE APP: copie este arquivo, renomeie (ex.: app_cameras.gd) e registre em registro.gd.
## construir(tam) é chamado uma vez, quando a janela abre. "tam" é a área útil da janela.
## atualizar() é opcional: é chamado toda vez que o jogador abre o computador.

func construir(tam: Vector2) -> void:
	size = tam
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 8)
	l.text = "Novo app"
	l.position = Vector2(4, 4)
	add_child(l)

func atualizar() -> void:
	pass
