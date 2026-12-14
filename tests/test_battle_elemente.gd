extends TestCase
## Elemente, Panzer, Schild und Zielwahl.

const AT := 16.5


func _arena(team: Dictionary) -> BattleSim:
	var sim := BattleSim.new(MapData.new(), team)
	sim.tau = 10000
	sim.wave = 1
	sim.wave_active = true
	sim.open_waves.append(1)
	return sim


func _one(stage: int = 1) -> Dictionary:
	return {"glutfunk": {"stage": stage, "level": 1}}


func test_staerke_und_schwaeche_wirken_vor_dem_panzer() -> void:
	var sim := _arena(_one())
	var m := sim.place("glutfunk", 2)
	var weak := sim._spawn("panzer", 1, AT)
	var resist := sim._spawn("irrlicht", 1, AT)
	sim.damage_enemy(weak, 20.0, m)
	eq(weak.last_effect, 1, "anfällig")
	eq(weak.max_hp - weak.hp, 20.0 * 1.5 - 5.0, "Schaden gegen Panzer")
	sim.damage_enemy(resist, 20.0, m)
	eq(resist.last_effect, -1, "widersteht")
	ok(is_equal_approx(resist.max_hp - resist.hp, 20.0 * 0.6), "gedämpfter Schaden")


func test_schild_faengt_ab_und_waechst_nach() -> void:
	var sim := _arena(_one())
	var m := sim.place("glutfunk", 2)
	var e := sim._spawn("schildwicht", 1, AT)
	var broken := [0]
	sim.shield_broken.connect(func(_e: EnemyUnit) -> void: broken[0] += 1)
	sim.damage_enemy(e, 20.0, m)
	eq(e.hp, e.max_hp, "Leben unberührt")
	eq(e.shield, e.max_shield - 20.0, "Schild")
	sim.damage_enemy(e, 60.0, m)
	eq(broken[0], 1, "Schild bricht einmal")
	eq(e.max_hp - e.hp, 60.0 - (e.max_shield - 20.0), "Rest geht durch")
	sim.sell(2)
	for i in int((BattleSim.SHIELD_PAUSE + 0.5) * 60.0):
		sim.tick(1.0 / 60.0)
	ok(e.shield > 0.0, "Schild wächst nach der Ruhepause")


func test_zielprioritaeten() -> void:
	var sim := _arena(_one())
	var m := sim.place("glutfunk", 2)
	var back := sim._spawn("klotz", 1, AT - 1.0)
	var front := sim._spawn("nebling", 1, AT + 1.0)
	var fast := sim._spawn("huscher", 1, AT)
	var wanted: Dictionary = {
		MonsterUnit.Priority.FIRST: front, MonsterUnit.Priority.LAST: back, MonsterUnit.Priority.STRONG: back,
		MonsterUnit.Priority.WEAK: fast, MonsterUnit.Priority.FAST: fast,
	}
	for priority: MonsterUnit.Priority in wanted:
		sim.set_priority(2, priority)
		ok(sim.pick_target(m) == wanted[priority], "Priorität " + MonsterUnit.PRIORITY_NAMES[priority])
	sim.set_priority(2, MonsterUnit.Priority.VULNERABLE)
	var bark := sim._spawn("panzer", 1, AT - 2.0)
	ok(sim.pick_target(m) == bark, "anfälligstes Ziel für Feuer")
	sim.cycle_priority(2)
	eq(m.priority, MonsterUnit.Priority.FIRST, "Durchschalten beginnt wieder vorn")


func test_brand_ignoriert_panzer() -> void:
	var sim := _arena(_one())
	var m := sim.place("glutfunk", 2)
	var e := sim._spawn("panzer", 1, AT)
	sim.sell(2)
	sim.burn_enemy(e, 4.0, 2.0, m)
	for i in 150:
		sim.tick(1.0 / 60.0)
	ok(is_equal_approx(e.max_hp - e.hp, 4.0 * 2.0 * 1.5), "vier Brandschläge zu je halber Sekunde: %.1f" % (e.max_hp - e.hp))
