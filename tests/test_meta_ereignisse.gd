extends TestCase
## Wochenereignisse: Wechsel, Ziele, Abholen, zurückgestellte Uhr und Spielstand.

const PATH := "user://test_meta_ereignisse.json"


## Ein Montag kurz nach dem Tageswechsel.
func _monday() -> int:
	var at := 1_800_000_000
	at += GameClock.seconds_until_next_day(at)
	while posmod(GameClock.day_index(at) - Events.FIRST_MONDAY, 7) != 0:
		at += GameClock.DAY
	return at + 3600


func _player() -> Profile:
	var p := Profile.new()
	p.account_xp = AccountLevel.total_xp_for(AccountLevel.required_level(Events.UNLOCK))
	return p


## Spielt so viel, dass das Ziel der laufenden Woche diesen Wert erreicht.
func _reach(p: Profile, amount: int, at: int) -> void:
	Events.record_battle(p, amount, amount, at)


func test_woche_beginnt_montags() -> void:
	var start := Events.FIRST_MONDAY * GameClock.DAY + GameClock.DAY_START_HOUR * 3600
	eq([Events.week_index(start - 1, 0), Events.week_index(start, 0)], [-1, 0], "Grenze")
	eq(Events.seconds_left(start, 0), 7 * GameClock.DAY, "volle Woche")
	eq(Events.seconds_left(start - 1, 0), 1, "letzte Sekunde")


func test_vier_ereignisse_wechseln_sich_ab() -> void:
	ok(EventCatalog.ALL.size() >= 4, "mindestens vier")
	var p := _player()
	var seen: Array = []
	for week in EventCatalog.ALL.size() + 1:
		seen.append(Events.current(p, _monday() + week * 7 * GameClock.DAY)["id"])
	eq(seen.slice(0, 4).size(), 4, "vier Wochen")
	for id: String in EventCatalog.ALL:
		ok(seen.slice(0, EventCatalog.ALL.size()).has(id), "kommt dran: " + id)
	eq(seen[0], seen[EventCatalog.ALL.size()], "dann von vorn")


func test_katalog_ist_vollstaendig() -> void:
	var known := ["hp", "speed", "count", "tau", "armor", "cooldown", "start_tau"]
	for id: String in EventCatalog.ALL:
		var def: Dictionary = EventCatalog.ALL[id]
		ok(["waves", "kills"].has(def["count"]), "Ziel " + id)
		var targets: Array = def["targets"]
		eq(targets.size(), EventCatalog.REWARDS.size(), "drei Stufen " + id)
		ok(targets[0] < targets[1] and targets[1] < targets[2], "steigend " + id)
		for key: String in def["rule"]:
			ok(known.has(key), "Regelschlüssel %s in %s" % [key, id])


func test_erst_ab_rang() -> void:
	var p := Profile.new()
	eq(Events.current(p, _monday()), {}, "gesperrt")
	eq(Events.battle_rule(p, _monday()), {}, "keine Regel")
	Events.record_battle(p, 50, 500, _monday())
	eq(p.event, {}, "nichts gezählt")
	var q := _player()
	ok(not Events.current(q, _monday()).is_empty(), "ab Rang offen")
	eq(Events.current(q, _monday())["remaining"], 7 * GameClock.DAY - 3600, "Restzeit")
	ok(Events.battle_rule(q, _monday()).has("name"), "Regel mit Namen")


func test_abholen_nur_einmal_und_nur_wenn_erreicht() -> void:
	var p := _player()
	var at := _monday()
	var target := int(Events.current(p, at)["tiers"][0]["target"])
	_reach(p, target - 1, at)
	eq(Events.claim(p, 0, at), {}, "Ziel fehlt")
	_reach(p, 1, at)
	eq(Events.claimable_count(p, at), 1, "Marke")
	var gold := p.gold
	var crystals := p.crystals
	var reward := Events.claim(p, 0, at)
	eq(p.gold - gold, int(reward["gold"]), "Gold")
	ok(p.crystals >= crystals + int(reward["crystals"]), "Kristalle")
	var after := [p.gold, p.essence, p.crystals, p.account_xp]
	eq(Events.claim(p, 0, at), {}, "kein zweites Mal")
	eq([p.gold, p.essence, p.crystals, p.account_xp], after, "Stand unverändert")
	eq(Events.claim(p, -1, at), {}, "falsche Stufe")
	eq(Events.claim(p, 3, at), {}, "falsche Stufe")


func test_wochenwechsel_schreibt_offene_stufen_genau_einmal_gut() -> void:
	var p := _player()
	p.best_wave = 10
	var at := _monday()
	var tiers: Array = Events.current(p, at)["tiers"]
	_reach(p, int(tiers[1]["target"]), at)
	Events.claim(p, 0, at)
	var gold := p.gold
	var next := at + 7 * GameClock.DAY
	var event := Events.current(p, next)
	eq(int(event["progress"]), 0, "neue Woche beginnt bei null")
	eq(p.gold - gold, int(tiers[1]["reward"]["gold"]), "nur die offene Stufe 2")
	eq(Events.claimable_count(p, next), 0, "nichts offen")
	var carried := Events.take_carried(p)
	eq(int(carried["gold"]), int(tiers[1]["reward"]["gold"]), "gemeldet")
	eq(Events.take_carried(p), {}, "nur einmal")
	Events.current(p, next + 7 * GameClock.DAY)
	eq(p.gold - gold, int(tiers[1]["reward"]["gold"]), "nicht noch einmal")


