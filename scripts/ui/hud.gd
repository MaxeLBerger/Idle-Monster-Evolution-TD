class_name Hud
extends CanvasLayer
## Kampfanzeige: Quelle, Tau, Wellen, Monsterkarten, Tempo und Pause.
## Sie liest den Kampf nur; Befehle gehen als Signale an main.gd.

signal monster_picked(id: String)
signal wave_requested
signal speed_changed(factor: float)
signal upgrade_requested(slot: int)
signal sell_requested(slot: int)
signal leave_requested
signal quit_requested
## Fähigkeit, Zielwahl und Quelle stärken: main.gd reicht sie an die Simulation.
signal ability_requested(slot: int)
signal priority_requested(slot: int)
signal autocast_requested(slot: int, on: bool)
signal mend_requested
## Tastatur: dieser Bauplatz ist gemeint, wie ein Tipp aufs Feld (main.gd verbindet es mit tap).
signal slot_picked(slot: int)

const VICTORY_PAUSE := 1.6
const SPEEDS: Array[int] = [1, 2, 4]
const AUTO_DELAY := 4.0
const ARROWS: Dictionary = {KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN}

var sim: BattleSim
var cards: Dictionary = {}
var wave_button: Button
var pause_button: Button
var auto_button: Button
var speed_buttons: Dictionary = {}
var slot_panel: TalSlotPanel
var mend_button: Button
var guide: TalGuide
var speed: int = 1
var picked: String = ""
var paused: bool = false
## Mit den Pfeiltasten angepeilter freier Bauplatz, -1 ohne Peilung.
var cursor_slot: int = -1

var _selected_slot: int = -1
var _root: Control
var _lives: Label
var _lives_bar: TalBar
var _heart: TextureRect
var _tau: Label
var _tau_icon: TextureRect
var _wave_title: Label
var _wave_bar: TalBar
var _wave_left: Label
var _wave_mods: Label
var _guide_tick: float = 0.0
var _card_row: HBoxContainer
var _status_column: VBoxContainer
var _controls: HBoxContainer
var _messages: VBoxContainer
var _cursor_ring: Control
var _preview: PanelContainer
var _preview_title: Label
var _preview_row: VBoxContainer
var _hint: PanelContainer
var _hint_label: Label
var _cancel: Button
var _banner: Label
var _banner_sub: Label
var _flash: ColorRect
var _pause_holder: Control
var _wave_total: int = 0
var _wave_gone: int = 0
var _auto_left: float = -1.0
var _hint_override: String = ""
var _hint_time: float = 0.0


func _init() -> void:
	layer = 5


func bind(p_sim: BattleSim) -> void:
	sim = p_sim
	TalSession.begin(sim)
	_build()
	sim.resources_changed.connect(_refresh)
	sim.monster_placed.connect(_on_placed)
	sim.monster_upgraded.connect(func(_m: MonsterUnit) -> void: _refresh())
	sim.monster_removed.connect(func(_m: MonsterUnit) -> void: _refresh())
	sim.wave_started.connect(_on_wave_started)
	sim.wave_cleared.connect(_on_wave_cleared)
	sim.enemy_died.connect(func(_e: EnemyUnit) -> void: _enemy_gone(false))
	sim.enemy_leaked.connect(func(_e: EnemyUnit) -> void: _enemy_gone(true))
	sim.priority_changed.connect(func(_m: MonsterUnit) -> void: _refresh())
	sim.wave_modified.connect(_on_wave_modified)
	sim.wave_called_early.connect(func(_w: int, bonus: int) -> void: _say(tr("Vorgezogen: +%d Tau!") % bonus))
	sim.guardian_warning.connect(func(boss: EnemyUnit) -> void: _say(tr(GuardianArts.RULES[boss.id].hint)))
	sim.guardian_interrupted.connect(func(_boss: EnemyUnit) -> void: _say(tr("Zauber unterbrochen!")))
	sim.boss_phase_changed.connect(_on_boss_phase)
	sim.boss_breath.connect(func(_b: EnemyUnit, _m: Array, _s: float) -> void: _say("Nebelhauch! Die Monster sind kurz benommen."))
	sim.rubble_cleared.connect(func(_s: int) -> void: _say("Geröll weggeräumt! Der Bauplatz ist frei."))
	sim.hazard_triggered.connect(func(kind: String) -> void:
		if kind == "geysir":
			_say("Dampfgeysir! Nebelwesen werden gebremst.")
		elif kind == "sternenrune":
			_say("Die Sternenrune ist weitergewandert!"))
	sim.campaign_cleared.connect(_on_campaign_cleared)
	_refresh()
	_show_preview()
	show_slot(-1)


