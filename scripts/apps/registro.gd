extends RefCounted
## REGISTRO DE APPS: para criar um app novo, crie o script (copie scripts/apps/app_modelo.gd)
## e adicione UMA entrada na lista abaixo. O ícone aparece sozinho na área de trabalho.
##
## Campos:
##   id      identificador único (também é o nome do ícone: res://art/icons/<id>.png)
##   nome    texto do ícone e da barra de título da janela
##   tam     tamanho da janela em pixels
##   script  script do conteúdo (precisa ter construir(tam); atualizar() é opcional)
##   cor     cor do ícone provisório, usada só se ainda não existir o PNG
##   icone   (opcional) caminho de outro PNG, se não quiser o padrão
## A ordem da lista é a ordem dos ícones. Se não couberem numa coluna, passam para a próxima.

const APPS := [
	{
		"id": "funcionarios", "icone": "res://art/app_employee.png", "nome": "Funcionários", "tam": Vector2(280, 124), "cor": Color("3a7bd5"),
		"script": preload("res://scripts/apps/app_funcionarios.gd"),
	},
	{
		"id": "documentos", "icone": "res://art/app_documents.png", "nome": "Documentos", "tam": Vector2(258, 140), "cor": Color("d5a53a"),
		"script": preload("res://scripts/apps/app_documentos.gd"),
	},
	{
		"id": "email", "icone": "res://art/app_email.png", "nome": "E-mail", "tam": Vector2(258, 124), "cor": Color("3ad57b"),
		"script": preload("res://scripts/apps/app_email.gd"),
	},
	{
		"id": "identidade", "icone": "res://art/app_id_card.png", "nome": "Identidade", "tam": Vector2(200, 88), "cor": Color("d53a5a"),
		"script": preload("res://scripts/apps/app_identidade.gd"),
	},
]

static func buscar(id: String) -> Dictionary:
	for a in APPS:
		if a["id"] == id:
			return a
	return {}

static func caminho_icone(app: Dictionary) -> String:
	return app.get("icone", "res://art/icons/%s.png" % app["id"])
