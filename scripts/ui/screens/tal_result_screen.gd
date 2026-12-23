class_name TalResultScreen
extends Control
## Heimkehr: was der Kampf gebracht hat.

signal continue_pressed
signal again_pressed
signal campaign_pressed
signal next_map_pressed(map_id: String)

var result: Dictionary
var continue_button: Button
var again_button: Button
var campaign_button: Button
var next_button: Button
## Zählstände je Belohnung: id -> Label.
var rewards: Dictionary = {}

var _safe: TalSafeArea
var _column: VBoxContainer
var _scroll: ScrollContainer
var _sheet: PanelContainer


func _init(p_result: Dictionary) -> void:
	result = p_result
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var lost: bool = result.get("lost", false)
	var waves := int(result.get("waves", 0))
	var shade := TalUi.dimmer(0.7)
	shade.color = Color(0.08, 0.07, 0.17, 0.82) if lost else Color(0.13, 0.07, 0.03, 0.72)
	add_child(shade)
	var burst := TalBurst.new()
	burst.color = Color("9fb3e0") if lost else Color("ffd45a")
	burst.radius = 560.0
	burst.center = Vector2(0.5, 0.24)
	burst.strength = 0.5 if lost or waves == 0 else 0.9
	add_child(burst)
	_safe = TalSafeArea.new()
	add_child(_safe)
	_column = TalUi.vbox(12)
	var column := _column
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	_safe.add_child(column)

	var title := "Die Quelle ist getrübt" if lost else ("Heimgekehrt!" if waves == 0 else "Gut gehütet!")
	column.add_child(TalUi.centered(title, "Titel", 60))
	var map_id := String(result.get("map_id", ""))
	if MapData.MAPS.has(map_id):
		var stage_line := "%s · %s" % [MapData.stage_code(map_id), tr(String(MapData.MAPS[map_id]["name"]))]
		if bool(result.get("moonlight", false)):
			stage_line += " · " + tr("Mondlicht")
		column.add_child(TalUi.centered(stage_line, "Titel", TalTheme.SCHRIFT_KNOPF))
	var note := "Der Nebel war diesmal stärker. Stärke deine Monster und kehre zurück." if lost else "Das Tal atmet auf."
	column.add_child(TalUi.centered(note, "Frei", TalTheme.SCHRIFT_TEXT))

	# Die Tafel rollt, wenn sie zu hoch wird: die Knöpfe darunter bleiben immer im Bild.
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(_scroll)
	_sheet = TalUi.panel("Pergament")
	var sheet := _sheet
	_scroll.add_child(sheet)
	var list := TalUi.vbox(10)
	list.custom_minimum_size.x = 620
	sheet.add_child(list)
	var headline := TalUi.hbox(12)
	headline.alignment = BoxContainer.ALIGNMENT_CENTER
	headline.add_child(TalUi.icon("wave", 56))
	var count := TalUi.label(Sprache.n("%d Welle geschafft", "%d Wellen geschafft", waves) % waves, "Tinte", 40)
	count.add_theme_font_override("font", TalTheme.font(0.9))
	headline.add_child(count)
	list.add_child(headline)
	var stars := int(result.get("stars", 0))
	var target_waves := int(result.get("campaign_waves", 0))
	# Sterne und Rekord teilen sich eine Zeile.
	var honours := TalUi.hbox(28)
	honours.alignment = BoxContainer.ALIGNMENT_CENTER
	list.add_child(honours)
	if stars > 0:
		var star_row := TalUi.hbox(10)
		star_row.alignment = BoxContainer.ALIGNMENT_CENTER
		honours.add_child(star_row)
		for i in CampaignCatalog.MAX_STARS_PER_MAP:
			star_row.add_child(TalUi.icon("star" if i < stars else "star_empty", 48))
		if stars < CampaignCatalog.MAX_STARS_PER_MAP:
			var hint := tr("2 ★ ab %d Leben · 3 ★ bei vollen %d Leben") % [CampaignCatalog.STAR_TWO_LIVES, CampaignCatalog.STAR_THREE_LIVES]
			list.add_child(TalUi.centered(hint, "TinteLeise", TalTheme.SCHRIFT_KLEIN))
	elif target_waves > 0 and waves > 0:
		list.add_child(TalUi.centered(tr("Kampagnenziel: %d / %d Wellen") % [waves, target_waves], "TinteLeise", TalTheme.SCHRIFT_KLEIN))
	if bool(result.get("record", false)):
		var ribbon := TalUi.panel("Plakette")
		ribbon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var row := TalUi.hbox(10)
		ribbon.add_child(row)
		row.add_child(TalUi.icon("star", 36))
		row.add_child(TalUi.label(tr("Neue beste Welle: %d") % int(result["best_wave"]), "Titel", TalTheme.SCHRIFT_KNOPF))
		row.add_child(TalUi.icon("star", 36))
		honours.add_child(ribbon)
	honours.visible = honours.get_child_count() > 0
	var gains := TalUi.hbox(14)
	gains.alignment = BoxContainer.ALIGNMENT_CENTER
	list.add_child(gains)
	for entry: Array in [["gold", "gold", "Gold"], ["essence", "essence", "Essenz"], ["crystals", "crystal", "Kristalle"], ["shards", "star", "Splitter"], ["xp", "quest", "Erfahrung"]]:
		if (entry[0] == "shards" or entry[0] == "xp") and int(result.get(entry[0], 0)) <= 0:
			continue
		var tile := TalUi.panel("Plakette")
		tile.custom_minimum_size.x = 138
		var inner := TalUi.vbox(2)
		tile.add_child(inner)
		inner.add_child(TalUi.icon(entry[1], 62))
		var value := TalUi.centered("+%s" % TalFormat.number(int(result.get(entry[0], 0))), "Titel", TalTheme.SCHRIFT_GROSS)
		inner.add_child(value)
		inner.add_child(TalUi.centered(entry[2], "Leise", TalTheme.SCHRIFT_KLEIN))
		gains.add_child(tile)
		rewards[entry[0]] = value
	var stats := tr("%s Nebelwesen vertrieben  ·  Quelle %d von %d") % [TalFormat.number(int(result.get("kills", 0))), int(result.get("lives", 0)), BattleSim.START_LIVES]
	list.add_child(TalUi.centered(stats, "TinteLeise", TalTheme.SCHRIFT_TEXT))
	_add_rank(list)
	var news: Array[String] = []
	if int(result.get("rank_up", 0)) > 0:
		news.append(tr("Rang %d erreicht!") % int(result["rank_up"]))
	for name: String in result.get("unlocked", []):
		news.append(tr("Neu: %s") % name)
	for name: String in result.get("new_maps", []):
		news.append(tr("Neue Karte: %s") % name)
	for m_name: String in result.get("new_monsters", []):
		news.append(tr("Neues Monster: %s") % m_name)
	if bool(result.get("moonlight_clear", false)):
		news.append(tr("Mondlicht-Prüfung bestanden!"))
	if not news.is_empty():
		var banner := TalUi.paragraph("  ·  ".join(news), 620, "Tinte", TalTheme.SCHRIFT_TEXT)
		banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		banner.add_theme_color_override("font_color", TalTheme.GRUEN_TINTE)
		list.add_child(banner)

	var buttons := TalUi.hbox(16)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(TalUi.space(0, 6))
	column.add_child(buttons)
	again_button = TalUi.button("Noch einmal", "swords", "", Vector2(236, 92))
	again_button.pressed.connect(func() -> void:
		close()
		again_pressed.emit())
	buttons.add_child(again_button)
	campaign_button = TalUi.button("Kampagne", "map", "PergamentKnopf", Vector2(236, 92))
	campaign_button.pressed.connect(func() -> void:
		close()
		campaign_pressed.emit())
	buttons.add_child(campaign_button)
	var next_id := String(result.get("next_map", ""))
	if not next_id.is_empty() and MapData.MAPS.has(next_id):
		next_button = TalUi.button(tr("Weiter: %s") % tr(String(MapData.MAPS[next_id]["name"])), "arrow_right", "GoldKnopf", Vector2(300, 92))
		next_button.add_theme_constant_override("icon_max_width", 36)
		next_button.pressed.connect(func() -> void:
			close()
			next_map_pressed.emit(next_id))
		buttons.add_child(next_button)
	continue_button = TalUi.button("Ins Lager", "home", "" if next_button != null else "GoldKnopf", Vector2(248, 92))
	continue_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_GROSS)
	continue_button.pressed.connect(func() -> void:
		close()
		continue_pressed.emit())
	buttons.add_child(continue_button)


