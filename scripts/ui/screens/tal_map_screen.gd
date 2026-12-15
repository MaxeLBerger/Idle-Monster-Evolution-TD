class_name TalMapScreen
extends TalScreen
## Interaktive Kampagnen-Weltkarte: 5 Akte, 15 Orte, Sterne, Akt-Truhen, Relikt-Wahl und Reise-Brief.

signal chosen(id: String)
signal battle_started(id: String, moonlight: bool)
signal changed

const WORLD_WIDTH := 1960.0
const WORLD_HEIGHT := 500.0
const ACT_ROMAN: Array[String] = ["I", "II", "III", "IV", "V"]

var profile: Profile
var selected: String
var moonlight: bool = false
## Karten-ID -> Knoten-Knopf (Vertrag mit Tests und Tastaturfokus).
var choose_buttons: Dictionary = {}

var _active_act: int = 1
var _act_tabs: Dictionary = {}
var _stars_label: Label
var _map_scroll: ScrollContainer
var _canvas: _WorldCanvas
var _chest_buttons: Array[Button] = []
var _act_star_bar: TalBar
var _act_star_label: Label

# Reise-Brief rechts
var _stage_title: Label
var _stage_sub: Label
var _preview: TalMapPreview
var _npc_badge: Label
var _npc_tip: Label
var _mechanic_label: Label
var _elements_row: HBoxContainer
var _reward_label: Label
var _relic_button: Button
var _mode_button: Button
var _select_button: Button
var _fight_button: Button


func _init(p_profile: Profile, p_selected: String) -> void:
	super("Weltkarte", "map")
	profile = p_profile
	selected = p_selected if MapData.MAPS.has(p_selected) else MapData.DEFAULT_ID
	_active_act = int(MapData.MAPS[selected]["act"])

	# Obere Leiste: Akt-Reiter, Gesamt-Sterne und Tal-Chronik
	var tabs := TalUi.hbox(6)
	header.add_child(tabs)
	for act: Dictionary in CampaignCatalog.ACTS:
		var aid := int(act["id"])
		var tb := TalUi.button(tr("Akt %s") % ACT_ROMAN[aid - 1], "", "", Vector2(108, TalTheme.ZIEL))
		tb.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_TEXT)
		tb.pressed.connect(func() -> void: _focus_act(aid))
		tabs.add_child(tb)
		_act_tabs[aid] = tb

	var star_plate := TalUi.panel("Plakette")
	var star_row := TalUi.hbox(6)
	star_plate.add_child(star_row)
	star_row.add_child(TalUi.icon("star", 34))
	_stars_label = TalUi.label("", "Zahl", TalTheme.SCHRIFT_TEXT)
	star_row.add_child(_stars_label)
	header.add_child(star_plate)

	var chronicle_btn := TalUi.button("Chronik", "book", "PergamentKnopf", Vector2(168, TalTheme.ZIEL))
	chronicle_btn.add_theme_constant_override("icon_max_width", 34)
	chronicle_btn.pressed.connect(open_chronicle)
	header.add_child(chronicle_btn)

	# Hauptbereich: links scrollbare Weltkarte + Akt-Truhen, rechts Reise-Brief
	var main_row := TalUi.hbox(16)
	main_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(main_row)

	var left_col := TalUi.vbox(10)
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_row.add_child(left_col)

	var map_frame := TalUi.panel("Mulde")
	map_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(map_frame)

	_map_scroll = ScrollContainer.new()
	_map_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_map_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_frame.add_child(_map_scroll)

	_canvas = _WorldCanvas.new(profile, selected)
	_canvas.custom_minimum_size = Vector2(WORLD_WIDTH, WORLD_HEIGHT)
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.resized.connect(_layout_nodes)
	_map_scroll.add_child(_canvas)
	_build_nodes()

	# Untere Akt-Truhen-Leiste
	left_col.add_child(_build_chest_bar())

	# Rechter Reise-Brief
	main_row.add_child(_build_detail_sheet())

	_refresh_all()
	_scroll_to_act(_active_act)


func _ready() -> void:
	super()
	TalUi.focus(choose_buttons.get(selected))


## Wählt die Karte und schließt das Fenster. false, wenn sie noch gesperrt ist.
func choose(id: String) -> bool:
	if not CampaignProgress.is_unlocked(profile, id):
		return false
	selected = id
	chosen.emit(id)
	close()
	return true


