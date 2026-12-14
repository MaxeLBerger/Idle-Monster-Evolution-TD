class_name TalSlotPanel
extends PanelContainer
## Ein gesetztes Monster: Werte, Stärken, Zurückrufen.

signal upgrade_pressed
signal sell_pressed
signal close_pressed

var upgrade_button: Button
var sell_button: Button

var _portrait: TalPortrait
var _name: Label
var _level: Label
var _pips: HBoxContainer
var _damage: Label
var _range: Label
var _special: HBoxContainer
var _shown: String = ""


func _init() -> void:
	custom_minimum_size.x = 330
	var column := TalUi.vbox(6)
	add_child(column)
	var head := TalUi.hbox(8)
	column.add_child(head)
	var texts := TalUi.vbox(0)
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(texts)
	_name = TalUi.label("", "Titel", TalTheme.SCHRIFT_KNOPF)
	texts.add_child(_name)
	var rank := TalUi.hbox(10)
	texts.add_child(rank)
	_level = TalUi.label("", "Leise", TalTheme.SCHRIFT_KLEIN)
	rank.add_child(_level)
	_pips = TalUi.hbox(2)
	_pips.tooltip_text = "Stärke"
	rank.add_child(_pips)
	var close := TalUi.icon_button("cross", "Schließen (Esc)")
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(func() -> void: close_pressed.emit())
	head.add_child(close)

	var well := TalUi.panel("Mulde")
	column.add_child(well)
	_portrait = TalPortrait.new(Vector2(270, 88), true)
	well.add_child(_portrait)

	var stats := TalUi.hbox(18)
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(stats)
	var damage := TalUi.amount("sword", "0", "Zahl", 30)
	damage.tooltip_text = "Schaden je Angriff"
	_damage = damage.get_child(1)
	stats.add_child(damage)
	var reach := TalUi.amount("range", "0", "Zahl", 30)
	reach.tooltip_text = "Reichweite"
	_range = reach.get_child(1)
	stats.add_child(reach)
	_special = TalUi.hbox(6)
	_special.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(_special)

	upgrade_button = TalUi.button("Stärken", "arrow_up", "GruenKnopf", Vector2(290, TalTheme.ZIEL))
	upgrade_button.focus_mode = Control.FOCUS_NONE
	upgrade_button.tooltip_text = "Taste U"
	upgrade_button.pressed.connect(func() -> void: upgrade_pressed.emit())
	column.add_child(upgrade_button)
	sell_button = TalUi.button("Zurückrufen", "back", "", Vector2(290, TalTheme.ZIEL))
	sell_button.focus_mode = Control.FOCUS_NONE
	sell_button.tooltip_text = "Taste R"
	sell_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_TEXT)
	sell_button.pressed.connect(func() -> void: sell_pressed.emit())
	column.add_child(sell_button)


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
	_level.text = "Level %d" % m.level
	TalUi.clear(_pips)
	for i in BattleSim.MAX_BOOST:
		_pips.add_child(TalUi.icon("star" if i < m.boost else "star_empty", 24))
	var boost := 1.0 + BattleSim.BOOST_DAMAGE * (m.boost - 1)
	_damage.text = TalFormat.decimal(float(m.stats["damage"]) * boost * sim.damage_bonus)
	_range.text = "%s m" % TalFormat.decimal(float(m.stats["range"]))
	var cost := sim.upgrade_cost(slot)
	if cost <= 0:
		upgrade_button.text = "Voll gestärkt"
		upgrade_button.disabled = true
	else:
		upgrade_button.text = "Stärken · %d Tau" % cost
		upgrade_button.disabled = sim.tau < cost or sim.lost
	sell_button.text = "Zurückrufen · +%d Tau" % int(m.spent * BattleSim.SELL_SHARE)
