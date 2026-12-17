extends RefCounted
## Einfache Aufstell-Strategie für den Balance-Läufer und die Balance-Tests.
## Sie setzt das Team auf die Plätze mit dem meisten Weg in Reichweite, stärkt, sobald Tau da ist,
## stärkt zur Not die Quelle und ruft auf Wunsch die nächste Welle früher.

enum Style { NOTHING, CLUMSY, SENSIBLE, EAGER, CASUAL }

const DT := 1.0 / 60.0
## So oft schaut der gedachte Spieler hin, in Sekunden.
const ACT_EVERY := 0.25
## Reihenfolge beim Aufstellen: erst Schaden, dann Unterstützung.
const ORDER: Array[String] = [
	"glutfunk", "flammling", "leuchtling", "moosling", "pilzling", "wolkling",
	"zirpel", "kristalling", "perling", "kiesling", "troepfling", "pusteling",
]


## Spielt bis zur Niederlage oder bis max_wave besiegt ist. Liefert Kennzahlen.
static func play(sim: BattleSim, style: Style, max_wave: int = 10, dt: float = DT) -> Dictionary:
	var lives_after: Array[int] = []
	var steps := 0
	var counted := 0
	var every := maxi(roundi(ACT_EVERY / dt), 1)
	var limit := int(7200.0 / dt)
	while not sim.lost and sim.waves_cleared < max_wave and steps < limit:
		if steps % every == 0:
			act(sim, style, max_wave)
		if not sim.wave_active:
			sim.start_wave()
		sim.tick(dt)
		steps += 1
		while counted < sim.waves_cleared:
			lives_after.append(sim.lives)
			counted += 1
	return {
		"cleared": sim.waves_cleared, "lost": sim.lost, "lives": sim.lives, "kills": sim.kills,
		"gold": sim.gold_earned, "seconds": int(steps * dt), "lives_after": lives_after,
	}


static func act(sim: BattleSim, style: Style, max_wave: int = 10) -> void:
	if style == Style.NOTHING:
		return
	var waiting := false
	var plan: Array = ORDER.duplicate()
	for id: String in sim.team:
		if not plan.has(id):
			plan.append(id)
	for id: String in plan:
		if not sim.team.has(id) or sim.is_placed(id):
			continue
		var slot := casual_slot(sim, id) if style == Style.CASUAL else best_slot(sim, id, style == Style.CLUMSY)
		if slot >= 0 and sim.place(id, slot) == null:
			waiting = true
	if style == Style.CLUMSY:
		return
	if style == Style.CASUAL:
		if not waiting:
			_upgrade_cheapest(sim)
		return
	if not waiting:
		_upgrade(sim)
	_aim(sim)
	if sim.lives <= 10 and sim.mend_cost() > 0:
		sim.mend()
	if style == Style.EAGER and sim.can_call_early() and sim.wave < max_wave and sim.enemies.size() <= 4:
		sim.start_wave()


## Freier Platz mit dem meisten Weg in Reichweite, für die Unterstützung der mit den meisten Nachbarn.
static func best_slot(sim: BattleSim, id: String, worst: bool = false) -> int:
	var reach := float(MonsterCatalog.stats(id, int(sim.team[id]["stage"]), 1)["range"])
	var support := float(MonsterCatalog.ALL[id]["aura"]) > 0.0
	var best := -1
	var best_score := 0.0
	for slot in sim.map.slots.size():
		if sim.monsters.has(slot) or sim.is_rubble(slot):
			continue
		var score := sim.map.coverage(slot, reach)
		if support:
			score += 100.0 * sim.monsters_within(sim.map.slots[slot], reach).size()
		if worst:
			score = -score
		if best < 0 or score > best_score:
			best = slot
			best_score = score
	return best


## Gelegenheitsspieler: irgendein ordentlicher Platz (mittlerer nach Weg in Reichweite).
static func casual_slot(sim: BattleSim, id: String) -> int:
	var reach := float(MonsterCatalog.stats(id, int(sim.team[id]["stage"]), 1)["range"])
	var free: Array = []
	for slot in sim.map.slots.size():
		if not sim.monsters.has(slot) and not sim.is_rubble(slot):
			free.append([sim.map.coverage(slot, reach), slot])
	if free.is_empty():
		return -1
	free.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return free[free.size() / 3][1]


static func _upgrade_cheapest(sim: BattleSim) -> void:
	var best := -1
	for slot: int in sim.monsters:
		var cost := sim.upgrade_cost(slot)
		if cost > 0 and cost <= sim.tau and (best < 0 or cost < sim.upgrade_cost(best)):
			best = slot
	if best >= 0:
		sim.upgrade(best)


## Steht der Nebelfürst auf dem Feld, halten die Einzelziel-Monster auf den Stärksten.
static func _aim(sim: BattleSim) -> void:
	var boss := sim.enemies.any(func(e: EnemyUnit) -> bool: return e.is_boss())
	for slot: int in sim.monsters:
		var m: MonsterUnit = sim.monsters[slot]
		if float(m.stats["splash"]) > 0.0 or int(m.stats["chain"]) > 0 or int(m.stats.get("volley", 0)) > 0:
			continue
		var wanted := MonsterUnit.Priority.STRONG if boss else MonsterUnit.Priority.FIRST
		if m.priority != wanted:
			sim.set_priority(slot, wanted)


## Stärkt das bezahlbare Monster, bei dem der Tau den meisten zusätzlichen Schaden bringt.
static func _upgrade(sim: BattleSim) -> void:
	var best := -1
	var best_value := 0.0
	for slot: int in sim.monsters:
		var cost := sim.upgrade_cost(slot)
		if cost <= 0 or cost > sim.tau:
			continue
		var m: MonsterUnit = sim.monsters[slot]
		var value := float(m.stats["damage"]) / float(m.stats["interval"]) / cost
		if value > best_value:
			best = slot
			best_value = value
	if best >= 0:
		sim.upgrade(best)
