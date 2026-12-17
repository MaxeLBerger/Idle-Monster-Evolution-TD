extends SceneTree
## Entwicklerwerkzeug der Effekte: Bilder je Linie und Stufe sowie Leistungsmessung.
## Nur über tools/godot.ps1 (gemeinsamer Mutex) starten.
##   --fixed-fps 60 --script res://scripts/view/fx/fx_lab.gd -- --bilder <Ordner> [--nur=<Teil>] [--karte=<ID>]
##   --rendering-method mobile --disable-vsync --script res://scripts/view/fx/fx_lab.gd -- --messen

const DT := 1.0 / 60.0

var _root: Node3D
var _sim: BattleSim
var _fx: FxView
var _rig: CameraRig
var _dir: String = "user://fx"
var _only: String = ""
var _map_id: String = MapData.DEFAULT_ID


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--nur="):
			_only = a.trim_prefix("--nur=")
		elif a.begins_with("--karte="):
			_map_id = a.trim_prefix("--karte=")
	await process_frame
	if args.has("--messen"):
		await _measure()
	else:
		var i := args.find("--bilder")
		if i >= 0 and i + 1 < args.size():
			_dir = args[i + 1]
		DirAccess.make_dir_recursive_absolute(_dir)
		await _pictures()
	quit(0)


func _build(frame: Rect2, with_fx: bool = true, stage: int = 3) -> void:
	if _root != null:
		_root.free()
	var map := MapData.new(_map_id)
	var team: Dictionary = {}
	for id: String in MonsterCatalog.ALL:
		team[id] = {"stage": stage, "level": 1}
	_sim = BattleSim.new(map, team)
	_sim.tau = 1000000
	_sim.lives = 1000000
	_root = Node3D.new()
	root.add_child(_root)
	var valley := ValleyView.new()
	_root.add_child(valley)
	valley.build(map)
	_rig = CameraRig.new()
	_root.add_child(_rig)
	_rig.setup(frame)
	var units := UnitViews.new()
	_root.add_child(units)
	units.bind(_sim)
	_fx = null
	if with_fx:
		_fx = FxView.new()
		_root.add_child(_fx)
		_fx.bind(_sim)


## Monster außerhalb der Regeln hinstellen, damit drei Stufen nebeneinander stehen.
func _monster(id: String, stage: int, at: Vector2, key: int) -> MonsterUnit:
	var m := MonsterUnit.new()
	m.id = id
	m.stage = stage
	m.slot = key
	m.pos = at
	m.stats = MonsterCatalog.stats(id, stage, 1)
	m.spent = 120
	_sim.monsters[key] = m
	_sim.monster_placed.emit(m)
	return m


func _enemy(id: String, at: Vector2, hp: float = 1.0e9, distance: float = 0.0) -> EnemyUnit:
	var e := EnemyUnit.new()
	e.id = id
	e.hp = hp
	e.max_hp = hp
	e.speed = float(EnemyCatalog.ALL[id]["speed"])
	e.armor = float(EnemyCatalog.ALL[id]["armor"])
	e.tau = int(EnemyCatalog.ALL[id]["tau"])
	e.distance = distance
	e.pos = at
	_sim.enemies.append(e)
	_sim.enemy_spawned.emit(e)
	return e


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _save(label: String) -> void:
	await RenderingServer.frame_post_draw
	var path := _dir.path_join(label + ".png")
	if root.get_texture().get_image().save_png(path) != OK:
		push_error("Bild nicht gespeichert: " + path)
		return
	print("SHOT ", path)


func _wanted(part: String) -> bool:
	return _only.is_empty() or part.contains(_only)


func _pictures() -> void:
	for id: String in MonsterCatalog.ALL:
		if not _wanted(id):
			continue
		# Stufe 1 bis 3 von links nach rechts, Ziel jeweils darunter.
		_build(Rect2(-6.5, -3.4, 13, 7.4))
		_look(Vector2(0.0, -0.4), 14.0)
		var shooters: Array[MonsterUnit] = []
		var targets: Array[EnemyUnit] = []
		var chains: Array = []
		for stage: int in [1, 2, 3]:
			var x := -4.6 + 4.6 * (stage - 1)
			shooters.append(_monster(id, stage, Vector2(x - 1.2, -1.6), stage))
			targets.append(_enemy("klotz", Vector2(x + 0.5, 1.2)))
			var chain: Array = [targets[-1]]
			if id == "zirpel":
				chain.append(_enemy("nebling", Vector2(x + 1.7, 0.2)))
				chain.append(_enemy("motte", Vector2(x - 0.9, 2.2)))
			chains.append(chain)
		await _frames(150)
		var flight := FxStyle.of(String(MonsterCatalog.ALL[id]["element"])).flight
		for i in 3:
			_sim.monster_attacked.emit(shooters[i], targets[i], chains[i])
			for e: EnemyUnit in chains[i]:
				_sim.enemy_damaged.emit(e, 40.0 + 60.0 * i, shooters[i])
		if flight > 0.0:
			await _frames(maxi(int(flight * 60.0 * 0.55), 1))
			await _save(id + "_1_flug")
			await _frames(int(flight * 60.0 * 0.45) + 6)
		else:
			await _frames(3)
		await _save(id + "_2_einschlag")
		await _frames(14)
		await _save(id + "_3_nachhall")
	for ability: String in AbilityCatalog.ALL:
		if _wanted("faehigkeit_" + ability):
			await _ability(ability)
	if _wanted("zustaende"):
		await _states()
	if _wanted("momente"):
		await _moments()


