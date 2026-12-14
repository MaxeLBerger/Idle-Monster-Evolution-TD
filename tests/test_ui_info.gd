extends TestCase
## Zahlen, die die Oberfläche anzeigt, müssen zu den Regeln passen.


func test_zahlen_und_zeiten_deutsch() -> void:
	eq(TalFormat.number(150000), "150.000", "Tausenderpunkt")
	eq(TalFormat.number(-1056), "-1.056", "negative Zahl")
	eq(TalFormat.number(999), "999", "ohne Punkt")
	eq(TalFormat.decimal(2.8), "2,8", "Komma")
	eq(TalFormat.decimal(17.0), "17", "ganze Zahl ohne Nachkommastelle")
	eq(TalFormat.decimal(-0.5), "-0,5", "negativ unter eins")
	eq(TalFormat.duration(45), "45 s")
	eq(TalFormat.duration(12 * 60), "12 min")
	eq(TalFormat.duration(8 * 3600), "8 h")
	eq(TalFormat.duration(3 * 3600 + 12 * 60 + 9), "3 h 12 min")


func test_chancen_ergeben_hundert_prozent() -> void:
	var p := Profile.new()
	for minimum: int in [0, 1]:
		var total := 0.0
		for share: float in TalInfo.odds_by_rarity(p, minimum):
			total += share
		ok(absf(total - 1.0) < 0.0001, "Summe bei Mindestseltenheit %d" % minimum)
	eq(TalInfo.odds_by_rarity(p, 1)[0], 0.0, "mit Garantie nie Gewöhnlich")


