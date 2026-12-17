class_name HeroTactics
extends RefCounted
## Die Windschneise bleibt innerhalb der Schussweite. Bei deckungsgleichen
## Positionen gibt es keine Richtung und damit nur das gewählte Ziel.


static func lane(sim: BattleSim, m: MonsterUnit, target: EnemyUnit, width: float) -> Array:
	var axis := m.pos.direction_to(target.pos)
	var victims: Array = [target]
	if axis.is_zero_approx():
		return victims
	for e: EnemyUnit in sim.enemies_within(m.pos, sim.monster_range(m)):
		var delta := e.pos - m.pos
		if e != target and delta.dot(axis) >= 0.0 and absf(delta.cross(axis)) <= width:
			victims.append(e)
	return victims


## Der Glockenschlag hilft dem Verbündeten mit der längsten Restzeit.
static func chime(sim: BattleSim, m: MonsterUnit) -> void:
	var chosen: MonsterUnit
	for ally: MonsterUnit in sim.monsters_within(m.pos, sim.monster_range(m)):
		if ally == m or ally.ability_left <= 0.0:
			continue
		if chosen == null or ally.ability_left > chosen.ability_left:
			chosen = ally
	if chosen != null:
		rewind(sim, chosen, 1.0)


static func rewind(sim: BattleSim, ally: MonsterUnit, seconds: float) -> void:
	if ally.ability_left <= 0.0:
		return
	ally.ability_left = maxf(ally.ability_left - seconds, 0.0)
	if ally.ability_left == 0.0:
		sim.ability_ready.emit(ally)
