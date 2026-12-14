class_name TalEventScreen
extends TalScreen
## Das laufende Wochenereignis: Beschreibung, Kampfregel, Zielleiste mit drei Stufen und ihre Belohnungen.

signal changed

const COLUMN_WIDTH := 388.0
const COLUMN_GAP := 18

var profile: Profile
var resources: TalResources
## Stufe (0 bis 2) -> Abholknopf.
var claim_buttons: Dictionary = {}
var note: Label
var remaining: Label

var _event: Dictionary = {}
var _column: VBoxContainer
var _cards: Array[Control] = []
var _carried: Dictionary = {}
var _tick: float = 0.0


func _init(p_profile: Profile) -> void:
	profile = p_profile
	_event = Events.current(profile, GameClock.now())
	super(tr(String(_event.get("name", "Ereignis"))), "event")
	resources = TalResources.new()
	header.add_child(resources)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	body.add_child(center)
	_column = TalUi.vbox(14)
	center.add_child(_column)
	_carried = Events.take_carried(profile)
	resources.refresh(profile, false)
	_build()


func _ready() -> void:
	super()
	for button: Button in claim_buttons.values():
		if not button.disabled:
			TalUi.focus(button)
			return
	TalUi.focus(close_button)


## Holt eine Stufe ab, {} wenn nichts fällig ist.
func claim(tier: int) -> Dictionary:
	var reward := Events.claim(profile, tier, GameClock.now())
	if reward.is_empty():
		return {}
	_event = Events.current(profile, GameClock.now())
	changed.emit()
	resources.refresh(profile, true)
	_build()
	note.text = tr("Abgeholt: %s") % _reward_text(reward)
	note.add_theme_color_override("font_color", TalTheme.GRUEN)
	TalUi.pop(_cards[tier], 0.06)
	return reward


func _process(delta: float) -> void:
	_tick += delta
	if _tick < 1.0 or _event.is_empty():
		return
	_tick = 0.0
	var now := Events.current(profile, GameClock.now())
	if now.is_empty():
		close()
		return
	remaining.text = _remaining_text(int(now["remaining"]))
	# Wochenwechsel, während das Fenster offen ist.
	if now["id"] != _event["id"]:
		_event = now
		(header.get_child(2) as Label).text = tr(String(now["name"]))
		_carried = Events.take_carried(profile)
		changed.emit()
		resources.refresh(profile, true)
		_build()


func _build() -> void:
	TalUi.clear(_column)
	claim_buttons.clear()
	_cards.clear()
	if _event.is_empty():
		return
	_column.add_child(_description())
	_column.add_child(_goal_line())
	var steps := TalUi.hbox(COLUMN_GAP)
	_column.add_child(steps)
	var from := 0
	for i in (_event["tiers"] as Array).size():
		var step: Dictionary = _event["tiers"][i]
		steps.add_child(_step(i, step, from))
		from = int(step["target"])
	note = TalUi.centered("", "Leise", TalTheme.SCHRIFT_TEXT)
	note.text = tr("Erreichte Stufen werden am Ende des Ereignisses von selbst gutgeschrieben.")
	if not _carried.is_empty():
		note.text = tr("Vom letzten Ereignis gutgeschrieben: %s") % _reward_text(_carried)
		note.add_theme_color_override("font_color", TalTheme.GRUEN)
	_column.add_child(note)


func _description() -> Control:
	var sheet := TalUi.panel("Pergament")
	var texts := TalUi.vbox(6)
	sheet.add_child(texts)
	var width := COLUMN_WIDTH * 3 + COLUMN_GAP * 2 - 40
	texts.add_child(TalUi.paragraph(tr(String(_event["story"])), width, "TinteLeise", TalTheme.SCHRIFT_TEXT))
	var rule := TalUi.paragraph(tr(String(_event["rule_text"])), width, "Tinte", TalTheme.SCHRIFT_KNOPF)
	rule.add_theme_font_override("font", TalTheme.font(0.9))
	texts.add_child(rule)
	texts.add_child(TalUi.paragraph(tr("Die Regel gilt in jedem Kampf, solange das Ereignis läuft."), width, "TinteLeise", TalTheme.SCHRIFT_KLEIN))
	return sheet


