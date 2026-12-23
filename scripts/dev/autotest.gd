extends Node
## Spielt den Kernablauf einmal durch: Lager, Kampf, Aufstellen, Wellen, Heimkehr, Speichern.
## Ende mit "SUMMARY suite=autotest passed=N failed=M", Exit 0 grün, 1 rot, 2 Zeitlimit.

var _passed: int = 0
var _failed: int = 0


func run(main: Main) -> void:
	get_tree().create_timer(120.0).timeout.connect(func() -> void: get_tree().quit(2))
	await get_tree().process_frame
	_check(main.hub.visible, "Lager ist beim Start offen")
	_check(main.hub.title != null, "Titelbild erscheint")
	if main.hub.title != null:
		main.hub.title.play_button.pressed.emit()
	await get_tree().process_frame
	var campaign := main.hub.open_way("kampf") as TalMapScreen
	_check(campaign != null and campaign.choose_buttons.size() == 15, "In den Kampf zeigt die Kampagne mit 15 Karten")
	main.hub.close_screens()
	main.start_battle()
	await get_tree().process_frame
	_check(main.sim != null and not main.hub.visible, "Kampf startet")
	var slot := 1
	for id: String in main.sim.team:
		main.picked = id
		main.tap(slot)
		slot += 1
	_check(main.sim.monsters.size() >= 3, "drei Monster stehen auf Bauplätzen")
	_check(main.sim.start_wave(), "erste Welle startet")
	var steps := 0
	while main.sim != null and main.sim.wave_active and steps < 20000:
		main.sim.tick(1.0 / 60.0)
		steps += 1
	_check(main.sim != null and main.sim.waves_cleared == 1, "erste Welle wird geschafft")
	_check(main.sim != null and main.sim.kills == 7, "alle sieben Neblinge fallen")
	var gold_before := main.profile.gold
	main.end_battle()
	await get_tree().process_frame
	_check(main.hub.visible and main.profile.gold > gold_before, "Heimkehr bringt Gold ins Lager")
	_check(Profile.load_from(main.save_path).best_wave == 1, "beste Welle ist gespeichert")
	for map_id: String in MapData.ids():
		main.hub.selected_map = map_id
		main.start_battle()
		await get_tree().process_frame
		_check(main.sim != null and main.sim.map.id == map_id, "Karte %s baut sich auf" % map_id)
		main.end_battle()
		await get_tree().process_frame
	await _first_victory(main)
	print("SUMMARY suite=autotest passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


## Der erste Sieg bringt die meisten Neuigkeiten auf einmal: alles muss ins Bild passen.
func _first_victory(main: Main) -> void:
	main.profile = Profile.new()
	main.open_hub()
	main.hub.select_map(MapData.DEFAULT_ID)
	get_tree().root.size = Vector2i(1600, 900)
	main.start_battle()
	await _frames(2)
	# Führung im Kampf neben "+1 Leben", dort ist der freie Streifen am engsten.
	main.profile.tutorial = {"seen": ["weiter", "battle_started", "monster_placed", "wave_started", "wave_cleared"], "done": false}
	main.sim.lives = 6
	main.sim.resources_changed.emit()
	await _frames(20)
	_check(main.hud.guide.step_id == "kraft" and main.hud.mend_button.is_visible_in_tree(), "Führung rät zum Stärken")
	_check_bubble(main.hud.guide, [main.hud.mend_button, main.hud.speed_buttons[1]], "Kampf")
	main.sim.waves_cleared = main.sim.map.campaign_waves
	main.sim.gold_earned = 640
	main.sim.kills = 107
	main.end_battle()
	await _frames(10)
	var result := main.hub.current_screen() as TalResultScreen
	_check(result != null and result.next_button != null, "Ergebnis des ersten Siegs bietet die nächste Karte")
	if result == null:
		return
	for language: String in ["de", "en"]:
		TranslationServer.set_locale(language)
		for shape: Vector2i in [Vector2i(1600, 900), Vector2i(2000, 900), Vector2i(1600, 1200)]:
			get_tree().root.size = shape
			await _frames(5)
			var view := get_viewport().get_visible_rect()
			var inside := [result.again_button, result.campaign_button, result.next_button, result.continue_button].all(
				func(b: Button) -> bool: return view.encloses(b.get_global_rect()))
			_check(inside, "Ergebnis %s bei %s: alle Knöpfe im Bild, unten %d" % [language, view.size, result.continue_button.get_global_rect().end.y])
			_check(not result.needs_scrolling(), "Ergebnis %s bei %s passt ohne Rollen" % [language, view.size])
	TranslationServer.set_locale("de")
	get_tree().root.size = Vector2i(1600, 900)
	await _frames(5)
	result.continue_button.pressed.emit()
	await _frames(2)
	var campaign := main.hub.open_maps()
	await _frames(2)
	_check(campaign.selected == "muehlenbach", "Kampagne wählt die nächste Karte, nicht die geschaffte")
	campaign.close()
	await _frames(2)
	# Von 1-3 nach 2-1 wechselt der Akt erst, wenn das Licht angekommen ist.
	main.hub.select_map("wasserfallklamm")
	main.profile.set_meta("reise_von", "sonnenhang")
	campaign = main.hub.open_maps()
	await _frames(2)
	_check(campaign.selected == "wasserfallklamm" and campaign.choose_buttons["sonnenhang"].visible, "Reise in den nächsten Akt beginnt im alten")
	await _frames(100)
	_check(campaign.selected == "wasserfallklamm" and campaign.choose_buttons["wasserfallklamm"].visible, "und endet im neuen")
	campaign.close()
	await _frames(2)
	var monsters := main.hub.open_way("monster") as TalMonsterScreen
	await _frames(20)
	_check_bubble(main.hub.guide, [monsters.header_limit, monsters.team_button, monsters.level_button], "Monster")
	Progression.level_up(main.profile, main.profile.team[0])
	monsters.close()
	await _frames(2)
	var summon := main.hub.open_way("beschwoeren") as TalSummonScreen
	await _frames(20)
	_check_bubble(main.hub.guide, [summon.pity_label, summon.summon_button, summon.ten_button], "Beschwören")
	summon.close()


func _check_bubble(guide: TalGuide, keep_clear: Array[Control], where: String) -> void:
	var bubble := guide.bubble.get_global_rect()
	_check(guide.visible and keep_clear.all(func(c: Control) -> bool: return not bubble.intersects(c.get_global_rect())),
		"Führung verdeckt nichts im Fenster " + where)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _check(ok: bool, what: String) -> void:
	if ok:
		_passed += 1
		print("  ok ", what)
	else:
		_failed += 1
		print("  FEHL ", what)
