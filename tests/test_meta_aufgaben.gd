extends TestCase
@warning_ignore_start("integer_division")

const DAY := 86400
## Mittags, damit die Ortszeit den Tag nicht wechselt.
const NOW := 20_800 * DAY + DAY / 2


func _veteran() -> Profile:
	var p := Profile.new()
	p.account_xp = AccountLevel.total_xp_for(5)
	p.best_wave = 12
	return p


func _fulfil(p: Profile) -> void:
	for id: String in Quests.DAILY_POOL:
		p.count(Quests.DAILY_POOL[id]["stat"], int(Quests.DAILY_POOL[id]["target"]))


func test_drei_je_tag_und_stabil() -> void:
	var p := _veteran()
	var first: Array = Quests.daily(p, NOW)["quests"]
	eq(first.size(), 3, "drei")
	var again: Array = Quests.daily(_veteran(), NOW)["quests"]
	eq(again.map(func(q: Dictionary) -> String: return q["id"]), first.map(func(q: Dictionary) -> String: return q["id"]), "gleicher Tag, gleiche Wahl")
	var seen: Dictionary = {}
	for d in 30:
		for q: Dictionary in Quests.daily(p, NOW + d * DAY)["quests"]:
			seen[q["id"]] = true
	eq(seen.size(), Quests.DAILY_POOL.size(), "Abwechslung")


func test_anfaenger_bekommt_nur_machbares() -> void:
	for d in 30:
		for q: Dictionary in Quests.daily(Profile.new(), NOW + d * DAY)["quests"]:
			ok(q["id"] != "d_boss" and q["id"] != "d_rufen", q["id"])


func test_fortschritt_zaehlt_ab_tagesbeginn() -> void:
	var p := _veteran()
	_fulfil(p)
	for q: Dictionary in Quests.daily(p, NOW)["quests"]:
		eq(q["progress"], 0, q["id"] + " von null")
		eq(Quests.claim_daily(p, q["id"], NOW), {}, q["id"] + " noch nicht")
	eq(Quests.claim_bonus(p, NOW), {}, "Bonus erst, wenn alle drei erfüllt sind")
	_fulfil(p)
	var crystals := p.crystals
	for q: Dictionary in Quests.daily(p, NOW)["quests"]:
		ok(q["done"], q["id"] + " erfüllt")
		ok(not Quests.claim_daily(p, q["id"], NOW).is_empty(), q["id"] + " abgeholt")
		eq(Quests.claim_daily(p, q["id"], NOW), {}, q["id"] + " nur einmal")
	ok(not Quests.claim_bonus(p, NOW).is_empty(), "Bonus")
	eq(Quests.claim_bonus(p, NOW), {}, "Bonus nur einmal")
	ok(p.crystals >= crystals + 3 * Quests.DAILY_CRYSTALS + Quests.BONUS_CRYSTALS, "Kristalle")


func test_neuer_tag_nur_vorwaerts() -> void:
	var p := _veteran()
	Quests.daily(p, NOW)
	_fulfil(p)
	for q: Dictionary in Quests.daily(p, NOW)["quests"]:
		Quests.claim_daily(p, q["id"], NOW)
	Quests.daily(p, NOW - DAY)
	ok(Quests.daily(p, NOW - DAY)["quests"][0]["claimed"], "zurückgestellt: nichts Neues")
	ok(not Quests.daily(p, NOW + DAY)["quests"][0]["claimed"], "morgen neu")
	var resets: int = Quests.daily(p, NOW + DAY)["resets_in"]
	ok(resets > 0 and resets <= DAY, "Restzeit")


func test_fortlaufend_mit_steigendem_ziel() -> void:
	var p := Profile.new()
	p.count("waves", 65)
	var first: Dictionary = Quests.ongoing(p)[0]
	eq([first["target"], first["done"]], [30, true], "erster Rang")
	ok(not Quests.claim_ongoing(p, "o_wellen").is_empty(), "abholen")
	ok(not Quests.claim_ongoing(p, "o_wellen").is_empty(), "zweiter Rang")
	eq(Quests.claim_ongoing(p, "o_wellen"), {}, "dritter noch offen")
	eq(Quests.ongoing(p)[0]["target"], 90, "nächstes Ziel")
	eq(Quests.claimable_count(p, NOW), 0, "Abzeichen")


func test_erfolge() -> void:
	var p := Profile.new()
	p.best_wave = 11
	p.monsters["moosling"]["stage"] = 2
	eq(Achievements.value(p, "evolutions"), 1, "aus dem Zustand")
	eq(Achievements.claimable_count(p), 2, "Wellen und Verwandlung")
	var total := 0
	while not Achievements.claim(p, "e_welle").is_empty():
		total += 1
	eq(total, 2, "Ränge 5 und 10")
	eq(p.crystals, 100 + 20 + 30, "Kristalle")
	for a: Dictionary in Achievements.list(p):
		if a["id"] == "e_welle":
			eq([a["target"], a["done"], a["complete"]], [15, false, false], "nächstes Ziel")
	p.monsters["pusteling"] = {"level": 1, "stage": 1, "shards": 0}
	ok(not Achievements.claim(p, "e_legende").is_empty(), "legendär")
	eq(Achievements.claim(p, "e_legende"), {}, "nur einmal")
