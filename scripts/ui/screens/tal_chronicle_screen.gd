class_name TalChronicleScreen
extends TalScreen
## Die Tal-Chronik: 3D-Nebelwesen-Bestiarium, gesammelte Quell-Relikte und Reisetagebuch der 5 Akte.

signal changed

var profile: Profile
var selected_enemy: String = "nebling"
var enemy_portrait: TalPortrait
var enemy_buttons: Dictionary = {}

var _tab: String = "bestiarium"
var _tab_buttons: Dictionary = {}
var _content: Control
var _enemy_detail: VBoxContainer


func _init(p_profile: Profile) -> void:
	super("Tal-Chronik", "book")
	profile = p_profile
	var tabs := TalUi.hbox(10)
	header.add_child(tabs)
	for entry: Array in [
		["bestiarium", "skull_mist"],
		["relikte", "star"],
		["tagebuch", "book"],
	]:
		var id := String(entry[0])
		var b := TalUi.button("", String(entry[1]), "", Vector2(246, 68))
		b.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_TEXT)
		b.add_theme_constant_override("icon_max_width", 34)
		b.pressed.connect(func() -> void: show_tab(id))
		tabs.add_child(b)
		_tab_buttons[id] = b
	_content = Control.new()
	_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(_content)
	_refresh_tab_titles()
	show_tab("bestiarium")


func show_tab(id: String) -> void:
	_tab = id
	_refresh_tab_titles()
	for key: String in _tab_buttons:
		(_tab_buttons[key] as Button).theme_type_variation = &"GoldKnopf" if key == id else &""
	enemy_portrait = null
	enemy_buttons.clear()
	TalUi.clear(_content)
	match id:
		"bestiarium":
			_build_bestiary()
		"relikte":
			_build_relics()
		_:
			_build_diary()


func _refresh_tab_titles() -> void:
	var seen_count := 0
	for eid: String in EnemyCatalog.ALL:
		if _is_enemy_known(eid):
			seen_count += 1
	var cleared_acts := 0
	for act: Dictionary in CampaignCatalog.ACTS:
		var maps: Array = act["maps"]
		if CampaignProgress.stars_for(profile, String(maps[maps.size() - 1])) > 0:
			cleared_acts += 1
	(_tab_buttons["bestiarium"] as Button).text = "%s (%d/%d)" % [tr("Nebelwesen"), seen_count, EnemyCatalog.ALL.size()]
	(_tab_buttons["relikte"] as Button).text = "%s (%d/%d)" % [tr("Relikte"), profile.relics.size(), RelicCatalog.ALL.size()]
	(_tab_buttons["tagebuch"] as Button).text = "%s (%d/%d)" % [tr("Reisetagebuch"), cleared_acts, CampaignCatalog.ACTS.size()]


func _is_enemy_known(eid: String) -> bool:
	return eid == "nebling" or profile.seen_enemies.has(eid)


func select_enemy(eid: String) -> void:
	if not EnemyCatalog.ALL.has(eid):
		return
	selected_enemy = eid
	for key: String in enemy_buttons:
		var btn: Button = enemy_buttons[key]
		var known := _is_enemy_known(key)
		btn.theme_type_variation = &"GoldKnopf" if key == selected_enemy else (&"PergamentKnopf" if known else &"")
	_refresh_enemy_detail()


func _build_bestiary() -> void:
	var row := TalUi.hbox(16)
	TalUi.full(row)
	_content.add_child(row)

	var left_frame := TalUi.panel("Mulde")
	left_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(left_frame)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_frame.add_child(scroll)

	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 6)
	pad.add_theme_constant_override("margin_right", 14)
	pad.add_theme_constant_override("margin_top", 6)
	pad.add_theme_constant_override("margin_bottom", 8)
	scroll.add_child(pad)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_child(grid)

	if not EnemyCatalog.ALL.has(selected_enemy):
		selected_enemy = "nebling"

	for eid: String in EnemyCatalog.ALL:
		var def: Dictionary = EnemyCatalog.ALL[eid]
		var known := _is_enemy_known(eid)
		var is_boss := EnemyCatalog.is_boss_id(eid)
		var btn := TalUi.button(
			tr(String(def["name"])) if known else tr("Unentdeckt"),
			"skull_mist" if is_boss or known else "lock",
			"PergamentKnopf" if known else "",
			Vector2(210, TalTheme.ZIEL)
		)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 18)
		btn.add_theme_constant_override("icon_max_width", 30)
		btn.pressed.connect(func() -> void: select_enemy(eid))
		grid.add_child(btn)
		enemy_buttons[eid] = btn

	var sheet := TalUi.panel("Pergament")
	sheet.custom_minimum_size = Vector2(476, 0)
	sheet.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(sheet)

	var right_col := TalUi.vbox(10)
	sheet.add_child(right_col)

	var stage_box := TalUi.panel("Mulde")
	stage_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	right_col.add_child(stage_box)
	enemy_portrait = TalPortrait.new(Vector2(280, 220), true)
	enemy_portrait.tap_celebrates = false
	stage_box.add_child(enemy_portrait)

	_enemy_detail = TalUi.vbox(8)
	_enemy_detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_child(_enemy_detail)

	select_enemy(selected_enemy)


