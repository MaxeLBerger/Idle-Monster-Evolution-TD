class_name TalSettingsScreen
extends TalScreen
## Lautstärke, ruhige Bewegung, Auto-Wellen, Vollbild. Jede Änderung gilt sofort.

var sliders: Dictionary = {}
var toggles: Dictionary = {}


func _init() -> void:
	super("Einstellungen", "gear", 0.86)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(center)
	var sheet := TalUi.panel()
	center.add_child(sheet)
	var column := TalUi.vbox(12)
	column.custom_minimum_size.x = 720
	sheet.add_child(column)
	for entry: Array in [["gesamt", "Gesamt"], ["musik", "Musik"], ["effekte", "Effekte"]]:
		column.add_child(_slider_row(entry[0], entry[1]))
	column.add_child(_toggle("ruhig", "Ruhige Bewegung", "Dämpft Wackeln, Blitzen und Schweben."))
	column.add_child(_toggle("auto_wellen", "Wellen von selbst starten", "Die nächste Welle beginnt nach kurzer Pause."))
	if not OS.has_feature("mobile"):
		column.add_child(_toggle("vollbild", "Vollbild", ""))


func _ready() -> void:
	super()
	TalUi.focus(sliders["gesamt"])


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
