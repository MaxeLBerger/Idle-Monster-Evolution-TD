class_name TalSummonScreen
extends TalScreen
## Das Beschwör-Ritual an der Quelle, mit sichtbaren Chancen und Garantie.

signal changed

var profile: Profile
var rng: RandomNumberGenerator
var resources: TalResources
var summon_button: Button
var ten_button: Button
var pity_label: Label
## Ergebnis des letzten Rufs, solange die Enthüllung offen ist.
var last_result: Dictionary = {}
## Ergebnisse des letzten Zehnfach-Rufs.
var last_results: Array = []
## Interaktive 3D-Porträts für Vorschau, Einzelruf und Zehnfach-Ruf.
var preview_portrait: TalPortrait
var reveal_portrait: TalPortrait
var inspect_portrait: TalPortrait
var ten_portraits: Array[TalPortrait] = []

var _pips: HBoxContainer
var _odds: VBoxContainer
var _odds_title: Label
var _focus_note: Label
var _burst: TalBurst
var _altar: TextureRect
var _preview_caption: Label
var _preview_key: String = ""
var _hint: Label
var _reveal: Control
var _ten_holder: Control
var _inspect: Control
var _ten_done: Button
var _busy: bool = false
var _time: float = 0.0


func _init(p_profile: Profile, p_rng: RandomNumberGenerator) -> void:
	super("Beschwören", "summon")
	profile = p_profile
	rng = p_rng
	resources = TalResources.new()
	header.add_child(resources)
	var row := TalUi.hbox(18)
	body.add_child(row)

	var left := TalUi.vbox(10)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(left)
	var stage := Control.new()
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.mouse_filter = Control.MOUSE_FILTER_PASS
	left.add_child(stage)
	_burst = TalBurst.new()
	_burst.color = Color("b99bff")
	_burst.ring = true
	_burst.gather = true
	_burst.radius = 330.0
	_burst.strength = 0.75
	stage.add_child(_burst)
	_altar = TalUi.icon("summon", 320)
	_altar.texture = load("res://assets/ui/altar.svg")
	_altar.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_altar.offset_left = -170
	_altar.offset_top = -170
	_altar.offset_right = 170
	_altar.offset_bottom = 170
	stage.add_child(_altar)
	preview_portrait = TalPortrait.new(Vector2(360, 320), true)
	preview_portrait.interactive = true
	preview_portrait.tooltip_text = "Ziehen bewegt in 3D, Antippen freut."
	preview_portrait.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	preview_portrait.offset_left = -180
	preview_portrait.offset_top = -186
	preview_portrait.offset_right = 180
	preview_portrait.offset_bottom = 134
	preview_portrait.visible = false
	stage.add_child(preview_portrait)
	_preview_caption = TalUi.centered("", "Frei", TalTheme.SCHRIFT_KLEIN)
	_preview_caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_preview_caption.offset_top = -30
	_preview_caption.offset_bottom = -2
	_preview_caption.visible = false
	stage.add_child(_preview_caption)
	stage.gui_input.connect(func(ev: InputEvent) -> void:
		if preview_portrait.visible and preview_portrait.forward_input(ev):
			stage.accept_event())

	var pity_plate := TalUi.panel("Plakette")
	pity_plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	left.add_child(pity_plate)
	var pity_column := TalUi.vbox(6)
	pity_plate.add_child(pity_column)
	pity_label = TalUi.centered("", "Label", TalTheme.SCHRIFT_TEXT)
	pity_column.add_child(pity_label)
	_pips = TalUi.hbox(6)
	_pips.alignment = BoxContainer.ALIGNMENT_CENTER
	pity_column.add_child(_pips)

	var calls := TalUi.hbox(12)
	calls.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_child(calls)
	summon_button = TalUi.button("Ruf an die Quelle  ·  %d" % Progression.SUMMON_COST, "crystal", "GoldKnopf", Vector2(440, 104))
	summon_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KNOPF)
	summon_button.add_theme_constant_override("icon_max_width", 52)
	summon_button.pressed.connect(func() -> void: summon())
	calls.add_child(summon_button)
	ten_button = TalUi.button("", "", "", Vector2(260, 104))
	ten_button.add_theme_constant_override("icon_max_width", 34)
	ten_button.pressed.connect(func() -> void: summon_ten())
	calls.add_child(ten_button)
	_hint = TalUi.centered("", "Frei", TalTheme.SCHRIFT_KLEIN)
	left.add_child(_hint)

	var sheet := TalUi.panel("Pergament")
	sheet.custom_minimum_size.x = 640
	sheet.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(sheet)
	var list := TalUi.vbox(8)
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sheet.add_child(list)
	_odds_title = TalUi.label("", "Tinte", TalTheme.SCHRIFT_GROSS)
	list.add_child(_odds_title)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_child(scroll)
	_odds = TalUi.vbox(8)
	_odds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_odds)
	_focus_note = TalUi.paragraph("", 590, "TinteLeise", TalTheme.SCHRIFT_KLEIN)
	list.add_child(_focus_note)
	refresh(false)