## Kamera nah an einen Ort im Tal.
func _look(at: Vector2, distance: float) -> void:
	_rig.set_process(false)
	_rig.camera.transform = CameraRig.view_transform(at, distance, CameraRig.PITCH)


## Eine Fähigkeit über die echten Regeln auslösen, mit Gegnern auf dem Weg in Reichweite.
func _ability(ability: String) -> void:
	var id := ""
	var stage := 2
	for line: String in MonsterCatalog.ALL:
		var list: Array = MonsterCatalog.ALL[line].get("abilities", [])
		if list.has(ability):
			id = line
			stage = list.find(ability) + 2
	var map := MapData.new(_map_id)
	var slot := _busy_slot(map)
	var home: Vector2 = map.slots[slot]
	_build(map.bounds, true, stage)
	_look(home, 19.0)
	var m := _sim.place(id, slot)
	var reach := float(m.stats["range"])
	var segen: bool = AbilityCatalog.ALL[ability]["kind"] == "segen"
	if segen:
		var others := 0
		for line: String in ["kiesling", "glutfunk", "moosling", "troepfling"]:
			for k in map.slots.size():
				if line != id and others < 3 and _sim.can_place(line, k) and map.slots[k].distance_to(home) <= reach:
					_sim.place(line, k)
					others += 1
		# Stehen keine Plätze nah genug, zwei Verbündete daneben, damit man den Segen sieht.
		if others == 0:
			_monster("kiesling", 2, home + Vector2(-2.3, 0.2), 90)
			_monster("glutfunk", 2, home + Vector2(2.3, 0.2), 91)
	await _frames(150)
	var near: Array[float] = _near_path(map, home, reach * 0.95)
	var kinds: Array[String] = ["nebling", "huscher", "klotz", "nebling", "panzer", "motte", "nebling"]
	for i in mini(7, near.size()):
		var d: float = near[i * near.size() / mini(7, near.size())]
		var e := _enemy(kinds[i], map.position_at(d), 4000.0, d)
		e.hp = 3000.0
	await _frames(40)
	_sim.wave_active = true
	m.ability_left = 0.0
	if not _sim.cast_ability(slot):
		push_error("Fähigkeit nicht ausgelöst: " + ability)
		return
	var hit := int(float(FxAbilities.IMPACT[ability]) * 60.0)
	await _frames(maxi(hit - 3, 2))
	await _save("faehigkeit_%s_1" % ability)
	await _frames(hit - maxi(hit - 3, 2) + 6)
	await _save("faehigkeit_%s_2" % ability)
	await _frames(34)
	await _save("faehigkeit_%s_3" % ability)


## Bauplatz mit dem meisten Weg in der Nähe.
func _busy_slot(map: MapData) -> int:
	var best := 0
	var most := 0
	for i in map.slots.size():
		var n := _near_path(map, map.slots[i], 3.0).size()
		if n > most:
			most = n
			best = i
	return best


func _near_path(map: MapData, at: Vector2, radius: float) -> Array[float]:
	var out: Array[float] = []
	var d := 0.5
	while d < map.length():
		if map.position_at(d).distance_to(at) <= radius:
			out.append(d)
		d += 0.25
	return out


