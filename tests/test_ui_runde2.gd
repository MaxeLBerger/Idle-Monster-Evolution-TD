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
	screen.inspect("wasserfallklamm")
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
	ok(TalInfo.quest_badge(p, GameClock.now()) > 0, "es wartet etwas")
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
	eq(TalInfo.maps_between(9, 12), ["Wasserfallklamm"] as Array[String])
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


func test_fuehrung_schickt_erst_nach_dem_ziel_heim() -> void:
	var p := _profile()
	p.tutorial = {"seen": ["weiter", "battle_started", "monster_placed", "wave_started", "wave_cleared", "monster_upgraded"], "done": false}
	var setup := _hud(p)
	var hud: Hud = setup[0]
	var sim: BattleSim = setup[1]
	sim.waves_cleared = 1
	hud.refresh_guide()
	ok(not hud.guide.visible, "nach Welle 1 keine Aufforderung zur Heimkehr")
	sim.waves_cleared = sim.map.campaign_waves
	hud.refresh_guide()
	eq(hud.guide.step_id, "heimkehr", "nach dem Kampagnenziel")
	ok(hud.guide.visible and hud.guide.bubble.visible, "mit Sprechblase")
	hud.open_pause(true)
	hud.refresh_guide()
	ok(hud.guide.target is Button and (hud.guide.target as Button).text == "Sieg heimbringen", "zeigt im Siegfenster auf den Knopf")
	ok(not hud.guide.bubble.visible, "und verdeckt dort nichts")
	hud.free()


func test_blase_liegt_im_freien_streifen() -> void:
	var area := Vector2(1600, 900)
	var size_of := Vector2(590, 120)
	# Maße wie im Spiel: Quellen-Anzeige bis 450, Tempo-Knöpfe ab 1085.
	var dock := TalGuide.strip(area, 450, 1085, 18)
	var aim := Rect2(20, 690, 500, 190)
	var at := TalGuide.bubble_position(area, size_of, aim, dock)
	ok(at.x >= 450 and at.x + size_of.x <= 1085, "zwischen Anzeige und Knöpfen")
	eq(at.y, 18.0, "ganz oben, egal wo das Ziel liegt")
	eq(TalGuide.bubble_position(area, size_of, Rect2(), dock), at, "ohne Ziel an derselben Stelle")
	ok(at.y + size_of.y <= (1.0 - CameraRig.SAFE_TOP) * 0.5 * area.y, "über dem Spielfeld")


func test_streifen_verdeckt_keinen_weg_und_keinen_bauplatz() -> void:
	var area := Vector2(1600, 900)
	var bubble := Rect2(466, 18, 605, 130)
	for map_id: String in MapData.ids():
		var map := MapData.new(map_id)
		var framing := CameraRig.fit(map.bounds, area.x / area.y)
		var view := CameraRig.view_transform(framing["focus"], framing["distance"], CameraRig.PITCH)
		var points: Array = Array(map.slots)
		for i in int(map.length() * 2.0):
			points.append(map.position_at(i * 0.5))
		for point: Vector2 in points:
			var ndc := CameraRig.to_screen(view, Vector3(point.x, 1.4, point.y), area.x / area.y)
			var screen := Vector2((ndc.x + 1.0) * 0.5 * area.x, (1.0 - ndc.y) * 0.5 * area.y)
			ok(not bubble.has_point(screen), "%s verdeckt %s" % [map_id, point])


func test_pfeiltasten_erreichen_jeden_bauplatz() -> void:
	for map_id: String in MapData.ids():
		var map := MapData.new(map_id)
		var all: Array[int] = []
		for i in map.slots.size():
			all.append(i)
		var reached: Array[int] = [Hud.next_slot(map.slots, all, -1, Vector2.RIGHT)]
		var index := 0
		while index < reached.size():
			for direction: Vector2 in Hud.ARROWS.values():
				var next := Hud.next_slot(map.slots, all, reached[index], direction)
				if not reached.has(next):
					reached.append(next)
			index += 1
		eq(reached.size(), map.slots.size(), map_id)


