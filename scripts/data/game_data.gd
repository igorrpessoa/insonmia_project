extends RefCounted
## Game content and configuration. Edit this file to tune days, chances, characters and texts.
## Code and keys are in English; everything the player reads (dialogue, e-mails, documents) is Portuguese.
## Employee IDs are NOT stored here: they are generated for every new game (see generator.gd).

# --- Day system ---------------------------------------------------------------
const TOTAL_DAYS := 4
const RANDOM_VISITORS_MIN := 2     # besides the regulars, 2 to 4 random people show up each day
const RANDOM_VISITORS_MAX := 4
const ENTRY_CHANCE := 0.5          # chance that each (non-threat) visitor's ID card is correct
const TWO_FLAWS_CHANCE := 0.3      # an incorrect ID card has 1 flaw (70%) or 2 (30%)
## Flaw types a forged ID can have. To disable one, remove it from the list.
## (The birth date is not on the ID card, so it cannot be a flaw: it only exists in the database.)
const FLAW_TYPES := ["id", "job_title", "photo"]

## Date shown on the computer on day 1 (DD/MM/YYYY). Every new day is the next calendar day.
const FIRST_DAY_DATE := "20/04/2001"

## Fixed parts of a day's queue, besides "queue_position" (which places a specific person).
## Each entry puts, at "position" (1 = first), some random visitor with an ID card who is not a
## threat and breaks no rule:
##   "valid": true  -> their ID card is correct (they must be let in);
##   "valid": false -> their ID card has exactly ONE flaw, picked from "flaws".
## Day 1: Guarda Mike first (his queue_position), then a correct ID, then an incorrect one.
const SCRIPTED_QUEUE := {
	1: [
		{"position": 2, "valid": true},
		{"position": 3, "valid": false, "flaws": ["id", "job_title"]},
	],
}

## Rules sent by e-mail. A visitor who breaks a rule that is active on the day must be DENIED,
## even when their ID card is correct. The e-mails that announce them are in EMAILS below.
##   blocked_person   "name" must be denied from "from_day" on (they always show up on "from_day").
##   only_job_titles  on "days", only people with one of "job_titles" may enter.
##   max_age          on "days", people older than "max_age" (on that day's date) may not enter.
## On each day, at least one person who breaks an active rule (if anyone does) has a correct ID,
## so the rule really has to be used.
const RULES := [
	{"type": "blocked_person", "name": "Bruno Miller", "from_day": 2},
	{"type": "only_job_titles", "days": [3], "job_titles": ["Analista de TI", "Estagiária de TI", "Técnico de Redes", "Engenheiro de Dados"]},
	{"type": "max_age", "days": [4], "max_age": 30},
]

