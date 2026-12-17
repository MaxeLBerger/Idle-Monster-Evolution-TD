class_name FxView
extends Node3D
## Geschosse, Fähigkeiten, Treffer, Zahlen, Zustände, Quelle und Wellen. Hört nur auf die
## Signale der Simulation und liest ihren Zustand, schreibt nie.
## Die Simulation rechnet den Schaden sofort; alles Sichtbare dazu wartet, bis das Geschoss
## oder die Fähigkeit ankommt. Verpuffen, Lebensbalken und Treffer-Blitzen macht die Figur.

## Ein Tautropfen ist an der Anzeige angekommen (für Puls und Klang).
signal tau_arrived(amount: int)

## Ab diesem Lebensanteil je Treffer wird die Zahl groß.
const BIG_HIT := 0.3
const SHAKE_METERS := 0.22
## Höchstens alle so viele Sekunden ein Wölkchen am Nebeleingang.
const SPAWN_PUFF_GAP := 0.12
## Zahlenfarben, die nicht vom Element abhängen.
const BURN_NUMBER := Color("ff9440")
const SHIELD_NUMBER := Color("cdeaff")
const HEAL_NUMBER := Color("9dff8a")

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
## Wie viele Schussobjekte je angelegt wurden (für Tests des Vorrats).
var shots_created: int = 0

var _shots: Array[FxShot] = []
var _free: Array[FxShot] = []
## Angriff oder Fähigkeit, deren Treffer gerade gemeldet werden.
var _current: FxShot
var _time: float = 0.0
var _trauma: float = 0.0
var _shaking: bool = false
var _spawn_gap: float = 0.0
var _spring_at: Vector3
var _gate_at: Vector3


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
	_find_places(sim.map)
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
	sim.wave_called_early.connect(_on_called_early)
	sim.campaign_cleared.connect(_on_campaign_cleared)
	sim.battle_lost.connect(_on_lost)
	sim.ability_ready.connect(func(m: MonsterUnit) -> void: FxEvents.ability_ready(kit, m))
	sim.ability_used.connect(_on_ability)
	sim.status_applied.connect(_on_status)
	sim.shield_broken.connect(func(e: EnemyUnit) -> void: FxEvents.shield_broken(kit, e))
	sim.shield_restored.connect(func(e: EnemyUnit) -> void: FxEvents.shield_restored(kit, e))
	sim.enemy_healed.connect(_on_healed)
	sim.enemy_split.connect(func(parent: EnemyUnit, children: Array) -> void: FxEvents.split(kit, parent, children))
	sim.enemy_dashed.connect(func(e: EnemyUnit, _seconds: float) -> void: FxEvents.dashed(kit, e))
	sim.guardian_cast.connect(_guardian_cast)
	sim.guardian_interrupted.connect(_guardian_break)
	sim.boss_phase_changed.connect(_on_boss_phase)
	sim.boss_summoned.connect(func(boss: EnemyUnit, minions: Array) -> void: FxEvents.summoned(kit, minions, FxGuardians.tint(boss)))
	sim.boss_breath.connect(_on_breath)
	sim.life_restored.connect(_on_life_restored)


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
	if sim != null:
		FxStates.draw(kit, sim, _time, calm)
	kit.commit()
	numbers.step(dt, basis)
	screen.step(delta)
	_shake(delta, camera)


func _step_shots(delta: float) -> void:
	var i := 0
	while i < _shots.size():
		var shot := _shots[i]
		shot.age += delta
		var lightning := not shot.silent and shot.style.element == "sturm"
		if not shot.landed:
			if shot.silent:
				if shot.age >= shot.flight:
					_land(shot)
			else:
				# Das Ziel läuft weiter; nach dessen Ende steht sein Ort still.
				shot.end = _body(shot.target)
				if lightning or shot.age >= shot.flight:
					_land(shot)
				else:
					FxAttacks.fly(kit, shot, delta * maxf(tempo, 1.0))
		if lightning and shot.age < shot.linger:
			FxAttacks.lightning(kit, shot)
		if shot.landed and shot.age >= shot.linger:
			_shots.remove_at(i)
			shot.reset()
			_free.append(shot)
			continue
		i += 1


