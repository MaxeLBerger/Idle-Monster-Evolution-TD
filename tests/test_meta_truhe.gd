extends TestCase

const NOW := 1_800_000_000
const HOUR := 3600


func _away(hours: int) -> Profile:
	var p := Profile.new()
	p.best_wave = 10
	p.last_collect = NOW - hours * HOUR
	p.last_seen = p.last_collect
	return p


func test_aufschluesselung_ergibt_die_summe() -> void:
	var p := _away(3)
	p.buildings = {"truhe": 3}
	p.idle_carry = {"gold": 0.9, "essence": 0.9}
	var r := Progression.idle_reward(p, NOW + 137)
	var gold := 0
	var essence := 0
	for line: Dictionary in r["lines"]:
		gold += int(line["gold"])
		essence += int(line["essence"])
	eq([gold, essence], [r["gold"], r["essence"]], "Zeilen")
	eq(r["lines"].size(), 3, "Grund, Welle, Truhe")
	ok(int(r["gold"]) > 3 * 420, "Bonus zählt")


func test_vorschau_aendert_nichts_und_leeren_bringt_genau_das() -> void:
	var p := _away(5)
	var before := p.to_dict()
	var shown := Progression.idle_reward(p, NOW)
	eq(p.to_dict(), before, "unverändert")
	var got := Progression.collect_idle(p, NOW)
	eq([got["gold"], got["essence"]], [5 * 420, 5 * 7], "Ertrag")
	eq(got["gold"], shown["gold"], "wie angezeigt")
	eq(p.gold, 150 + 5 * 420, "gutgeschrieben")
	eq(p.monsters["moosling"]["shards"] + p.monsters["glutfunk"]["shards"] + p.monsters["troepfling"]["shards"], 2, "Splitter")
	eq(p.stat("chests"), 1, "gezählt")
	eq(Progression.collect_idle(p, NOW)["gold"], 0, "kein zweites Mal")


func test_haeufiges_leeren_verschluckt_nichts() -> void:
	var p := _away(0)
	p.best_wave = 0
	var gold := 0
	var essence := 0
	for i in range(1, 361):
		var r := Progression.collect_idle(p, NOW + i * 20)
		gold += int(r["gold"])
		essence += int(r["essence"])
	ok(absi(gold - 240) <= 1, "Gold nach 2 h: %d" % gold)
	ok(absi(essence - 4) <= 1, "Essenz nach 2 h: %d" % essence)
	eq(p.stat("chests"), 0, "Mini-Leeren zählt nicht für Aufgaben")


func test_deckel() -> void:
	var r := Progression.idle_reward(_away(100), NOW)
	eq([r["seconds"], r["capped"], r["full_in"]], [8 * HOUR, true, 0], "Deckel")


func test_zurueckgestellte_uhr_bringt_nichts() -> void:
	var p := _away(1)
	Progression.collect_idle(p, NOW)
	# vorstellen, leeren, zurückstellen, wieder vorstellen
	Progression.collect_idle(p, NOW + 8 * HOUR)
	var back := Progression.collect_idle(p, NOW)
	eq([back["gold"], back["clock_warning"]], [0, true], "zurückgestellt")
	eq(Progression.collect_idle(p, NOW + 8 * HOUR)["gold"], 0, "nicht doppelt")
	eq(Progression.collect_idle(p, NOW + 9 * HOUR)["gold"], 420, "danach wieder normal")


func test_versehentlich_weit_vorgestellt_sperrt_nicht_ewig() -> void:
	var p := _away(1)
	Progression.collect_idle(p, NOW + 365 * 24 * HOUR)
	eq(Progression.collect_idle(p, NOW)["gold"], 0, "erst nichts")
	var later := Progression.collect_idle(p, NOW + GameClock.MAX_LOCKOUT + HOUR)
	eq(later["gold"], 420, "nach höchstens drei Tagen wieder")


func test_erster_start_bringt_nichts() -> void:
	var p := Profile.new()
	eq(Progression.collect_idle(p, NOW)["gold"], 0, "kein Geschenk")
	eq(p.last_collect, NOW, "Zeit gemerkt")
