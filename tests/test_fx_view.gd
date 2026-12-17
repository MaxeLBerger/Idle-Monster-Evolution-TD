extends TestCase
## Effekte laufen ohne Fenster: FxView wird von Hand weitergerechnet.

const DT := 1.0 / 60.0


func _team(stage: int) -> Dictionary:
	var out: Dictionary = {}
	for id: String in MonsterCatalog.ALL:
		out[id] = {"stage": stage, "level": 1}
	return out


func _sim(stage: int = 1) -> BattleSim:
	var sim := BattleSim.new(MapData.new(), _team(stage))
	sim.tau = 100000
	return sim


func _view(sim: BattleSim) -> FxView:
	var fx := FxView.new()
	fx.bind(sim)
	return fx


func _run(sim: BattleSim, fx: FxView, seconds: float, speed: int = 1) -> void:
	for i in int(seconds / DT):
		for s in speed:
			sim.tick(DT)
		fx.advance(DT)


func _enemy(sim: BattleSim, at: Vector2, hp: float = 100000.0) -> EnemyUnit:
	var e := EnemyUnit.new()
	e.id = "nebling"
	e.hp = hp
	e.max_hp = hp
	e.pos = at
	e.tau = int(EnemyCatalog.ALL["nebling"]["tau"])
	sim.enemies.append(e)
	return e


## Ein einzelner Angriff der Linie auf einen Gegner neben Bauplatz 1.
func _one_attack(id: String, stage: int, hp: float = 100000.0) -> Array:
	var sim := _sim(stage)
	var fx := _view(sim)
	var m := sim.place(id, 1)
	fx.advance(3.0)
	fx.advance(3.0)
	var e := _enemy(sim, m.pos + Vector2(1.5, 0.0), hp)
	sim.monster_attacked.emit(m, e, [e])
	return [sim, fx, m, e]


func test_jede_linie_schiesst_und_raeumt_auf() -> void:
	for id: String in MonsterCatalog.ALL:
		for stage in [1, 2, 3]:
			var made := _one_attack(id, stage)
			var fx: FxView = made[1]
			eq(fx.active_shots(), 1, id + " Schuss")
			fx.advance(DT)
			ok(fx.kit.alive() > 0 or fx.kit.streak.shown() > 0, "%s Stufe %d zeigt etwas" % [id, stage])
			for i in 300:
				fx.advance(DT)
			eq(fx.active_shots(), 0, id + " Schuss vorbei")
			eq(fx.kit.alive(), 0, id + " keine Reste")
			fx.free()


func test_stufe_drei_ist_praechtiger_als_stufe_eins() -> void:
	for id: String in MonsterCatalog.ALL:
		var drawn: Array[int] = []
		for stage in [1, 3]:
			var made := _one_attack(id, stage)
			var fx: FxView = made[1]
			var sum := 0
			for i in 60:
				fx.advance(DT)
				for b in fx.kit.batches:
					sum += b.shown()
			drawn.append(sum)
			fx.free()
		ok(drawn[1] > drawn[0] * 1.2, "%s: Stufe 3 (%d) gegen Stufe 1 (%d)" % [id, drawn[1], drawn[0]])


func test_zahl_und_verpuffen_warten_auf_den_einschlag() -> void:
	var made := _one_attack("kiesling", 1, 5.0)
	var sim: BattleSim = made[0]
	var fx: FxView = made[1]
	var e: EnemyUnit = made[3]
	# Was die Simulation direkt nach monster_attacked meldet.
	sim.damage_enemy(e, 40.0, made[2])
	ok(not e.alive, "Ziel ist in der Simulation besiegt")
	fx.advance(DT)
	eq(fx.numbers.alive(), 0, "noch keine Zahl im Flug")
	eq(fx.screen.sent, 0, "noch keine Tropfen")
	fx.advance(fx.flight_time("stein"))
	eq(fx.numbers.alive(), 1, "Zahl beim Einschlag")
	eq(fx.screen.sent, int(EnemyCatalog.ALL["nebling"]["tau"]), "Tropfen tragen das Tau")
	for i in 200:
		fx.advance(DT)
	eq(fx.screen.arrived, fx.screen.sent, "alle Tropfen angekommen")
	eq(fx.screen.flying(), 0, "keiner fliegt mehr")
	fx.free()


func test_rasche_treffer_werden_zusammengezaehlt() -> void:
	var sim := _sim()
	var fx := _view(sim)
	var m := sim.place("glutfunk", 1)
	var e := _enemy(sim, m.pos)
	for i in 5:
		sim.enemy_damaged.emit(e, 7.0, m)
		fx.advance(DT)
	eq(fx.numbers.alive(), 1, "eine Zahl")
	eq(fx.numbers.total(), 35.0, "Summe")
	fx.free()