## Alle dauerhaften Zeichen nebeneinander, danach Boss, Teilen und Heilen.
func _states() -> void:
	_build(MapData.new(_map_id).bounds)
	_look(Vector2(0.0, -0.4), 17.0)
	var looks: Array[String] = ["wurzel", "betaeubt", "brand", "markiert", "panzerbruch", "schild", "verlangsamt"]
	for i in looks.size():
		var e := _enemy("nebling" if i != 4 else "panzer", Vector2(-5.4 + i * 1.8, 0.6))
		match looks[i]:
			"wurzel", "betaeubt":
				e.stun_left = 1000.0
				e.stun_kind = looks[i]
			"brand":
				e.burn_left = 1000.0
			"markiert":
				e.mark_left = 1000.0
			"panzerbruch":
				e.break_left = 1000.0
			"schild":
				e.shield = 100.0
				e.max_shield = 100.0
			"verlangsamt":
				e.slow_left = 1000.0
	var haste := _monster("moosling", 3, Vector2(-3.5, -2.0), 1)
	haste.haste_left = 1000.0
	haste.haste = 0.5
	var dazed := _monster("glutfunk", 2, Vector2(0.0, -2.0), 2)
	dazed.daze_left = 1000.0
	var ready := _monster("kiesling", 3, Vector2(3.5, -2.0), 3)
	ready.ability = "bergsturz"
	ready.ability_left = 0.0
	ready.autocast = false
	await _frames(150)
	await _save("zustaende_1")
	_sim.shield_broken.emit(_sim.enemies[5])
	_sim.enemy_healed.emit(_sim.enemies[0], 24.0, _sim.enemies[1])
	_sim.enemy_split.emit(_sim.enemies[3], [_sim.enemies[2], _sim.enemies[4]])
	_sim.ability_ready.emit(haste)
	await _frames(9)
	await _save("zustaende_2_ereignisse")

	_build(MapData.new(_map_id).bounds)
	var slot := 1
	for id: String in ["moosling", "glutfunk", "zirpel", "kiesling"]:
		_monster(id, 2, MapData.new(_map_id).slots[slot], slot)
		slot += 2
	var boss := _enemy("nebelfuerst", MapData.new(_map_id).position_at(14.0), 1.0e9, 14.0)
	boss.weak = ["licht"]
	await _frames(150)
	boss.phase = 2
	_sim.boss_phase_changed.emit(boss, 2)
	await _frames(16)
	await _save("zustaende_3_boss_phase")
	await _frames(150)
	var units: Array = _sim.monsters.values()
	for other: MonsterUnit in units:
		other.daze_left = 2.0
	_sim.boss_breath.emit(boss, units, 2.0)
	await _frames(20)
	await _save("zustaende_4_boss_atem")


func _moments() -> void:
	# Aufstellen, Stärken, Zurückrufen.
	_build(Rect2(-6.5, -3.4, 13, 7.4))
	var keep := _monster("glutfunk", 2, Vector2(0, 0), 1)
	var gone := _monster("troepfling", 2, Vector2(4.5, 0), 2)
	await _frames(150)
	_monster("moosling", 3, Vector2(-4.5, 0), 3)
	keep.boost = 3
	_sim.monster_upgraded.emit(keep)
	_sim.monster_removed.emit(gone)
	_sim.monsters.erase(2)
	await _frames(20)
	await _save("momente_1_aufstellen_staerken_zurueck")

	# Verpuffen und Tautropfen.
	_build(Rect2(-6.5, -3.4, 13, 7.4))
	await _frames(20)
	var row: Array[EnemyUnit] = []
	var x := -4.5
	for id: String in ["motte", "huscher", "nebling", "panzer", "klotz"]:
		row.append(_enemy(id, Vector2(x, 0.8)))
		x += 2.2
	await _frames(30)
	for e in row:
		_sim.enemies.erase(e)
		_sim.enemy_died.emit(e)
	await _frames(8)
	await _save("momente_2_verpuffen")
	await _frames(24)
	await _save("momente_3_tautropfen")

	# Aura und Verlangsamung in Ruhe.
	_build(Rect2(-6.5, -3.4, 13, 7.4))
	_monster("pusteling", 3, Vector2(-2, 0), 1)
	_monster("kiesling", 1, Vector2(-3.8, 1.6), 2)
	for i in 4:
		var e := _enemy("nebling", Vector2(2.0 + i * 1.2, 0.5))
		e.slow_left = 1000.0
	await _frames(200)
	await _save("momente_4_aura_verlangsamt")

	# Ganzes Feld: Quelle, Wellenstart, Wellensieg, Niederlage.
	_build(MapData.new(_map_id).bounds)
	var slot := 1
	for id: String in ["moosling", "glutfunk", "zirpel", "kiesling"]:
		_monster(id, 2, MapData.new(_map_id).slots[slot], slot)
		slot += 2
	await _frames(150)
	_sim.wave_started.emit(1)
	await _frames(32)
	await _save("momente_5_wellenstart")
	await _frames(100)
	var leak := _enemy("klotz", Vector2(13, 5))
	_sim.enemies.erase(leak)
	_sim.enemy_leaked.emit(leak)
	await _frames(9)
	await _save("momente_6_quelle_getroffen")
	await _frames(100)
	_sim.wave_cleared.emit(3, 44)
	await _frames(28)
	await _save("momente_7_wellensieg")
	await _frames(150)
	var boss := _enemy("nebelfuerst", Vector2(0, 0))
	await _frames(40)
	_sim.enemies.erase(boss)
	_sim.enemy_died.emit(boss)
	await _frames(12)
	await _save("momente_8_boss_fort")
	await _frames(150)
	_sim.battle_lost.emit(10)
	await _frames(70)
	await _save("momente_9_niederlage")

	# Getümmel mit 80 Gegnern bei vierfachem Tempo.
	_build(MapData.new(_map_id).bounds)
	_crowd_setup()
	for i in 240:
		_crowd_tick(4)
		await process_frame
	await _save("getuemmel_80_gegner_4fach")


