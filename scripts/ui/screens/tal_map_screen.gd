class_name TalMapScreen
extends TalScreen
## Die Kampagne des Quelltals: 5 Akte, 15 aufbereitete Orte mit Kartenvorschau, Reiseleiste, Akt-Truhen und Reise-Brief.

signal chosen(id: String)
signal battle_started(id: String, moonlight: bool)
signal changed
signal team_requested

const ACT_ROMAN: Array[String] = ["I", "II", "III", "IV", "V"]
const CARD_SIZE := Vector2(262, 294)
## Positionen der 3 Orts-Karten im Akt-Panorama (Anteil an Breite/Höhe).
const STAGE_ANCHORS: Array[Vector2] = [
	Vector2(0.195, 0.63),
	Vector2(0.500, 0.53),
	Vector2(0.805, 0.44),
]

var profile: Profile
var selected: String
var moonlight: bool = false
## Karten-ID -> Orts-Karte im Akt-Panorama (Vertrag: alle 15 Karten vorhanden).
var choose_buttons: Dictionary = {}
## Karten-ID -> Schnellwahl-Pin in der 15-Karten-Reiseleiste oben.
var world_pins: Dictionary = {}
var fight_button: Button
var select_button: Button
var team_button: Button
var goal_button: Button

var _active_act: int = 1
var _act_tabs: Dictionary = {}
var _act_badges: Dictionary = {}
var _stars_plate: PanelContainer
var _stars_label: Label
var _journey_strip: _JourneyStrip
var _canvas: _ActPanorama
var _prev_act_btn: Button
var _next_act_btn: Button
var _card_parts: Dictionary = {}
var _chest_buttons: Array[Button] = []
var _act_star_bar: TalBar
var _act_star_label: Label
var _chest_toast: Label

# Reise-Brief rechts
var _stage_title: Label
var _stage_sub: Label
var _preview: TalMapPreview
var _legend_row: HBoxContainer
var _npc_icon: TextureRect
var _npc_badge: Label
var _npc_tip: Label
var _enemies_row: HBoxContainer
var _elements_row: HBoxContainer
var _star_goal_label: Label
var _reward_label: Label
var _campaign_mode_btn: Button
var _moonlight_mode_btn: Button
var _relic_button: Button


func _init(p_profile: Profile, p_selected: String) -> void:
	super("Kampagne", "map")
	profile = p_profile
	selected = p_selected if MapData.MAPS.has(p_selected) else CampaignProgress.recommended_map(profile)
	_active_act = int(MapData.MAPS[selected]["act"])

	# Kopfzeile: 5 Akt-Reiter mit Truhen-Marken, Gesamt-Sterne und Tal-Chronik
	var tabs := TalUi.hbox(6)
	header.add_child(tabs)
	for act: Dictionary in CampaignCatalog.ACTS:
		var aid := int(act["id"])
		var tb := TalUi.button("", "", "", Vector2(106, 66))
		tb.add_theme_font_size_override("font_size", 17)
		tb.add_theme_constant_override("icon_max_width", 22)
		tb.pressed.connect(func() -> void: _focus_act(aid))
		_act_badges[aid] = TalUi.badge(tb, -14)
		tabs.add_child(tb)
		_act_tabs[aid] = tb

	_stars_plate = TalUi.panel("Plakette")
	var star_row := TalUi.hbox(6)
	_stars_plate.add_child(star_row)
	star_row.add_child(TalUi.icon("star", 30))
	_stars_label = TalUi.label("", "Zahl", TalTheme.SCHRIFT_TEXT)
	star_row.add_child(_stars_label)
	header.add_child(_stars_plate)

	var chronicle_btn := TalUi.button("Chronik", "book", "PergamentKnopf", Vector2(148, 66))
	chronicle_btn.add_theme_font_size_override("font_size", 19)
	chronicle_btn.add_theme_constant_override("icon_max_width", 28)
	chronicle_btn.pressed.connect(open_chronicle)
	header.add_child(chronicle_btn)

	# Hauptbereich: links 15-Orte-Reiseleiste + Akt-Panorama + Akt-Truhen, rechts Reise-Brief
	var main_row := TalUi.hbox(14)
	main_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(main_row)

	var left_col := TalUi.vbox(8)
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_row.add_child(left_col)

	# 1. Gesamte Kampagnen-Reiseleiste (alle 5 Akte und alle 15 Orte direkt erreichbar)
	var strip_panel := TalUi.panel("Plakette")
	strip_panel.custom_minimum_size.y = 74
	left_col.add_child(strip_panel)
	_journey_strip = _JourneyStrip.new(profile, selected)
	_journey_strip.custom_minimum_size = Vector2(0, 54)
	_journey_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_journey_strip.resized.connect(_layout_world_pins)
	strip_panel.add_child(_journey_strip)
	_build_world_pins()

	# 2. Illustriertes Akt-Panorama mit 3 großen Orts-Karten samt Kartenvorschau
	var map_frame := TalUi.panel("Mulde")
	map_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_child(map_frame)

	_canvas = _ActPanorama.new(profile, selected, _active_act)
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.clip_contents = true
	_canvas.resized.connect(_layout_stage_cards)
	map_frame.add_child(_canvas)
	_build_stage_cards()

	# 3. Untere Akt-Truhen-Leiste
	left_col.add_child(_build_chest_bar())

	# 4. Rechter Reise-Brief
	main_row.add_child(_build_detail_sheet())

	_refresh_all()


func _ready() -> void:
	super()
	TalUi.focus(fight_button if CampaignProgress.is_unlocked(profile, selected) else choose_buttons.get(selected))


func refresh() -> void:
	_refresh_all()


## Wählt die Karte fürs Lager und schließt das Fenster. false, wenn sie noch gesperrt ist.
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
	_chest_toast.visible = false
	_refresh_all()


func _build_world_pins() -> void:
	world_pins.clear()
	for id: String in MapData.ids():
		var pin := Button.new()
		pin.custom_minimum_size = Vector2(54, 32)
		pin.focus_mode = Control.FOCUS_NONE
		pin.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pin.add_theme_font_size_override("font_size", 13)
		pin.pressed.connect(func() -> void: inspect(id))
		_journey_strip.add_child(pin)
		world_pins[id] = pin
	_layout_world_pins()