## -1 blendet die Aktionen für ein gesetztes Monster aus.
func show_slot(slot: int) -> void:
	_selected_slot = slot if sim.monsters.has(slot) else -1
	slot_panel.visible = _selected_slot >= 0
	if slot_panel.visible:
		# Auf die freie Seite, damit das Monster sichtbar bleibt.
		var right := sim.map.slots[slot].x <= sim.map.bounds.get_center().x
		slot_panel.anchor_left = 1.0 if right else 0.0
		slot_panel.anchor_right = slot_panel.anchor_left
		slot_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN if right else Control.GROW_DIRECTION_END
		slot_panel.offset_left = 0
		slot_panel.offset_right = 0
		slot_panel.show_monster(sim, slot)
		TalUi.appear(slot_panel)
	elif slot >= 0 and sim.is_rubble(slot):
		_say(tr("Geröllplatz: benötigt %d Tau zum Freiräumen.") % sim.rubble_cost(slot))
	elif slot >= 0 and picked.is_empty() and sim.monsters.size() < sim.team.size():
		_say("Wähle zuerst unten ein Monster.")
	_layout_preview()


## Ziel der Tau-Tropfen in Bildschirmkoordinaten.
func tau_anchor() -> Vector2:
	return _tau_icon.get_global_rect().get_center()


func pulse_tau() -> void:
	if _tau_icon.scale.x <= 1.01:
		TalUi.pop(_tau_icon, 0.18)


func selected_slot() -> int:
	return _selected_slot


## Karte angetippt oder Zifferntaste.
func pick(id: String) -> void:
	if not sim.team.has(id):
		return
	if sim.is_placed(id):
		for slot: int in sim.monsters:
			if (sim.monsters[slot] as MonsterUnit).id == id:
				_cancel_pick()
				show_slot(slot)
		return
	if picked == id:
		_cancel_pick()
		return
	if sim.tau < TalInfo.price(id):
		_say("Noch nicht genug Tau. Nebelwesen und Wellen bringen mehr.")
		TalUi.pop(_tau_icon, 0.5)
		return
	picked = id
	monster_picked.emit(id)
	_refresh()


func set_speed(factor: int) -> void:
	speed = factor if SPEEDS.has(factor) else 1
	for f: int in speed_buttons:
		(speed_buttons[f] as Button).theme_type_variation = "GoldKnopf" if f == speed else ""
	if not paused:
		speed_changed.emit(float(speed))


## Erst den Jubel zeigen, dann anhalten: sonst läuft mit Auto-Wellen sofort die nächste an.
func _on_campaign_cleared(_wave: int) -> void:
	_announce("Das Tal atmet auf!", "Ab jetzt zieht der Nebel endlos weiter.")
	if is_inside_tree():
		get_tree().create_timer(VICTORY_PAUSE).timeout.connect(open_pause.bind(true))


func open_pause(won: bool = false) -> void:
	if paused:
		return
	paused = true
	speed_changed.emit(0.0)
	var screen := TalPauseScreen.new(sim, won)
	screen.closed.connect(_resume)
	screen.leave_pressed.connect(func() -> void: leave_requested.emit())
	screen.quit_pressed.connect(func() -> void: quit_requested.emit())
	screen.settings_pressed.connect(func() -> void:
		var settings := TalSettingsScreen.new()
		settings.closed.connect(_sync_auto)
		settings.quit_pressed.connect(func() -> void: quit_requested.emit())
		_pause_holder.add_child(settings))
	_pause_holder.add_child(screen)


func _resume() -> void:
	paused = false
	speed_changed.emit(float(speed))