func inspect(id: String) -> void:
	if not MapData.MAPS.has(id):
		return
	selected = id
	_active_act = int(MapData.MAPS[id]["act"])
	if CampaignProgress.stars_for(profile, id) == 0:
		moonlight = false
	_refresh_all()


func _build_nodes() -> void:
	choose_buttons.clear()
	for id: String in MapData.ids():
		var node_btn := Button.new()
		node_btn.custom_minimum_size = Vector2(118, 92)
		node_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		node_btn.pressed.connect(func() -> void: inspect(id))
		_canvas.add_child(node_btn)
		choose_buttons[id] = node_btn
	_layout_nodes()


func _layout_nodes() -> void:
	var w := maxf(_canvas.size.x, WORLD_WIDTH)
	var h := maxf(_canvas.size.y, WORLD_HEIGHT)
	for id: String in choose_buttons:
		var def: Dictionary = MapData.MAPS[id]
		var pos: Vector2 = def["map_pos"]
		var btn: Button = choose_buttons[id]
		btn.position = Vector2(pos.x * w - 59.0, pos.y * h - 46.0)
	_canvas.queue_redraw()


func _build_chest_bar() -> Control:
	var bar_panel := TalUi.panel("Plakette")
	var row := TalUi.hbox(14)
	bar_panel.add_child(row)
	var left := TalUi.vbox(4)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left)
	_act_star_label = TalUi.label("", "Zahl", TalTheme.SCHRIFT_TEXT)
	left.add_child(_act_star_label)
	_act_star_bar = TalBar.new(18, 260)
	_act_star_bar.set_colors(Color("ffc84a"))
	left.add_child(_act_star_bar)
	_chest_buttons.clear()
	for tier in 3:
		var cb := TalUi.button("", "chest_big", "", Vector2(168, TalTheme.ZIEL))
		cb.add_theme_constant_override("icon_max_width", 42)
		cb.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KLEIN)
		cb.pressed.connect(func() -> void: _claim_chest(tier))
		row.add_child(cb)
		_chest_buttons.append(cb)
	return bar_panel


func _build_detail_sheet() -> Control:
	var sheet := TalUi.panel("Pergament")
	sheet.custom_minimum_size = Vector2(430, 0)
	var col := TalUi.vbox(8)
	sheet.add_child(col)

	_stage_title = TalUi.centered("", "Tinte", TalTheme.SCHRIFT_GROSS)
	_stage_title.add_theme_font_override("font", TalTheme.font(0.9))
	col.add_child(_stage_title)
	_stage_sub = TalUi.centered("", "TinteLeise", TalTheme.SCHRIFT_KLEIN)
	col.add_child(_stage_sub)

	_preview = TalMapPreview.new(selected, false)
	_preview.custom_minimum_size = Vector2(360, 178)
	_preview.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_preview)

	# NPC-Tipp-Kasten
	var tip_box := TalUi.panel("Plakette")
	var tip_col := TalUi.vbox(2)
	tip_box.add_child(tip_col)
	_npc_badge = TalUi.label("", "Titel", TalTheme.SCHRIFT_KLEIN)
	tip_col.add_child(_npc_badge)
	_npc_tip = TalUi.paragraph("", 365, "Frei", 16)
	tip_col.add_child(_npc_tip)
	col.add_child(tip_box)

	_mechanic_label = TalUi.paragraph("", 380, "Tinte", 17)
	_mechanic_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_mechanic_label)

	_elements_row = TalUi.hbox(8)
	_elements_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(_elements_row)

	_reward_label = TalUi.centered("", "TinteLeise", 16)
	col.add_child(_reward_label)

	var opt_row := TalUi.hbox(8)
	opt_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(opt_row)
	_mode_button = TalUi.button("", "wave", "PergamentKnopf", Vector2(182, 56))
	_mode_button.add_theme_font_size_override("font_size", 16)
	_mode_button.add_theme_constant_override("icon_max_width", 28)
	_mode_button.pressed.connect(func() -> void:
		if CampaignProgress.stars_for(profile, selected) > 0:
			moonlight = not moonlight
			_refresh_detail())
	opt_row.add_child(_mode_button)

	_relic_button = TalUi.button("", "star", "PergamentKnopf", Vector2(182, 56))
	_relic_button.add_theme_font_size_override("font_size", 16)
	_relic_button.add_theme_constant_override("icon_max_width", 28)
	_relic_button.pressed.connect(_cycle_relic)
	opt_row.add_child(_relic_button)

	col.add_child(TalUi.stretch())

	var btn_row := TalUi.hbox(10)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(btn_row)
	_select_button = TalUi.button("Wählen", "map", "", Vector2(150, TalTheme.ZIEL))
	_select_button.add_theme_constant_override("icon_max_width", 32)
	_select_button.pressed.connect(func() -> void: choose(selected))
	btn_row.add_child(_select_button)

	_fight_button = TalUi.button("In den Kampf", "swords", "GoldKnopf", Vector2(215, TalTheme.ZIEL))
	_fight_button.add_theme_constant_override("icon_max_width", 36)
	_fight_button.pressed.connect(func() -> void:
		if not CampaignProgress.is_unlocked(profile, selected):
			return
		chosen.emit(selected)
		battle_started.emit(selected, moonlight)
		close())
	btn_row.add_child(_fight_button)
	return sheet


