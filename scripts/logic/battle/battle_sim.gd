class_name BattleSim
extends RefCounted
## Deterministische Kampfsimulation ohne Knoten. Darstellung und Klang hören nur auf die Signale.

signal monster_placed(monster: MonsterUnit)
signal monster_upgraded(monster: MonsterUnit)
signal monster_removed(monster: MonsterUnit)
signal monster_attacked(monster: MonsterUnit, target: EnemyUnit, victims: Array)
signal enemy_spawned(enemy: EnemyUnit)
signal enemy_damaged(enemy: EnemyUnit, amount: float, source: MonsterUnit)
signal enemy_died(enemy: EnemyUnit)
signal enemy_leaked(enemy: EnemyUnit)
signal wave_started(wave: int)
signal wave_cleared(wave: int, gold: int)
signal battle_lost(wave: int)
signal resources_changed

const START_LIVES := 20
const START_TAU := 240
const MAX_BOOST := 3
const BOOST_DAMAGE := 0.6
const SELL_SHARE := 0.6
const SLOW_SECONDS := 1.6
const CHAIN_RADIUS := 2.4

var map: MapData
## id -> {"stage": int, "level": int}
var team: Dictionary
var damage_bonus: float = 1.0
var monsters: Dictionary = {}
var enemies: Array[EnemyUnit] = []
var lives: int = START_LIVES
var tau: int = START_TAU
var wave: int = 0
var waves_cleared: int = 0
var gold_earned: int = 0
var kills: int = 0
var wave_active: bool = false
var lost: bool = false

var _queue: Array = []
var _clock: float = 0.0


func _init(p_map: MapData, p_team: Dictionary, p_damage_bonus: float = 1.0) -> void:
	map = p_map
	team = p_team
	damage_bonus = p_damage_bonus


func is_placed(id: String) -> bool:
	return monsters.values().any(func(m: MonsterUnit) -> bool: return m.id == id)


func can_place(id: String, slot: int) -> bool:
	if lost or not team.has(id) or monsters.has(slot) or slot < 0 or slot >= map.slots.size():
		return false
	return not is_placed(id) and tau >= int(MonsterCatalog.ALL[id]["cost"])


func place(id: String, slot: int) -> MonsterUnit:
	if not can_place(id, slot):
		return null
	var m := MonsterUnit.new()
	m.id = id
	m.stage = int(team[id]["stage"])
	m.level = int(team[id]["level"])
	m.slot = slot
	m.pos = map.slots[slot]
	m.stats = MonsterCatalog.stats(id, m.stage, m.level)
	m.spent = int(m.stats["cost"])
	tau -= m.spent
	monsters[slot] = m
	monster_placed.emit(m)
	resources_changed.emit()
	return m


func upgrade_cost(slot: int) -> int:
	var m: MonsterUnit = monsters.get(slot)
	if m == null or m.boost >= MAX_BOOST:
		return 0
	return int(m.stats["cost"]) * m.boost


func upgrade(slot: int) -> bool:
	var cost := upgrade_cost(slot)
	if cost <= 0 or tau < cost or lost:
		return false
	var m: MonsterUnit = monsters[slot]
	tau -= cost
	m.spent += cost
	m.boost += 1
	monster_upgraded.emit(m)
	resources_changed.emit()
	return true


func sell(slot: int) -> bool:
	var m: MonsterUnit = monsters.get(slot)
	if m == null:
		return false
	monsters.erase(slot)
	tau += int(m.spent * SELL_SHARE)
	monster_removed.emit(m)
	resources_changed.emit()
	return true


func start_wave() -> bool:
	if wave_active or lost:
		return false
	wave += 1
	wave_active = true
	_clock = 0.0
	_queue.clear()
	for g: Array in WaveCatalog.groups(wave):
		for i in int(g[1]):
			_queue.append([float(g[3]) + i * float(g[2]), String(g[0])])
	_queue.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	wave_started.emit(wave)
	return true


func tick(dt: float) -> void:
	if lost or not wave_active:
		return
	_clock += dt
	while not _queue.is_empty() and float(_queue[0][0]) <= _clock:
		_spawn(String(_queue.pop_front()[1]))
	_move_enemies(dt)
	if lost:
		return
	_attack(dt)
	if _queue.is_empty() and enemies.is_empty():
		_clear_wave()


