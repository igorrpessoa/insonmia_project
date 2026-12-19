class_name UiPixel
extends RefCounted
## Funções para montar telas de menu. Os Labels são criados já dentro da árvore
## (o pai precisa estar na árvore), senão o tamanho mínimo sai calculado com a fonte padrão.

const TELA := preload("res://scripts/tela.gd")

static func rotulo(pai: Control, texto: String, fonte: int, y: float, largura: float) -> Label:
	var l := Label.new()
	pai.add_child(l)
	l.add_theme_font_size_override("font_size", fonte)
	l.text = texto
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.reset_size()
	l.size = Vector2(largura, l.size.y)
	l.position = Vector2(0, y)
	return l

## Texto de várias linhas, centralizado, com 380 px de largura.
static func texto_central(pai: Control, y: float, altura: float) -> Label:
	var l := rotulo(pai, "", 8, y, 380)
	l.position.x = (TELA.LARGURA - 380) / 2.0
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size = Vector2(380, altura)
	return l

static func botao(pai: Control, texto: String, y: float) -> BotaoPixel:
	var b := BotaoPixel.new(texto, Vector2(180, 22))
	b.position = Vector2((TELA.LARGURA - 180) / 2.0, y)
	pai.add_child(b)
	return b
