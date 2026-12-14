class_name TalGuide
extends Control
## Führung: eine Sprechblase und ein pulsierender Rahmen um das gemeinte Bedienelement.
## Nur die Blase fängt Eingaben ab, alles darunter bleibt bedienbar.

signal confirmed
signal skipped

const TEXT_WIDTH := 430.0

var bubble: PanelContainer
var next_button: Button
var skip_button: Button
var step_id: String = ""
var target: Control
## Darf von der Blase nicht verdeckt werden, etwa das offene Platzfenster.
var avoid: Control

var _label: Label
var _ring: Control
var _ring_style: StyleBoxFlat
var _time: float = 0.0


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	_ring_style = StyleBoxFlat.new()
	_ring_style.draw_center = false
	# Weiß mit dunklem Saum: hebt sich auch von goldenen Knöpfen ab.
	_ring_style.border_color = Color("fffdf0")
	_ring_style.set_border_width_all(6)
	_ring_style.set_corner_radius_all(26)
	_ring_style.shadow_color = Color(0.1, 0.05, 0.02, 0.6)
	_ring_style.shadow_size = 14
	_ring = Control.new()
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(_ring)
	_ring.draw.connect(_draw_ring)
	add_child(_ring)

	bubble = TalUi.panel("Pergament")
	add_child(bubble)
	var column := TalUi.vbox(8)
	bubble.add_child(column)
	_label = TalUi.paragraph("", TEXT_WIDTH, "Tinte", TalTheme.SCHRIFT_TEXT)
	column.add_child(_label)
	var buttons := TalUi.hbox(10)
	buttons.alignment = BoxContainer.ALIGNMENT_END
	column.add_child(buttons)
	skip_button = TalUi.button("Führung beenden", "", "PergamentKnopf", Vector2(0, TalTheme.ZIEL))
	skip_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KLEIN)
	skip_button.pressed.connect(func() -> void: skipped.emit())
	buttons.add_child(skip_button)
	next_button = TalUi.button("Weiter", "check", "GoldKnopf", Vector2(180, TalTheme.ZIEL))
	next_button.add_theme_constant_override("icon_max_width", 34)
	next_button.pressed.connect(func() -> void: confirmed.emit())
	buttons.add_child(next_button)


## step ist ein Eintrag aus TutorialGuide, {} blendet aus. Ohne p_target steht die Blase mittig.
func show_step(step: Dictionary, p_target: Control = null) -> void:
	if step.is_empty():
		step_id = ""
		target = null
		visible = false
		return
	target = p_target
	var id := String(step["id"])
	if id != step_id:
		step_id = id
		_label.text = String(step["text"])
		next_button.visible = step["event"] == "weiter"
		bubble.reset_size()
		TalUi.appear(bubble)
	visible = true
	_place()


static func bubble_position(area: Vector2, size_of: Vector2, aim: Rect2, block: Rect2 = Rect2()) -> Vector2:
	if not aim.has_area():
		return Vector2((area.x - size_of.x) * 0.5, area.y * 0.34)
	var out := Vector2(aim.get_center().x - size_of.x * 0.5, 0)
	var above := aim.position.y - size_of.y - 24.0
	out.y = above if aim.get_center().y > area.y * 0.5 else aim.end.y + 24.0
	var limit := (area - size_of - Vector2(18, 18)).max(Vector2(18, 18))
	out = out.clamp(Vector2(18, 18), limit)
	if block.has_area() and Rect2(out, size_of).intersects(block):
		# Seitlich neben das Ziel, weg vom Hindernis.
		var left := aim.position.x - size_of.x - 24.0
		out = Vector2(left if left >= 18.0 else aim.end.x + 24.0, aim.end.y - size_of.y).clamp(Vector2(18, 18), limit)
	return out


func _aim() -> Rect2:
	return _local_rect(target)


func _local_rect(c: Control) -> Rect2:
	if c == null or not is_instance_valid(c) or not c.is_visible_in_tree():
		return Rect2()
	var rect := c.get_global_rect()
	rect.position -= global_position
	return rect


func _place() -> void:
	var area := size if size.x > 0.0 else Vector2(1600, 900)
	bubble.position = bubble_position(area, bubble.size, _aim(), _local_rect(avoid))


func _process(delta: float) -> void:
	if not visible:
		return
	if not TalSettings.calm():
		_time += delta
	_place()
	_ring.queue_redraw()


func _draw_ring() -> void:
	var aim := _aim()
	if not aim.has_area():
		return
	var grow := 7.0 + sin(_time * 4.0) * 3.0
	_ring.draw_style_box(_ring_style, aim.grow(grow))
