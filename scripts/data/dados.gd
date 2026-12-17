extends RefCounted
## Conteúdo do jogo. Edite aqui para criar novos casos.
## FUNCIONARIOS = banco de dados do computador. Cada visitante apresenta uma "identidade";
## ela pode bater com o banco ou conter divergências (foto, ID, cargo, nascimento).

const FUNCIONARIOS := [
	{"id": "F-0012", "nome": "Helena Prado", "cargo": "Arquivista", "nascimento": "06/02/1958", "foto": {"pele": "cfd6d6", "cabelo": "1a1a1a", "estilo": 1}},
	{"id": "F-0077", "nome": "Renato Alves", "cargo": "Analista de TI", "nascimento": "03/11/1991", "foto": {"pele": "c68a5e", "cabelo": "111111", "estilo": 0}},
	{"id": "F-0105", "nome": "Bruno Teixeira", "cargo": "Gerente de Operações", "nascimento": "09/07/1975", "foto": {"pele": "d9a37a", "cabelo": "7a7a7a", "estilo": 0}},
	{"id": "F-0150", "nome": "Sônia Reis", "cargo": "Recursos Humanos", "nascimento": "14/12/1982", "foto": {"pele": "b97a56", "cabelo": "5a1f14", "estilo": 1}},
	{"id": "F-0198", "nome": "Carlos Dias", "cargo": "Auxiliar de Logística", "nascimento": "22/08/1979", "foto": {"pele": "e0b48c", "cabelo": "6a6a6a", "estilo": 2}},
	{"id": "F-0231", "nome": "Marta Souza", "cargo": "Contadora", "nascimento": "12/05/1984", "foto": {"pele": "e0b48c", "cabelo": "3a2414", "estilo": 1}},
	{"id": "F-0310", "nome": "Ana Lima", "cargo": "Técnica de Manutenção", "nascimento": "30/01/1988", "foto": {"pele": "8a5a3c", "cabelo": "1a1008", "estilo": 1}},
	{"id": "F-0342", "nome": "Paulo Nunes", "cargo": "Analista Financeiro", "nascimento": "17/09/1993", "foto": {"pele": "f0c8a0", "cabelo": "b8892e", "estilo": 0}},
]

## Arquivos de texto do app Documentos (as fotos cadastrais são geradas a partir de FUNCIONARIOS).
const DOCUMENTOS := [
	{"nome": "procedimentos.txt", "conteudo": "PROCEDIMENTO DE ACESSO\n\nConfira foto, ID, cargo e data de nascimento da identidade com o cadastro.\nQualquer divergência: negar a entrada.\n\nFotos cadastrais ficam neste app. Comunicados do RH chegam por e-mail."},
	{"nome": "obituario.txt", "conteudo": "COMUNICADO INTERNO - 1987\n\nHelena Prado, arquivista (ID F-0012), faleceu em 14/03/1987 no subsolo do Arquivo.\n\nO acesso dela nunca foi cancelado no sistema. Motivo: desconhecido."},
	{"nome": "ronda.txt", "conteudo": "RELATÓRIO DE RONDA\n\nTurno anterior: luzes do 3º andar piscando. Barulho no Arquivo depois da meia-noite. Nenhuma pessoa registrada no local."},
]

## E-mails: aparecem na caixa de entrada a partir do dia indicado.
const EMAILS := [
	{"dia": 1, "de": "gerencia@empresa", "assunto": "Procedimento", "corpo": "Lembrete: confira foto, ID, cargo e nascimento de todos que chegarem. Divergência = negar."},
	{"dia": 1, "de": "diretoria@empresa", "assunto": "Auditoria", "corpo": "Marta Souza (F-0231) fará a auditoria noturna na Contabilidade. Liberar com identificação regular."},
	{"dia": 1, "de": "rh@empresa", "assunto": "Desligamento", "corpo": "Carlos Dias (F-0198) foi desligado hoje. O acesso ao prédio deve ser negado. Os dados dele ainda constam no cadastro."},
	{"dia": 2, "de": "manutencao@empresa", "assunto": "Visita tecnica", "corpo": "Ana Lima (F-0310) virá revisar o gerador do subsolo esta noite. Liberar com identificação regular."},
	{"dia": 2, "de": "(desconhecido)", "assunto": "(sem assunto)", "corpo": "Ela já esteve aí antes. Não abra a porta para quem pedir o Arquivo."},
]