func _land(shot: FxShot) -> void:
	shot.landed = true
	if not shot.silent:
		FxAttacks.impact(kit, shot)
	var killed := false
	for hit: Array in shot.hits:
		var e: EnemyUnit = hit[0]
		_show_number(e, hit[1], hit[3], hit[2])
		if hit[2]:
			_vanish(e)
			killed = true
	shot.hits.clear()
	if shot.shake > 0.0:
		_add_trauma(shot.shake)
	elif killed and shot.style.element == "stein" and shot.stage >= 3:
		_add_trauma(0.25)


## Aussehen der Zahl: [Farbe, groß, Maßstab]. Wird beim Treffer festgehalten, weil die
## Angaben am Gegner beim nächsten Treffer überschrieben werden.
func _look(e: EnemyUnit, amount: float, style: FxStyle) -> Array:
	if e.last_kind == "brand":
		return [BURN_NUMBER, false, 0.62]
	var big := e.last_kind == "faehigkeit" or amount >= e.max_hp * BIG_HIT
	if e.last_absorbed > 0.0 and e.last_absorbed >= amount - 0.01:
		return [SHIELD_NUMBER, big, 0.85]
	if e.last_effect > 0:
		return [style.number.lightened(0.15), true, 1.0]
	if e.last_effect < 0:
		return [style.number.lerp(Color(0.72, 0.72, 0.78), 0.7), false, 0.76]
	return [style.number, big, 1.0]


func _show_number(e: EnemyUnit, amount: float, look: Array, lethal: bool) -> void:
	var at := Vector3(e.pos.x, FxSizes.enemy(e.id).y + 0.25, e.pos.y)
	numbers.add(e, at, amount, look[0], look[1] or (lethal and e.last_kind != "brand"), look[2])


## Tautropfen und ein Zeichen am Boden; das Verpuffen macht die Figur.
func _vanish(e: EnemyUnit) -> void:
	var size := FxSizes.enemy(e.id)
	var color: Color = EnemyCatalog.ALL.get(e.id, {}).get("color", Color("9fb3c8"))
	var at := _body(e)
	if e.is_boss():
		FxMoments.boss_vanished(kit, at, size.z, color)
		_add_trauma(0.7)
		screen.flash(Color(1.0, 0.92, 0.75), 0.12 if calm else 0.34)
	else:
		FxMoments.vanished(kit, at, size.z, color)
	_tau_drops(at, e.tau, clampi(1 + e.tau / 7, 1, 10))


func _tau_drops(at: Vector3, total: int, count: int) -> void:
	if total <= 0:
		return
	var from := _on_screen(at)
	var n := clampi(count, 1, total)
	for i in n:
		var share := total / n + (1 if i < total % n else 0)
		var spread := Vector2(kit.rand(-90.0, 90.0), kit.rand(-120.0, 10.0))
		screen.drop(from, share, i * 0.05, spread, 1.0 if share < 8 else 1.25)


func _new_shot() -> FxShot:
	var shot: FxShot
	if _free.is_empty():
		shot = FxShot.new()
		shots_created += 1
	else:
		shot = _free.pop_back()
	_shots.append(shot)
	_current = shot
	return shot


func _on_placed(m: MonsterUnit) -> void:
	FxMoments.placed(kit, m)


func _on_upgraded(m: MonsterUnit) -> void:
	FxMoments.upgraded(kit, m)


func _on_removed(m: MonsterUnit) -> void:
	FxMoments.recalled(kit, m)
	var back := int(m.spent * BattleSim.SELL_SHARE)
	_tau_drops(Vector3(m.pos.x, 0.8, m.pos.y), back, clampi(back / 12, 1, 12))