func _refresh_all() -> void:
	_stars_label.text = "%d / %d" % [CampaignProgress.total_stars(profile), CampaignCatalog.max_stars()]
	for aid: int in _act_tabs:
		var tb: Button = _act_tabs[aid]
		tb.theme_type_variation = &"GoldKnopf" if aid == _active_act else &""
	_canvas.selected = selected
	_canvas.queue_redraw()
	for id: String in choose_buttons:
		var btn: Button = choose_buttons[id]
		var open := CampaignProgress.is_unlocked(profile, id)
		var stars := CampaignProgress.stars_for(profile, id)
		var def: Dictionary = MapData.MAPS[id]
		var code := MapData.stage_code(id)
		var star_text := "★".repeat(stars) + "☆".repeat(CampaignCatalog.MAX_STARS_PER_MAP - stars)
		btn.text = "%s\n%s" % [code, star_text if open else tr("Gesperrt")]
		btn.icon = TalUi.icon_texture("lock" if not open else ("skull_mist" if not String(def["boss"]).is_empty() else "map"))
		btn.add_theme_constant_override("icon_max_width", 28)
		btn.add_theme_font_size_override("font_size", 17)
		btn.theme_type_variation = &"GoldKnopf" if id == selected else (&"PergamentKnopf" if open else &"")
		btn.tooltip_text = tr(String(def["name"]))
	_refresh_chests()
	_refresh_detail()


func _refresh_chests() -> void:
	var act := CampaignCatalog.act_info(_active_act)
	var earned := CampaignProgress.act_stars(profile, _active_act)
	_act_star_label.text = tr("Akt %s: %s (%d / 9 Sterne)") % [ACT_ROMAN[_active_act - 1], tr(String(act["name"])), earned]
	_act_star_bar.value = earned / 9.0
	var chests: Array = act["chests"]
	for i in _chest_buttons.size():
		var cb: Button = _chest_buttons[i]
		var need := int(chests[i]["stars"])
		var claimed := CampaignProgress.is_chest_claimed(profile, _active_act, i)
		var ready := CampaignProgress.can_claim_chest(profile, _active_act, i)
		cb.text = tr("Abgeholt") if claimed else (tr("Öffnen! (%d ★)") % need if ready else tr("Truhe %d ★") % need)
		cb.icon = TalUi.icon_texture("chest_big_open" if claimed else "chest_big")
		cb.theme_type_variation = &"GoldKnopf" if ready else &""
		cb.disabled = not ready