func _refresh_enemy_detail() -> void:
	if _enemy_detail == null or enemy_portrait == null:
		return
	var def: Dictionary = EnemyCatalog.ALL[selected_enemy]
	var known := _is_enemy_known(selected_enemy)
	var is_boss := EnemyCatalog.is_boss_id(selected_enemy)

	enemy_portrait.interactive = known
	enemy_portrait.show_enemy(selected_enemy, not known)
	TalUi.clear(_enemy_detail)

	var title := TalUi.centered(
		tr(String(def["name"])) if known else tr("Unentdecktes Nebelwesen"),
		"Tinte",
		TalTheme.SCHRIFT_GROSS
	)
	title.add_theme_font_override("font", TalTheme.font(0.9))
	_enemy_detail.add_child(title)

	if is_boss:
		_enemy_detail.add_child(TalUi.centered(tr("Wächter des Nebels"), "TinteLeise", TalTheme.SCHRIFT_KLEIN))
	elif known:
		var traits := TalInfo.trait_names(selected_enemy)
		if not traits.is_empty():
			_enemy_detail.add_child(TalUi.centered(traits, "TinteLeise", TalTheme.SCHRIFT_KLEIN))

	var desc := TalUi.paragraph(
		tr(String(def["desc"])) if known else tr("Begegne diesem Wesen in der Kampagne, um es einzutragen."),
		424,
		"Tinte" if known else "TinteLeise",
		18
	)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_detail.add_child(desc)

	if known:
		var stats_box := TalUi.panel("Plakette")
		var stats_row := TalUi.hbox(16)
		stats_row.alignment = BoxContainer.ALIGNMENT_CENTER
		stats_box.add_child(stats_row)
		stats_row.add_child(TalUi.label("%s %d" % [tr("Leben"), roundi(float(def["hp"]))], "Zahl", 17))
		stats_row.add_child(TalUi.label("%s %s" % [tr("Tempo"), TalFormat.decimal(float(def["speed"]))], "Leise", 17))
		if float(def.get("armor", 0.0)) > 0.0:
			stats_row.add_child(TalUi.label("%s %s" % [tr("Panzer"), TalFormat.decimal(float(def["armor"]))], "Leise", 17))
		stats_row.add_child(TalUi.label("-%d ♥" % int(def["lives"]), "Titel", 17))
		_enemy_detail.add_child(stats_box)

		var weak: Array = def.get("weak", [])
		var resist: Array = def.get("resist", [])
		if not weak.is_empty():
			var w_row := TalUi.hbox(6)
			w_row.alignment = BoxContainer.ALIGNMENT_CENTER
			w_row.add_child(TalUi.label(tr("Schwach: %s") % TalInfo.element_list(weak), "Tinte", 17))
			for el: String in weak:
				w_row.add_child(TalUi.icon(TalInfo.element_icon(el), 22))
			_enemy_detail.add_child(w_row)
		if not resist.is_empty():
			var r_row := TalUi.hbox(6)
			r_row.alignment = BoxContainer.ALIGNMENT_CENTER
			r_row.add_child(TalUi.label(tr("Stark: %s") % TalInfo.element_list(resist), "TinteLeise", 17))
			for el: String in resist:
				r_row.add_child(TalUi.icon(TalInfo.element_icon(el), 22))
			_enemy_detail.add_child(r_row)

	var habitats := _enemy_habitats(selected_enemy)
	if not habitats.is_empty():
		_enemy_detail.add_child(TalUi.stretch())
		var where_lbl := TalUi.paragraph(
			"%s %s" % [tr("Gesichtet:"), ", ".join(habitats.slice(0, 4))],
			424,
			"TinteLeise",
			15
		)
		where_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_enemy_detail.add_child(where_lbl)


func _enemy_habitats(eid: String) -> Array[String]:
	var out: Array[String] = []
	for mid: String in MapData.ids():
		if CampaignCatalog.key_enemies(mid).has(eid):
			out.append("%s %s" % [MapData.stage_code(mid), tr(String(MapData.MAPS[mid]["name"]))])
	return out


