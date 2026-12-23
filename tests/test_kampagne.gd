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
	sim.wave = 3 # Ab der vierten Welle greifen beide Arme gleichzeitig an.
	sim.start_wave()
	for i in 240:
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
	eq(screen.choose_buttons.size(), 15, "15 Orts-Karten in der Kampagne")
	eq(screen.world_pins.size(), 15, "15 Direktwahl-Pins in der Reiseleiste")
	ok(screen.goal_button.visible, "Schnellziel sichtbar auf erledigter Karte")
	screen.goal_button.pressed.emit()
	eq(screen.selected, "muehlenbach", "Nächstes Ziel springt auf empfohlene Karte")
	ok(not screen.goal_button.visible, "auf dem Ziel selbst ausgeblendet")
	screen.inspect("sonnenhang")
	ok(not screen.choose("sonnenhang"), "noch gesperrt")
	# Alle 5 Akte über die Reiseleiste direkt erreichbar
	(screen.world_pins["urquelle"] as Button).pressed.emit()
	eq(screen.selected, "urquelle", "Direktsprung nach Akt V")
	ok((screen.choose_buttons["urquelle"] as Button).visible, "Akt-V-Karte im Panorama sichtbar")
	ok(not (screen.choose_buttons["quellwiese"] as Button).visible, "fremder Akt ausgeblendet")
	# Akt-Truhe öffnet mit sichtbarer Rückmeldung
	(screen.world_pins["quellwiese"] as Button).pressed.emit()
	ok(CampaignProgress.can_claim_chest(p, 1, 0), "3-Sterne-Truhe in Akt I abholbar")
	screen._claim_chest(0)
	ok(CampaignProgress.is_chest_claimed(p, 1, 0), "Truhe verbucht")
	ok(screen._chest_toast.visible and not screen._chest_toast.text.is_empty(), "Belohnung gemeldet")
	ok(screen.choose("muehlenbach"), "offen nach Sieg auf Quellwiese")
	screen.free()

	# Layout-Breite: keine der 15 Karten darf 1600 px sprengen.
	var root_box := Control.new()
	root_box.size = Vector2(1600, 900)
	var fit_screen := TalMapScreen.new(p, "quellwiese")
	root_box.add_child(fit_screen)
	fit_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for id: String in MapData.ids():
		fit_screen.inspect(id)
		var min_sz := fit_screen.get_combined_minimum_size()
		ok(min_sz.x <= 1600.0 and min_sz.y <= 900.0, id + " passt sauber in 1600x900: " + str(min_sz))
	root_box.free()

	var chronik := TalChronicleScreen.new(p)
	ok(chronik != null and chronik.enemy_portrait != null, "Chronik öffnet mit 3D-Porträt")
	chronik.select_enemy("nebelhirsch")
	ok(chronik.enemy_portrait.interactive, "entdeckter Boss ist in 3D drehbar")
	chronik.select_enemy("nebelfuerst_erwacht")
	ok(not chronik.enemy_portrait.interactive, "unentdeckter Boss als Silhouette")
	chronik.show_tab("relikte")
	chronik.show_tab("tagebuch")
	chronik.free()


func test_nach_dem_sieg_ist_die_naechste_karte_gewaehlt() -> void:
	TalSettings.path = "user://test_kampagne_einstellungen.cfg"
	TalSettings.reset_cache()
	TalSession.sim = null
	var p := Profile.new()
	p.tutorial = {"seen": [], "done": true}
	var hub := Hub.new()
	hub.show_title = false
	hub.open(p, "")
	# 1-1 bis 2-1: der erste Sieg öffnet spätere Karten schon mit, und nach 1-3 wechselt der Akt.
	for step: Array in [["quellwiese", "muehlenbach"], ["muehlenbach", "sonnenhang"], ["sonnenhang", "wasserfallklamm"]]:
		var waves := MapData.new(step[0]).campaign_waves
		var sim := BattleSim.new(MapData.new(step[0]), p.battle_team())
		TalSession.begin(sim)
		sim.waves_cleared = waves
		Progression.apply_battle(p, waves, 220, {"map_id": step[0], "lives": 20})
		p.set_meta("reise_von", step[0])
		hub.close_screens()
		hub.open(p, "")
		eq(hub.selected_map, step[1], "Lager nennt die nächste Karte")
		(hub.current_screen() as TalResultScreen).close()
		var screen := hub.open_way("kampf") as TalMapScreen
		screen.start_journey()
		eq(screen.selected, step[1], "Kampagne nach Sieg auf " + step[0])
		screen.close()
	# Wer eine geschaffte Karte noch einmal spielt, bleibt dort.
	var again := BattleSim.new(MapData.new("quellwiese"), p.battle_team())
	hub.select_map("quellwiese")
	TalSession.begin(again)
	again.waves_cleared = 10
	Progression.apply_battle(p, 10, 220, {"map_id": "quellwiese", "lives": 20})
	hub.close_screens()
	hub.open(p, "")
	eq(hub.selected_map, "quellwiese", "Wiederholung ändert die Auswahl nicht")
	hub.free()