func _build() -> void:
	_root = Control.new()
	_root.theme = TalTheme.theme()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(_root)
	add_child(_root)

	_flash = ColorRect.new()
	_flash.color = Color(0.8, 0.12, 0.08, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(_flash)
	_root.add_child(_flash)

	var safe := TalSafeArea.new()
	_root.add_child(safe)
	var area := Control.new()
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe.add_child(area)

	_build_status(area)
	_build_controls(area)
	_build_bottom(area)
	_build_preview(area)
	_build_messages(area)

	slot_panel = TalSlotPanel.new()
	slot_panel.offset_top = 150
	slot_panel.ability_pressed.connect(func() -> void: cast(_selected_slot))
	slot_panel.priority_pressed.connect(func() -> void: priority_requested.emit(_selected_slot))
	slot_panel.autocast_pressed.connect(func(on: bool) -> void:
		autocast_requested.emit(_selected_slot, on)
		_refresh())
	slot_panel.upgrade_pressed.connect(func() -> void: upgrade_requested.emit(_selected_slot))
	slot_panel.sell_pressed.connect(func() -> void: sell_requested.emit(_selected_slot))
	slot_panel.close_pressed.connect(func() -> void: show_slot(-1))
	area.add_child(slot_panel)
	for control: Control in [_card_row, wave_button, slot_panel]:
		control.item_rect_changed.connect(_layout_preview, CONNECT_DEFERRED)

	_pause_holder = Control.new()
	_pause_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(_pause_holder)
	_root.add_child(_pause_holder)

	_cursor_ring = Control.new()
	_cursor_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(_cursor_ring)
	_cursor_ring.draw.connect(_draw_cursor)
	_root.add_child(_cursor_ring)

	guide = TalGuide.new()
	guide.skip_button.focus_mode = Control.FOCUS_NONE
	guide.skipped.connect(func() -> void:
		TutorialGuide.skip(TalSession.profile)
		refresh_guide())
	_root.add_child(guide)


func _build_status(area: Control) -> void:
	var column := TalUi.vbox(8)
	_status_column = column
	area.add_child(column)
	var top := TalUi.hbox(10)
	column.add_child(top)
	var status := TalUi.panel("Plakette")
	status.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(status)
	mend_button = TalUi.button("", "heart", "GruenKnopf", Vector2(0, TalTheme.ZIEL))
	mend_button.focus_mode = Control.FOCUS_NONE
	mend_button.tooltip_text = "Quelle stärken: ein Leben gegen Tau (Taste H)"
	mend_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KLEIN)
	mend_button.add_theme_constant_override("icon_max_width", 34)
	mend_button.visible = false
	mend_button.pressed.connect(func() -> void: mend_requested.emit())
	top.add_child(mend_button)
	var row := TalUi.hbox(10)
	status.add_child(row)
	_heart = TalUi.icon("spring", 48)
	row.add_child(_heart)
	var life := TalUi.vbox(2)
	life.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(life)
	_lives = TalUi.label("", "Zahl", TalTheme.SCHRIFT_TEXT)
	life.add_child(_lives)
	_lives_bar = TalBar.new(16, 170)
	life.add_child(_lives_bar)
	row.add_child(TalUi.space(10))
	_tau_icon = TalUi.icon("tau", 46)
	row.add_child(_tau_icon)
	_tau = TalUi.label("", "Titel", TalTheme.SCHRIFT_GROSS)
	_tau.custom_minimum_size.x = 84
	row.add_child(_tau)
	status.tooltip_text = "Leben der Quelle und dein Tau zum Aufstellen"

	var wave := TalUi.panel("Plakette")
	wave.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(wave)
	var wave_column := TalUi.vbox(0)
	wave.add_child(wave_column)
	var wave_row := TalUi.hbox(10)
	wave_column.add_child(wave_row)
	wave_row.add_child(TalUi.icon("wave", 36))
	_wave_title = TalUi.label("", "Zahl", TalTheme.SCHRIFT_TEXT)
	_wave_title.custom_minimum_size.x = 100
	wave_row.add_child(_wave_title)
	_wave_bar = TalBar.new(18, 150)
	_wave_bar.set_colors(Color("8d8fd6"))
	wave_row.add_child(_wave_bar)
	_wave_left = TalUi.label("", "Leise", TalTheme.SCHRIFT_KLEIN)
	_wave_left.custom_minimum_size.x = 58
	wave_row.add_child(_wave_left)
	_wave_mods = TalUi.label("", "Leise", TalTheme.SCHRIFT_KLEIN)
	_wave_mods.add_theme_color_override("font_color", Color("cdb6ff"))
	_wave_mods.visible = false
	wave_column.add_child(_wave_mods)


func _build_preview(area: Control) -> void:
	_preview = TalUi.panel("Plakette")
	_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(_preview)
	_preview.minimum_size_changed.connect(_layout_preview, CONNECT_DEFERRED)
	var list := TalUi.vbox(2)
	_preview.add_child(list)
	_preview_title = TalUi.label("Als Nächstes", "Leise", TalTheme.SCHRIFT_KLEIN)
	list.add_child(_preview_title)
	_preview_row = TalUi.vbox(3)
	list.add_child(_preview_row)


func _layout_preview() -> void:
	if not picked.is_empty() or sim.wave_active:
		_preview.hide()
		return
	_preview.reset_size()
	const GAP := 12.0
	const SIDE_GAP := 6.0
	var button := wave_button.get_rect()
	var card_area := _card_row.get_rect()
	var at := Vector2(button.position.x - SIDE_GAP, button.end.y) - _preview.size
	if at.x < card_area.end.x + SIDE_GAP:
		at = Vector2(button.end.x, button.position.y - GAP) - _preview.size
	var details := slot_panel.get_rect()
	if slot_panel.visible and details.intersects(Rect2(at, _preview.size)):
		at = Vector2(details.position.x - GAP, card_area.position.y - GAP) - _preview.size
	_preview.position = at
	_preview.show()


