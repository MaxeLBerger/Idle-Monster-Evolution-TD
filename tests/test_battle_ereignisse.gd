extends TestCase
## Kampfregel der Wochenereignisse (BattleSim.set_rule).


func _sim(rule: Dictionary = {}) -> BattleSim:
	var team: Dictionary = {"glutfunk": {"level": 1, "stage": 2}}
	var sim := BattleSim.new(MapData.new(), team)
	sim.set_rule(rule)
	return sim


func _first_enemy(sim: BattleSim) -> EnemyUnit:
	sim.start_wave()
	sim.tick(0.05)
	return sim.enemies[0]


func test_ohne_regel_bleibt_alles() -> void:
	var sim := _sim()
	eq(sim.tau, BattleSim.START_TAU, "Tau")
	var e := _first_enemy(sim)
	eq([e.speed, e.tau, e.armor], [1.3, 8, 0.0], "Nebling")


func test_tempo_tau_leben_panzer() -> void:
	var plain := _first_enemy(_sim())
	var e := _first_enemy(_sim({"speed": 1.2, "tau": 1.5, "hp": 1.25, "armor": 2.0}))
	ok(is_equal_approx(e.speed, plain.speed * 1.2), "schneller")
	eq(e.tau, 12, "mehr Tau")
	ok(is_equal_approx(e.max_hp, plain.max_hp * 1.25), "mehr Leben")
	eq(e.armor, plain.armor + 2.0, "Panzer")


func test_anzahl_und_vorschau() -> void:
	var sim := _sim({"count": 1.5, "hp": 0.5})
	var preview: Array = sim.preview_wave(1)
	eq(int(preview[0]["count"]), 11, "mehr Gegner")
	ok(is_equal_approx(float(preview[0]["hp"]), float(_sim().preview_wave(1)[0]["hp"]) * 0.5), "Vorschau mit Regel")
	ok(not sim.preview_wave(10).any(func(e: Dictionary) -> bool: return EnemyCatalog.is_boss_id(e.id)), "Kein Aktboss im Obstgarten")
	var bosses: Array = sim.preview_wave(20).filter(func(e: Dictionary) -> bool: return e["id"] == "nebelfuerst")
	eq(int(bosses[0]["count"]), 1, "nur ein Nebelfürst")


func test_start_tau_nur_vor_dem_kampf() -> void:
	var sim := _sim({"start_tau": 160})
	eq(sim.tau, BattleSim.START_TAU + 160, "mehr Tau zu Beginn")
	sim.place("glutfunk", 1)
	var left := sim.tau
	ok(not sim.set_rule({"start_tau": 999}), "nach dem Aufstellen gesperrt")
	eq(sim.tau, left, "Tau unverändert")


func test_faehigkeiten_laden_schneller() -> void:
	var slow := _sim().place("glutfunk", 1)
	var fast := _sim({"cooldown": 0.6}).place("glutfunk", 1)
	ok(not slow.ability.is_empty(), "Stufe 2 hat eine Fähigkeit")
	ok(is_equal_approx(fast.ability_left, slow.ability_left * 0.6), "kürzer")
	ok(is_equal_approx(fast.ability_charge(), slow.ability_charge()), "Ladeanzeige gleich")
