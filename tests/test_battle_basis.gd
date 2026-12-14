extends TestCase


func _sim() -> BattleSim:
	return BattleSim.new(MapData.new(), {"glutfunk": {"stage": 1, "level": 1}})


func test_platzieren_kostet_tau_und_geht_nur_einmal() -> void:
	var sim := _sim()
	ok(sim.place("glutfunk", 0) != null, "erstes Setzen")
	eq(sim.tau, BattleSim.START_TAU - 80, "Tau")
	ok(sim.place("glutfunk", 1) == null, "gleiches Monster zweimal")


func test_ohne_verteidigung_leidet_die_quelle() -> void:
	var sim := _sim()
	sim.start_wave()
	for i in 4000:
		sim.tick(1.0 / 60.0)
	eq(sim.lives, BattleSim.START_LIVES - 7, "Leben")
	eq(sim.waves_cleared, 1, "Welle gilt als vorbei")


func test_wegende_ist_letzter_wegpunkt() -> void:
	var map := MapData.new()
	eq(map.position_at(map.length() + 5.0), map.waypoints[map.waypoints.size() - 1], "Ende")
