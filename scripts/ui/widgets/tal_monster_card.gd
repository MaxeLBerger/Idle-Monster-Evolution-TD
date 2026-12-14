class_name TalMonsterCard
extends Button
## Karte eines Team-Monsters im Kampf: Porträt, Name, Taukosten, Zustand.

const SIZE := Vector2(150, 188)

var id: String
var stage: int
var cost: int
var selected: bool = false
var placed: bool = false
var affordable: bool = true

var _hotkey: int
var _portrait: TalPortrait
var _price: Label
var _dew: TextureRect
var _mark: TextureRect
var _advantage: TextureRect
var _ready_mark: TextureRect


func _init(p_id: String, p_stage: int, hotkey: int) -> void:
	id = p_id
	stage = p_stage
	cost = TalInfo.price(id)
	_hotkey = hotkey
	custom_minimum_size = SIZE
	theme_type_variation = "PergamentKnopf"
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	size_flags_vertical = Control.SIZE_SHRINK_END
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_retranslate()

	var box := TalUi.vbox(0)
	TalUi.full(box)
	box.offset_left = 6
	box.offset_right = -6
	box.offset_top = 6
	box.offset_bottom = -14
	add_child(box)
	_portrait = TalPortrait.new(Vector2(138, 112))
	_portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_portrait.show_monster(id, stage)
	box.add_child(_portrait)
	var name_label := TalUi.centered(MonsterCatalog.stage_name(id, stage), "Tinte", TalTheme.SCHRIFT_KLEIN)
	name_label.clip_text = true
	box.add_child(name_label)
	var price := TalUi.hbox(4)
	price.alignment = BoxContainer.ALIGNMENT_CENTER
	_dew = TalUi.icon("tau", 26)
	price.add_child(_dew)
	_price = TalUi.label(str(cost), "Tinte", TalTheme.SCHRIFT_KNOPF)
	_price.add_theme_font_override("font", TalTheme.font(0.9))
	price.add_child(_price)
	box.add_child(price)

	var key := TalUi.panel("Plakette")
	var key_style := TalTheme.plaque(8.0)
	key_style.rim = 2.0
	key_style.shadow = 0.0
	key_style.content_margin_left = 8
	key_style.content_margin_right = 8
	key_style.content_margin_top = 0
	key_style.content_margin_bottom = 0
	key.add_theme_stylebox_override("panel", key_style)
	key.add_child(TalUi.label(str(hotkey), "Label", TalTheme.SCHRIFT_KLEIN))
	key.position = Vector2(-4, -8)
	key.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(key)

	_mark = TalUi.icon("check", 44)
	_mark.position = Vector2(SIZE.x - 36, -12)
	_mark.size = Vector2(44, 44)
	_mark.visible = false
	add_child(_mark)

	_advantage = TalUi.icon("arrow_up", 34)
	_advantage.position = Vector2(SIZE.x - 38, 30)
	_advantage.size = Vector2(34, 34)
	_advantage.visible = false
	add_child(_advantage)

	_ready_mark = TalUi.icon("aura", 52)
	_ready_mark.position = Vector2((SIZE.x - 52) * 0.5, -34)
	_ready_mark.size = Vector2(52, 52)
	_ready_mark.visible = false
	add_child(_ready_mark)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_retranslate()


func _retranslate() -> void:
	tooltip_text = tr("%s (Taste %d)") % [tr(MonsterCatalog.stage_name(id, stage)), _hotkey]


## 1: Element trifft die nächste Welle hart, -1: die meisten halten dagegen, 0: nichts Besonderes.
func set_advantage(value: int) -> void:
	_advantage.visible = value != 0
	if value != 0:
		_advantage.texture = TalUi.icon_texture("arrow_up" if value > 0 else "shield")


func set_ready(on: bool) -> void:
	_ready_mark.visible = on


func update_state(tau: int, is_placed: bool, is_selected: bool) -> void:
	placed = is_placed
	selected = is_selected and not is_placed
	affordable = tau >= cost
	theme_type_variation = "GoldKnopf" if selected else "PergamentKnopf"
	_mark.visible = placed
	_dew.visible = not placed
	_price.text = "im Einsatz" if placed else str(cost)
	_price.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_KLEIN if placed else TalTheme.SCHRIFT_KNOPF)
	var color := TalTheme.TINTE
	if placed:
		color = TalTheme.GRUEN_TINTE
	elif not affordable:
		color = TalTheme.ROT_TINTE
	_price.add_theme_color_override("font_color", color)
	_portrait.modulate = Color(1, 1, 1, 1) if placed or affordable else Color(0.55, 0.5, 0.55, 0.85)


func _get_minimum_size() -> Vector2:
	return SIZE
