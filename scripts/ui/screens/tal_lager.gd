class_name TalLager
extends Control
## Das Lager: Vorräte oben, das Team auf der Wiese, höchstens fünf Hauptwege unten.

signal way_chosen(way: String)
signal monster_chosen(id: String)
signal settings_pressed
signal quests_pressed
signal map_pressed
signal event_pressed
signal quit_pressed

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
var quest_button: Button
var map_button: Button
## Banner des Wochenereignisses, ab dem passenden Rang sichtbar.
var event_button: Button
var quit_button: Button
var top_bar: HBoxContainer
var backdrop: TalBackdrop
var _badges: Dictionary = {}
var _tags: Dictionary = {}
var _tag_layer: Control
var _record: Label
var _rank: Label
var _rank_bar: TalBar
var _rank_next: Label
var _rank_plate: PanelContainer
var _toast: PanelContainer
var _toast_label: Label
var _profile: Profile
var _map_id: String = ""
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
	top_bar = top
	column.add_child(top)
	_rank_plate = TalUi.panel("Plakette")
	var rank_column := TalUi.vbox(0)
	rank_column.alignment = BoxContainer.ALIGNMENT_CENTER
	_rank_plate.add_child(rank_column)
	var rank_row := TalUi.hbox(10)
	rank_column.add_child(rank_row)
	_rank = TalUi.label("", "Zahl", TalTheme.SCHRIFT_TEXT)
	rank_row.add_child(_rank)
	_rank_bar = TalBar.new(18, 150)
	_rank_bar.set_colors(Color("8d8fd6"))
	_rank_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rank_row.add_child(_rank_bar)
	_rank_next = TalUi.label("", "Leise", 16)
	rank_column.add_child(_rank_next)
	top.add_child(_rank_plate)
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
	quest_button = TalUi.icon_button("quest", "Aufgaben und Erfolge (Taste A)")
	quest_button.pressed.connect(func() -> void: quests_pressed.emit())
	_add_badge("aufgaben", quest_button, -12)
	top.add_child(quest_button)
	var gear := TalUi.icon_button("gear", "Einstellungen")
	gear.pressed.connect(func() -> void: settings_pressed.emit())
	top.add_child(gear)
	if not OS.has_feature("mobile"):
		quit_button = TalUi.icon_button("cross", "Spiel beenden")
		quit_button.pressed.connect(func() -> void: quit_pressed.emit())
		top.add_child(quit_button)

	var toast_row := TalUi.hbox(0)
	toast_row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(toast_row)
	_toast = TalUi.panel("Pergament")
	_toast.visible = false
	_toast_label = TalUi.label("", "Tinte", TalTheme.SCHRIFT_KNOPF)
	_toast.add_child(_toast_label)
	toast_row.add_child(_toast)

	# Unter Rang und Rekord, damit die Wiese mit dem Team frei bleibt.
	map_button = TalUi.button("", "map", "PergamentKnopf", Vector2(300, TalTheme.ZIEL))
	map_button.tooltip_text = "Karte wählen (Taste K)"
	map_button.add_theme_constant_override("icon_max_width", 48)
	map_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	map_button.pressed.connect(func() -> void: map_pressed.emit())
	_add_badge("karte", map_button, -18)
	var under := TalUi.hbox(12)
	column.add_child(under)
	under.add_child(map_button)
	under.add_child(TalUi.stretch())
	event_button = TalUi.button("", "event", "PergamentKnopf", Vector2(330, TalTheme.ZIEL))
	event_button.tooltip_text = "Wochenereignis (Taste E)"
	event_button.add_theme_constant_override("icon_max_width", 56)
	event_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_TEXT)
	event_button.visible = false
	event_button.pressed.connect(func() -> void: event_pressed.emit())
	_add_badge("ereignis", event_button, -18)
	under.add_child(event_button)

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
	_add_badge(way, b, -34)
	return b


## Rote Marke mittig über einem Knopf.
func _add_badge(key: String, b: Button, top: float) -> void:
	_badges[key] = TalUi.badge(b, top)


func set_badge(way: String, text: String) -> void:
	TalUi.set_badge(_badges[way], text)


