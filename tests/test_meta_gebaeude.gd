extends TestCase


func _rich() -> Profile:
	var p := Profile.new()
	p.gold = 10_000_000
	p.essence = 100_000
	p.account_xp = AccountLevel.total_xp_for(10)
	return p


func test_gesperrt_vor_dem_rang() -> void:
	var p := Profile.new()
	p.gold = 100_000
	for id: String in Buildings.ALL:
		ok(not Buildings.upgrade(p, id), id)
		ok(not Buildings.info(p, id)["unlocked"], id + " Karte")
	eq(p.gold, 100_000, "nichts bezahlt")


func test_ausbau_kostet_und_endet() -> void:
	for id: String in Buildings.ALL:
		var p := _rich()
		var last := 0
		while not Buildings.cost(p, id).is_empty():
			var c := Buildings.cost(p, id)
			ok(int(c["gold"]) > last, id + " wird teurer")
			last = c["gold"]
			var before := p.gold
			ok(Buildings.upgrade(p, id), id)
			eq(p.gold, before - last, id + " bezahlt")
		eq(Buildings.level(p, id), 10, id + " Höchststufe")
		ok(not Buildings.upgrade(p, id), id + " fertig")
		eq(Buildings.info(p, id)["next_effect"], "", id + " keine nächste Wirkung")
		eq(p.stat("building_levels"), 10, id + " gezählt")


func test_wirkungen() -> void:
	var p := _rich()
	p.buildings = {"truhe": 4, "forschung": 3, "brutstaette": 5, "beschwoerkreis": 5}
	eq(Buildings.idle_cap_seconds(p), 10 * 3600, "Truhe länger")
	ok(is_equal_approx(Buildings.idle_factor(p), 1.32), "Truhe mehr")
	ok(is_equal_approx(Buildings.damage_factor(p), 1.15), "Forschung")
	eq(Progression.level_cost(10, p), int(round(40.0 * pow(1.2, 9) * 0.85)), "Rabatt")
	eq(Buildings.shard_bonus(p), 5, "Splitter")
	var plain := Profile.new()
	ok(Summoning.rarity_odds(p)[3] > Summoning.rarity_odds(plain)[3], "Kreis hebt Seltene")
	eq(Buildings.effect_text("truhe", 1), "+8 % Ertrag, bis 8,5 Std.", "Text")
