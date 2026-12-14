extends TestCase
## Anzeigen zu den neuen Regeln: Fähigkeiten, Karten, Aufgaben, Zehnfach, Führung.


func _fresh_settings() -> void:
	TalSettings.path = "user://test_ui_einstellungen.cfg"
	for file: String in [TalSettings.path, TalSettings.shared_path()]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	TalSettings.reset_cache()
	TalSession.sim = null


## Stand ohne Führung. Ohne Angabe ist alles freigeschaltet.
func _profile(rank: int = 0) -> Profile:
	var p := Profile.new()
	if rank == 0:
		for id: String in AccountLevel.UNLOCKS:
			rank = maxi(rank, AccountLevel.required_level(id))
	p.account_xp = AccountLevel.total_xp_for(rank)
	p.tutorial = {"seen": [], "done": true}
	return p


func _hub(p: Profile) -> Hub:
	_fresh_settings()
	var hub := Hub.new()
	hub.show_title = false
	hub.open(p, "")
	return hub


## Anzeige mit verwandeltem Moosling auf Platz 1, Befehle wie in main.gd verbunden.
func _hud(p: Profile) -> Array:
	_fresh_settings()
	p.monsters["moosling"]["stage"] = 2
	p.monsters["moosling"]["level"] = 12
	TalSession.profile = p
	var sim := BattleSim.new(MapData.new(), p.battle_team())
	var hud := Hud.new()
	hud.bind(sim)
	hud.ability_requested.connect(func(slot: int) -> void: sim.cast_ability(slot))
	hud.priority_requested.connect(func(slot: int) -> void: sim.cycle_priority(slot))
	hud.autocast_requested.connect(func(slot: int, on: bool) -> void: sim.set_autocast(slot, on))
	hud.mend_requested.connect(func() -> void: sim.mend())
	sim.tau = 2000
	sim.place("moosling", 1)
	sim.place("glutfunk", 2)
	return [hud, sim]


func test_platzfenster_zielwahl_und_selbstausloeser() -> void:
	var setup := _hud(_profile())
	var hud: Hud = setup[0]
	var sim: BattleSim = setup[1]
	var monster: MonsterUnit = sim.monsters[1]
	hud.show_slot(1)
	var panel := hud.slot_panel
	ok(panel.priority_button.text.contains("Vorderster"), "Ziel steht am Knopf")
	panel.priority_button.pressed.emit()
	eq(monster.priority, 1, "nächstes Ziel")
	ok(panel.priority_button.text.contains("Hinterster"), "Knopf zieht nach")
	ok(monster.autocast, "von Haus aus an")
	panel.autocast_button.pressed.emit()
	ok(not monster.autocast, "ausgeschaltet")
	ok(panel.autocast_button.text.contains("aus"), "Knopf sagt es")
	ok(panel.ability_button.visible and panel.ability_button.disabled, "ohne Welle nicht auslösbar")
	hud.show_slot(2)
	ok(not panel.ability_button.is_visible_in_tree() or not panel.ability_button.get_parent().visible, "erste Stufe ohne Fähigkeit")
	hud.free()


func test_quelle_staerken_nur_wenn_es_etwas_bringt() -> void:
	var setup := _hud(_profile())
	var hud: Hud = setup[0]
	var sim: BattleSim = setup[1]
	ok(not hud.mend_button.visible, "bei voller Quelle versteckt")
	sim.lives = 15
	sim.resources_changed.emit()
	ok(hud.mend_button.visible and not hud.mend_button.disabled, "jetzt angeboten")
	hud.mend_button.pressed.emit()
	eq(sim.lives, 16, "ein Leben zurück")
	sim.tau = 0
	sim.resources_changed.emit()
	ok(hud.mend_button.disabled, "ohne Tau gesperrt")
	hud.free()


func test_fuehrung_im_kampf_folgt_dem_schritt() -> void:
	var p := _profile()
	p.tutorial = {"seen": ["willkommen", "aufbrechen"], "done": false}
	var setup := _hud(p)
	var hud: Hud = setup[0]
	hud.refresh_guide()
	eq(hud.guide.step_id, "aufstellen")
	TutorialGuide.notify(p, "monster_placed")
	hud.refresh_guide()
	eq(hud.guide.step_id, "welle")
	ok(hud.guide.target == hud.wave_button, "zeigt auf den Wellenknopf")
	hud.guide.skip_button.pressed.emit()
	ok(not hud.guide.visible and not TutorialGuide.is_active(p), "Führung beendet")
	hud.free()
	TalSession.profile = null


func test_gegner_gegen_eigene_elemente() -> void:
	var preview: Array = [{"id": "a", "count": 2, "weak": [], "resist": ["wald"]}, {"id": "b", "count": 5, "weak": ["feuer"], "resist": []}]
	eq(TalInfo.advantage("feuer", preview), 1, "anfällig")
	eq(TalInfo.advantage("wald", preview), 0, "Minderheit hält stand")
	preview[0]["count"] = 9
	eq(TalInfo.advantage("wald", preview), -1, "Mehrheit hält stand")
	eq(TalInfo.ability_info("moosling", 1)["from"], 2, "Fähigkeit kommt noch")
	eq(TalInfo.ability_info("moosling", 2)["from"], 0, "Fähigkeit ist da")


