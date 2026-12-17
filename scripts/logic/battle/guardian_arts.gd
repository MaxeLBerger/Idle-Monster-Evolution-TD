class_name GuardianArts
extends RefCounted
## Die Vorwarnung läuft in Spielzeit. Das Ziel bleibt bis zur Auslösung fest.
## Der Zauber gehört dem Gegner. Er verschwindet mit ihm und überlebt Phasenwechsel.

const CHARGE := 1.8
const RULES := {
	"nebelhirsch": {"hint": "Sonnenlauf! Betäubung bricht ihn ab, Wurzeln halten ihn auf.", "period": 10.5, "radius": 2.3},
	"gischtkoloss": {"hint": "Quellflut! Sie spült Verlangsamung fort.", "period": 11.0, "radius": 4.2},
	"schleierkoenigin": {"hint": "Mondseide! Markiere ihr Gefolge vor dem Schild.", "period": 10.0, "radius": 5.2},
	"aschefuerst": {"hint": "Schmiedeschlag! Nutze die Fähigkeit am Ziel.", "period": 11.5, "radius": 1.65},
	"nebelfuerst_erwacht": {"hint": "Sternensog! Die Vorhut jedes Tors wird schneller.", "period": 10.5, "radius": 2.7},
	"nebelfuerst": {"hint": "Nebelwall! Licht durchdringt den Schleier.", "period": 12.0, "radius": 2.8},
}


static func tick(sim: BattleSim, boss: EnemyUnit, dt: float) -> void:
	var rule: Dictionary = RULES[boss.id]
	if boss.cast_left <= 0.0:
		boss.cast_wait -= dt
		if boss.cast_wait > 0.0:
			return
		boss.cast_target = boss.pos
		if boss.id == "aschefuerst":
			# Ein sichtbares Ziel, das vor dem Einschlag noch selbst zaubern kann.
			var victim: MonsterUnit
			for m: MonsterUnit in sim.monsters_within(boss.pos, 7.0):
				if victim == null or m.boost > victim.boost or (m.boost == victim.boost and m.slot < victim.slot):
					victim = m
			if victim == null:
				boss.cast_wait = 0.45
				return
			boss.cast_target = victim.pos
		boss.cast_left = CHARGE
		sim.guardian_warning.emit(boss)
		return
	boss.cast_left = maxf(0.0, boss.cast_left - dt)
	if boss.cast_left > 0.0:
		return
	boss.cast_wait = float(rule.period) - CHARGE
	var radius := float(rule.radius)
	var targets := PackedVector2Array()
	match boss.id:
		"nebelhirsch":
			boss.rush_left = 1.65
			targets.append(boss.pos)
		"gischtkoloss":
			for e: EnemyUnit in sim.enemies_within(boss.cast_target, radius):
				if not e.alive or e.exposed > 0.0:
					continue
				e.slow_left = 0.0
				e.push_left = 0.0
				e.frost_stacks = 0
				targets.append(e.pos)
		"schleierkoenigin":
			for e: EnemyUnit in sim.enemies_within(boss.cast_target, radius):
				if not e.alive or e.is_boss() or e.mark_left > 0.0 or e.shield > 0.0:
					continue
				e.shield = 0.16 * e.max_hp
				e.max_shield = maxf(e.max_shield, e.shield)
				sim.shield_restored.emit(e)
				targets.append(e.pos)
		"aschefuerst":
			for m: MonsterUnit in sim.monsters_within(boss.cast_target, radius):
				m.daze_left = maxf(m.daze_left, 1.3)
				targets.append(m.pos)
		"nebelfuerst_erwacht":
			# Die vorderste Begleitung auf jedem aktiven Weg erhält Rückenwind.
			for i in sim.active_paths(boss.wave):
				var leader: EnemyUnit
				for e: EnemyUnit in sim.enemies:
					if e.alive and not e.is_boss() and e.path_index == i and (leader == null or e.distance > leader.distance):
						leader = e
				if leader != null:
					leader.rush_left = 2.25
					targets.append(leader.pos)
		"nebelfuerst":
			boss.veil_left = 2.6
			targets.append(boss.pos)
	sim.guardian_cast.emit(boss, targets)
