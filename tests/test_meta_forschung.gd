extends TestCase
## Forschungsbaum: Aufbau, Voraussetzungen, Preise, Wirkungen und alte Spielstände.

const PATH := "user://test_meta_forschung.json"


func _rich() -> Profile:
	var p := Profile.new()
	p.gold = 10_000_000
	p.essence = 1_000_000
	p.account_xp = AccountLevel.total_xp_for(12)
	return p


func test_aufbau_drei_zweige_mit_knoten_ohne_ende() -> void:
	var seen := 0
	for name: String in Research.BRANCHES:
		var ids := Research.branch(name)
		ok(ids.size() >= 3, name + " hat Knoten")
		for i in ids.size():
			seen += 1
			eq(Research.is_endless(ids[i]), i == ids.size() - 1, ids[i] + ": nur unten ohne Ende")
			var above := String(Research.ALL[ids[i]].get("requires", ""))
			if i == 0:
				eq(above, "", ids[i] + " ist Wurzel")
			else:
				eq(above, ids[i - 1], ids[i] + " hängt am Knoten darüber")
				var need := int(Research.ALL[ids[i]]["need"])
				ok(need >= 1 and need <= Research.max_level(above), ids[i] + " erreichbar")
	eq(seen, Research.ALL.size(), "jeder Knoten in einem Zweig")


func test_voraussetzung_sperrt_und_oeffnet() -> void:
	var p := _rich()
	ok(not Research.buy(p, "vorrat"), "noch gesperrt")
	eq(p.gold, 10_000_000, "nichts bezahlt")
	eq(Research.link_fill(p, "vorrat"), 0.0, "Verbindung leer")
	ok(Research.buy(p, "forschung"), "Wurzel frei")
	ok(is_equal_approx(Research.link_fill(p, "vorrat"), 1.0 / 3.0), "ein Drittel")
	Research.buy(p, "forschung")
	Research.buy(p, "forschung")
	eq(Research.link_fill(p, "vorrat"), 1.0, "voll")
	ok(Research.buy(p, "vorrat"), "offen")
	var fresh := Profile.new()
	fresh.gold = 100_000
	fresh.essence = 1000
	ok(not Research.buy(fresh, "forschung"), "vor Rang %d nicht" % Research.required_rank("forschung"))


func test_preise_steigen_und_enden() -> void:
	for id: String in Research.ALL:
		var p := _rich()
		for other: String in Research.ALL:
			if not Research.is_endless(other) and other != id:
				p.buildings[other] = Research.max_level(other)
		var steps := 25 if Research.is_endless(id) else Research.max_level(id)
		var last := 0
		for i in steps:
			var c := Research.cost(p, id)
			ok(int(c["gold"]) > last, id + " wird teurer")
			last = c["gold"]
			var before := [p.gold, p.essence]
			ok(Research.buy(p, id), id)
			eq([p.gold, p.essence], [before[0] - int(c["gold"]), before[1] - int(c["essence"])], id + " bezahlt")
		eq(Research.level(p, id), steps, id + " Stufe")
		if Research.is_endless(id):
			ok(not Research.cost(p, id).is_empty(), id + " geht weiter")
		else:
			ok(Research.cost(p, id).is_empty() and not Research.buy(p, id), id + " fertig")
			eq(Research.info(p, id)["next_effect"], "", id + " keine nächste Wirkung")


func test_knoten_ohne_ende_geben_keine_erfahrung() -> void:
	var p := _rich()
	p.buildings = {"ruhe": 3}
	var xp := p.account_xp
	ok(Research.buy(p, "kampfkunst"), "geforscht")
	eq(p.account_xp, xp, "keine Erfahrung")
	eq(p.stat("building_levels"), 1, "zählt trotzdem für Aufgaben")


func test_wirkungen_im_lager() -> void:
	var p := Profile.new()
	p.buildings = {"forschung": 2, "kampfkunst": 7, "brutstaette": 2, "zuchtwissen": 25, "truhe": 1, "sammelkunst": 10}
	ok(is_equal_approx(Buildings.damage_factor(p), 1.17), "Schaden")
	ok(is_equal_approx(Buildings.level_cost_factor(p), 0.94 / 1.25), "Aufziehen günstiger")
	ok(is_equal_approx(Buildings.idle_factor(p), 1.18), "Truhe mehr")
	p.best_wave = 10
	p.last_collect = 1_800_000_000
	var reward := IdleChest.preview(p, 1_800_000_000 + 3 * 3600 + 500)
	for key: String in ["gold", "essence"]:
		var sum := 0
		for line: Dictionary in reward["lines"]:
			ok(int(line[key]) >= 0, "keine negative Zeile: " + String(line["label"]))
			sum += int(line[key])
		eq(sum, reward[key], "Zeilen ergeben die Summe " + key)
	eq((reward["lines"] as Array).size(), 4, "Grundertrag, Welle, Truhe, Sammelkunst")


