class_name TalChronicleScreen
extends TalScreen
## Die Tal-Chronik: Nebelwesen-Bestiarium, gesammelte Quell-Relikte und Reisetagebuch.

signal changed

var profile: Profile
var _tab: String = "bestiarium"
var _tab_buttons: Dictionary = {}
var _content: Control


func _init(p_profile: Profile) -> void:
	super("Tal-Chronik", "book")
	profile = p_profile
	var tabs := TalUi.hbox(10)
	header.add_child(tabs)
	for entry: Array in [["bestiarium", "Nebelwesen", "skull_mist"], ["relikte", "Relikte", "star"], ["tagebuch", "Reisetagebuch", "book"]]:
		var id := String(entry[0])
		var b := TalUi.button(String(entry[1]), String(entry[2]), "", Vector2(210, TalTheme.ZIEL))
		b.add_theme_constant_override("icon_max_width", 36)
		b.pressed.connect(func() -> void: _show_tab(id))
		tabs.add_child(b)
		_tab_buttons[id] = b
	_content = Control.new()
	_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(_content)
	_show_tab("bestiarium")


func _show_tab(id: String) -> void:
	_tab = id
	for key: String in _tab_buttons:
		(_tab_buttons[key] as Button).theme_type_variation = &"GoldKnopf" if key == id else &""
	TalUi.clear(_content)
	match id:
		"bestiarium":
			_build_bestiary()
		"relikte":
			_build_relics()
		_:
			_build_diary()


func _build_bestiary() -> void:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	TalUi.full(scroll)
	_content.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)
	for eid: String in EnemyCatalog.ALL:
		var def: Dictionary = EnemyCatalog.ALL[eid]
		var known := profile.seen_enemies.has(eid) or eid == "nebling"
		var card := TalUi.panel("Pergament")
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var col := TalUi.vbox(6)
		card.add_child(col)
		var top := TalUi.hbox(8)
		col.add_child(top)
		var dot := ColorRect.new()
		dot.custom_minimum_size = Vector2(24, 24)
		dot.color = def["color"] if known else Color("5c5268")
		top.add_child(dot)
		var title := TalUi.label(tr(String(def["name"])) if known else tr("Unentdecktes Nebelwesen"), "Tinte", TalTheme.SCHRIFT_KNOPF)
		top.add_child(title)
		if EnemyCatalog.is_boss_id(eid):
			top.add_child(TalUi.stretch())
			top.add_child(TalUi.icon("skull_mist", 28))
		var desc := TalUi.paragraph(tr(String(def["desc"])) if known else tr("Begegne diesem Wesen in der Kampagne, um es einzutragen."), 360, "TinteLeise", TalTheme.SCHRIFT_KLEIN)
		col.add_child(desc)
		if known:
			var weak: Array = def.get("weak", [])
			var resist: Array = def.get("resist", [])
			var info_row := TalUi.hbox(10)
			if not weak.is_empty():
				info_row.add_child(TalUi.label(tr("Schwach: %s") % TalInfo.element_list(weak), "Tinte", TalTheme.SCHRIFT_KLEIN))
			if not resist.is_empty():
				info_row.add_child(TalUi.label(tr("Stark: %s") % TalInfo.element_list(resist), "TinteLeise", TalTheme.SCHRIFT_KLEIN))
			col.add_child(info_row)
		grid.add_child(card)


func _build_relics() -> void:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	TalUi.full(scroll)
	_content.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)
	for rid: String in RelicCatalog.ids():
		var def: Dictionary = RelicCatalog.ALL[rid]
		var owned := profile.relics.has(rid)
		var active := profile.active_relic == rid
		var card := TalUi.panel("Pergament")
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var row := TalUi.hbox(14)
		card.add_child(row)
		row.add_child(TalUi.icon(String(def["icon"]) if owned else "lock", 64))
		var col := TalUi.vbox(6)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(col)
		col.add_child(TalUi.label(tr(String(def["name"])), "Tinte", TalTheme.SCHRIFT_GROSS))
		col.add_child(TalUi.paragraph(tr(String(def["desc"])), 420, "TinteLeise", TalTheme.SCHRIFT_TEXT))
		var btn := TalUi.button(
			tr("Ausgerüstet") if active else (tr("Ausrüsten") if owned else tr("Akt %d Truhe") % int(def["act"])),
			"check" if active else ("star" if owned else "lock"),
			"GoldKnopf" if active else "",
			Vector2(240, TalTheme.ZIEL)
		)
		btn.disabled = not owned
		btn.pressed.connect(func() -> void:
			CampaignProgress.set_active_relic(profile, "" if active else rid)
			changed.emit()
			_show_tab("relikte"))
		col.add_child(btn)
		grid.add_child(card)


func _build_diary() -> void:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	TalUi.full(scroll)
	_content.add_child(scroll)
	var list := TalUi.vbox(14)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for act: Dictionary in CampaignCatalog.ACTS:
		var aid := int(act["id"])
		var maps: Array = act["maps"]
		var cleared := CampaignProgress.stars_for(profile, String(maps[maps.size() - 1])) > 0
		var card := TalUi.panel("Pergament")
		var col := TalUi.vbox(8)
		card.add_child(col)
		var heading := TalUi.hbox(10)
		col.add_child(heading)
		heading.add_child(TalUi.icon("star" if cleared else "lock", 36))
		heading.add_child(TalUi.label(tr("Akt %d: %s") % [aid, tr(String(act["name"]))], "Tinte", TalTheme.SCHRIFT_GROSS))
		heading.add_child(TalUi.stretch())
		heading.add_child(TalUi.label("%d / 9" % CampaignProgress.act_stars(profile, aid), "TinteLeise", TalTheme.SCHRIFT_KNOPF))
		var text := tr(String(act["diary"])) if cleared else tr("Besiege den Wächter dieses Akts, um den Eintrag freizuschalten.")
		col.add_child(TalUi.paragraph(text, 920, "Tinte" if cleared else "TinteLeise", TalTheme.SCHRIFT_TEXT))
		list.add_child(card)
