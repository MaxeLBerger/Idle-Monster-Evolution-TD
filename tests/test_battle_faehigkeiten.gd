extends TestCase
## Fähigkeiten ab Stufe 2 und 3.

const AT := 16.5


func _arena(id: String, stage: int) -> BattleSim:
	var team: Dictionary = {"glutfunk": {"stage": 1, "level": 1}}
	team[id] = {"stage": stage, "level": 1}
	var sim := BattleSim.new(MapData.new(), team)
	sim.tau = 10000
	sim.wave = 1
	sim.wave_active = true
	sim.open_waves.append(1)
	return sim


func _ready_monster(sim: BattleSim, id: String) -> MonsterUnit:
	var m := sim.place(id, 2)
	m.ability_left = 0.0
	m.autocast = false
	return m


func test_jede_linie_hat_zwei_faehigkeiten_ab_stufe_2() -> void:
	for id: String in MonsterCatalog.ALL:
		eq(AbilityCatalog.for_monster(id, 1), "", id + " Stufe 1")
		var second := AbilityCatalog.for_monster(id, 2)
		var third := AbilityCatalog.for_monster(id, 3)
		ok(AbilityCatalog.ALL.has(second) and AbilityCatalog.ALL.has(third) and second != third, id)


func test_jede_faehigkeit_laesst_sich_ausloesen() -> void:
	for id: String in MonsterCatalog.ALL:
		for stage in [2, 3]:
			var sim := _arena(id, stage)
			var m := _ready_monster(sim, id)
			for i in 3:
				sim._spawn("klotz", 1, AT + i * 0.4)
			var used := []
			sim.ability_used.connect(func(_m: MonsterUnit, ability: String, _at: Vector2, targets: Array) -> void: used.append([ability, targets.size()]))
			ok(sim.cast_ability(2), m.ability)
			ok(used.size() == 1 and int(used[0][1]) > 0, m.ability + " meldet Ziele")
			ok(m.ability_left > 0.0 and not sim.cast_ability(2), m.ability + " klingt ab")


func test_wurzel_haelt_fest() -> void:
	var sim := _arena("moosling", 2)
	_ready_monster(sim, "moosling")
	var e := sim._spawn("klotz", 1, AT)
	sim.cast_ability(2)
	eq(e.stun_kind, "wurzel", "Art")
	var before := e.distance
	for i in 30:
		sim.tick(1.0 / 60.0)
	eq(e.distance, before, "bewegt sich nicht")


func test_flutwelle_spuelt_zurueck() -> void:
	var sim := _arena("troepfling", 2)
	_ready_monster(sim, "troepfling")
	var e := sim._spawn("klotz", 1, AT)
	sim.cast_ability(2)
	sim.sell(2)
	for i in 30:
		sim.tick(1.0 / 60.0)
	ok(e.distance < AT - 1.5, "Strecke %.2f" % e.distance)


func test_bergsturz_bricht_panzer() -> void:
	var sim := _arena("kiesling", 3)
	_ready_monster(sim, "kiesling")
	var e := sim._spawn("panzer", 1, AT)
	e.max_hp = 10000.0
	e.hp = 10000.0
	sim.cast_ability(2)
	ok(e.break_left > 0.0 and e.stun_left > 0.0, "zertrümmert und betäubt")


func test_sternenbluete_heilt_einmal_je_welle() -> void:
	var sim := _arena("pusteling", 3)
	var support := _ready_monster(sim, "pusteling")
	var ally := sim.place("glutfunk", 1)
	sim._spawn("klotz", 1, AT)
	sim.lives = 10
	ok(sim.cast_ability(2), "erster Segen")
	eq(sim.lives, 11, "ein Lebenspunkt")
	support.ability_left = 0.0
	sim.cast_ability(2)
	eq(sim.lives, 11, "kein zweiter in derselben Welle")
	ok(support.haste_left > 0.0, "Tempo auf sich selbst")
	ok(ally.haste_left >= 0.0, "Verbündete in Reichweite")


func test_selbstausloeser_wartet_auf_lohnende_ziele() -> void:
	var sim := _arena("moosling", 2)
	var m := _ready_monster(sim, "moosling")
	m.autocast = true
	m.cooldown = 100.0
	sim._spawn("fetzen", 1, AT)
	sim.tick(1.0 / 60.0)
	ok(m.ability_left <= 0.0, "ein Fetzen lohnt nicht")
	sim._spawn("klotz", 1, AT)
	sim.tick(1.0 / 60.0)
	ok(m.ability_left > 0.0, "ein Klotz lohnt")


func test_faehigkeit_laedt_nur_waehrend_der_welle() -> void:
	var sim := BattleSim.new(MapData.new(), {"moosling": {"stage": 2, "level": 1}})
	var m := sim.place("moosling", 2)
	var before := m.ability_left
	sim.tick(1.0)
	eq(m.ability_left, before, "zwischen den Wellen")
	ok(not sim.cast_ability(2), "ohne Welle nicht auslösbar")