func _spawn(id: String) -> void:
	var def: Dictionary = EnemyCatalog.ALL[id]
	var e := EnemyUnit.new()
	e.id = id
	e.max_hp = float(def["hp"]) * WaveCatalog.hp_factor(wave)
	e.hp = e.max_hp
	e.speed = float(def["speed"])
	e.armor = float(def["armor"])
	e.pos = map.position_at(0.0)
	enemies.append(e)
	enemy_spawned.emit(e)


func _move_enemies(dt: float) -> void:
	var end := map.length()
	for e: EnemyUnit in enemies.duplicate():
		e.slow_left = maxf(e.slow_left - dt, 0.0)
		var factor := 1.0 - e.slow if e.slow_left > 0.0 else 1.0
		e.distance += e.speed * factor * dt
		e.pos = map.position_at(e.distance)
		if e.distance >= end:
			e.alive = false
			enemies.erase(e)
			lives = maxi(lives - int(EnemyCatalog.ALL[e.id]["lives"]), 0)
			enemy_leaked.emit(e)
			resources_changed.emit()
			if lives == 0:
				lost = true
				wave_active = false
				battle_lost.emit(wave)
				return


func _aura_bonus(target: MonsterUnit) -> float:
	var best := 0.0
	for m: MonsterUnit in monsters.values():
		var aura := float(m.stats["aura"]) * m.stage
		if m != target and aura > best and m.pos.distance_to(target.pos) <= float(m.stats["range"]):
			best = aura
	return 1.0 + best


func _attack(dt: float) -> void:
	for m: MonsterUnit in monsters.values():
		m.cooldown = maxf(m.cooldown - dt, 0.0)
		if m.cooldown > 0.0:
			continue
		var target := _pick_target(m)
		if target == null:
			continue
		m.cooldown = float(m.stats["interval"])
		var victims: Array = _victims(m, target)
		monster_attacked.emit(m, target, victims)
		var damage := float(m.stats["damage"]) * (1.0 + BOOST_DAMAGE * (m.boost - 1)) * damage_bonus * _aura_bonus(m)
		for e: EnemyUnit in victims:
			_damage(e, damage, m)


func _pick_target(m: MonsterUnit) -> EnemyUnit:
	var best: EnemyUnit = null
	for e in enemies:
		if e.pos.distance_to(m.pos) <= float(m.stats["range"]) and (best == null or e.distance > best.distance):
			best = e
	return best


func _victims(m: MonsterUnit, target: EnemyUnit) -> Array:
	var out: Array = [target]
	var splash := float(m.stats["splash"])
	if splash > 0.0:
		for e in enemies:
			if e != target and e.pos.distance_to(target.pos) <= splash:
				out.append(e)
	var chain := int(m.stats["chain"])
	if chain > 0:
		var last := target
		for i in chain - 1 + m.stage:
			var next: EnemyUnit = null
			for e in enemies:
				if not out.has(e) and e.pos.distance_to(last.pos) <= CHAIN_RADIUS:
					next = e
					break
			if next == null:
				break
			out.append(next)
			last = next
	return out


func _damage(e: EnemyUnit, amount: float, source: MonsterUnit) -> void:
	if not e.alive:
		return
	var dealt := maxf(amount - e.armor, amount * 0.15)
	e.hp -= dealt
	if float(source.stats["slow"]) > 0.0:
		e.slow = float(source.stats["slow"])
		e.slow_left = SLOW_SECONDS
	enemy_damaged.emit(e, dealt, source)
	if e.hp <= 0.0:
		e.alive = false
		enemies.erase(e)
		kills += 1
		tau += int(EnemyCatalog.ALL[e.id]["tau"])
		enemy_died.emit(e)
		resources_changed.emit()


func _clear_wave() -> void:
	wave_active = false
	waves_cleared = wave
	var gold := 20 + wave * 8
	gold_earned += gold
	tau += 30 + wave * 4
	wave_cleared.emit(wave, gold)
	resources_changed.emit()
