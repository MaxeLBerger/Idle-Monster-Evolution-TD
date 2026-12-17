class_name TalTitle
extends Control
## Titelbild: Schriftzug über dem Tal, ein großer Knopf.

signal play_pressed
signal settings_pressed
signal quit_pressed

var play_button: Button
var quit_button: Button
var _logo: TextureRect
var _time: float = 0.0
var _leaving: bool = false


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_shade(true, 0.55, 0.5))
	add_child(_shade(false, 0.6, 0.4))
	var safe := TalSafeArea.new()
	add_child(safe)
	var area := Control.new()
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe.add_child(area)

	var head := TalUi.vbox(0)
	head.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	head.offset_top = 16
	head.offset_bottom = 440
	area.add_child(head)
	_logo = TextureRect.new()
	_logo.texture = load("res://assets/ui/logo.svg")
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_logo.custom_minimum_size = Vector2(760, 275)
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(_logo)
	head.add_child(TalUi.space(0, 12))
	var claim := TalUi.centered("Monster aufziehen. Das Tal schützen.", "Frei", TalTheme.SCHRIFT_GROSS)
	head.add_child(claim)

	var foot := TalUi.vbox(10)
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	foot.offset_top = -230
	foot.offset_bottom = -26
	area.add_child(foot)
	play_button = TalUi.button("Spielen", "play", "GoldKnopf", Vector2(360, 108))
	play_button.add_theme_font_size_override("font_size", 40)
	play_button.add_theme_constant_override("icon_max_width", 46)
	play_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play_button.pressed.connect(_leave)
	foot.add_child(play_button)
	if not OS.has_feature("mobile"):
		quit_button = TalUi.button("Beenden", "cross", "", Vector2(240, TalTheme.ZIEL))
		quit_button.add_theme_constant_override("icon_max_width", 28)
		quit_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		quit_button.pressed.connect(func() -> void: quit_pressed.emit())
		foot.add_child(quit_button)

	var gear := TalUi.icon_button("gear", "Einstellungen")
	gear.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	gear.offset_left = -TalTheme.ZIEL
	gear.offset_top = -TalTheme.ZIEL
	gear.pressed.connect(func() -> void: settings_pressed.emit())
	area.add_child(gear)


func _ready() -> void:
	TalUi.focus(play_button)
	TalUi.appear(self)


func _process(delta: float) -> void:
	if TalSettings.calm():
		return
	_time += delta
	_logo.pivot_offset = _logo.size * 0.5
	_logo.scale = Vector2.ONE * (1.0 + sin(_time * 1.4) * 0.012)
	_logo.rotation = sin(_time * 0.8) * 0.006


func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	play_pressed.emit()
	if not is_inside_tree():
		return
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.22)
	tween.tween_callback(queue_free)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Weicher Verlauf von oben oder unten, damit Schrift über der Landschaft trägt.
func _shade(top: bool, alpha: float, reach: float) -> TextureRect:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	gradient.colors = PackedColorArray([Color(0.1, 0.05, 0.1, alpha), Color(0.1, 0.05, 0.1, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0, 0.0 if top else 1.0)
	texture.fill_to = Vector2(0, 1.0 if top else 0.0)
	var rect := TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.anchor_right = 1.0
	rect.anchor_top = 0.0 if top else 1.0 - reach
	rect.anchor_bottom = reach if top else 1.0
	return rect
