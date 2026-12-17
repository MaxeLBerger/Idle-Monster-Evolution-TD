class_name TalEvolution
extends Control
## Die gefeierte Verwandlung: Sammeln, Aufleuchten, neue Gestalt. Antippen beschleunigt.

signal finished

var id: String
var from_stage: int
var to_stage: int
var level: int
var revealed: bool = false
var next_button: Button

var _portrait: TalPortrait
var _burst: TalBurst
var _flash: ColorRect
var _headline: Label
var _subline: HBoxContainer
var _facts: VBoxContainer
var _hint: Label
var _tween: Tween
var _spin: float = 0.0


func _init(p_id: String, p_from: int, p_to: int, p_level: int) -> void:
	id = p_id
	from_stage = p_from
	to_stage = p_to
	level = p_level
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var shade := TalUi.dimmer(1.0)
	shade.color = Color(0.085, 0.05, 0.15)
	add_child(shade)
	_burst = TalBurst.new()
	_burst.color = TalInfo.monster_color(id).lightened(0.25)
	_burst.gather = true
	_burst.ring = true
	_burst.radius = 470.0
	_burst.center = Vector2(0.5, 0.51)
	add_child(_burst)

	var safe := TalSafeArea.new()
	add_child(safe)
	var column := TalUi.vbox(6)
	safe.add_child(column)
	_headline = TalUi.centered(tr("%s regt sich …") % tr(MonsterCatalog.stage_name(id, from_stage)), "Titel", TalTheme.SCHRIFT_TITEL)
	column.add_child(_headline)
	_subline = TalUi.stars(from_stage, MonsterCatalog.MAX_STAGE, 46)
	column.add_child(_subline)

	var middle := TalUi.hbox(20)
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(middle)
	var balance := TalUi.space(330)
	middle.add_child(balance)
	_portrait = TalPortrait.new(Vector2(620, 534), true)
	_portrait.reference_height = 2.0
	_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_portrait.show_monster(id, from_stage)
	middle.add_child(_portrait)

	_facts = TalUi.vbox(10)
	_facts.alignment = BoxContainer.ALIGNMENT_CENTER
	_facts.custom_minimum_size.x = 330
	middle.add_child(_facts)

	_hint = TalUi.centered("Ziehen bewegt in 3D  ·  Antippen freut", "Leise", TalTheme.SCHRIFT_KLEIN)
	_hint.modulate.a = 0.0
	column.add_child(_hint)

	next_button = TalUi.button("Wunderbar!", "check", "GoldKnopf", Vector2(340, 96))
	next_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_GROSS)
	next_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	next_button.modulate.a = 0.0
	next_button.disabled = true
	next_button.pressed.connect(close)
	column.add_child(next_button)

	_flash = ColorRect.new()
	_flash.color = Color(1, 0.97, 0.88, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(_flash)
	add_child(_flash)


func _ready() -> void:
	TalUi.appear(self)
	_burst.strength = 0.0
	_tween = create_tween()
	_tween.tween_property(_burst, "strength", 1.0, 1.9).set_ease(Tween.EASE_IN)
	_tween.parallel().tween_property(self, "_spin", 16.0, 1.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if not TalSettings.calm():
		_tween.parallel().tween_property(_flash, "color:a", 1.0, 0.45).set_delay(1.45)
	_tween.tween_callback(reveal)


func _process(delta: float) -> void:
	if revealed or _portrait.figure == null or TalSettings.calm():
		return
	_portrait.figure.rotation.y += _spin * delta
	var pulse := 1.0 + sin(_spin * 2.6) * 0.012 * _spin
	_portrait.figure.scale = Vector3.ONE * pulse


## Zeigt die neue Gestalt mit Namen, Sternen und Werten.
func reveal() -> void:
	if revealed:
		return
	revealed = true
	if _tween != null:
		_tween.kill()
	_spin = 0.0
	_portrait.show_monster(id, to_stage)
	_portrait.interactive = true
	_portrait.tooltip_text = "Ziehen bewegt in 3D, Antippen freut."
	_portrait.celebrate()
	_hint.modulate.a = 1.0
	_burst.gather = false
	_burst.strength = 0.9
	_headline.text = tr("%s ist jetzt %s!") % [tr(MonsterCatalog.stage_name(id, from_stage)), tr(MonsterCatalog.stage_name(id, to_stage))]
	for i in _subline.get_child_count():
		(_subline.get_child(i) as TextureRect).texture = TalUi.icon_texture("star" if i < to_stage else "star_empty")
	_fill_facts()
	next_button.disabled = false
	next_button.modulate.a = 1.0
	if is_inside_tree():
		var tween := create_tween()
		tween.tween_property(_flash, "color:a", 0.0, 0.5)
		TalUi.pop(_headline, 0.2)
		TalUi.pop(_portrait, 0.18)
		TalUi.appear(_hint, 0.2)
		var delay := 0.25
		for row in _facts.get_children():
			TalUi.appear(row, delay)
			delay += 0.16
		TalUi.appear(next_button, delay)
		TalUi.focus(next_button)


func close() -> void:
	if is_queued_for_deletion():
		return
	finished.emit()
	if get_parent() != null:
		get_parent().remove_child(self)
	queue_free()


func _fill_facts() -> void:
	var now := TalInfo.view_stats(id, from_stage, level)
	var next := TalInfo.view_stats(id, to_stage, level)
	for entry: Array in [["sword", "Schaden", "damage"], ["range", "Reichweite", "range"], ["speed", "Tempo", "rate"]]:
		if absf(float(next[entry[2]]) - float(now[entry[2]])) < 0.05:
			continue
		_facts.add_child(_fact(entry[0], entry[1], "%s → %s" % [TalFormat.decimal(now[entry[2]]), TalFormat.decimal(next[entry[2]])]))
	var special := TalInfo.special(id, to_stage)
	if not special.is_empty():
		_facts.add_child(_fact(special["icon"], special["name"], special["text"]))


func _fact(symbol: String, caption: String, value: String) -> PanelContainer:
	var plate := TalUi.panel("Plakette")
	var row := TalUi.hbox(10)
	plate.add_child(row)
	row.add_child(TalUi.icon(symbol, 46))
	var texts := TalUi.vbox(0)
	row.add_child(texts)
	texts.add_child(TalUi.label(caption, "Leise", TalTheme.SCHRIFT_KLEIN))
	var line := TalUi.paragraph(value, 230, "Zahl", TalTheme.SCHRIFT_KNOPF if tr(value).length() < 20 else TalTheme.SCHRIFT_KLEIN)
	texts.add_child(line)
	return plate


func _gui_input(event: InputEvent) -> void:
	if not revealed:
		if event is InputEventMouseButton and event.pressed:
			accept_event()
			reveal()
		return
	if _portrait.forward_input(event):
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if revealed:
			close()
		else:
			reveal()
