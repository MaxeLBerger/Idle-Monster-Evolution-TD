class_name TalChestScreen
extends TalScreen
## Die Schatztruhe füllt sich, während man fort ist.

signal changed

var profile: Profile
var resources: TalResources
var collect_button: Button

var _chest: TextureRect
var _burst: TalBurst
var _gold: Label
var _essence: Label
var _fill: TalBar
var _time_label: Label
var _rate: Label
var _lines: GridContainer
var _floating: Label
var _tick: float = 0.0
var _time: float = 0.0
var _opened: float = 0.0


func _init(p_profile: Profile) -> void:
	super("Schatztruhe", "chest")
	profile = p_profile
	resources = TalResources.new()
	header.add_child(resources)
	var column := TalUi.vbox(10)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_child(column)

	var stage := Control.new()
	stage.custom_minimum_size = Vector2(0, 250)
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(stage)
	_burst = TalBurst.new()
	_burst.color = Color("ffd45a")
	_burst.radius = 360.0
	_burst.strength = 0.45
	stage.add_child(_burst)
	_chest = TalUi.icon("chest_big", 320)
	_chest.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_chest.offset_left = -190
	_chest.offset_right = 190
	_chest.offset_top = -170
	_chest.offset_bottom = 170
	stage.add_child(_chest)
	_floating = TalUi.centered("", "Titel", TalTheme.SCHRIFT_TITEL)
	_floating.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_floating.grow_horizontal = Control.GROW_DIRECTION_BOTH
	stage.add_child(_floating)

	var sheet := TalUi.panel()
	sheet.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(sheet)
	var info := TalUi.vbox(10)
	info.custom_minimum_size.x = 680
	sheet.add_child(info)
	var amounts := TalUi.hbox(48)
	amounts.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_child(amounts)
	var gold := TalUi.amount("gold", "0", "Titel", 62)
	_gold = gold.get_child(1)
	amounts.add_child(gold)
	var essence := TalUi.amount("essence", "0", "Titel", 62)
	_essence = essence.get_child(1)
	amounts.add_child(essence)
	_fill = TalBar.new(28, 640)
	_fill.set_colors(Color("e9a92c"))
	info.add_child(_fill)
	_time_label = TalUi.centered("", "Label", TalTheme.SCHRIFT_TEXT)
	info.add_child(_time_label)
	_lines = GridContainer.new()
	_lines.columns = 3
	_lines.add_theme_constant_override("h_separation", 34)
	_lines.add_theme_constant_override("v_separation", 0)
	_lines.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(_lines)
	_rate = TalUi.centered("", "Leise", TalTheme.SCHRIFT_KLEIN)
	info.add_child(_rate)

	collect_button = TalUi.button("Truhe leeren", "chest", "GoldKnopf", Vector2(420, 100))
	collect_button.add_theme_font_size_override("font_size", TalTheme.SCHRIFT_GROSS)
	collect_button.add_theme_constant_override("icon_max_width", 56)
	collect_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	collect_button.pressed.connect(func() -> void: collect())
	column.add_child(collect_button)
	resources.refresh(profile, false)
	refresh()


func _ready() -> void:
	super()
	TalUi.focus(collect_button)


func refresh() -> void:
	var reward := Progression.idle_reward(profile, GameClock.now())
	var seconds := int(reward["seconds"])
	_gold.text = TalFormat.number(int(reward["gold"]))
	_essence.text = TalFormat.number(int(reward["essence"]))
	var cap := Buildings.idle_cap_seconds(profile)
	_fill.value = float(seconds) / cap
	_show_lines(reward)
	var shards := TalInfo.shard_count(reward)
	if bool(reward.get("clock_warning", false)):
		_time_label.text = "Die Uhr deines Geräts geht zurück. Die Truhe wartet, bis die Zeit aufgeholt hat."
	elif seconds >= cap:
		_time_label.text = "Die Truhe ist voll. Leere sie, damit sie weiter sammelt."
	elif seconds < 60:
		_time_label.text = tr("Gerade geleert. Sie sammelt weiter, bis zu %s lang.") % TalFormat.duration(cap)
	else:
		_time_label.text = tr("Gesammelt seit %s (fasst %s)") % [TalFormat.duration(seconds), TalFormat.duration(cap)]
	if shards > 0:
		var names: Array[String] = []
		var parts: Dictionary = reward["shards"]
		for id: String in parts:
			names.append("%s %d" % [tr(MonsterCatalog.stage_name(id, int(profile.monsters[id]["stage"]))), int(parts[id])])
		_time_label.text += "\n" + tr("Splitter: %s") % ", ".join(names)
	var rates := IdleChest.rate(profile)
	_rate.text = tr("Je Stunde %s Gold und %s Essenz. Höhere Rekordwellen füllen schneller.") % [TalFormat.number(int(rates["gold"])), TalFormat.number(int(rates["essence"]))]
	collect_button.disabled = int(reward["gold"]) <= 0 and int(reward["essence"]) <= 0
	collect_button.text = "Noch leer" if collect_button.disabled else "Truhe leeren"


## Woraus sich die Ausbeute zusammensetzt.
func _show_lines(reward: Dictionary) -> void:
	TalUi.clear(_lines)
	if int(reward.get("gold", 0)) <= 0:
		return
	for line: Dictionary in reward.get("lines", []):
		_lines.add_child(TalUi.label(line["label"], "Leise", TalTheme.SCHRIFT_KLEIN))
		for key: String in ["gold", "essence"]:
			var value := int(line[key])
			var part := TalUi.label("%s %s" % ["+" + TalFormat.number(value), tr("Gold") if key == "gold" else tr("Essenz")] if value != 0 else "", "Label", TalTheme.SCHRIFT_KLEIN)
			part.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			_lines.add_child(part)


func collect() -> Dictionary:
	var pending := Progression.idle_reward(profile, GameClock.now())
	if int(pending["gold"]) <= 0 and int(pending["essence"]) <= 0:
		return {}
	var reward := Progression.collect_idle(profile, GameClock.now())
	changed.emit()
	resources.refresh(profile, true)
	refresh()
	_chest.texture = TalUi.icon_texture("chest_big_open")
	_floating.text = tr("+%s Gold   +%s Essenz") % [TalFormat.number(int(reward["gold"])), TalFormat.number(int(reward["essence"]))]
	if TalInfo.shard_count(reward) > 0:
		var shards := TalInfo.shard_count(reward)
		_floating.text += "   " + Sprache.n("+%d Splitter", "+%d Splitter", shards) % shards
	_burst.strength = 1.2
	_opened = 2.5
	TalUi.pop(_chest, 0.22)
	if is_inside_tree():
		_floating.modulate.a = 1.0
		var tween := _floating.create_tween()
		_floating.position.y = 70
		tween.tween_property(_floating, "position:y", 0.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_interval(1.4)
		tween.tween_property(_floating, "modulate:a", 0.0, 0.6)
	return reward


func _process(delta: float) -> void:
	_tick += delta
	_time += delta
	if _tick >= 1.0:
		_tick = 0.0
		refresh()
	if _opened > 0.0:
		_opened -= delta
		_burst.strength = 0.45 + maxf(_opened, 0.0) * 0.3
	elif not TalSettings.calm() and not collect_button.disabled:
		# Eine volle Truhe ruckelt, als wollte sie aufspringen.
		var shake := maxf(sin(_time * 1.3) - 0.86, 0.0) * 5.0
		_chest.pivot_offset = Vector2(_chest.size.x * 0.5, _chest.size.y)
		_chest.rotation = sin(_time * 34.0) * 0.05 * shake
