class_name TalSummonScreen
extends TalScreen
## Das Beschwör-Ritual an der Quelle, mit sichtbaren Chancen und Garantie.

signal changed

var profile: Profile
var rng: RandomNumberGenerator
var resources: TalResources
var summon_button: Button
var pity_label: Label
## Ergebnis des letzten Rufs, solange die Enthüllung offen ist.
var last_result: Dictionary = {}

var _pips: HBoxContainer
var _odds: VBoxContainer
var _odds_title: Label
var _burst: TalBurst
var _altar: TextureRect
var _hint: Label
var _reveal: Control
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
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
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

	summon_button = TalUi.button("Ruf an die Quelle  ·  %d" % Progression.SUMMON_COST, "crystal", "GoldKnopf", Vector2(470, 104))
	summon_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_GROSS)
	summon_button.add_theme_constant_override("icon_max_width", 52)
	summon_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	summon_button.pressed.connect(func() -> void: summon())
	left.add_child(summon_button)
	_hint = TalUi.centered("", "Frei", TalTheme.SCHRIFT_KLEIN)
	left.add_child(_hint)

	var sheet := TalUi.panel("Pergament")
	sheet.custom_minimum_size.x = 640
	row.add_child(sheet)
	var list := TalUi.vbox(8)
	sheet.add_child(list)
	_odds_title = TalUi.label("", "Tinte", TalTheme.SCHRIFT_GROSS)
	list.add_child(_odds_title)
	_odds = TalUi.vbox(8)
	list.add_child(_odds)
	list.add_child(TalUi.stretch())
	list.add_child(TalUi.paragraph("Bekannte Monster schenken 10 Splitter und 5 Essenz.", 590, "TinteLeise", TalTheme.SCHRIFT_KLEIN))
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
	var legendary := TalMeta.legendary_in(profile)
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
	var open := TalMeta.unlocked(profile, "beschwoeren")
	summon_button.disabled = missing > 0 or _busy or not open
	_hint.text = "Noch %d Kristalle. Neue Rekordwellen bringen Kristalle." % missing if missing > 0 else ""
	if not open:
		_hint.text = "Die Quelle antwortet ab Rang %d." % TalMeta.required_rank("beschwoeren")
	_refresh_odds(left <= 1)


func _refresh_odds(guaranteed: bool) -> void:
	var minimum := 1 if guaranteed else 0
	_odds_title.text = "Chancen: nächster Ruf (Garantie)" if guaranteed else "Chancen je Ruf"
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
		var column := TalUi.vbox(2)
		block.add_child(column)
		var head := TalUi.hbox(8)
		column.add_child(head)
		var title := TalUi.label(TalInfo.RARITY_NAMES[rarity], "Zahl", TalTheme.SCHRIFT_TEXT)
		title.add_theme_color_override("font_color", TalInfo.RARITY_COLORS[rarity])
		head.add_child(title)
		head.add_child(TalUi.stretch())
		head.add_child(TalUi.label(TalFormat.percent(by_rarity[rarity]), "Zahl", TalTheme.SCHRIFT_TEXT))
		var row := TalUi.hbox(6)
		column.add_child(row)
		for id: String in names:
			var entry := TalUi.hbox(4)
			entry.custom_minimum_size.x = 196
			var portrait := TalPortrait.new(Vector2(78, 72))
			portrait.show_monster(id, 1, not profile.monsters.has(id))
			entry.add_child(portrait)
			var texts := TalUi.vbox(0)
			texts.alignment = BoxContainer.ALIGNMENT_CENTER
			texts.add_child(TalUi.label(MonsterCatalog.stage_name(id, 1), "Label", TalTheme.SCHRIFT_KLEIN))
			texts.add_child(TalUi.label(TalFormat.percent(by_monster[id]), "Leise", TalTheme.SCHRIFT_KLEIN))
			entry.add_child(texts)
			row.add_child(entry)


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
	summon_button.disabled = true
	if not is_inside_tree():
		show_reveal()
		return result
	var tint: Color = TalInfo.RARITY_COLORS[TalInfo.rarity(result["id"])]
	var tween := create_tween()
	tween.tween_property(_burst, "strength", 1.6, 0.9).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(_burst, "color", tint, 0.9)
	tween.parallel().tween_property(_burst, "radius", 520.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if not TalSettings.calm():
		tween.parallel().tween_property(_altar, "self_modulate", Color(1.9, 1.8, 2.2), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(show_reveal)
	return result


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
	var portrait := TalPortrait.new(Vector2(460, 400), true)
	portrait.interactive = true
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var stage := int(profile.monsters[id]["stage"])
	portrait.show_monster(id, stage)
	column.add_child(portrait)
	portrait.celebrate()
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
	TalUi.pop(portrait, 0.3)
	TalUi.focus(done)


func close_reveal() -> void:
	if _reveal == null:
		return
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
	if _reveal != null and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_reveal()
		return
	if _busy:
		return
	super(event)