## Ziel und Restzeit über der dreiteiligen Leiste.
func _goal_line() -> Control:
	var plate := TalUi.panel("Plakette")
	var row := TalUi.hbox(14)
	plate.add_child(row)
	var waves: bool = _event["count"] == "waves"
	row.add_child(TalUi.icon("wave" if waves else "skull_mist", 40))
	var goal := tr("Abgewehrte Wellen: %s") if waves else tr("Vertriebene Nebelwesen: %s")
	row.add_child(TalUi.label(goal % TalFormat.number(int(_event["progress"])), "Zahl"))
	row.add_child(TalUi.stretch())
	remaining = TalUi.label(_remaining_text(int(_event["remaining"])), "Leise", TalTheme.SCHRIFT_TEXT)
	remaining.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(remaining)
	return plate


## Eine Stufe: ihr Stück der Zielleiste und darunter die Belohnung mit Knopf.
func _step(tier: int, step: Dictionary, from: int) -> Control:
	var target := int(step["target"])
	var done: bool = step["done"]
	var claimed: bool = step["claimed"]
	var column := TalUi.vbox(8)
	column.custom_minimum_size.x = COLUMN_WIDTH
	var line := TalUi.hbox(8)
	column.add_child(line)
	var bar := TalBar.new(24, 200)
	bar.value = clampf(float(int(_event["progress"]) - from) / maxi(target - from, 1), 0.0, 1.0)
	bar.set_colors(Color("7fc94a") if done else Color("e3a421"))
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(bar)
	line.add_child(TalUi.icon("star" if done else "star_empty", 40))

	var sheet := TalUi.panel("Pergament")
	column.add_child(sheet)
	_cards.append(sheet)
	var content := TalUi.vbox(8)
	sheet.add_child(content)
	content.add_child(TalUi.centered(tr("Stufe %d") % (tier + 1), "Tinte", TalTheme.SCHRIFT_KNOPF))
	var goal := tr("ab %s Wellen") if _event["count"] == "waves" else tr("ab %s Nebelwesen")
	content.add_child(TalUi.centered(goal % TalFormat.number(target), "TinteLeise", TalTheme.SCHRIFT_TEXT))
	var gains := GridContainer.new()
	gains.columns = 2
	gains.add_theme_constant_override("h_separation", 28)
	gains.add_theme_constant_override("v_separation", 4)
	gains.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	gains.custom_minimum_size.y = 72
	content.add_child(gains)
	var reward: Dictionary = step["reward"]
	for entry: Array in TalQuestScreen.REWARD_ICONS:
		var amount := int(reward.get(entry[0], 0))
		if amount <= 0:
			continue
		var part := TalUi.amount(entry[1], TalFormat.number(amount), "Tinte", 30)
		(part.get_child(1) as Label).add_theme_font_size_override("font_size", TalTheme.SCHRIFT_TEXT)
		if entry[0] == "xp":
			part.tooltip_text = tr("Erfahrung")
		gains.add_child(part)
	var button := TalUi.button(tr("Abholen"), "", "GruenKnopf", Vector2(0, TalTheme.ZIEL))
	button.disabled = not done or claimed
	if claimed:
		button.text = tr("Erledigt")
		button.icon = TalUi.icon_texture("check")
		button.add_theme_constant_override("icon_max_width", 30)
	elif not done:
		button.text = tr("Noch %s") % TalFormat.number(target - int(_event["progress"]))
	button.pressed.connect(func() -> void: claim(tier))
	claim_buttons[tier] = button
	content.add_child(button)
	return column


func _remaining_text(seconds: int) -> String:
	return tr("Noch %s") % TalFormat.remaining(seconds)


func _reward_text(reward: Dictionary) -> String:
	var parts: PackedStringArray = []
	for entry: Array in [["gold", "%s Gold"], ["essence", "%s Essenz"], ["crystals", "%s Kristalle"], ["xp", "%s Erfahrung"]]:
		if int(reward.get(entry[0], 0)) > 0:
			parts.append(tr(entry[1]) % TalFormat.number(int(reward[entry[0]])))
	return ", ".join(parts)
