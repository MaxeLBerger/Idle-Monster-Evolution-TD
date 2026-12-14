class_name FxView
extends Node3D
## Geschosse, Treffer, Zahlen, Verpuffen, Quelle und Wellen. Hört nur auf die Signale der
## Simulation und liest ihren Zustand, schreibt nie.
## Die Simulation rechnet den Schaden sofort; alles Sichtbare dazu wartet, bis das Geschoss
## ankommt.

## Ein Tautropfen ist an der Anzeige angekommen (für Puls und Klang).
signal tau_arrived(amount: int)

## Ab diesem Lebensanteil je Treffer wird die Zahl groß.
const BIG_HIT := 0.3
const SHAKE_METERS := 0.22
## Höchstens alle so viele Sekunden ein Wölkchen am Nebeleingang.
const SPAWN_PUFF_GAP := 0.12

var sim: BattleSim
## Ruhige Bewegung: kein Wackeln, sanftere Blitze.
var calm: bool = false:
	set(value):
		calm = value
		if kit != null:
			kit.calm = value
## Spieltempo (1, 2, 4). Geschosse fliegen entsprechend schneller.
var tempo: float = 1.0
## Ziel der Tautropfen auf dem Bildschirm.
var tau_target: Vector2 = Vector2(350, 52):
	set(value):
		tau_target = value
		if screen != null:
			screen.target = value

var kit: FxKit
var numbers: FxNumbers
var screen: FxScreen

var _shots: Array[FxShot] = []
var _free: Array[FxShot] = []
## Angriff, dessen Treffer gerade gemeldet werden.
var _current: FxShot
var _time: float = 0.0
var _trauma: float = 0.0
var _shaking: bool = false
var _spawn_gap: float = 0.0
## Wie viele Schussobjekte je angelegt wurden (für Tests des Vorrats).
var shots_created: int = 0


func _init() -> void:
	kit = FxKit.new()
	add_child(kit)
	numbers = FxNumbers.new()
	add_child(numbers)
	screen = FxScreen.new()
	add_child(screen)
	screen.tau_arrived.connect(func(amount: int) -> void: tau_arrived.emit(amount))


func bind(p_sim: BattleSim) -> void:
	sim = p_sim
	sim.monster_placed.connect(_on_placed)
	sim.monster_upgraded.connect(_on_upgraded)
	sim.monster_removed.connect(_on_removed)
	sim.monster_attacked.connect(_on_attack)
	sim.enemy_spawned.connect(_on_spawned)
	sim.enemy_damaged.connect(_on_damaged)
	sim.enemy_died.connect(_on_died)
	sim.enemy_leaked.connect(_on_leaked)
	sim.wave_started.connect(_on_wave_started)
	sim.wave_cleared.connect(_on_wave_cleared)
	sim.battle_lost.connect(_on_lost)


## Flugzeit eines Geschosses in Sekunden; auch für Figuren, die darauf warten wollen.
func flight_time(element: String) -> float:
	return FxStyle.of(element).flight / maxf(tempo, 1.0)


func active_shots() -> int:
	return _shots.size()


func shake_strength() -> float:
	return 0.0 if calm else _trauma


func _process(delta: float) -> void:
	advance(delta)


## Ein Bild weiterrechnen. Getrennt von _process, damit Tests ohne Fenster laufen.
func advance(delta: float) -> void:
	_time += delta
	_spawn_gap -= delta
	_current = null
	var camera := _camera()
	var basis := camera.global_basis if camera != null else Basis.IDENTITY
	# Bei hohem Tempo verfliegen die Reste schneller, sonst stapelt sich alles.
	var dt := delta * sqrt(maxf(tempo, 1.0))
	kit.begin(dt, basis)
	_step_shots(delta)
	_draw_lasting()
	kit.commit()
	numbers.step(dt, basis)
	screen.step(delta)
	_shake(delta, camera)


func _step_shots(delta: float) -> void:
	var i := 0
	while i < _shots.size():
		var shot := _shots[i]
		shot.age += delta
		var lightning := shot.style.element == "sturm"
		if not shot.landed:
			# Das Ziel läuft weiter; nach dessen Ende steht sein Ort still.
			shot.end = _body(shot.target)
			if lightning:
				_land(shot)
			elif shot.age >= shot.flight:
				_land(shot)
			else:
				FxAttacks.fly(kit, shot, delta * maxf(tempo, 1.0))
				_draw_ghosts(shot)
		if lightning and shot.age < shot.linger:
			FxAttacks.lightning(kit, shot)
		if shot.landed and shot.age >= shot.linger:
			_shots.remove_at(i)
			shot.reset()
			_free.append(shot)
			continue
		i += 1