func test_nahe_zahlen_stapeln_sich() -> void:
	var numbers := FxNumbers.new()
	numbers.add(_enemy(_sim(), Vector2.ZERO), Vector3.ZERO, 100.0, Color.WHITE, false)
	numbers.add(_enemy(_sim(), Vector2.ZERO), Vector3(0.5, 0, 0), 100.0, Color.WHITE, false)
	eq(numbers.alive(), 2, "zwei Gegner, zwei Zahlen")
	ok(numbers._live[1].pos.y > numbers._live[0].pos.y + 0.4, "die zweite steht darüber")
	numbers.free()


func test_tempo_beschleunigt_die_geschosse() -> void:
	var fx := FxView.new()
	var normal := fx.flight_time("stein")
	fx.tempo = 4.0
	eq(fx.flight_time("stein"), normal / 4.0, "Flugzeit bei vierfachem Tempo")
	fx.free()


func test_ziffern_sind_gezeichnet() -> void:
	var image := FxAssets.texture("digits").get_image()
	for g in FxAssets.GLYPHS.length():
		var filled := 0
		for y in FxAssets.GLYPH_H:
			for x in FxAssets.GLYPH_W:
				if image.get_pixel(g * FxAssets.GLYPH_W + x, y).r > 0.5:
					filled += 1
		ok(filled > 100, "Zeichen %s: %d Pixel" % [FxAssets.GLYPHS[g], filled])


func test_tau_tropfen_melden_den_vollen_betrag() -> void:
	var sim := _sim()
	var fx := _view(sim)
	var got: Array[int] = [0]
	fx.tau_arrived.connect(func(amount: int) -> void: got[0] += amount)
	sim.place("kiesling", 1)
	var before := sim.tau
	sim.sell(1)
	for i in 200:
		fx.advance(DT)
	eq(got[0], sim.tau - before, "Zurückrufen")
	fx.free()


func test_schwerer_kampf_bleibt_im_vorrat() -> void:
	var sim := _sim(3)
	var fx := _view(sim)
	var slot := 0
	for id: String in MonsterCatalog.ALL:
		sim.place(id, slot + 1)
		slot += 1
	sim.lives = 100000
	sim.wave = 8
	sim.start_wave()
	for i in 80:
		_enemy(sim, sim.map.position_at(i * 0.7), 1.0e9).distance = i * 0.7
	var most := 0
	for i in 600:
		for s in 4:
			sim.tick(DT)
		fx.advance(DT)
		most = maxi(most, fx.kit.alive())
	ok(most > 100, "es ist wirklich etwas los: %d" % most)
	for b in fx.kit.batches:
		ok(b.created <= b.limit, "Vorrat eingehalten: %d von %d" % [b.created, b.limit])
	ok(fx.shots_created <= maxi(12, sim.monsters.size() * 2), "Schussobjekte werden wiederverwendet: %d" % fx.shots_created)
	ok(fx.numbers.alive() <= FxNumbers.MAX, "Zahlen begrenzt")
	ok(fx.screen.flying() <= FxScreen.MAX_DROPS, "Tropfen begrenzt")
	fx.free()


func test_effekte_veraendern_die_simulation_nicht() -> void:
	var result: Array = []
	for with_fx in [false, true]:
		var sim := _sim()
		sim.tau = 500
		var fx: FxView = _view(sim) if with_fx else null
		var slot := 1
		for id: String in ["moosling", "glutfunk", "troepfling", "zirpel"]:
			sim.place(id, slot)
			slot += 1
		sim.upgrade(1)
		for wave in 3:
			sim.start_wave()
			var steps := 0
			while sim.wave_active and steps < 6000:
				sim.tick(DT)
				if fx != null:
					fx.advance(DT)
				steps += 1
		sim.sell(2)
		result.append([sim.kills, sim.lives, sim.tau, sim.gold_earned, sim.waves_cleared])
		if fx != null:
			fx.free()
	eq(result[1], result[0], "gleicher Verlauf mit und ohne Effekte")


func test_ruhige_bewegung_wackelt_nicht() -> void:
	var sim := _sim()
	var fx := _view(sim)
	sim.wave_started.emit(1)
	var e := _enemy(sim, Vector2(13, 5))
	sim.enemy_leaked.emit(e)
	ok(fx.shake_strength() > 0.0, "Treffer auf die Quelle wackelt")
	ok(fx.screen.flying() == 0 and fx.kit.alive() > 0, "Effekt an der Quelle")
	fx.calm = true
	eq(fx.shake_strength(), 0.0, "ruhig: kein Wackeln")
	fx.free()


