class_name TalSlotPanel
extends PanelContainer
## Ein gesetztes Monster: Werte, Fähigkeit, Zielwahl, Stärken, Zurückrufen.

signal upgrade_pressed
signal sell_pressed
signal close_pressed
signal ability_pressed
signal autocast_pressed(on: bool)
signal priority_pressed

const WIDTH := 420.0

var upgrade_button: Button
var sell_button: Button
var ability_button: Button
var autocast_button: Button
var priority_button: Button

var _portrait: TalPortrait
var _name: Label
var _level: Label
var _pips: HBoxContainer
var _damage: Label
var _range: Label
var _special: HBoxContainer
var _ability_row: HBoxContainer
var _ability_note: PanelContainer
var _charge: TalBar
var _shown: String = ""
var _autocast: bool = true


func _init() -> void:
	custom_minimum_size.x = WIDTH
	var column := TalUi.vbox(5)
	add_child(column)
	_build_head(column)

	var stats := TalUi.hbox(16)
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(stats)
	var damage := TalUi.amount("sword", "0", "Zahl", 30)
	_damage = damage.get_child(1)
	stats.add_child(damage)
	var reach := TalUi.amount("range", "0", "Zahl", 30)
	_range = reach.get_child(1)
	stats.add_child(reach)
	_special = TalUi.hbox(6)
	stats.add_child(_special)

	_ability_row = TalUi.hbox(8)
	column.add_child(_ability_row)
	ability_button = _button("Fähigkeit", "aura", "GoldKnopf", "Taste Q", func() -> void: ability_pressed.emit())
	ability_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ability_row.add_child(ability_button)
	_charge = TalBar.new(12, 100)
	_charge.set_colors(Color("b99bff"))
	_charge.anchor_right = 1.0
	_charge.anchor_top = 1.0
	_charge.anchor_bottom = 1.0
	_charge.offset_left = 20
	_charge.offset_right = -20
	_charge.offset_top = -24
	_charge.offset_bottom = -12
	ability_button.add_child(_charge)
	autocast_button = _button("Auto\nan", "", "GruenKnopf", "Selbstauslöser (Taste E)", func() -> void: autocast_pressed.emit(not _autocast))
	autocast_button.custom_minimum_size.x = 104
	autocast_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KLEIN)
	_ability_row.add_child(autocast_button)

	_ability_note = TalUi.panel("Mulde")
	_ability_note.custom_minimum_size.y = TalTheme.ZIEL
	var note := TalUi.hbox(8)
	note.alignment = BoxContainer.ALIGNMENT_CENTER
	note.add_child(TalUi.icon("lock", 30))
	note.add_child(TalUi.label("Fähigkeit ab der Verwandlung", "Leise", TalTheme.SCHRIFT_KLEIN))
	_ability_note.add_child(note)
	column.add_child(_ability_note)

	upgrade_button = _button("Stärken", "arrow_up", "GruenKnopf", "Taste U", func() -> void: upgrade_pressed.emit())
	column.add_child(upgrade_button)

	var bottom := TalUi.hbox(8)
	column.add_child(bottom)
	priority_button = _button("Ziel", "range", "", "Wen zuerst angreifen (Taste T)", func() -> void: priority_pressed.emit())
	sell_button = _button("Zurückrufen", "", "", "Zurückrufen (Taste R)", func() -> void: sell_pressed.emit())
	for button: Button in [priority_button, sell_button]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.x = (WIDTH - 44.0) * 0.5
		button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KLEIN)
		button.clip_text = true
		bottom.add_child(button)