## Rangbalken, sofern der Hub den Stand mitgegeben hat.
func _add_rank(list: VBoxContainer) -> void:
	var rank: Dictionary = result.get("rank", {})
	if rank.is_empty():
		return
	var row := TalUi.hbox(12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(TalUi.label(tr("Rang %d") % int(rank["level"]), "Tinte", TalTheme.SCHRIFT_TEXT))
	var bar := TalBar.new(20, 280)
	bar.set_colors(Color("8d8fd6"))
	bar.value = float(rank["ratio"])
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(bar)
	row.add_child(TalUi.label("höchster Rang" if rank["max"] else "%d / %d" % [int(rank["xp"]), int(rank["need"])], "TinteLeise", TalTheme.SCHRIFT_KLEIN))
	list.add_child(row)


func _ready() -> void:
	_sheet.minimum_size_changed.connect(_fit)
	resized.connect(_fit)
	_fit()
	TalUi.appear(self)
	TalUi.focus(continue_button)
	if TalSettings.calm():
		return
	var delay := 0.35
	for key: String in rewards:
		var label: Label = rewards[key]
		var target := float(result.get(key, 0))
		label.text = "+0"
		var tween := label.create_tween()
		tween.tween_interval(delay)
		tween.tween_method(func(v: float) -> void: label.text = "+%s" % TalFormat.number(roundi(v)), 0.0, target, 0.7)
		delay += 0.3


func needs_scrolling() -> bool:
	return _sheet.get_combined_minimum_size().y > _scroll.size.y + 1.0


## Gibt der Tafel ihre volle Höhe, höchstens aber den Platz über den Knöpfen.
func _fit() -> void:
	var margins := _safe.get_theme_constant("margin_top") + _safe.get_theme_constant("margin_bottom")
	var others := _column.get_combined_minimum_size().y - _scroll.get_combined_minimum_size().y
	var wanted := _sheet.get_combined_minimum_size()
	_scroll.custom_minimum_size = Vector2(wanted.x, minf(wanted.y, maxf(size.y - margins - others, 0.0)))


func close() -> void:
	if is_queued_for_deletion():
		return
	if get_parent() != null:
		get_parent().remove_child(self)
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
		continue_pressed.emit()
