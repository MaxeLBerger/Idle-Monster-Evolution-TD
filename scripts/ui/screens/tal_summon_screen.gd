class_name TalSummonScreen
extends TalScreen
## Das Beschwör-Ritual an der Quelle, mit sichtbaren Chancen und Garantie.

signal changed

const RITUAL_SINGLE_SEC := 1.28
const RITUAL_TEN_SEC := 1.06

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
## Vollbild-Bühne während des laufenden Quell-Rituals.
var ritual_overlay: Control

var _pips: HBoxContainer
var _odds: VBoxContainer
var _odds_title: Label
var _focus_note: Label
var _stage_ritual: TalSummonRitual
var _altar: TextureRect
var _preview_caption: Label
var _preview_key: String = ""
var _hint: Label
var _reveal: Control
var _ten_holder: Control
var _inspect: Control
var _ten_done: Button
var _ritual_fx: TalSummonRitual
var _ritual_fore: TalSummonRitual
var _ritual_altar: TextureRect
var _ritual_title: Label
var _ritual_sub: Label
var _ritual_flash: ColorRect
var _ritual_tween: Tween
var _ritual_then: Callable
var _ritual_tier_shown: int = -2
var _ritual_rarity: int = 0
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
	_stage_ritual = TalSummonRitual.new()
	_stage_ritual.mode = TalSummonRitual.Mode.IDLE
	_stage_ritual.radius = 320.0
	_stage_ritual.strength = 0.85
	stage.add_child(_stage_ritual)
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
	summon_button = TalUi.button(tr("Ruf an die Quelle  ·  %d") % Progression.SUMMON_COST, "crystal", "GoldKnopf", Vector2(440, 104))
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
	header_limit = sheet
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
	pity_label.text = "Der nächste Ruf bringt sicher Selten oder besser!" if left <= 1 else tr("Selten oder besser spätestens in %d Rufen") % left
	var legendary := int(Summoning.pity(profile).get("legendary_in", 0))
	if legendary > 0:
		pity_label.text += "\n" + Sprache.n("Legendär spätestens in %d Ruf", "Legendär spätestens in %d Rufen", legendary) % legendary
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
	_hint.text = Sprache.n("Noch %d Kristall. Neue Rekordwellen bringen Kristalle.", "Noch %d Kristalle. Neue Rekordwellen bringen Kristalle.", missing) % missing if missing > 0 else ""
	if not open:
		_hint.text = tr("Die Quelle antwortet ab Rang %d.") % AccountLevel.required_level("beschwoeren")
	var ten_open := open and AccountLevel.is_unlocked(profile, "zehnfach")
	ten_button.text = tr("Zehn Rufe  ·  %d") % Summoning.TEN_COST if ten_open else tr("Zehnfach ab Rang %d") % AccountLevel.required_level("zehnfach")
	ten_button.icon = null if ten_open else TalUi.icon_texture("lock")
	ten_button.disabled = _busy or not ten_open or not Summoning.can_summon_ten(profile)
	_refresh_preview(left <= 1)
	_refresh_odds(left <= 1)


func _refresh_preview(guaranteed: bool = false) -> void:
	var focus_id := profile.summon_focus
	if focus_id.is_empty() or not MonsterCatalog.ALL.has(focus_id):
		_preview_key = ""
		preview_portrait.visible = false
		_preview_caption.visible = false
		_altar.offset_top = -170
		_altar.offset_bottom = 170
		_altar.modulate.a = 1.0
		_stage_ritual.base_color = Color("7ce8dc")
		_stage_ritual.accent_color = Color("7cc4ff") if guaranteed else Color("b99bff")
		_stage_ritual.strength = 1.0 if guaranteed else 0.85
		return
	var known := profile.monsters.has(focus_id)
	var focus_stage := int(profile.monsters[focus_id]["stage"]) if known else 1
	var key := "%s:%d:%d" % [focus_id, focus_stage, 1 if known else 0]
	if key != _preview_key:
		_preview_key = key
		preview_portrait.show_monster(focus_id, focus_stage, not known)
	preview_portrait.visible = not _busy
	_preview_caption.visible = not _busy
	var display_name := tr(MonsterCatalog.stage_name(focus_id, focus_stage)) if known else tr("%s (Umriss)") % tr(MonsterCatalog.stage_name(focus_id, 1))
	_preview_caption.text = tr("%s  ·  Ziehen bewegt in 3D, Antippen freut") % display_name
	_altar.offset_top = -24
	_altar.offset_bottom = 206
	_altar.modulate.a = 0.48
	_stage_ritual.base_color = TalInfo.monster_color(focus_id).lightened(0.20)
	_stage_ritual.accent_color = TalInfo.RARITY_COLORS[TalInfo.rarity(focus_id)]
	_stage_ritual.strength = 1.05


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
		_focus_note.text = tr("Wunschruf & 3D-Vorschau: %s (erneut tippen hebt auf). Doppelte schenken 10 Splitter und 5 Essenz.") % tr(MonsterCatalog.stage_name(profile.summon_focus, 1))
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