func test_karte_waehlen_nur_wenn_offen() -> void:
	var p := _profile()
	var hub := _hub(p)
	var screen := hub.open_maps()
	ok(screen.choose_buttons["wasserfallklamm"].disabled, "gesperrt")
	ok(screen.choose_buttons["wasserfallklamm"].text.contains("10"), "mit Grund")
	ok(not screen.choose("wasserfallklamm"), "abgelehnt")
	eq(hub.selected_map, MapData.DEFAULT_ID)
	hub.close_screens()
	p.best_wave = 12
	ok(hub.select_map("wasserfallklamm"), "jetzt offen")
	eq(hub.selected_map, "wasserfallklamm")
	ok(hub.lager.map_button.text.contains("Wasserfallklamm"), "Knopf nennt sie")
	hub.open(p, "")
	eq(hub.selected_map, "wasserfallklamm", "gemerkt")
	p.best_wave = 0
	hub.open(p, "")
	eq(hub.selected_map, MapData.DEFAULT_ID, "neuer Stand fällt zurück")
	hub.free()


func test_aufgaben_ab_rang_und_abholen() -> void:
	var locked := _hub(_profile(1))
	ok(locked.open_quests() == null, "noch gesperrt")
	locked.free()
	var p := _profile()
	p.stats = {"kills": 500}
	var hub := _hub(p)
	ok(TalInfo.quest_badge(p, TalMeta.now()) > 0, "es wartet etwas")
	var saved: Array[int] = [0]
	hub.profile_changed.connect(func() -> void: saved[0] += 1)
	var screen := hub.open_quests()
	screen.show_tab("erfolge")
	var id := ""
	for entry: Dictionary in Achievements.list(p):
		if entry["done"]:
			id = entry["id"]
			break
	var before := p.crystals
	ok(not screen.claim(id).is_empty(), "abgeholt")
	ok(p.crystals > before, "Kristalle gutgeschrieben")
	eq(saved[0], 1, "gemeldet")
	hub.free()


func test_zehn_rufe() -> void:
	var p := _profile()
	p.crystals = Summoning.TEN_COST
	var hub := _hub(p)
	hub.rng.seed = 7
	var screen: TalSummonScreen = hub.open_way("beschwoeren")
	ok(not screen.ten_button.disabled, "frei")
	screen.ten_button.pressed.emit()
	eq(screen.last_results.size(), 10, "zehn Ergebnisse")
	eq(p.crystals, 0, "bezahlt")
	screen.close_reveal()
	ok(screen.ten_button.disabled, "zu wenig Kristalle")
	hub.free()


func test_neuer_stand_wird_gefuehrt() -> void:
	var p := Profile.new()
	var hub := _hub(p)
	hub.refresh_guide()
	eq(hub.guide.step_id, "willkommen")
	hub.guide.next_button.pressed.emit()
	eq(hub.guide.step_id, "aufbrechen")
	ok(hub.guide.target == hub.lager.buttons["kampf"], "zeigt auf den Kampf")
	ok(not hub.guide.next_button.visible, "hier zählt die Tat")
	hub.free()


func test_neues_nach_dem_kampf() -> void:
	eq(TalInfo.maps_between(7, 12), ["Wasserfallklamm"] as Array[String])
	eq(TalInfo.maps_between(12, 12).size(), 0)
	var rank := AccountLevel.required_level("beschwoeren")
	ok(TalInfo.unlocked_between(rank - 1, rank).size() > 0, "der Aufstieg bringt etwas")
	var p := _profile(1)
	var before := TalInfo.snapshot(p)
	var sim := BattleSim.new(MapData.new(), p.battle_team())
	sim.waves_cleared = 3
	Progression.apply_battle(p, 3, 100)
	var result := TalInfo.battle_result(before, p, sim)
	ok(int(result["xp"]) > 0, "Erfahrung ausgewiesen")


func test_grafikstufe_wird_geteilt() -> void:
	_fresh_settings()
	var screen := TalSettingsScreen.new()
	screen.quality_buttons["niedrig"].pressed.emit()
	eq(GameSettings.load_from(TalSettings.shared_path()).quality, "niedrig")
	screen.free()
	_fresh_settings()


func test_blase_weicht_dem_platzfenster_aus() -> void:
	var area := Vector2(1600, 900)
	var aim := Rect2(1300, 780, 270, 110)
	# Maße wie im Spiel: das Platzfenster endet oberhalb des Wellenknopfs.
	var panel := Rect2(1160, 150, 420, 480)
	var at := TalGuide.bubble_position(area, Vector2(460, 180), aim, panel)
	ok(not Rect2(at, Vector2(460, 180)).intersects(panel), "frei vom Fenster")
	ok(not Rect2(at, Vector2(460, 180)).intersects(aim), "Ziel bleibt sichtbar")


func test_verwandlungspreis_kommt_aus_den_regeln() -> void:
	var p := _profile()
	p.monsters["glutfunk"]["stage"] = 2
	var wanted := Progression.evolve_requirements(p, "moosling")
	var needs := TalMeta.evolve_needs(p, "moosling")
	eq(needs.size(), 3, "Level, Essenz, Splitter")
	eq(needs[1]["need"], int(wanted["essence"]["need"]), "Essenzpreis")

