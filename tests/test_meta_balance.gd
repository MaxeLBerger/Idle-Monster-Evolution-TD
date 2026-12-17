extends TestCase
@warning_ignore_start("integer_division")
## Spielt eine Woche mit den echten Meta-Regeln durch: erste Stunde am Stück, danach drei
## Besuche am Tag mit je zwei Kämpfen (ab Tag 2 zählt der zweite wie der erste, spart Zeit).
## Gekämpft wird mit tools/balance/kampf_probe.gd (echter BattleSim, Session "kampf"). Solange
## die Datei fehlt, ersetzt eine Formel den Kampf: a + b * ln(Teamstärke), gemessen am ersten
## BattleSim (10ffd82); dann prüft der Test nur die Wirtschaft.
## Bericht: `run_tests.gd -- --filter=balance`.

const START := 20_800 * 86400 + 9 * 3600
const HOUR := 3600
const PROBE := "res://tools/balance/kampf_probe.gd"


class Player:
	var p := Profile.new()
	var rng := RandomNumberGenerator.new()
	var time: int = START
	var battles: int = 0
	var active: int = 0
	var last_waves: int = 0

	func _init() -> void:
		rng.seed = 2026
		p.last_collect = time
		Quests.refresh(p, time)

	func waves() -> int:
		if ResourceLoader.exists(PROBE):
			var probe: GDScript = load(PROBE)
			return maxi(int(probe.call("waves", p.battle_team(), Buildings.damage_factor(p))), 1)
		var power := 0.0
		for id: String in p.team:
			var m: Dictionary = p.monsters[id]
			power += MonsterCatalog.STAGE_DAMAGE[int(m["stage"]) - 1] * (1.0 + 0.08 * (int(m["level"]) - 1))
		power *= Buildings.damage_factor(p)
		var extra := p.team.size() - 3
		return maxi(int(1.2 + 0.6 * extra + (6.2 + 0.5 * extra) * log(power)), 1)

	func battle(known: int = 0) -> void:
		var n := known if known > 0 else waves()
		last_waves = n
		# 2x Tempo plus Aufstellen und Lager.
		var seconds := (200 + 22 * n) / 2 + 45
		time += seconds
		active += seconds
		battles += 1
		Progression.apply_battle(p, n, 20 * n + 4 * n * (n + 1), {"now": time})
		spend()

	func visit() -> void:
		Progression.collect_idle(p, time)
		spend()

	func spend() -> void:
		_claim()
		while Summoning.can_summon_ten(p):
			Summoning.summon_ten(p, rng)
		while p.crystals >= Progression.SUMMON_COST and not AccountLevel.is_unlocked(p, "zehnfach"):
			Progression.summon(p, rng)
		_arrange()
		while _buy():
			pass
		for id: String in p.team:
			Progression.evolve(p, id)

	func _claim() -> void:
		for q: Dictionary in Quests.daily(p, time)["quests"]:
			Quests.claim_daily(p, q["id"], time)
		Quests.claim_bonus(p, time)
		for id: String in Quests.ONGOING:
			while not Quests.claim_ongoing(p, id).is_empty():
				pass
		for id: String in Achievements.ALL:
			while not Achievements.claim(p, id).is_empty():
				pass

	## Die stärksten Monster spielen.
	func _arrange() -> void:
		var ids: Array = p.monsters.keys()
		ids.sort_custom(func(a: String, b: String) -> bool: return _value(a) > _value(b))
		Progression.set_team(p, ids.slice(0, AccountLevel.team_size(p)))

	func _value(id: String) -> float:
		var m: Dictionary = p.monsters[id]
		return int(m["stage"]) * 1000.0 + int(m["level"]) * 10.0 + int(MonsterCatalog.ALL[id]["rarity"])

	## Kauft das Günstigste: Level oder Forschung.
	func _buy() -> bool:
		var price := 1 << 60
		var monster := ""
		var building := ""
		for id: String in p.team:
			if Progression.can_level_up(p, id):
				var c := Progression.level_cost(int(p.monsters[id]["level"]), p)
				if c < price:
					price = c
					monster = id
		for id: String in Research.ALL:
			if Research.can_buy(p, id) and int(Research.cost(p, id)["gold"]) < price:
				price = Research.cost(p, id)["gold"]
				building = id
		if building != "":
			return Research.buy(p, building)
		return monster != "" and Progression.level_up(p, monster)

	func stage_count(stage: int) -> int:
		return p.monsters.values().filter(func(m: Dictionary) -> bool: return int(m["stage"]) >= stage).size()

	func top_level() -> int:
		var best := 1
		for m: Dictionary in p.monsters.values():
			best = maxi(best, int(m["level"]))
		return best

	func report(label: String) -> String:
		return "%s: Kämpfe %d, Spielzeit %d min, Welle %d, Rang %d, Monster %d, Stufe2+ %d, Stufe3 %d, Level max %d, Gebäude %s, Gold %d, Essenz %d, Kristalle %d" % [
			label, battles, active / 60, p.best_wave, AccountLevel.level(p), p.monsters.size(), stage_count(2), stage_count(3),
			top_level(), p.buildings, p.gold, p.essence, p.crystals]


