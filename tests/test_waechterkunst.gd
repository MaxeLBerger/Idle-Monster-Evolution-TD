extends TestCase
## Zauber über dieselben Signale wie im Spiel. Die Kamera und die Grafikkarte
## werden für den Zeittest nicht gebraucht.


func _arena() -> BattleSim:
	var sim := BattleSim.new(MapData.new("urquelle"), {"glutfunk": {"stage": 1, "level": 1}, "moosling": {"stage": 1, "level": 1}})
	sim.tau = 10000
	sim.wave = 15
	sim.wave_active = true
	sim.open_waves.append(15)
	return sim


func _tick(sim: BattleSim, frames: int) -> void:
	for i in frames:
		sim.tick(1.0 / 60.0)


func test_jeder_waechter_warnt_und_zaubert_genau_einmal() -> void:
	for id: String in EnemyCatalog.ALL:
		if not EnemyCatalog.is_boss_id(id):
			continue
		ok(GuardianArts.RULES.has(id) and FxGuardians.PALETTE.has(id), id)
		var sim := _arena()
		var fx := FxView.new()
		fx.bind(sim)
		var m := sim.place("glutfunk", 1)
		m.cooldown = 100.0
		var calls: Array[String] = []
		sim.guardian_warning.connect(func(b: EnemyUnit) -> void: calls.append("vor " + b.id))
		sim.guardian_cast.connect(func(b: EnemyUnit, _targets: PackedVector2Array) -> void: calls.append(b.id))
		var boss := sim._spawn(id, 15, 5)
		_tick(sim, 240)
		eq(calls, ["vor " + id], id + " Vorwarnung")
		ok(boss.cast_left > 0.0, "Restzeit positiv")
		fx.advance(0.1)
		ok(fx.kit.wave.shown() > 0, "Zielmarkierung")
		_tick(sim, 82)
		fx.advance(0.12)
		eq(calls, ["vor " + id, id], "kein Doppelzauber")
		ok(fx.kit.alive() > 0 and boss.cast_left == 0.0, id + " ausgelöst")
		fx.free()


func test_betaeubung_unterbricht_aber_wurzeln_pausieren_nur() -> void:
	var sim := _arena()
	var boss := sim._spawn("nebelhirsch", 15, 5)
	boss.cast_wait = 0.0
	_tick(sim, 2)
	var remaining := boss.cast_left
	sim.stun_enemy(boss, 2.0, "wurzel")
	_tick(sim, 10)
	eq(boss.cast_left, remaining, "Wurzeln pausieren")
	sim.stun_enemy(boss, 3.0)
	eq(boss.cast_left, 0.0, "Zauber abgebrochen")
	_tick(sim, 180)
	eq(boss.rush_left, 0.0, "kein verspäteter Sprint")


func test_sonnenlauf_beschleunigt_nur_kurz() -> void:
	var sim := _arena()
	var boss := sim._spawn("nebelhirsch", 15, 5)
	var before := boss.current_speed()
	boss.cast_left = 0.001
	_tick(sim, 1)
	ok(boss.current_speed() > before, "Sprint")
	_tick(sim, 110)
	eq(boss.current_speed(), before, "normal")


func test_flut_verschont_freigelegte_panzer_und_ferne_ziele() -> void:
	var sim := _arena()
	var boss := sim._spawn("gischtkoloss", 15, 5)
	var friend := sim._spawn("gischtgeist", 15, 6)
	var far := sim._spawn("gischtgeist", 15, 15)
	for e: EnemyUnit in [boss, friend, far]:
		sim.slow_enemy(e, 0.6, 3)
		e.frost_stacks = 2
	boss.exposed = 1.0
	boss.cast_target = boss.pos
	boss.cast_left = 0.001
	_tick(sim, 1)
	eq(friend.slow_left, 0.0, "Flut reinigt")
	eq(friend.frost_stacks, 0, "Frost gelöst")
	ok(boss.slow_left > 0 and far.slow_left > 0, "Schwächefenster und Reichweite")


func test_mondseide_respektiert_markierung_und_bestehenden_schild() -> void:
	var sim := _arena()
	var boss := sim._spawn("schleierkoenigin", 15, 4)
	var friend := sim._spawn("sporenfluesterer", 15, 5)
	var marked := sim._spawn("sporenfluesterer", 15, 6)
	var protected := sim._spawn("spiegelschwan", 15, 3)
	var before := protected.shield
	marked.mark_left = 1.0
	boss.cast_target = boss.pos
	boss.cast_left = 0.001
	_tick(sim, 1)
	ok(friend.shield > 0.0, "Schild")
	eq(marked.shield, 0.0, "Markierung")
	eq(protected.shield, before, "kein Stapeln")


func test_schmiedeschlag_bindet_den_ort_der_warnung() -> void:
	var sim := _arena()
	var boss := sim._spawn("aschefuerst", 15, 5)
	var first := sim.place("glutfunk", 1)
	first.cooldown = 10
	boss.cast_wait = 0
	_tick(sim, 2)
	eq(boss.cast_target, first.pos, "Ziel festgelegt")
	var other := sim.place("moosling", 2)
	other.boost = 3
	other.cooldown = 10
	_tick(sim, 111)
	ok(first.daze_left > 0, "angekündigtes Ziel getroffen")
	eq(other.daze_left, 0.0, "Ziel nicht gewechselt")


func test_sternensog_trifft_genau_eine_vorhut_je_weg() -> void:
	var sim := _arena()
	var boss := sim._spawn("nebelfuerst_erwacht", 15, 4)
	var leaders: Array[EnemyUnit] = []
	var back: Array[EnemyUnit] = []
	for i in 3:
		leaders.append(sim._spawn("wolkenrochen", 15, 6, i))
		back.append(sim._spawn("wolkenrochen", 15, 4, i))
	boss.cast_left = 0.001
	_tick(sim, 1)
	for i in 3:
		ok(leaders[i].rush_left > 0.0 and back[i].rush_left == 0.0, "Weg %d" % i)
	eq(boss.rush_left, 0.0, "Herrscher bleibt zurück")


func test_nebelwall_laesst_sich_aufdecken() -> void:
	var sim := _arena()
	var boss := sim._spawn("nebelfuerst", 15, 4)
	var m := sim.place("glutfunk", 6)
	m.cooldown = 10
	boss.cast_left = 0.001
	_tick(sim, 1)
	var before := boss.hp
	sim.damage_enemy(boss, 20, m)
	var blocked := before - boss.hp
	before = boss.hp
	boss.mark_left = 1.0
	sim.damage_enemy(boss, 20, m)
	ok(before - boss.hp > blocked, "Markierung durchdringt den Wall")


func test_alle_zeichnungen_und_phasen_bleiben_endlich() -> void:
	for id: String in EnemyCatalog.ALL:
		var figure := UnitFactory.enemy(id)
		var phases: Array = EnemyCatalog.ALL[id].get("phases", [{}])
		for j in phases.size():
			figure.set_phase(j + 1 if EnemyCatalog.is_boss_id(id) else 0)
			figure.casting = 0.74
			figure.advance(0.19)
			figure.cast_spell()
			figure.advance(0.15)
			var box := figure.bounds()
			ok(box.is_finite() and box.size.y > 0.25, id + " Phase %d" % j)
		figure.free()
