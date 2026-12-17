extends TestCase


func test_speichern_und_laden() -> void:
	var path := "user://test_meta_basis.json"
	var p := Profile.new()
	p.gold = 999
	ok(p.save(path), "speichern")
	eq(Profile.load_from(path).gold, 999, "Gold")
	DirAccess.remove_absolute(path)


func test_truhe_ist_gedeckelt() -> void:
	var p := Profile.new()
	p.last_collect = 1000
	eq(Progression.idle_reward(p, 1000 + 100 * 3600)["seconds"], Progression.IDLE_CAP_SECONDS, "Deckel")


func test_zehnte_beschwoerung_ist_selten() -> void:
	var p := Profile.new()
	p.crystals = Progression.SUMMON_COST
	p.summons_since_rare = Progression.PITY - 1
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var result := Progression.summon(p, rng)
	ok(int(MonsterCatalog.ALL[result["id"]]["rarity"]) >= 1, "Seltenheit")