func test_wellen_und_niederlage_zeigen_etwas() -> void:
	var sim := _sim()
	var fx := _view(sim)
	sim.place("pusteling", 1)
	sim.place("glutfunk", 2)
	for step: Callable in [func() -> void: sim.wave_started.emit(1), func() -> void: sim.wave_cleared.emit(1, 28),
			func() -> void: sim.battle_lost.emit(1), func() -> void: sim.upgrade(1)]:
		var before := fx.kit.alive()
		step.call()
		ok(fx.kit.alive() > before, "neue Teilchen")
	for i in 60:
		fx.advance(DT)
	ok(fx.screen.vignette_strength() > 0.3, "Niederlage dunkelt den Rand ab")
	ok(fx.kit.wave.shown() > 0, "Aura liegt am Boden")
	fx.free()


func test_unbekannte_linie_und_gegner_stuerzen_nicht_ab() -> void:
	var sim := _sim()
	var fx := _view(sim)
	var m := MonsterUnit.new()
	m.id = "neuling"
	m.pos = Vector2.ZERO
	m.stats = {"element": "erz", "color": Color.ORANGE, "range": 3.0, "splash": 0.0, "aura": 0.0, "slow": 0.0}
	var e := _enemy(sim, Vector2(1, 0))
	e.id = "unbekannt"
	sim.monster_attacked.emit(m, e, [e])
	sim.enemy_damaged.emit(e, 10.0, m)
	sim.enemy_died.emit(e)
	for i in 120:
		fx.advance(DT)
	eq(fx.active_shots(), 0, "Schuss vorbei")
	ok(FxStyle.of("erz", Color.ORANGE).core == Color.ORANGE, "Ersatzfarbe aus dem Katalog")
	fx.free()


## Die Linie, der eine Fähigkeit gehört, und die Stufe, ab der sie sie hat.
func _owner_of(ability: String) -> Array:
	for id: String in MonsterCatalog.ALL:
		var list: Array = MonsterCatalog.ALL[id].get("abilities", [])
		if list.has(ability):
			return [id, list.find(ability) + 2]
	return []


func test_jede_faehigkeit_zeigt_etwas_und_raeumt_auf() -> void:
	for ability: String in AbilityCatalog.ALL:
		var owner := _owner_of(ability)
		ok(not owner.is_empty(), ability + " gehört einer Linie")
		var sim := _sim(owner[1])
		var fx := _view(sim)
		var m := sim.place(owner[0], 1)
		var ally := sim.place("kiesling" if owner[0] != "kiesling" else "zirpel", 2)
		fx.advance(3.0)
		fx.advance(3.0)
		var segen: bool = AbilityCatalog.ALL[ability]["kind"] == "segen"
		var targets: Array = [ally] if segen else [_enemy(sim, m.pos + Vector2(1.5, 0.0)), _enemy(sim, m.pos + Vector2(2.0, 0.5))]
		ok(FxAbilities.IMPACT.has(ability), ability + " hat einen Zeitpunkt")
		sim.ability_used.emit(m, ability, m.pos + Vector2(1.5, 0.0), targets)
		var most := 0
		for i in 30:
			fx.advance(DT)
			most = maxi(most, fx.kit.alive())
		ok(most > 20, "%s ist ein Höhepunkt: %d Teilchen" % [ability, most])
		for i in 400:
			fx.advance(DT)
		eq(fx.active_shots(), 0, ability + " vorbei")
		eq(fx.kit.alive(), 0, ability + " keine Reste")
		fx.free()


func test_faehigkeit_zeigt_den_schaden_erst_beim_einschlag() -> void:
	var sim := _sim(3)
	var fx := _view(sim)
	var m := sim.place("kiesling", 1)
	var e := _enemy(sim, m.pos + Vector2(1.5, 0.0), 5.0)
	sim.ability_used.emit(m, "bergsturz", e.pos, [e])
	sim.damage_enemy(e, 40.0, m, "faehigkeit")
	fx.advance(DT)
	eq(fx.numbers.alive(), 0, "Felsen fallen noch")
	eq(fx.screen.sent, 0, "noch keine Tropfen")
	fx.advance(float(FxAbilities.IMPACT["bergsturz"]))
	eq(fx.numbers.alive(), 1, "Zahl beim Aufprall")
	eq(fx.screen.sent, e.tau, "Tropfen beim Aufprall")
	ok(fx.shake_strength() > 0.0, "Aufprall wackelt")
	fx.free()