func test_wirkungen_bei_der_heimkehr() -> void:
	var plain := Profile.new()
	var p := Profile.new()
	p.buildings = {"beute": 2, "essenzfang": 5, "splitterkunde": 3}
	var a := Progression.apply_battle(plain, 8, 1000, {"bosses": 0, "now": 1_800_000_000})
	var b := Progression.apply_battle(p, 8, 1000, {"bosses": 0, "now": 1_800_000_000})
	eq([a["gold"], b["gold"]], [1000, 1100], "Gold")
	eq([a["essence"], b["essence"]], [8, 12], "Essenz")
	eq(p.gold, plain.gold + 100, "gutgeschrieben")
	eq(_count(a["shards"]), 2, "Splitter ohne Forschung")
	eq(_count(b["shards"]), 5, "Splitter mit Forschung")
	var short := Progression.apply_battle(p, 1, 0, {"now": 1_800_000_000})
	eq(_count(short["shards"]), 0, "Sofortiges Heimkehren bringt keine Splitter")


func _count(shards: Dictionary) -> int:
	var total := 0
	for id: String in shards:
		total += int(shards[id])
	return total


func test_wirkungen_im_kampf() -> void:
	var p := Profile.new()
	p.monsters["moosling"] = {"level": 10, "stage": 2, "shards": 0}
	p.buildings = {"vorrat": 3, "ruhe": 5}
	var sim := BattleSim.new(MapData.new(), p.battle_team(), Buildings.damage_factor(p))
	Research.prepare(p, sim)
	eq(sim.tau, BattleSim.START_TAU + 60, "Tau zu Beginn")
	var m := sim.place("moosling", 0)
	var base := float(AbilityCatalog.ALL[m.ability]["cooldown"])
	ok(is_equal_approx(m.ability_total, base * 0.8), "kürzere Wartezeit")
	ok(is_equal_approx(m.ability_charge(), 0.5), "Ladeanzeige beginnt halb voll")


func test_alter_stand_behaelt_alle_stufen() -> void:
	for version: int in [1, 2]:
		SaveStore.delete(PATH)
		var f := FileAccess.open(PATH, FileAccess.WRITE)
		# Beschwörkreis ohne Brutstätte: nach dem Baum dürfte er noch nicht offen sein.
		f.store_string(JSON.stringify({"version": version, "gold": 90_000, "essence": 5000, "best_wave": 40,
			"account_xp": AccountLevel.total_xp_for(12),
			"buildings": {"forschung": 7, "truhe": 10, "brutstaette": 0, "beschwoerkreis": 3}}))
		f.close()
		var p := Profile.load_from(PATH)
		if version == 1:
			p.account_xp = AccountLevel.total_xp_for(12)
		eq([Research.level(p, "forschung"), Research.level(p, "truhe"), Research.level(p, "beschwoerkreis")], [7, 10, 3],
			"Stufen aus Version %d" % version)
		ok(is_equal_approx(Buildings.damage_factor(p), 1.35), "Wirkung bleibt")
		ok(Research.is_open(p, "beschwoerkreis"), "Gekauftes bleibt offen")
		ok(Research.buy(p, "beschwoerkreis"), "und forschbar")
		ok(Research.buy(p, "vorrat"), "neuer Knoten darunter ist offen")
		ok(p.save(PATH), "speichern")
		var q := Profile.load_from(PATH)
		eq([Research.level(q, "beschwoerkreis"), Research.level(q, "vorrat")], [4, 1], "nach dem Speichern")
	SaveStore.delete(PATH)


func test_forschung_und_ereignisregel_wirken_zusammen() -> void:
	var sim := BattleSim.new(MapData.new(), {"glutfunk": {"stage": 2, "level": 1}})
	sim.set_rule({"cooldown": 0.5, "start_tau": 100})
	var tau := sim.tau
	sim.tau += 40
	sim.cooldown_factor = 0.8
	var m := sim.place("glutfunk", 1)
	var base := float(AbilityCatalog.ALL[m.ability]["cooldown"])
	ok(is_equal_approx(m.ability_total, base * 0.4), "Regel und Forschung kürzen beide")
	eq(sim.tau, tau + 40 - m.spent, "Forschungstau bleibt neben dem Ereignistau")
