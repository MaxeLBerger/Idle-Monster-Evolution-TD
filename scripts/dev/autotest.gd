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
	print("SUMMARY suite=autotest passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(ok: bool, what: String) -> void:
	if ok:
		_passed += 1
		print("  ok ", what)
	else:
		_failed += 1
		print("  FEHL ", what)
