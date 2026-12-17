extends TestCase
## Die sechs zusätzlichen Linien benutzen dieselbe Kampfsimulation wie die Kampagne.

const FAMILIES := ["klettling", "russling", "wogling", "schuerfling", "segling", "taktling"]


func _arena(id: String, stage := 3) -> BattleSim:
	var sim := BattleSim.new(MapData.new(), {id: {"level": 1, "stage": stage}, "moosling": {"level": 1, "stage": 2}})
	sim.tau = 5000
	sim.wave = 1
	sim.wave_active = true
	sim.open_waves.append(1)
	var m := sim.place(id, 2)
	m.autocast = false
	m.ability_left = 0.0
	return sim


func _target(sim: BattleSim, delta := Vector2.RIGHT) -> EnemyUnit:
	var e := sim._spawn("nebling", 1, 16.4)
	e.pos = sim.monsters[2].pos + delta
	e.max_hp = 100000.0
	e.hp = e.max_hp
	e.armor = 0.0
	e.weak = []
	e.resist = []
	return e


func test_neue_linien_beschwoeren_und_wieder_laden() -> void:
	var p := Profile.new()
	for id: String in FAMILIES:
		ok(Summoning.set_focus(p, id), id + " Wunschruf")
		ok(float(Summoning.weights(p)[id]) > 0, id + " in der Quelle")
		p.monsters[id] = {"level": 34, "stage": 3, "shards": 2}
		var reload := Profile.new()
		reload.from_dict(p.to_dict())
		eq(reload.monsters[id].stage, 3, id + " behält seine Stufe")
		eq(reload.summon_focus, id, id + " bleibt ausgewählt")


func test_jede_neue_faehigkeit_im_kampf() -> void:
	for id: String in FAMILIES:
		for stage in [2, 3]:
			var sim := _arena(id, stage)
			var m: MonsterUnit = sim.monsters[2]
			var e := _target(sim)
			var casts: Array = []
			sim.ability_used.connect(func(_m: MonsterUnit, action: String, _at: Vector2, _targets: Array) -> void: casts.append(action))
			ok(sim.cast_ability(2), id + " löst aus")
			eq(casts, [m.ability], m.ability + " sendet ein Signal")
			ok(not sim.cast_ability(2), "Abklingzeit")
			if id == "taktling":
				ok(m.haste_left > 0.0, "Segen")
			else:
				ok(e.hp < e.max_hp, m.ability + " trifft")


func test_dornpfau_verstaerkt_kontrolle() -> void:
	var sim := _arena("klettling")
	var e := _target(sim)
	var m: MonsterUnit = sim.monsters[2]
	sim.damage_enemy(e, 100.0, m)
	var hit := e.max_hp - e.hp
	sim.slow_enemy(e, 0.2, 2.0)
	sim.stun_enemy(e, 0.5, "wurzel")
	var before := e.hp
	sim.damage_enemy(e, 100.0, m)
	ok(is_equal_approx(before - e.hp, 1.6 * hit), "Bonus nur einmal bei zwei Zuständen")


func test_glutkammer_und_nachladen() -> void:
	var sim := _arena("russling")
	var m: MonsterUnit = sim.monsters[2]
	var e := _target(sim)
	_target(sim, Vector2(1.0, 0.2))
	_target(sim, Vector2(-2.0, 0))
	var hits: Array = []
	sim.monster_attacked.connect(func(_m: MonsterUnit, _e: EnemyUnit, v: Array) -> void: hits.append(v.size()))
	for i in 4:
		m.cooldown = 0.0
		sim._act_monsters(0.01)
	eq(hits, [1, 1, 2, 1], "jeder dritte Schuss")
	ok(sim.cast_ability(2) and e.burn_left > 0.0, "Kraterherz brennt")
	m.cooldown = 0.0
	sim._act_monsters(0.01)
	eq(hits.back(), 2, "direkt wieder geladen")