const CROWD: Array[String] = ["nebling", "huscher", "motte", "klotz", "panzer", "nebling", "motte", "nebling"]
var _spawned: int = 0


func _crowd_setup() -> void:
	var slot := 0
	for id: String in MonsterCatalog.ALL:
		_sim.place(id, slot + 1)
		_sim.upgrade(slot + 1)
		slot += 1
	_sim.wave = 6
	_sim.wave_active = true
	if _fx != null:
		_fx.tempo = 4.0
	_spawned = 0
	for i in 80:
		_refill(1.0 + i * 0.75)


func _refill(distance: float) -> void:
	var id := CROWD[_spawned % CROWD.size()]
	_spawned += 1
	var hp := float(EnemyCatalog.ALL[id]["hp"]) * 14.0
	var e := _enemy(id, _sim.map.position_at(distance), hp, distance)
	e.alive = true


## Vier Simulationsschritte, danach wieder auf 80 Gegner auffüllen.
func _crowd_tick(speed: int) -> void:
	for s in speed:
		_sim.tick(DT)
	# Jede Fähigkeit so oft, wie sie bereit ist.
	for m: MonsterUnit in _sim.monsters.values():
		if not m.ability.is_empty() and m.ability_left <= 0.0:
			_sim.cast_ability(m.slot)
	while _sim.enemies.size() < 80:
		_refill((_spawned % 40) * 0.8)


func _measure() -> void:
	var view := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view, true)
	Engine.max_fps = 0
	print("MESS renderer=%s adapter=%s groesse=%s" % [
		RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(), root.size])
	for with_fx: bool in [false, true, false, true]:
		_build(MapData.new(_map_id).bounds, with_fx)
		_crowd_setup()
		if _fx != null:
			_fx.set_process(false)
		var frame_ms := PackedFloat64Array()
		var fx_ms := PackedFloat64Array()
		var tick_ms := PackedFloat64Array()
		var draws := 0
		var particles := 0
		var instances := 0
		var shots := 0
		var render_cpu := 0.0
		var render_gpu := 0.0
		var kills := 0
		var last := 0
		for i in 1500:
			var t0 := Time.get_ticks_usec()
			# Die Simulation läuft wie im Spiel mit 60 Schritten je Sekunde Spielzeit mal Tempo.
			_crowd_tick(4)
			var t1 := Time.get_ticks_usec()
			if _fx != null:
				_fx.advance(DT)
			var t2 := Time.get_ticks_usec()
			await process_frame
			var now := Time.get_ticks_usec()
			if i >= 300:
				frame_ms.append((now - last) / 1000.0)
				tick_ms.append((t1 - t0) / 1000.0)
				fx_ms.append((t2 - t1) / 1000.0)
				draws = maxi(draws, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
				render_cpu += RenderingServer.viewport_get_measured_render_time_cpu(view)
				render_gpu += RenderingServer.viewport_get_measured_render_time_gpu(view)
				if _fx != null:
					particles = maxi(particles, _fx.kit.alive())
					var sum := 0
					for b in _fx.kit.batches:
						sum += b.shown()
					instances = maxi(instances, sum)
					shots = maxi(shots, _fx.active_shots())
			last = now
		kills = _sim.kills
		var n := frame_ms.size()
		print("MESS effekte=%s bild_ms mittel=%.2f p95=%.2f max=%.2f fps=%.0f | simulation_ms mittel=%.2f p95=%.2f | fx_ms mittel=%.2f p95=%.2f max=%.2f | render_cpu=%.2f render_gpu=%.2f draws=%d teilchen=%d instanzen=%d schuesse=%d gegner=%d besiegt=%d" % [
			with_fx, _mean(frame_ms), _percentile(frame_ms, 0.95), _percentile(frame_ms, 1.0), 1000.0 / _mean(frame_ms),
			_mean(tick_ms), _percentile(tick_ms, 0.95), _mean(fx_ms), _percentile(fx_ms, 0.95), _percentile(fx_ms, 1.0),
			render_cpu / n, render_gpu / n, draws, particles, instances, shots, _sim.enemies.size(), kills])


func _mean(values: PackedFloat64Array) -> float:
	var sum := 0.0
	for v in values:
		sum += v
	return sum / maxi(values.size(), 1)


func _percentile(values: PackedFloat64Array, q: float) -> float:
	var sorted := values.duplicate()
	sorted.sort()
	return sorted[mini(int(sorted.size() * q), sorted.size() - 1)]
