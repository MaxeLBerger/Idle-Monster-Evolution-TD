extends TestCase
## Jeder Eintrag wird mit den echten Vorschau- und Startfunktionen geprüft.

func test_alle_169_wellen_beider_modi() -> void:
	var total := 0
	for id: String in MapData.ids():
		var map := MapData.new(id)
		var family: Array = CampaignCatalog.FAMILIES[map.act - 1]
		eq(CampaignCatalog.MAP_WAVES[id].size(), map.campaign_waves, id)
		total += map.campaign_waves
		for moon in [false, true]:
			var bosses := 0
			for wave in range(1, map.campaign_waves + 1):
				var sim := BattleSim.new(map, {})
				if moon:
					sim.moonlight = true
					sim.set_rule(CampaignCatalog.stage_info(id).moonlight.rule)
				sim.wave = wave - 1
				var preview := sim.next_wave_preview()
				ok(sim.start_wave(), id)
				var count := 0
				for group: Dictionary in preview:
					ok(family.has(group.id), id + " " + group.id)
					ok(group.count > 0 and group.hp > 0, id)
					ok(group.path >= 0 and group.path < sim.active_paths(wave), "%s W%d Tor %d" % [id, wave, group.path])
					count += group.count
					if EnemyCatalog.is_boss_id(group.id):
						eq(group.id, map.boss_id, id)
						eq(wave, map.campaign_waves, id)
						bosses += group.count
				eq(sim._queue.size(), count, id + " Vorschau")
			eq(bosses, 1 if map.stage == 3 else 0, id)
		var next := map.campaign_waves + 1
		eq(CampaignCatalog.wave_groups(id, next), WaveCatalog.groups(next), id + " Endlos")
	eq(total, 169, "Kampagne")


func test_waechter_schwellen_gefolge_und_letzter_kern() -> void:
	for act: Dictionary in CampaignCatalog.ACTS:
		var map := MapData.new(act.maps[2])
		var sim := BattleSim.new(map, {"moosling": {"stage": 1, "level": 1}})
		var m := sim.place("moosling", 0)
		var final_wave := map.campaign_waves
		sim.wave = final_wave
		sim.open_waves.append(final_wave)
		var boss := sim._spawn(act.boss, final_wave)
		var phases: Array = EnemyCatalog.ALL[act.boss].phases
		for i in phases.size():
			eq(boss.phase, i + 1, act.boss)
			ok(CampaignCatalog.FAMILIES[map.act - 1].has(phases[i].summon.id), act.boss)
			if map.id == "spiegelteich":
				eq(boss.link.path_index, i % 2, "Schwan am anderen Ufer")
				sim.strip_shield(boss.link)
				sim._tick_family(boss, 0.1)
				ok(boss.link == null, "Schildverbindung gebrochen")
			if map.id == "urquelle":
				eq(sim.boss_arm(boss), i % 3, "Riss")
				if i == 3:
					ok(boss.exposed > 0 and boss.shield == 0, "ungeschützter Kern")
			sim.damage_enemy(boss, 1000000.0, m)
		ok(not boss.alive, act.boss)
		if map.id == "geysirbecken":
			eq(sim.enemies.size(), 2, "Gischtkerne")
			for i in 2:
				sim._check_waves()
				ok(not sim._campaign_done, "noch ein Kern")
				sim.damage_enemy(sim.enemies[0], 1000000.0, m)
			sim._check_waves()
			ok(sim._campaign_done, "Sieg nach beiden Kernen")


func test_tore_teilung_und_verstaerkung() -> void:
	var sim := BattleSim.new(MapData.new("basaltbruecke"), {})
	eq(sim.preview_wave(1)[0].path, 0, "oberer Arm")
	eq(sim.preview_wave(2)[0].path, 1, "unterer Arm")
	sim._kill(sim._spawn("blasenkugel", 10, 4.0, 1))
	eq(sim.enemies.size(), 2, "zwei Tropfen")
	for e: EnemyUnit in sim.enemies:
		eq(e.path_index, 1, "gleicher Arm")
	sim = BattleSim.new(MapData.new("urquelle"), {})
	eq(sim.active_paths(4), 1, "ein Tor")
	eq(sim.active_paths(5), 2, "zwei Tore")
	eq(sim.active_paths(11), 3, "drei Tore")
	var core := sim._spawn("finsterniskern", 12, 0, 1)
	sim._tick_family(core, 5.9)
	eq(sim.enemies.size(), 1, "Vorwarnung")
	sim._tick_family(core, 0.2)
	sim._tick_family(core, 6.1)
	eq(sim.enemies.size(), 2, "einmalig")
	eq(sim.enemies[1].path_index, 2, "Nachbartor")


func test_licht_dampf_und_ruestung() -> void:
	var sim := BattleSim.new(MapData.new("gluehpilzgrotte"), {"moosling": {"stage": 1, "level": 1}})
	var m := sim.place("moosling", 0)
	var e := sim._spawn("sporenfluesterer", 1)
	e.pos = Vector2(12, 4)
	ok(not sim._revealed(e, m), "Ferne")
	e.pos = m.pos
	ok(sim._revealed(e, m), "Nähe")
	e.pos = MapData.SPORE_LIGHTS[1]
	ok(sim._revealed(e, m), "Pilz")
	sim = BattleSim.new(MapData.new("geysirbecken"), {})
	e = sim._spawn("gischtkoloss", 12)
	e.pos = MapData.STEAM_CENTER
	var outside := sim._spawn("gischtgeist", 12)
	sim._tick_hazards(BattleSim.GEYSER_PERIOD)
	ok(e.exposed > 0 and outside.slow_left == 0, "Dampf im Kreis")
	sim = BattleSim.new(MapData.new("bernsteinhain"), {})
	e = sim._spawn("harzschnecke", 5, sim.map.length() * 0.8)
	sim._tick_family(e, 0.1)
	ok(e.shell_lost and e.armor == 0, "Harz abgelegt")
	e = sim._spawn("kohlenpanzer", 5)
	sim._tick_family(e, 4.2)
	ok(e.exposed > 0, "Rüstung offen")


