extends RefCounted
## Gera IDs, funcionários e a fila de visitantes de cada dia. Tudo vem de um RandomNumberGenerator
## (com semente), então um jogo pode ser reproduzido. Usado por GameState via preload.

const DADOS := preload("res://scripts/data/dados.gd")
## Letras sem I, O e Q, para não confundir com 1, 0 e O.
const LETRAS := "ABCDEFGHJKLMNPRSTUVWXYZ"
const DIGITOS := "0123456789"

# --- IDs: 1 letra + 3 dígitos + 2 letras (ex.: K482QX) ------------------------
static func _letra(rng: RandomNumberGenerator) -> String:
	return LETRAS[rng.randi_range(0, LETRAS.length() - 1)]

static func _digito(rng: RandomNumberGenerator) -> String:
	return DIGITOS[rng.randi_range(0, 9)]

static func gerar_id(rng: RandomNumberGenerator) -> String:
	return _letra(rng) + _digito(rng) + _digito(rng) + _digito(rng) + _letra(rng) + _letra(rng)

static func formato_id_valido(id: String) -> bool:
	if id.length() != 6:
		return false
	for i in 6:
		var c := id[i]
		var eh_digito := DIGITOS.contains(c)
		var eh_letra := c >= "A" and c <= "Z"
		if i >= 1 and i <= 3:
			if not eh_digito:
				return false
		elif not eh_letra:
			return false
	return true

## Cópia do cadastro base, com um ID único sorteado para cada funcionário.
static func gerar_funcionarios(rng: RandomNumberGenerator) -> Array:
	var r: Array = []
	var usados: Array = []
	for base in DADOS.FUNCIONARIOS_BASE:
		var f: Dictionary = (base as Dictionary).duplicate(true)
		var id := gerar_id(rng)
		while usados.has(id):
			id = gerar_id(rng)
		usados.append(id)
		f["id"] = id
		r.append(f)
	return r

# --- Datas --------------------------------------------------------------------
static func eh_bissexto(a: int) -> bool:
	return (a % 4 == 0 and a % 100 != 0) or a % 400 == 0