func _build_controls(area: Control) -> void:
	var row := TalUi.hbox(10)
	_controls = row
	row.anchor_left = 1.0
	row.anchor_right = 1.0
	row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	area.add_child(row)
	for factor: int in SPEEDS:
		var b := TalUi.button("%d×" % factor, "", "GoldKnopf" if factor == 1 else "", Vector2(TalTheme.ZIEL, TalTheme.ZIEL))
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = tr("Tempo %d (Taste F)") % factor
		b.pressed.connect(func() -> void: set_speed(factor))
		speed_buttons[factor] = b
		row.add_child(b)
	row.add_child(TalUi.space(8))
	auto_button = TalUi.icon_button("auto", "Wellen von selbst starten")
	auto_button.focus_mode = Control.FOCUS_NONE
	auto_button.pressed.connect(func() -> void:
		TalSettings.set_value("auto_wellen", not TalSettings.auto_waves())
		_sync_auto()
		_say("Wellen starten von selbst." if TalSettings.auto_waves() else "Wellen startest du selbst."))
	row.add_child(auto_button)
	_sync_auto()
	pause_button = TalUi.icon_button("pause", "Pause (Taste P oder Esc)")
	pause_button.focus_mode = Control.FOCUS_NONE
	pause_button.pressed.connect(open_pause)
	row.add_child(pause_button)


func _build_bottom(area: Control) -> void:
	var row := TalUi.hbox(12)
	row.anchor_top = 1.0
	row.anchor_bottom = 1.0
	row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	area.add_child(row)
	_card_row = row
	var index := 0
	for id: String in sim.team:
		index += 1
		var card := TalMonsterCard.new(id, int(sim.team[id]["stage"]), index)
		card.pressed.connect(func() -> void: pick(id))
		cards[id] = card
		row.add_child(card)

	wave_button = TalUi.button("", "swords", "GoldKnopf", Vector2(270, 112))
	wave_button.anchor_left = 1.0
	wave_button.anchor_right = 1.0
	wave_button.anchor_top = 1.0
	wave_button.anchor_bottom = 1.0
	wave_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	wave_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	wave_button.focus_mode = Control.FOCUS_NONE
	wave_button.tooltip_text = "Leertaste"
	wave_button.add_theme_constant_override("icon_max_width", 56)
	wave_button.pressed.connect(_request_wave)
	area.add_child(wave_button)


func _build_messages(area: Control) -> void:
	var top := TalUi.vbox(6)
	_messages = top
	top.anchor_left = 0.5
	top.anchor_right = 0.5
	top.grow_horizontal = Control.GROW_DIRECTION_BOTH
	top.offset_top = 96
	area.add_child(top)
	_hint = TalUi.panel("Pergament")
	_hint.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(_hint)
	var row := TalUi.hbox(14)
	_hint.add_child(row)
	_hint_label = TalUi.label("", "Tinte", TalTheme.SCHRIFT_TEXT)
	row.add_child(_hint_label)
	_cancel = TalUi.button("Abbrechen", "", "", Vector2(170, TalTheme.ZIEL))
	_cancel.focus_mode = Control.FOCUS_NONE
	_cancel.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KLEIN)
	_cancel.pressed.connect(_cancel_pick)
	row.add_child(_cancel)
	_banner = TalUi.centered("", "Titel", 64)
	_banner.modulate.a = 0.0
	top.add_child(_banner)
	_banner_sub = TalUi.centered("", "Frei", TalTheme.SCHRIFT_KNOPF)
	_banner_sub.modulate.a = 0.0
	top.add_child(_banner_sub)


func _sync_auto() -> void:
	auto_button.modulate = Color.WHITE if TalSettings.auto_waves() else Color(0.72, 0.68, 0.66)
	for state: String in ["normal", "hover"]:
		var style := TalTheme.button_style(TalTheme.Knopf.GRUEN if TalSettings.auto_waves() else TalTheme.Knopf.HOLZ, state)
		style.content_margin_left = 12
		style.content_margin_right = 12
		style.content_margin_top = 9
		style.content_margin_bottom = 16
		auto_button.add_theme_stylebox_override(state, style)


