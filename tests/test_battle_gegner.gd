extends TestCase
## Eigenheiten der Gegner und der Nebelfürst.


func _arena() -> BattleSim:
	var sim := BattleSim.new(MapData.new(), {"glutfunk": {"stage": 1, "level": 1}})
	sim.tau = 10000
	sim.wave = 1
	sim.wave_active = true
	sim.open_waves.append(1)
	return sim


func _run(sim: BattleSim, seconds: float) -> void:
	for i in int(seconds * 60.0):
		sim.tick(1.0 / 60.0)


func test_blase_zerfaellt_in_drei_fetzen() -> void:
	var sim := _arena()
	var m := sim.place("glutfunk", 2)
	var e := sim._spawn("blase", 1, 10.0)
	var parts := []
	sim.enemy_split.connect(func(_p: EnemyUnit, children: Array) -> void: parts.append_array(children))
	sim.damage_enemy(e, 10000.0, m)
	eq(parts.size(), 3, "Fetzen")
	eq(sim.enemies.size(), 3, "auf dem Feld")
	ok(sim.open_waves.has(1), "Welle läuft weiter")


func test_dunstweberin_heilt_nachbarn() -> void:
	var sim := _arena()
	var healer := sim._spawn("pflegerin", 1, 10.0)
	var hurt := sim._spawn("klotz", 1, 10.0)
	hurt.hp = 20.0
	var healed := [0.0]
	sim.enemy_healed.connect(func(_e: EnemyUnit, amount: float, _h: EnemyUnit) -> void: healed[0] += amount)
	_run(sim, 2.0)
	ok(healed[0] > 0.0 and hurt.hp > 20.0, "geheilt")
	eq(healer.hp, healer.max_hp, "heilt nicht sich selbst")


func test_irrlicht_sprintet() -> void:
	var sim := _arena()
	var e := sim._spawn("irrlicht", 1, 0.0)
	var dashes := [0]
	sim.enemy_dashed.connect(func(_e: EnemyUnit, _s: float) -> void: dashes[0] += 1)
	_run(sim, 7.0)
	ok(dashes[0] >= 2, "Sprints")
	ok(e.distance > e.speed * 7.0 * 1.2, "weiter als ohne Sprint: %.1f" % e.distance)


func test_nebelfuerst_durchlaeuft_alle_phasen() -> void:
	var sim := _arena()
	var m := sim.place("glutfunk", 2)
	var phases := []
	sim.boss_phase_changed.connect(func(_b: EnemyUnit, p: int) -> void: phases.append(p))
	var boss := sim._spawn("nebelfuerst", 1, 10.0)
	eq(boss.phase, 1, "Start")
	ok(boss.is_boss() and boss.weak.has("feuer"), "Schwäche in Phase 1")
	sim.damage_enemy(boss, 100000.0, m)
	eq(boss.phase, 2, "kein Treffer überspringt eine Phase")
	ok(boss.hp > boss.max_hp * 0.6 and boss.shield > 0.0, "Phase 2 mit Schild")
	ok(boss.weak.has("wasser"), "Schwäche wechselt")
	sim.damage_enemy(boss, 100000.0, m)
	eq(boss.phase, 3, "Phase 3")
	ok(boss.weak.has("wald"), "Schwäche in Phase 3")
	sim.damage_enemy(boss, 100000.0, m)
	ok(not boss.alive, "besiegt")
	eq(phases, [2, 3], "Meldungen")


func test_nebelfuerst_ruft_diener_und_haucht() -> void:
	var sim := _arena()
	var m := sim.place("glutfunk", 2)
	var boss := sim._spawn("nebelfuerst", 1, 16.0)
	sim.damage_enemy(boss, 100000.0, m)
	sim.damage_enemy(boss, 100000.0, m)
	var summoned := [0]
	var dazed := [0]
	sim.boss_summoned.connect(func(_b: EnemyUnit, minions: Array) -> void: summoned[0] += minions.size())
	sim.boss_breath.connect(func(_b: EnemyUnit, monsters: Array, _s: float) -> void: dazed[0] += monsters.size())
	boss.tenacity = 1.0
	boss.hp = 100000.0
	boss.max_hp = 100000.0
	_run(sim, 5.0)
	ok(summoned[0] > 0, "Diener")
	ok(dazed[0] > 0, "Monster benommen")


func test_nebelfuerst_ist_zaeh() -> void:
	var sim := _arena()
	var boss := sim._spawn("nebelfuerst", 1, 5.0)
	var normal := sim._spawn("klotz", 1, 5.0)
	sim.stun_enemy(boss, 2.0)
	sim.stun_enemy(normal, 2.0)
	ok(boss.stun_left < normal.stun_left, "Betäubung wirkt kürzer")