func _style_world_pin(pin: Button, kind: TalTheme.Knopf, dark_text: bool) -> void:
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var st := TalTheme.button_style(kind, "pressed" if state == "hover_pressed" else state)
		st.radius = 9.0
		st.rim = 2.0
		st.depth = 3.0
		st.shadow = 2.0
		st.content_margin_left = 3.0
		st.content_margin_right = 3.0
		st.content_margin_top = 2.0
		st.content_margin_bottom = 4.0
		pin.add_theme_stylebox_override(state, st)
	var col := TalTheme.TINTE if dark_text else TalTheme.SCHRIFT
	for cname: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		pin.add_theme_color_override(cname, col)
	pin.add_theme_constant_override("outline_size", 1 if dark_text else 4)


func _layout_world_pins() -> void:
	var w := _journey_strip.size.x if _journey_strip.size.x > 100.0 else 1080.0
	var h := _journey_strip.size.y if _journey_strip.size.y > 20.0 else 54.0
	var ids := MapData.ids()
	for i in ids.size():
		var id := String(ids[i])
		var act_idx := int(MapData.MAPS[id]["act"]) - 1
		var stage_idx := int(MapData.MAPS[id]["stage"]) - 1
		var zone_w := w / 5.0
		var cx := act_idx * zone_w + (0.19 + stage_idx * 0.31) * zone_w
		var pin: Button = world_pins[id]
		pin.size = Vector2(54, 32)
		pin.position = Vector2(cx - 27.0, h - 34.0)
	_journey_strip.queue_redraw()


func _build_stage_cards() -> void:
	choose_buttons.clear()
	_card_parts.clear()
	for id: String in MapData.ids():
		var card := Button.new()
		card.custom_minimum_size = CARD_SIZE
		card.size = CARD_SIZE
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.pressed.connect(func() -> void: inspect(id))

		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margin.add_theme_constant_override("margin_left", 14)
		margin.add_theme_constant_override("margin_right", 14)
		margin.add_theme_constant_override("margin_top", 10)
		margin.add_theme_constant_override("margin_bottom", 14)
		card.add_child(margin)

		var col := TalUi.vbox(5)
		margin.add_child(col)

		var top_row := TalUi.hbox(6)
		col.add_child(top_row)
		var code_lbl := TalUi.label(MapData.stage_code(id), "Tinte", TalTheme.SCHRIFT_KLEIN)
		code_lbl.add_theme_font_override("font", TalTheme.font(0.9))
		top_row.add_child(code_lbl)
		var name_lbl := TalUi.label("", "Tinte", 18)
		name_lbl.add_theme_font_override("font", TalTheme.font(0.85))
		name_lbl.clip_text = true
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_row.add_child(name_lbl)
		var badge_icon := TalUi.icon("map", 24)
		top_row.add_child(badge_icon)

		var mini_preview := TalMapPreview.new(id, false, true)
		mini_preview.custom_minimum_size = Vector2(230, 120)
		mini_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_child(mini_preview)

		var mid_row := TalUi.hbox(6)
		mid_row.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_child(mid_row)
		var stars_box := TalUi.hbox(3)
		mid_row.add_child(stars_box)
		mid_row.add_child(TalUi.stretch())
		var waves_lbl := TalUi.label("", "TinteLeise", 15)
		mid_row.add_child(waves_lbl)

		var status_pill := TalUi.panel("Plakette")
		status_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pill_lbl := TalUi.centered("", "Titel", 15)
		status_pill.add_child(pill_lbl)
		col.add_child(status_pill)

		_canvas.add_child(card)
		choose_buttons[id] = card
		_card_parts[id] = {
			"code": code_lbl,
			"name": name_lbl,
			"icon": badge_icon,
			"preview": mini_preview,
			"stars": stars_box,
			"waves": waves_lbl,
			"pill": status_pill,
			"pill_label": pill_lbl,
		}

	_prev_act_btn = TalUi.icon_button("back", "Voriger Akt", 58, "PergamentKnopf")
	_prev_act_btn.pressed.connect(func() -> void:
		if _active_act > 1:
			_focus_act(_active_act - 1))
	_canvas.add_child(_prev_act_btn)

	_next_act_btn = TalUi.icon_button("arrow_right", "Nächster Akt", 58, "PergamentKnopf")
	_next_act_btn.pressed.connect(func() -> void:
		if _active_act < CampaignCatalog.ACTS.size():
			_focus_act(_active_act + 1))
	_canvas.add_child(_next_act_btn)

	goal_button = TalUi.button("Nächstes Ziel", "arrow_right", "GruenKnopf", Vector2(182, 54))
	goal_button.add_theme_font_size_override("font_size", 17)
	goal_button.add_theme_constant_override("icon_max_width", 24)
	goal_button.pressed.connect(func() -> void: inspect(CampaignProgress.recommended_map(profile)))
	_canvas.add_child(goal_button)

	_layout_stage_cards()


func _layout_stage_cards() -> void:
	var w := _canvas.size.x if _canvas.size.x > 200.0 else 1080.0
	var h := _canvas.size.y if _canvas.size.y > 200.0 else 460.0
	for id: String in choose_buttons:
		var def: Dictionary = MapData.MAPS[id]
		var stage_idx := clampi(int(def["stage"]) - 1, 0, 2)
		var anchor := STAGE_ANCHORS[stage_idx]
		var card: Button = choose_buttons[id]
		card.size = CARD_SIZE
		var cx := clampf(anchor.x * w, 68.0 + CARD_SIZE.x * 0.5, w - 68.0 - CARD_SIZE.x * 0.5)
		var cy := clampf(anchor.y * h, 82.0 + CARD_SIZE.y * 0.5, h - 14.0 - CARD_SIZE.y * 0.5)
		card.position = Vector2(cx - CARD_SIZE.x * 0.5, cy - CARD_SIZE.y * 0.5)
	if _prev_act_btn != null:
		_prev_act_btn.position = Vector2(10.0, h * 0.56 - 29.0)
	if _next_act_btn != null:
		_next_act_btn.position = Vector2(w - 68.0, h * 0.56 - 29.0)
	if goal_button != null:
		goal_button.size = Vector2(186, 54)
		goal_button.position = Vector2(w - 202.0, 14.0)
	_canvas.queue_redraw()