func _refresh() -> void:
	_lives.text = tr("Quelle %d / %d") % [sim.lives, BattleSim.START_LIVES]
	var share := float(sim.lives) / BattleSim.START_LIVES
	_lives_bar.glide(share)
	_lives_bar.set_colors(Color("7fc94a") if share > 0.5 else (Color("e9a52c") if share > 0.25 else Color("d9503a")))
	if _tau.text != str(sim.tau):
		_tau.text = str(sim.tau)
	var shown_wave := maxi(sim.wave, 1)
	if shown_wave <= sim.map.campaign_waves:
		_wave_title.text = tr("Welle %d / %d") % [shown_wave, sim.map.campaign_waves]
	else:
		_wave_title.text = tr("Welle %d") % shown_wave
	if picked != "" and sim.is_placed(picked):
		picked = ""
	for id: String in cards:
		(cards[id] as TalMonsterCard).update_state(sim.tau, sim.is_placed(id), picked == id)
	var cost := sim.mend_cost()
	mend_button.visible = cost > 0
	mend_button.text = tr("+1 Leben\n%d Tau") % cost
	mend_button.disabled = sim.tau < cost
	var next := sim.preview_wave(sim.wave + 1) if not sim.wave_active else []
	for id: String in cards:
		(cards[id] as TalMonsterCard).set_advantage(TalInfo.advantage(MonsterCatalog.ALL[id]["element"], next))
	if _selected_slot >= 0:
		if sim.monsters.has(_selected_slot):
			slot_panel.show_monster(sim, _selected_slot)
		else:
			show_slot(-1)
	_layout_preview()


## Fähigkeit des Monsters auf diesem Platz von Hand auslösen.
func cast(slot: int) -> void:
	var m: MonsterUnit = sim.monsters.get(slot)
	if m == null or m.ability.is_empty():
		return
	if not sim.can_cast(slot):
		_say("Die Fähigkeit lädt noch." if sim.wave_active else "Fähigkeiten wirken nur während einer Welle.")
		return
	ability_requested.emit(slot)
	# main.gd wirkt sofort; blieb sie geladen, gab es kein lohnendes Ziel.
	if m.ability_left <= 0.0:
		_say("Gerade kein lohnendes Ziel in Reichweite.")
	_refresh()


func _on_wave_modified(_wave: int, modifiers: Array) -> void:
	_banner_sub.text = TalInfo.modifier_names(modifiers)


func _on_boss_phase(boss: EnemyUnit, _phase: int) -> void:
	var title := tr("Der Nebelfürst wandelt sich!") if boss.id == "nebelfuerst" else tr("%s wandelt sich!") % tr(String(EnemyCatalog.ALL[boss.id]["name"]))
	_announce(title, tr("Jetzt anfällig: %s") % TalInfo.element_list(boss.weak))


func _on_placed(monster: MonsterUnit) -> void:
	picked = ""
	_hint_override = ""
	_refresh()
	if cards.has(monster.id):
		TalUi.pop(cards[monster.id], 0.1)


func _on_wave_started(wave: int) -> void:
	# Vorgezogene Wellen laufen nebeneinander, dann zählt alles zusammen.
	if sim.open_waves.size() > 1:
		_wave_total += TalInfo.wave_total(wave, sim)
	else:
		_wave_total = TalInfo.wave_total(wave, sim)
		_wave_gone = 0
	_auto_left = -1.0
	_wave_bar.value = float(_wave_gone) / maxi(_wave_total, 1)
	_wave_left.text = tr("noch %d") % (_wave_total - _wave_gone)
	_show_mods(wave)
	_refresh()
	var boss_id := ""
	for entry: Dictionary in TalInfo.wave_preview(wave, sim):
		var eid := String(entry["id"])
		if EnemyCatalog.is_boss_id(eid):
			boss_id = eid
			break
	var sub := "Der Nebel zieht heran."
	if boss_id == "nebelfuerst":
		sub = "Der Nebelfürst naht!"
	elif not boss_id.is_empty():
		sub = tr("Wächter naht: %s!") % tr(String(EnemyCatalog.ALL[boss_id]["name"]))
	_announce(tr("Welle %d") % wave, sub)


## Besonderheiten der laufenden Welle und das Wochenereignis unter der Wellenanzeige.
func _show_mods(wave: int) -> void:
	var names := TalInfo.modifier_names(sim.modifiers_for(wave))
	if sim.rule.has("name"):
		var event := tr(String(sim.rule["name"]))
		names = event if names.is_empty() else "%s · %s" % [event, names]
	_wave_mods.text = names
	_wave_mods.visible = not names.is_empty()