func _ready() -> void:
	super()
	TalUi.focus(summon_button)


func _process(delta: float) -> void:
	if TalSettings.calm():
		return
	_time += delta
	_altar.pivot_offset = _altar.size * 0.5
	_altar.scale = Vector2.ONE * (1.0 + sin(_time * 2.0) * 0.018)


func refresh(animate: bool = true) -> void:
	resources.refresh(profile, animate)
	var left := TalInfo.pity_left(profile)
	pity_label.text = "Der nächste Ruf bringt sicher Selten oder besser!" if left <= 1 else "Selten oder besser spätestens in %d Rufen" % left
	var legendary := int(Summoning.pity(profile).get("legendary_in", 0))
	if legendary > 0:
		pity_label.text += "\nLegendär spätestens in %d Rufen" % legendary
	TalUi.clear(_pips)
	for i in Progression.PITY:
		var pip := Panel.new()
		var style := TalStyle.new()
		style.radius = 9.0
		style.rim = 2.0
		var lit := i < profile.summons_since_rare
		style.face_top = Color("cdb6ff") if lit else Color("2a1c12")
		style.face_bottom = Color("7a55d8") if lit else Color("3a2718")
		pip.add_theme_stylebox_override("panel", style)
		pip.custom_minimum_size = Vector2(30, 18)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_pips.add_child(pip)
	var missing := Progression.SUMMON_COST - profile.crystals
	var open := AccountLevel.is_unlocked(profile, "beschwoeren")
	summon_button.disabled = missing > 0 or _busy or not open
	_hint.text = "Noch %d Kristalle. Neue Rekordwellen bringen Kristalle." % missing if missing > 0 else ""
	if not open:
		_hint.text = "Die Quelle antwortet ab Rang %d." % AccountLevel.required_level("beschwoeren")
	var ten_open := open and AccountLevel.is_unlocked(profile, "zehnfach")
	ten_button.text = "Zehn Rufe  ·  %d" % Summoning.TEN_COST if ten_open else "Zehnfach ab Rang %d" % AccountLevel.required_level("zehnfach")
	ten_button.icon = null if ten_open else TalUi.icon_texture("lock")
	ten_button.disabled = _busy or not ten_open or not Summoning.can_summon_ten(profile)
	_refresh_preview()
	_refresh_odds(left <= 1)


func _refresh_preview() -> void:
	var focus_id := profile.summon_focus
	if focus_id.is_empty() or not MonsterCatalog.ALL.has(focus_id):
		_preview_key = ""
		preview_portrait.visible = false
		_preview_caption.visible = false
		_altar.offset_top = -170
		_altar.offset_bottom = 170
		_altar.modulate.a = 1.0
		return
	var known := profile.monsters.has(focus_id)
	var focus_stage := int(profile.monsters[focus_id]["stage"]) if known else 1
	var key := "%s:%d:%d" % [focus_id, focus_stage, 1 if known else 0]
	if key != _preview_key:
		_preview_key = key
		preview_portrait.show_monster(focus_id, focus_stage, not known)
	preview_portrait.visible = not _busy
	_preview_caption.visible = not _busy
	var display_name := MonsterCatalog.stage_name(focus_id, focus_stage) if known else "%s (Umriss)" % MonsterCatalog.stage_name(focus_id, 1)
	_preview_caption.text = "%s  ·  Ziehen bewegt in 3D, Antippen freut" % display_name
	_altar.offset_top = -24
	_altar.offset_bottom = 206
	_altar.modulate.a = 0.48


