extends Node
## `-- --shot <Ordner>`: speichert Bilder von Titel, Lager, Fenstern und Kampf, dann Ende.

var _dir: String = "user://shots"


func run(main: Main) -> void:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--shot")
	if i >= 0 and i + 1 < args.size():
		_dir = args[i + 1]
	DirAccess.make_dir_recursive_absolute(_dir)
	await _save("titel")
	if main.hub.title != null:
		main.hub.title.play_button.pressed.emit()
	await _save("lager")
	TutorialGuide.notify(main.profile, "weiter")
	main.hub.open_way("kampf")
	await _save("weltkarte_start")
	main.hub.close_screens()
	for n in 5:
		await get_tree().process_frame
	for way: String in ["monster", "beschwoeren"]:
		main.hub.open_way(way)
		await _save(way)
		main.hub.close_screens()
		for n in 5:
			await get_tree().process_frame
	for id: String in MonsterCatalog.ALL:
		if main.profile.monsters.size() < 5 and not main.profile.monsters.has(id):
			main.profile.monsters[id] = {"level": 6, "stage": 2, "shards": 0}
	main.profile.team = main.profile.monsters.keys()
	main.start_battle()
	await _save("kampf_start")
	var slot := 1
	for id: String in main.sim.team:
		main.picked = id
		main.tap(slot)
		slot += 1
	main.sim.start_wave()
	for n in 420:
		await get_tree().physics_frame
	await _save("kampf")
	# Spätes Spiel: volles Feld und Nebelfürst.
	main.sim.tau = 100000
	main.sim.lives = 1000
	for free_slot in main.sim.map.slots.size():
		for id: String in main.sim.team:
			if main.sim.place(id, free_slot) != null:
				break
	for slot_id: int in main.sim.monsters:
		main.sim.upgrade(slot_id)
		main.sim.upgrade(slot_id)
	main.tap(1)
	await _save("kampf_auswahl")
	main.tap(-1)
	main.sim.enemies.clear()
	main.sim.open_waves.clear()
	main.sim._queue.clear()
	main.sim.wave_active = false
	main.sim.wave = 9
	main.sim.start_wave()
	for n in 900:
		await get_tree().physics_frame
	await _save("kampf_boss")
	main.end_battle()
	await _save("heimkehr")
	# Kampagnen-Schau: Weltkarte, Chronik und zwei neue Biome.
	for id: String in ["quellwiese", "muehlenbach", "sonnenhang", "wasserfallklamm", "basaltbruecke", "geysirbecken", "mondhain", "bernsteinhain", "urquelle"]:
		main.profile.map_stars[id] = 3 if id != "urquelle" else 1
		main.profile.map_best_wave[id] = MapData.new(id).campaign_waves
	main.profile.relics = ["muehlenstein", "gischt_amulett", "mondlinse"]
	main.profile.active_relic = "gischt_amulett"
	main.profile.seen_enemies = ["nebling", "huscher", "schnecke", "gischtgeist", "nebelhirsch", "gischtkoloss", "schleierkoenigin"]
	main.profile.tutorial["done"] = true
	main.hub.close_screens()
	for n in 5:
		await get_tree().process_frame
	main.hub.select_map("mondhain")
	await _save("lager_mondhain")
	var map_screen := main.hub.open_way("kampf") as TalMapScreen
	if map_screen != null:
		await _save("weltkarte")
		map_screen.inspect("sonnenhang")
		await _save("weltkarte_boss")
		map_screen.inspect("spiegelteich")
		await _save("weltkarte_akt3")
		map_screen.inspect("urquelle")
		await _save("weltkarte_akt5")
		var chron := map_screen.open_chronicle()
		chron.select_enemy("nebelhirsch")
		await _save("chronik")
		chron.show_tab("relikte")
		await _save("chronik_relikte")
		chron.show_tab("tagebuch")
		await _save("chronik_tagebuch")
		chron.queue_free()
	main.hub.close_screens()
	for biome_id: String in ["bernsteinhain", "urquelle"]:
		main.hub.selected_map = biome_id
		main.start_battle()
		await _save("kampf_" + biome_id)
		main.end_battle()
		main.hub.close_screens()
		for n in 5:
			await get_tree().process_frame
	get_tree().quit(0)


func _save(label: String) -> void:
	for n in 20:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var path := _dir.path_join(label + ".png")
	if get_viewport().get_texture().get_image().save_png(path) != OK:
		push_error("Bild nicht gespeichert: " + path)
		get_tree().quit(1)
		return
	print("SHOT ", path)