## Sprachwechsel: feste Texte übersetzt Godot selbst, die zusammengesetzten entstehen hier neu.
func _notification(what: int) -> void:
	if what != NOTIFICATION_TRANSLATION_CHANGED or sim == null or _root == null:
		return
	_hint_override = ""
	_banner.text = ""
	_banner_sub.text = ""
	slot_panel.retranslate()
	_refresh()
	if sim.wave_active:
		_wave_left.text = tr("noch %d") % maxi(_wave_total - _wave_gone, sim.enemies.size())
		_show_mods(sim.wave)
	else:
		_show_preview()
	for factor: int in speed_buttons:
		(speed_buttons[factor] as Button).tooltip_text = tr("Tempo %d (Taste F)") % factor


func _on_wave_cleared(wave: int, gold: int) -> void:
	_announce(tr("Welle %d geschafft!") % wave, tr("+%d Gold für die Heimkehr") % gold)
	if not sim.wave_active:
		_wave_bar.glide(1.0)
		_wave_left.text = "frei"
		_wave_mods.visible = false
		_show_preview()
	_refresh()


func _enemy_gone(leaked: bool) -> void:
	_wave_gone += 1
	if _wave_total > 0:
		_wave_bar.value = float(_wave_gone) / _wave_total
		# Diener und Fetzen kommen zur Vorschau hinzu.
		_wave_left.text = tr("noch %d") % maxi(_wave_total - _wave_gone, sim.enemies.size())
	if leaked:
		TalUi.pop(_heart, 0.6)
		if is_inside_tree() and not TalSettings.calm():
			_flash.color.a = 0.28
			_flash.create_tween().tween_property(_flash, "color:a", 0.0, 0.5)


func _show_preview() -> void:
	var next := sim.wave + 1
	_preview_title.text = tr("Als Nächstes: Welle %d") % next
	TalUi.clear(_preview_row)
	if sim.map.path_count() > 1:
		var routes: Array[String] = []
		for group: Dictionary in sim.preview_wave(next):
			var code := String.chr(65 + int(group.path))
			if not routes.has(code):
				routes.append(code)
		_preview_title.text += "  ·  " + " + ".join(routes)
	var elements := false
	for entry: Dictionary in TalInfo.wave_preview(next, sim):
		var def: Dictionary = EnemyCatalog.ALL[entry["id"]]
		var item := TalUi.hbox(6)
		var orb := TalUi.icon("skull_mist", 38)
		orb.texture = CampaignArt.portrait(String(entry["id"]))
		item.add_child(orb)
		var names := TalUi.vbox(-4)
		names.custom_minimum_size.x = 176
		names.add_child(TalUi.label("%d× %s" % [int(entry["count"]), tr(def["name"])], "Label", TalTheme.SCHRIFT_KLEIN))
		var traits := TalInfo.trait_names(entry["id"])
		if not traits.is_empty():
			names.add_child(TalUi.label(traits, "Leise", 15))
		item.add_child(names)
		for group: Array in [["arrow_up", def.get("weak", [])], ["shield", def.get("resist", [])]]:
			var part := TalUi.hbox(1)
			part.custom_minimum_size.x = 90
			if not (group[1] as Array).is_empty():
				elements = true
				part.add_child(TalUi.icon(group[0], 26))
				for element: String in group[1]:
					part.add_child(TalUi.icon(TalInfo.element_icon(element), 32))
			item.add_child(part)
		_preview_row.add_child(item)
	for id: String in sim.modifiers_for(next):
		var mod: Dictionary = ModifierCatalog.ALL[id]
		var line := TalUi.paragraph("%s: %s" % [tr(mod["name"]), tr(mod["desc"])], 400, "Label", TalTheme.SCHRIFT_KLEIN - 1)
		line.add_theme_color_override("font_color", Color("cdb6ff"))
		_preview_row.add_child(line)
	if sim.rule.has("name"):
		var text := tr("%s: %s") % [tr(String(sim.rule["name"])), tr(String(sim.rule["text"]))]
		var event := TalUi.paragraph(text, 400, "Label", TalTheme.SCHRIFT_KLEIN)
		event.add_theme_color_override("font_color", TalTheme.LEUCHTEN)
		_preview_row.add_child(event)
	if elements:
		var legend := TalUi.hbox(4)
		legend.add_child(TalUi.icon("arrow_up", 18))
		legend.add_child(TalUi.label("anfällig", "Leise", 15))
		legend.add_child(TalUi.space(10))
		legend.add_child(TalUi.icon("shield", 18))
		legend.add_child(TalUi.label("hält stand", "Leise", 15))
		_preview_row.add_child(legend)
	_layout_preview()