func focus_monster(id: String) -> bool:
	if _busy or not Summoning.set_focus(profile, id):
		return false
	changed.emit()
	refresh(false)
	return true


func _refresh_odds(guaranteed: bool) -> void:
	var minimum := 1 if guaranteed else 0
	_odds_title.text = "Chancen: nächster Ruf (Garantie)" if guaranteed else "Chancen je Ruf"
	if profile.summon_focus.is_empty() or not MonsterCatalog.ALL.has(profile.summon_focus):
		_focus_note.text = "Tippe auf ein Monster für Wunschruf und 3D-Vorschau. Doppelte schenken 10 Splitter und 5 Essenz."
	else:
		_focus_note.text = "Wunschruf & 3D-Vorschau: %s (erneut tippen hebt auf). Doppelte schenken 10 Splitter und 5 Essenz." % MonsterCatalog.stage_name(profile.summon_focus, 1)
	TalUi.clear(_odds)
	var by_rarity := TalInfo.odds_by_rarity(profile, minimum)
	var by_monster := TalInfo.odds_by_monster(profile, minimum)
	for rarity in range(TalInfo.RARITY_NAMES.size() - 1, -1, -1):
		var names: Array[String] = []
		for id: String in MonsterCatalog.ALL:
			if TalInfo.rarity(id) == rarity:
				names.append(id)
		if names.is_empty():
			continue
		var block := TalUi.panel("Mulde")
		_odds.add_child(block)
		var column := TalUi.vbox(4)
		block.add_child(column)
		var head := TalUi.hbox(8)
		column.add_child(head)
		var title := TalUi.label(TalInfo.RARITY_NAMES[rarity], "Zahl", TalTheme.SCHRIFT_TEXT)
		title.add_theme_color_override("font_color", TalInfo.RARITY_COLORS[rarity])
		head.add_child(title)
		head.add_child(TalUi.stretch())
		head.add_child(TalUi.label(TalFormat.percent(by_rarity[rarity]), "Zahl", TalTheme.SCHRIFT_TEXT))
		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 6)
		column.add_child(grid)
		for id: String in names:
			var focused := profile.summon_focus == id
			var entry := TalUi.button("", "", "GoldKnopf" if focused else "", Vector2(188, 72))
			entry.tooltip_text = "Wunschruf und 3D-Vorschau abwählen" if focused else "Als Wunschruf und 3D-Vorschau zeigen (höhere Chance in dieser Stufe)"
			entry.pressed.connect(func() -> void: focus_monster(id))
			var inner := TalUi.hbox(4)
			TalUi.full(inner)
			inner.offset_left = 4
			inner.offset_right = -4
			inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
			entry.add_child(inner)
			var portrait := TalPortrait.new(Vector2(66, 62))
			portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
			portrait.show_monster(id, 1, not profile.monsters.has(id))
			inner.add_child(portrait)
			var texts := TalUi.vbox(0)
			texts.alignment = BoxContainer.ALIGNMENT_CENTER
			texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var known := profile.monsters.has(id)
			var label_text := MonsterCatalog.stage_name(id, 1) if known or focused else "???"
			var name_lbl := TalUi.label(label_text, "Tinte" if focused else "Label", TalTheme.SCHRIFT_KLEIN)
			name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			texts.add_child(name_lbl)
			var chance_val := float(by_monster.get(id, 0.0))
			var pct_lbl := TalUi.label(TalFormat.percent(chance_val), "TinteLeise" if focused else "Leise", TalTheme.SCHRIFT_KLEIN)
			pct_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			texts.add_child(pct_lbl)
			inner.add_child(texts)
			grid.add_child(entry)


## Ruft ein Monster. Der Stand ändert sich sofort, die Enthüllung folgt.
func summon() -> Dictionary:
	if _busy:
		return {}
	var result := Progression.summon(profile, rng)
	if result.is_empty():
		return {}
	last_result = result
	_busy = true
	changed.emit()
	resources.refresh(profile, true)
	_start_ritual(TalInfo.rarity(result["id"]), show_reveal)
	return result


