class_name TalMonsterScreen
extends TalScreen
## Sammlung links, Einzelansicht rechts: Werte, Levelaufstieg, Verwandlung mit Vorher und Nachher.

signal changed
signal evolved(id: String, from_stage: int, to_stage: int)

const HOLD_DELAY := 0.45
const HOLD_STEP := 0.1

var profile: Profile
var selected: String = ""
var resources: TalResources
var cards: Dictionary = {}
var level_button: Button
var evolve_button: Button
var team_button: Button

var _team_count: Label
var _portrait: TalPortrait
var _name: Label
var _element: HBoxContainer
var _rarity: Label
var _stars: HBoxContainer
var _level: Label
var _stat_rows: Dictionary = {}
var _special: HBoxContainer
var _shards: Label
var _ability: Label
var _level_cost: Label
var _evolve_box: VBoxContainer
var _before: TalPortrait
var _after: TalPortrait
var _before_name: Label
var _after_name: Label
var _compare: GridContainer
var _requirements: VBoxContainer
var _max_note: Label
var _grid: GridContainer
var _card_badges: Dictionary = {}
var _card_levels: Dictionary = {}
var _hold: Timer
var _portrait_key: String = ""


func _init(p_profile: Profile) -> void:
	super("Monster", "paw")
	profile = p_profile
	resources = TalResources.new()
	header.add_child(resources)
	var row := TalUi.hbox(6)
	body.add_child(row)

	var left := TalUi.vbox(10)
	row.add_child(left)
	_team_count = TalUi.label("", "Frei", TalTheme.SCHRIFT_KNOPF)
	left.add_child(_team_count)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size.x = 590
	left.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 12)
	# Rand für Haken und Abzeichen, die über die Karte hinausragen.
	var frame := MarginContainer.new()
	frame.add_theme_constant_override("margin_left", 10)
	frame.add_theme_constant_override("margin_top", 16)
	frame.add_child(_grid)
	scroll.add_child(frame)

	var detail := TalUi.panel("Pergament")
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.clip_contents = true
	row.add_child(detail)
	_build_detail(detail)

	_hold = Timer.new()
	_hold.one_shot = false
	_hold.timeout.connect(_on_hold)
	add_child(_hold)

	var first: String = profile.team[0] if not profile.team.is_empty() else String(MonsterCatalog.ALL.keys()[0])
	resources.refresh(profile, false)
	_rebuild_cards()
	select(first)


func select(id: String) -> void:
	if not profile.monsters.has(id):
		return
	selected = id
	_portrait_key = ""
	_style_cards()
	refresh(false)
	if cards.has(id):
		TalUi.focus(cards[id])


func level_up() -> bool:
	if not Progression.level_up(profile, selected):
		return false
	refresh(true)
	TalUi.pop(_level, 0.3)
	_portrait.celebrate()
	changed.emit()
	return true


func evolve() -> bool:
	if not profile.monsters.has(selected):
		return false
	var from := int(profile.monsters[selected]["stage"])
	if not Progression.evolve(profile, selected):
		return false
	refresh(true)
	_rebuild_cards()
	changed.emit()
	evolved.emit(selected, from, from + 1)
	return true


func toggle_team() -> bool:
	if not TalInfo.toggle_team(profile, selected):
		return false
	_rebuild_cards()
	refresh(false)
	changed.emit()
	return true


func refresh(animate: bool = true) -> void:
	resources.refresh(profile, animate)
	_team_count.text = tr("Im Team: %d von %d") % [profile.team.size(), TalInfo.team_limit(profile)]
	_refresh_card_badges()
	_refresh_detail(animate)


func _rebuild_cards() -> void:
	TalUi.clear(_grid)
	cards.clear()
	_card_badges.clear()
	_card_levels.clear()
	for id: String in MonsterCatalog.ALL:
		var card := _card(id)
		cards[id] = card
		_grid.add_child(card)
	_style_cards()
	_refresh_card_badges()


