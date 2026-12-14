class_name TalLager
extends Control
## Das Lager: Vorräte oben, das Team auf der Wiese, höchstens fünf Hauptwege unten.

signal way_chosen(way: String)
signal monster_chosen(id: String)
signal settings_pressed

## Reihenfolge der Knöpfe von links nach rechts.
const WAYS: Array[String] = ["monster", "beschwoeren", "kampf", "truhe", "forschung"]
const WAY_TITLES: Dictionary = {
	"monster": "Monster", "beschwoeren": "Beschwören", "kampf": "In den Kampf",
	"truhe": "Schatztruhe", "forschung": "Forschung",
}
const WAY_ICONS: Dictionary = {
	"monster": "paw", "beschwoeren": "summon", "kampf": "swords", "truhe": "chest", "forschung": "book",
}

var buttons: Dictionary = {}
var resources: TalResources
var backdrop: TalBackdrop
var _badges: Dictionary = {}
var _tags: Dictionary = {}
var _tag_layer: Control
var _record: Label
var _toast: PanelContainer
var _toast_label: Label
var _profile: Profile
var _tick: float = 0.0


func _init(p_backdrop: TalBackdrop = null) -> void:
	backdrop = p_backdrop
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_tag_layer = Control.new()
	_tag_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(_tag_layer)
	add_child(_tag_layer)

	var safe := TalSafeArea.new()
	add_child(safe)
	var column := TalUi.vbox(10)
	safe.add_child(column)

	var top := TalUi.hbox(12)
	column.add_child(top)
	var record_plate := TalUi.panel("Plakette")
	record_plate.tooltip_text = "Höchste geschaffte Welle"
	var record_row := TalUi.hbox(8)
	record_plate.add_child(record_row)
	record_row.add_child(TalUi.icon("wave", 38))
	_record = TalUi.label("", "Zahl")
	record_row.add_child(_record)
	top.add_child(record_plate)
	top.add_child(TalUi.stretch())
	resources = TalResources.new()
	top.add_child(resources)
	var gear := TalUi.icon_button("gear", "Einstellungen")
	gear.pressed.connect(func() -> void: settings_pressed.emit())
	top.add_child(gear)

	var toast_row := TalUi.hbox(0)
	toast_row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(toast_row)
	_toast = TalUi.panel("Pergament")
	_toast.visible = false
	_toast_label = TalUi.label("", "Tinte", TalTheme.SCHRIFT_KNOPF)
	_toast.add_child(_toast_label)
	toast_row.add_child(_toast)

	column.add_child(TalUi.stretch())

	var ways := TalUi.hbox(18)
	ways.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(ways)
	for way: String in WAYS:
		ways.add_child(_way_button(way))


func _way_button(way: String) -> Button:
	var main := way == "kampf"
	var b := TalUi.button(String(WAY_TITLES[way]), String(WAY_ICONS[way]), "GoldKnopf" if main else "", Vector2(320 if main else 226, 176 if main else 148))
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.expand_icon = false
	b.add_theme_constant_override("icon_max_width", 92 if main else 68)
	b.add_theme_font_size_override("font_size", 34 if main else TalTheme.SCHRIFT_KNOPF)
	b.size_flags_vertical = Control.SIZE_SHRINK_END
	b.pressed.connect(func() -> void: way_chosen.emit(way))
	buttons[way] = b

	var badge := PanelContainer.new()
	var style := TalStyle.new()
	style.radius = 22.0
	style.rim = 3.0
	style.face_top = Color("f0704f")
	style.face_bottom = Color("b5321f")
	style.shadow = 5.0
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 4
	style.content_margin_bottom = 6
	badge.add_theme_stylebox_override("panel", style)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var text := TalUi.centered("", "Zahl", TalTheme.SCHRIFT_TEXT)
	text.custom_minimum_size.x = 20
	text.add_theme_constant_override("outline_size", 4)
	badge.add_child(text)
	badge.anchor_left = 0.5
	badge.anchor_right = 0.5
	badge.offset_top = -34
	badge.grow_horizontal = Control.GROW_DIRECTION_BOTH
	b.add_child(badge)
	_badges[way] = badge
	badge.visible = false
	return b


func set_badge(way: String, text: String) -> void:
	var badge: PanelContainer = _badges[way]
	badge.visible = not text.is_empty()
	(badge.get_child(0) as Label).text = text


func badge_text(way: String) -> String:
	var badge: PanelContainer = _badges[way]
	return (badge.get_child(0) as Label).text if badge.visible else ""


func refresh(p: Profile, animate: bool = true) -> void:
	_profile = p
	resources.refresh(p, animate)
	_record.text = "Beste Welle %d" % p.best_wave
	_refresh_badges()
	_rebuild_tags()


func _refresh_badges() -> void:
	var b := TalInfo.badges(_profile, TalMeta.now())
	var evolve := int(b["evolve"])
	var level := int(b["level"])
	set_badge("monster", "Verwandlung!" if evolve > 0 else (str(level) if level > 0 else ""))
	set_badge("beschwoeren", "%d×" % int(b["summons"]) if int(b["summons"]) > 0 else "")
	var gold := int(b["chest_gold"])
	set_badge("truhe", "Voll!" if bool(b["chest_full"]) else ("+" + TalFormat.number(gold) if gold >= 10 else ""))
	set_badge("forschung", "")


## Namensschilder über den Figuren; Antippen öffnet das Monster.
func _rebuild_tags() -> void:
	TalUi.clear(_tag_layer)
	_tags.clear()
	for id: String in _profile.team:
		if not _profile.monsters.has(id):
			continue
		var m: Dictionary = _profile.monsters[id]
		var tag := TalUi.button("%s\nLevel %d" % [MonsterCatalog.stage_name(id, int(m["stage"])), int(m["level"])], "", "PergamentKnopf", Vector2(150, TalTheme.ZIEL))
		tag.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KLEIN)
		tag.pressed.connect(func() -> void: monster_chosen.emit(id))
		if Progression.can_evolve(_profile, id):
			var mark := TalUi.icon("arrow_up", 38)
			mark.position = Vector2(-16, -20)
			mark.size = Vector2(38, 38)
			tag.add_child(mark)
		tag.visible = false
		_tag_layer.add_child(tag)
		_tags[id] = tag


func show_message(text: String) -> void:
	_toast.visible = not text.is_empty()
	_toast_label.text = text
	if text.is_empty() or not is_inside_tree():
		return
	TalUi.appear(_toast)
	var tween := _toast.create_tween()
	tween.tween_interval(5.0)
	tween.tween_property(_toast, "modulate:a", 0.0, 0.6)
	tween.tween_callback(_toast.hide)


func _process(delta: float) -> void:
	if _profile == null or not is_visible_in_tree():
		return
	_tick += delta
	if _tick >= 1.0:
		_tick = 0.0
		_refresh_badges()
	if backdrop == null:
		return
	for id: String in _tags:
		var tag: Button = _tags[id]
		var head := backdrop.head_point(id)
		tag.visible = head.is_finite()
		if tag.visible:
			tag.position = head - Vector2(tag.size.x * 0.5, tag.size.y)


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event.is_pressed() or event.is_echo():
		return
	var key := (event as InputEventKey).keycode
	if key >= KEY_1 and key <= KEY_5:
		get_viewport().set_input_as_handled()
		way_chosen.emit(WAYS[key - KEY_1])