func test_brand_bleibt_dezent_und_wartet_nicht() -> void:
	var made := _one_attack("glutfunk", 1)
	var sim: BattleSim = made[0]
	var fx: FxView = made[1]
	var e: EnemyUnit = made[3]
	sim.damage_enemy(e, 3.0, made[2], "brand")
	eq(fx.numbers.alive(), 1, "Brandzahl sofort, nicht erst beim Einschlag")
	ok(fx.numbers._live[0].size < 0.8, "kleiner als ein Treffer")
	fx.free()


func test_zustaende_sind_sichtbar() -> void:
	var sim := _sim(2)
	var fx := _view(sim)
	sim.place("moosling", 1)
	var e := _enemy(sim, Vector2(3, 3))
	# Erst die Teilchen vom Aufstellen ausklingen lassen.
	fx.advance(3.0)
	fx.advance(3.0)
	var before := _drawn(fx)
	# Wurzeln, Sterne und Schildkuppel zeigt die Figur, die Effekte doppeln sie nicht.
	e.stun_left = 2.0
	e.stun_kind = "wurzel"
	e.shield = 20.0
	e.max_shield = 20.0
	fx.advance(DT)
	eq(_drawn(fx), before, "nichts doppelt")
	e.burn_left = 2.0
	e.mark_left = 2.0
	e.break_left = 2.0
	for i in 20:
		fx.advance(DT)
	ok(_drawn(fx) > before + 5, "Zeichen am Gegner: %d statt %d" % [_drawn(fx), before])
	e.alive = false
	sim.enemies.clear()
	for i in 300:
		fx.advance(DT)
	eq(fx.kit.alive(), 0, "keine Reste, wenn der Gegner fort ist")
	fx.free()


func _drawn(fx: FxView) -> int:
	var sum := 0
	for b in fx.kit.batches:
		sum += b.shown()
	return sum


func test_schilde_heilung_boss_und_quelle() -> void:
	var sim := _sim(2)
	var fx := _view(sim)
	var m := sim.place("moosling", 1)
	var e := _enemy(sim, Vector2(3, 3))
	var other := _enemy(sim, Vector2(3.6, 3))
	for step: Callable in [func() -> void: sim.shield_broken.emit(e), func() -> void: sim.shield_restored.emit(e),
			func() -> void: sim.enemy_healed.emit(e, 12.0, other), func() -> void: sim.enemy_split.emit(e, [other]),
			func() -> void: sim.enemy_dashed.emit(e, 1.0), func() -> void: sim.boss_phase_changed.emit(e, 2),
			func() -> void: sim.boss_summoned.emit(e, [other]), func() -> void: sim.boss_breath.emit(e, [m], 2.0),
			func() -> void: sim.life_restored.emit(1), func() -> void: sim.ability_ready.emit(m),
			func() -> void: sim.status_applied.emit(e, "panzerbruch", 3.0),
			func() -> void: sim.campaign_cleared.emit(12)]:
		var before := fx.kit.alive()
		step.call()
		ok(fx.kit.alive() > before, "neue Teilchen")
		fx.advance(DT)
	eq(fx.numbers.total(), 12.0, "Heilzahl")
	ok(fx.numbers._live[0].plus, "mit Pluszeichen")
	fx.free()


func test_unbekannte_faehigkeit_stuerzt_nicht_ab() -> void:
	var sim := _sim()
	var fx := _view(sim)
	var m := sim.place("moosling", 1)
	sim.ability_used.emit(m, "gibtesnicht", m.pos, [])
	for i in 200:
		fx.advance(DT)
	eq(fx.active_shots(), 0, "vorbei")
	fx.free()


func test_gewitter_aus_faehigkeiten_bleibt_im_vorrat() -> void:
	var sim := _sim(3)
	var fx := _view(sim)
	var targets: Array = []
	for i in 80:
		targets.append(_enemy(sim, sim.map.position_at(i * 0.5), 1.0e9))
	var ids: Array = MonsterCatalog.ALL.keys()
	var per_batch := sim.map.slots.size() - 1
	for start in range(0, ids.size(), per_batch):
		for slot: int in sim.monsters.keys():
			sim.sell(slot)
		sim.tau = 100000
		var units: Array[MonsterUnit] = []
		for k in mini(per_batch, ids.size() - start):
			units.append(sim.place(String(ids[start + k]), k + 1))
		for round_nr in 3:
			for m in units:
				var ability := AbilityCatalog.for_monster(m.id, 3)
				var segen: bool = AbilityCatalog.ALL[ability]["kind"] == "segen"
				sim.ability_used.emit(m, ability, targets[0].pos, units if segen else targets)
			for i in 30:
				fx.advance(DT)
	for b in fx.kit.batches:
		ok(b.created <= b.limit, "Vorrat eingehalten: %d von %d" % [b.created, b.limit])
	ok(fx.shots_created <= 24, "Schussobjekte: %d" % fx.shots_created)
	fx.free()