func _card(id: String) -> Button:
	var owned := profile.monsters.has(id)
	var stage := int(profile.monsters[id]["stage"]) if owned else 1
	var card := TalUi.button("", "", "PergamentKnopf" if owned else "", Vector2(182, 306))
	card.disabled = false
	var box := TalUi.vbox(2)
	TalUi.full(box)
	box.offset_left = 8
	box.offset_right = -8
	box.offset_top = 8
	box.offset_bottom = -14
	card.add_child(box)
	var portrait := TalPortrait.new(Vector2(164, 180))
	portrait.show_monster(id, stage, not owned)
	portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(portrait)
	var ink := "Tinte" if owned else "Label"
	box.add_child(TalUi.centered(MonsterCatalog.stage_name(id, stage) if owned else "Unbekannt", ink, TalTheme.SCHRIFT_TEXT))
	if owned:
		box.add_child(TalUi.stars(stage, MonsterCatalog.MAX_STAGE, 26))
		var lvl := TalUi.centered(tr("Level %d") % int(profile.monsters[id]["level"]), "TinteLeise", TalTheme.SCHRIFT_KLEIN)
		_card_levels[id] = lvl
		box.add_child(lvl)
		card.pressed.connect(func() -> void: select(id))
		if profile.team.has(id):
			var flag := TalUi.icon("check", 40)
			flag.position = Vector2(-10, -12)
			flag.size = Vector2(40, 40)
			card.add_child(flag)
		_card_badges[id] = TalUi.badge(card, -14)
	else:
		var rarity := TalInfo.rarity(id)
		var note := TalUi.centered(TalInfo.RARITY_NAMES[rarity], "Label", TalTheme.SCHRIFT_KLEIN)
		note.add_theme_color_override("font_color", TalInfo.RARITY_COLORS[rarity])
		box.add_child(note)
		box.add_child(TalUi.centered("Beschwören", "Leise", TalTheme.SCHRIFT_KLEIN))
		var lock := TalUi.icon("lock", 44)
		lock.position = Vector2(73, 70)
		lock.size = Vector2(44, 44)
		card.add_child(lock)
		card.focus_mode = Control.FOCUS_NONE
		card.mouse_default_cursor_shape = Control.CURSOR_ARROW
		card.tooltip_text = "Noch nicht im Tal. Beschwöre neue Monster mit Kristallen."
	return card


func _style_cards() -> void:
	for id: String in cards:
		if profile.monsters.has(id):
			(cards[id] as Button).theme_type_variation = "GoldKnopf" if id == selected else "PergamentKnopf"


func _refresh_card_badges() -> void:
	for id: String in _card_badges:
		if not profile.monsters.has(id):
			continue
		if _card_levels.has(id):
			(_card_levels[id] as Label).text = tr("Level %d") % int(profile.monsters[id]["level"])
		var text := "Verwandlung!" if Progression.can_evolve(profile, id) else ("Level +" if TalInfo.can_level(profile, id) else "")
		TalUi.set_badge(_card_badges[id], text)


