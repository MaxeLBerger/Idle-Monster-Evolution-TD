extends TestCase

const NOW := 1_800_000_000


func _step(p: Profile, place: String = "lager") -> String:
	return TutorialGuide.current(p, place).get("id", "")


func test_ablauf_der_ersten_minuten() -> void:
	var p := Profile.new()
	eq(_step(p), "willkommen", "Start")
	ok(TutorialGuide.notify(p, "weiter"), "weiter")
	eq(_step(p), "aufbrechen", "Kampfknopf")
	TutorialGuide.notify(p, "battle_started")
	eq(_step(p, "kampf"), "aufstellen", "setzen")
	TutorialGuide.notify(p, "monster_placed")
	eq(_step(p, "kampf"), "welle", "Welle")
	TutorialGuide.notify(p, "wave_started")
	eq(_step(p, "kampf"), "abwehren", "zusehen")
	TutorialGuide.notify(p, "wave_cleared")
	eq(_step(p, "kampf"), "kraft", "erst stärken, nicht heimkehren")
	TutorialGuide.notify(p, "monster_upgraded")
	eq(_step(p, "kampf"), "heimkehr", "heim")
	Progression.apply_battle(p, 4, 160, {"now": NOW})
	eq(_step(p), "staerken", "Level")
	ok(Progression.level_up(p, "moosling"), "Level hoch")
	eq(_step(p), "beschwoeren", "rufen")
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	Progression.summon(p, rng)
	eq(_step(p), "aufgaben", "Aufgaben")
	TutorialGuide.notify(p, "quests_opened")
	eq(_step(p), "", "fertig")
	ok(not TutorialGuide.is_active(p), "beendet")


func test_abbruch_fuehrt_zurueck_in_den_kampf() -> void:
	var p := Profile.new()
	TutorialGuide.notify(p, "battle_started")
	Progression.apply_battle(p, 0, 0, {"now": NOW})
	eq(_step(p), "aufbrechen", "noch einmal")


func test_kampf_ohne_staerken_blockiert_das_lager_nicht() -> void:
	var p := Profile.new()
	for event: String in ["battle_started", "monster_placed", "wave_started"]:
		TutorialGuide.notify(p, event)
	Progression.apply_battle(p, 4, 160, {"now": NOW})
	eq(_step(p), "staerken", "nach der Niederlage geht es im Lager weiter")


func test_reihenfolge_egal_und_nichts_blockiert() -> void:
	var p := Profile.new()
	p.gold = 0
	p.crystals = 0
	Progression.apply_battle(p, 4, 0, {"now": NOW})
	for event: String in ["weiter", "battle_started", "monster_placed", "wave_started"]:
		TutorialGuide.notify(p, event)
	p.gold = 0
	p.crystals = 0
	eq(_step(p), "aufgaben", "ohne Gold und Kristalle weiter")
	p.gold = 500
	eq(_step(p), "staerken", "sobald bezahlbar")
	ok(not TutorialGuide.notify(p, "wave_started"), "doppelt")
	ok(not TutorialGuide.notify(p, "unbekannt"), "fremdes Ereignis")
	TutorialGuide.skip(p)
	eq(_step(p), "", "übersprungen")