func _on_attack(m: MonsterUnit, target: EnemyUnit, victims: Array) -> void:
	var shot := _new_shot()
	shot.style = FxStyle.of_monster(m)
	shot.monster = m
	shot.target = target
	if m.id == "segling":
		shot.reach = sim.monster_range(m)
	shot.stage = clampi(m.stage, 1, 3)
	shot.splash = float(m.stats.get("splash", 0.0))
	shot.charged = m.attack_count > 0 and m.attack_count % (4 if m.id == "wogling" else 3) == 0
	if m.id == "russling" and shot.charged:
		shot.splash = 1.1 + m.stage * 0.23
	var size := FxSizes.monster(m.id, m.stage)
	var toward := Vector3(target.pos.x - m.pos.x, 0.0, target.pos.y - m.pos.y).normalized()
	shot.origin = Vector3(m.pos.x, size.x, m.pos.y) + toward * size.z * 0.8
	shot.at = shot.origin
	shot.end = _body(target)
	shot.seed_value = kit.rng.randf() * TAU
	shot.flight = shot.style.flight / maxf(tempo, 1.0)
	shot.linger = shot.flight
	for e: EnemyUnit in victims:
		shot.victims.append(e)
	FxAttacks.muzzle(kit, shot)
	if shot.style.element == "sturm":
		shot.linger = maxf(0.24 / sqrt(maxf(tempo, 1.0)), 0.1)
		FxAttacks.lightning_start(kit, shot)


func _on_ability(m: MonsterUnit, ability: String, at: Vector2, targets: Array) -> void:
	var shot := _new_shot()
	shot.silent = true
	shot.style = FxStyle.of_monster(m)
	shot.monster = m
	shot.stage = clampi(m.stage, 1, 3)
	shot.flight = float(FxAbilities.IMPACT.get(ability, 0.2)) / sqrt(maxf(tempo, 1.0))
	shot.linger = shot.flight
	shot.shake = float(FxAbilities.SHAKE.get(ability, 0.0))
	FxAbilities.cast(kit, ability, m, at, targets)
	screen.flash(shot.style.core, 0.05 if calm else 0.14)


func _on_spawned(e: EnemyUnit) -> void:
	# Diener und Fetzen erscheinen mitten auf dem Weg, die haben eigene Zeichen.
	if _spawn_gap > 0.0 or e.distance > 0.1:
		return
	_spawn_gap = SPAWN_PUFF_GAP
	var color: Color = EnemyCatalog.ALL.get(e.id, {}).get("color", Color("9fb3c8"))
	FxMoments.spawned(kit, Vector3(e.pos.x, 0.0, e.pos.y), FxSizes.enemy(e.id).z, color)


func _on_damaged(e: EnemyUnit, amount: float, source: MonsterUnit) -> void:
	var look := _look(e, amount, FxStyle.of_monster(source))
	var from_ability := e.last_kind == "faehigkeit"
	if e.last_kind != "brand" and _current != null and _current.monster == source \
			and _current.silent == from_ability and not _current.landed:
		_current.hits.append([e, amount, false, look])
		return
	_show_number(e, amount, look, e.hp <= 0.0)


func _on_died(e: EnemyUnit) -> void:
	if _current != null and e.last_kind != "brand":
		for hit: Array in _current.hits:
			if hit[0] == e:
				hit[2] = true
				return
	_vanish(e)


func _on_status(e: EnemyUnit, status: String, _seconds: float) -> void:
	var foot := Vector3(e.pos.x, 0.0, e.pos.y)
	var radius := FxSizes.enemy(e.id).z
	match status:
		"panzerbruch":
			kit.debris(kit.rock, _body(e), 4, 2.6, 0.2, Color("c9b08a"), 11.0, 0.6)
		"rueckstoss":
			kit.ring_out(foot, 0.2, radius * 2.4, 0.3, Color(0.6, 0.88, 1.0, 0.8), 0.0, true)