func _build_detail(detail: PanelContainer) -> void:
	var column := TalUi.vbox(12)
	detail.add_child(column)
	var top := TalUi.hbox(20)
	column.add_child(top)

	var left := TalUi.vbox(10)
	top.add_child(left)
	var stage_box := TalUi.panel("Mulde")
	left.add_child(stage_box)
	_portrait = TalPortrait.new(Vector2(320, 318), true)
	_portrait.interactive = true
	_portrait.tooltip_text = "Ziehen bewegt in 3D, Antippen freut."
	stage_box.add_child(_portrait)
	team_button = TalUi.button("Ins Team", "plus", "", Vector2(0, TalTheme.ZIEL))
	team_button.pressed.connect(func() -> void: toggle_team())
	left.add_child(team_button)

	var right := TalUi.vbox(5)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(right)
	_name = TalUi.label("", "Tinte", TalTheme.SCHRIFT_TITEL)
	header_limit = _name
	_name.add_theme_font_override("font", TalTheme.font(0.9))
	_name.clip_text = true
	right.add_child(_name)
	var tags := TalUi.hbox(8)
	right.add_child(tags)
	_stars = TalUi.stars(1, MonsterCatalog.MAX_STAGE, 34)
	tags.add_child(_stars)
	tags.add_child(TalUi.space(8))
	_level = TalUi.label("", "Tinte", TalTheme.SCHRIFT_GROSS)
	tags.add_child(_level)
	var kinds := TalUi.hbox(10)
	right.add_child(kinds)
	_element = TalUi.hbox(6)
	kinds.add_child(_element)
	kinds.add_child(TalUi.label("·", "TinteLeise"))
	_rarity = TalUi.label("", "Tinte", TalTheme.SCHRIFT_TEXT)
	kinds.add_child(_rarity)

	for key: Array in [["damage", "sword", "Schaden", Color("e0603f")], ["rate", "speed", "Tempo", Color("e3a421")], ["range", "range", "Reichweite", Color("4a9ed0")]]:
		var line := TalUi.hbox(10)
		right.add_child(line)
		line.add_child(TalUi.icon(key[1], 36))
		var caption := TalUi.label(key[2], "Tinte")
		caption.custom_minimum_size.x = 122
		line.add_child(caption)
		var bar := TalBar.new(22, 150)
		bar.set_colors(key[3])
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(bar)
		var value := TalUi.label("", "Tinte", TalTheme.SCHRIFT_KNOPF)
		value.custom_minimum_size.x = 66
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		line.add_child(value)
		var delta := TalUi.label("", "Tinte", TalTheme.SCHRIFT_KLEIN)
		delta.add_theme_color_override("font_color", TalTheme.GRUEN_TINTE)
		delta.custom_minimum_size.x = 62
		line.add_child(delta)
		_stat_rows[key[0]] = {"bar": bar, "value": value, "delta": delta}

	_special = TalUi.hbox(10)
	_special.custom_minimum_size.y = 36
	_special.mouse_filter = Control.MOUSE_FILTER_PASS
	right.add_child(_special)
	_ability = TalUi.label("", "Tinte", TalTheme.SCHRIFT_TEXT)
	_ability.clip_text = true
	_ability.mouse_filter = Control.MOUSE_FILTER_PASS
	right.add_child(_ability)
	_shards = TalUi.label("", "TinteLeise", TalTheme.SCHRIFT_KLEIN)
	_shards.clip_text = true
	right.add_child(_shards)

	var bottom := TalUi.hbox(14)
	bottom.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(bottom)
	_build_level_box(bottom)
	_build_evolve_box(bottom)


func _build_level_box(parent: Control) -> void:
	var box := TalUi.panel("Mulde")
	parent.add_child(box)
	var column := TalUi.vbox(8)
	column.custom_minimum_size.x = 230
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(column)
	column.add_child(TalUi.centered("Training", "Titel", TalTheme.SCHRIFT_KNOPF))
	column.add_child(TalUi.centered("+8 % Schaden", "Leise", TalTheme.SCHRIFT_KLEIN))
	var price := TalUi.hbox(6)
	price.alignment = BoxContainer.ALIGNMENT_CENTER
	price.add_child(TalUi.icon("gold", 34))
	_level_cost = TalUi.label("", "Zahl")
	price.add_child(_level_cost)
	column.add_child(price)
	level_button = TalUi.button("Level hoch", "arrow_up", "GoldKnopf", Vector2(230, 84))
	level_button.pressed.connect(func() -> void: level_up())
	level_button.button_down.connect(func() -> void:
		if is_inside_tree():
			_hold.start(HOLD_DELAY))
	level_button.button_up.connect(func() -> void: _hold.stop())
	column.add_child(level_button)


func _on_hold() -> void:
	if not level_button.button_pressed or not level_up():
		_hold.stop()
		return
	_hold.start(HOLD_STEP)


