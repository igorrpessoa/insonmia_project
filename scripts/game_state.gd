extends Node
## Autoload "GameState": dia, fila de visitantes, visitante atual, e-mails lidos e placar.

signal visitante_chegou(visitante: Dictionary)
signal decisao_registrada(liberou: bool, correta: bool)
signal fila_vazia

const DADOS := preload("res://scripts/data/dados.gd")
const GERADOR := preload("res://scripts/gerador.gd")

var dia := 1
var fila: Array = []
var atual: Dictionary = {}
var numero_visitante := 0
var aguardando_decisao := false
var acertos := 0
var erros := 0
var acertos_dia := 0
var erros_dia := 0
## Cadastro de funcionários do jogo atual (com IDs sorteados) e a fila definida para o dia.
var funcionarios: Array = []
var visitantes_do_dia: Array = []
var semente := 0
var rng := RandomNumberGenerator.new()
var _emails_lidos: Array = []

func _ready() -> void:
	reiniciar()

## Zera tudo para um jogo novo (chamado pelo menu). Sorteia os IDs do cadastro.
## Passe uma semente para reproduzir um jogo; sem ela, sorteia uma nova.
func reiniciar(nova_semente := 0) -> void:
	dia = 1
	fila = []
	atual = {}
	visitantes_do_dia = []
	numero_visitante = 0
	aguardando_decisao = false
	acertos = 0
	erros = 0
	acertos_dia = 0
	erros_dia = 0
	_emails_lidos.clear()
	if nova_semente == 0:
		rng.randomize()
	else:
		rng.seed = nova_semente
	semente = rng.seed
	funcionarios = GERADOR.gerar_funcionarios(rng)

## Define a fila do dia por inteiro (quem vem, quem deve entrar e as falhas) e chama o primeiro.
func iniciar_dia() -> void:
	visitantes_do_dia = GERADOR.gerar_dia(rng, funcionarios)
	fila = visitantes_do_dia.duplicate(true)
	acertos_dia = 0
	erros_dia = 0
	atual = {}
	if OS.is_debug_build():
		_imprimir_fila()
	chamar_proximo()

func _imprimir_fila() -> void:
	print("--- Dia %d (semente %d) ---" % [dia, semente])
	for v in visitantes_do_dia:
		print("  %s | %s | falhas: %s" % [v["identidade"]["nome"], "ENTRA" if v["deve_entrar"] else "NEGAR", v["falhas"]])

func tem_proximo_dia() -> bool:
	return dia < DADOS.DIAS_TOTAL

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
		acertos_dia += 1
	else:
		erros += 1
		erros_dia += 1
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
