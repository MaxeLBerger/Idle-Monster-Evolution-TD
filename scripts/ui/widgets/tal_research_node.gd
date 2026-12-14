class_name TalResearchNode
extends Button
## Knoten im Forschungsbaum: Symbol, Name, Stufe und ein Zeichen für den Zustand.
## Gesperrte Knoten bleiben antippbar, damit man liest, was fehlt.

const SIZE := Vector2(316, 112)

var id: String

var _symbol: TextureRect
var _name: Label
var _level: Label
var _mark: TextureRect


func _init(p_id: String, symbol: String) -> void:
	id = p_id
	custom_minimum_size = SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(margin)
	for side: Array in [["left", 14], ["right", 12], ["top", 6], ["bottom", 14]]:
		margin.add_theme_constant_override("margin_" + String(side[0]), side[1])
	add_child(margin)
	var row := TalUi.hbox(10)
	margin.add_child(row)
	_symbol = TalUi.icon(symbol, 54)
	row.add_child(_symbol)
	var column := TalUi.vbox(0)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(column)
	_name = TalUi.label("", "Tinte", TalTheme.SCHRIFT_TEXT)
	_name.add_theme_font_override("font", TalTheme.font(0.8))
	column.add_child(_name)
	_level = TalUi.label("", "Tinte", TalTheme.SCHRIFT_KLEIN)
	column.add_child(_level)
	_mark = TalUi.icon("check", 32)
	row.add_child(_mark)


## info stammt aus Research.info.
func show_info(info: Dictionary, selected: bool) -> void:
	var usable := bool(info["open"]) and bool(info["rank_ok"])
	var owned := int(info["level"]) > 0
	if selected:
		theme_type_variation = "GoldKnopf"
	elif usable or owned:
		theme_type_variation = "PergamentKnopf"
	else:
		theme_type_variation = ""
	var dark := theme_type_variation == &""
	_name.theme_type_variation = "Leise" if dark else "Tinte"
	_level.theme_type_variation = "Leise" if dark else "Tinte"
	_name.text = String(info["name"])
	if bool(info["endless"]):
		_level.text = tr("Stufe %d, ohne Ende") % int(info["level"])
	else:
		_level.text = tr("Stufe %d von %d") % [int(info["level"]), int(info["max"])]
	_symbol.modulate = Color.WHITE if usable or owned else Color(0.55, 0.5, 0.46, 0.85)
	_mark.visible = true
	if not usable and not owned:
		_mark.texture = TalUi.icon_texture("lock")
	elif bool(info["maxed"]):
		_mark.texture = TalUi.icon_texture("check")
	elif bool(info["affordable"]):
		_mark.texture = TalUi.icon_texture("arrow_up")
	else:
		_mark.visible = false


func is_marked_locked() -> bool:
	return _mark.visible and _mark.texture == TalUi.icon_texture("lock")
