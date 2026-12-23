class_name TalGuide
extends Control
## Führung: eine Sprechblase und ein pulsierender Rahmen um das gemeinte Bedienelement.
## Auf Kampffeld und Lager liegt die Blase flach im freien Streifen oben und verdeckt nichts;
## nur in Fenstern rückt sie neben das Ziel. Nur die Blase fängt Eingaben ab.

signal confirmed
signal skipped

const TEXT_WIDTH := 430.0
const STRIP_MIN_TEXT := 240.0
## Ränder der Blase und Abstand zwischen Text und Knöpfen.
const STRIP_CHROME := 60.0
const GAP := 14.0
const SKIP_TEXT := "Führung beenden"

var bubble: PanelContainer
var next_button: Button
var skip_button: Button
var step_id: String = ""
var target: Control
## Freier Streifen für die Blase, siehe strip(). Leer: die Blase rückt neben das Ziel.
var dock: Rect2 = Rect2()

var _content: BoxContainer
var _buttons: HBoxContainer

var _label: Label
var _ring: Control
var _ring_style: StyleBoxFlat
var _time: float = 0.0
var _short: bool = false
var _long_buttons: float = 0.0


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
	_content = BoxContainer.new()
	_content.vertical = true
	_content.add_theme_constant_override("separation", 10)
	bubble.add_child(_content)
	_label = TalUi.paragraph("", TEXT_WIDTH, "Tinte", TalTheme.SCHRIFT_TEXT)
	_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_content.add_child(_label)
	_buttons = TalUi.hbox(10)
	_buttons.alignment = BoxContainer.ALIGNMENT_END
	_content.add_child(_buttons)
	skip_button = TalUi.button(SKIP_TEXT, "", "PergamentKnopf", Vector2(0, TalTheme.ZIEL))
	skip_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KLEIN)
	skip_button.tooltip_text = SKIP_TEXT
	skip_button.add_theme_constant_override("icon_max_width", 34)
	skip_button.pressed.connect(func() -> void: skipped.emit())
	_buttons.add_child(skip_button)
	next_button = TalUi.button("Weiter", "check", "GoldKnopf", Vector2(180, TalTheme.ZIEL))
	next_button.add_theme_constant_override("icon_max_width", 34)
	next_button.pressed.connect(func() -> void: confirmed.emit())
	_buttons.add_child(next_button)


## step ist ein Eintrag aus TutorialGuide, {} blendet aus. Ohne p_target steht die Blase mittig,
## ohne with_bubble bleibt nur der Rahmen um das Ziel.
func show_step(step: Dictionary, p_target: Control = null, with_bubble: bool = true) -> void:
	if step.is_empty():
		step_id = ""
		target = null
		visible = false
		return
	target = p_target
	bubble.visible = with_bubble
	var id := String(step["id"])
	if id != step_id:
		step_id = id
		_label.text = String(step["text"])
		next_button.visible = step["event"] == "weiter"
		bubble.reset_size()
		TalUi.appear(bubble)
	visible = true
	_place()


## Der Streifen zwischen den Kanten left und right ab der Höhe top.
static func strip(area: Vector2, left: float, right: float, top: float) -> Rect2:
	return Rect2(left + GAP, top, maxf(right - left - 2.0 * GAP, 0.0), maxf(area.y - top, 0.0))


static func bubble_position(area: Vector2, size_of: Vector2, aim: Rect2, p_dock: Rect2 = Rect2()) -> Vector2:
	var low := Vector2(18, 18)
	var limit := (area - size_of - low).max(low)
	if p_dock.has_area():
		return Vector2(p_dock.get_center().x - size_of.x * 0.5, p_dock.position.y).clamp(low, limit)
	if not aim.has_area():
		return Vector2((area.x - size_of.x) * 0.5, low.y).clamp(low, limit)
	var out := Vector2(aim.get_center().x - size_of.x * 0.5, 0)
	var above := aim.position.y - size_of.y - 24.0
	out.y = above if aim.get_center().y > area.y * 0.5 else aim.end.y + 24.0
	return out.clamp(low, limit)


func _aim() -> Rect2:
	if target == null or not is_instance_valid(target) or not target.is_visible_in_tree():
		return Rect2()
	var rect := target.get_global_rect()
	rect.position -= global_position
	return rect


func _place() -> void:
	var area := size if size.x > 0.0 else Vector2(1600, 900)
	var docked := dock.has_area()
	_content.vertical = not docked
	var width := TEXT_WIDTH
	if not _short:
		_long_buttons = _buttons.get_combined_minimum_size().x
	# Zu eng für Text und Knopf nebeneinander: das Kreuz sagt dasselbe auf weniger Platz.
	_shorten_skip(docked and dock.size.x < STRIP_MIN_TEXT + _long_buttons + STRIP_CHROME)
	if docked:
		width = clampf(dock.size.x - _buttons.get_combined_minimum_size().x - STRIP_CHROME, STRIP_MIN_TEXT, TEXT_WIDTH)
	_label.custom_minimum_size.x = width
	bubble.reset_size()
	bubble.position = bubble_position(area, bubble.size, _aim(), dock)


func _shorten_skip(short: bool) -> void:
	if short == _short:
		return
	_short = short
	skip_button.text = "" if short else SKIP_TEXT
	skip_button.icon = TalUi.icon_texture("cross") if short else null
	skip_button.custom_minimum_size.x = TalTheme.ZIEL if short else 0.0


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