## Zehn Rufe auf einmal; leer wenn gesperrt, zu teuer oder schon ein Ritual läuft.
func summon_ten() -> Array:
	if _busy:
		return []
	var results := Summoning.summon_ten(profile, rng)
	if results.is_empty():
		return []
	last_results = results
	_busy = true
	changed.emit()
	resources.refresh(profile, true)
	var best := 0
	for entry: Dictionary in results:
		best = maxi(best, int(entry["rarity"]))
	_start_ritual(best, show_ten)
	return results


func _start_ritual(rarity: int, then: Callable) -> void:
	summon_button.disabled = true
	ten_button.disabled = true
	preview_portrait.visible = false
	_preview_caption.visible = false
	_altar.offset_top = -170
	_altar.offset_bottom = 170
	_altar.modulate.a = 1.0
	if not is_inside_tree():
		then.call()
		return
	var tint: Color = TalInfo.RARITY_COLORS[rarity]
	var tween := create_tween()
	tween.tween_property(_burst, "strength", 1.6, 0.9).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(_burst, "color", tint, 0.9)
	tween.parallel().tween_property(_burst, "radius", 520.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if not TalSettings.calm():
		tween.parallel().tween_property(_altar, "self_modulate", Color(1.9, 1.8, 2.2), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(then)


func show_reveal() -> void:
	if _reveal != null or last_result.is_empty():
		return
	var id: String = last_result["id"]
	var is_new: bool = last_result["new"]
	var rarity := TalInfo.rarity(id)
	_reveal = Control.new()
	TalUi.full(_reveal)
	_reveal.mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := TalUi.dimmer(1.0)
	shade.color = Color(0.085, 0.05, 0.15)
	_reveal.add_child(shade)
	var burst := TalBurst.new()
	burst.color = TalInfo.RARITY_COLORS[rarity]
	burst.radius = 460.0
	burst.center = Vector2(0.5, 0.4)
	_reveal.add_child(burst)
	var holder := TalSafeArea.new()
	_reveal.add_child(holder)
	var column := TalUi.vbox(6)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_child(column)
	column.add_child(TalUi.centered("Neu im Tal!" if is_new else "Ein alter Freund!", "Titel", TalTheme.SCHRIFT_TITEL))
	reveal_portrait = TalPortrait.new(Vector2(460, 384), true)
	reveal_portrait.interactive = true
	reveal_portrait.tooltip_text = "Ziehen bewegt in 3D, Antippen freut."
	reveal_portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var stage := int(profile.monsters[id]["stage"])
	reveal_portrait.show_monster(id, stage)
	column.add_child(reveal_portrait)
	reveal_portrait.celebrate()
	_reveal.gui_input.connect(func(ev: InputEvent) -> void:
		if reveal_portrait != null and reveal_portrait.forward_input(ev):
			_reveal.accept_event())
	column.add_child(TalUi.centered("Ziehen bewegt in 3D  ·  Antippen freut", "Leise", TalTheme.SCHRIFT_KLEIN))
	column.add_child(TalUi.centered(MonsterCatalog.stage_name(id, stage), "Titel", TalTheme.SCHRIFT_TITEL))
	var kind := TalUi.centered("%s · %s" % [TalInfo.RARITY_NAMES[rarity], TalInfo.element_name(MonsterCatalog.ALL[id]["element"])], "Frei", TalTheme.SCHRIFT_KNOPF)
	kind.add_theme_color_override("font_color", TalInfo.RARITY_COLORS[rarity])
	column.add_child(kind)
	if not is_new:
		var gains := TalUi.hbox(20)
		gains.alignment = BoxContainer.ALIGNMENT_CENTER
		gains.add_child(TalUi.amount("star", "+%d Splitter" % int(last_result["shards"])))
		gains.add_child(TalUi.amount("essence", "+5 Essenz"))
		column.add_child(gains)
	else:
		var joined := "Kämpft ab jetzt in deinem Team." if profile.team.has(id) else "Wartet im Lager auf einen Platz im Team."
		column.add_child(TalUi.centered(joined, "Frei", TalTheme.SCHRIFT_TEXT))
	var buttons := TalUi.hbox(18)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(TalUi.space(0, 8))
	column.add_child(buttons)
	var again := TalUi.button("Noch einmal  ·  %d" % Progression.SUMMON_COST, "crystal", "", Vector2(320, 88))
	again.disabled = profile.crystals < Progression.SUMMON_COST
	again.pressed.connect(func() -> void:
		close_reveal()
		summon())
	buttons.add_child(again)
	var done := TalUi.button("Weiter", "check", "GoldKnopf", Vector2(260, 88))
	done.pressed.connect(close_reveal)
	buttons.add_child(done)
	add_child(_reveal)
	TalUi.appear(_reveal)
	TalUi.pop(reveal_portrait, 0.3)
	TalUi.focus(done)


## Alle zehn Ergebnisse auf einen Blick.
func show_ten() -> void:
	if _reveal != null or last_results.is_empty():
		return
	ten_portraits.clear()
	_reveal = Control.new()
	TalUi.full(_reveal)
	_reveal.mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := TalUi.dimmer(1.0)
	shade.color = Color(0.085, 0.05, 0.15)
	_reveal.add_child(shade)
	var holder := TalSafeArea.new()
	_ten_holder = holder
	_reveal.add_child(holder)
	var column := TalUi.vbox(10)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_child(column)
	column.add_child(TalUi.centered("Zehn Rufe!", "Titel", TalTheme.SCHRIFT_TITEL))
	column.add_child(TalUi.centered("Ziehen bewegt jedes Monster in 3D  ·  Antippen öffnet die Nahansicht", "Leise", TalTheme.SCHRIFT_KLEIN))
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(grid)
	var essence := 0
	for i in last_results.size():
		var entry: Dictionary = last_results[i]
		essence += int(entry["essence"])
		var tile := _ten_tile(entry)
		grid.add_child(tile)
		TalUi.appear(tile, 0.0 if TalSettings.calm() else i * 0.08)
	var note := "+%d Essenz für bekannte Gesichter" % essence if essence > 0 else "Lauter neue Freunde!"
	column.add_child(TalUi.centered(note, "Frei", TalTheme.SCHRIFT_TEXT))
	var buttons := TalUi.hbox(18)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(buttons)
	var again := TalUi.button("Noch zehn  ·  %d" % Summoning.TEN_COST, "crystal", "", Vector2(320, TalTheme.ZIEL))
	again.disabled = not Summoning.can_summon_ten(profile)
	again.pressed.connect(func() -> void:
		close_reveal()
		summon_ten())
	buttons.add_child(again)
	var done := TalUi.button("Weiter", "check", "GoldKnopf", Vector2(260, TalTheme.ZIEL))
	done.pressed.connect(close_reveal)
	_ten_done = done
	buttons.add_child(done)
	add_child(_reveal)
	TalUi.appear(_reveal)
	TalUi.focus(done)


func _ten_tile(entry: Dictionary) -> Control:
	var id: String = entry["id"]
	var rarity := int(entry["rarity"])
	var tile := TalUi.panel("Plakette")
	tile.custom_minimum_size = Vector2(216, 0)
	tile.mouse_filter = Control.MOUSE_FILTER_STOP
	tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tile.tooltip_text = "Ziehen bewegt in 3D, Antippen öffnet die Nahansicht."
	var column := TalUi.vbox(0)
	tile.add_child(column)
	var portrait := TalPortrait.new(Vector2(190, 142), true)
	portrait.interactive = true
	portrait.tap_celebrates = false
	portrait.tooltip_text = tile.tooltip_text
	portrait.show_monster(id, int(profile.monsters[id]["stage"]))
	portrait.tapped.connect(func() -> void: show_inspect(entry))
	ten_portraits.append(portrait)
	column.add_child(portrait)
	column.add_child(TalUi.centered(MonsterCatalog.stage_name(id, int(profile.monsters[id]["stage"])), "Zahl", TalTheme.SCHRIFT_TEXT))
	var kind := TalUi.centered(TalInfo.RARITY_NAMES[rarity], "Label", TalTheme.SCHRIFT_KLEIN)
	kind.add_theme_color_override("font_color", TalInfo.RARITY_COLORS[rarity])
	column.add_child(kind)
	column.add_child(TalUi.centered("Neu!" if entry["new"] else "+%d Splitter" % int(entry["shards"]), "Titel" if entry["new"] else "Leise", TalTheme.SCHRIFT_KLEIN))
	tile.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
			tile.accept_event()
			show_inspect(entry))
	return tile


## Große 3D-Nahansicht eines gezogenen Monsters aus dem Zehnfach-Ruf.
func show_inspect(entry: Dictionary) -> void:
	if _reveal == null or entry.is_empty():
		return
	close_inspect()
	if _ten_holder != null:
		_ten_holder.visible = false
	var id: String = entry["id"]
	var is_new := bool(entry.get("new", false))
	var rarity := TalInfo.rarity(id)
	var stage := int(profile.monsters[id]["stage"])
	_inspect = Control.new()
	TalUi.full(_inspect)
	_inspect.mouse_filter = Control.MOUSE_FILTER_STOP
	var burst := TalBurst.new()
	burst.color = TalInfo.RARITY_COLORS[rarity]
	burst.radius = 460.0
	burst.center = Vector2(0.5, 0.4)
	_inspect.add_child(burst)
	var holder := TalSafeArea.new()
	_inspect.add_child(holder)
	var column := TalUi.vbox(6)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_child(column)
	column.add_child(TalUi.centered("Neu im Tal!" if is_new else "Nahansicht", "Titel", TalTheme.SCHRIFT_TITEL))
	inspect_portrait = TalPortrait.new(Vector2(460, 384), true)
	inspect_portrait.interactive = true
	inspect_portrait.tooltip_text = "Ziehen bewegt in 3D, Antippen freut."
	inspect_portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	inspect_portrait.show_monster(id, stage)
	column.add_child(inspect_portrait)
	inspect_portrait.celebrate()
	_inspect.gui_input.connect(func(ev: InputEvent) -> void:
		if inspect_portrait != null and inspect_portrait.forward_input(ev):
			_inspect.accept_event())
	column.add_child(TalUi.centered("Ziehen bewegt in 3D  ·  Antippen freut", "Leise", TalTheme.SCHRIFT_KLEIN))
	column.add_child(TalUi.centered(MonsterCatalog.stage_name(id, stage), "Titel", TalTheme.SCHRIFT_TITEL))
	var kind := TalUi.centered("%s · %s" % [TalInfo.RARITY_NAMES[rarity], TalInfo.element_name(MonsterCatalog.ALL[id]["element"])], "Frei", TalTheme.SCHRIFT_KNOPF)
	kind.add_theme_color_override("font_color", TalInfo.RARITY_COLORS[rarity])
	column.add_child(kind)
	if not is_new:
		var gains := TalUi.hbox(20)
		gains.alignment = BoxContainer.ALIGNMENT_CENTER
		gains.add_child(TalUi.amount("star", "+%d Splitter" % int(entry.get("shards", 0))))
		gains.add_child(TalUi.amount("essence", "+%d Essenz" % int(entry.get("essence", 5))))
		column.add_child(gains)
	else:
		var joined := "Kämpft ab jetzt in deinem Team." if profile.team.has(id) else "Wartet im Lager auf einen Platz im Team."
		column.add_child(TalUi.centered(joined, "Frei", TalTheme.SCHRIFT_TEXT))
	column.add_child(TalUi.space(0, 8))
	var back := TalUi.button("Zurück zu den 10 Rufen", "check", "GoldKnopf", Vector2(360, 84))
	back.pressed.connect(close_inspect)
	column.add_child(back)
	_reveal.add_child(_inspect)
	TalUi.appear(_inspect)
	TalUi.pop(inspect_portrait, 0.24)
	TalUi.focus(back)


func close_inspect() -> void:
	if _inspect == null:
		return
	if _reveal != null:
		_reveal.remove_child(_inspect)
	_inspect.queue_free()
	_inspect = null
	inspect_portrait = null
	if _ten_holder != null:
		_ten_holder.visible = true
	if _ten_done != null:
		TalUi.focus(_ten_done)


func close_reveal() -> void:
	if _reveal == null:
		return
	_inspect = null
	inspect_portrait = null
	reveal_portrait = null
	_ten_holder = null
	_ten_done = null
	ten_portraits.clear()
	remove_child(_reveal)
	_reveal.queue_free()
	_reveal = null
	_busy = false
	_burst.strength = 0.75
	_burst.radius = 330.0
	_burst.color = Color("b99bff")
	_altar.self_modulate = Color.WHITE
	refresh(false)
	TalUi.focus(summon_button)


func _unhandled_input(event: InputEvent) -> void:
	if _inspect != null and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_inspect()
		return
	if _reveal != null and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_reveal()
		return
	if _busy:
		return
	super(event)