func test_aufstellen_nur_mit_der_tastatur() -> void:
	var setup := _hud(_profile())
	var hud: Hud = setup[0]
	var sim: BattleSim = setup[1]
	hud.slot_picked.connect(func(slot: int) -> void:
		# Wie main.gd: ein Tipp auf den Platz.
		if not hud.picked.is_empty():
			sim.place(hud.picked, slot)
		hud.show_slot(slot))
	hud.pick("troepfling")
	hud._hotkey(KEY_RIGHT)
	var slot := hud.cursor_slot
	ok(slot >= 0 and not sim.monsters.has(slot), "freier Platz angepeilt")
	hud._hotkey(KEY_ENTER)
	ok(sim.monsters.has(slot), "steht")
	eq(hud.cursor_slot, -1, "Peilung beendet")
	ok(not sim.wave_active, "Enter hat keine Welle gestartet")
	hud.show_slot(-1)
	hud._hotkey(KEY_LEFT)
	ok(sim.monsters.has(hud.selected_slot()), "ohne Wahl springen die Pfeile von Monster zu Monster")
	hud.free()
	TalSession.profile = null

func test_verwandlungspreis_kommt_aus_den_regeln() -> void:
	var p := _profile()
	p.monsters["glutfunk"]["stage"] = 2
	var wanted := Progression.evolve_requirements(p, "moosling")
	var needs := TalInfo.evolve_needs(p, "moosling")
	eq(needs.size(), 3, "Level, Essenz, Splitter")
	eq(needs[1]["need"], int(wanted["essence"]["need"]), "Essenzpreis")