func _on_healed(e: EnemyUnit, amount: float, healer: EnemyUnit) -> void:
	FxEvents.healed(kit, e, healer)
	var at := Vector3(e.pos.x, FxSizes.enemy(e.id).y + 0.2, e.pos.y)
	numbers.add(e, at, amount, HEAL_NUMBER, false, 0.7, true)


func _guardian_cast(boss: EnemyUnit, targets: PackedVector2Array) -> void:
	FxGuardians.release(kit, boss, targets, sim)
	if boss.id in ["gischtkoloss", "aschefuerst", "nebelfuerst_erwacht"]:
		_add_trauma(0.35)


func _guardian_break(boss: EnemyUnit) -> void:
	var at := FxGuardians.point(boss.pos, 1.48)
	kit.ring_out(at, 2.4, 0.1, 0.44, Color("a6ffda"))
	kit.burst(at, 14, 3.2, Color("a6ffda"))


func _on_boss_phase(boss: EnemyUnit, _phase: int) -> void:
	FxEvents.boss_phase(kit, boss)
	screen.flash(FxGuardians.tint(boss), 0.11 if calm else 0.31)
	_add_trauma(0.7)


func _on_breath(boss: EnemyUnit, monsters: Array, _seconds: float) -> void:
	FxEvents.breath(kit, boss, monsters)
	screen.flash(FxGuardians.tint(boss), 0.09 if calm else 0.21)
	_add_trauma(0.35)


func _on_leaked(e: EnemyUnit) -> void:
	_current = null
	var weight: int = EnemyCatalog.ALL.get(e.id, {}).get("lives", 1)
	FxMoments.spring_hit(kit, _spring_at, weight)
	screen.flash(Color(0.92, 0.04, 0.24), (0.2 if calm else 0.45) + weight * 0.02)
	_add_trauma(0.35 + weight * 0.06)


func _on_life_restored(_amount: int) -> void:
	FxEvents.life_restored(kit, _spring_at)


func _on_wave_started(_wave: int) -> void:
	_current = null
	FxMoments.wave_start(kit, sim.map, _gate_at, calm)


func _on_called_early(_wave: int, bonus: int) -> void:
	_tau_drops(_gate_at + Vector3.UP, bonus, 6)


func _on_wave_cleared(wave: int, _gold: int) -> void:
	_current = null
	FxMoments.wave_won(kit, _spring_at, sim.monsters.values(), calm)
	screen.flash(Color(1.0, 0.84, 0.42), 0.08 if calm else 0.2)
	_tau_drops(_spring_at + Vector3.UP, 30 + wave * 4, 8)


func _on_campaign_cleared(_wave: int) -> void:
	FxEvents.campaign_won(kit, sim.map.bounds)
	screen.flash(Color(1.0, 0.84, 0.42), 0.14 if calm else 0.36)


func _on_lost(_wave: int) -> void:
	_current = null
	FxMoments.defeat(kit, _spring_at)
	screen.hold(Color(0.2, 0.15, 0.42), 0.75)
	_add_trauma(0.8)


## Quelle und Nebeltor liegen ein Stück jenseits der Wegenden, wie das Tal sie baut.
func _find_places(map: MapData) -> void:
	var points := map.waypoints
	var count := points.size()
	var out := (points[count - 1] - points[count - 2]).normalized()
	var end := points[count - 1] + out * ValleyLayout.SPRING_OFFSET
	_spring_at = Vector3(end.x, 0.0, end.y)
	var into := (points[1] - points[0]).normalized()
	var start := points[0] - into * ValleyLayout.GATE_OFFSET
	_gate_at = Vector3(start.x, 0.0, start.y)


func _body(e: EnemyUnit) -> Vector3:
	return Vector3(e.pos.x, FxSizes.enemy(e.id).x, e.pos.y)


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