func _build_chest_bar() -> Control:
	var bar_panel := TalUi.panel("Plakette")
	var outer := TalUi.vbox(4)
	bar_panel.add_child(outer)
	var row := TalUi.hbox(12)
	outer.add_child(row)
	var left := TalUi.vbox(4)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left)
	_act_star_label = TalUi.label("", "Zahl", 17)
	_act_star_label.clip_text = true
	left.add_child(_act_star_label)
	_act_star_bar = TalBar.new(18, 230)
	_act_star_bar.set_colors(Color("ffc84a"))
	left.add_child(_act_star_bar)
	_chest_buttons.clear()
	for tier in 3:
		var cb := TalUi.button("", "chest_big", "", Vector2(182, 70))
		cb.add_theme_constant_override("icon_max_width", 36)
		cb.add_theme_font_size_override("font_size", 16)
		cb.pressed.connect(func() -> void: _claim_chest(tier))
		row.add_child(cb)
		_chest_buttons.append(cb)
	_chest_toast = TalUi.centered("", "Titel", TalTheme.SCHRIFT_KLEIN)
	_chest_toast.visible = false
	outer.add_child(_chest_toast)
	return bar_panel


func _build_detail_sheet() -> Control:
	var sheet := TalUi.panel("Pergament")
	sheet.custom_minimum_size = Vector2(436, 0)
	var col := TalUi.vbox(5)
	sheet.add_child(col)

	_stage_title = TalUi.centered("", "Tinte", 28)
	_stage_title.add_theme_font_override("font", TalTheme.font(0.9))
	_stage_title.clip_text = true
	col.add_child(_stage_title)
	_stage_sub = TalUi.centered("", "TinteLeise", 15)
	_stage_sub.clip_text = true
	col.add_child(_stage_sub)

	_preview = TalMapPreview.new(selected, false, false)
	_preview.custom_minimum_size = Vector2(396, 150)
	_preview.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_preview)

	_legend_row = TalUi.hbox(8)
	_legend_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(_legend_row)

	# NPC-Hinweis-Kasten
	var tip_box := TalUi.panel("Plakette")
	var tip_row := TalUi.hbox(8)
	tip_box.add_child(tip_row)
	_npc_icon = TalUi.icon("spring", 34)
	tip_row.add_child(_npc_icon)
	var tip_col := TalUi.vbox(1)
	tip_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tip_row.add_child(tip_col)
	_npc_badge = TalUi.label("", "Titel", 15)
	tip_col.add_child(_npc_badge)
	_npc_tip = TalUi.paragraph("", 336, "Frei", 14)
	tip_col.add_child(_npc_tip)
	col.add_child(tip_box)

	# Gegner-Vorschau + Empfohlene Elemente + Team-Schnellzugriff
	_enemies_row = TalUi.hbox(6)
	_enemies_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(_enemies_row)

	var prep_row := TalUi.hbox(6)
	prep_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(prep_row)
	_elements_row = TalUi.hbox(4)
	_elements_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prep_row.add_child(_elements_row)
	team_button = TalUi.button("Team", "paw", "PergamentKnopf", Vector2(124, 46))
	team_button.add_theme_font_size_override("font_size", 15)
	team_button.add_theme_constant_override("icon_max_width", 22)
	team_button.tooltip_text = tr("Team und Monster für diese Karte anpassen")
	team_button.pressed.connect(func() -> void: team_requested.emit())
	prep_row.add_child(team_button)

	_star_goal_label = TalUi.centered("", "TinteLeise", 14)
	col.add_child(_star_goal_label)

	_reward_label = TalUi.paragraph("", 396, "Tinte", 15)
	_reward_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_reward_label)

	# Modus-Schalter (Kampagne vs. Mondlicht-Prüfung)
	var mode_row := TalUi.hbox(8)
	mode_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(mode_row)
	_campaign_mode_btn = TalUi.button("Kampagne", "wave", "GoldKnopf", Vector2(194, 48))
	_campaign_mode_btn.add_theme_font_size_override("font_size", 16)
	_campaign_mode_btn.add_theme_constant_override("icon_max_width", 24)
	_campaign_mode_btn.pressed.connect(func() -> void:
		if moonlight:
			moonlight = false
			_refresh_detail())
	mode_row.add_child(_campaign_mode_btn)

	_moonlight_mode_btn = TalUi.button("Mondlicht", "star", "PergamentKnopf", Vector2(194, 48))
	_moonlight_mode_btn.add_theme_font_size_override("font_size", 16)
	_moonlight_mode_btn.add_theme_constant_override("icon_max_width", 24)
	_moonlight_mode_btn.pressed.connect(func() -> void:
		if CampaignProgress.stars_for(profile, selected) > 0 and not moonlight:
			moonlight = true
			_refresh_detail())
	mode_row.add_child(_moonlight_mode_btn)

	_relic_button = TalUi.button("", "star", "PergamentKnopf", Vector2(396, 48))
	_relic_button.add_theme_font_size_override("font_size", 15)
	_relic_button.add_theme_constant_override("icon_max_width", 24)
	_relic_button.pressed.connect(_cycle_relic)
	col.add_child(_relic_button)

	col.add_child(TalUi.stretch())

	var btn_row := TalUi.hbox(8)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(btn_row)
	select_button = TalUi.button("Wählen", "map", "", Vector2(140, TalTheme.ZIEL))
	select_button.add_theme_constant_override("icon_max_width", 28)
	select_button.tooltip_text = tr("Ort für das Lager vormerken")
	select_button.pressed.connect(func() -> void: choose(selected))
	btn_row.add_child(select_button)

	fight_button = TalUi.button("In den Kampf", "swords", "GoldKnopf", Vector2(248, TalTheme.ZIEL))
	fight_button.clip_text = true
	fight_button.add_theme_constant_override("icon_max_width", 34)
	fight_button.pressed.connect(_start_selected_battle)
	btn_row.add_child(fight_button)
	return sheet


func _start_selected_battle() -> void:
	if not CampaignProgress.is_unlocked(profile, selected):
		return
	chosen.emit(selected)
	battle_started.emit(selected, moonlight)
	close()