## Ruft ein Monster. Der Stand ändert sich sofort, das Quell-Ritual führt zur Enthüllung.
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
	_start_ritual(TalInfo.rarity(result["id"]), 1, show_reveal)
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
	_start_ritual(best, 10, show_ten)
	return results


func is_ritual_running() -> bool:
	return ritual_overlay != null


## Überspringt das laufende Quell-Ritual und zeigt sofort die Enthüllung.
func skip_ritual() -> void:
	if ritual_overlay == null:
		return
	var next := _ritual_then
	_clear_ritual_overlay()
	if next.is_valid():
		next.call()


func _start_ritual(rarity: int, count: int, then: Callable) -> void:
	summon_button.disabled = true
	ten_button.disabled = true
	preview_portrait.visible = false
	_preview_caption.visible = false
	if not is_inside_tree():
		then.call()
		return
	_build_ritual_overlay(rarity, count, then)
	TalUi.appear(ritual_overlay)
	var duration := RITUAL_TEN_SEC if count > 1 else RITUAL_SINGLE_SEC
	if TalSettings.calm():
		duration *= 0.62
	_ritual_tween = create_tween()
	_ritual_tween.tween_method(_advance_ritual, 0.0, 1.0, duration)
	_ritual_tween.tween_callback(skip_ritual)


func _build_ritual_overlay(rarity: int, count: int, then: Callable) -> void:
	_clear_ritual_overlay()
	_ritual_then = then
	_ritual_rarity = clampi(rarity, 0, TalInfo.RARITY_COLORS.size() - 1)
	_ritual_tier_shown = -2

	ritual_overlay = Control.new()
	TalUi.full(ritual_overlay)
	ritual_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	ritual_overlay.gui_input.connect(func(ev: InputEvent) -> void:
		if (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed) or (ev is InputEventScreenTouch and ev.pressed):
			ritual_overlay.accept_event()
			skip_ritual())

	var shade := TalUi.dimmer(0.99)
	shade.color = Color(0.055, 0.038, 0.115, 0.99)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ritual_overlay.add_child(shade)

	_ritual_fx = TalSummonRitual.new()
	_ritual_fx.mode = TalSummonRitual.Mode.RITUAL
	_ritual_fx.layer = TalSummonRitual.Layer.BACK
	_ritual_fx.target_rarity = _ritual_rarity
	_ritual_fx.crystal_count = count
	_ritual_fx.radius = 350.0
	_ritual_fx.center = Vector2(0.5, 0.52)
	ritual_overlay.add_child(_ritual_fx)

	_ritual_altar = TalUi.icon("summon", 290)
	_ritual_altar.texture = load("res://assets/ui/altar.svg")
	_ritual_altar.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_ritual_altar.offset_left = -145
	_ritual_altar.offset_top = -125
	_ritual_altar.offset_right = 145
	_ritual_altar.offset_bottom = 165
	ritual_overlay.add_child(_ritual_altar)

	_ritual_fore = TalSummonRitual.new()
	_ritual_fore.mode = TalSummonRitual.Mode.RITUAL
	_ritual_fore.layer = TalSummonRitual.Layer.FRONT
	_ritual_fore.target_rarity = _ritual_rarity
	_ritual_fore.crystal_count = count
	_ritual_fore.radius = 350.0
	_ritual_fore.center = Vector2(0.5, 0.52)
	ritual_overlay.add_child(_ritual_fore)

	var safe := TalSafeArea.new()
	safe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ritual_overlay.add_child(safe)
	var frame := TalUi.vbox(6)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe.add_child(frame)
	_ritual_title = TalUi.centered("Zehn Kristalle sinken in die Quelle …" if count > 1 else "Die Quelle erwacht …", "Titel", TalTheme.SCHRIFT_TITEL)
	frame.add_child(_ritual_title)
	_ritual_sub = TalUi.centered("Ein Ruf hallt durch das Tal", "Frei", TalTheme.SCHRIFT_KNOPF)
	_ritual_sub.add_theme_color_override("font_color", TalTheme.LEUCHTEN)
	frame.add_child(_ritual_sub)
	frame.add_child(TalUi.stretch())
	frame.add_child(TalUi.centered("Antippen zum Überspringen", "Leise", TalTheme.SCHRIFT_KLEIN))

	_ritual_flash = ColorRect.new()
	_ritual_flash.color = Color(1.0, 0.97, 0.90, 0.0)
	_ritual_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(_ritual_flash)
	ritual_overlay.add_child(_ritual_flash)

	add_child(ritual_overlay)