func badge_text(way: String) -> String:
	var badge: PanelContainer = _badges[way]
	return (badge.get_child(0) as Label).text if badge.visible else ""


func refresh(p: Profile, animate: bool = true) -> void:
	_profile = p
	resources.refresh(p, animate)
	_record.text = tr("Beste Welle %d") % p.best_wave
	_refresh_rank()
	_refresh_badges()
	_rebuild_tags()


func _refresh_badges() -> void:
	var b := TalInfo.badges(_profile, GameClock.now())
	var evolve := int(b["evolve"])
	var level := int(b["level"])
	set_badge("monster", "Verwandlung!" if evolve > 0 else (str(level) if level > 0 else ""))
	set_badge("beschwoeren", "%d×" % int(b["summons"]) if int(b["summons"]) > 0 else "")
	var gold := int(b["chest_gold"])
	set_badge("truhe", "Voll!" if bool(b["chest_full"]) else ("+" + TalFormat.number(gold) if gold >= 10 else ""))
	var buildings := int(b["buildings"])
	set_badge("forschung", str(buildings) if buildings > 0 else "")
	var waiting := TalInfo.quest_badge(_profile, GameClock.now())
	set_badge("aufgaben", str(waiting) if waiting > 0 else "")
	var chests := int(b.get("campaign_chests", 0))
	set_badge("karte", str(chests) if chests > 0 else "")
	set_badge("kampf", str(chests) if chests > 0 else "")
	_refresh_event()


func _refresh_event() -> void:
	var event := Events.current(_profile, GameClock.now())
	event_button.visible = not event.is_empty()
	if event.is_empty():
		return
	event_button.text = "%s\n%s" % [tr(String(event["name"])), tr("noch %s") % TalFormat.remaining(int(event["remaining"]))]
	var open := Events.claimable_count(_profile, GameClock.now())
	var carried := not (_profile.event.get("carried", {}) as Dictionary).is_empty()
	set_badge("ereignis", str(open) if open > 0 else ("!" if carried else ""))


func show_map(id: String) -> void:
	_map_id = id
	map_button.text = tr("Karte: %s") % tr(MapData.MAPS[id]["name"])


func _refresh_rank() -> void:
	var progress := AccountLevel.progress(_profile)
	_rank.text = tr("Rang %d") % int(progress["level"])
	_rank_bar.value = float(progress["ratio"])
	var next := AccountLevel.next_unlock(_profile)
	_rank_next.text = "" if next.is_empty() else tr("Rang %d: %s") % [int(next["level"]), tr(next["name"])]
	_rank_next.visible = not next.is_empty()
	_rank_plate.tooltip_text = tr("Erfahrung %d / %d") % [int(progress["xp"]), int(progress["need"])]


## Namensschilder über den Figuren; Antippen öffnet das Monster.
func _rebuild_tags() -> void:
	TalUi.clear(_tag_layer)
	_tags.clear()
	for id: String in _profile.team:
		if not _profile.monsters.has(id):
			continue
		var m: Dictionary = _profile.monsters[id]
		var tag := TalUi.button(tr("%s\nLevel %d") % [tr(MonsterCatalog.stage_name(id, int(m["stage"]))), int(m["level"])], "", "PergamentKnopf", Vector2(150, TalTheme.ZIEL))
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


## Sprachwechsel: zusammengesetzte Texte neu bauen, eine stehende Meldung verschwindet.
func _notification(what: int) -> void:
	if what != NOTIFICATION_TRANSLATION_CHANGED or _profile == null:
		return
	_toast.visible = false
	refresh(_profile, false)
	if not _map_id.is_empty():
		show_map(_map_id)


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
	if key == KEY_A:
		get_viewport().set_input_as_handled()
		quests_pressed.emit()
	elif key == KEY_K:
		get_viewport().set_input_as_handled()
		map_pressed.emit()
	elif key == KEY_E and event_button.visible:
		get_viewport().set_input_as_handled()
		event_pressed.emit()
	elif key >= KEY_1 and key <= KEY_5:
		get_viewport().set_input_as_handled()
		way_chosen.emit(WAYS[key - KEY_1])


func toast_panel() -> Control:
	return _toast

