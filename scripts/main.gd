class_name Main
extends Node
## Einstieg: verbindet Regeln (scripts/logic) mit Darstellung, Oberfläche und Klang.
## Nur das Fundament ändert diese Datei; Sessions arbeiten in ihren Ordnern.

## So lange bleibt der Kampf nach der Niederlage stehen, damit man den Nebel sieht.
const DEFEAT_PAUSE := 2.4

var profile: Profile
var save_path: String = Profile.DEFAULT_PATH
var hub: Hub
var audio: AudioDirector
var battle: Node3D
var sim: BattleSim
var valley: ValleyView
var camera_rig: CameraRig
var units: UnitViews
var fx: FxView
var hud: Hud
var speed: float = 1.0
var picked: String = ""
var _rewarded: bool = false
var _press_at := Vector2.INF


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var dev: Node = null
	var schau := OS.is_debug_build() and args.has("--schau")
	if OS.is_debug_build() and args.has("--autotest"):
		dev = load("res://scripts/dev/autotest.gd").new()
		save_path = "user://autotest_spielstand.json"
	elif OS.is_debug_build() and args.has("--shot"):
		dev = load("res://scripts/dev/screenshots.gd").new()
		save_path = "user://shot_spielstand.json"
	elif schau:
		save_path = "user://schau_spielstand.json"
		load("res://scripts/dev/monsterschau.gd").call("prepare_profile")
	if dev != null:
		SaveStore.delete(save_path)
		# Prüfläufe rühren die Einstellungen des Spielers nicht an.
		TalSettings.path = "user://pruef_einstellungen.cfg"
		TalSettings.reset_cache()
	TalSettings.apply_language()
	profile = Profile.load_from(save_path)
	if profile.last_collect == 0:
		profile.last_collect = GameClock.now()
	audio = AudioDirector.new()
	add_child(audio)
	hub = Hub.new()
	if schau:
		hub.show_title = false
	add_child(hub)
	hub.battle_requested.connect(start_battle)
	hub.profile_changed.connect(save_profile)
	hub.quit_requested.connect(quit_game)
	open_hub("Monsterschau: Alle neuen Monster, Verwandlungen und Kristalle bereit!" if schau else "")
	if schau:
		DisplayServer.window_set_title("Quelltal - Monsterschau (eigener Vorführ-Spielstand)")
		hub.open_monsters("flammling")
	if dev != null:
		add_child(dev)
		dev.run(self)


func save_profile() -> void:
	if not profile.save(save_path):
		push_warning("Spielstand konnte nicht gespeichert werden: " + save_path)


## Das Wegwischen auf dem Handy übernimmt das Autoload "Platform".
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and profile != null:
		save_profile()


func open_hub(message: String = "") -> void:
	if battle != null:
		battle.queue_free()
		battle = null
		sim = null
		hud = null
		fx = null
		units = null
		valley = null
		camera_rig = null
	picked = ""
	audio.play_hub()
	hub.open(profile, message)


func start_battle() -> void:
	hub.visible = false
	speed = 1.0
	_rewarded = false
	_press_at = Vector2.INF
	_apply_settings()
	var map := MapData.new(hub.selected_map)
	sim = BattleSim.new(map, profile.battle_team(), Buildings.damage_factor(profile))
	sim.modifier_seed = randi()
	sim.moonlight = hub.selected_moonlight
	# Kampfregel: bei Mondlicht-Prüfung gilt deren feste Regel, sonst das Wochenereignis.
	if sim.moonlight:
		var ml: Dictionary = CampaignCatalog.stage_info(map.id)["moonlight"]
		var r := (ml["rule"] as Dictionary).duplicate()
		r["name"] = ml["name"]
		r["text"] = ml["desc"]
		sim.set_rule(r)
	else:
		sim.set_rule(Events.battle_rule(profile, GameClock.now()))
	Research.prepare(profile, sim)
	if not profile.active_relic.is_empty():
		sim.set_relic(profile.active_relic)
	TutorialGuide.notify(profile, "battle_started")
	battle = Node3D.new()
	add_child(battle)
	valley = ValleyView.new()
	battle.add_child(valley)
	valley.build(map, CampaignProgress.stars_for(profile, map.id) > 0, CampaignProgress.stars_for(profile, "urquelle") > 0)
	camera_rig = CameraRig.new()
	battle.add_child(camera_rig)
	camera_rig.setup(map.bounds)
	units = UnitViews.new()
	battle.add_child(units)
	units.bind(sim)
	fx = FxView.new()
	battle.add_child(fx)
	fx.bind(sim)
	fx.calm = TalSettings.calm()
	hud = Hud.new()
	battle.add_child(hud)
	hud.bind(sim)
	audio.bind(sim)
	_connect_hud()
	_connect_sim()


func _apply_settings() -> void:
	var settings := GameSettings.load_from(TalSettings.shared_path())
	var calm := TalSettings.calm()
	ValleyView.calm_motion = calm
	ValleyView.low_detail = settings.effective_quality(OS.has_feature("mobile")) != "hoch"
	UnitFigure.calm_motion = calm


