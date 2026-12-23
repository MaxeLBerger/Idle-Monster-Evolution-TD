class_name TalMapScreen
extends TalScreen
## Die Kampagne des Quelltals: 5 Akte, 15 aufbereitete Orte mit Kartenvorschau, Reiseleiste, Akt-Truhen und Reise-Brief.

signal chosen(id: String)
signal battle_started(id: String, moonlight: bool)
signal changed
signal team_requested

const ACT_ROMAN: Array[String] = ["I", "II", "III", "IV", "V"]
const CARD_SIZE := Vector2(248, 258)
## Positionen der 3 Orts-Karten im Akt-Panorama (Anteil an Breite/Höhe).
const STAGE_ANCHORS: Array[Vector2] = [
	Vector2(0.19, 0.60),
	Vector2(0.50, 0.39),
	Vector2(0.81, 0.56),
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
var _journey_strip: GridContainer
var _canvas: _ActPanorama
var _prev_act_btn: Button
var _next_act_btn: Button
var _travel: PanelContainer
var _travel_btn: Button
var _photo_btn: Button
var _photo: TextureRect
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
	_travel_btn = TalUi.button("Schnellreise", "map", "PergamentKnopf", Vector2(178, 64))
	_travel_btn.add_theme_font_size_override("font_size", 17)
	_travel_btn.add_theme_constant_override("icon_max_width", 26)
	_travel_btn.pressed.connect(func() -> void:
		_travel.visible = not _travel.visible
		_photo_btn.visible = not _travel.visible)
	_canvas.add_child(_travel_btn)
	_travel = TalUi.panel("Plakette")
	_canvas.add_child(_travel)
	_travel.hide()
	_journey_strip = GridContainer.new()
	_journey_strip.columns = 3
	_travel.add_child(_journey_strip)
	_photo = TextureRect.new()
	_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_photo.mouse_filter = Control.MOUSE_FILTER_STOP
	_canvas.add_child(_photo)
	_photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_photo.hide()
	_photo_btn = TalUi.button("Spielfeld", "map", "PergamentKnopf", Vector2(178, 64))
	_photo_btn.add_theme_font_size_override("font_size", 17)
	_photo_btn.add_theme_constant_override("icon_max_width", 26)
	_photo_btn.pressed.connect(func() -> void: _show_field(not _photo.visible))
	_canvas.add_child(_photo_btn)
	_build_world_pins()
	_layout_stage_cards()

	# 3. Untere Akt-Truhen-Leiste
	left_col.add_child(_build_chest_bar())

	# 4. Rechter Reise-Brief
	main_row.add_child(_build_detail_sheet())

	_refresh_all()


func _ready() -> void:
	super()
	start_journey()
	TalUi.focus(fight_button if CampaignProgress.is_unlocked(profile, selected) else choose_buttons.get(selected))


## Nach dem ersten Sieg wandert das Licht von der geschafften zur nächsten Karte. Gewählt bleibt dabei
## die nächste; liegt sie im folgenden Akt, zeigt das Panorama bis zur Ankunft noch den alten.
func start_journey() -> void:
	if not profile.has_meta("reise_von"):
		return
	var origin := String(profile.get_meta("reise_von"))
	profile.remove_meta("reise_von")
	if ValleyView.calm_motion or not is_inside_tree() or not MapData.MAPS.has(origin):
		return
	var from_act := int(MapData.MAPS[origin]["act"])
	var target := selected
	var target_act := _active_act
	_active_act = from_act
	_refresh_all()
	_canvas.travel(origin).finished.connect(func() -> void:
		# Wer inzwischen selbst geblättert hat, bleibt dort.
		if target_act != from_act and _active_act == from_act and selected == target:
			_active_act = target_act
			_refresh_all())


func refresh() -> void:
	_show_field(false)


## Wählt die Karte fürs Lager und schließt das Fenster. false, wenn sie noch gesperrt ist.
func choose(id: String) -> bool:
	if not CampaignProgress.is_unlocked(profile, id):
		return false
	selected = id
	chosen.emit(id)
	close()
	return true


func _show_field(showing: bool) -> void:
	_photo.texture = load("res://assets/ui/kampagne/felder/%s.webp" % selected) if showing else null
	_photo.visible = showing
	_photo_btn.text = tr("Reisekarte") if showing else tr("Spielfeld")
	_canvas.showing_field = showing
	_canvas.queue_redraw()
	for control: Control in _canvas.get_children():
		if control != _photo and control != _photo_btn:
			control.visible = false
	if not showing:
		_travel_btn.show()
		_refresh_all()


func inspect(id: String) -> void:
	if not MapData.MAPS.has(id):
		return
	selected = id
	_active_act = int(MapData.MAPS[id]["act"])
	if CampaignProgress.stars_for(profile, id) == 0:
		moonlight = false
	_chest_toast.visible = false
	_show_field(false)


func _build_world_pins() -> void:
	world_pins.clear()
	for id: String in MapData.ids():
		var pin := Button.new()
		pin.custom_minimum_size = Vector2(0, 76)
		pin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pin.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pin.icon = CampaignArt.place(id)
		pin.expand_icon = true
		pin.add_theme_constant_override("icon_max_width", 64)
		pin.clip_text = true
		pin.focus_mode = Control.FOCUS_ALL
		pin.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pin.add_theme_font_size_override("font_size", 17)
		pin.pressed.connect(func() -> void: inspect(id))
		_journey_strip.add_child(pin)
		world_pins[id] = pin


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


func _build_stage_cards() -> void:
	for id: String in MapData.ids():
		var card := Button.new()
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.focus_mode = Control.FOCUS_ALL
		card.accessibility_name = tr(String(MapData.MAPS[id]["name"]))
		for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			card.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		card.pressed.connect(func() -> void: inspect(id))
		card.focus_entered.connect(_canvas.queue_redraw)
		card.focus_exited.connect(_canvas.queue_redraw)
		card.mouse_entered.connect(_canvas.queue_redraw)
		card.mouse_exited.connect(_canvas.queue_redraw)
		_canvas.add_child(card)
		choose_buttons[id] = card
	_canvas.cards = choose_buttons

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
		goal_button.size = Vector2(186, 64)
		goal_button.position = Vector2(w - 202.0, 14.0)
	if _travel_btn != null:
		_travel_btn.position = Vector2(w - 394, 14)
		_photo_btn.position = Vector2(16, h - 78)
		_travel.position = Vector2(18, 88)
		_travel.size = Vector2(w - 36, h - 108)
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
	select_button = TalUi.button("Wählen", "", "", Vector2(104, TalTheme.ZIEL))
	select_button.tooltip_text = tr("Ort für das Lager vormerken")
	select_button.pressed.connect(func() -> void: choose(selected))
	btn_row.add_child(select_button)

	fight_button = TalUi.button("In den Kampf", "swords", "GoldKnopf", Vector2(248, TalTheme.ZIEL))
	fight_button.clip_text = true
	fight_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	_photo_btn.visible = not _travel.visible
	var total := CampaignProgress.total_stars(profile)
	var bonus_pct := roundi(CampaignProgress.idle_star_bonus(profile) * 100.0)
	_stars_label.text = "%d / %d" % [total, CampaignCatalog.max_stars()]
	_stars_plate.tooltip_text = tr("Kampagnen-Sterne: +%d %% Dauer-Bonus auf die Schatztruhe") % bonus_pct

	var frontier := CampaignProgress.recommended_map(profile)
	goal_button.visible = selected != frontier and not _photo.visible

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
	_travel.hide()
	for id: String in world_pins:
		var pin: Button = world_pins[id]
		var open := CampaignProgress.is_unlocked(profile, id)
		var stars := CampaignProgress.stars_for(profile, id)
		var code := MapData.stage_code(id)
		pin.text = code + "  " + tr(String(MapData.MAPS[id].name)) + ("  ★%d" % stars if stars > 0 else "")
		if id == selected:
			_style_world_pin(pin, TalTheme.Knopf.GOLD, true)
		elif id == frontier:
			_style_world_pin(pin, TalTheme.Knopf.GRUEN, false)
		elif open:
			_style_world_pin(pin, TalTheme.Knopf.PERGAMENT, true)
		else:
			_style_world_pin(pin, TalTheme.Knopf.HOLZ, false)
		var font_size := 17
		while font_size > 13 and pin.get_theme_font("font").get_string_size(pin.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > 248:
			font_size -= 1
		pin.add_theme_font_size_override("font_size", font_size)
		pin.tooltip_text = "%s · %s" % [code, tr(String(MapData.MAPS[id]["name"]))]
	_journey_strip.queue_redraw()

	# Akt-Panorama & Orts-Karten aktualisieren
	_canvas.selected = selected
	_canvas.active_act = _active_act
	_canvas.queue_redraw()
	_prev_act_btn.visible = _active_act > 1 and not _photo.visible
	_next_act_btn.visible = _active_act < CampaignCatalog.ACTS.size() and not _photo.visible

	for id: String in choose_buttons:
		var def: Dictionary = MapData.MAPS[id]
		var card: Button = choose_buttons[id]
		var in_act := int(def["act"]) == _active_act
		card.visible = in_act and not _photo.visible
		card.tooltip_text = "%s · %s" % [MapData.stage_code(id), tr(String(def["name"]))]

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
	for eid: String in enemies:
		var chip := Button.new()
		chip.icon = CampaignArt.portrait(eid)
		chip.expand_icon = true
		chip.custom_minimum_size = Vector2(64, 64)
		chip.add_theme_constant_override("icon_max_width", 58)
		chip.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		var secret := EnemyCatalog.is_boss_id(eid) and not profile.seen_enemies.has(eid)
		if secret:
			chip.self_modulate = Color("372c44")
		var enemy: Dictionary = EnemyCatalog.ALL[eid]
		chip.tooltip_text = tr(String(enemy.name)) + (" · ?" if secret else "\n" + tr(String(enemy.desc)))
		chip.pressed.connect(func() -> void:
			var book := open_chronicle()
			book.select_enemy(eid))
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
	# Gesperrt braucht der Hinweis, ab wo es weitergeht, die ganze Zeile.
	select_button.visible = open
	fight_button.disabled = not open
	if not open:
		var prev := CampaignCatalog.prev_map(selected)
		fight_button.add_theme_font_size_override("font_size", 19)
		fight_button.text = tr("Ab %s") % (tr(String(MapData.MAPS[prev]["name"])) if not prev.is_empty() else tr("Welle %d") % int(def["unlock_wave"]))
	else:
		fight_button.add_theme_font_size_override("font_size", 20 if moonlight else TalTheme.SCHRIFT_KNOPF)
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
	_show_field(false)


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
	if is_visible_in_tree() and _is_topmost() and (_travel.visible or _photo.visible) and event.is_action_pressed("ui_cancel"):
		_show_field(false)
		get_viewport().set_input_as_handled()
		return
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
	if what == NOTIFICATION_TRANSLATION_CHANGED and profile != null and _travel != null and fight_button != null:
		_refresh_all()


class _ActPanorama extends Control:
	var profile: Profile
	var selected: String
	var active_act: int
	var cards: Dictionary
	var showing_field := false
	var journey := ""
	var progress := 1.0

	func _init(p_profile: Profile, id: String, act: int) -> void:
		profile = p_profile
		selected = id
		active_act = act

	func travel(id: String) -> Tween:
		journey = id
		progress = 0.0
		var tween := create_tween()
		tween.tween_method(func(t: float) -> void:
			progress = t
			queue_redraw(), 0.0, 1.0, 1.35)
		return tween

	func _plate(pos: Vector2, width: float, height: float, text: String, font_size: int, lit := false) -> void:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("ffe6a2") if lit else Color("261710ec")
		style.border_color = Color("f6cb74")
		style.set_border_width_all(2)
		style.set_corner_radius_all(roundi(height * 0.38))
		style.shadow_color = Color("160d16a0")
		style.shadow_size = 5
		draw_style_box(style, Rect2(pos - Vector2(width, height) * 0.5, Vector2(width, height)))
		draw_string(TalTheme.font(0.9), pos + Vector2(6 - width * 0.5, font_size * 0.34), text, HORIZONTAL_ALIGNMENT_CENTER, width - 12, font_size, Color("432515") if lit else Color("fff3d6"))

	func _draw() -> void:
		if showing_field:
			draw_rect(Rect2(Vector2.ZERO, size), Color("201724"))
			return
		if cards.is_empty():
			return
		var act := CampaignCatalog.act_info(active_act)
		var maps: Array = act.maps
		var slice := CampaignArt.region(CampaignArt.VISTAS, 1, 0, active_act - 1)
		slice = slice.grow_individual(-slice.size.x * 0.13, 0, -slice.size.x * 0.13, 0)
		draw_texture_rect_region(CampaignArt.VISTAS, Rect2(Vector2.ZERO, size), slice)
		draw_rect(Rect2(Vector2.ZERO, size), Color("17102132"))
		var title := "%s · %s" % [tr("Akt %s") % ACT_ROMAN[active_act - 1], tr(String(act.name))]
		var width := minf(size.x - 435, TalTheme.font(0.9).get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 52)
		var font_size := 27
		while font_size > 18 and TalTheme.font(0.9).get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width - 18:
			font_size -= 1
		_plate(Vector2(24 + width * 0.5, 48), width, 60, title, font_size)
		var points: Array[Vector2] = []
		for id: String in maps:
			points.append((cards[id] as Button).get_rect().get_center() - Vector2(0, 20))
		for i in 3:
			var a := points[i]
			var b := points[i + 1] if i < 2 else Vector2(size.x + 12, a.y - 100)
			if i == 2 and active_act == 5:
				b = points[0] + Vector2(0, -180)
			var bend := (b - a) * Vector2(0.55, -0.15)
			var line := PackedVector2Array()
			for k in 49:
				line.append(a.bezier_interpolate(a + bend, b - bend, b, k / 48.0))
			var won := CampaignProgress.stars_for(profile, maps[i]) > 0
			if i < 2 or (won and active_act < 5):
				draw_polyline(line, Color("2a160eb8"), 15, true)
				for k in range(0, 49, 2):
					draw_circle(line[k], 4.4, Color("ffdb67") if won else Color("fff4d8"), true, -1, true)
			if maps[i] == journey and progress < 1:
				var p := a.bezier_interpolate(a + bend, b - bend, b, progress)
				for r in [24, 14, 8]:
					draw_circle(p, r, Color("ffdf67", 0.24 if r > 8 else 1.0))
		for i in 3:
			_draw_place(maps[i], points[i], i)

	func _draw_place(id: String, p: Vector2, col: int) -> void:
		var card: Button = cards[id]
		var open := CampaignProgress.is_unlocked(profile, id)
		var stars := CampaignProgress.stars_for(profile, id)
		var focus := selected == id
		var r := 92.0 if focus else 82.0
		if card.has_focus() or card.is_hovered():
			r += 4.0
			draw_arc(p, r + 14, 0, TAU, 64, Color("fff5cd"), 3, true)
		if focus:
			for ring in 6:
				draw_circle(p, r + 26 - 3 * ring, Color("ffd65325"), true, -1, true)
		draw_circle(p + Vector2(0, 6), r + 11, Color("1e0f17a0"), true, -1, true)
		draw_circle(p, r + 10, Color("412518"), true, -1, true)
		draw_circle(p, r + 7, Color("ffe07b") if focus or stars else Color("c49e60"), true, -1, true)
		draw_circle(p, r + 2, Color("674227"), true, -1, true)
		CampaignArt.medal(self, p, r, col, active_act - 1, Color.WHITE if open else Color("ac9cb7"))
		var badge := p - Vector2(0, r)
		_plate(badge, 74, 34, MapData.stage_code(id), 18)
		if col == 2:
			var crown := PackedVector2Array()
			for v: Vector2 in [Vector2(-19, 0), Vector2(-23, -22), Vector2(-9, -12), Vector2(0, -28), Vector2(9, -12), Vector2(23, -22), Vector2(19, 0)]:
				crown.append(badge + v - Vector2(0, 16))
			draw_colored_polygon(crown, Color("ffce54"))
			crown.append(crown[0])
			draw_polyline(crown, Color("6a350e"), 2, true)
		var name_text := tr(String(MapData.MAPS[id].name))
		var name_size := 21
		while name_size > 14 and TalTheme.font(0.9).get_string_size(name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, name_size).x > 226:
			name_size -= 1
		_plate(p + Vector2(0, r + 18), 238, 43, name_text, name_size, focus)
		if not open:
			draw_texture_rect(TalUi.icon_texture("lock"), Rect2(p - Vector2(25, 25), Vector2(50, 50)), false)
		elif stars > 0:
			var bar := p + Vector2(0, r + 51)
			_plate(bar, 112, 31, "", 16)
			for k in 3:
				draw_texture_rect(TalUi.icon_texture("star" if k < stars else "star_empty"), Rect2(bar + Vector2(30 * k - 43, -13), Vector2(26, 26)), false)
			if CampaignProgress.has_moonlight(profile, id):
				draw_circle(bar + Vector2(65, 0), 16, Color("fff1a4"))
				draw_circle(bar + Vector2(71, -4), 13, Color("44345f"))
		elif id == CampaignProgress.recommended_map(profile):
			_plate(p + Vector2(0, r + 53), 178, 32, tr("★ Nächstes Ziel"), 16)
		if focus:
			var tip := p - Vector2(0, r + (52 if col == 2 else 25))
			draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-14, -18), tip + Vector2(14, -18)]), Color("ffe27f"))