## Schon besiegte Ziele stehen als Nebelschemen da, bis das Geschoss sie trifft.
func _draw_ghosts(shot: FxShot) -> void:
	for hit: Array in shot.hits:
		if not hit[2]:
			continue
		var e: EnemyUnit = hit[0]
		var def := _enemy_def(e)
		var size: float = def["size"]
		var color: Color = def["color"]
		var at := _body(e)
		kit.puff.put(at, size * 2.7, Color(color.lightened(0.15), 0.85))
		for side: float in [-0.35, 0.35]:
			kit.glow.put(at + Vector3(side * size, size * 0.15, size * 0.7), 0.2 + size * 0.2, Color("f2fbff"))


func _draw_lasting() -> void:
	if sim == null:
		return
	var monsters := sim.monsters.values()
	for m: MonsterUnit in monsters:
		if float(m.stats.get("aura", 0.0)) > 0.0:
			FxMoments.aura(kit, m, monsters, _time, calm)
	for e in sim.enemies:
		if e.slow_left > 0.0:
			FxMoments.slowed(kit, e, float(_enemy_def(e)["size"]), _time)


func _land(shot: FxShot) -> void:
	shot.landed = true
	FxAttacks.impact(kit, shot)
	var killed := false
	for hit: Array in shot.hits:
		var e: EnemyUnit = hit[0]
		_show_damage(e, hit[1], shot.style, hit[2])
		if hit[2]:
			_vanish(e)
			killed = true
	shot.hits.clear()
	if killed and shot.style.element == "stein" and shot.stage >= 3:
		_add_trauma(0.25)


func _show_damage(e: EnemyUnit, amount: float, style: FxStyle, lethal: bool) -> void:
	var size: float = _enemy_def(e)["size"]
	var at := Vector3(e.pos.x, size * 2.0 + 0.35, e.pos.y)
	numbers.add(e, at, amount, style.number, lethal or amount >= e.max_hp * BIG_HIT)


## Verpuffen samt Tautropfen zur Anzeige.
func _vanish(e: EnemyUnit) -> void:
	var def := _enemy_def(e)
	var size: float = def["size"]
	var lives: int = def["lives"]
	var at := _body(e)
	var boss := lives >= 10
	FxMoments.vanished(kit, at, size, def["color"], boss)
	if boss:
		_add_trauma(0.5)
		screen.flash(Color(1.0, 0.92, 0.75), 0.12 if calm else 0.3)
	var tau: int = def["tau"]
	_tau_drops(at, tau, clampi(1 + tau / 7, 1, 10))


func _tau_drops(at: Vector3, total: int, count: int) -> void:
	if total <= 0:
		return
	var from := _on_screen(at)
	var n := clampi(count, 1, total)
	for i in n:
		var share := total / n + (1 if i < total % n else 0)
		var spread := Vector2(kit.rand(-90.0, 90.0), kit.rand(-120.0, 10.0))
		screen.drop(from, share, i * 0.05, spread, 1.0 if share < 8 else 1.25)


func _on_placed(m: MonsterUnit) -> void:
	FxMoments.placed(kit, m)


func _on_upgraded(m: MonsterUnit) -> void:
	FxMoments.upgraded(kit, m)


func _on_removed(m: MonsterUnit) -> void:
	FxMoments.recalled(kit, m)
	var back := int(m.spent * BattleSim.SELL_SHARE)
	_tau_drops(Vector3(m.pos.x, 0.8, m.pos.y), back, clampi(back / 12, 1, 12))


func _on_attack(m: MonsterUnit, target: EnemyUnit, victims: Array) -> void:
	var shot: FxShot
	if _free.is_empty():
		shot = FxShot.new()
		shots_created += 1
	else:
		shot = _free.pop_back()
	shot.style = FxStyle.of_monster(m)
	shot.monster = m
	shot.target = target
	shot.stage = clampi(m.stage, 1, 3)
	shot.splash = float(m.stats.get("splash", 0.0))
	var from := Vector3(m.pos.x, FxMoments.mouth(shot.stage), m.pos.y)
	var toward := Vector3(target.pos.x - m.pos.x, 0.0, target.pos.y - m.pos.y).normalized()
	shot.origin = from + toward * (0.25 + 0.12 * shot.stage)
	shot.at = shot.origin
	shot.end = _body(target)
	shot.seed_value = kit.rng.randf() * TAU
	shot.flight = shot.style.flight / maxf(tempo, 1.0)
	shot.linger = shot.flight
	for e: EnemyUnit in victims:
		shot.victims.append(e)
	_shots.append(shot)
	_current = shot
	FxAttacks.muzzle(kit, shot)
	if shot.style.element == "sturm":
		shot.linger = maxf(0.24 / sqrt(maxf(tempo, 1.0)), 0.1)
		FxAttacks.lightning_start(kit, shot)


