class_name TalMapScreen
extends TalScreen
## Kartenwahl für den nächsten Kampf; gesperrte Karten nennen ihren Grund.

signal chosen(id: String)

var profile: Profile
var selected: String
## Karten-ID -> Knopf.
var choose_buttons: Dictionary = {}


func _init(p_profile: Profile, p_selected: String) -> void:
	super("Karten", "map")
	profile = p_profile
	selected = p_selected
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(center)
	var row := TalUi.hbox(20)
	center.add_child(row)
	for id: String in MapData.ids():
		row.add_child(_card(id))


func _ready() -> void:
	super()
	TalUi.focus(choose_buttons.get(selected))


## Wählt die Karte und schließt das Fenster. false, wenn sie noch gesperrt ist.
func choose(id: String) -> bool:
	if not MapData.is_unlocked(id, profile.best_wave):
		return false
	selected = id
	chosen.emit(id)
	close()
	return true


func _card(id: String) -> Control:
	var def: Dictionary = MapData.MAPS[id]
	var open := MapData.is_unlocked(id, profile.best_wave)
	var sheet := TalUi.panel("Pergament")
	sheet.custom_minimum_size = Vector2(440, 560)
	var column := TalUi.vbox(12)
	sheet.add_child(column)
	var heading := TalUi.centered(def["name"], "Tinte", TalTheme.SCHRIFT_GROSS)
	heading.add_theme_font_override("font", TalTheme.font(0.9))
	column.add_child(heading)
	var preview := TalMapPreview.new(id, not open)
	preview.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(preview)
	if not open:
		var lock := TalUi.icon("lock", 72)
		lock.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		lock.offset_left = -36
		lock.offset_top = -36
		lock.offset_right = 36
		lock.offset_bottom = 36
		preview.add_child(lock)
	var text := TalUi.paragraph(def["desc"], 390, "Tinte", TalTheme.SCHRIFT_TEXT)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(text)
	column.add_child(TalUi.stretch())
	if not open:
		var reason := TalUi.paragraph(tr("Erreiche Welle %d. Deine beste: %d.") % [int(def["unlock_wave"]), profile.best_wave], 390, "TinteLeise", TalTheme.SCHRIFT_TEXT)
		reason.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(reason)
	var current := id == selected
	var button := TalUi.button("Gewählt" if current else "Wählen", "check" if current else "map", "GoldKnopf" if current else "", Vector2(360, TalTheme.ZIEL))
	button.add_theme_constant_override("icon_max_width", 40)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if not open:
		button.text = tr("Ab Welle %d") % int(def["unlock_wave"])
		button.icon = TalUi.icon_texture("lock")
		button.disabled = true
	button.pressed.connect(func() -> void: choose(id))
	choose_buttons[id] = button
	column.add_child(button)
	return sheet
