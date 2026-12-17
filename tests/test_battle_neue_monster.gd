extends TestCase
## Die sechs neuen Monsterlinien und ihre besonderen Angriffe und Fähigkeiten.


func _arena(team: Dictionary, map_id: String = MapData.DEFAULT_ID) -> BattleSim:
	var sim := BattleSim.new(MapData.new(map_id), team)
	sim.tau = 10000
	sim.wave = 1
	sim.wave_active = true
	sim.open_waves.append(1)
	return sim


func test_katalog_deckt_jedes_element_viermal_und_jede_seltenheit_ab() -> void:
	eq(MonsterCatalog.ALL.size(), 24, "vierundzwanzig Monsterlinien")
	var by_element: Dictionary = {}
	var by_rarity: Array[int] = [0, 0, 0, 0]
	for id: String in MonsterCatalog.ALL:
		var def: Dictionary = MonsterCatalog.ALL[id]
		var el := String(def["element"])
		by_element[el] = int(by_element.get(el, 0)) + 1
		by_rarity[int(def["rarity"])] += 1
		eq((def["stages"] as Array).size(), 3, id + " hat drei Stufen")
	for el: String in ElementCatalog.ALL:
		eq(int(by_element.get(el, 0)), 4, "vier Linien für " + el)
	for r in 4:
		ok(by_rarity[r] >= 2, "Seltenheit %d mehrfach besetzt: %d" % [r, by_rarity[r]])


func test_wolkling_trifft_mehrere_ziele_mit_salve() -> void:
	for stage in [1, 2, 3]:
		var sim := _arena({"wolkling": {"stage": stage, "level": 1}})
		var m := sim.place("wolkling", 2)
		m.ability_left = 999.0
		for i in 5:
			sim._spawn("nebling", 1, 16.0 + i * 0.35)
		var hit_counts: Array[int] = []
		sim.monster_attacked.connect(func(_m: MonsterUnit, _t: EnemyUnit, victims: Array) -> void: hit_counts.append(victims.size()))
		sim.tick(0.05)
		eq(hit_counts.size(), 1, "ein Angriff")
		eq(hit_counts[0], 1 + stage, "Stufe %d trifft %d Ziele" % [stage, 1 + stage])


func test_pilzling_und_leuchtling_markieren_ihre_ziele() -> void:
	var sim := _arena({"pilzling": {"stage": 2, "level": 1}, "leuchtling": {"stage": 3, "level": 1}})
	var pilz := sim.place("pilzling", 2)
	pilz.ability_left = 999.0
	var e1 := sim._spawn("klotz", 1, 16.4)
	var e2 := sim._spawn("klotz", 1, 16.9)
	sim.tick(0.05)
	ok(e1.mark_left > 0.0 and e2.mark_left > 0.0, "Pilzling markiert im Umkreis")
	ok(is_equal_approx(e1.mark, 0.25), "Sporenmal wächst mit der Stufe")

	var sim2 := _arena({"leuchtling": {"stage": 3, "level": 1}})
	var falter := sim2.place("leuchtling", 2)
	falter.ability_left = 999.0
	var ziel := sim2._spawn("pflegerin", 1, 16.5)
	sim2.tick(0.05)
	ok(ziel.mark_left > 0.0 and is_equal_approx(ziel.mark, 0.35), "Leuchtmal auf Stufe 3")


func test_kristalling_bricht_panzer_und_schilde() -> void:
	var sim := _arena({"kristalling": {"stage": 2, "level": 1}})
	var m := sim.place("kristalling", 2)
	m.ability_left = 999.0
	var armored := sim._spawn("panzer", 1, 16.5)
	armored.max_hp = 1000.0
	armored.hp = 1000.0
	var raw := sim.attack_damage(m) * ElementCatalog.factor(ElementCatalog.effect(m.element(), armored.weak, armored.resist))
	sim.tick(0.05)
	ok(armored.break_left > 2.0, "Rüstung sofort aufgebrochen")
	ok(is_equal_approx(1000.0 - armored.hp, raw), "erster Treffer geht schon ungebremst durch")

	var shielded := sim._spawn("schildwicht", 1, 17.5)
	shielded.max_shield = 1000.0
	shielded.shield = 1000.0
	m.cooldown = 0.0
	m.priority = MonsterUnit.Priority.FIRST
	sim.tick(0.05)
	var expected_shield := sim.attack_damage(m) * (1.0 + BattleSim.SUNDER_SHIELD_BONUS)
	ok(is_equal_approx(1000.0 - shielded.shield, expected_shield), "+50 % Schaden gegen Schilde")


func test_flammling_verbrennt_und_staerkt_nachbarn() -> void:
	var sim := _arena({"flammling": {"stage": 3, "level": 1}, "glutfunk": {"stage": 1, "level": 1}}, "wasserfallklamm")
	var solo := sim.place("glutfunk", 5)
	var base_dmg := sim.attack_damage(solo)
	var phoenix := sim.place("flammling", 6)
	phoenix.ability_left = 999.0
	solo.cooldown = 999.0
	ok(sim.attack_damage(solo) > base_dmg * 1.35, "Phönix-Aura stärkt Nachbarn")
	var foe := sim._spawn("panzer", 1, 44.0)
	sim.tick(0.05)
	ok(foe.burn_left > 2.0 and foe.burn_dps > 0.0, "Grundangriff steckt in Brand")


func test_neue_stufe_3_faehigkeiten_wirken_wie_beschrieben() -> void:
	var sim := _arena({"flammling": {"stage": 3, "level": 1}, "perling": {"stage": 3, "level": 1}}, "wasserfallklamm")
	var phoenix := sim.place("flammling", 6)
	var otter := sim.place("perling", 5)
	phoenix.ability_left = 0.0
	phoenix.autocast = false
	otter.ability_left = 0.0
	otter.autocast = false
	var foe := sim._spawn("schildwicht", 1, 44.0)
	foe.max_hp = 5000.0
	foe.hp = 5000.0
	sim.lives = 14
	ok(sim.cast_ability(6), "Phönixglanz ausgelöst")
	eq(sim.lives, 15, "Quelle um 1 geheilt")
	ok(foe.burn_left > 4.0 and otter.haste_left > 0.0, "Gegner brennt, Verbündeter beschleunigt")
	ok(sim.cast_ability(5), "Gezeitenbruch ausgelöst")
	eq(foe.shield, 0.0, "Schild fortgerissen")
	ok(foe.push_left > 0.0 and foe.slow_left > 0.0, "zurückgespült und verlangsamt")
