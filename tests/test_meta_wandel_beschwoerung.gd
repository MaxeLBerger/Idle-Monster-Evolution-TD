extends TestCase


func _rng(value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = value
	return rng


func test_verwandlung_braucht_alles() -> void:
	var p := Profile.new()
	var m: Dictionary = p.monsters["moosling"]
	m["level"] = 10
	m["shards"] = 9
	p.essence = 30
	ok(not Progression.can_evolve(p, "moosling"), "Splitter fehlt")
	eq(Progression.evolve_requirements(p, "moosling")["shards"], {"need": 10, "have": 9}, "Anzeige")
	m["shards"] = 12
	ok(Progression.evolve(p, "moosling"), "verwandelt")
	eq([m["stage"], m["shards"], p.essence, p.stat("evolutions")], [2, 2, 0, 1], "Kosten")
	ok(not Progression.evolve(p, "moosling"), "Stufe 3 braucht mehr")
	m["stage"] = 3
	eq(Progression.evolve_requirements(p, "moosling"), {}, "voll entwickelt")


func test_jede_verwandlung_auf_stufe_2_kostet_mehr_essenz() -> void:
	var p := Profile.new()
	p.essence = 1000
	var paid: Array = []
	for id: String in p.monsters.keys():
		p.monsters[id]["level"] = 10
		p.monsters[id]["shards"] = 10
		var shown: int = Progression.evolve_requirements(p, id)["essence"]["need"]
		var before := p.essence
		ok(Progression.evolve(p, id), id)
		eq(before - p.essence, shown, id + " wie angezeigt")
		paid.append(shown)
	eq(paid, [30, 60, 120], "gestaffelt")
	p.monsters["kiesling"] = {"level": 10, "stage": 1, "shards": 10}
	eq(Progression.evolve_essence(p, 1), 200, "vierte")
	p.monsters["zirpel"] = {"level": 10, "stage": 2, "shards": 10}
	eq(Progression.evolve_essence(p, 1), 200, "danach gleich")
	eq(Progression.evolve_essence(p, 2), Progression.EVOLVE_ESSENCE[1], "Stufe 3 bleibt gleich")


func test_level_hat_deckel() -> void:
	var p := Profile.new()
	p.gold = 2_000_000_000
	p.monsters["moosling"]["level"] = Progression.MAX_LEVEL
	ok(not Progression.level_up(p, "moosling"), "Höchststufe")


func test_quoten_sind_offen_und_vollstaendig() -> void:
	var p := Profile.new()
	var sum := 0.0
	for entry: Dictionary in Summoning.odds(p):
		sum += float(entry["chance"])
	ok(is_equal_approx(sum, 1.0), "Summe")
	eq(Summoning.odds(p).size(), MonsterCatalog.ALL.size(), "jedes Monster")
	eq(Summoning.pity(p), {"rare_in": 10, "legendary_in": 60}, "Garantie")


func test_quoten_stimmen_mit_den_wuerfen() -> void:
	var p := Profile.new()
	var rng := _rng(3)
	var common := 0
	var n := 4000
	for i in n:
		p.summons_since_rare = 0
		p.summons_since_legendary = 0
		p.crystals = Progression.SUMMON_COST
		if Summoning.summon(p, rng)["rarity"] == 0:
			common += 1
	ok(absf(common / float(n) - Summoning.rarity_odds(Profile.new())[0]) < 0.03, "Anteil Gewöhnliche %d" % common)


func test_garantie_haelt_ueber_tausend_wuerfe() -> void:
	var p := Profile.new()
	var rng := _rng(11)
	var since_rare := 0
	var since_legend := 0
	var broken := 0
	for i in 1000:
		p.crystals = Progression.SUMMON_COST
		var rarity: int = Summoning.summon(p, rng)["rarity"]
		since_rare = 0 if rarity > 0 else since_rare + 1
		since_legend = 0 if rarity >= Summoning.LEGENDARY else since_legend + 1
		if since_rare >= Progression.PITY or since_legend >= Summoning.PITY_LEGENDARY:
			broken += 1
	eq(broken, 0, "Verstöße")


func test_zehnfach() -> void:
	var p := Profile.new()
	p.crystals = 1000
	eq(Summoning.summon_ten(p, _rng(5)), [], "gesperrt")
	var rank := AccountLevel.required_level("zehnfach")
	p.account_xp = AccountLevel.total_xp_for(rank)
	var results := Summoning.summon_ten(p, _rng(5))
	eq(results.size(), 10, "zehn")
	eq(p.stat("summons"), 10, "gezählt")
	ok(results.any(func(r: Dictionary) -> bool: return r["rarity"] > 0), "mindestens eins selten")
	var level_crystals := (AccountLevel.level(p) - rank) * AccountLevel.CRYSTALS_PER_LEVEL
	eq(p.crystals, 1000 - Summoning.TEN_COST + level_crystals, "Preis")
	ok(p.team.size() <= AccountLevel.team_size(p), "Teamgrenze")


func test_doppelte_geben_splitter() -> void:
	var p := Profile.new()
	p.buildings = {"brutstaette": 2}
	var rng := _rng(1)
	var result := {}
	while result.get("new", true):
		p.crystals = Progression.SUMMON_COST
		result = Summoning.summon(p, rng)
	eq(result["shards"], 12, "mit Brutstätte")
	eq(result["essence"], Summoning.DUPLICATE_ESSENCE, "Essenz")


func test_zu_teuer() -> void:
	var p := Profile.new()
	p.crystals = Progression.SUMMON_COST - 1
	eq(Summoning.summon(p, _rng(1)), {}, "nichts")
	eq(p.crystals, Progression.SUMMON_COST - 1, "unverändert")


func test_stufenquoten_und_wunschruf() -> void:
	var p := Profile.new()
	var base_tiers := Summoning.rarity_odds(p)
	ok(is_equal_approx(base_tiers[0], 0.70) and is_equal_approx(base_tiers[1], 0.20)
			and is_equal_approx(base_tiers[2], 0.08) and is_equal_approx(base_tiers[3], 0.02), "70/20/8/2 Stufenquoten")
	var before := float(TalInfo.odds_by_monster(p)["flammling"])
	ok(not Summoning.set_focus(p, "gibtesnicht"), "unbekannt abgelehnt")
	ok(Summoning.set_focus(p, "flammling"), "Wunschruf gesetzt")
	var after := float(TalInfo.odds_by_monster(p)["flammling"])
	ok(after > before * 1.35, "Wunschmonster innerhalb seiner Stufe häufiger")
	var focused_tiers := Summoning.rarity_odds(p)
	for r in 4:
		ok(is_equal_approx(focused_tiers[r], base_tiers[r]), "Stufenquote %d bleibt unverändert" % r)
	var saved := Profile.new()
	saved.from_dict(p.to_dict())
	eq(saved.summon_focus, "flammling", "Wunschruf wird mitgespeichert")
	ok(Summoning.set_focus(p, "flammling") and p.summon_focus.is_empty(), "erneutes Wählen hebt auf")


func test_alle_zwoelf_monster_lassen_sich_beschwoeren() -> void:
	var p := Profile.new()
	var rng := _rng(42)
	for i in 450:
		p.crystals = Progression.SUMMON_COST
		Summoning.summon(p, rng)
	eq(p.monsters.size(), MonsterCatalog.ALL.size(), "alle zwölf Linien im Tal versammelt")