func _refresh_detail() -> void:
	var def: Dictionary = MapData.MAPS[selected]
	var stage := CampaignCatalog.stage_info(selected)
	var npc := CampaignCatalog.npc_info(String(stage["npc"]))
	var open := CampaignProgress.is_unlocked(profile, selected)
	var stars := CampaignProgress.stars_for(profile, selected)
	var act := CampaignCatalog.act_info(int(def["act"]))
	_stage_title.text = "%s · %s" % [MapData.stage_code(selected), tr(String(def["name"]))]
	_stage_sub.text = tr("Akt %d · %d Wellen · Rekord: %d") % [int(def["act"]), int(def["waves"]), CampaignProgress.map_best_wave(profile, selected)]
	_preview.set_map(selected, not open)
	_npc_badge.text = "%s (%s)" % [tr(String(npc["name"])), tr(String(npc["title"]))]
	_npc_tip.text = tr(String(stage["tip"]))
	_mechanic_label.text = tr(String(def["mechanic"]))

	TalUi.clear(_elements_row)
	_elements_row.add_child(TalUi.label(tr("Empfohlen:"), "TinteLeise", 16))
	var team_elems: Array[String] = []
	for mid: String in profile.team:
		if MonsterCatalog.ALL.has(mid):
			team_elems.append(String(MonsterCatalog.ALL[mid]["element"]))
	for el: String in stage["elements"]:
		var chip := TalUi.hbox(2)
		chip.add_child(TalUi.icon(TalInfo.element_icon(el), 24))
		if team_elems.has(el):
			chip.add_child(TalUi.icon("check", 18))
		_elements_row.add_child(chip)

	var fc: Dictionary = stage.get("first_clear", {})
	if stars == 0:
		var bonus := tr("Erstabschluss: +%d Kristalle, +%d Essenz") % [int(fc.get("crystals", 0)), int(fc.get("essence", 0))]
		var m_id := String(fc.get("monster", ""))
		if not m_id.is_empty() and MonsterCatalog.ALL.has(m_id):
			bonus += " · " + tr("Neu: %s") % tr(MonsterCatalog.stage_name(m_id, 1))
		_reward_label.text = bonus
	else:
		var moon_done := CampaignProgress.has_moonlight(profile, selected)
		_reward_label.text = tr("Mondlicht-Prüfung bestanden!") if moon_done else tr("Sterne: %d / 3 · Mondlicht offen (+60 Kristalle)") % stars

	if moonlight:
		var ml: Dictionary = stage["moonlight"]
		_mode_button.text = tr("Mondlicht")
		_mode_button.theme_type_variation = &"GoldKnopf"
		_mode_button.tooltip_text = tr(String(ml["desc"]))
	else:
		_mode_button.text = tr("Kampagne")
		_mode_button.theme_type_variation = &"PergamentKnopf"
		_mode_button.tooltip_text = tr("Schaffe die Karte zuerst für die Mondlicht-Prüfung.") if stars == 0 else tr("Umschalten auf Mondlicht-Prüfung")
	_mode_button.disabled = stars == 0

	if profile.relics.is_empty():
		_relic_button.text = tr("Kein Relikt")
		_relic_button.disabled = true
	else:
		_relic_button.disabled = false
		_relic_button.text = tr("Ohne Relikt") if profile.active_relic.is_empty() else tr(String(RelicCatalog.ALL[profile.active_relic]["name"]))

	_select_button.disabled = not open
	_fight_button.disabled = not open
	if not open:
		var prev := CampaignCatalog.prev_map(selected)
		_fight_button.text = tr("Ab %s") % (tr(String(MapData.MAPS[prev]["name"])) if not prev.is_empty() else tr("Welle %d") % int(def["unlock_wave"]))
	else:
		_fight_button.text = tr("In den Kampf")
	_act_star_label.tooltip_text = tr(String(act["subtitle"]))


func _claim_chest(tier: int) -> void:
	var reward := CampaignProgress.claim_chest(profile, _active_act, tier)
	if reward.is_empty():
		return
	changed.emit()
	_refresh_all()


func _cycle_relic() -> void:
	if profile.relics.is_empty():
		return
	var idx := profile.relics.find(profile.active_relic)
	var next := "" if idx + 1 >= profile.relics.size() else String(profile.relics[idx + 1])
	CampaignProgress.set_active_relic(profile, next)
	changed.emit()
	_refresh_detail()


func _focus_act(aid: int) -> void:
	_active_act = aid
	var maps: Array = CampaignCatalog.act_info(aid)["maps"]
	selected = String(maps[0])
	_refresh_all()
	_scroll_to_act(aid)


func _scroll_to_act(aid: int) -> void:
	var target_x := int((aid - 1) * (WORLD_WIDTH * 0.18))
	_map_scroll.scroll_horizontal = clampi(target_x, 0, int(WORLD_WIDTH))


func open_chronicle() -> TalChronicleScreen:
	var screen := TalChronicleScreen.new(profile)
	screen.changed.connect(func() -> void:
		changed.emit()
		_refresh_detail())
	var host := get_parent()
	if host != null:
		visible = false
		screen.tree_exiting.connect(func() -> void: visible = true)
		host.add_child(screen)
	else:
		add_child(screen)
	return screen