static func data_valida(texto: String) -> bool:
	var p := texto.split("/")
	if p.size() != 3 or not (p[0].is_valid_int() and p[1].is_valid_int() and p[2].is_valid_int()):
		return false
	var d := int(p[0])
	var m := int(p[1])
	var a := int(p[2])
	if a < 1 or m < 1 or m > 12 or d < 1:
		return false
	var dias := [31, 29 if eh_bissexto(a) else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	return d <= int(dias[m - 1])

## Uma data que não existe no calendário (31/04, 30/02, 29/02 em ano comum, mês 13...).
static func data_impossivel(rng: RandomNumberGenerator, nasc: String) -> String:
	var d := int(nasc.get_slice("/", 0))
	var m := int(nasc.get_slice("/", 1))
	var a := int(nasc.get_slice("/", 2))
	var cands: Array = []
	for mes in [4, 6, 9, 11]:
		cands.append("31/%02d/%04d" % [mes, a])
	cands.append("30/02/%04d" % a)
	cands.append("31/02/%04d" % a)
	cands.append("29/02/%04d" % a)  # só entra se o ano não for bissexto (filtrado abaixo)
	cands.append("%02d/13/%04d" % [d, a])
	cands.append("32/%02d/%04d" % [m, a])
	cands = cands.filter(func(c: String) -> bool: return not data_valida(c))
	return cands[rng.randi_range(0, cands.size() - 1)]

# --- Falhas ---------------------------------------------------------------------
## 70%: troca um único caractere (formato continua certo); 30%: quebra o formato.
static func mutar_id(rng: RandomNumberGenerator, id: String) -> String:
	var quebrar := rng.randf() < 0.3
	var novo := id
	while novo == id:
		var pos := rng.randi_range(0, 5)
		var eh_posicao_digito := pos >= 1 and pos <= 3
		var c: String
		if quebrar:
			c = _letra(rng) if eh_posicao_digito else _digito(rng)
		else:
			c = _digito(rng) if eh_posicao_digito else _letra(rng)
		novo = id.substr(0, pos) + c + id.substr(pos + 1)
	return novo

static func mutar_cargo(rng: RandomNumberGenerator, cargo: String) -> String:
	var cands: Array = (DADOS.CARGOS as Array).filter(func(c: String) -> bool: return c != cargo)
	return cands[rng.randi_range(0, cands.size() - 1)]

static func _dist_cor(a: String, b: String) -> float:
	var ca := Color(a)
	var cb := Color(b)
	return Vector3(ca.r - cb.r, ca.g - cb.g, ca.b - cb.b).length()

## Troca a cor do cabelo por uma bem diferente; careca ganha cabelo (senão a mudança não apareceria).
static func mutar_foto(rng: RandomNumberGenerator, foto: Dictionary) -> Dictionary:
	var f := foto.duplicate(true)
	var original: String = foto["cabelo"]
	var cores: Array = (DADOS.CABELOS as Array).filter(func(c: String) -> bool: return _dist_cor(c, original) > 0.35)
	f["cabelo"] = cores[rng.randi_range(0, cores.size() - 1)]
	var estilo_original: int = foto["estilo"]
	if estilo_original == 2 or rng.randf() < 0.5:
		var estilos: Array = [0, 1, 2].filter(func(e: int) -> bool: return e != estilo_original)
		f["estilo"] = estilos[rng.randi_range(0, estilos.size() - 1)]
	return f

# --- Fila do dia ------------------------------------------------------------------
static func _embaralhar(rng: RandomNumberGenerator, arr: Array) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp

static func _escolher(rng: RandomNumberGenerator, lista: Array) -> String:
	return lista[rng.randi_range(0, lista.size() - 1)]

## Define, logo no começo do dia: quem aparece, quem deve entrar e quais são as falhas de cada um.
static func gerar_dia(rng: RandomNumberGenerator, funcionarios: Array) -> Array:
	var regulares: Array = funcionarios.filter(func(f: Dictionary) -> bool: return f.get("regular", false))
	var pool: Array = funcionarios.filter(func(f: Dictionary) -> bool: return f.get("visita", true) and not f.get("regular", false))
	_embaralhar(rng, pool)
	var n := rng.randi_range(DADOS.ALEATORIAS_MIN, DADOS.ALEATORIAS_MAX)
	var escolhidos: Array = regulares + pool.slice(0, mini(n, pool.size()))

	var deve: Array = []
	for _i in escolhidos.size():
		deve.append(rng.randf() < DADOS.CHANCE_ENTRAR)
	# Todo dia tem pelo menos uma pessoa que entra e uma que não.
	if not deve.has(true):
		deve[rng.randi_range(0, deve.size() - 1)] = true
	if not deve.has(false):
		deve[rng.randi_range(0, deve.size() - 1)] = false

	var fila: Array = []
	for i in escolhidos.size():
		fila.append(_criar_visitante(rng, escolhidos[i], deve[i]))
	_embaralhar(rng, fila)
	return fila

static func _criar_visitante(rng: RandomNumberGenerator, f: Dictionary, deve: bool) -> Dictionary:
	var ident := {
		"nome": f["nome"], "id": f["id"], "cargo": f["cargo"], "nascimento": f["nascimento"],
		"foto": (f["foto"] as Dictionary).duplicate(true),
	}
	var falhas: Array = []
	if not deve:
		var tipos: Array = (DADOS.TIPOS_FALHA as Array).duplicate()
		_embaralhar(rng, tipos)
		var qtd := 2 if rng.randf() < DADOS.CHANCE_DUAS_FALHAS else 1
		falhas = tipos.slice(0, mini(qtd, tipos.size()))
		for t in falhas:
			match t:
				"id": ident["id"] = mutar_id(rng, f["id"])
				"nascimento": ident["nascimento"] = data_impossivel(rng, f["nascimento"])
				"cargo": ident["cargo"] = mutar_cargo(rng, f["cargo"])
				"foto": ident["foto"] = mutar_foto(rng, f["foto"])

	var nome: String = f["nome"]
	var falas: Array = f.get("falas", [])
	var fala := _escolher(rng, falas) if not falas.is_empty() else _escolher(rng, DADOS.FALAS_GENERICAS).replace("{nome}", nome)
	var se_liberar := _escolher(rng, DADOS.LIBERAR_CERTO if deve else DADOS.LIBERAR_ERRADO).replace("{nome}", nome)
	var se_negar := _escolher(rng, DADOS.NEGAR_ERRADO if deve else DADOS.NEGAR_CERTO).replace("{nome}", nome)
	return {
		"identidade": ident, "fala": fala, "deve_entrar": deve, "falhas": falhas,
		"estranho": (not deve) and rng.randf() < 0.3,
		"se_liberar": se_liberar, "se_negar": se_negar,
	}