func test_angezeigte_chancen_entsprechen_dem_beschwoeren() -> void:
	var p := Profile.new()
	var odds := TalInfo.odds_by_rarity(p, 0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var counts: Array[int] = [0, 0, 0, 0]
	var draws := 6000
	for i in draws:
		p.crystals = Progression.SUMMON_COST
		p.summons_since_rare = 0
		# Zweite Garantie der Meta-Regeln.
		p.set("summons_since_legendary", 0)
		counts[TalInfo.rarity(Progression.summon(p, rng)["id"])] += 1
	for rarity in 4:
		var seen := float(counts[rarity]) / draws
		ok(absf(seen - odds[rarity]) < 0.015, "Seltenheit %d: gesehen %f, angezeigt %f" % [rarity, seen, odds[rarity]])


func test_garantie_zaehlt_wie_die_regel() -> void:
	var p := Profile.new()
	p.summons_since_rare = Progression.PITY - 1
	eq(TalInfo.pity_left(p), 1, "der nächste Ruf")
	var rng := RandomNumberGenerator.new()
	for i in 40:
		p.crystals = Progression.SUMMON_COST
		p.summons_since_rare = Progression.PITY - 1
		ok(TalInfo.rarity(Progression.summon(p, rng)["id"]) >= 1, "garantiert selten")


func test_verwandlung_bereit_genau_wenn_die_regel_es_erlaubt() -> void:
	var p := Profile.new()
	ok(not bool(TalInfo.evolve_state(p, "moosling")["ready"]), "Anfang noch nicht")
	p.monsters["moosling"]["level"] = 10
	p.monsters["moosling"]["shards"] = 999
	p.essence = 999
	var state := TalInfo.evolve_state(p, "moosling")
	eq(bool(state["ready"]), Progression.can_evolve(p, "moosling"), "wie die Regel")
	for need: Dictionary in state["needs"]:
		ok(int(need["have"]) >= int(need["need"]), "erfüllt: " + String(need["label"]))
	p.monsters["moosling"]["stage"] = MonsterCatalog.MAX_STAGE
	ok(bool(TalInfo.evolve_state(p, "moosling")["max"]), "höchste Stufe")


func test_team_bleibt_zwischen_eins_und_grenze() -> void:
	var p := Profile.new()
	p.team = ["moosling"]
	ok(not TalInfo.toggle_team(p, "moosling"), "letztes Monster bleibt")
	ok(TalInfo.toggle_team(p, "glutfunk"), "hinzufügen")
	eq(p.team, ["moosling", "glutfunk"], "Reihenfolge")
	ok(not TalInfo.toggle_team(p, "zirpel"), "nicht im Besitz")
	for id: String in ["kiesling", "zirpel", "pusteling"]:
		p.monsters[id] = {"level": 1, "stage": 1, "shards": 0}
	for id: String in p.monsters:
		if not p.team.has(id):
			TalInfo.toggle_team(p, id)
	ok(p.team.size() <= TalInfo.team_limit(p), "Grenze eingehalten")


func test_wellenvorschau_zaehlt_wie_die_simulation() -> void:
	for wave: int in [1, 5, 10, 13]:
		var sim := BattleSim.new(MapData.new(), Profile.new().battle_team())
		sim.wave = wave - 1
		sim.start_wave()
		var spawned: Array[int] = [0]
		sim.enemy_spawned.connect(func(_e: EnemyUnit) -> void: spawned[0] += 1)
		# Diener des Fürsten und Fetzen zählen nicht zur Vorschau.
		sim.boss_summoned.connect(func(_b: EnemyUnit, minions: Array) -> void: spawned[0] -= minions.size())
		sim.enemy_split.connect(func(_p: EnemyUnit, children: Array) -> void: spawned[0] -= children.size())
		sim.lives = 100000
		var steps := 0
		while spawned[0] < TalInfo.wave_total(wave, sim) and steps < 4000:
			sim.tick(0.1)
			steps += 1
		for i in 100:
			sim.tick(0.1)
		eq(spawned[0], TalInfo.wave_total(wave, sim), "Gegner in Welle %d" % wave)


func test_truhenrate_und_marken() -> void:
	var p := Profile.new()
	p.best_wave = 7
	var rates := IdleChest.rate(p)
	p.last_collect = 1000
	var hour := Progression.idle_reward(p, 1000 + 3600)
	eq(int(rates["gold"]), int(hour["gold"]), "Gold je Stunde")
	eq(int(rates["essence"]), int(hour["essence"]), "Essenz je Stunde")
	p.gold = 0
	p.crystals = 130
	# Rang hoch genug, damit das Beschwören offen ist.
	p.set("account_xp", 100000)
	var badges := TalInfo.badges(p, 1000 + 3600)
	eq(int(badges["summons"]), 2, "zwei Rufe möglich")
	eq(int(badges["level"]), 0, "ohne Gold kein Levelaufstieg")
	ok(not bool(badges["chest_full"]), "nach einer Stunde nicht voll")
	ok(bool(TalInfo.badges(p, 1000 + Buildings.idle_cap_seconds(p))["chest_full"]), "nach der Höchstzeit voll")
	p.set("account_xp", 0)
	if not AccountLevel.is_unlocked(p, "beschwoeren"):
		eq(int(TalInfo.badges(p, 1000)["summons"]), 0, "gesperrtes Beschwören ohne Marke")


func test_ergebnis_zeigt_den_zugewinn() -> void:
	var p := Profile.new()
	var start := p.crystals
	var sim := BattleSim.new(MapData.new(), p.battle_team())
	var before := TalInfo.snapshot(p)
	sim.waves_cleared = 3
	sim.gold_earned = 108
	sim.kills = 30
	Progression.apply_battle(p, sim.waves_cleared, sim.gold_earned)
	var result := TalInfo.battle_result(before, p, sim)
	eq(int(result["gold"]), 108, "Gold")
	eq(int(result["waves"]), 3, "Wellen")
	eq(int(result["essence"]), p.essence, "Essenz")
	eq(int(result["crystals"]), p.crystals - start, "Kristalle")
	ok(bool(result["record"]), "neue beste Welle")


func test_alle_monster_haben_lesbare_anzeigewerte() -> void:
	for id: String in MonsterCatalog.ALL:
		for stage in [1, 2, 3]:
			var stats := TalInfo.view_stats(id, stage, 10)
			ok(float(stats["dps"]) > 0.0 and float(stats["range"]) > 2.0, id + " Kampfwerte")
			if id != "glutfunk":
				var sp := TalInfo.special(id, stage)
				ok(not sp.is_empty() and not String(sp["text"]).is_empty(), id + " Besonderheit")
