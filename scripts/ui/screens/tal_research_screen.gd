class_name TalResearchScreen
extends TalScreen
## Forschung: dauerhafte Verstärkungen. Mit Gebäude-Regeln je Gebäude eine Karte,
## sonst der Stand der Kampfforschung, die main.gd schon anwendet.

signal changed

## Schadensbonus je Stufe, wie main.gd ihn rechnet.
const DAMAGE_PER_LEVEL := 5
const ICONS: Dictionary = {"forschung": "sword", "truhe": "chest", "brutstaette": "heart", "beschwoerkreis": "summon"}

var profile: Profile
var resources: TalResources
var upgrade_buttons: Dictionary = {}
var _cards: HBoxContainer


func _init(p_profile: Profile) -> void:
	super("Forschung", "book")
	profile = p_profile
	resources = TalResources.new()
	header.add_child(resources)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(center)
	_cards = TalUi.hbox(18)
	center.add_child(_cards)
	resources.refresh(profile, false)
	_rebuild()


func upgrade(id: String) -> bool:
	if not TalMeta.upgrade_building(profile, id):
		return false
	changed.emit()
	resources.refresh(profile, true)
	_rebuild()
	return true


func _rebuild() -> void:
	TalUi.clear(_cards)
	upgrade_buttons.clear()
	var buildings := TalMeta.buildings(profile)
	if buildings.is_empty():
		_cards.add_child(_overview_card())
		return
	for info: Dictionary in buildings:
		_cards.add_child(_building_card(info))


func _frame(title: String, symbol: String, width: float) -> VBoxContainer:
	var sheet := TalUi.panel("Pergament")
	sheet.name = "Karte"
	sheet.custom_minimum_size = Vector2(width, 560)
	var column := TalUi.vbox(12)
	sheet.add_child(column)
	column.add_child(TalUi.icon(symbol, 130))
	var heading := TalUi.centered(title, "Tinte", TalTheme.SCHRIFT_GROSS)
	heading.add_theme_font_override("font", TalTheme.font(0.9))
	column.add_child(heading)
	return column


func _overview_card() -> Control:
	var level := int(profile.buildings.get("forschung", 0))
	var column := _frame("Kampfkunde", "book", 640)
	column.add_child(TalUi.centered("Stufe %d" % level, "Tinte", TalTheme.SCHRIFT_TITEL))
	column.add_child(TalUi.stars(mini(level, 5), 5, 40))
	column.add_child(TalUi.centered("Alle Monster: +%d %% Schaden" % (level * DAMAGE_PER_LEVEL), "Tinte", TalTheme.SCHRIFT_KNOPF))
	column.add_child(TalUi.centered("Jede Stufe bringt weitere +%d %% im Kampf." % DAMAGE_PER_LEVEL, "TinteLeise"))
	column.add_child(TalUi.stretch())
	var note := TalUi.paragraph("Die Gelehrten sortieren noch ihre Schriften. Bald kannst du hier mit Gold und Essenz forschen.", 560, "TinteLeise", TalTheme.SCHRIFT_TEXT)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(note)
	return column.get_parent()


func _building_card(info: Dictionary) -> Control:
	var id := String(info["id"])
	var column := _frame(info["name"], ICONS.get(id, "book"), 366)
	column.add_child(TalUi.centered("Stufe %d von %d" % [int(info["level"]), int(info["max"])], "Tinte", TalTheme.SCHRIFT_KNOPF))
	var bar := TalBar.new(18, 320)
	bar.value = float(info["level"]) / maxf(float(info["max"]), 1.0)
	column.add_child(bar)
	var text := TalUi.paragraph(info["text"], 320, "TinteLeise", TalTheme.SCHRIFT_KLEIN)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(text)
	var now := TalUi.paragraph("Jetzt: " + String(info["effect"]), 320, "Tinte", TalTheme.SCHRIFT_TEXT)
	now.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(now)
	var next := String(info["next_effect"])
	var after := TalUi.paragraph("Danach: " + next if not next.is_empty() else "Voll ausgebaut!", 320, "Tinte", TalTheme.SCHRIFT_TEXT)
	after.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	after.add_theme_color_override("font_color", TalTheme.GRUEN_TINTE)
	column.add_child(after)
	column.add_child(TalUi.stretch())
	var cost: Dictionary = info["cost"]
	if not cost.is_empty():
		var price := TalUi.hbox(14)
		price.alignment = BoxContainer.ALIGNMENT_CENTER
		for entry: Array in [["gold", profile.gold], ["essence", profile.essence]]:
			var need := int(cost.get(entry[0], 0))
			if need <= 0:
				continue
			var part := TalUi.amount(entry[0], TalFormat.number(need), "Tinte", 34)
			if int(entry[1]) < need:
				(part.get_child(1) as Label).add_theme_color_override("font_color", TalTheme.ROT_TINTE)
			price.add_child(part)
		column.add_child(price)
	var button := TalUi.button("Ausbauen", "arrow_up", "GoldKnopf", Vector2(300, TalTheme.ZIEL))
	button.disabled = not bool(info["affordable"])
	if not bool(info["unlocked"]):
		button.text = "Ab Rang %d" % int(info["required_level"])
		button.icon = TalUi.icon_texture("lock")
	elif cost.is_empty():
		button.visible = false
	button.pressed.connect(func() -> void: upgrade(id))
	upgrade_buttons[id] = button
	column.add_child(button)
	return column.get_parent()
