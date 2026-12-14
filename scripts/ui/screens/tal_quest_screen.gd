class_name TalQuestScreen
extends TalScreen
## Tagesaufgaben, dauerhafte Aufgaben und Erfolge mit ihren Belohnungen.

signal changed

const TABS: Array[String] = ["heute", "dauer", "erfolge"]
const TAB_TITLES: Dictionary = {"heute": "Heute", "dauer": "Dauerhaft", "erfolge": "Erfolge"}
const REWARD_ICONS: Array = [["gold", "gold"], ["essence", "essence"], ["crystals", "crystal"], ["xp", "star"]]

var profile: Profile
var resources: TalResources
var tab: String = "heute"
var tab_buttons: Dictionary = {}
## Aufgaben- oder Erfolgs-ID ("bonus" für den Tagesbonus) -> Abholknopf.
var claim_buttons: Dictionary = {}

var _tab_badges: Dictionary = {}
var _list: GridContainer
var _note: Label


func _init(p_profile: Profile) -> void:
	super("Aufgaben", "quest")
	profile = p_profile
	resources = TalResources.new()
	header.add_child(resources)
	var column := TalUi.vbox(12)
	body.add_child(column)
	var tabs := TalUi.hbox(12)
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(tabs)
	for id: String in TABS:
		var button := TalUi.button(String(TAB_TITLES[id]), "", "", Vector2(280, TalTheme.ZIEL))
		if id == "erfolge" and not AccountLevel.is_unlocked(profile, "erfolge"):
			button.text = tr("Erfolge ab Rang %d") % AccountLevel.required_level("erfolge")
			button.icon = TalUi.icon_texture("lock")
			button.add_theme_constant_override("icon_max_width", 30)
			button.disabled = true
		button.pressed.connect(func() -> void: show_tab(id))
		tab_buttons[id] = button
		_add_tab_badge(id, button)
		tabs.add_child(button)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(center)
	_list = GridContainer.new()
	_list.add_theme_constant_override("h_separation", 14)
	_list.add_theme_constant_override("v_separation", 10)
	_list.mouse_filter = Control.MOUSE_FILTER_PASS
	center.add_child(_list)
	_note = TalUi.centered("", "Leise", TalTheme.SCHRIFT_TEXT)
	column.add_child(_note)
	resources.refresh(profile, false)
	show_tab("heute")


func _ready() -> void:
	super()
	TalUi.focus(tab_buttons[tab])


func show_tab(id: String) -> void:
	tab = id
	for key: String in tab_buttons:
		(tab_buttons[key] as Button).theme_type_variation = "GoldKnopf" if key == tab else ""
	_refresh_tab_badges()
	TalUi.clear(_list)
	claim_buttons.clear()
	_note.text = ""
	match tab:
		"heute":
			_show_daily()
		"dauer":
			_list.columns = 1
			for quest: Dictionary in Quests.ongoing(profile):
				_add_row(quest["id"], quest["text"], int(quest["progress"]), int(quest["target"]), bool(quest["done"]), false, quest["reward"], 1040)
		"erfolge":
			_list.columns = 2
			for entry: Dictionary in Achievements.list(profile):
				var title := "%s  (%d/%d)" % [tr(entry["name"]), int(entry["tier"]), int(entry["tiers"])]
				_add_row(entry["id"], entry["text"], int(entry["value"]), int(entry["target"]), bool(entry["done"]), bool(entry["complete"]), entry["reward"], 640, title)


## Holt die Belohnung einer Aufgabe oder eines Erfolgs, {} wenn nichts fällig ist.
func claim(id: String) -> Dictionary:
	var reward: Dictionary
	match tab:
		"heute":
			reward = Quests.claim_bonus(profile, GameClock.now()) if id == "bonus" else Quests.claim_daily(profile, id, GameClock.now())
		"dauer":
			reward = Quests.claim_ongoing(profile, id)
		_:
			reward = Achievements.claim(profile, id)
	if reward.is_empty():
		return {}
	changed.emit()
	resources.refresh(profile, true)
	show_tab(tab)
	return reward


func _show_daily() -> void:
	_list.columns = 1
	var day := Quests.daily(profile, GameClock.now())
	for quest: Dictionary in day["quests"]:
		_add_row(quest["id"], quest["text"], int(quest["progress"]), int(quest["target"]), bool(quest["done"]), bool(quest["claimed"]), quest["reward"], 1040)
	var bonus: Dictionary = day["bonus"]
	var finished := 0
	for quest: Dictionary in day["quests"]:
		if quest["done"] or quest["claimed"]:
			finished += 1
	_add_row("bonus", "Alle Tagesaufgaben schaffen", finished, (day["quests"] as Array).size(), bool(bonus["done"]), bool(bonus["claimed"]), bonus["reward"], 1040)
	_note.text = tr("Neue Aufgaben in %s") % TalFormat.duration(int(day["resets_in"]))


func _add_row(id: String, text: String, progress: int, target: int, done: bool, claimed: bool, reward: Dictionary, width: float, title: String = "") -> void:
	var sheet := TalUi.panel("Pergament")
	sheet.custom_minimum_size.x = width
	sheet.mouse_filter = Control.MOUSE_FILTER_PASS
	_list.add_child(sheet)
	var row := TalUi.hbox(14)
	sheet.add_child(row)
	var texts := TalUi.vbox(2)
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(texts)
	if not title.is_empty():
		var head := TalUi.label(title, "Tinte", TalTheme.SCHRIFT_TEXT)
		head.add_theme_font_override("font", TalTheme.font(0.9))
		texts.add_child(head)
	texts.add_child(TalUi.label(text, "Tinte", TalTheme.SCHRIFT_TEXT))
	var line := TalUi.hbox(10)
	texts.add_child(line)
	var bar := TalBar.new(16, 180)
	bar.value = float(progress) / maxi(target, 1)
	bar.set_colors(Color("7fc94a") if done or claimed else Color("e3a421"))
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(bar)
	line.add_child(TalUi.label("%s / %s" % [TalFormat.number(progress), TalFormat.number(target)], "TinteLeise", TalTheme.SCHRIFT_KLEIN))
	var gains := TalUi.hbox(10)
	for entry: Array in REWARD_ICONS:
		var amount := int(reward.get(entry[0], 0))
		if amount > 0:
			var part := TalUi.amount(entry[1], TalFormat.number(amount), "Tinte", 28)
			(part.get_child(1) as Label).add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KLEIN)
			if entry[0] == "xp":
				part.tooltip_text = "Erfahrung"
			gains.add_child(part)
	texts.add_child(gains)
	var button := TalUi.button("Abholen", "", "GruenKnopf", Vector2(170, TalTheme.ZIEL))
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.disabled = not done or claimed
	if claimed:
		button.text = "Erledigt"
		button.icon = TalUi.icon_texture("check")
		button.add_theme_constant_override("icon_max_width", 30)
	button.pressed.connect(func() -> void: claim(id))
	claim_buttons[id] = button
	row.add_child(button)


func _add_tab_badge(id: String, b: Button) -> void:
	_tab_badges[id] = TalUi.badge(b, -18)


func _refresh_tab_badges() -> void:
	var counts := TalInfo.quest_tab_badges(profile, GameClock.now())
	for id: String in _tab_badges:
		var count := int(counts.get(id, 0))
		TalUi.set_badge(_tab_badges[id], str(count) if count > 0 else "")


func tab_badge_text(id: String) -> String:
	var badge: PanelContainer = _tab_badges[id]
	return (badge.get_child(0) as Label).text if badge.visible else ""
