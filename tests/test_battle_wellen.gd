extends TestCase
## Vorgezogene Wellen, Vorschau, Endlos-Besonderheiten, Quelle und Feldzug.


func _sim() -> BattleSim:
	return BattleSim.new(MapData.new(), {"glutfunk": {"stage": 1, "level": 1}})


func _run(sim: BattleSim, seconds: float) -> void:
	for i in int(seconds * 60.0):
		sim.tick(1.0 / 60.0)


func test_naechste_welle_frueher_bringt_tau() -> void:
	var sim := _sim()
	var cleared := []
	sim.wave_cleared.connect(func(w: int, _g: int) -> void: cleared.append(w))
	sim.start_wave()
	ok(not sim.can_call_early() and not sim.start_wave(), "nicht solange noch Gegner kommen")
	_run(sim, 8.0)
	ok(sim.can_call_early() and sim.early_bonus() > 0, "alle erschienen")
	var tau := sim.tau
	var bonus := sim.early_bonus()
	ok(sim.start_wave(), "vorgezogen")
	eq(sim.tau, tau + bonus, "Bonus")
	eq(sim.wave, 2, "Welle")
	eq(sim.open_waves, [1, 2] as Array[int], "beide offen")
	_run(sim, 60.0)
	eq(cleared, [1, 2], "beide einzeln abgerechnet")
	eq(sim.waves_cleared, 2, "besiegt")
	ok(not sim.wave_active, "nichts mehr offen")


func test_vorschau_zeigt_was_kommt() -> void:
	var sim := _sim()
	sim.tau = 0
	var preview := sim.next_wave_preview()
	eq(preview.size(), 1, "eine Gegnerart")
	eq(preview[0]["id"], "nebling", "Art")
	eq(preview[0]["count"], 7, "Anzahl")
	var spawned := [0]
	sim.enemy_spawned.connect(func(e: EnemyUnit) -> void:
		spawned[0] += 1
		eq(e.max_hp, float(preview[0]["hp"]), "Leben"))
	sim.start_wave()
	_run(sim, 8.0)
	eq(spawned[0], 7, "erschienen")


func test_besonderheiten_erst_im_endlosmodus_und_wiederholbar() -> void:
	var sim := _sim()
	for wave in range(1, ModifierCatalog.FIRST_WAVE):
		eq(sim.modifiers_for(wave).size(), 0, "Welle %d" % wave)
	eq(sim.modifiers_for(11).size(), 1, "eine ab Welle 11")
	eq(sim.modifiers_for(21).size(), 2, "zwei ab Welle 21")
	eq(sim.modifiers_for(61).size(), ModifierCatalog.MAX_ACTIVE, "höchstens drei")
	eq(sim.modifiers_for(31), sim.modifiers_for(31), "gleiche Welle, gleiche Wahl")
	var seen := {}
	for start_value in 40:
		for id in ModifierCatalog.for_wave(31, start_value):
			seen[id] = true
	eq(seen.size(), ModifierCatalog.ALL.size(), "alle kommen vor")


func test_besonderheit_wirkt_auf_gegner() -> void:
	for start_value in 60:
		if ModifierCatalog.for_wave(11, start_value) == (["schleier"] as Array[String]):
			var sim := _sim()
			sim.modifier_seed = start_value
			var e := sim._spawn("nebling", 11)
			ok(e.shield > 0.0, "Schleier")
			ok(float(sim.preview_wave(11)[0]["shield"]) > 0.0, "auch in der Vorschau")
			return
	ok(false, "kein Startwert mit Schleier gefunden")


func test_quelle_staerken_kostet_immer_mehr() -> void:
	var sim := _sim()
	eq(sim.mend_cost(), 0, "volle Quelle")
	sim.lives = 18
	sim.tau = 1000
	ok(sim.mend(), "erstes Mal")
	eq(sim.lives, 19, "Leben")
	eq(sim.mend_cost(), BattleSim.MEND_COST + BattleSim.MEND_STEP, "teurer")


func test_feldzug_wird_einmal_gemeldet() -> void:
	var sim := _sim()
	var done := []
	sim.campaign_cleared.connect(func(w: int) -> void: done.append(w))
	for i in 12:
		sim.start_wave()
		sim._queue.clear()
		sim.tick(1.0 / 60.0)
	eq(done, [WaveCatalog.CAMPAIGN_WAVES], "nach Welle 10")