func _build_evolve_box(parent: Control) -> void:
	var box := TalUi.panel("Mulde")
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(box)
	var row := TalUi.hbox(14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(row)
	_max_note = TalUi.centered("Höchste Stufe erreicht.\nMajestätisch!", "Titel", TalTheme.SCHRIFT_GROSS)
	row.add_child(_max_note)

	var pictures := TalUi.vbox(4)
	pictures.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(pictures)
	var pair := TalUi.hbox(4)
	pictures.add_child(pair)
	var from := TalUi.vbox(0)
	_before = TalPortrait.new(Vector2(138, 166), true)
	_before.reference_height = 1.95
	_before.align_feet = true
	_before.interactive = true
	_before.tooltip_text = "Ziehen bewegt in 3D, Antippen freut."
	from.add_child(_before)
	_before_name = TalUi.centered("", "Leise", TalTheme.SCHRIFT_KLEIN)
	from.add_child(_before_name)
	pair.add_child(from)
	pair.add_child(TalUi.icon("arrow_right", 38))
	var to := TalUi.vbox(0)
	_after = TalPortrait.new(Vector2(166, 166), true)
	_after.reference_height = 1.95
	_after.align_feet = true
	_after.interactive = true
	_after.tooltip_text = "Ziehen bewegt in 3D, Antippen freut."
	to.add_child(_after)
	_after_name = TalUi.centered("", "Titel", TalTheme.SCHRIFT_KLEIN)
	to.add_child(_after_name)
	pair.add_child(to)
	_compare = GridContainer.new()
	_compare.columns = 4
	_compare.add_theme_constant_override("h_separation", 10)
	_compare.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pictures.add_child(_compare)

	_evolve_box = TalUi.vbox(8)
	_evolve_box.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(_evolve_box)
	_evolve_box.add_child(TalUi.centered("Verwandlung", "Titel", TalTheme.SCHRIFT_KNOPF))
	_requirements = TalUi.vbox(4)
	_evolve_box.add_child(_requirements)
	evolve_button = TalUi.button("Verwandeln", "aura", "GruenKnopf", Vector2(220, 84))
	evolve_button.pressed.connect(func() -> void: evolve())
	_evolve_box.add_child(evolve_button)
	# Für die Verzweigung in _refresh_detail: die ganze Vorher-Nachher-Ansicht.
	_evolve_box.set_meta("pictures", pictures)


## Größter Wert im Katalog, als Maßstab der Balken.
static func stat_maximum(key: String) -> float:
	var best := 0.001
	for id: String in MonsterCatalog.ALL:
		best = maxf(best, float(TalInfo.view_stats(id, MonsterCatalog.MAX_STAGE, 25)[key]))
	return best


## Schaden wächst steil; die Wurzel hält auch junge Monster sichtbar.
static func bar_share(key: String, value: float) -> float:
	var share := value / stat_maximum(key)
	return sqrt(share) if key == "damage" else share


func _refresh_detail(animate: bool) -> void:
	if not profile.monsters.has(selected):
		return
	var m: Dictionary = profile.monsters[selected]
	var stage := int(m["stage"])
	var level := int(m["level"])
	var key := "%s:%d" % [selected, stage]
	if key != _portrait_key:
		_portrait_key = key
		_portrait.show_monster(selected, stage)
		_refresh_pictures(stage)
	_name.text = MonsterCatalog.stage_name(selected, stage)
	_level.text = tr("Level %d") % level
	for i in _stars.get_child_count():
		(_stars.get_child(i) as TextureRect).texture = TalUi.icon_texture("star" if i < stage else "star_empty")
	var def: Dictionary = MonsterCatalog.ALL[selected]
	TalUi.clear(_element)
	_element.add_child(TalUi.icon(TalInfo.element_icon(def["element"]), 34))
	_element.add_child(TalUi.label(TalInfo.element_name(def["element"]), "Tinte"))
	_rarity.text = TalInfo.RARITY_NAMES[TalInfo.rarity(selected)]

	var now := TalInfo.view_stats(selected, stage, level)
	var next := TalInfo.view_stats(selected, stage, level + 1)
	for stat: String in _stat_rows:
		var row: Dictionary = _stat_rows[stat]
		var bar: TalBar = row["bar"]
		if animate:
			bar.glide(bar_share(stat, now[stat]))
		else:
			bar.value = bar_share(stat, now[stat])
		bar.preview = bar_share(stat, next[stat])
		(row["value"] as Label).text = TalFormat.decimal(now[stat])
		var gain := float(next[stat]) - float(now[stat])
		(row["delta"] as Label).text = "+" + TalFormat.decimal(gain) if gain > 0.049 else ""

	TalUi.clear(_special)
	var special := TalInfo.special(selected, stage)
	_special.tooltip_text = ""
	if not special.is_empty():
		_special.add_child(TalUi.icon(special["icon"], 36))
		_special.add_child(TalUi.label(String(special["name"]) + ":", "Tinte"))
		var special_text := TalUi.label(special["text"], "TinteLeise")
		special_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		special_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_special.add_child(special_text)
		_special.tooltip_text = "%s: %s" % [special["name"], special["text"]]
	var shards := int(m["shards"])
	_shards.text = tr("Splitter aus Beschwörungen: %d") % shards if shards > 0 else ""
	if Progression.level_opens_evolution(profile, selected):
		_shards.text = tr("Noch ein Level bis zur Verwandlung!")
	_show_ability(selected, int(profile.monsters[selected]["stage"]))

	var maxed_level := level >= Progression.MAX_LEVEL
	_level_cost.text = "Höchstlevel" if maxed_level else TalFormat.number(Progression.level_cost(level, profile))
	level_button.disabled = not TalInfo.can_level(profile, selected)

	var in_team := profile.team.has(selected)
	team_button.text = "Aus dem Team" if in_team else "Ins Team"
	team_button.icon = TalUi.icon_texture("minus" if in_team else "plus")
	team_button.disabled = (in_team and profile.team.size() <= 1) or (not in_team and profile.team.size() >= TalInfo.team_limit(profile))
	team_button.tooltip_text = "Das Team ist voll." if team_button.disabled and not in_team else ""

	var state := TalInfo.evolve_state(profile, selected)
	TalUi.clear(_requirements)
	for need: Dictionary in state["needs"]:
		var have := int(need["have"])
		var want := int(need["need"])
		var text := "%s / %s" % [TalFormat.number(mini(have, want)), TalFormat.number(want)]
		_requirements.add_child(_requirement(need["icon"], need["label"], text, have >= want))
	evolve_button.disabled = not bool(state["ready"])


func _requirement(symbol: String, what: String, amount: String, met: bool) -> HBoxContainer:
	var line := TalUi.hbox(6)
	line.add_child(TalUi.icon(symbol, 30))
	var text := TalUi.label(what, "Label", TalTheme.SCHRIFT_KLEIN)
	text.custom_minimum_size.x = 80
	line.add_child(text)
	var number := TalUi.label(amount, "Label", TalTheme.SCHRIFT_KLEIN)
	number.add_theme_color_override("font_color", TalTheme.GRUEN if met else TalTheme.ROT)
	number.custom_minimum_size.x = 76
	line.add_child(number)
	line.add_child(TalUi.icon("check" if met else "cross", 24))
	return line


func _refresh_pictures(stage: int) -> void:
	var pictures: Control = _evolve_box.get_meta("pictures")
	var maxed := stage >= MonsterCatalog.MAX_STAGE
	_max_note.visible = maxed
	pictures.visible = not maxed
	_evolve_box.visible = not maxed
	if maxed:
		return
	_before.show_monster(selected, stage)
	_after.show_monster(selected, stage + 1)
	_before_name.text = MonsterCatalog.stage_name(selected, stage)
	_after_name.text = MonsterCatalog.stage_name(selected, stage + 1)
	TalUi.clear(_compare)
	var level := int(profile.monsters[selected]["level"])
	var now := TalInfo.view_stats(selected, stage, level)
	var next := TalInfo.view_stats(selected, stage + 1, level)
	for entry: Array in [["sword", "damage"], ["range", "range"]]:
		_compare.add_child(TalUi.icon(entry[0], 24))
		_compare.add_child(TalUi.label(TalFormat.decimal(now[entry[1]]), "Leise", TalTheme.SCHRIFT_KLEIN))
		_compare.add_child(TalUi.icon("arrow_right", 18))
		var after := TalUi.label(TalFormat.decimal(next[entry[1]]), "Label", TalTheme.SCHRIFT_KLEIN)
		after.add_theme_color_override("font_color", TalTheme.GRUEN)
		_compare.add_child(after)


func _show_ability(id: String, stage: int) -> void:
	var info := TalInfo.ability_info(id, stage)
	_ability.visible = not info.is_empty()
	if info.is_empty():
		return
	var from := int(info["from"])
	_ability.text = tr("Fähigkeit: %s") % info["name"] if from == 0 else tr("Fähigkeit ab %s: %s") % [tr(MonsterCatalog.stage_name(id, from)), info["name"]]
	_ability.tooltip_text = info["desc"]