func test_auswahl_und_45_sterne() -> void:
	var p := Profile.new()
	var screen := TalMapScreen.new(p, "quellwiese")
	for id: String in MapData.ids():
		ok(CampaignProgress.is_unlocked(p, id), id)
		screen._travel_btn.pressed.emit()
		(screen.world_pins[id] as Button).pressed.emit()
		ok(not screen._travel.visible and screen.selected == id, id)
		screen._photo_btn.pressed.emit()
		ok(screen._photo.visible and screen._photo.texture.get_width() >= 960, id)
		screen._photo_btn.pressed.emit()
		ok(screen._photo.texture == null and screen.choose_buttons[id].visible, id)
		var waves := MapData.new(id).campaign_waves
		ok(not CampaignProgress.record_battle(p, id, waves - 1, 0).first_clear, id)
		ok(CampaignProgress.record_battle(p, id, waves, 20).first_clear, id)
		ok(CampaignProgress.record_battle(p, id, waves, 17, true).moonlight_clear, id)
		var repeat := CampaignProgress.record_battle(p, id, waves, 18, true)
		ok(not repeat.first_clear and not repeat.moonlight_clear and repeat.bonus_crystals == 0, id)
	eq(CampaignProgress.total_stars(p), 45, "alle Sterne")
	eq(CampaignProgress.claimable_chest_count(p), 15, "alle Truhen")
	screen.free()


func test_mondwechsel_und_vorgezogene_wellen() -> void:
	var sim := BattleSim.new(MapData.new("mondhain"), {"moosling": {"stage": 2, "level": 12}})
	var guardian := sim.place("moosling", 2)
	var before := guardian.ability_total
	sim.wave = 3
	ok(sim.start_wave(), "Mondwechsel")
	ok(is_equal_approx(guardian.ability_total, before * 0.8), "Mondbonus für gesetzte Hüter")
	ok(is_equal_approx(guardian.ability_left, guardian.ability_total * 0.5), "Fortschritt bleibt erhalten")
	sim = BattleSim.new(MapData.new("basaltbruecke"), {})
	sim.start_wave()
	for i in 300:
		sim.tick(1.0 / 60)
	ok(sim.can_call_early() and sim.start_wave(), "zweites Tor vorziehen")
	sim.tick(1.0 / 60)
	eq(sim.open_waves.size(), 2, "beide Wellen aktiv")
	eq(sim.enemies.back().path_index, 1, "zweiter Arm")


func test_spieltempo_am_thron() -> void:
	var state := []
	for speed in [1, 2, 4]:
		var main := Main.new()
		main.sim = BattleSim.new(MapData.new("urquelle"), {})
		main.sim.wave = 14
		main.sim.start_wave()
		main.speed = speed
		for i in range(0, 720, speed):
			main._physics_process(1.0 / 60)
		var wave := []
		for e: EnemyUnit in main.sim.enemies:
			wave.append([e.id, e.path_index, e.pos, e.phase])
		ok(not wave.is_empty(), "Welle läuft")
		if speed == 1:
			state = wave
		else:
			eq(wave, state, "gleiches Ergebnis bei Tempo %d" % speed)
		main.free()


func test_alter_bestwert_ohne_sterne() -> void:
	var p := Profile.new()
	p.best_wave = 16
	ok(CampaignProgress.is_unlocked(p, "geysirbecken"), "alter Zugang bleibt erhalten")
	ok(not CampaignProgress.is_unlocked(p, "mondhain"), "nächster Akt gesperrt")
	eq(CampaignProgress.total_stars(p), 0, "keine erfundenen Erfolge")


func test_waechter_zaehlen_erst_wenn_sie_fallen() -> void:
	var sim := BattleSim.new(MapData.new("quellwiese"), {})
	sim._kill(sim._spawn("nebling", 10))
	eq(sim.boss_kills, 0, "Fußvolk zählt nicht")
	sim._kill(sim._spawn("nebelhirsch", 10))
	eq(sim.boss_kills, 1, "Wächter zählt")


func test_endlos_nutzt_alle_tore() -> void:
	var sim := BattleSim.new(MapData.new("basaltbruecke"), {})
	var used := {}
	for wave in range(sim.map.campaign_waves, sim.map.campaign_waves + 4):
		sim.wave = wave
		for group: Dictionary in sim.next_wave_preview():
			used[group.path] = true
	eq(used.size(), 2, "beide Tore")


func test_jede_nebelart_taucht_irgendwo_auf() -> void:
	var seen := {}
	for id: String in MapData.ids():
		for wave: Array in CampaignCatalog.MAP_WAVES[id]:
			for group: Array in wave:
				seen[group[0]] = true
	for wave in WaveCatalog.CAMPAIGN:
		for group: Array in wave:
			seen[group[0]] = true
	for id: String in EnemyCatalog.ALL:
		var born := seen.has(id)
		for def: Dictionary in EnemyCatalog.ALL.values():
			born = born or String((def.get("split", {}) as Dictionary).get("into", "")) == id
		# Gefolge und Wächterbruten stehen nicht in den Wellenlisten.
		if id == "schnecke":
			ok(born, id + " erscheint in einer Welle")