func _refresh_all() -> void:
	var total := CampaignProgress.total_stars(profile)
	var bonus_pct := roundi(CampaignProgress.idle_star_bonus(profile) * 100.0)
	_stars_label.text = "%d / %d" % [total, CampaignCatalog.max_stars()]
	_stars_plate.tooltip_text = tr("Kampagnen-Sterne: +%d %% Dauer-Bonus auf die Schatztruhe") % bonus_pct

	var frontier := CampaignProgress.recommended_map(profile)
	goal_button.visible = selected != frontier

	for aid: int in _act_tabs:
		var tb: Button = _act_tabs[aid]
		var act_open := _is_act_unlocked(aid)
		var earned := CampaignProgress.act_stars(profile, aid)
		tb.text = "%s · %d★" % [tr("Akt %s") % ACT_ROMAN[aid - 1], earned] if act_open else (tr("Akt %s") % ACT_ROMAN[aid - 1])
		tb.icon = null if act_open else TalUi.icon_texture("lock")
		tb.theme_type_variation = &"GoldKnopf" if aid == _active_act else (&"PergamentKnopf" if act_open else &"")
		var ready_chests := _act_claimable_chests(aid)
		TalUi.set_badge(_act_badges[aid], str(ready_chests) if ready_chests > 0 else "")

	# 15-Orte-Reiseleiste aktualisieren
	_journey_strip.selected = selected
	_journey_strip.active_act = _active_act
	for id: String in world_pins:
		var pin: Button = world_pins[id]
		var open := CampaignProgress.is_unlocked(profile, id)
		var stars := CampaignProgress.stars_for(profile, id)
		var code := MapData.stage_code(id)
		pin.text = "%s ★%d" % [code, stars] if stars > 0 else code
		if id == selected:
			_style_world_pin(pin, TalTheme.Knopf.GOLD, true)
		elif id == frontier:
			_style_world_pin(pin, TalTheme.Knopf.GRUEN, false)
		elif open:
			_style_world_pin(pin, TalTheme.Knopf.PERGAMENT, true)
		else:
			_style_world_pin(pin, TalTheme.Knopf.HOLZ, false)
		pin.tooltip_text = "%s · %s" % [code, tr(String(MapData.MAPS[id]["name"]))]
	_journey_strip.queue_redraw()

	# Akt-Panorama & Orts-Karten aktualisieren
	_canvas.selected = selected
	_canvas.active_act = _active_act
	_canvas.queue_redraw()
	_prev_act_btn.visible = _active_act > 1
	_next_act_btn.visible = _active_act < CampaignCatalog.ACTS.size()

	for id: String in choose_buttons:
		var def: Dictionary = MapData.MAPS[id]
		var card: Button = choose_buttons[id]
		var in_act := int(def["act"]) == _active_act
		card.visible = in_act
		var open := CampaignProgress.is_unlocked(profile, id)
		var stars := CampaignProgress.stars_for(profile, id)
		var moon_done := CampaignProgress.has_moonlight(profile, id)
		var is_boss := not String(def["boss"]).is_empty()
		card.theme_type_variation = &"GoldKnopf" if id == selected else (&"PergamentKnopf" if open else &"")
		card.tooltip_text = "%s · %s" % [MapData.stage_code(id), tr(String(def["name"]))]

		var parts: Dictionary = _card_parts[id]
		var light_card := id == selected or open
		var title_var := "Tinte" if light_card else "Label"
		var sub_var := "TinteLeise" if light_card else "Leise"
		(parts["code"] as Label).theme_type_variation = title_var
		var name_lbl: Label = parts["name"]
		name_lbl.text = tr(String(def["name"]))
		name_lbl.theme_type_variation = title_var
		(parts["icon"] as TextureRect).texture = TalUi.icon_texture("lock" if not open else ("skull_mist" if is_boss else ("check" if moon_done else "map")))
		(parts["preview"] as TalMapPreview).set_map(id, not open)

		var stars_box: HBoxContainer = parts["stars"]
		TalUi.clear(stars_box)
		if open:
			for s_i in CampaignCatalog.MAX_STARS_PER_MAP:
				stars_box.add_child(TalUi.icon("star" if s_i < stars else "star_empty", 24))
		else:
			stars_box.add_child(TalUi.icon("lock", 22))
		var waves_lbl: Label = parts["waves"]
		waves_lbl.theme_type_variation = sub_var
		var best_w := CampaignProgress.map_best_wave(profile, id)
		waves_lbl.text = (tr("%d / %d Wellen") % [best_w, int(def["waves"])]) if (open and stars == 0 and best_w > 0) else (tr("%d Wellen") % int(def["waves"]))

		var pill_lbl: Label = parts["pill_label"]
		var stage_cfg := CampaignCatalog.stage_info(id)
		var fc_monster := String((stage_cfg.get("first_clear", {}) as Dictionary).get("monster", ""))
		if id == frontier:
			pill_lbl.text = tr("★ Nächstes Ziel")
			pill_lbl.add_theme_color_override("font_color", Color("a8f07a"))
		elif not open:
			if not fc_monster.is_empty() and MonsterCatalog.ALL.has(fc_monster):
				pill_lbl.text = tr("Wächter · +%s") % tr(MonsterCatalog.stage_name(fc_monster, 1))
				pill_lbl.add_theme_color_override("font_color", Color("ffd46b"))
			else:
				var prev := CampaignCatalog.prev_map(id)
				pill_lbl.text = tr("Ab %s") % tr(String(MapData.MAPS[prev]["name"])) if not prev.is_empty() else tr("Gesperrt")
				pill_lbl.add_theme_color_override("font_color", TalTheme.SCHRIFT_LEISE)
		elif stars == 0:
			if not fc_monster.is_empty() and MonsterCatalog.ALL.has(fc_monster):
				pill_lbl.text = tr("Erstabschluss: +%s") % tr(MonsterCatalog.stage_name(fc_monster, 1))
			else:
				pill_lbl.text = tr("Bereit zum Aufbruch")
			pill_lbl.add_theme_color_override("font_color", Color("ffe082"))
		elif moon_done:
			pill_lbl.text = tr("Mondlicht gemeistert")
			pill_lbl.add_theme_color_override("font_color", TalTheme.LEUCHTEN)
		else:
			pill_lbl.text = tr("Mondlicht offen (+60 ◆)")
			pill_lbl.add_theme_color_override("font_color", Color("d8c8ff"))

	_refresh_chests()
	_refresh_detail()


func _is_act_unlocked(aid: int) -> bool:
	var maps: Array = CampaignCatalog.act_info(aid)["maps"]
	return not maps.is_empty() and CampaignProgress.is_unlocked(profile, String(maps[0]))


func _act_claimable_chests(aid: int) -> int:
	var count := 0
	var chests: Array = CampaignCatalog.act_info(aid)["chests"]
	for i in chests.size():
		if CampaignProgress.can_claim_chest(profile, aid, i):
			count += 1
	return count


