extends TestCase
## Verträge und Abläufe des Lagers, ohne Fenster.


func _hub(p: Profile) -> Hub:
	TalSettings.path = "user://test_ui_einstellungen.cfg"
	TalSettings.reset_cache()
	TalSession.sim = null
	var hub := Hub.new()
	hub.show_title = false
	hub.open(p, "")
	return hub


func test_vertrag_und_hoechstens_fuenf_hauptwege() -> void:
	var hub := _hub(Profile.new())
	ok(hub.has_signal("battle_requested") and hub.has_signal("profile_changed"), "Signale")
	ok(hub.lager.buttons.size() <= 5, "höchstens fünf Hauptknöpfe")
	for way: String in TalLager.WAYS:
		var button: Button = hub.lager.buttons[way]
		ok(button.custom_minimum_size.x >= TalTheme.ZIEL and button.custom_minimum_size.y >= TalTheme.ZIEL, "Ziel groß genug: " + way)
	hub.free()


func test_kampf_oeffnet_kampagne_und_startet_genau_einmal() -> void:
	var hub := _hub(Profile.new())
	var asked: Array[int] = [0]
	hub.battle_requested.connect(func() -> void: asked[0] += 1)
	hub.lager.buttons["kampf"].pressed.emit()
	var campaign := hub.current_screen() as TalMapScreen
	ok(campaign != null, "In den Kampf öffnet direkt die Kampagne")
	hub.lager.buttons["kampf"].pressed.emit()
	eq(hub.current_screen(), campaign, "kein zweites Kampagnenfenster")
	campaign.fight_button.pressed.emit()
	hub.start_battle()
	eq(asked[0], 1, "kein Doppelstart")
	hub.free()


func test_fenster_oeffnen_und_stand_melden() -> void:
	var p := Profile.new()
	p.gold = 1000
	p.last_collect = int(Time.get_unix_time_from_system()) - 7200
	var hub := _hub(p)
	var saved: Array[int] = [0]
	hub.profile_changed.connect(func() -> void: saved[0] += 1)

	var chest: TalChestScreen = hub.open_way("truhe")
	ok(chest != null, "Truhe offen")
	ok(hub.open_way("monster") == null, "kein zweites Fenster darüber")
	chest.collect_button.pressed.emit()
	ok(p.gold > 1000, "Gold aus der Truhe")
	eq(chest.collect(), {}, "leer bleibt leer")
	hub.close_screens()

	var monsters: TalMonsterScreen = hub.open_way("monster")
	monsters.select("glutfunk")
	monsters.level_button.pressed.emit()
	eq(int(p.monsters["glutfunk"]["level"]), 2, "Level gestiegen")
	monsters.team_button.pressed.emit()
	ok(not p.team.has("glutfunk"), "aus dem Team")
	eq(saved[0], 3, "jede Änderung gemeldet")
	hub.close_screens()
	hub.free()


func test_verwandlung_mit_szene() -> void:
	var p := Profile.new()
	p.monsters["moosling"]["level"] = 10
	p.monsters["moosling"]["shards"] = 999
	p.essence = 50
	var hub := _hub(p)
	var monsters: TalMonsterScreen = hub.open_monsters("moosling")
	ok(not monsters.evolve_button.disabled, "Knopf frei")
	monsters.evolve_button.pressed.emit()
	eq(int(p.monsters["moosling"]["stage"]), 2, "verwandelt")
	var scene := hub.current_screen() as TalEvolution
	ok(scene != null, "Szene läuft")
	scene.reveal()
	ok(scene.revealed and not scene.next_button.disabled, "neue Gestalt gezeigt")
	scene.close()
	ok(hub.current_screen() == monsters, "zurück zum Monster")
	hub.free()


func test_beschwoeren_kostet_und_enthuellt() -> void:
	var p := Profile.new()
	p.crystals = 60
	p.set("account_xp", 100000)
	var hub := _hub(p)
	hub.rng.seed = 3
	var screen: TalSummonScreen = hub.open_way("beschwoeren")
	screen.summon_button.pressed.emit()
	eq(p.crystals, 10, "Kosten abgezogen")
	ok(not screen.last_result.is_empty(), "Ergebnis da")
	eq(screen.summon(), {}, "während der Enthüllung kein zweiter Ruf")
	screen.close_reveal()
	ok(screen.summon_button.disabled, "zu wenig Kristalle")
	hub.free()