func _on_spawned(e: EnemyUnit) -> void:
	_current = null
	if _spawn_gap > 0.0:
		return
	_spawn_gap = SPAWN_PUFF_GAP
	var def := _enemy_def(e)
	FxMoments.spawned(kit, Vector3(e.pos.x, 0.0, e.pos.y), def["size"], def["color"])


func _on_damaged(e: EnemyUnit, amount: float, source: MonsterUnit) -> void:
	if _current != null and _current.monster == source and not _current.landed:
		_current.hits.append([e, amount, false])
		return
	_show_damage(e, amount, FxStyle.of_monster(source), e.hp <= 0.0)


func _on_died(e: EnemyUnit) -> void:
	if _current != null:
		for hit: Array in _current.hits:
			if hit[0] == e:
				hit[2] = true
				return
	_vanish(e)


func _on_leaked(e: EnemyUnit) -> void:
	_current = null
	var weight: int = _enemy_def(e)["lives"]
	var spring := _spring()
	FxMoments.spring_hit(kit, spring, weight)
	screen.flash(Color(0.92, 0.04, 0.24), (0.2 if calm else 0.45) + weight * 0.02)
	_add_trauma(0.35 + weight * 0.06)


func _on_wave_started(_wave: int) -> void:
	_current = null
	FxMoments.wave_start(kit, sim.map, calm)


func _on_wave_cleared(wave: int, _gold: int) -> void:
	_current = null
	var spring := _spring()
	FxMoments.wave_won(kit, spring, sim.monsters.values(), calm)
	screen.flash(Color(1.0, 0.84, 0.42), 0.08 if calm else 0.2)
	_tau_drops(spring + Vector3.UP, 30 + wave * 4, 8)


func _on_lost(_wave: int) -> void:
	_current = null
	FxMoments.defeat(kit, _spring())
	screen.hold(Color(0.2, 0.15, 0.42), 0.75)
	_add_trauma(0.8)


func _spring() -> Vector3:
	var end := sim.map.waypoints[sim.map.waypoints.size() - 1]
	return Vector3(end.x, 0.0, end.y)


## Werte eines Gegners; unbekannte IDs bekommen einen Ersatz.
func _enemy_def(e: EnemyUnit) -> Dictionary:
	var def: Variant = EnemyCatalog.ALL.get(e.id)
	if def != null:
		return def
	return {"size": 0.45, "color": Color("9fb3c8"), "tau": 5, "lives": 1}


func _body(e: EnemyUnit) -> Vector3:
	return Vector3(e.pos.x, float(_enemy_def(e)["size"]), e.pos.y)


func _camera() -> Camera3D:
	return get_viewport().get_camera_3d() if is_inside_tree() else null


func _on_screen(at: Vector3) -> Vector2:
	var camera := _camera()
	if camera != null:
		return camera.unproject_position(at)
	return Vector2(800 + at.x * 40.0, 450 + at.z * 40.0)


func _add_trauma(amount: float) -> void:
	_trauma = minf(_trauma + amount, 1.0)


## Wackeln über den Bildversatz der Kamera; die Kameraposition bleibt unberührt.
func _shake(delta: float, camera: Camera3D) -> void:
	_trauma = maxf(_trauma - delta * 2.4, 0.0)
	if camera == null:
		return
	var strength := shake_strength()
	if strength > 0.0:
		var power := strength * strength * SHAKE_METERS
		camera.h_offset = (sin(_time * 71.0) + sin(_time * 43.0)) * 0.5 * power
		camera.v_offset = (sin(_time * 89.0 + 1.7) + sin(_time * 37.0)) * 0.5 * power
		_shaking = true
	elif _shaking:
		_shaking = false
		camera.h_offset = 0.0
		camera.v_offset = 0.0


func _exit_tree() -> void:
	var camera := _camera()
	if _shaking and camera != null:
		camera.h_offset = 0.0
		camera.v_offset = 0.0