func _announce(text: String, sub: String) -> void:
	_banner.text = text
	_banner_sub.text = sub
	if not is_inside_tree():
		return
	for l: Label in [_banner, _banner_sub]:
		l.modulate.a = 1.0
		var tween := l.create_tween()
		tween.tween_interval(1.5)
		tween.tween_property(l, "modulate:a", 0.0, 0.6)


func _say(text: String) -> void:
	_hint_override = text
	_hint_time = 2.6


func _cancel_pick() -> void:
	cursor_slot = -1
	if picked.is_empty():
		return
	picked = ""
	monster_picked.emit("")
	_refresh()


func _request_wave() -> void:
	if sim.can_start_wave():
		_auto_left = -1.0
		wave_requested.emit()


func _process(delta: float) -> void:
	if sim == null:
		return
	_hint_time -= delta
	if _hint_time <= 0.0:
		_hint_override = ""
	var text := _hint_override
	if text.is_empty() and not picked.is_empty():
		text = tr("Tippe auf einen freien Bauplatz für %s.") % tr(MonsterCatalog.stage_name(picked, int(sim.team[picked]["stage"])))
	elif text.is_empty() and sim.wave == 0 and sim.monsters.is_empty() and not guide.visible:
		text = "Wähle unten ein Monster und stelle es auf einen Bauplatz."
	var docked := guide.visible and guide.dock.has_area()
	_messages.offset_top = 96.0
	if docked:
		var below := guide.bubble.get_global_rect().end.y - (_messages.get_parent() as Control).global_position.y
		_messages.offset_top = maxf(96.0, below + 8.0)
		text = _hint_override
	_hint.visible = not text.is_empty() and _banner.modulate.a <= 0.01
	_hint_label.text = text
	_cancel.visible = not picked.is_empty()
	_cursor_ring.queue_redraw()
	_update_wave_button(delta)
	if _selected_slot >= 0 and slot_panel.visible:
		slot_panel.tick(sim, _selected_slot)
	_update_ready_marks()
	_guide_tick -= delta
	if _guide_tick <= 0.0:
		_guide_tick = 0.2
		refresh_guide()


## Karte zeigt, wenn eine Fähigkeit auf den Finger wartet (Selbstauslöser aus).
func _update_ready_marks() -> void:
	var ready: Dictionary = {}
	for slot: int in sim.monsters:
		var m: MonsterUnit = sim.monsters[slot]
		if not m.autocast and sim.can_cast(slot):
			ready[m.id] = true
	for id: String in cards:
		(cards[id] as TalMonsterCard).set_ready(ready.has(id))


## Himmel zwischen Quellen-Anzeige und Tempo-Knöpfen. In der Pause bleibt die Blase am Ziel.
func _guide_strip() -> Rect2:
	if paused or not is_inside_tree():
		return Rect2()
	var origin := guide.global_position
	var left := _status_column.get_global_rect().end.x - origin.x
	var controls := _controls.get_global_rect()
	return TalGuide.strip(guide.size, left, controls.position.x - origin.x, controls.position.y - origin.y)


## Der fällige Schritt der Führung im Kampf.
func refresh_guide() -> void:
	var p := TalSession.profile
	if p == null or sim.lost:
		guide.show_step({})
		return
	var step := TutorialGuide.current(p, "kampf")
	# Heim geht es erst nach dem Kampagnenziel, vorher bräche die Führung den Kampf ab.
	if String(step.get("id", "")) == "heimkehr" and sim.waves_cleared < sim.map.campaign_waves:
		step = {}
	var target: Control = null
	match String(step.get("focus", "")):
		"monster_leiste":
			target = _card_row
		"knopf_welle":
			target = wave_button
		"knopf_lager":
			target = pause_button
	if paused:
		var pause := _pause_holder.get_child(_pause_holder.get_child_count() - 1) if _pause_holder.get_child_count() > 0 else null
		if String(step.get("focus", "")) == "knopf_lager" and pause is TalPauseScreen:
			target = (pause as TalPauseScreen).leave_button
		else:
			step = {}
	guide.dock = _guide_strip()
	# Im Siegfenster sagt der Knopf selbst, was er tut: nur der Rahmen, keine Blase über der Tafel.
	guide.show_step(step, target, not paused)


func _update_wave_button(delta: float) -> void:
	var next := sim.wave + 1
	if sim.wave_active:
		_auto_left = -1.0
		wave_button.disabled = not sim.can_call_early()
		wave_button.text = tr("Vorziehen +%d Tau") % sim.early_bonus() if sim.can_call_early() else tr("Welle läuft")
		return
	wave_button.disabled = sim.lost
	wave_button.text = tr("Welle %d starten") % next
	# Die erste Welle beginnt immer von Hand, damit in Ruhe aufgestellt werden kann.
	if not TalSettings.auto_waves() or sim.lost or sim.wave == 0 or paused:
		_auto_left = -1.0
		return
	_auto_left = AUTO_DELAY if _auto_left < 0.0 else _auto_left - delta
	if _auto_left <= 0.0:
		_request_wave()
	else:
		wave_button.text = tr("Welle %d in %d") % [next, ceili(_auto_left)]


