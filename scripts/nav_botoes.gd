class_name NavBotoes
extends RefCounted
## Seleção de botões por teclado (setas/W/S + Enter) e por mouse (passar por cima).

var botoes: Array = []
var sel := 0

func definir(lista: Array) -> void:
	botoes = lista
	selecionar(0)

func selecionar(i: int) -> void:
	if botoes.is_empty():
		return
	sel = clampi(i, 0, botoes.size() - 1)
	for k in botoes.size():
		botoes[k].selecionado = (k == sel)

## Liga o mouse aos botões: passar por cima seleciona (só vale se o botão estiver na lista ativa).
func conectar_mouse(todos: Array) -> void:
	for b in todos:
		b.sobre.connect(func() -> void:
			var i := botoes.find(b)
			if i >= 0:
				selecionar(i))

## Retorna true se o evento foi usado (navegação ou confirmação).
func tratar(event: InputEvent) -> bool:
	if botoes.is_empty():
		return false
	if event.is_action_pressed("ui_down"):
		selecionar((sel + 1) % botoes.size())
	elif event.is_action_pressed("ui_up"):
		selecionar((sel - 1 + botoes.size()) % botoes.size())
	elif event.is_action_pressed("ui_accept"):
		botoes[sel].clicado.emit()
	else:
		return false
	return true
