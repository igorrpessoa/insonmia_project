extends Node
## Autoload "GameState": dia, fila de visitantes, visitante atual, e-mails lidos e placar.

signal visitante_chegou(visitante: Dictionary)
signal decisao_registrada(liberou: bool, correta: bool)
signal fila_vazia

const DADOS := preload("res://scripts/data/dados.gd")

var dia := 1
var fila: Array = []
var atual: Dictionary = {}
var numero_visitante := 0
var aguardando_decisao := false
var acertos := 0
var erros := 0
var _emails_lidos: Array = []

func iniciar_dia() -> void:
	fila = (DADOS.DIAS[dia - 1] as Array).duplicate(true)
	atual = {}
	chamar_proximo()

func tem_proximo_dia() -> bool:
	return dia < DADOS.DIAS.size()

func proximo_dia() -> void:
	dia += 1

func chamar_proximo() -> void:
	if fila.is_empty():
		atual = {}
		aguardando_decisao = false
		fila_vazia.emit()
		return
	atual = fila.pop_front()
	numero_visitante += 1
	aguardando_decisao = true
	visitante_chegou.emit(atual)

func decidir(liberar: bool) -> void:
	if not aguardando_decisao or atual.is_empty():
		return
	aguardando_decisao = false
	var correta: bool = liberar == atual["deve_entrar"]
	if correta:
		acertos += 1
	else:
		erros += 1
	decisao_registrada.emit(liberar, correta)

## Índices dos e-mails já recebidos (do mais novo para o mais antigo).
func emails_visiveis() -> Array:
	var r: Array = []
	for i in range(DADOS.EMAILS.size() - 1, -1, -1):
		if DADOS.EMAILS[i]["dia"] <= dia:
			r.append(i)
	return r

func email_lido(i: int) -> bool:
	return _emails_lidos.has(i)

func ler_email(i: int) -> void:
	if not _emails_lidos.has(i):
		_emails_lidos.append(i)

func novos_emails() -> int:
	var n := 0
	for i in emails_visiveis():
		if not email_lido(i):
			n += 1
	return n