func _simulate_3d_drag(target: TalPortrait, delta: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	target.forward_input(down)
	var move := InputEventMouseMotion.new()
	move.relative = delta
	target.forward_input(move)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	target.forward_input(up)


func test_3d_drehen_beim_beschwoeren_und_in_vorschauen() -> void:
	var p := _profile()
	p.crystals = Summoning.TEN_COST + Progression.SUMMON_COST
	var hub := _hub(p)
	hub.rng.seed = 11
	var screen: TalSummonScreen = hub.open_way("beschwoeren")
	ok(not screen.preview_portrait.visible, "ohne Wunschruf nur der Altar")
	ok(screen.focus_monster("flammling"), "Wunschruf gesetzt")
	ok(screen.preview_portrait.visible and screen.preview_portrait.interactive, "3D-Vorschau am Altar aktiv")
	var yaw0 := screen.preview_portrait.figure.rotation.y
	var pitch0 := screen.preview_portrait.pitch
	_simulate_3d_drag(screen.preview_portrait, Vector2(45.0, -28.0))
	ok(not is_equal_approx(screen.preview_portrait.figure.rotation.y, yaw0), "Vorschau dreht horizontal")
	ok(not is_equal_approx(screen.preview_portrait.pitch, pitch0), "Vorschau neigt vertikal in 3D")

	# Einzelruf: 3D-Bewegung direkt in der Enthüllung.
	screen.summon()
	ok(screen.reveal_portrait != null and screen.reveal_portrait.interactive, "Einzelruf hat 3D-Steuerung")
	var rev_yaw := screen.reveal_portrait.figure.rotation.y
	var rev_pitch := screen.reveal_portrait.pitch
	_simulate_3d_drag(screen.reveal_portrait, Vector2(-50.0, 24.0))
	ok(not is_equal_approx(screen.reveal_portrait.figure.rotation.y, rev_yaw), "Einzelruf dreht in 3D")
	ok(not is_equal_approx(screen.reveal_portrait.pitch, rev_pitch), "Einzelruf neigt in 3D")
	screen.close_reveal()

	# Zehnfach-Ruf: jede Kachel ist in 3D drehbar, Antippen öffnet die große 3D-Nahansicht.
	screen.summon_ten()
	eq(screen.ten_portraits.size(), 10, "alle zehn Porträts bereit")
	var tile_portrait := screen.ten_portraits[0]
	ok(tile_portrait.interactive and tile_portrait.live, "Zehnfach-Kachel lebt und reagiert")
	var tile_yaw := tile_portrait.figure.rotation.y
	_simulate_3d_drag(tile_portrait, Vector2(36.0, 18.0))
	ok(not is_equal_approx(tile_portrait.figure.rotation.y, tile_yaw), "Zehnfach-Kachel dreht direkt in 3D")
	_simulate_3d_drag(tile_portrait, Vector2.ZERO)
	ok(screen.inspect_portrait != null and screen.inspect_portrait.interactive, "Antippen öffnet große 3D-Nahansicht")
	var insp_yaw := screen.inspect_portrait.figure.rotation.y
	_simulate_3d_drag(screen.inspect_portrait, Vector2(60.0, -22.0))
	ok(not is_equal_approx(screen.inspect_portrait.figure.rotation.y, insp_yaw), "Nahansicht dreht frei in 3D")
	screen.close_inspect()
	ok(screen.inspect_portrait == null and screen.ten_portraits.size() == 10, "zurück zur Zehner-Übersicht")
	screen.close_reveal()
	hub.close_screens()

	# Verwandlungs-Vorschau und Verwandlungs-Szene: ebenfalls in 3D beweglich.
	p.monsters["moosling"]["level"] = 10
	p.monsters["moosling"]["shards"] = 999
	p.essence = 100
	var monsters := hub.open_monsters("moosling")
	ok(monsters._before.interactive and monsters._after.interactive, "Vorher/Nachher-Vorschau in 3D drehbar")
	var after_yaw := monsters._after.figure.rotation.y
	_simulate_3d_drag(monsters._after, Vector2(40.0, 20.0))
	ok(not is_equal_approx(monsters._after.figure.rotation.y, after_yaw), "kommende Entwicklungsstufe dreht in 3D")
	monsters.evolve_button.pressed.emit()
	var evo := hub.current_screen() as TalEvolution
	ok(evo != null, "Verwandlung läuft")
	evo.reveal()
	ok(evo._portrait.interactive and evo._portrait.mouse_filter == Control.MOUSE_FILTER_STOP, "enthüllte Gestalt nimmt 3D-Ziehen an")
	var evo_yaw := evo._portrait.figure.rotation.y
	_simulate_3d_drag(evo._portrait, Vector2(-44.0, 22.0))
	ok(not is_equal_approx(evo._portrait.figure.rotation.y, evo_yaw), "verwandeltes Monster dreht in 3D")
	evo.close()
	hub.free()


func test_quell_ritual_omen_und_ueberspringen() -> void:
	# Omen steigt nur bis zur gezogenen Seltenheit auf.
	eq(TalSummonRitual.omen_tier(0.10, 3), -1, "zu Beginn reines Quellwasser")
	eq(TalSummonRitual.omen_tier(0.30, 0), 0, "Gewöhnlich erreicht")
	eq(TalSummonRitual.omen_tier(0.95, 0), 0, "Gewöhnlich steigt nicht höher")
	eq(TalSummonRitual.omen_tier(0.50, 3), 1, "Seltenes Zwischen-Omen")
	eq(TalSummonRitual.omen_tier(0.66, 3), 2, "Episches Zwischen-Omen")
	eq(TalSummonRitual.omen_tier(0.80, 3), 3, "Legendäres Omen am Höhepunkt")
	ok(TalSummonRitual.omen_color(0.92, 3).is_equal_approx(TalInfo.RARITY_COLORS[3]), "Endfarbe trifft Legendär")

	var p := _profile()
	p.crystals = 200
	var hub := _hub(p)
	var screen: TalSummonScreen = hub.open_way("beschwoeren")
	var done_flag: Array[int] = [0]
	screen._build_ritual_overlay(3, 10, func() -> void: done_flag[0] += 1)
	ok(screen.is_ritual_running(), "Vollbild-Ritual läuft")
	eq(screen._ritual_fx.crystal_count, 10, "zehn Kristalle im Zehner-Ritual")
	screen._advance_ritual(0.50)
	ok(screen._ritual_sub.text.contains("Selten"), "Zwischenstufe wird gemeldet")
	screen._advance_ritual(0.86)
	ok(screen._ritual_sub.text.contains("legendär"), "Höhepunkt meldet Legendär")
	ok(screen._ritual_flash.color.a > 0.0, "Lichtblitz baut sich auf")
	screen.skip_ritual()
	ok(not screen.is_ritual_running(), "Ritual durch Überspringen beendet")
	eq(done_flag[0], 1, "Enthüllungs-Folgeschritt genau einmal ausgelöst")
	ok(screen._rarity_tile_style(3, true).glow.a > 0.5, "Legendäre Zehnfach-Karte leuchtet golden")
	ok(screen._rarity_tile_style(0, false).glow.a == 0.0, "Gewöhnliche Karte bleibt ruhig")
	hub.free()
