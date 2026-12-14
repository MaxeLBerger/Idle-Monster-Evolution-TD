class_name TalResearchScreen
extends TalScreen
## Forschung: links drei Zweige von oben nach unten, rechts der gewählte Knoten mit Preis und Knopf.

signal changed

const ICONS: Dictionary = {
	"forschung": "sword", "vorrat": "tau", "ruhe": "speed", "kampfkunst": "swords",
	"brutstaette": "heart", "beschwoerkreis": "summon", "splitterkunde": "star", "zuchtwissen": "paw",
	"truhe": "chest", "beute": "gold", "essenzfang": "essence", "sammelkunst": "chest_big",
}
const BRANCH_ICONS: Dictionary = {"kampf": "swords", "aufzucht": "paw", "sammeln": "chest"}
const DETAIL_WIDTH := 392.0

var profile: Profile
var resources: TalResources
var selected: String = ""
var nodes: Dictionary = {}
## Verbindung über dem Knoten mit dieser ID.
var links: Dictionary = {}
var research_button: Button

var _symbol: TextureRect
var _name: Label
var _level: Label
var _bar: TalBar
var _text: Label
var _now: Label
var _after: Label
var _need: Label
var _price: HBoxContainer


func _init(p_profile: Profile) -> void:
	super("Forschung", "book")
	profile = p_profile
	resources = TalResources.new()
	header.add_child(resources)
	var row := TalUi.hbox(18)
	body.add_child(row)
	for branch: String in Research.BRANCHES:
		row.add_child(_column(branch))
	row.add_child(_detail())
	resources.refresh(profile, false)
	select(_first_choice())


func _ready() -> void:
	super()
	TalUi.focus(nodes[selected])


func select(id: String) -> void:
	if not nodes.has(id):
		return
	selected = id
	_refresh(false)


## Forscht eine Stufe des gewählten oder genannten Knotens.
func research(id: String = "") -> bool:
	var target := selected if id.is_empty() else id
	if not Research.buy(profile, target):
		return false
	selected = target
	changed.emit()
	resources.refresh(profile, true)
	_refresh(true)
	TalUi.pop(nodes[target], 0.08)
	return true


## Am liebsten etwas, das man sich gerade leisten kann.
func _first_choice() -> String:
	for id: String in Research.ALL:
		if Research.can_buy(profile, id):
			return id
	return "forschung"


func _column(branch: String) -> Control:
	var panel := TalUi.panel("Mulde")
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column := TalUi.vbox(0)
	panel.add_child(column)
	var heading := TalUi.hbox(10)
	heading.alignment = BoxContainer.ALIGNMENT_CENTER
	heading.custom_minimum_size.y = 58
	heading.add_child(TalUi.icon(BRANCH_ICONS[branch], 40))
	var title := TalUi.label(String(Research.BRANCH_NAMES[branch]), "Zahl", TalTheme.SCHRIFT_GROSS)
	heading.add_child(title)
	column.add_child(heading)
	column.add_child(TalUi.space(0, 8))
	for id: String in Research.branch(branch):
		if Research.ALL[id].has("requires"):
			var link := TalResearchLink.new()
			links[id] = link
			column.add_child(link)
		var node := TalResearchNode.new(id, ICONS.get(id, "book"))
		node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		node.pressed.connect(func() -> void: select(id))
		nodes[id] = node
		column.add_child(node)
	return panel


func _detail() -> Control:
	var sheet := TalUi.panel("Pergament")
	sheet.name = "Einzelheiten"
	var column := TalUi.vbox(8)
	sheet.add_child(column)
	_symbol = TalUi.icon("book", 104)
	column.add_child(_symbol)
	_name = TalUi.centered("", "Tinte", TalTheme.SCHRIFT_GROSS)
	_name.add_theme_font_override("font", TalTheme.font(0.9))
	column.add_child(_name)
	_level = TalUi.centered("", "Tinte", TalTheme.SCHRIFT_KNOPF)
	column.add_child(_level)
	_bar = TalBar.new(18, 300)
	_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(_bar)
	_text = _line(column, "TinteLeise", TalTheme.SCHRIFT_KLEIN)
	column.add_child(TalUi.space(0, 6))
	_now = _line(column, "Tinte", TalTheme.SCHRIFT_TEXT)
	_after = _line(column, "Tinte", TalTheme.SCHRIFT_TEXT)
	_after.add_theme_color_override("font_color", TalTheme.GRUEN_TINTE)
	column.add_child(TalUi.stretch())
	_need = _line(column, "Tinte", TalTheme.SCHRIFT_TEXT)
	_need.add_theme_color_override("font_color", TalTheme.ROT_TINTE)
	_price = TalUi.hbox(22)
	_price.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(_price)
	research_button = TalUi.button("Forschen", "book", "GoldKnopf", Vector2(320, TalTheme.ZIEL))
	research_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	research_button.pressed.connect(func() -> void: research())
	column.add_child(research_button)
	return sheet


func _line(column: VBoxContainer, variation: String, size_px: int) -> Label:
	var label := TalUi.paragraph("", DETAIL_WIDTH, variation, size_px)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(label)
	return label


func _refresh(animate: bool) -> void:
	for id: String in nodes:
		(nodes[id] as TalResearchNode).show_info(Research.info(profile, id), id == selected)
	for id: String in links:
		(links[id] as TalResearchLink).fill(Research.link_fill(profile, id), animate)
	_show_detail(Research.info(profile, selected))


func _show_detail(info: Dictionary) -> void:
	var endless := bool(info["endless"])
	var maxed := bool(info["maxed"])
	_symbol.texture = TalUi.icon_texture(ICONS.get(selected, "book"))
	_name.text = String(info["name"])
	if endless:
		_level.text = tr("Stufe %d, ohne Ende") % int(info["level"])
	else:
		_level.text = tr("Stufe %d von %d") % [int(info["level"]), int(info["max"])]
	_bar.visible = not endless
	_bar.value = 0.0 if endless else float(info["level"]) / float(info["max"])
	_text.text = String(info["text"])
	_now.text = tr("Jetzt: %s") % info["effect"]
	_after.text = tr("Voll erforscht!") if maxed else tr("Danach: %s") % info["next_effect"]
	_need.visible = not bool(info["open"])
	if _need.visible:
		_need.text = tr("Braucht zuerst %s auf Stufe %d.") % [tr(info["required_name"]), int(info["need"])]
	_show_price(info["cost"])
	research_button.visible = not maxed
	research_button.disabled = not bool(info["affordable"])
	research_button.text = "Forschen"
	research_button.icon = TalUi.icon_texture("book")
	if not bool(info["rank_ok"]):
		research_button.text = tr("Ab Rang %d") % int(info["required_rank"])
		research_button.icon = TalUi.icon_texture("lock")
	elif not bool(info["open"]):
		research_button.icon = TalUi.icon_texture("lock")


func _show_price(cost: Dictionary) -> void:
	TalUi.clear(_price)
	_price.visible = not cost.is_empty()
	for entry: Array in [["gold", profile.gold], ["essence", profile.essence]]:
		var need := int(cost.get(entry[0], 0))
		if need <= 0:
			continue
		var part := TalUi.amount(entry[0], TalFormat.number(need), "Tinte", 34)
		var label := part.get_child(1) as Label
		label.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KNOPF)
		if int(entry[1]) < need:
			label.add_theme_color_override("font_color", TalTheme.ROT_TINTE)
		_price.add_child(part)
