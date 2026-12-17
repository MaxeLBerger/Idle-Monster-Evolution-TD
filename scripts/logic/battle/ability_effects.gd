class_name AbilityEffects
extends RefCounted
## Wirkung der Fähigkeiten aus AbilityCatalog auf eine laufende Simulation.


## Von selbst lösen Monster erst aus, wenn so viele Angriffe an Leben in der Wirkung stehen.
const AUTO_WORTH := 3.0


## Löst die Fähigkeit aus. false, wenn es nichts zu treffen gibt oder (auto) noch nicht lohnt.
static func cast(sim: BattleSim, m: MonsterUnit, auto: bool = false) -> bool:
	var rule: Dictionary = AbilityCatalog.ALL[m.ability]
	var reach := float(m.stats["range"])
	var target := sim.pick_target(m)
	if target == null:
		return false
	var at := m.pos
	var targets: Array = sim.enemies_within(m.pos, reach)
	match String(rule["kind"]):
		"wurzel", "wirbel", "sporen":
			at = target.pos
			targets = sim.enemies_within(at, float(rule["radius"]))
		"linie":
			# Die Windbahn reicht auch hinter dem ersten Ziel bis an den Rand.
			at = m.pos + m.pos.direction_to(target.pos) * sim.monster_range(m)
			targets = HeroTactics.lane(sim, m, target, float(rule.width))
		"glut":
			at = target.pos
			targets = [target]
		"blitz":
			at = target.pos
			targets.sort_custom(func(a: EnemyUnit, b: EnemyUnit) -> bool: return a.hp + a.shield > b.hp + b.shield)
			targets = targets.slice(0, int(rule["targets"]))
		"segen":
			targets = sim.monsters_within(m.pos, reach)
	if auto and not _worthwhile(sim, m, sim.enemies_within(m.pos, reach) if rule["kind"] == "segen" else targets):
		return false
	sim.ability_used.emit(m, m.ability, at, targets)
	if String(rule["kind"]) == "segen":
		_bless(sim, m, rule, targets)
		return true
	if rule.get("prime", false):
		m.attack_count += 2 - m.attack_count % 3
	var damage := sim.attack_damage(m)
	for e: EnemyUnit in targets:
		if rule.get("breaks_shield", false):
			sim.strip_shield(e)
		if rule.has("armor_break"):
			sim.break_armor(e, float(rule["armor_break"]))
		sim.damage_enemy(e, damage * float(rule["damage"]), m, "faehigkeit")
		if not e.alive:
			continue
		if rule.has("stun"):
			sim.stun_enemy(e, float(rule["stun"]), "wurzel" if rule["kind"] == "wurzel" else "betaeubt")
		if rule.has("burn"):
			sim.burn_enemy(e, damage * float(rule["burn"]), float(rule["burn_seconds"]), m)
		if rule.has("push"):
			sim.push_enemy(e, float(rule["push"]))
		if rule.has("slow"):
			sim.slow_enemy(e, float(rule["slow"]), float(rule["slow_seconds"]))
		if rule.has("mark"):
			sim.mark_enemy(e, float(rule["mark"]), float(rule.get("mark_seconds", 4.0)))
	if rule.has("ally_haste"):
		var seconds := float(rule.get("ally_seconds", 4.0))
		for ally: MonsterUnit in sim.monsters_within(m.pos, reach):
			ally.haste = maxf(float(rule["ally_haste"]), ally.haste if ally.haste_left > 0.0 else 0.0)
			ally.haste_left = maxf(ally.haste_left, seconds)
	if rule.has("heal_lives"):
		sim.restore_life_once_per_wave(int(rule["heal_lives"]))
	return true


static func _worthwhile(sim: BattleSim, m: MonsterUnit, targets: Array) -> bool:
	var total := 0.0
	for e: EnemyUnit in targets:
		if e.is_boss():
			return true
		total += e.hp + e.shield
	return total >= sim.attack_damage(m) * AUTO_WORTH


static func _bless(sim: BattleSim, m: MonsterUnit, rule: Dictionary, allies: Array) -> void:
	for ally: MonsterUnit in allies:
		ally.haste = maxf(float(rule["haste"]), ally.haste if ally.haste_left > 0.0 else 0.0)
		ally.haste_left = maxf(ally.haste_left, float(rule["seconds"]))
		if rule.get("cleanse", false):
			ally.daze_left = 0.0
		if rule.has("rewind") and ally != m:
			HeroTactics.rewind(sim, ally, float(rule.rewind))
	if rule.has("mark"):
		for e: EnemyUnit in sim.enemies_within(m.pos, float(m.stats["range"])):
			sim.mark_enemy(e, float(rule["mark"]), float(rule["seconds"]))
	if rule.has("heal_lives"):
		sim.restore_life_once_per_wave(int(rule["heal_lives"]))