## Visitantes por dia. "deve_entrar" é a resposta certa.
const DIAS := [
	[
		{
			"identidade": {"nome": "Marta Souza", "id": "F-0231", "cargo": "Contadora", "nascimento": "12/05/1984", "foto": {"pele": "e0b48c", "cabelo": "3a2414", "estilo": 1}},
			"fala": "Boa noite. Marta Souza, vim para a auditoria na Contabilidade.",
			"deve_entrar": true, "estranho": false,
			"se_liberar": "Ela agradece e segue pelo corredor. Os passos soam normais.",
			"se_negar": "Marta fica irritada e vai embora. Amanhã alguém vai reclamar de você.",
		},
		{
			"identidade": {"nome": "Renato Alves", "id": "F-0077", "cargo": "Analista de TI", "nascimento": "03/11/1990", "foto": {"pele": "c68a5e", "cabelo": "111111", "estilo": 0}},
			"fala": "Renato, da TI. Vim atualizar os servidores.",
			"deve_entrar": false, "estranho": false,
			"se_liberar": "Ele sobe assobiando. De manhã, metade dos servidores está sem dados.",
			"se_negar": "Ele diz que é um engano e vai embora sem pressa demais.",
		},
		{
			"identidade": {"nome": "Carlos Dias", "id": "F-0198", "cargo": "Auxiliar de Logística", "nascimento": "22/08/1979", "foto": {"pele": "e0b48c", "cabelo": "6a6a6a", "estilo": 2}},
			"fala": "Carlos, da Logística. Esqueci uma coisa na minha mesa. Rapidinho.",
			"deve_entrar": false, "estranho": false,
			"se_liberar": "Ele sobe. Uma hora depois o alarme do 3º andar dispara. Ninguém o viu sair.",
			"se_negar": "Ele reclama, mas aceita. 'Amanhã eu volto', diz.",
		},
	],
	[
		{
			"identidade": {"nome": "Ana Lima", "id": "F-0310", "cargo": "Técnica de Manutenção", "nascimento": "30/01/1988", "foto": {"pele": "8a5a3c", "cabelo": "1a1008", "estilo": 1}},
			"fala": "Ana Lima, manutenção. Vim ver o gerador.",
			"deve_entrar": true, "estranho": false,
			"se_liberar": "Ela desce para o subsolo. Volta pálida: 'Não vá lá embaixo hoje.'",
			"se_negar": "O gerador falha às três da manhã. O prédio inteiro fica no escuro.",
		},
		{
			"identidade": {"nome": "Paulo Nunes", "id": "F-0342", "cargo": "Analista Financeiro", "nascimento": "17/09/1993", "foto": {"pele": "f0c8a0", "cabelo": "2a1a10", "estilo": 0}},
			"fala": "Paulo, do Financeiro. Mudei o cabelo, eu sei, tá diferente.",
			"deve_entrar": false, "estranho": false,
			"se_liberar": "Ele passa sorrindo demais. Você nunca o vê sair.",
			"se_negar": "Ele sorri sem graça e vai embora, segurando o rosto com as mãos.",
		},
		{
			"identidade": {"nome": "Helena Prado", "id": "F-0012", "cargo": "Arquivista", "nascimento": "06/02/1958", "foto": {"pele": "cfd6d6", "cabelo": "1a1a1a", "estilo": 1}},
			"fala": "Vim buscar uma coisa no Arquivo. Estou esperando há muito tempo.",
			"deve_entrar": false, "estranho": true,
			"se_liberar": "A porta abre antes de você apertar o botão. Ela passa sem fazer barulho. O corredor esfria.",
			"se_negar": "Ela fica parada, olhando para você. Só vai embora quando a luz pisca.",
		},
		{
			"identidade": {"nome": "???", "id": "F-????", "cargo": "???", "nascimento": "??/??/????", "foto": {"vazio": true}},
			"fala": "Você sabe quem eu sou.",
			"deve_entrar": false, "estranho": true,
			"se_liberar": "A porta abre. A câmera não mostra ninguém entrando, mas a cadeira atrás de você range.",
			"se_negar": "A silhueta não se mexe. Você só nota que ela sumiu quando o monitor desliga e liga de novo.",
		},
	],
]