func show_monster(sim: BattleSim, slot: int) -> void:
	var m: MonsterUnit = sim.monsters.get(slot)
	if m == null:
		return
	var key := "%s:%d" % [m.id, m.stage]
	if key != _shown:
		_shown = key
		_portrait.show_monster(m.id, m.stage)
		TalUi.clear(_special)
		var special := TalInfo.special(m.id, m.stage)
		if not special.is_empty():
			_special.add_child(TalUi.icon(special["icon"], 28))
			_special.add_child(TalUi.label(special["name"], "Leise", TalTheme.SCHRIFT_KLEIN))
	_name.text = MonsterCatalog.stage_name(m.id, m.stage)
	_level.text = tr("Level %d") % m.level
	TalUi.clear(_pips)
	for i in BattleSim.MAX_BOOST:
		_pips.add_child(TalUi.icon("star" if i < m.boost else "star_empty", 22))
	_damage.text = TalFormat.decimal(sim.attack_damage(m))
	_range.text = "%s m" % TalFormat.decimal(float(m.stats["range"]))
	var cost := sim.upgrade_cost(slot)
	if cost <= 0:
		upgrade_button.text = "Voll gestärkt"
		upgrade_button.disabled = true
	else:
		upgrade_button.text = tr("Stärken · %d Tau") % cost
		upgrade_button.disabled = sim.tau < cost or sim.lost
	priority_button.text = tr("Ziel:\n%s") % tr(MonsterUnit.PRIORITY_NAMES[m.priority])
	sell_button.text = tr("Zurückrufen\n+%d Tau") % int(m.spent * BattleSim.SELL_SHARE)
	_ability_row.visible = not m.ability.is_empty()
	_ability_note.visible = m.ability.is_empty()
	_autocast = m.autocast
	autocast_button.text = "Auto\nan" if m.autocast else "Auto\naus"
	autocast_button.theme_type_variation = "GruenKnopf" if m.autocast else ""
	tick(sim, slot)


## Sprachwechsel: Sonderfähigkeit beim nächsten Zeigen neu setzen. Die Anzeige
## ruft das selbst vor ihrem Neuzeichnen, weil sie vor diesem Feld benachrichtigt wird.
func retranslate() -> void:
	_shown = ""


## Ladestand der Fähigkeit; die Anzeige ruft das in jedem Bild.
func tick(sim: BattleSim, slot: int) -> void:
	var m: MonsterUnit = sim.monsters.get(slot)
	if m == null or m.ability.is_empty():
		return
	var ability: Dictionary = AbilityCatalog.ALL[m.ability]
	var title := tr(String(ability["name"]))
	var text := title
	if m.daze_left > 0.0:
		text = tr("Benommen")
	elif m.ability_left > 0.0:
		text = "%s · %d s" % [title, ceili(m.ability_left)]
	if ability_button.text != text:
		ability_button.text = text
	ability_button.disabled = not sim.can_cast(slot)
	ability_button.tooltip_text = tr("%s (Taste Q)") % tr(ability["desc"])
	_charge.value = m.ability_charge()


func _build_head(column: VBoxContainer) -> void:
	var head := TalUi.hbox(10)
	column.add_child(head)
	var well := TalUi.panel("Mulde")
	head.add_child(well)
	_portrait = TalPortrait.new(Vector2(76, 66), true)
	well.add_child(_portrait)
	var texts := TalUi.vbox(0)
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(texts)
	_name = TalUi.label("", "Titel", TalTheme.SCHRIFT_KNOPF)
	texts.add_child(_name)
	var rank := TalUi.hbox(8)
	texts.add_child(rank)
	_level = TalUi.label("", "Leise", TalTheme.SCHRIFT_KLEIN)
	rank.add_child(_level)
	_pips = TalUi.hbox(1)
	rank.add_child(_pips)
	var close := TalUi.icon_button("cross", "Schließen (Esc)")
	close.focus_mode = Control.FOCUS_NONE
	close.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func() -> void: close_pressed.emit())
	head.add_child(close)


func _button(text: String, symbol: String, variation: String, tooltip: String, action: Callable) -> Button:
	var b := TalUi.button(text, symbol, variation, Vector2(0, TalTheme.ZIEL))
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = tooltip
	b.add_theme_constant_override("icon_max_width", 34)
	b.pressed.connect(action)
	return b