func test_zurueckgestellte_uhr_verdoppelt_nichts() -> void:
	var p := _player()
	var at := _monday() + 7 * GameClock.DAY
	var first := Events.current(p, at)
	_reach(p, int(first["tiers"][0]["target"]), at)
	ok(not Events.claim(p, 0, at).is_empty(), "abgeholt")
	var stand := [p.gold, p.crystals, p.account_xp]
	for back: int in [GameClock.DAY, 3 * GameClock.DAY, 7 * GameClock.DAY]:
		var event := Events.current(p, at - back)
		eq(event["id"], first["id"], "gleiches Ereignis nach %d s zurück" % back)
		ok(event["tiers"][0]["claimed"], "bleibt abgeholt")
		eq(Events.claim(p, 0, at - back), {}, "kein zweites Mal")
		eq([p.gold, p.crystals, p.account_xp], stand, "Stand unverändert")
		eq(Events.current(p, at)["tiers"][0]["claimed"], true, "auch nach dem Zurückstellen")


func test_weit_zurueck_und_wieder_vor_zahlt_keine_stufe_zweimal() -> void:
	var p := _player()
	var at := _monday() + 100 * GameClock.DAY
	var target := int(Events.current(p, at)["tiers"][0]["target"])
	_reach(p, target, at)
	ok(not Events.claim(p, 0, at).is_empty(), "abgeholt")
	Events.current(p, at - 60 * GameClock.DAY)
	_reach(p, target, at)
	ok(Events.current(p, at)["tiers"][0]["claimed"], "Woche bleibt abgeholt")
	eq(Events.claim(p, 0, at), {}, "kein zweites Mal")
	var stand := [p.gold, p.crystals, p.account_xp]
	Events.current(p, at + 7 * GameClock.DAY)
	eq([p.gold, p.crystals, p.account_xp], stand, "auch nicht über die Gutschrift")


func test_weit_vorgestellte_uhr_bringt_nichts_doppelt() -> void:
	var p := _player()
	var at := _monday()
	_reach(p, int(Events.current(p, at)["tiers"][0]["target"]), at)
	Events.claim(p, 0, at)
	Events.current(p, at + 100 * GameClock.DAY)
	var stand := [p.gold, p.crystals, p.account_xp]
	var event := Events.current(p, at)
	eq(int(event["progress"]), 0, "Fortschritt nicht zurück")
	eq(Events.claim(p, 0, at), {}, "nichts abzuholen")
	eq([p.gold, p.crystals, p.account_xp], stand, "Stand unverändert")


func test_kampf_zaehlt_fuer_das_ziel() -> void:
	var p := _player()
	var at := _monday()
	var kind: String = EventCatalog.ALL[Events.current(p, at)["id"]]["count"]
	Progression.apply_battle(p, 4, 100, {"now": at, "kills": 40})
	eq(int(Events.current(p, at)["progress"]), 4 if kind == "waves" else 40, "gezählt")
	Events.record_battle(p, -5, -5, at)
	eq(int(Events.current(p, at)["progress"]), 4 if kind == "waves" else 40, "nie weniger")


func test_stand_uebersteht_speichern() -> void:
	SaveStore.delete(PATH)
	var p := _player()
	var at := _monday()
	_reach(p, int(Events.current(p, at)["tiers"][0]["target"]), at)
	Events.claim(p, 0, at)
	ok(p.save(PATH), "speichern")
	var q := Profile.load_from(PATH)
	eq(q.event, p.event, "Ereignis")
	eq(Events.claim(q, 0, at), {}, "nach dem Laden kein zweites Mal")
	SaveStore.delete(PATH)


func test_alte_und_kaputte_staende() -> void:
	for version: int in [1, 2]:
		var p := Profile.new()
		p.from_dict({"version": version, "gold": 10, "best_wave": 20})
		eq(p.event, {}, "Version %d ohne Ereignis" % version)
	for raw: Variant in [7, "x", [], {"week": "x", "id": "eilnebel"}, {"week": 3}]:
		eq(Events.sanitize(raw), {}, "unbrauchbar: %s" % [raw])
	var q := _player()
	q.from_dict({"version": 2, "account_xp": q.account_xp, "event": {
		"week": 1.0, "id": "gibt_es_nicht", "progress": -4.0, "claimed": {"1": [0.0, 0, "x"], "2": 3}, "carried": 5}})
	eq(q.event, {"week": 1, "id": "gibt_es_nicht", "progress": 0, "claimed": {"1": [0]}, "carried": {}}, "gesäubert")
	ok(not Events.current(q, _monday()).is_empty(), "läuft mit dem echten Ereignis weiter")
