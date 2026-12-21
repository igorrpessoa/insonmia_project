extends RefCounted
## APP REGISTRY: to create a new app, write its script (copy scripts/apps/app_template.gd)
## and add ONE entry to the list below. The icon shows up on the desktop by itself.
##
## Fields:
##   id      unique identifier (also the default icon name: res://art/icons/<id>.png)
##   name    text shown under the icon and in the window title bar
##   size    window size in pixels
##   script  content script (needs build(size); refresh() is optional)
##   color   color of the placeholder icon, only used while the PNG does not exist
##   icon    (optional) path of another PNG, if you do not want the default one
## The list order is the icon order. Icons that do not fit in a column go to the next one.

const APPS := [
	{
		"id": "employees", "icon": "res://art/app_employee.png", "name": "Funcionários", "size": Vector2(346, 124), "color": Color("3a7bd5"),
		"script": preload("res://scripts/apps/app_employees.gd"),
	},
	{
		"id": "documents", "icon": "res://art/app_documents.png", "name": "Documentos", "size": Vector2(320, 160), "color": Color("d5a53a"),
		"script": preload("res://scripts/apps/app_documents.gd"),
	},
	{
		"id": "email", "icon": "res://art/app_email.png", "name": "E-mail", "size": Vector2(320, 150), "color": Color("3ad57b"),
		"script": preload("res://scripts/apps/app_email.gd"),
	},
	{
		"id": "id_card", "icon": "res://art/app_id_card.png", "name": "Identidade", "size": Vector2(240, 92), "color": Color("d53a5a"),
		"script": preload("res://scripts/apps/app_id_card.gd"),
	},
]

static func find(app_id: String) -> Dictionary:
	for app in APPS:
		if app["id"] == app_id:
			return app
	return {}

static func icon_path(app: Dictionary) -> String:
	return app.get("icon", "res://art/icons/%s.png" % app["id"])