func _refresh_chests() -> void:
	var act := CampaignCatalog.act_info(_active_act)
	var earned := CampaignProgress.act_stars(profile, _active_act)
	_act_star_label.text = tr("Akt %s: %s (%d / 9 Sterne)") % [ACT_ROMAN[_active_act - 1], tr(String(act["name"])), earned]
	_act_star_label.tooltip_text = tr(String(act["subtitle"]))
	_act_star_bar.value = earned / 9.0
	var chests: Array = act["chests"]
	for i in _chest_buttons.size():
		var cb: Button = _chest_buttons[i]
		var chest: Dictionary = chests[i]
		var need := int(chest["stars"])
		var claimed := CampaignProgress.is_chest_claimed(profile, _active_act, i)
		var ready := CampaignProgress.can_claim_chest(profile, _active_act, i)
		var prize := _chest_headline(chest)
		if claimed:
			cb.text = tr("Abgeholt")
		elif ready:
			cb.text = tr("Öffnen! (%d ★)") % need
		else:
			cb.text = "%d ★ · %s" % [need, prize]
		cb.icon = TalUi.icon_texture("chest_big_open" if claimed else "chest_big")
		cb.theme_type_variation = &"GoldKnopf" if ready else (&"PergamentKnopf" if not claimed and earned > 0 else &"")
		cb.disabled = not ready
		cb.tooltip_text = _chest_tooltip(chest)


func _chest_headline(chest: Dictionary) -> String:
	var relic := String(chest.get("relic", ""))
	if not relic.is_empty() and RelicCatalog.ALL.has(relic):
		return tr(String(RelicCatalog.ALL[relic]["name"]))
	return "+%d ◆" % int(chest.get("crystals", 0))


func _chest_tooltip(chest: Dictionary) -> String:
	var parts: Array[String] = []
	if int(chest.get("gold", 0)) > 0:
		parts.append("+%s %s" % [TalFormat.number(int(chest["gold"])), tr("Gold")])
	if int(chest.get("essence", 0)) > 0:
		parts.append("+%d %s" % [int(chest["essence"]), tr("Essenz")])
	if int(chest.get("crystals", 0)) > 0:
		parts.append("+%d %s" % [int(chest["crystals"]), tr("Kristalle")])
	if int(chest.get("shards", 0)) > 0:
		parts.append("+%d %s" % [int(chest["shards"]), tr("Splitter")])
	var relic := String(chest.get("relic", ""))
	if not relic.is_empty() and RelicCatalog.ALL.has(relic):
		parts.append("%s: %s" % [tr("Relikt"), tr(String(RelicCatalog.ALL[relic]["name"]))])
	var monster := String(chest.get("monster", ""))
	if not monster.is_empty() and MonsterCatalog.ALL.has(monster):
		parts.append("%s: %s" % [tr("Monster"), tr(MonsterCatalog.stage_name(monster, 1))])
	return " · ".join(parts)