# --- People ---------------------------------------------------------------------
## Fields of each person:
##   name        display name
##   job_title, birth_date, photo {skin, hair, style}
##               their record in the employee database. A person WITHOUT these three fields has
##               no ID card and is not in the database: they only talk, then leave (no decision).
##   regular     true -> shows up every day
##   threat      true -> when this person shows up, their ID ALWAYS has an incorrect field
##   can_visit   false -> listed in the database but never shows up at the booth
##   queue_position  optional {day: position}: where this person must stand in that day's queue
##               (1 = first, 3 = third...). Days that are not listed keep the random order. A position
##               past the end of the queue means "last". If two people want the same spot, the one
##               listed first here keeps it and the other takes the nearest free spot.
##               e.g. {1: 1, 2: 1, 4: 3} = first on days 1 and 2, third on day 4, random on day 3.
##   sprite      optional path of the character's art (e.g. "res://art/guard.png"), drawn in the booth
##               window. Without it, a generic silhouette is drawn. The booth window is 250x180 px.
##   lines       dialogue by day: {"day_1": "...", "day_3": "..."}. A person with a line for a day
##               ALWAYS shows up that day (besides the regulars and the random people) and says it.
##               On days without a line (or with no "lines" at all) they use GENERIC_LINES, if they
##               show up. Each line break inside a string starts a new sentence in the text box.
## photo.style: 0 short hair, 1 long hair, 2 bald.
const PEOPLE := [
	{"name": "Guarda Mike", "regular": true, "threat": false, "queue_position": {1: 1, 2: 1, 3: 1, 4: 1}, "sprite": "res://art/guard.png",
		"lines": {"day_1": "Boa noite! Então você que é o novo guarda do turno da noite?
		Meu nome é Mike, muito prazer!
		O trabalho aqui é tranquilo. Confira os dados dos funcionários e aprove a entrada deles caso esteja tudo certo.
		Se não, negue e mande-os embora. Mas fique esperto, tem muita gente tentando entrar aqui sem as credenciais corretas.
		Você pode conferir os dados usando o computador. Ali temos as informações de todos os funcionários.
		Não tem muita gente passando por aqui por que é o turno da noite, então fique tranquilo.
		Tenho certeza que você vai se dar bem. Nos falamos mais tarde.",
		"day_2": "Fala garoto.
		Você ouviu aqueles barulhos ontem? Eu jurava ter ouvido um estrondo vindo do prédio principal.
		Eu até hoje não sei o que esse pessoal faz tanto lá dentro durante a noite.
		Mas não sou pago pra isso não é mesmo?
		Continue o bom trabalho! Nos vemos depois.",
		"day_3": "Boa noite. Desculpe o desanimo, mas não dormi nada esta noite.
		Eu estou tendo esses pesadelos esquisitos. Pessoas morrendo, gente gritando.
		Parece que a cada dia que venho pra cá eles pioram. Eu preciso arrumar outro emprego.
		Espero que esteja bem garoto. Acho que vocês jovens são mais resistentes a esse tipo de coisa.
		Vou te dar uma dica. Não fique aqui até mais tarde. Coisas esquisitas costumam acontecer.
		Espero te ajudar. Nos vemos amanhã.",
		"day_4": "Fuja. Fuja. Fuja. Fuja.
		A sua hora logo vai chegar.
		Não consigo mais. Não vou conseguir.
		Você tem que nos salvar!
		Por favor..."}},
	{"name": "Ethan Walker", "job_title": "Analista de TI", "birth_date": "03/11/1971", "photo": {"skin": "c68a5e", "hair": "111111", "style": 0}, "regular": true, "threat": false, "sprite": "res://art/ethan.png",
		"lines": {"day_1": "Fala chefia. Vim atualizar os servidores.
		Você é novo por aqui? O outro guarda já me conhecia. Ele não era de falar muito.
		Enfim, bem vindo!",
		"day_2": "Boa noite! Os servidores cairam, DE NOVO.
		Sabe como é né, eles não vivem sem mim!",
		"day_3": "Fala amigão!
		Ouviu os rumores? Dizem que CEO enlouqueceu e se suicidou ontem.
		Esse prédio me dá arrepios, mas trabalho é trabalho não é mesmo.",
		"day_4": "Opa boa noite.
		Vim pro meu último dia. Consegui um emprego em outra empresa! Eles pagam menos, mas pelo menos é de dia.
		Eu confesso que não aguentava mais trabalhar aqui.
		Quer uma dica? Saia enquanto é tempo. Já vi muita gente ter um fim trágico por esses corredores."}},
	{"name": "Olivia Smith", "job_title": "Auxiliar de Logística", "birth_date": "22/08/1959", "photo": {"skin": "e0b48c", "hair": "9a9a9a", "style": 2}, "regular": true, "threat": false,
		"lines": {"day_1": "Olá boa noite! Eu sou a Olivia, muito prazer!
		Esqueci uma pasta com uns documentos importantes na minha mesa.
		Tem como liberar pra mim?",
		"day_2": "Boa noite. Eu de novo!
		Me chamaram pra resolver os problemas com uma carga. Muito estranho, nunca tinham me chamado tão tarde assim."}},
	{"name": "Ana Williams", "job_title": "Técnica de Manutenção", "birth_date": "29/02/1968", "photo": {"skin": "8a5a3c", "hair": "111111", "style": 1},
	"lines": {"day_2": "Por favor me deixe entrar.
	Eu não tenho documentos aqui mas eu preciso entrar. Você precisa confiar em mim!
	A vida de muitas pessoas dependem disso!"}
	 },
	{"name": "Paul Jackson", "job_title": "Analista Financeiro", "birth_date": "17/09/1973", "photo": {"skin": "f0c8a0", "hair": "d9b36a", "style": 0},
	"threat": true, "sprite": "res://art/paul.png", "lines": {"day_1": "Olá, boa noite.
	Eu fui chamado de última hora.",
	"day_2": "Deixe me entrar. Eu preciso entrar.",
	"day_3": "Eu estou aqui pra te ajudar. Você não vê isso?",
	"day_4": "HA HA HA HA HA HA HA"}},
	{"name": "Bruno Miller", "job_title": "Gerente de Operações", "birth_date": "09/07/1955", "photo": {"skin": "d9a37a", "hair": "9a9a9a", "style": 0}},
	{"name": "Sonia Stone", "job_title": "Recursos Humanos", "birth_date": "14/12/1962", "photo": {"skin": "b97a56", "hair": "8a3a1a", "style": 1}},
	{"name": "Leticia Cox", "job_title": "Analista de Compras", "birth_date": "03/03/1976", "photo": {"skin": "f0c8a0", "hair": "b02a1a", "style": 1}},
	{"name": "Anderson Ray", "job_title": "Almoxarife", "birth_date": "25/10/1949", "photo": {"skin": "c68a5e", "hair": "9a9a9a", "style": 2}},
	{"name": "Camila Goodman", "job_title": "Advogada", "birth_date": "18/06/1970", "photo": {"skin": "d9a37a", "hair": "5a3418", "style": 1}},
	{"name": "Giorgio Giovana", "job_title": "Reparos Gerais", "birth_date": "16/04/1965", "photo": {"skin": "8a5a3c", "hair": "111111", "style": 0},
	"lines": {"day_1": "Olá boa noite. Estou aqui para fazer alguns reparos noturnos. Prometo que consigo consertar qualquer coisa!"}},
	{"name": "Vera Lacerda", "job_title": "Assistente Adm.", "birth_date": "30/09/1952", "photo": {"skin": "e0b48c", "hair": "e8e8e8", "style": 1}},
	{"name": "Heitor Gomes", "job_title": "Engenheiro de Dados", "birth_date": "11/04/1978", "photo": {"skin": "c68a5e", "hair": "5a3418", "style": 0}},
	{"name": "Júlia Matos", "job_title": "Estagiária de TI", "birth_date": "21/07/1981", "photo": {"skin": "f0c8a0", "hair": "8a3a1a", "style": 1}},
	{"name": "Dênis Farias", "job_title": "Técnico de Redes", "birth_date": "02/12/1967", "photo": {"skin": "8a5a3c", "hair": "111111", "style": 2}},
	{"name": "Helena Prado", "job_title": "Arquivista", "birth_date": "06/02/1938", "photo": {"skin": "cfd6d6", "hair": "111111", "style": 1}, "can_visit": false},
]

## Job titles available when a flaw swaps someone's job title.
const JOB_TITLES := [
	"Contadora", "Analista de TI", "Auxiliar de Logística", "Técnica de Manutenção", "Analista Financeiro",
	"Gerente de Operações", "Recursos Humanos", "Analista de Compras", "Almoxarife", "Advogada",
	"Vigilante Noturno", "Assistente Adm.", "Engenheiro de Dados", "Estagiária de TI", "Técnico de Redes",
	"Arquivista", "Reparos Gerais",
]

## Clearly different hair colors (used by the "photo" flaw).
const HAIR_COLORS := ["111111", "5a3418", "8a3a1a", "d9b36a", "9a9a9a", "b02a1a", "e8e8e8"]

# --- Texts ------------------------------------------------------------------------
## Dialogue for people without their own lines. {name} is replaced by the person's name.
const GENERIC_LINES := [
	"Boa noite. {name}, vim fazer hora extra.",
	"{name}. Esqueci uns documentos na minha mesa.",
	"Sou {name}. Pode me deixar subir? Estou atrasado.",
	"{name}, turno da madrugada.",
	"Boa noite, seu guarda. {name}, a caminho do trabalho.",
	"{name} aqui. Só vou pegar uma coisa e já saio.",
]

# --- Documents and e-mails ----------------------------------------------------------
## Text files shown in the Documents app (photos are generated from the employee database).
## "password" (optional): 5 digits. The file stays locked until the player types it in the app;
## once opened it stays open until the end of the game.
const DOCUMENTS := [
	{"name": "procedimentos.txt", "content": "PROCEDIMENTO DE ACESSO\n\nConfira ID, cargo e foto com o cadastro.\n\nID: 1 letra + 3 números + 2 letras (ex.: K482QX).\n\nQualquer divergência: negar."},
	{"name": "obituario.txt", "content": "COMUNICADO INTERNO - 1987\n\nHelena Prado, arquivista, faleceu em 14/03/1987 no subsolo do Arquivo.\n\nO acesso dela nunca foi cancelado no sistema. Motivo: desconhecido."},
	{"name": "ronda.txt", "content": "RELATÓRIO DE RONDA\n\nTurno anterior: luzes do 3º andar piscando. Barulho no Arquivo depois da meia-noite. Nenhuma pessoa registrada no local."},
	{"name": "confidencial.txt", "password": "14387", "content": "[ESCREVA AQUI O CONTEÚDO DO ARQUIVO CONFIDENCIAL]"},
]

## E-mails appear in the inbox from the given day on. The inbox shows the last ones of this list first.
## The e-mails about RULES (see the top of this file) are the last of their day, so they show on top.
const EMAILS := [
	{"day": 1, "from": "rh@bti.com", "subject": "Bem vindo!", "body": "Bem vindo Patrick! Temos o orgulho de ter você no nosso time! Estamos muito felizes com a sua chegada e esperamos que você se saia super bem. Tenha um ótimo dia. :)"},
	{"day": 1, "from": "gerencia@bti.com", "subject": "Procedimento", "body": "Confira a identidade de todos que chegarem: ID e cargo. Qualquer divergência entre os dados, negue a entrada. Fique de olho nos emails, podem conter informações importantes sobre a entrada de alguns funcionários. Atenciosamente."},
	{"day": 1, "from": "ti@bti.com", "subject": "Novo cadastro", "body": "O cadastro foi atualizado. Os IDs agora seguem o padrão letra + 3 números + 2 letras, como K482QX. Qualquer outro formato é inválido."},
	{"day": 2, "from": "seguranca@bti.com", "subject": "Alerta", "body": "Houve tentativas de entrada com documentos adulterados: IDs alterados e cargos trocados."},
	{"day": 2, "from": "(desconhecido)", "subject": "(sem assunto)", "body": "Deixe-a entrar. Talvez ela seja a nossa única esperança."},
	{"day": 2, "from": "rh@bti.com", "subject": "Desligamento", "body": "Informamos que Bruno Miller (Gerente de Operações) não faz mais parte da empresa. O cadastro dele ainda aparece no sistema, mas o acesso foi revogado. Se ele aparecer na guarita, negue a entrada, mesmo que a identidade esteja correta."},
	{"day": 2, "from": "(desconhecido)", "subject": "(sem assunto)", "body": "Eles sabem quando você erra."},
	{"day": 3, "from": "gerencia@bti.com", "subject": "Acesso restrito", "body": "Por ordem da diretoria, hoje somente o pessoal de TI pode entrar no prédio: Analista de TI, Estagiária de TI, Técnico de Redes e Engenheiro de Dados. Qualquer outro cargo deve ser barrado, mesmo com a identidade correta."},
	{"day": 4, "from": "gerencia@bti.com", "subject": "Tudo normal", "body": "A situação foi normalizada e a restrição de ontem não vale mais. Porém, a partir de hoje, ninguém com mais de 30 anos pode entrar no prédio. Confira a data de nascimento no cadastro. O desligamento de Bruno Miller continua valendo."},
]
