extends TestCase

const NOW := 1_800_000_000


func test_rangkurve_ist_stimmig() -> void:
	eq(AccountLevel.level_for(0), 1, "Start")
	for rank in range(2, AccountLevel.MAX_LEVEL + 1):
		var need := AccountLevel.total_xp_for(rank)
		eq(AccountLevel.level_for(need), rank, "genau erreicht")
		eq(AccountLevel.level_for(need - 1), rank - 1, "knapp davor")
		eq(need - AccountLevel.total_xp_for(rank - 1), AccountLevel.xp_to_next(rank - 1), "Abstand %d" % rank)
	eq(AccountLevel.level_for(10_000_000), AccountLevel.MAX_LEVEL, "Deckel")


func test_erste_welle_bringt_rang_zwei() -> void:
	var p := Profile.new()
	var reward := Progression.apply_battle(p, 1, 28, {"now": NOW})
	eq(reward["level"], 2, "Rang")
	ok((reward["unlocked"] as Array).has("beschwoeren"), "Beschwören frei")
	eq(reward["crystals"], Progression.CRYSTALS_PER_NEW_WAVE + AccountLevel.CRYSTALS_PER_LEVEL, "Kristalle")
	eq(p.crystals, 100 + int(reward["crystals"]), "gutgeschrieben")


func test_freischaltungen_und_teamplaetze() -> void:
	var p := Profile.new()
	eq(AccountLevel.team_size(p), 3, "Startteam")
	ok(not AccountLevel.is_unlocked(p, "zehnfach"), "gesperrt")
	eq(AccountLevel.next_unlock(p)["level"], 2, "nächste Freischaltung")
	p.account_xp = AccountLevel.total_xp_for(AccountLevel.required_level("team_platz_5"))
	eq(AccountLevel.team_size(p), 5, "volles Team")
	eq(AccountLevel.next_unlock(p), {}, "alles offen")


func test_freischaltungen_stehen_in_reihenfolge() -> void:
	var last := 1
	for id: String in AccountLevel.UNLOCKS:
		ok(AccountLevel.required_level(id) >= last, id)
		last = AccountLevel.required_level(id)
	ok(AccountLevel.required_level("beschwoeren") == 2, "Beschwören gleich nach dem ersten Kampf")


func test_heimkehr_zaehlt_und_verteilt() -> void:
	var p := Profile.new()
	var reward := Progression.apply_battle(p, 10, 640, {"now": NOW})
	ok(reward["bosses"] >= 1, "Boss in Welle 10")
	eq(reward["essence"], 10 + int(reward["bosses"]) * Progression.ESSENCE_PER_BOSS, "Essenz")
	var shards := 0
	for id: String in reward["shards"]:
		shards += int(reward["shards"][id])
	@warning_ignore("integer_division")
	var expected := 10 / Progression.WAVES_PER_SHARD
	eq(shards, expected, "Splitter")
	eq(p.stat("waves"), 10, "Wellenzähler")
	eq(p.stat("battles"), 1, "Kämpfe")
	ok(p.stat("kills") > 100, "Nebelwesen")
	var again := Progression.apply_battle(p, 10, 640, {"now": NOW, "kills": 3})
	ok(not again["new_best"], "keine neue Bestwelle")
	eq(again["kills"], 3, "gemeldete Zahl zählt")


func test_abgebrochener_kampf_zaehlt_nicht() -> void:
	var p := Profile.new()
	Progression.apply_battle(p, 0, 0, {"now": NOW})
	eq(p.stat("battles"), 0, "Kämpfe")
	eq(p.account_xp, 0, "Erfahrung")


func test_team_aufstellen() -> void:
	var p := Profile.new()
	p.monsters["kiesling"] = {"level": 1, "stage": 1, "shards": 0}
	ok(not Progression.set_team(p, ["moosling", "glutfunk", "troepfling", "kiesling"]), "vierter Platz gesperrt")
	ok(Progression.set_team(p, ["kiesling", "moosling"]), "tauschen")
	ok(not Progression.set_team(p, []), "leer")
	ok(not Progression.set_team(p, ["moosling", "moosling"]), "doppelt")
	ok(not Progression.set_team(p, ["zirpel"]), "nicht im Besitz")
	eq(p.team, ["kiesling", "moosling"], "Aufstellung")
