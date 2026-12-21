class_name AppEmployees
extends Control
## Employees app: table with ID, name, job title and birth date (the database).

const FILTER_HEIGHT := 18
## Minimum width of each column: ID, name, job title, birth date. The job title column stretches.
const COLUMN_WIDTHS := [46, 90, 126, 64]
const COLUMN_TITLES := ["ID", "Nome", "Cargo", "Nasc."]

var _filter_field: LineEdit
var _tree: Tree
var _sorted_employees: Array = []

func build(window_size: Vector2) -> void:
	size = window_size
	_sorted_employees = GameState.employees.duplicate()
	_sorted_employees.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["name"] < b["name"])

	_filter_field = LineEdit.new()
	_filter_field.placeholder_text = "Filtrar..."
	# Full width at the top.
	_filter_field.offset_left = 2
	_filter_field.offset_top = 2
	_filter_field.offset_bottom = 2 + FILTER_HEIGHT
	_filter_field.set_anchor_and_offset(SIDE_RIGHT, 1.0, -2.0)
	_filter_field.text_changed.connect(_fill_table)
	add_child(_filter_field)

	_tree = Tree.new()
	# Fills the rest of the window; the job title column takes the extra width.
	_tree.offset_top = FILTER_HEIGHT + 6
	_tree.set_anchor_and_offset(SIDE_RIGHT, 1.0, 0.0)
	_tree.set_anchor_and_offset(SIDE_BOTTOM, 1.0, 0.0)
	_tree.columns = COLUMN_TITLES.size()
	_tree.column_titles_visible = true
	_tree.hide_root = true
	_tree.select_mode = Tree.SELECT_ROW
	_tree.add_theme_constant_override("item_margin", 0)
	_tree.add_theme_constant_override("inner_item_margin_left", 1)
	_tree.add_theme_constant_override("inner_item_margin_right", 1)
	_tree.add_theme_constant_override("h_separation", 2)
	for column in COLUMN_TITLES.size():
		_tree.set_column_title(column, COLUMN_TITLES[column])
		_tree.set_column_custom_minimum_width(column, COLUMN_WIDTHS[column])
		_tree.set_column_expand(column, column == 2)
	add_child(_tree)
	_fill_table("")

func _fill_table(filter_text: String) -> void:
	_tree.clear()
	var root := _tree.create_item()
	var filter := filter_text.strip_edges().to_lower()
	for employee in _sorted_employees:
		var cells := [employee["id"], employee["name"], employee["job_title"], employee["birth_date"]]
		var matches := filter.is_empty()
		for cell in cells:
			if (cell as String).to_lower().contains(filter):
				matches = true
		if not matches:
			continue
		var row := _tree.create_item(root)
		for column in cells.size():
			row.set_text(column, cells[column])