func _refresh_detail() -> void:
	var def: Dictionary = MapData.MAPS[selected]
	var stage := CampaignCatalog.stage_info(selected)
	var npc := CampaignCatalog.npc_info(String(stage["npc"]))
	var open := CampaignProgress.is_unlocked(profile, selected)
	var stars := CampaignProgress.stars_for(profile, selected)
	var boss_id := String(def["boss"])

	_stage_title.text = "%s · %s" % [MapData.stage_code(selected), tr(String(def["name"]))]
	var sub := tr("Akt %d · %d Wellen · Rekord: %d") % [int(def["act"]), int(def["waves"]), CampaignProgress.map_best_wave(profile, selected)]
	if not boss_id.is_empty() and EnemyCatalog.ALL.has(boss_id):
		sub += " · " + tr("Wächter: %s") % tr(String(EnemyCatalog.ALL[boss_id]["name"]))
	_stage_sub.text = sub

	_preview.set_map(selected, not open)
	_preview.tooltip_text = tr(String(def["mechanic"]))

	# Karten-Legende (Sonderplätze, Nebeltore, Gefahren)
	TalUi.clear(_legend_row)
	var legend := TalMapPreview.legend_items(MapData.new(selected))
	for item: Dictionary in legend.slice(0, 3):
		var chip := TalUi.hbox(4)
		var dot := ColorRect.new()
		dot.custom_minimum_size = Vector2(12, 12)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot.color = item["color"]
		chip.add_child(dot)
		chip.add_child(TalUi.label(String(item["text"]), "Tinte", 14))
		_legend_row.add_child(chip)

	_npc_icon.texture = TalUi.icon_texture(String(npc.get("icon", "spring")))
	_npc_icon.self_modulate = (npc.get("color", Color.WHITE) as Color).lightened(0.25)
	_npc_badge.text = "%s (%s)" % [tr(String(npc["name"])), tr(String(npc["title"]))]
	_npc_tip.text = tr(String(stage["tip"]))

	# Hauptgegner & Boss der Karte (kompakt, sprengt nie die 436-px-Spalte)
	TalUi.clear(_enemies_row)
	_enemies_row.add_child(TalUi.label(tr("Gegner:"), "TinteLeise", 14))
	var enemies := CampaignCatalog.key_enemies(selected)
	var shown_enemies: Array[String] = []
	var char_budget := 0
	if not boss_id.is_empty() and EnemyCatalog.ALL.has(boss_id):
		shown_enemies.append(boss_id)
		char_budget += tr(String(EnemyCatalog.ALL[boss_id]["name"])).length()
	for eid: String in enemies:
		if shown_enemies.has(eid) or shown_enemies.size() >= 3 or not EnemyCatalog.ALL.has(eid):
			continue
		var ename := tr(String(EnemyCatalog.ALL[eid]["name"]))
		if shown_enemies.size() >= 2 and char_budget + ename.length() > 28:
			continue
		shown_enemies.append(eid)
		char_budget += ename.length()
	var pill_style := StyleBoxFlat.new()
	pill_style.bg_color = Color(0.20, 0.13, 0.08, 0.92)
	pill_style.border_color = Color("b68a42")
	pill_style.set_border_width_all(1)
	pill_style.set_corner_radius_all(8)
	pill_style.content_margin_left = 7
	pill_style.content_margin_right = 8
	pill_style.content_margin_top = 3
	pill_style.content_margin_bottom = 3
	for eid: String in shown_enemies:
		if not EnemyCatalog.ALL.has(eid):
			continue
		var edef: Dictionary = EnemyCatalog.ALL[eid]
		var is_b := EnemyCatalog.is_boss_id(eid)
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", pill_style)
		var row := TalUi.hbox(4)
		chip.add_child(row)
		var orb := TalUi.icon("skull_mist", 18 if not is_b else 20)
		orb.self_modulate = (edef["color"] as Color).lightened(0.38)
		row.add_child(orb)
		var elbl := TalUi.label(tr(String(edef["name"])), "Titel" if is_b else "Label", 13)
		row.add_child(elbl)
		var tip_lines: Array[String] = [tr(String(edef["name"]))]
		var weak: Array = edef.get("weak", [])
		if not weak.is_empty():
			tip_lines.append(tr("Schwach: %s") % TalInfo.element_list(weak))
		var traits := TalInfo.trait_names(eid)
		if not traits.is_empty():
			tip_lines.append(traits)
		chip.tooltip_text = "\n".join(tip_lines)
		_enemies_row.add_child(chip)

	# Empfohlene Elemente & Abgleich mit dem Team
	TalUi.clear(_elements_row)
	_elements_row.add_child(TalUi.label(tr("Empfohlen:"), "TinteLeise", 14))
	var team_elems: Array[String] = []
	for mid: String in profile.team:
		if MonsterCatalog.ALL.has(mid):
			team_elems.append(String(MonsterCatalog.ALL[mid]["element"]))
	var elem_list: Array = stage["elements"]
	var icon_sz := 20.0 if elem_list.size() > 4 else 23.0
	var check_sz := 13.0 if elem_list.size() > 4 else 16.0
	for el: String in elem_list:
		var chip := TalUi.hbox(1)
		chip.tooltip_text = TalInfo.element_name(el)
		chip.add_child(TalUi.icon(TalInfo.element_icon(el), icon_sz))
		if team_elems.has(el):
			chip.add_child(TalUi.icon("check", check_sz))
		_elements_row.add_child(chip)
	team_button.text = "%s (%d/%d)" % [tr("Team"), profile.team.size(), TalInfo.team_limit(profile)]

	_star_goal_label.text = tr("★ Sieg · ★★ ab %d Leben · ★★★ volle %d Leben") % [CampaignCatalog.STAR_TWO_LIVES, CampaignCatalog.STAR_THREE_LIVES]

	var ml: Dictionary = stage["moonlight"]
	if moonlight:
		_reward_label.text = "%s: %s" % [tr(String(ml["name"])), tr(String(ml["desc"]))]
		_reward_label.add_theme_color_override("font_color", Color("58357a"))
	elif stars == 0:
		var fc: Dictionary = stage.get("first_clear", {})
		var bonus := tr("Erstabschluss: +%d Kristalle, +%d Essenz") % [int(fc.get("crystals", 0)), int(fc.get("essence", 0))]
		var m_id := String(fc.get("monster", ""))
		if not m_id.is_empty() and MonsterCatalog.ALL.has(m_id):
			bonus += " · " + tr("Neu: %s") % tr(MonsterCatalog.stage_name(m_id, 1))
		_reward_label.text = bonus
		_reward_label.add_theme_color_override("font_color", TalTheme.GRUEN_TINTE)
	else:
		var moon_done := CampaignProgress.has_moonlight(profile, selected)
		_reward_label.text = tr("Mondlicht-Prüfung bestanden!") if moon_done else tr("Sterne: %d / 3 · Mondlicht offen (+60 Kristalle)") % stars
		_reward_label.add_theme_color_override("font_color", TalTheme.TINTE)

	_campaign_mode_btn.theme_type_variation = &"PergamentKnopf" if moonlight else &"GoldKnopf"
	_moonlight_mode_btn.theme_type_variation = &"GoldKnopf" if moonlight else &"PergamentKnopf"
	_moonlight_mode_btn.disabled = stars == 0
	_moonlight_mode_btn.text = tr("Mondlicht ✓") if CampaignProgress.has_moonlight(profile, selected) else tr("Mondlicht")
	_moonlight_mode_btn.tooltip_text = tr("Schaffe die Karte zuerst für die Mondlicht-Prüfung.") if stars == 0 else ("%s: %s" % [tr(String(ml["name"])), tr(String(ml["desc"]))])

	if profile.relics.is_empty():
		_relic_button.text = tr("Relikte ab Akt-I-Truhe (9 ★)")
		_relic_button.disabled = true
		_relic_button.tooltip_text = tr("Sammle 9 Sterne in einem Akt, um ein mächtiges Quell-Relikt freizuschalten.")
	else:
		_relic_button.disabled = false
		if profile.active_relic.is_empty():
			_relic_button.text = tr("Relikt: Ohne Relikt (antippen)")
			_relic_button.icon = TalUi.icon_texture("star_empty")
			_relic_button.tooltip_text = tr("Tippe, um eines deiner Quell-Relikte auszurüsten.")
		else:
			var rdef: Dictionary = RelicCatalog.ALL[profile.active_relic]
			_relic_button.text = "%s: %s" % [tr("Relikt"), tr(String(rdef["name"]))]
			_relic_button.icon = TalUi.icon_texture(String(rdef["icon"]))
			_relic_button.tooltip_text = tr(String(rdef["desc"]))

	select_button.disabled = not open
	fight_button.disabled = not open
	if not open:
		var prev := CampaignCatalog.prev_map(selected)
		fight_button.add_theme_font_size_override("font_size", 19)
		fight_button.text = tr("Ab %s") % (tr(String(MapData.MAPS[prev]["name"])) if not prev.is_empty() else tr("Welle %d") % int(def["unlock_wave"]))
	else:
		fight_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KNOPF)
		fight_button.text = tr("Mondlicht starten") if moonlight else tr("In den Kampf")


