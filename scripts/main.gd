class_name Main
extends Node
## Einstieg: verbindet Regeln (scripts/logic) mit Darstellung, Oberfläche und Klang.
## Nur das Fundament ändert diese Datei; Sessions arbeiten in ihren Ordnern.

var profile: Profile
var save_path: String = Profile.DEFAULT_PATH
var hub: Hub
var audio: AudioDirector
var battle: Node3D
var sim: BattleSim
var valley: ValleyView
var camera_rig: CameraRig
var hud: Hud
var speed: float = 1.0
var picked: String = ""
var _rewarded: bool = false


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var dev: Node = null
	if OS.is_debug_build() and args.has("--autotest"):
		dev = load("res://scripts/dev/autotest.gd").new()
		save_path = "user://autotest_spielstand.json"
		DirAccess.remove_absolute(save_path)
	elif OS.is_debug_build() and args.has("--shot"):
		dev = load("res://scripts/dev/screenshots.gd").new()
		save_path = "user://shot_spielstand.json"
		DirAccess.remove_absolute(save_path)
	profile = Profile.load_from(save_path)
	if profile.last_collect == 0:
		profile.last_collect = int(Time.get_unix_time_from_system())
	audio = AudioDirector.new()
	add_child(audio)
	hub = Hub.new()
	add_child(hub)
	hub.battle_requested.connect(start_battle)
	hub.profile_changed.connect(save_profile)
	open_hub()
	if dev != null:
		add_child(dev)
		dev.run(self)


func save_profile() -> void:
	if not profile.save(save_path):
		push_warning("Spielstand konnte nicht gespeichert werden: " + save_path)


func open_hub(message: String = "") -> void:
	if battle != null:
		battle.queue_free()
		battle = null
		sim = null
		hud = null
	picked = ""
	audio.play_hub()
	hub.open(profile, message)


func start_battle() -> void:
	hub.visible = false
	speed = 1.0
	_rewarded = false
	var map := MapData.new()
	sim = BattleSim.new(map, profile.battle_team(), 1.0 + 0.05 * int(profile.buildings.get("forschung", 0)))
	battle = Node3D.new()
	add_child(battle)
	valley = ValleyView.new()
	battle.add_child(valley)
	valley.build(map)
	camera_rig = CameraRig.new()
	battle.add_child(camera_rig)
	camera_rig.setup(map.bounds)
	var units := UnitViews.new()
	battle.add_child(units)
	units.bind(sim)
	var fx := FxView.new()
	battle.add_child(fx)
	fx.bind(sim)
	hud = Hud.new()
	battle.add_child(hud)
	hud.bind(sim)
	audio.bind(sim)
	hud.monster_picked.connect(func(id: String) -> void:
		picked = id
		hud.show_slot(-1)
		valley.highlight_slots(-1, sim.monsters.keys(), true))
	hud.wave_requested.connect(func() -> void: sim.start_wave())
	hud.speed_changed.connect(func(factor: float) -> void: speed = factor)
	hud.upgrade_requested.connect(func(slot: int) -> void: sim.upgrade(slot))
	hud.sell_requested.connect(func(slot: int) -> void:
		sim.sell(slot)
		hud.show_slot(-1))
	hud.leave_requested.connect(end_battle)
	sim.battle_lost.connect(func(_wave: int) -> void: end_battle.call_deferred())


func end_battle() -> void:
	if sim == null or _rewarded:
		return
	_rewarded = true
	var reward := Progression.apply_battle(profile, sim.waves_cleared, sim.gold_earned)
	save_profile()
	open_hub("Heimgebracht: %d Gold, %d Essenz, %d Kristalle" % [reward["gold"], reward["essence"], reward["crystals"]])


func _physics_process(delta: float) -> void:
	if sim == null:
		return
	# In festen Teilschritten, damit hohes Tempo dasselbe Ergebnis liefert.
	for i in int(speed):
		if sim == null:
			return
		sim.tick(delta)


func _unhandled_input(event: InputEvent) -> void:
	if sim == null:
		return
	if event is InputEventMouseMotion and not picked.is_empty():
		var at := camera_rig.ground_point(event.position)
		valley.highlight_slots(sim.map.slot_at(at), sim.monsters.keys(), true)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tap(sim.map.slot_at(camera_rig.ground_point(event.position)))


## Ein Tipp auf einen Bauplatz (-1: daneben).
func tap(slot: int) -> void:
	if slot >= 0 and not picked.is_empty() and sim.place(picked, slot) != null:
		picked = ""
	valley.highlight_slots(-1, sim.monsters.keys(), not picked.is_empty())
	hud.show_slot(slot)