func _build_relics() -> void:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	TalUi.full(scroll)
	_content.add_child(scroll)

	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 4)
	pad.add_theme_constant_override("margin_right", 16)
	pad.add_theme_constant_override("margin_top", 4)
	pad.add_theme_constant_override("margin_bottom", 12)
	scroll.add_child(pad)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_child(grid)

	for rid: String in RelicCatalog.ids():
		var def: Dictionary = RelicCatalog.ALL[rid]
		var owned := profile.relics.has(rid)
		var active := profile.active_relic == rid
		var need_stars := _relic_star_requirement(rid, int(def["act"]))
		var card := TalUi.panel("Pergament")
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var row := TalUi.hbox(14)
		card.add_child(row)
		var icon_box := TalUi.panel("Plakette")
		icon_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var ic := TalUi.icon(String(def["icon"]) if owned else "lock", 54)
		if owned:
			ic.self_modulate = (def["color"] as Color).lightened(0.35)
		icon_box.add_child(ic)
		row.add_child(icon_box)

		var col := TalUi.vbox(6)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(col)
		col.add_child(TalUi.label(tr(String(def["name"])), "Tinte", 27))
		col.add_child(TalUi.paragraph(tr(String(def["desc"])), 520, "TinteLeise", 18))
		var btn := TalUi.button(
			tr("Ausgerüstet") if active else (tr("Ausrüsten") if owned else (tr("Akt %d · %d ★ Truhe") % [int(def["act"]), need_stars])),
			"check" if active else ("star" if owned else "lock"),
			"GoldKnopf" if active else ("PergamentKnopf" if owned else ""),
			Vector2(256, 72)
		)
		btn.disabled = not owned
		btn.pressed.connect(func() -> void:
			CampaignProgress.set_active_relic(profile, "" if active else rid)
			changed.emit()
			show_tab("relikte"))
		col.add_child(btn)
		grid.add_child(card)


func _relic_star_requirement(relic_id: String, act_id: int) -> int:
	var chests: Array = CampaignCatalog.act_info(act_id)["chests"]
	for chest: Dictionary in chests:
		if String(chest.get("relic", "")) == relic_id:
			return int(chest["stars"])
	return 9


func _build_diary() -> void:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	TalUi.full(scroll)
	_content.add_child(scroll)

	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 4)
	pad.add_theme_constant_override("margin_right", 16)
	pad.add_theme_constant_override("margin_top", 4)
	pad.add_theme_constant_override("margin_bottom", 12)
	scroll.add_child(pad)

	var list := TalUi.vbox(14)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_child(list)

	for act: Dictionary in CampaignCatalog.ACTS:
		var aid := int(act["id"])
		var maps: Array = act["maps"]
		var cleared := CampaignProgress.stars_for(profile, String(maps[maps.size() - 1])) > 0
		var card := TalUi.panel("Pergament")
		var col := TalUi.vbox(8)
		card.add_child(col)
		var heading := TalUi.hbox(10)
		col.add_child(heading)
		heading.add_child(TalUi.icon("star" if cleared else "lock", 34))
		heading.add_child(TalUi.label(tr("Akt %d: %s") % [aid, tr(String(act["name"]))], "Tinte", 28))
		heading.add_child(TalUi.stretch())
		heading.add_child(TalUi.label("%d / 9 ★" % CampaignProgress.act_stars(profile, aid), "Tinte", TalTheme.SCHRIFT_KNOPF))

		var stages_row := TalUi.hbox(10)
		col.add_child(stages_row)
		for mid: String in maps:
			var st := CampaignProgress.stars_for(profile, mid)
			var moon := CampaignProgress.has_moonlight(profile, mid)
			var chip := TalUi.panel("Plakette")
			var crow := TalUi.hbox(6)
			chip.add_child(crow)
			crow.add_child(TalUi.label("%s · %s" % [MapData.stage_code(mid), tr(String(MapData.MAPS[mid]["name"]))], "Label", 16))
			crow.add_child(TalUi.label("★".repeat(st) + "☆".repeat(3 - st) + (" ☾" if moon else ""), "Titel" if st > 0 else "Leise", 16))
			stages_row.add_child(chip)

		var text := tr(String(act["diary"])) if cleared else tr("Besiege den Wächter dieses Akts, um den Eintrag freizuschalten.")
		col.add_child(TalUi.paragraph(text, 1380, "Tinte" if cleared else "TinteLeise", TalTheme.SCHRIFT_TEXT))
		list.add_child(card)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and profile != null and not _tab_buttons.is_empty():
		show_tab(_tab)