func _connect_hud() -> void:
	hud.monster_picked.connect(func(id: String) -> void:
		picked = id
		hud.show_slot(-1)
		units.show_range(-1)
		valley.highlight_slots(-1, sim.monsters.keys(), not id.is_empty()))
	hud.wave_requested.connect(func() -> void: sim.start_wave())
	hud.speed_changed.connect(func(factor: float) -> void:
		speed = factor
		fx.tempo = maxf(factor, 1.0))
	hud.upgrade_requested.connect(func(slot: int) -> void:
		sim.upgrade(slot)
		units.show_range(slot))
	hud.sell_requested.connect(func(slot: int) -> void:
		sim.sell(slot)
		units.show_range(-1)
		hud.show_slot(-1))
	hud.ability_requested.connect(func(slot: int) -> void: sim.cast_ability(slot))
	hud.priority_requested.connect(func(slot: int) -> void: sim.cycle_priority(slot))
	hud.autocast_requested.connect(func(slot: int, on: bool) -> void: sim.set_autocast(slot, on))
	hud.mend_requested.connect(func() -> void: sim.mend())
	hud.leave_requested.connect(end_battle)
	hud.quit_requested.connect(quit_game)
	hud.slot_picked.connect(tap)
	fx.tau_arrived.connect(func(_amount: int) -> void: hud.pulse_tau())


func _connect_sim() -> void:
	sim.monster_placed.connect(func(_m: MonsterUnit) -> void: TutorialGuide.notify(profile, "monster_placed"))
	sim.monster_upgraded.connect(func(_m: MonsterUnit) -> void: TutorialGuide.notify(profile, "monster_upgraded"))
	sim.wave_started.connect(func(_w: int) -> void: TutorialGuide.notify(profile, "wave_started"))
	sim.wave_cleared.connect(func(_w: int, _g: int) -> void: TutorialGuide.notify(profile, "wave_cleared"))
	sim.enemy_leaked.connect(func(_e: EnemyUnit) -> void: _show_spring(true))
	sim.life_restored.connect(func(_amount: int) -> void: _show_spring(false))
	sim.rubble_cleared.connect(func(slot: int) -> void: valley.clear_rubble(slot))
	sim.battle_lost.connect(func(_wave: int) -> void:
		var lost_sim := sim
		get_tree().create_timer(DEFEAT_PAUSE).timeout.connect(func() -> void:
			if sim == lost_sim:
				end_battle()))


func _show_spring(hit: bool) -> void:
	if hit:
		valley.flash_spring()
	valley.set_spring_strength(float(sim.lives) / BattleSim.START_LIVES)


func _commit_battle_reward() -> Dictionary:
	if sim == null or _rewarded:
		return {}
	_rewarded = true
	var reward := Progression.apply_battle(profile, sim.waves_cleared, sim.gold_earned, {
		"kills": sim.kills,
		"bosses": sim.boss_kills,
		"map_id": sim.map.id,
		"lives": sim.lives,
		"moonlight": sim.moonlight,
		"seen_enemies": sim.seen_enemies,
	})
	if bool(reward.get("campaign", {}).get("first_clear", false)):
		profile.set_meta("reise_von", sim.map.id)
	save_profile()
	return reward


func end_battle() -> void:
	var reward := _commit_battle_reward()
	if reward.is_empty():
		return
	var crystals := int(reward["crystals"])
	open_hub(tr("Heimgebracht: %d Gold, %d Essenz, %s") % [reward["gold"], reward["essence"],
		Sprache.n("%d Kristall", "%d Kristalle", crystals) % crystals])


func quit_game() -> void:
	if sim != null and not _rewarded and sim.waves_cleared > 0:
		_commit_battle_reward()
	elif profile != null:
		save_profile()
	if is_inside_tree():
		get_tree().quit()


func _process(_delta: float) -> void:
	if fx != null and hud != null:
		fx.tau_target = hud.tau_anchor()


func _physics_process(delta: float) -> void:
	if sim == null:
		return
	# In festen Teilschritten, damit hohes Tempo dasselbe Ergebnis liefert.
	for i in int(speed):
		if sim == null:
			return
		sim.tick(delta)


## Aufgestellt wird beim Loslassen: wer zieht oder mit zwei Fingern zoomt, baut nichts.
func _unhandled_input(event: InputEvent) -> void:
	if sim == null:
		return
	if event is InputEventScreenTouch and event.pressed and event.index > 0:
		_press_at = Vector2.INF
	elif event is InputEventMouseMotion and not picked.is_empty():
		var at := camera_rig.ground_point(event.position)
		valley.highlight_slots(sim.map.slot_at(at), sim.monsters.keys(), true)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press_at = event.position
		elif _press_at != Vector2.INF:
			if event.position.distance_to(_press_at) < CameraRig.DRAG_START:
				tap(sim.map.slot_at(camera_rig.ground_point(event.position)))
			_press_at = Vector2.INF


## Ein Tipp auf einen Bauplatz (-1: daneben).
func tap(slot: int) -> void:
	if slot >= 0 and sim.is_rubble(slot):
		if sim.clear_rubble(slot):
			valley.highlight_slots(-1, sim.monsters.keys(), not picked.is_empty())
			hud.show_slot(-1)
			return
	if slot >= 0 and not picked.is_empty() and sim.place(picked, slot) != null:
		picked = ""
	valley.highlight_slots(-1, sim.monsters.keys(), not picked.is_empty())
	hud.show_slot(slot)
	units.show_range(slot)
