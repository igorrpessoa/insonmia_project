extends RefCounted
## Conteúdo e configuração do jogo. Edite aqui para ajustar dias, chances e textos.
## Os IDs dos funcionários NÃO ficam aqui: são sorteados a cada jogo novo (ver gerador.gd).

# --- Sistema de dias --------------------------------------------------------
const DIAS_TOTAL := 4
const ALEATORIAS_MIN := 2          # além dos 3 "regulares", entram de 2 a 4 pessoas sorteadas por dia
const ALEATORIAS_MAX := 4
const CHANCE_ENTRAR := 0.5         # chance de cada pessoa do dia dever entrar
const CHANCE_DUAS_FALHAS := 0.3    # quem não deve entrar tem 1 falha (70%) ou 2 (30%)
## Tipos de falha possíveis. Para desligar um tipo, é só removê-lo da lista.
const TIPOS_FALHA := ["id", "nascimento", "cargo", "foto"]

# --- Funcionários (cadastro) ------------------------------------------------
## "regular": true  -> aparece todos os dias (os 3 regulares).
## "visita": false  -> consta no cadastro, mas nunca aparece na guarita.
## "falas": falas próprias; sem elas, usa FALAS_GENERICAS.
const FUNCIONARIOS_BASE := [
	{"nome": "Guarda John", "regular": true, "ameaca": false,
		"falas": ["Boa noite garoto.
		Bem vindo a guarita da UBI. Relaxa, o trabalho é uma moleza.
		Aqui o trabalho é fácil!
		Confira os dados dos funcionários e aprove a entrada deles caso esteja tudo certo.
		Se não, negue e mande os embora. Mas fique esperto, tem muita gente que tenta entrar aqui sem a credenciais corretas.
		Você pode conferir os dados usando o computador. Ali temos as informações de todos os funcionários.
		A gente não costuma ter muita gente passando por aqui por que é o turno da noite, então fique tranquilo.
		Tenho certeza que você vai se dar bem. Nos falamos mais tarde.",
		"Fala garoto.
		Você ouviu aqueles barulhos ontem? Eu jurava ter ouvido um estrondo vindo do prédio principal.
		Eu até hoje não sei o que esse pessoal faz tanto lá dentro durante a noite.
		Mas não sou pago pra isso não é mesmo?
		Continue o bom trabalho! Nos vemos depois.",
		"Boa noite. Desculpe o desanimo, mas não dormi nada esta noite.
		Eu estou tendo esses pesadelos esquisitos. Pessoas morrendo, gente gritando.
		Parece que a cada dia que venho pra cá eles pioram. Eu preciso arrumar outro emprego.
		Espero que esteja bem garoto. Acho que vocês jovens são mais resistentes a esse tipo de coisa.
		Vou te dar uma dica. Não fique aqui até mais tarde. Coisas esquisitas costumam acontecer.
		Espero te ajudar. Nos vemos amanhã.",
		"Fuja. Fuja. Fuja. Fuja.
		A sua hora logo vai chegar.
		Não consigo mais. Não vou conseguir.
		Você tem que nos salvar!
		Por favor..."]},
	{"nome": "Ethan Walker", "cargo": "Analista de TI", "nascimento": "03/11/1991", "foto": {"pele": "c68a5e", "cabelo": "111111", "estilo": 0}, "regular": true, "ameaca": false,
		"falas": ["Fala chefia. Vim atualizar os servidores.
		Você é novo por aqui? O outro cara já me conhecia. Era gente boa, mas meio esquisito.
		Não foi por nada que acabou daquele jeito.", 
		"Boa noite! Os servidores cairam, DE NOVO.
		Sabe como é né, eles não vivem sem mim!",
		"Fala amigão!
		Ouviu os rumores? Dizem que CEO enlouqueceu e se suicidou ontem.
		Esse prédio me dá arrepios, mas trabalho é trabalho não é mesmo.",
		"Opa boa noite.
		Vim pro meu último dia. Consegui um emprego em outra empresa! Eles pagam menos, mas pelo menos é de dia.
		Eu confesso que não aguentava mais trabalhar aqui.
		Quer uma dica? Saia enquanto é tempo. Já vi muita gente ter um fim trágico por esses corredores."]},
	{"nome": "Olivia Smith", "cargo": "Auxiliar de Logística", "nascimento": "22/08/1979", "foto": {"pele": "e0b48c", "cabelo": "9a9a9a", "estilo": 2}, "regular": true, "ameaca": false,
		"falas": ["Olá boa noite! Eu sou a Olivia, muito prazer! 
		Esqueci uma pasta com uns documentos importantes na minha mesa.
		Tem como liberar pra mim?", 
		"Boa noite. Eu de novo!
		Me chamaram pra resolver os problemas com uma carga. Muito estranho, nunca tinham me chamado tão tarde assim."]},
	{"nome": "Ana Williams", "cargo": "Técnica de Manutenção", "nascimento": "29/02/1988", "foto": {"pele": "8a5a3c", "cabelo": "111111", "estilo": 1}},
	{"nome": "Paul Jackson", "cargo": "Analista Financeiro", "nascimento": "17/09/1993", "foto": {"pele": "f0c8a0", "cabelo": "d9b36a", "estilo": 0},
	"ameaca": true, "falas":["Olá, boa noite.
	Eu fui chamado de última hora.","Deixe me entrar. Eu preciso entrar.",
	"Eu estou aqui pra te ajudar. Você não vê isso?",
	"HA HA HA HA HA HA HA"]},
	{"nome": "Bruno Miller", "cargo": "Gerente de Operações", "nascimento": "09/07/1975", "foto": {"pele": "d9a37a", "cabelo": "9a9a9a", "estilo": 0}},
	{"nome": "Sonia Stone", "cargo": "Recursos Humanos", "nascimento": "14/12/1982", "foto": {"pele": "b97a56", "cabelo": "8a3a1a", "estilo": 1}},
	{"nome": "Leticia Cox", "cargo": "Analista de Compras", "nascimento": "03/03/1996", "foto": {"pele": "f0c8a0", "cabelo": "b02a1a", "estilo": 1}},
	{"nome": "Anderson Ray", "cargo": "Almoxarife", "nascimento": "25/10/1969", "foto": {"pele": "c68a5e", "cabelo": "9a9a9a", "estilo": 2}},
	{"nome": "Camila Goodman", "cargo": "Advogada", "nascimento": "18/06/1990", "foto": {"pele": "d9a37a", "cabelo": "5a3418", "estilo": 1}},
	{"nome": "Giorgio Giovana", "cargo": "Reparos Gerais", "nascimento": "16/04/1985", "foto": {"pele": "8a5a3c", "cabelo": "111111", "estilo": 0},
	"falas": ["Olá boa noite. Estou aqui para fazer alguns reparos noturnos. Prometo que consigo consertar qualquer coisa!"]},
	{"nome": "Vera Lacerda", "cargo": "Assistente Adm.", "nascimento": "30/09/1972", "foto": {"pele": "e0b48c", "cabelo": "e8e8e8", "estilo": 1}},
	{"nome": "Heitor Gomes", "cargo": "Engenheiro de Dados", "nascimento": "11/04/1998", "foto": {"pele": "c68a5e", "cabelo": "5a3418", "estilo": 0}},
	{"nome": "Júlia Matos", "cargo": "Estagiária de TI", "nascimento": "21/07/2001", "foto": {"pele": "f0c8a0", "cabelo": "8a3a1a", "estilo": 1}},
	{"nome": "Dênis Farias", "cargo": "Técnico de Redes", "nascimento": "02/12/1987", "foto": {"pele": "8a5a3c", "cabelo": "111111", "estilo": 2}},
	{"nome": "Helena Prado", "cargo": "Arquivista", "nascimento": "06/02/1958", "foto": {"pele": "cfd6d6", "cabelo": "111111", "estilo": 1}, "visita": false},
]

## Cargos possíveis (usados para trocar o cargo de quem tem a falha "cargo").
const CARGOS := [
	"Contadora", "Analista de TI", "Auxiliar de Logística", "Técnica de Manutenção", "Analista Financeiro",
	"Gerente de Operações", "Recursos Humanos", "Analista de Compras", "Almoxarife", "Advogada",
	"Vigilante Noturno", "Assistente Adm.", "Engenheiro de Dados", "Estagiária de TI", "Técnico de Redes", "Arquivista",
]

## Cores de cabelo bem distintas entre si (usadas na falha "foto").
const CABELOS := ["111111", "5a3418", "8a3a1a", "d9b36a", "9a9a9a", "b02a1a", "e8e8e8"]

# --- Textos -----------------------------------------------------------------
const FALAS_GENERICAS := [
	"Boa noite. {nome}, vim fazer hora extra.",
	"{nome}. Esqueci uns documentos na minha mesa.",
	"Sou {nome}. Pode me deixar subir? Estou atrasado.",
	"{nome}, turno da madrugada.",
	"Boa noite, seu guarda. {nome}, a caminho do trabalho.",
	"{nome} aqui. Só vou pegar uma coisa e já saio.",
]

## Consequências da decisão. {nome} vira o nome da pessoa.
const LIBERAR_CERTO := [
	"{nome} agradece e segue pelo corredor. Os passos soam normais.",
	"{nome} passa pela porta e some no elevador. Nada acontece.",
	"{nome} acena de leve e sobe as escadas.",
]
const NEGAR_ERRADO := [
	"{nome} reclama e vai embora. Amanhã alguém vai reclamar de você.",
	"{nome} diz que vai falar com a gerência e sai sem se despedir.",
]
const LIBERAR_ERRADO := [
	"{nome} sobe. Uma hora depois o alarme de um andar dispara. Ninguém viu quem saiu.",
	"A porta fecha atrás de {nome}. A câmera do corredor mostra só o corredor vazio.",
	"{nome} passa sem fazer barulho. O corredor esfria.",
	"Você aperta o botão. A cadeira atrás de você range.",
]
const NEGAR_CERTO := [
	"{nome} hesita e vai embora, sem pressa demais.",
	"{nome} fica parado, olhando para você. Só vai embora quando a luz pisca.",
	"A silhueta de {nome} só some quando o monitor desliga e liga de novo.",
]

# --- Documentos e e-mails ----------------------------------------------------
const DOCUMENTOS := [
	{"nome": "procedimentos.txt", "conteudo": "PROCEDIMENTO DE ACESSO\n\nConfira ID, cargo, nascimento e foto com o cadastro.\n\nID: 1 letra + 3 números + 2 letras (ex.: K482QX).\nData impossível = documento falso.\n\nQualquer divergência: negar."},
	{"nome": "obituario.txt", "conteudo": "COMUNICADO INTERNO - 1987\n\nHelena Prado, arquivista, faleceu em 14/03/1987 no subsolo do Arquivo.\n\nO acesso dela nunca foi cancelado no sistema. Motivo: desconhecido."},
	{"nome": "ronda.txt", "conteudo": "RELATÓRIO DE RONDA\n\nTurno anterior: luzes do 3º andar piscando. Barulho no Arquivo depois da meia-noite. Nenhuma pessoa registrada no local."},
]

## E-mails: aparecem na caixa de entrada a partir do dia indicado.
const EMAILS := [
	{"dia": 1, "de": "gerencia@empresa", "assunto": "Procedimento", "corpo": "Confira a identidade de todos que chegarem: ID, cargo, data de nascimento e foto. Qualquer divergência com o cadastro: negar a entrada."},
	{"dia": 1, "de": "ti@empresa", "assunto": "Novo cadastro", "corpo": "O cadastro foi atualizado. Os IDs agora seguem o padrão letra + 3 números + 2 letras, como K482QX. Qualquer outro formato é inválido."},
	{"dia": 2, "de": "seguranca@empresa", "assunto": "Alerta", "corpo": "Houve tentativas de entrada com documentos adulterados: datas impossíveis, como 31/04 ou 29/02 em ano comum, e cargos trocados."},
	{"dia": 2, "de": "(desconhecido)", "assunto": "(sem assunto)", "corpo": "Ela já esteve aí antes. Não abra a porta para quem pedir o Arquivo."},
	{"dia": 3, "de": "gerencia@empresa", "assunto": "Último dia", "corpo": "Deve passar mais gente que o normal. Não relaxe com os rostos conhecidos: até eles podem chegar com documentos errados."},
	{"dia": 3, "de": "(desconhecido)", "assunto": "(sem assunto)", "corpo": "Eles sabem quando você erra."},
]