func test_forschung_und_einstellungen_oeffnen() -> void:
	var hub := _hub(Profile.new())
	ok(hub.open_way("forschung") is TalResearchScreen, "Forschung")
	hub.close_screens()
	var settings := hub.open_settings()
	settings.toggles["ruhig"].button_pressed = true
	settings.toggles["ruhig"].toggled.emit(true)
	ok(TalSettings.calm(), "ruhige Bewegung gemerkt")
	ok(GameSettings.load_from(TalSettings.shared_path()).calm_motion, "auch in den gemeinsamen Einstellungen")
	TalSettings.set_value("ruhig", false)
	hub.free()
	DirAccess.remove_absolute(TalSettings.path)


func test_forschung_waehlen_und_forschen() -> void:
	var p := Profile.new()
	p.gold = 100_000
	p.essence = 1000
	p.account_xp = AccountLevel.total_xp_for(12)
	var hub := _hub(p)
	var saved: Array[int] = [0]
	hub.profile_changed.connect(func() -> void: saved[0] += 1)
	var screen: TalResearchScreen = hub.open_way("forschung")
	eq(screen.nodes.size(), Research.ALL.size(), "alle Knoten")
	for id: String in screen.nodes:
		var node: TalResearchNode = screen.nodes[id]
		ok(node.custom_minimum_size.y >= TalTheme.ZIEL, "Ziel groß genug: " + id)
	screen.nodes["vorrat"].pressed.emit()
	ok(screen.research_button.disabled, "gesperrter Knoten lässt sich lesen, nicht kaufen")
	ok((screen.nodes["vorrat"] as TalResearchNode).theme_type_variation == &"GoldKnopf", "gewählt")
	ok((screen.nodes["ruhe"] as TalResearchNode).is_marked_locked(), "Schloss")
	screen.nodes["forschung"].pressed.emit()
	for i in 3:
		screen.research_button.pressed.emit()
	eq(Research.level(p, "forschung"), 3, "geforscht")
	eq((screen.links["vorrat"] as TalResearchLink).value, 1.0, "Verbindung gefüllt")
	eq(saved[0], 3, "jede Stufe gemeldet")
	screen.select("vorrat")
	ok(not screen.research_button.disabled, "jetzt offen")
	hub.close_screens()
	hub.free()


func test_heimkehr_zeigt_ergebnis() -> void:
	var p := Profile.new()
	var hub := _hub(p)
	hub.visible = false
	var sim := BattleSim.new(MapData.new(), p.battle_team())
	TalSession.begin(sim)
	sim.waves_cleared = 2
	Progression.apply_battle(p, 2, 64)
	hub.open(p, "Heimgebracht")
	var result := hub.current_screen() as TalResultScreen
	ok(result != null, "Ergebnisbild")
	eq(int(result.result["gold"]), 64, "Gold")
	eq(int(result.result["waves"]), 2, "Wellen")
	result.continue_button.pressed.emit()
	ok(hub.current_screen() == null, "geschlossen")
	eq(TalSession.take_result(), {}, "nur einmal")
	hub.free()


func test_monsteransicht_bleibt_beim_durchklicken_fest_am_platz() -> void:
	var p := Profile.new()
	for id: String in MonsterCatalog.ALL:
		p.monsters[id] = {"level": 20, "stage": 3, "shards": 40}
	var root_box := Control.new()
	root_box.size = Vector2(1600, 900)
	var screen := TalMonsterScreen.new(p)
	root_box.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var base_min := screen.get_combined_minimum_size()
	ok(base_min.x <= 1600.0, "passt in 1600 px Breite: %.1f" % base_min.x)
	for id: String in MonsterCatalog.ALL:
		screen.select(id)
		var now_min := screen.get_combined_minimum_size()
		ok(now_min.x <= 1600.0, id + " sprengt die Breite nicht: %.1f" % now_min.x)
		eq(now_min, base_min, id + " verschiebt das Layout nicht")
	root_box.free()


func test_beenden_aus_titel_lager_und_einstellungen() -> void:
	if OS.has_feature("mobile"):
		return
	TalSettings.path = "user://test_ui_einstellungen.cfg"
	TalSettings.reset_cache()
	var hub := Hub.new()
	hub.show_title = true
	hub.open(Profile.new(), "")
	var quits: Array[int] = [0]
	hub.quit_requested.connect(func() -> void: quits[0] += 1)
	ok(hub.title != null and hub.title.quit_button != null, "Titelbild hat Beenden")
	hub.title.quit_button.pressed.emit()
	eq(quits[0], 1, "Titelbild meldet Beenden")
	hub.title.play_button.pressed.emit()
	ok(hub.lager.quit_button != null, "Lager hat Beenden")
	hub.lager.quit_button.pressed.emit()
	eq(quits[0], 2, "Lager meldet Beenden")
	var settings := hub.open_settings()
	ok(settings.quit_button != null, "Einstellungen haben Beenden")
	settings.quit_button.pressed.emit()
	eq(quits[0], 3, "Einstellungen melden Beenden")
	hub.free()