func test_fortschritt_nach_stunde_tag_und_woche() -> void:
	var s := Player.new()
	s.spend()
	var first_evolution := 0
	var first_unlock := 0
	var evolved_at: Array[int] = []
	while s.active < HOUR:
		s.battle()
		s.visit()
		while evolved_at.size() < s.stage_count(2):
			evolved_at.append(s.active / 60)
		if first_evolution == 0 and s.stage_count(2) > 0:
			first_evolution = s.active / 60
		if first_unlock == 0 and AccountLevel.level(s.p) >= 2:
			first_unlock = s.active / 60
	var hour := s.p.to_dict()
	print("  BALANCE ", s.report("1 h"), ", Verwandlungen nach %s min" % [evolved_at])

	ok(first_unlock <= 5, "erste Freischaltung in Minuten: %d" % first_unlock)
	ok(first_evolution >= 8 and first_evolution <= 45, "erste Verwandlung: %d min" % first_evolution)
	# Mehrere Sprünge statt alles auf einmal.
	ok(evolved_at.size() >= 3 and evolved_at[2] >= 20, "Verwandlungen gestreut: %s" % [evolved_at])
	ok(s.p.best_wave >= 16 and s.p.best_wave <= 45, "Welle nach 1 h: %d" % s.p.best_wave)
	ok(AccountLevel.level(s.p) >= 6 and AccountLevel.level(s.p) <= 12, "Rang nach 1 h: %d" % AccountLevel.level(s.p))
	ok(s.stage_count(3) == 0, "Stufe 3 nicht in der ersten Stunde")

	for visit in 3:
		s.time += 4 * HOUR
		s.visit()
		s.battle()
		s.battle()
	print("  BALANCE ", s.report("1 Tag"))
	var day_wave := s.p.best_wave
	ok(day_wave > int(hour["best_wave"]), "Tag bringt weiter: %d" % day_wave)
	ok(day_wave <= 48, "Tag nicht durchgespielt: %d" % day_wave)
	ok(s.stage_count(3) <= 2, "Stufe 3 bleibt ein Ziel: %d" % s.stage_count(3))
	ok(Buildings.total_levels(s.p) >= 6 and Buildings.total_levels(s.p) <= 24, "Gebäude: %d" % Buildings.total_levels(s.p))

	for day in range(1, 7):
		s.time = START + day * 86400
		for visit in 3:
			s.visit()
			s.battle()
			s.battle(s.last_waves)
			s.time += 5 * HOUR
	print("  BALANCE ", s.report("1 Woche"))
	ok(s.p.best_wave > day_wave and s.p.best_wave <= 70, "Welle nach 1 Woche: %d" % s.p.best_wave)
	ok(s.stage_count(3) >= 3, "Stufe 3 erreicht: %d" % s.stage_count(3))
	ok(s.p.monsters.size() >= mini(MonsterCatalog.ALL.size(), 6), "Sammlung: %d" % s.p.monsters.size())
	ok(AccountLevel.level(s.p) >= 14 and AccountLevel.level(s.p) < AccountLevel.MAX_LEVEL, "Rang: %d" % AccountLevel.level(s.p))
	# Mit echtem Kampf sind es nach einer Woche schon 38 von 40: viel mehr Ziel bleibt nicht.
	ok(Buildings.total_levels(s.p) < 10 * Buildings.ALL.size(), "Gebäude nicht fertig: %d" % Buildings.total_levels(s.p))
	ok(s.top_level() < Progression.MAX_LEVEL - 10, "Level nicht ausgereizt: %d" % s.top_level())
	# Die Knoten ohne Ende schlucken den Überschuss: nichts häuft sich an.
	ok(s.p.essence < 1500, "Essenz bleibt klein: %d" % s.p.essence)
	ok(s.p.gold < 40_000, "Gold bleibt klein: %d" % s.p.gold)