func _claim_chest(tier: int) -> void:
	var reward := CampaignProgress.claim_chest(profile, _active_act, tier)
	if reward.is_empty():
		return
	if is_inside_tree():
		get_tree().call_group("klang", "ui", "muenzen")
	var items: Array[String] = []
	if int(reward.get("gold", 0)) > 0:
		items.append("+%s %s" % [TalFormat.number(int(reward["gold"])), tr("Gold")])
	if int(reward.get("essence", 0)) > 0:
		items.append("+%d %s" % [int(reward["essence"]), tr("Essenz")])
	if int(reward.get("crystals", 0)) > 0:
		items.append("+%d %s" % [int(reward["crystals"]), tr("Kristalle")])
	var got_relic := String(reward.get("relic", ""))
	if not got_relic.is_empty() and RelicCatalog.ALL.has(got_relic):
		items.append("%s: %s!" % [tr("Neues Relikt"), tr(String(RelicCatalog.ALL[got_relic]["name"]))])
	var got_monster := String(reward.get("monster", ""))
	if not got_monster.is_empty() and MonsterCatalog.ALL.has(got_monster):
		items.append("%s: %s!" % [tr("Neues Monster"), tr(MonsterCatalog.stage_name(got_monster, 1))])
	_chest_toast.text = " · ".join(items)
	_chest_toast.visible = not items.is_empty()
	TalUi.pop(_chest_buttons[tier], 0.16)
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
	_active_act = clampi(aid, 1, CampaignCatalog.ACTS.size())
	var maps: Array = CampaignCatalog.act_info(_active_act)["maps"]
	if not maps.has(selected):
		var chosen_id := String(maps[0])
		for mid: String in maps:
			if CampaignProgress.is_unlocked(profile, mid):
				chosen_id = mid
				if CampaignProgress.stars_for(profile, mid) == 0:
					break
		selected = chosen_id
		if CampaignProgress.stars_for(profile, selected) == 0:
			moonlight = false
	_chest_toast.visible = false
	_refresh_all()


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


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if event.is_echo() or not event.is_pressed() or not is_visible_in_tree() or not _is_topmost():
		return
	if event is InputEventKey:
		var key := (event as InputEventKey).keycode
		var ids := MapData.ids()
		var idx := ids.find(selected)
		if key == KEY_LEFT and idx > 0:
			get_viewport().set_input_as_handled()
			inspect(String(ids[idx - 1]))
		elif key == KEY_RIGHT and idx >= 0 and idx + 1 < ids.size():
			get_viewport().set_input_as_handled()
			inspect(String(ids[idx + 1]))
		elif key in [KEY_ENTER, KEY_KP_ENTER] and CampaignProgress.is_unlocked(profile, selected):
			get_viewport().set_input_as_handled()
			_start_selected_battle()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and profile != null and _stars_label != null:
		_refresh_all()


## Kompakte 15-Orte-Reiseleiste über alle 5 Akte hinweg.
class _JourneyStrip extends Control:
	var profile: Profile
	var selected: String
	var active_act: int = 1

	func _init(p_profile: Profile, p_selected: String) -> void:
		profile = p_profile
		selected = p_selected
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var zone_w := w / 5.0
		var font := TalTheme.font(0.8)
		for i in CampaignCatalog.ACTS.size():
			var act: Dictionary = CampaignCatalog.ACTS[i]
			var x0 := i * zone_w
			var col: Color = act["color"]
			var bg := Rect2(x0 + 2.0, 0.0, zone_w - 4.0, h)
			var is_active := (i + 1) == active_act
			draw_rect(bg, Color(col.r, col.g, col.b, 0.24 if is_active else 0.10), true)
			if is_active:
				draw_rect(Rect2(x0 + 4.0, 0.0, zone_w - 8.0, 3.0), TalTheme.MESSING_HELL, true)
			var title := "%s · %s" % [ACT_ROMAN[i], tr(String(act["name"]))]
			draw_string(font, Vector2(x0 + 8.0, 15.0), title, HORIZONTAL_ALIGNMENT_LEFT, zone_w - 16.0, 13,
				TalTheme.MESSING_HELL if is_active else TalTheme.SCHRIFT_LEISE)

		# Verbindungslinie zwischen allen 15 Orten
		var ids := MapData.ids()
		var py := h - 19.0
		for i in range(1, ids.size()):
			var a_id := String(ids[i - 1])
			var b_id := String(ids[i])
			var ax := (int(MapData.MAPS[a_id]["act"]) - 1) * zone_w + (0.19 + (int(MapData.MAPS[a_id]["stage"]) - 1) * 0.31) * zone_w
			var bx := (int(MapData.MAPS[b_id]["act"]) - 1) * zone_w + (0.19 + (int(MapData.MAPS[b_id]["stage"]) - 1) * 0.31) * zone_w
			var cleared := CampaignProgress.stars_for(profile, a_id) > 0
			var open := CampaignProgress.is_unlocked(profile, b_id)
			draw_line(Vector2(ax, py), Vector2(bx, py), Color("1c1008", 0.75), 6.0, true)
			draw_line(Vector2(ax, py), Vector2(bx, py), Color("ffd45a") if cleared else (Color("d9c193") if open else Color("6a6478", 0.5)), 3.0, true)


