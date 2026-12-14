class_name TalSettingsScreen
extends TalScreen
## Lautstärke, ruhige Bewegung, Auto-Wellen, Vollbild. Jede Änderung gilt sofort.

var sliders: Dictionary = {}
var toggles: Dictionary = {}
## Grafikstufe -> Knopf.
var quality_buttons: Dictionary = {}

const QUALITY_TITLES: Dictionary = {"auto": "Auto", "niedrig": "Niedrig", "mittel": "Mittel", "hoch": "Hoch"}


func _init() -> void:
	super("Einstellungen", "gear", 0.86)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(center)
	var sheet := TalUi.panel()
	center.add_child(sheet)
	var columns := TalUi.hbox(36)
	sheet.add_child(columns)
	var sound := TalUi.vbox(12)
	sound.custom_minimum_size.x = 680
	columns.add_child(sound)
	for entry: Array in [["gesamt", "Gesamt"], ["musik", "Musik"], ["effekte", "Effekte"]]:
		sound.add_child(_slider_row(entry[0], entry[1]))
	sound.add_child(_quality_row())
	var game := TalUi.vbox(12)
	game.custom_minimum_size.x = 480
	columns.add_child(game)
	game.add_child(_toggle("ruhig", "Ruhige Bewegung", "Dämpft Wackeln, Blitzen und Schweben."))
	game.add_child(_toggle("auto_wellen", "Wellen von selbst starten", "Die nächste Welle beginnt nach kurzer Pause."))
	if not OS.has_feature("mobile"):
		game.add_child(_toggle("vollbild", "Vollbild", ""))


func _ready() -> void:
	super()
	TalUi.focus(sliders["gesamt"])


func set_quality(id: String) -> void:
	TalSettings.set_value("qualitaet", id)
	for key: String in quality_buttons:
		(quality_buttons[key] as Button).theme_type_variation = "GoldKnopf" if key == id else ""


func _quality_row() -> Control:
	var column := TalUi.vbox(6)
	column.add_child(TalUi.label("Grafik (gilt ab dem nächsten Kampf)", "Zahl", TalTheme.SCHRIFT_TEXT))
	var row := TalUi.hbox(8)
	column.add_child(row)
	for id: String in GameSettings.QUALITIES:
		var button := TalUi.button(String(QUALITY_TITLES[id]), "", "", Vector2(0, TalTheme.ZIEL))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(func() -> void: set_quality(id))
		quality_buttons[id] = button
		row.add_child(button)
	var current := String(TalSettings.get_value("qualitaet"))
	(quality_buttons.get(current, quality_buttons["auto"]) as Button).theme_type_variation = "GoldKnopf"
	return column


func _slider_row(key: String, caption: String) -> Control:
	var row := TalUi.hbox(16)
	row.custom_minimum_size.y = TalTheme.ZIEL
	row.add_child(TalUi.icon("sound", 40))
	var label := TalUi.label(caption, "Zahl")
	label.custom_minimum_size.x = 170
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(TalSettings.get_value(key))
	slider.custom_minimum_size = Vector2(360, 72)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	row.add_child(slider)
	var value := TalUi.label("%d %%" % roundi(slider.value * 100.0), "Leise", TalTheme.SCHRIFT_TEXT)
	value.custom_minimum_size.x = 80
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)
	slider.value_changed.connect(func(v: float) -> void:
		value.text = "%d %%" % roundi(v * 100.0)
		TalSettings.set_value(key, v)
		TalSettings.apply_audio())
	sliders[key] = slider
	return row


func _toggle(key: String, caption: String, hint: String) -> CheckButton:
	var box := CheckButton.new()
	box.text = caption
	box.tooltip_text = hint
	box.button_pressed = bool(TalSettings.get_value(key))
	box.custom_minimum_size.y = 72
	box.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	box.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	box.toggled.connect(func(on: bool) -> void:
		TalSettings.set_value(key, on)
		if key == "vollbild":
			TalSettings.apply_window())
	toggles[key] = box
	return box