func test_wal_schiebt_erst_beim_vierten_treffer() -> void:
	var sim := _arena("wogling")
	var e := _target(sim)
	for i in 4:
		sim.monsters[2].cooldown = 0.0
		sim._act_monsters(0.01)
		eq(e.push_left > 0.0, i == 3, "Welle %d" % i)


func test_erzdachs_verstaerkt_nur_den_schildanteil() -> void:
	var sim := _arena("schuerfling")
	var e := _target(sim)
	e.shield = 60.0
	e.max_shield = 60.0
	sim.damage_enemy(e, 30.0, sim.monsters[2])
	ok(e.shield == 0.0 and is_equal_approx(e.max_hp - e.hp, 10.0), "20 Schaden brechen den Schild, 10 bleiben")


func test_sturmsegler_nutzt_eine_gerade_schneise() -> void:
	var sim := _arena("segling")
	var m: MonsterUnit = sim.monsters[2]
	var e := _target(sim)
	var next := _target(sim, Vector2(2.6, -0.2))
	var side := _target(sim, Vector2(1.75, 1.04))
	_target(sim, Vector2(-1, 0))
	_target(sim, Vector2(8, 0))
	eq(sim._victims(m, e), [e, next], "vorwärts, nur in Reichweite")
	var ends: Array[Vector2] = []
	sim.ability_used.connect(func(_m: MonsterUnit, _action: String, at: Vector2, _targets: Array) -> void: ends.append(at))
	ok(sim.cast_ability(2) and side.stun_left > 0.0, "Orkanflug ist breiter")
	ok(ends.front().is_equal_approx(m.pos + Vector2.RIGHT * sim.monster_range(m)), "Windbahn endet an der Reichweitengrenze")


func test_zeitweberin_loest_keine_schleife_aus() -> void:
	var sim := _arena("taktling")
	var m: MonsterUnit = sim.monsters[2]
	var ally := sim.place("moosling", 1)
	ally.pos = m.pos + Vector2.UP
	ally.autocast = false
	ally.ability_left = 2.5
	ally.daze_left = 1.5
	_target(sim)
	m.attack_count = 2
	sim._act_monsters(0.01)
	ok(is_equal_approx(ally.ability_left, 1.5), "dritter Schuss spart eine Sekunde")
	var ready: Array = []
	sim.ability_ready.connect(func(a: MonsterUnit) -> void: ready.append(a))
	ok(sim.cast_ability(2), "Stundenkreis")
	eq(ready, [ally], "genau ein Bereitschaftssignal")
	ok(ally.daze_left == 0 and ally.ability_left == 0, "befreit und bereit")
	eq(m.ability_left, m.ability_total, "keine eigene Abkürzung")


func test_alle_helden_zaubern_und_landen_wieder() -> void:
	for id: String in MonsterCatalog.ALL:
		for t in range(1, 4):
			var f := UnitFactory.monster(id, t)
			var skill := AbilityCatalog.for_monster(id, t)
			f.attack(Vector3.RIGHT)
			f.advance(0.08)
			if t >= 2:
				f.perform_skill(Vector3.RIGHT, FxAbilities.IMPACT[skill])
				f.advance(0.08)
				ok(f._gather > 0 or f._surge > 0, skill + " bewegt sich")
			for i in 21:
				f.advance(0.05)
			ok(f._pivot.transform.is_finite() and f._skill_t < 0, id + " landet")
			f.free()


func test_hinweis_auf_verwandlung_prueft_alle_kosten() -> void:
	var p := Profile.new()
	p.monsters["segling"] = {"level": 9, "stage": 1, "shards": 10}
	p.essence = Progression.evolve_essence(p, 1)
	ok(Progression.level_opens_evolution(p, "segling"), "nur ein Level fehlt")
	p.essence -= 1
	ok(not Progression.level_opens_evolution(p, "segling"), "Essenz fehlt")
	p.essence += 1
	p.monsters.segling.shards = 9
	ok(not Progression.level_opens_evolution(p, "segling"), "Splitter fehlen")
	p.monsters.segling.stage = 3
	ok(not Progression.level_opens_evolution(p, "segling"), "bereits letzte Form")