## Gemaltes Akt-Panorama mit Biom-Kulisse, Überschrift und gewundenem Reisepfad zwischen den 3 Orts-Karten.
class _ActPanorama extends Control:
	const PALETTES: Dictionary = {
		1: {"sky": Color("d9ebba"), "far": Color("88b86a"), "mid": Color("659e4c"), "ground": Color("7bb054"), "water": Color("5fc6dc")},
		2: {"sky": Color("b8dce8"), "far": Color("5e849c"), "mid": Color("476c82"), "ground": Color("568678"), "water": Color("7be0f2")},
		3: {"sky": Color("242b54"), "far": Color("353e74"), "mid": Color("2a4468"), "ground": Color("263a5c"), "water": Color("68c8e8")},
		4: {"sky": Color("f0cfa0"), "far": Color("b86c3c"), "mid": Color("965232"), "ground": Color("b67838"), "water": Color("f4a044")},
		5: {"sky": Color("395884"), "far": Color("6488b4"), "mid": Color("7ca4cc"), "ground": Color("8cb4d8"), "water": Color("aef6ec")},
	}

	var profile: Profile
	var selected: String
	var active_act: int = 1

	func _init(p_profile: Profile, p_selected: String, p_act: int) -> void:
		profile = p_profile
		selected = p_selected
		active_act = p_act
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var pal: Dictionary = PALETTES.get(active_act, PALETTES[1])
		var dark_act := active_act in [3, 5]

		# Himmel und gestaffelte Bergketten des Bioms
		draw_rect(Rect2(0, 0, w, h), pal["sky"] as Color, true)
		draw_circle(Vector2(w * 0.82, h * 0.18), h * 0.22, Color(1.0, 0.96, 0.78, 0.26 if dark_act else 0.44))
		if active_act == 3:
			draw_circle(Vector2(w * 0.82, h * 0.17), 34.0, Color("fff6d2", 0.88))
			draw_circle(Vector2(w * 0.835, h * 0.155), 28.0, pal["sky"] as Color)
		elif active_act == 5:
			var aurora := PackedVector2Array([
				Vector2(w * 0.08, h * 0.22), Vector2(w * 0.32, h * 0.12),
				Vector2(w * 0.62, h * 0.20), Vector2(w * 0.92, h * 0.10),
			])
			draw_polyline(aurora, Color("9ff0e4", 0.30), 22.0, true)
			draw_polyline(aurora, Color("d2b8ff", 0.24), 10.0, true)

		draw_colored_polygon(PackedVector2Array([
			Vector2(0, h), Vector2(0, h * 0.46), Vector2(w * 0.18, h * 0.30),
			Vector2(w * 0.40, h * 0.42), Vector2(w * 0.64, h * 0.26),
			Vector2(w * 0.86, h * 0.36), Vector2(w, h * 0.24), Vector2(w, h),
		]), pal["far"] as Color)

		draw_colored_polygon(PackedVector2Array([
			Vector2(0, h), Vector2(0, h * 0.62), Vector2(w * 0.26, h * 0.50),
			Vector2(w * 0.54, h * 0.58), Vector2(w * 0.78, h * 0.46),
			Vector2(w, h * 0.54), Vector2(w, h),
		]), pal["mid"] as Color)

		draw_colored_polygon(PackedVector2Array([
			Vector2(0, h), Vector2(0, h * 0.78), Vector2(w * 0.35, h * 0.72),
			Vector2(w * 0.70, h * 0.79), Vector2(w, h * 0.70), Vector2(w, h),
		]), pal["ground"] as Color)

		# Flusslauf / Wolkenstrom durch das Tal
		var stream := PackedVector2Array([
			Vector2(0.0, h * 0.88), Vector2(w * 0.24, h * 0.80), Vector2(w * 0.48, h * 0.86),
			Vector2(w * 0.74, h * 0.76), Vector2(w, h * 0.66),
		])
		draw_polyline(stream, Color((pal["water"] as Color).r, (pal["water"] as Color).g, (pal["water"] as Color).b, 0.44), 18.0, true)
		draw_polyline(stream, Color(1, 1, 1, 0.26), 6.0, true)

		# Reisepfad zwischen den 3 Orten des Akts (inkl. Ein- und Ausgang zum Nachbar-Akt)
		var act := CampaignCatalog.act_info(active_act)
		var maps: Array = act["maps"]
		var pts: Array[Vector2] = []
		for s_i in 3:
			var anc := STAGE_ANCHORS[s_i]
			var cx := clampf(anc.x * w, 68.0 + CARD_SIZE.x * 0.5, w - 68.0 - CARD_SIZE.x * 0.5)
			var cy := clampf(anc.y * h, 82.0 + CARD_SIZE.y * 0.5, h - 14.0 - CARD_SIZE.y * 0.5)
			pts.append(Vector2(cx, cy))

		if active_act > 1:
			var entry_pt := Vector2(0.0, pts[0].y + 24.0)
			draw_line(entry_pt, pts[0], Color("2b1d14", 0.55), 14.0, true)
			draw_line(entry_pt, pts[0], Color("ffd45a") if CampaignProgress.is_unlocked(profile, String(maps[0])) else Color("8a8496", 0.55), 7.0, true)

		for i in range(1, pts.size()):
			var prev_id := String(maps[i - 1])
			var next_id := String(maps[i])
			var cleared := CampaignProgress.stars_for(profile, prev_id) > 0
			var open := CampaignProgress.is_unlocked(profile, next_id)
			var mid := pts[i - 1].lerp(pts[i], 0.5) + Vector2(0.0, -24.0 if i == 1 else 22.0)
			var curve := PackedVector2Array([pts[i - 1], mid, pts[i]])
			draw_polyline(curve, Color("2b1d14", 0.62), 15.0, true)
			draw_polyline(curve, Color("ffd45a") if cleared else (Color("f0dfb8") if open else Color("7c788a", 0.55)), 8.0, true)

		if active_act < CampaignCatalog.ACTS.size():
			var exit_pt := Vector2(w, pts[2].y - 18.0)
			var act_cleared := CampaignProgress.stars_for(profile, String(maps[2])) > 0
			draw_line(pts[2], exit_pt, Color("2b1d14", 0.55), 14.0, true)
			draw_line(pts[2], exit_pt, Color("ffd45a") if act_cleared else Color("8a8496", 0.45), 7.0, true)

		# Akt-Überschrift und Untertitel oben links im Panorama
		var banner := StyleBoxFlat.new()
		banner.bg_color = Color(0.14, 0.09, 0.05, 0.80)
		banner.border_color = Color("d8a94a", 0.72)
		banner.set_border_width_all(2)
		banner.set_corner_radius_all(12)
		draw_style_box(banner, Rect2(16.0, 12.0, minf(560.0, w - 32.0), 62.0))

		var font_bold := TalTheme.font(0.9)
		var font_reg := TalTheme.font(0.4)
		var title := "%s · %s" % [tr("Akt %s") % ACT_ROMAN[active_act - 1], tr(String(act["name"]))]
		var subtitle := tr(String(act["subtitle"]))
		draw_string(font_bold, Vector2(30.0, 38.0), title, HORIZONTAL_ALIGNMENT_LEFT, 530.0, 22, TalTheme.MESSING_HELL)
		draw_string(font_reg, Vector2(30.0, 61.0), subtitle, HORIZONTAL_ALIGNMENT_LEFT, 530.0, 15, TalTheme.SCHRIFT_LEISE)

		# Sanfter Leuchtrahmen um die aktuell gewählte Orts-Karte
		for s_i in maps.size():
			if String(maps[s_i]) == selected:
				var glow := StyleBoxFlat.new()
				glow.draw_center = false
				glow.border_color = Color("ffd45a")
				glow.set_border_width_all(4)
				glow.set_corner_radius_all(20)
				glow.shadow_color = Color(1.0, 0.82, 0.30, 0.45)
				glow.shadow_size = 12
				draw_style_box(glow, Rect2(pts[s_i] - CARD_SIZE * 0.5 - Vector2(5, 5), CARD_SIZE + Vector2(10, 10)))
