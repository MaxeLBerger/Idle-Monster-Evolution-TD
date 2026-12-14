extends TestCase

const PATH := "user://test_meta_speichern.json"


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func test_alles_uebersteht_speichern() -> void:
	SaveStore.delete(PATH)
	var p := Profile.new()
	p.gold = 4321
	p.account_xp = 700
	p.buildings = {"truhe": 2}
	p.stats = {"waves": 40}
	p.achievements = {"e_welle": 2}
	p.quest_tiers = {"o_wellen": 1}
	p.idle_carry = {"gold": 0.25}
	p.summons_since_legendary = 12
	p.tutorial = {"seen": ["weiter"], "done": false}
	Quests.refresh(p, 1_800_000_000)
	ok(p.save(PATH), "speichern")
	ok(p.save(PATH), "erneut speichern")
	var q := Profile.load_from(PATH)
	eq(JSON.stringify(q.to_dict()), JSON.stringify(Profile.load_from(PATH).to_dict()), "stabil")
	for key: String in ["gold", "account_xp", "buildings", "stats", "achievements", "quest_tiers", "idle_carry",
			"summons_since_legendary", "tutorial", "monsters", "team", "last_seen"]:
		eq(q.get(key), p.get(key), key)
	eq(q.daily["ids"], p.daily["ids"], "Tagesaufgaben")
	SaveStore.delete(PATH)


func test_stand_version_1_bleibt_ladbar() -> void:
	SaveStore.delete(PATH)
	_write(PATH, JSON.stringify({
		"version": 1, "gold": 5000, "essence": 40, "crystals": 70, "best_wave": 14, "last_collect": 1000,
		"summons_since_rare": 4, "buildings": {"forschung": 2},
		"monsters": {"moosling": {"level": 12, "stage": 2, "shards": 30}, "kiesling": {"level": 3, "stage": 1, "shards": 0}},
		"team": ["moosling", "kiesling", "glutfunk", "troepfling"],
	}))
	var p := Profile.load_from(PATH)
	eq([p.gold, p.essence, p.crystals, p.best_wave], [5000, 40, 70, 14], "Währungen")
	eq(p.monsters["moosling"], {"level": 12, "stage": 2, "shards": 30}, "Monster")
	eq(p.team, ["moosling", "kiesling", "glutfunk", "troepfling"], "Team bleibt")
	ok(AccountLevel.level(p) >= 3, "Rang aus Fortschritt: %d" % AccountLevel.level(p))
	ok(not TutorialGuide.is_active(p), "keine Führung für Alte")
	eq(p.last_seen, 1000, "Uhr")
	eq(p.to_dict()["version"], Profile.VERSION, "neue Version")
	SaveStore.delete(PATH)


func test_kaputte_werte_stuerzen_nicht_ab() -> void:
	var p := Profile.new()
	p.from_dict({"gold": "viel", "essence": -5, "monsters": [1, 2], "team": "alle", "buildings": 7,
		"stats": {"waves": "x"}, "daily": 3, "tutorial": [], "account_xp": null, "version": "?"})
	eq([p.gold, p.essence, p.account_xp], [150, 0, 0], "Vorgaben")
	eq(p.team, ["moosling", "glutfunk", "troepfling"], "Team")
	Quests.daily(p, 1_800_000_000)
	Progression.collect_idle(p, 1_800_000_000)
	ok(true, "läuft weiter")
	p.from_dict({"version": 2, "monsters": {"moosling": {"level": 999, "stage": 9, "shards": -1}}, "team": ["nichts"]})
	eq(p.monsters["moosling"], {"level": Progression.MAX_LEVEL, "stage": 3, "shards": 0}, "begrenzt")
	eq(p.team.size(), 3, "Team nie leer")


func test_neuere_version_verliert_nichts() -> void:
	SaveStore.delete(PATH)
	_write(PATH, JSON.stringify({"version": 9, "gold": 77, "zukunft": {"a": 1}, "monsters": {"neuling": {"level": 4}}}))
	var p := Profile.load_from(PATH)
	ok(FileAccess.file_exists(PATH + ".v9"), "Original aufgehoben")
	p.save(PATH)
	var data := SaveStore.read_json(PATH)
	ok(data.has("zukunft"), "unbekannter Schlüssel")
	ok((data["monsters"] as Dictionary).has("neuling"), "unbekanntes Monster")
	eq(int(data["gold"]), 77, "Gold")
	SaveStore.delete(PATH)
	DirAccess.remove_absolute(PATH + ".v9")


func test_kaputte_datei_faellt_auf_sicherung_zurueck() -> void:
	SaveStore.delete(PATH)
	var p := Profile.new()
	p.gold = 111
	p.save(PATH)
	p.gold = 222
	p.save(PATH)
	_write(PATH, "{halb")
	eq(Profile.load_from(PATH).gold, 111, "Sicherung")
	ok(FileAccess.file_exists(PATH + ".defekt"), "Original aufgehoben")
	# Die kaputte Datei darf die gute Sicherung nicht ersetzen.
	Profile.load_from(PATH).save(PATH)
	eq(int((SaveStore.read_json(PATH + ".bak"))["gold"]), 111, "Sicherung intakt")
	SaveStore.delete(PATH)


func test_absturz_beim_speichern_und_neuanfang() -> void:
	SaveStore.delete(PATH)
	_write(PATH + ".neu", JSON.stringify({"version": 2, "gold": 333}))
	eq(Profile.load_from(PATH).gold, 333, "fertige Zwischendatei")
	SaveStore.delete(PATH)
	var p := Profile.new()
	p.gold = 444
	p.save(PATH)
	p.save(PATH)
	DirAccess.remove_absolute(PATH)
	eq(Profile.load_from(PATH).gold, 150, "gelöschter Stand fängt neu an")
	SaveStore.delete(PATH)


func test_einstellungen() -> void:
	var path := "user://test_meta_einstellungen.json"
	SaveStore.delete(path)
	var s := GameSettings.load_from(path)
	eq([s.volume_master, s.calm_motion, s.quality], [1.0, false, "auto"], "Vorgaben")
	eq([s.effective_quality(true), s.effective_quality(false)], ["mittel", "hoch"], "auto")
	s.volume_music = 0.25
	s.calm_motion = true
	s.quality = "niedrig"
	ok(s.save(path), "speichern")
	var t := GameSettings.load_from(path)
	eq(t.to_dict(), s.to_dict(), "geladen")
	t.from_dict({"volume_sfx": 7, "quality": "ultra", "calm_motion": "ja"})
	eq([t.volume_sfx, t.quality, t.calm_motion], [1.0, "niedrig", true], "begrenzt")
	eq(GameSettings.to_db(0.0), -80.0, "stumm")
	SaveStore.delete(path)
