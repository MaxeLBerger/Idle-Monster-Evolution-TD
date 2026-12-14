class_name Hub
extends CanvasLayer
## Lager zwischen den Kämpfen: Team, Truhe, Beschwörung. Platzhalter, gehört der Oberflächen-Session.

signal battle_requested
signal profile_changed

var profile: Profile
var rng := RandomNumberGenerator.new()
var _box: VBoxContainer
var _message: String = ""


func open(p_profile: Profile, message: String = "") -> void:
	profile = p_profile
	_message = message
	visible = true
	_rebuild()


func _rebuild() -> void:
	if _box != null:
		_box.queue_free()
	_box = VBoxContainer.new()
	_box.position = Vector2(40, 30)
	_box.add_theme_constant_override("separation", 10)
	add_child(_box)
	_label("Gold %d   Essenz %d   Kristalle %d   Beste Welle %d" % [profile.gold, profile.essence, profile.crystals, profile.best_wave])
	if not _message.is_empty():
		_label(_message)
	_button(_box, "In den Kampf", func() -> void: battle_requested.emit())
	var reward := Progression.idle_reward(profile, int(Time.get_unix_time_from_system()))
	_button(_box, "Truhe leeren (%d Gold, %d Essenz)" % [reward["gold"], reward["essence"]], func() -> void:
		Progression.collect_idle(profile, int(Time.get_unix_time_from_system()))
		_changed())
	_button(_box, "Beschwören (%d Kristalle)" % Progression.SUMMON_COST, func() -> void:
		var result := Progression.summon(profile, rng)
		if not result.is_empty():
			_message = ("Neu: " if result["new"] else "Splitter: ") + MonsterCatalog.stage_name(result["id"], 1)
			_changed())
	for id: String in profile.monsters:
		var m: Dictionary = profile.monsters[id]
		var row := HBoxContainer.new()
		_box.add_child(row)
		var name_label := Label.new()
		name_label.text = "%s  Level %d" % [MonsterCatalog.stage_name(id, int(m["stage"])), int(m["level"])]
		name_label.custom_minimum_size = Vector2(300, 0)
		row.add_child(name_label)
		_button(row, "Level hoch (%d)" % Progression.level_cost(int(m["level"])), func() -> void:
			if Progression.level_up(profile, id):
				_changed())
		if Progression.can_evolve(profile, id):
			_button(row, "Verwandeln", func() -> void:
				if Progression.evolve(profile, id):
					_changed())


func _changed() -> void:
	profile_changed.emit()
	_rebuild()


func _label(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 24)
	_box.add_child(l)


func _button(parent: Control, text: String, action: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(220, 52)
	b.pressed.connect(action)
	parent.add_child(b)
