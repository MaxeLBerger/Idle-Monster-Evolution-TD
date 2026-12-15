extends TestCase
## Die 5-Akte-Kampagne: 15 Karten, Sterne, Akt-Truhen, Relikte, neue Monster, Bosse, Geröll und Weltkarte.


func test_fuenfzehn_karten_in_fuenf_akten() -> void:
	eq(MapData.ids().size(), 15, "genau 15 Karten")
	eq(CampaignCatalog.ACTS.size(), 5, "genau 5 Akte")
	var seen: Dictionary = {}
	for act: Dictionary in CampaignCatalog.ACTS:
		var maps: Array = act["maps"]
		eq(maps.size(), 3, "Akt %d hat drei Karten" % int(act["id"]))
		for id: String in maps:
			ok(MapData.MAPS.has(id), "Karte bekannt: " + id)
			ok(not seen.has(id), "eindeutig: " + id)
			seen[id] = true
			var m := MapData.new(id)
			ok(CampaignCatalog.wave_groups(id, 1).size() > 0, id + " hat Wellen")
			ok(m.campaign_waves >= 8, id + " Wellenanzahl")
	eq(seen.size(), 15, "alle 15 Karten abgedeckt")


func test_sterne_akt_truhen_und_idle_bonus() -> void:
	var p := Profile.new()
	ok(CampaignProgress.is_unlocked(p, "quellwiese"), "Startkarte offen")
	ok(not CampaignProgress.is_unlocked(p, "muehlenbach"), "Folgekarte noch gesperrt")
	var base_gold := float(IdleChest.rate(p)["gold"])
	var res := CampaignProgress.record_battle(p, "quellwiese", 10, 20, false, ["nebling", "nebelfuerst"])
	eq(int(res["stars_earned"]), 3, "perfekte 3 Sterne")
	ok(bool(res["first_clear"]), "Erstabschluss")
	ok(CampaignProgress.is_unlocked(p, "muehlenbach"), "nächster Ort freigeschaltet")
	ok(p.seen_enemies.has("nebelfuerst"), "Chronik gemerkt")
	ok(float(IdleChest.rate(p)["gold"]) > base_gold * 1.05, "Sterne steigern Idle-Ertrag")
	ok(CampaignProgress.can_claim_chest(p, 1, 0), "3-Sterne-Truhe bereit")
	var chest := CampaignProgress.claim_chest(p, 1, 0)
	ok(int(chest["crystals"]) > 0, "Truhen-Kristalle erhalten")
	ok(not CampaignProgress.can_claim_chest(p, 1, 0), "nicht doppelt abholbar")


func test_akt_boss_schenkt_garantiertes_monster_und_relikt() -> void:
	var p := Profile.new()
	p.map_stars = {"quellwiese": 3, "muehlenbach": 3}
	ok(not p.monsters.has("rankling"), "Rankling noch nicht im Besitz")
	var res := CampaignProgress.record_battle(p, "sonnenhang", 10, 20)
	eq(String(res["new_monster"]), "rankling", "Akt-I-Boss schenkt Rankling")
	ok(p.monsters.has("rankling"), "Rankling im Stall")
	eq(CampaignProgress.act_stars(p, 1), 9, "Akt I voll")
	var chest := CampaignProgress.claim_chest(p, 1, 2)
	eq(String(chest["relic"]), "muehlenstein", "9-Sterne-Truhe schenkt Relikt")
	eq(p.active_relic, "muehlenstein", "erstes Relikt automatisch aktiv")


func test_geroell_relikte_und_mehrfach_pfade() -> void:
	var sim := BattleSim.new(MapData.new("basaltbruecke"), {"glutfunk": {"stage": 2, "level": 5}})
	ok(sim.is_rubble(6), "Geröllplatz blockiert")
	ok(not sim.can_place("glutfunk", 6), "kann dort noch nicht bauen")
	ok(sim.set_relic("muehlenstein"), "Relikt gesetzt")
	eq(sim.tau, BattleSim.START_TAU + 60, "Mühlenstein gibt +60 Tau")
	ok(sim.clear_rubble(6), "Geröll geräumt")
	ok(not sim.is_rubble(6) and sim.can_place("glutfunk", 6), "jetzt bebaubar")
	sim.start_wave()
	for i in 120:
		sim.tick(1.0 / 60.0)
	ok(sim.enemies.any(func(e: EnemyUnit) -> bool: return e.path_index == 1), "Gegner laufen über zweiten Pfad")


func test_neue_monster_mechaniken_und_akt_bosse() -> void:
	# Frostling friert nach 4 Treffern ein
	var sim := BattleSim.new(MapData.new(), {"frostling": {"stage": 1, "level": 1}, "bernling": {"stage": 1, "level": 1},
		"zunderling": {"stage": 1, "level": 1}, "glimmer": {"stage": 1, "level": 1}})
	sim.tau = 10000
	sim.wave = 1
	sim.wave_active = true
	sim.open_waves.append(1)
	var frost := sim.place("frostling", 2)
	var klotz: EnemyUnit = sim.call("_spawn", "klotz", 1, 16.0)
	klotz.max_hp = 5000.0
	klotz.hp = 5000.0
	for i in 4:
		sim.damage_enemy(klotz, 20.0, frost)
	ok(klotz.stun_left > 0.5, "Frostling friert nach 4 Treffern ein")
	# Gischtkoloss spaltet sich in 2 Gischtkerne
	var koloss: EnemyUnit = sim.call("_spawn", "gischtkoloss", 1, 12.0)
	for i in 4:
		sim.damage_enemy(koloss, 100000.0, frost)
	ok(not koloss.alive, "Gischtkoloss besiegt")
	ok(sim.enemies.any(func(e: EnemyUnit) -> bool: return e.id == "gischtkern"), "spaltet sich in Gischtkerne")
	# Uralter Nebelfürst hat 4 Phasen
	var endboss: EnemyUnit = sim.call("_spawn", "nebelfuerst_erwacht", 1, 10.0)
	eq(endboss.phase, 1, "Startphase 1")
	sim.damage_enemy(endboss, 100000.0, frost)
	eq(endboss.phase, 2, "Phase 2")
	sim.damage_enemy(endboss, 100000.0, frost)
	eq(endboss.phase, 3, "Phase 3")
	sim.damage_enemy(endboss, 100000.0, frost)
	eq(endboss.phase, 4, "Phase 4")


func test_weltkarte_und_chronik_oeffnen_sauber() -> void:
	var p := Profile.new()
	p.map_stars["quellwiese"] = 3
	p.relics = ["muehlenstein"]
	p.active_relic = "muehlenstein"
	p.seen_enemies = ["nebling", "nebelhirsch"]
	var screen := TalMapScreen.new(p, "quellwiese")
	eq(screen.choose_buttons.size(), 15, "15 Knoten auf der Weltkarte")
	screen.inspect("sonnenhang")
	ok(not screen.choose("sonnenhang"), "noch gesperrt")
	ok(screen.choose("muehlenbach"), "offen nach Sieg auf Quellwiese")
	screen.free()
	var chronik := TalChronicleScreen.new(p)
	ok(chronik != null, "Chronik öffnet")
	chronik.free()