func _unhandled_input(event: InputEvent) -> void:
	if sim == null:
		return
	if event is InputEventMouseMotion:
		cursor_slot = -1
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		_cancel_pick()
		show_slot(-1)
		return
	if not event.is_pressed() or event.is_echo() or paused:
		return
	if event.is_action_pressed("ui_cancel"):
		if not picked.is_empty():
			_cancel_pick()
		elif _selected_slot >= 0:
			show_slot(-1)
		else:
			open_pause()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey:
		if _hotkey((event as InputEventKey).keycode):
			get_viewport().set_input_as_handled()


func _hotkey(key: int) -> bool:
	if key >= KEY_1 and key <= KEY_5:
		var ids := cards.keys()
		if key - KEY_1 < ids.size():
			pick(ids[key - KEY_1])
		return true
	if ARROWS.has(key):
		_move_cursor(ARROWS[key])
		return true
	match key:
		KEY_SPACE, KEY_ENTER:
			if cursor_slot >= 0 and not picked.is_empty():
				var slot := cursor_slot
				cursor_slot = -1
				slot_picked.emit(slot)
			else:
				_request_wave()
		KEY_F:
			set_speed(SPEEDS[(SPEEDS.find(speed) + 1) % SPEEDS.size()])
		KEY_P:
			open_pause()
		KEY_Q:
			if _selected_slot >= 0:
				cast(_selected_slot)
		KEY_E:
			var m: MonsterUnit = sim.monsters.get(_selected_slot)
			if m != null:
				autocast_requested.emit(_selected_slot, not m.autocast)
				_refresh()
		KEY_T:
			if _selected_slot >= 0:
				priority_requested.emit(_selected_slot)
		KEY_H:
			if sim.mend_cost() > 0:
				mend_requested.emit()
		KEY_U:
			if _selected_slot >= 0:
				upgrade_requested.emit(_selected_slot)
		KEY_R:
			if _selected_slot >= 0:
				sell_requested.emit(_selected_slot)
		_:
			return false
	return true


## Nächster Bauplatz in Pfeilrichtung unter den erlaubten; ohne Ausgangspunkt der mittigste.
## Kartenpunkte: x nach rechts, y nach unten, wie auf dem Bildschirm.
static func next_slot(points: PackedVector2Array, candidates: Array[int], from: int, direction: Vector2) -> int:
	if candidates.is_empty():
		return -1
	var best := from
	var score := INF
	for i: int in candidates:
		var value := points[i].length()
		if from >= 0:
			var step := points[i] - points[from]
			var along := step.dot(direction)
			if along <= 0.1:
				continue
			value = along + absf(step.dot(direction.orthogonal())) * 2.0
		if value < score:
			score = value
			best = i
	return best


## Mit gewähltem Monster wandert die Peilung über freie Plätze, sonst die Auswahl über die Monster.
func _move_cursor(direction: Vector2) -> void:
	var placing := not picked.is_empty()
	var candidates: Array[int] = []
	for i in sim.map.slots.size():
		if sim.monsters.has(i) != placing:
			candidates.append(i)
	var from := cursor_slot if placing else _selected_slot
	var next := next_slot(sim.map.slots, candidates, from, direction)
	if next < 0:
		return
	if placing:
		cursor_slot = next
	elif next != _selected_slot:
		slot_picked.emit(next)


func _draw_cursor() -> void:
	if cursor_slot < 0 or picked.is_empty() or paused:
		return
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var at := sim.map.slots[cursor_slot]
	var center := camera.unproject_position(Vector3(at.x, 0.1, at.y))
	var edge := camera.unproject_position(Vector3(at.x + MapData.SLOT_RADIUS * 1.25, 0.1, at.y))
	var radius := absf(edge.x - center.x)
	_cursor_ring.draw_set_transform(center, 0.0, Vector2(1.0, 0.68))
	_cursor_ring.draw_arc(Vector2.ZERO, radius + 2.0, 0.0, TAU, 48, Color(0.1, 0.05, 0.02, 0.7), 10.0, true)
	_cursor_ring.draw_arc(Vector2.ZERO, radius + 2.0, 0.0, TAU, 48, Color("fffdf0"), 5.0, true)