func _advance_ritual(p: float) -> void:
	if _ritual_fx == null or ritual_overlay == null:
		return
	_ritual_fx.progress = p
	if _ritual_fore != null:
		_ritual_fore.progress = p
	var omen := TalSummonRitual.omen_color(p, _ritual_rarity)
	if _ritual_altar != null:
		_ritual_altar.pivot_offset = _ritual_altar.size * 0.5
		var glow := 1.0 + p * (0.35 if TalSettings.calm() else 0.95)
		_ritual_altar.self_modulate = Color(omen.r * glow + 0.35, omen.g * glow + 0.35, omen.b * glow + 0.4, 1.0 - clampf((p - 0.78) / 0.20, 0.0, 0.72))
		if not TalSettings.calm():
			var shake := maxf(p - 0.52, 0.0) * (3.0 + _ritual_rarity * 2.4)
			var jitter := Vector2(sin(p * 88.0), cos(p * 74.0)) * shake
			_ritual_altar.scale = Vector2.ONE * (1.0 + sin(p * PI) * 0.08)
			_ritual_altar.offset_left = -145.0 + jitter.x
			_ritual_altar.offset_right = 145.0 + jitter.x
			_ritual_altar.offset_top = -125.0 + jitter.y - p * 12.0
			_ritual_altar.offset_bottom = 165.0 + jitter.y - p * 12.0
	var tier := TalSummonRitual.omen_tier(p, _ritual_rarity)
	if tier != _ritual_tier_shown and _ritual_sub != null:
		_ritual_tier_shown = tier
		if tier >= 0:
			var lines: Array[String] = [
				"Das Quellwasser leuchtet auf …",
				"Seltenes Quelllicht steigt empor!",
				"Epische Essenz durchströmt das Tal!",
				"Ein legendärer Ruf aus der Tiefe!",
			]
			_ritual_sub.text = lines[tier]
			_ritual_sub.add_theme_color_override("font_color", TalInfo.RARITY_COLORS[tier])
			if tier >= 1:
				TalUi.pop(_ritual_sub, 0.14 + tier * 0.05)
	if _ritual_flash != null and not TalSettings.calm():
		var flash_a := clampf((p - 0.80) / 0.20, 0.0, 1.0)
		var tint := Color(1.0, 0.98, 0.92).lerp(TalInfo.RARITY_COLORS[_ritual_rarity].lightened(0.45), 0.35)
		_ritual_flash.color = Color(tint, flash_a * flash_a * 0.92)


func _clear_ritual_overlay() -> void:
	if _ritual_tween != null:
		_ritual_tween.kill()
		_ritual_tween = null
	_ritual_then = Callable()
	_ritual_fx = null
	_ritual_fore = null
	_ritual_altar = null
	_ritual_title = null
	_ritual_sub = null
	_ritual_flash = null
	if ritual_overlay != null:
		if ritual_overlay.get_parent() == self:
			remove_child(ritual_overlay)
		ritual_overlay.queue_free()
		ritual_overlay = null