## Gemalte Pergament-Panoramakarte mit 5 Biom-Zonen, Reisepfad und Nebelschleier.
class _WorldCanvas extends Control:
	var profile: Profile
	var selected: String

	func _init(p_profile: Profile, p_selected: String) -> void:
		profile = p_profile
		selected = p_selected

	func _draw() -> void:
		var w := size.x
		var h := size.y
		# Fünf sanft ineinander übergehende Biom-Zonen auf Pergament
		var zones: Array = [
			[0.0, 0.24, Color("7cb056")],
			[0.24, 0.46, Color("5698b0")],
			[0.46, 0.68, Color("3c487c")],
			[0.68, 0.85, Color("c87c3c")],
			[0.85, 1.0, Color("84a8d8")],
		]
		for z: Array in zones:
			var r := Rect2(float(z[0]) * w, 0.0, (float(z[1]) - float(z[0])) * w, h)
			draw_rect(r, (z[2] as Color).lerp(Color("e8d6b4"), 0.35), true)
		# Weiche Übergangsstreifen zwischen den fünf Akten
		for i in range(1, zones.size()):
			var x := float(zones[i][0]) * w
			var c_left: Color = (zones[i - 1][2] as Color).lerp(Color("e8d6b4"), 0.35)
			var c_right: Color = (zones[i][2] as Color).lerp(Color("e8d6b4"), 0.35)
			var mid := c_left.lerp(c_right, 0.5)
			draw_rect(Rect2(x - 42.0, 0.0, 84.0, h), Color(mid.r, mid.g, mid.b, 0.62), true)
			draw_rect(Rect2(x - 20.0, 0.0, 40.0, h), Color(mid.r, mid.g, mid.b, 0.82), true)
		# Dekorative Hügelketten, Flussband und Akt-Überschriften
		var river_pts := PackedVector2Array([
			Vector2(0.0, h * 0.78), Vector2(w * 0.16, h * 0.72), Vector2(w * 0.34, h * 0.82),
			Vector2(w * 0.52, h * 0.76), Vector2(w * 0.72, h * 0.84), Vector2(w * 0.90, h * 0.68),
			Vector2(w, h * 0.58),
		])
		draw_polyline(river_pts, Color("6ec2e4", 0.38), 16.0, true)
		draw_polyline(river_pts, Color("b4ecff", 0.32), 6.0, true)
		var font := TalTheme.font(0.9)
		for i in zones.size():
			var z: Array = zones[i]
			var zx0 := float(z[0]) * w
			var zx1 := float(z[1]) * w
			var cx := (zx0 + zx1) * 0.5
			var hill_col := (z[2] as Color).darkened(0.24)
			hill_col.a = 0.24
			draw_colored_polygon(PackedVector2Array([
				Vector2(zx0, h), Vector2(zx0 + (zx1 - zx0) * 0.25, h * 0.76),
				Vector2(cx, h * 0.83), Vector2(zx0 + (zx1 - zx0) * 0.78, h * 0.73),
				Vector2(zx1, h),
			]), hill_col)
			draw_arc(Vector2(cx, h * 0.94), 190.0, PI, TAU, 24, Color(1, 1, 1, 0.14), 3.0, true)
			var act := CampaignCatalog.act_info(i + 1)
			var label := "%s · %s" % [ACT_ROMAN[i], tr(String(act["name"]))]
			draw_string(font, Vector2(zx0 + 24.0, 42.0), label, HORIZONTAL_ALIGNMENT_LEFT, zx1 - zx0 - 36.0, 22, Color("2b1d14", 0.72))
		# Reisepfad zwischen allen 15 Orten
		var ids := MapData.ids()
		for i in range(1, ids.size()):
			var a_id := String(ids[i - 1])
			var b_id := String(ids[i])
			var a: Vector2 = MapData.MAPS[a_id]["map_pos"]
			var b: Vector2 = MapData.MAPS[b_id]["map_pos"]
			var pa := Vector2(a.x * w, a.y * h)
			var pb := Vector2(b.x * w, b.y * h)
			var cleared := CampaignProgress.stars_for(profile, a_id) > 0
			var open := CampaignProgress.is_unlocked(profile, b_id)
			draw_line(pa, pb, Color("2b1d14", 0.55), 10.0, true)
			draw_line(pa, pb, Color("ffd45a") if cleared else (Color("f0dfb8") if open else Color("7c788a", 0.55)), 5.0, true)
		# Nebelschleier über noch nicht erreichten Akten
		var max_act := CampaignProgress.highest_unlocked_act(profile)
		if max_act < 5:
			var fog_x := float(zones[max_act][0]) * w
			draw_rect(Rect2(fog_x, 0.0, w - fog_x, h), Color(0.24, 0.24, 0.38, 0.42), true)
		# Goldener Ring um den aktuell gewählten Ort
		if MapData.MAPS.has(selected):
			var sp: Vector2 = MapData.MAPS[selected]["map_pos"]
			draw_arc(Vector2(sp.x * w, sp.y * h), 64.0, 0.0, TAU, 32, Color("ffd45a"), 5.0, true)