func test_in_den_kampf_fuehrt_e2e_durch_kampagne_team_und_mondlicht() -> void:
	TalSettings.path = "user://test_kampagne_einstellungen.cfg"
	TalSettings.reset_cache()
	TalSession.sim = null
	var p := Profile.new()
	var hub := Hub.new()
	hub.show_title = false
	hub.open(p, "")
	# Führung zeigt im Lager auf In den Kampf und wechselt in der Kampagne auf den Aufbruch-Knopf
	hub.refresh_guide()
	hub.guide.next_button.pressed.emit()
	eq(hub.guide.step_id, "aufbrechen")
	var map_screen := hub.open_way("kampf") as TalMapScreen
	ok(map_screen != null, "In den Kampf öffnet Kampagnen-Übersicht")
	eq(hub.guide.target, map_screen.fight_button, "Führung zeigt in der Kampagne auf den Startknopf")

	# Team-Anpassung direkt aus der Kampagne und Rückkehr
	map_screen.team_button.pressed.emit()
	var monsters := hub.current_screen() as TalMonsterScreen
	ok(monsters != null and not map_screen.visible, "Monster-Team öffnet über der Kampagne")
	monsters.close()
	ok(map_screen.visible and hub.current_screen() == map_screen, "nahtlos zurück in der Kampagne")

	# Sieg auf 1-1 schaltet 1-2 frei, rückt die Vorauswahl vor und bietet Mondlicht ohne <null>
	var sim := BattleSim.new(MapData.new("quellwiese"), p.battle_team())
	TalSession.begin(sim)
	sim.waves_cleared = 10
	sim.lives = 20
	Progression.apply_battle(p, 10, 220, {"map_id": "quellwiese", "lives": 20})
	hub.close_screens()
	hub.open(p, "")
	eq(hub.selected_map, "muehlenbach", "Vorauswahl rückt nach Erstabschluss automatisch auf 1-2 vor")
	var result_screen := hub.current_screen() as TalResultScreen
	ok(result_screen != null and result_screen.campaign_button != null, "Ergebnis bietet Kampagnen-Knopf")
	result_screen.close()

	# Mondlicht-Prüfung setzt Namen und Beschreibung sauber für die Kampfanzeige
	var ml_screen := hub.open_way("kampf") as TalMapScreen
	ml_screen.inspect("quellwiese")
	ml_screen._moonlight_mode_btn.pressed.emit()
	ok(ml_screen.moonlight, "Mondlicht-Prüfung gewählt")
	var battle_args: Array = []
	ml_screen.battle_started.connect(func(id: String, is_ml: bool) -> void: battle_args.assign([id, is_ml]))
	ml_screen.fight_button.pressed.emit()
	eq(battle_args, ["quellwiese", true], "Mondlicht-Kampf gemeldet")

	var ml_info: Dictionary = CampaignCatalog.stage_info("quellwiese")["moonlight"]
	var ml_rule := (ml_info["rule"] as Dictionary).duplicate()
	ml_rule["name"] = ml_info["name"]
	ml_rule["text"] = ml_info["desc"]
	var ml_sim := BattleSim.new(MapData.new("quellwiese"), p.battle_team())
	ml_sim.moonlight = true
	ml_sim.set_rule(ml_rule)
	var hud := Hud.new()
	hud.bind(ml_sim)
	ok(not hud._preview_row.get_children().any(func(n: Node) -> bool:
		return n is Label and (n as Label).text.contains("null")), "kein <null> in der Mondlicht-Vorschau")
	hud.free()
	hub.free()
	DirAccess.remove_absolute(TalSettings.path)
