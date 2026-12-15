class_name TalPauseScreen
extends TalScreen
## Pause im Kampf: weiter, Einstellungen oder mit dem Ertrag heimkehren.

signal leave_pressed
signal settings_pressed
signal quit_pressed

var resume_button: Button
var leave_button: Button
var quit_button: Button


func _init(sim: BattleSim) -> void:
	super("Pause", "pause", 0.66)
	# Die Kopfzeile läge über der Kampfanzeige; der Titel steht auf der Tafel.
	header.visible = false
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(center)
	var sheet := TalUi.panel()
	center.add_child(sheet)
	var column := TalUi.vbox(14)
	column.custom_minimum_size.x = 460
	sheet.add_child(column)
	column.add_child(TalUi.centered("Pause", "Titel", TalTheme.SCHRIFT_TITEL))

	resume_button = TalUi.button("Weiterkämpfen", "play", "GoldKnopf", Vector2(460, 92))
	resume_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_GROSS)
	resume_button.pressed.connect(close)
	column.add_child(resume_button)
	var settings := TalUi.button("Einstellungen", "gear", "", Vector2(460, TalTheme.ZIEL))
	settings.pressed.connect(func() -> void: settings_pressed.emit())
	column.add_child(settings)

	var haul := TalUi.panel("Mulde")
	column.add_child(haul)
	var list := TalUi.vbox(6)
	haul.add_child(list)
	list.add_child(TalUi.centered("Das nimmst du mit:", "Leise", TalTheme.SCHRIFT_KLEIN))
	var row := TalUi.hbox(24)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	list.add_child(row)
	row.add_child(TalUi.amount("wave", "%d" % sim.waves_cleared))
	var gold := sim.gold_earned
	var essence := sim.waves_cleared
	if TalSession.profile != null:
		gold = Research.battle_gold(TalSession.profile, gold)
		essence = Research.battle_essence(TalSession.profile, essence)
	row.add_child(TalUi.amount("gold", TalFormat.number(gold)))
	row.add_child(TalUi.amount("essence", TalFormat.number(essence)))

	leave_button = TalUi.button("Heimkehren", "home", "", Vector2(460, TalTheme.ZIEL))
	leave_button.pressed.connect(func() -> void: leave_pressed.emit())
	column.add_child(leave_button)
	if not OS.has_feature("mobile"):
		quit_button = TalUi.button("Spiel beenden", "cross", "", Vector2(460, TalTheme.ZIEL))
		quit_button.add_theme_constant_override("icon_max_width", 28)
		quit_button.pressed.connect(func() -> void: quit_pressed.emit())
		column.add_child(quit_button)


func _ready() -> void:
	super()
	TalUi.focus(resume_button)
