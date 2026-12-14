class_name Hud
extends CanvasLayer
## Kampfanzeige. Platzhalter, gehört der Oberflächen-Session. Signale sind Vertrag mit main.gd.

signal monster_picked(id: String)
signal wave_requested
signal speed_changed(factor: float)
signal upgrade_requested(slot: int)
signal sell_requested(slot: int)
signal leave_requested

var sim: BattleSim
var _info: Label
var _wave_button: Button
var _slot_bar: HBoxContainer
var _selected_slot: int = -1
var _speed: float = 1.0


func bind(p_sim: BattleSim) -> void:
	sim = p_sim
	var top := HBoxContainer.new()
	top.position = Vector2(20, 20)
	top.add_theme_constant_override("separation", 16)
	add_child(top)
	_info = Label.new()
	_info.add_theme_font_size_override("font_size", 26)
	top.add_child(_info)
	_wave_button = _button(top, "Welle starten", func() -> void: wave_requested.emit())
	_button(top, "Tempo", func() -> void:
		_speed = 1.0 if _speed >= 4.0 else _speed * 2.0
		speed_changed.emit(_speed))
	_button(top, "Zum Lager", func() -> void: leave_requested.emit())
	var bottom := HBoxContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 20)
	bottom.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(bottom)
	for id: String in sim.team:
		var label := "%s  %d" % [MonsterCatalog.stage_name(id, int(sim.team[id]["stage"])), int(MonsterCatalog.ALL[id]["cost"])]
		_button(bottom, label, func() -> void: monster_picked.emit(id))
	_slot_bar = HBoxContainer.new()
	bottom.add_child(_slot_bar)
	_button(_slot_bar, "Stärken", func() -> void: upgrade_requested.emit(_selected_slot))
	_button(_slot_bar, "Zurückrufen", func() -> void: sell_requested.emit(_selected_slot))
	show_slot(-1)


## -1 blendet die Aktionen für ein gesetztes Monster aus.
func show_slot(slot: int) -> void:
	_selected_slot = slot
	_slot_bar.visible = slot >= 0 and sim.monsters.has(slot)


func _process(_delta: float) -> void:
	if sim == null:
		return
	_info.text = "Welle %d   Quelle %d/%d   Tau %d" % [sim.wave, sim.lives, BattleSim.START_LIVES, sim.tau]
	_wave_button.disabled = sim.wave_active or sim.lost


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(150, 64)
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(action)
	parent.add_child(b)
	return b