func show_reveal() -> void:
	_clear_ritual_overlay()
	if _reveal != null or last_result.is_empty():
		return
	var id: String = last_result["id"]
	var is_new: bool = last_result["new"]
	var rarity := TalInfo.rarity(id)
	var stage := int(profile.monsters[id]["stage"])
	var element: String = MonsterCatalog.ALL[id]["element"]
	_reveal = Control.new()
	TalUi.full(_reveal)
	_reveal.mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := TalUi.dimmer(1.0)
	shade.color = Color(0.075, 0.045, 0.135)
	_reveal.add_child(shade)
	var backdrop := TalSummonRitual.new()
	backdrop.mode = TalSummonRitual.Mode.REVEAL
	backdrop.target_rarity = rarity
	backdrop.accent_color = TalInfo.monster_color(id).lightened(0.2)
	backdrop.radius = 440.0
	backdrop.center = Vector2(0.5, 0.40)
	_reveal.add_child(backdrop)

	var holder := TalSafeArea.new()
	_reveal.add_child(holder)
	var column := TalUi.vbox(4)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_child(column)
	var headline := TalUi.centered("Neu im Tal!" if is_new else "Ein alter Freund!", "Titel", TalTheme.SCHRIFT_TITEL)
	column.add_child(headline)
	var stars := TalUi.stars(stage, MonsterCatalog.MAX_STAGE, 30)
	column.add_child(stars)

	reveal_portrait = TalPortrait.new(Vector2(440, 344), true)
	reveal_portrait.interactive = true
	reveal_portrait.tooltip_text = "Ziehen bewegt in 3D, Antippen freut."
	reveal_portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	reveal_portrait.show_monster(id, stage)
	column.add_child(reveal_portrait)
	_reveal.gui_input.connect(func(ev: InputEvent) -> void:
		if reveal_portrait != null and reveal_portrait.forward_input(ev):
			_reveal.accept_event())
	var drag_hint := TalUi.centered("Ziehen bewegt in 3D  ·  Antippen freut", "Leise", TalTheme.SCHRIFT_KLEIN)
	column.add_child(drag_hint)
	var name_label := TalUi.centered(MonsterCatalog.stage_name(id, stage), "Titel", TalTheme.SCHRIFT_TITEL)
	column.add_child(name_label)
	var kind_row := _rarity_element_row(rarity, element)
	column.add_child(kind_row)
	var detail_node: Control
	if not is_new:
		var gains := TalUi.hbox(20)
		gains.alignment = BoxContainer.ALIGNMENT_CENTER
		gains.add_child(TalUi.amount("star", Sprache.n("+%d Splitter", "+%d Splitter", int(last_result["shards"])) % int(last_result["shards"])))
		gains.add_child(TalUi.amount("essence", "+5 Essenz"))
		detail_node = gains
	else:
		var joined := "Kämpft ab jetzt in deinem Team." if profile.team.has(id) else "Wartet im Lager auf einen Platz im Team."
		detail_node = TalUi.centered(joined, "Frei", TalTheme.SCHRIFT_TEXT)
	column.add_child(detail_node)

	var buttons := TalUi.hbox(18)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(TalUi.space(0, 6))
	column.add_child(buttons)
	var again := TalUi.button(tr("Noch einmal  ·  %d") % Progression.SUMMON_COST, "crystal", "", Vector2(320, 88))
	again.disabled = profile.crystals < Progression.SUMMON_COST
	again.pressed.connect(func() -> void:
		close_reveal()
		summon())
	buttons.add_child(again)
	var done := TalUi.button("Weiter", "check", "GoldKnopf", Vector2(260, 88))
	done.pressed.connect(close_reveal)
	buttons.add_child(done)

	var flash := ColorRect.new()
	var flash_tint := Color(1.0, 0.98, 0.92).lerp(TalInfo.RARITY_COLORS[rarity].lightened(0.45), 0.35)
	flash.color = Color(flash_tint, 0.0 if TalSettings.calm() else 0.84)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(flash)
	_reveal.add_child(flash)

	add_child(_reveal)
	reveal_portrait.play_entrance()
	if is_inside_tree():
		if rarity >= 2:
			get_tree().call_group("klang", "ui", "verwandlung")
		if not TalSettings.calm():
			var tween := _reveal.create_tween()
			tween.tween_property(flash, "color:a", 0.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			TalUi.pop(headline, 0.22)
			TalUi.pop(reveal_portrait, 0.24)
			TalUi.appear(name_label, 0.06)
			TalUi.appear(kind_row, 0.12)
			TalUi.appear(detail_node, 0.16)
			TalUi.appear(buttons, 0.20)
		else:
			TalUi.appear(_reveal)
	TalUi.focus(done)


## Alle zehn Ergebnisse mit Seltenheitsglanz und gestaffelter Enthüllung.
func show_ten() -> void:
	_clear_ritual_overlay()
	if _reveal != null or last_results.is_empty():
		return
	ten_portraits.clear()
	var best_rarity := 0
	var new_count := 0
	var essence := 0
	for entry: Dictionary in last_results:
		best_rarity = maxi(best_rarity, int(entry["rarity"]))
		if bool(entry.get("new", false)):
			new_count += 1
		essence += int(entry["essence"])

	_reveal = Control.new()
	TalUi.full(_reveal)
	_reveal.mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := TalUi.dimmer(1.0)
	shade.color = Color(0.075, 0.045, 0.135)
	_reveal.add_child(shade)
	var backdrop := TalSummonRitual.new()
	backdrop.mode = TalSummonRitual.Mode.REVEAL
	backdrop.target_rarity = best_rarity
	backdrop.radius = 540.0
	backdrop.strength = 0.58
	backdrop.center = Vector2(0.5, 0.48)
	_reveal.add_child(backdrop)

	var holder := TalSafeArea.new()
	_ten_holder = holder
	_reveal.add_child(holder)
	var column := TalUi.vbox(8)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_child(column)
	var headline := TalUi.centered("Zehn Rufe!", "Titel", TalTheme.SCHRIFT_TITEL)
	column.add_child(headline)
	column.add_child(TalUi.centered("Ziehen bewegt jedes Monster in 3D  ·  Antippen öffnet die Nahansicht", "Leise", TalTheme.SCHRIFT_KLEIN))
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(grid)
	var tiles: Array[Control] = []
	for i in last_results.size():
		var entry: Dictionary = last_results[i]
		var tile := _ten_tile(entry)
		grid.add_child(tile)
		tiles.append(tile)
	var note_parts: Array[String] = []
	if new_count > 0:
		note_parts.append(tr("Lauter neue Freunde!") if new_count == last_results.size() else tr("%d neu im Tal") % new_count)
	if essence > 0:
		note_parts.append(tr("+%d Essenz für bekannte Gesichter") % essence)
	var note := TalUi.centered("  ·  ".join(note_parts), "Frei", TalTheme.SCHRIFT_TEXT)
	column.add_child(note)
	var buttons := TalUi.hbox(18)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(buttons)
	var again := TalUi.button(tr("Noch zehn  ·  %d") % Summoning.TEN_COST, "crystal", "", Vector2(320, TalTheme.ZIEL))
	again.disabled = not Summoning.can_summon_ten(profile)
	again.pressed.connect(func() -> void:
		close_reveal()
		summon_ten())
	buttons.add_child(again)
	var done := TalUi.button("Weiter", "check", "GoldKnopf", Vector2(260, TalTheme.ZIEL))
	done.pressed.connect(close_reveal)
	_ten_done = done
	buttons.add_child(done)

	var flash := ColorRect.new()
	var flash_tint := Color(1.0, 0.98, 0.92).lerp(TalInfo.RARITY_COLORS[best_rarity].lightened(0.45), 0.35)
	flash.color = Color(flash_tint, 0.0 if TalSettings.calm() else 0.78)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(flash)
	_reveal.add_child(flash)

	add_child(_reveal)
	if is_inside_tree():
		if best_rarity >= 2:
			get_tree().call_group("klang", "ui", "verwandlung")
		if TalSettings.calm():
			TalUi.appear(_reveal)
		else:
			_reveal.create_tween().tween_property(flash, "color:a", 0.0, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			TalUi.pop(headline, 0.18)
			for i in tiles.size():
				var entry: Dictionary = last_results[i]
				_animate_ten_tile(tiles[i], ten_portraits[i], i, int(entry["rarity"]))
			var tail_delay := tiles.size() * 0.055 + 0.08
			TalUi.appear(note, tail_delay)
			TalUi.appear(buttons, tail_delay + 0.05)
	TalUi.focus(done)


func _ten_tile(entry: Dictionary) -> Control:
	var id: String = entry["id"]
	var rarity := int(entry["rarity"])
	var is_new := bool(entry.get("new", false))
	var stage := int(profile.monsters[id]["stage"])
	var element: String = MonsterCatalog.ALL[id]["element"]
	var tile := PanelContainer.new()
	tile.add_theme_stylebox_override("panel", _rarity_tile_style(rarity, is_new))
	tile.custom_minimum_size = Vector2(218, 0)
	tile.mouse_filter = Control.MOUSE_FILTER_STOP
	tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tile.tooltip_text = "Ziehen bewegt in 3D, Antippen öffnet die Nahansicht."
	var column := TalUi.vbox(2)
	tile.add_child(column)

	var top := TalUi.hbox(6)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(top)
	top.add_child(TalUi.icon(TalInfo.element_icon(element), 20))
	var kind := TalUi.label(TalInfo.RARITY_NAMES[rarity], "Label", TalTheme.SCHRIFT_KLEIN)
	kind.add_theme_color_override("font_color", TalInfo.RARITY_COLORS[rarity])
	top.add_child(kind)

	var stage_box := Control.new()
	stage_box.custom_minimum_size = Vector2(190, 134)
	stage_box.mouse_filter = Control.MOUSE_FILTER_PASS
	column.add_child(stage_box)
	if rarity >= 2:
		var mini_burst := TalBurst.new()
		mini_burst.color = TalInfo.RARITY_COLORS[rarity]
		mini_burst.radius = 96.0 if rarity == 2 else 112.0
		mini_burst.rays = 10 if rarity == 2 else 14
		mini_burst.sparks = 14 if rarity == 2 else 22
		mini_burst.strength = 0.65 if rarity == 2 else 0.9
		stage_box.add_child(mini_burst)
	var portrait := TalPortrait.new(Vector2(190, 134), true)
	portrait.interactive = true
	portrait.tap_celebrates = false
	portrait.tooltip_text = tile.tooltip_text
	portrait.show_monster(id, stage)
	portrait.tapped.connect(func() -> void: show_inspect(entry))
	TalUi.full(portrait)
	ten_portraits.append(portrait)
	stage_box.add_child(portrait)

	column.add_child(TalUi.centered(MonsterCatalog.stage_name(id, stage), "Zahl", TalTheme.SCHRIFT_TEXT))
	column.add_child(TalUi.centered("Neu im Tal!" if is_new else Sprache.n("+%d Splitter", "+%d Splitter", int(entry["shards"])) % int(entry["shards"]), "Titel" if is_new else "Leise", TalTheme.SCHRIFT_KLEIN))
	tile.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
			tile.accept_event()
			show_inspect(entry))
	return tile


func _animate_ten_tile(tile: Control, portrait: TalPortrait, index: int, rarity: int) -> void:
	var delay := index * 0.055
	tile.modulate.a = 0.0
	tile.pivot_offset = Vector2(109.0, 112.0)
	tile.scale = Vector2(0.22, 0.86)
	var tween := tile.create_tween()
	tween.tween_interval(delay)
	tween.tween_property(tile, "modulate:a", 1.0, 0.14)
	tween.parallel().tween_property(tile, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if rarity >= 1:
		portrait.play_entrance(delay)


func _rarity_tile_style(rarity: int, is_new: bool) -> TalStyle:
	var s := TalTheme.plaque(16.0)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	var col: Color = TalInfo.RARITY_COLORS[clampi(rarity, 0, TalInfo.RARITY_COLORS.size() - 1)]
	match rarity:
		1:
			s.rim_top = col.lightened(0.35)
			s.rim_bottom = col.darkened(0.38)
			s.face_top = Color(0.16, 0.20, 0.28, 0.95)
			s.face_bottom = Color(0.09, 0.11, 0.17, 0.95)
			s.gloss = 0.12
		2:
			s.rim = 3.5
			s.rim_top = col.lightened(0.42)
			s.rim_bottom = col.darkened(0.35)
			s.face_top = Color(0.22, 0.14, 0.30, 0.96)
			s.face_bottom = Color(0.11, 0.07, 0.18, 0.96)
			s.glow = Color(col, 0.42)
			s.gloss = 0.18
		3:
			s.rim = 4.0
			s.rim_top = Color("fff4b8")
			s.rim_bottom = Color("c97f18")
			s.face_top = Color(0.32, 0.21, 0.09, 0.97)
			s.face_bottom = Color(0.16, 0.095, 0.04, 0.97)
			s.inner_line = Color(1.0, 0.90, 0.52, 0.38)
			s.glow = Color(col, 0.62)
			s.gloss = 0.26
	if is_new and rarity == 0:
		s.inner_line = Color(0.98, 0.86, 0.50, 0.32)
	return s


func _rarity_element_row(rarity: int, element: String) -> HBoxContainer:
	var row := TalUi.hbox(8)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var rarity_lbl := TalUi.label(TalInfo.RARITY_NAMES[rarity], "Frei", TalTheme.SCHRIFT_KNOPF)
	rarity_lbl.add_theme_color_override("font_color", TalInfo.RARITY_COLORS[rarity])
	row.add_child(rarity_lbl)
	row.add_child(TalUi.label("·", "Leise", TalTheme.SCHRIFT_KNOPF))
	row.add_child(TalUi.icon(TalInfo.element_icon(element), 28))
	row.add_child(TalUi.label(TalInfo.element_name(element), "Frei", TalTheme.SCHRIFT_KNOPF))
	return row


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
	var element: String = MonsterCatalog.ALL[id]["element"]
	_inspect = Control.new()
	TalUi.full(_inspect)
	_inspect.mouse_filter = Control.MOUSE_FILTER_STOP
	var backdrop := TalSummonRitual.new()
	backdrop.mode = TalSummonRitual.Mode.REVEAL
	backdrop.target_rarity = rarity
	backdrop.accent_color = TalInfo.monster_color(id).lightened(0.2)
	backdrop.radius = 440.0
	backdrop.center = Vector2(0.5, 0.40)
	_inspect.add_child(backdrop)
	var holder := TalSafeArea.new()
	_inspect.add_child(holder)
	var column := TalUi.vbox(4)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_child(column)
	column.add_child(TalUi.centered("Neu im Tal!" if is_new else "Nahansicht", "Titel", TalTheme.SCHRIFT_TITEL))
	column.add_child(TalUi.stars(stage, MonsterCatalog.MAX_STAGE, 30))
	inspect_portrait = TalPortrait.new(Vector2(440, 344), true)
	inspect_portrait.interactive = true
	inspect_portrait.tooltip_text = "Ziehen bewegt in 3D, Antippen freut."
	inspect_portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	inspect_portrait.show_monster(id, stage)
	column.add_child(inspect_portrait)
	_inspect.gui_input.connect(func(ev: InputEvent) -> void:
		if inspect_portrait != null and inspect_portrait.forward_input(ev):
			_inspect.accept_event())
	column.add_child(TalUi.centered("Ziehen bewegt in 3D  ·  Antippen freut", "Leise", TalTheme.SCHRIFT_KLEIN))
	column.add_child(TalUi.centered(MonsterCatalog.stage_name(id, stage), "Titel", TalTheme.SCHRIFT_TITEL))
	column.add_child(_rarity_element_row(rarity, element))
	if not is_new:
		var gains := TalUi.hbox(20)
		gains.alignment = BoxContainer.ALIGNMENT_CENTER
		gains.add_child(TalUi.amount("star", Sprache.n("+%d Splitter", "+%d Splitter", int(entry.get("shards", 0))) % int(entry.get("shards", 0))))
		gains.add_child(TalUi.amount("essence", tr("+%d Essenz") % int(entry.get("essence", 5))))
		column.add_child(gains)
	else:
		var joined := "Kämpft ab jetzt in deinem Team." if profile.team.has(id) else "Wartet im Lager auf einen Platz im Team."
		column.add_child(TalUi.centered(joined, "Frei", TalTheme.SCHRIFT_TEXT))
	column.add_child(TalUi.space(0, 6))
	var back := TalUi.button("Zurück zu den 10 Rufen", "check", "GoldKnopf", Vector2(360, 84))
	back.pressed.connect(close_inspect)
	column.add_child(back)
	_reveal.add_child(_inspect)
	inspect_portrait.play_entrance()
	TalUi.appear(_inspect)
	TalUi.pop(inspect_portrait, 0.22)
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
	_clear_ritual_overlay()
	if _reveal != null:
		_inspect = null
		inspect_portrait = null
		reveal_portrait = null
		_ten_holder = null
		_ten_done = null
		ten_portraits.clear()
		remove_child(_reveal)
		_reveal.queue_free()
		_reveal = null
	elif not _busy:
		return
	_busy = false
	_altar.self_modulate = Color.WHITE
	refresh(false)
	TalUi.focus(summon_button)


func _unhandled_input(event: InputEvent) -> void:
	if ritual_overlay != null and (event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		skip_ritual()
		return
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
