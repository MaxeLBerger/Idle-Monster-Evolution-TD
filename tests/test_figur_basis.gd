extends TestCase
## Figuren: jede Art und Stufe lässt sich bauen, wächst sichtbar, bleibt im Dreiecksbudget,
## und die Animationen laufen ohne Szenenbaum durch.

## Budgets für Android: viele Gegner gleichzeitig, wenige Monster.
const MONSTER_TRIANGLES := 18000
const ENEMY_TRIANGLES := 6000
const BOSS_TRIANGLES := 14000


func test_alle_monster_haben_eigene_figuren_die_wachsen() -> void:
	for id: String in MonsterCatalog.ALL:
		var last_height := 0.0
		for stage in range(1, MonsterCatalog.MAX_STAGE + 1):
			var figure := UnitFactory.monster(id, stage)
			var box := figure.bounds()
			ok(figure.mesh_count() > 3, "%s %d hat Teile" % [id, stage])
			ok(figure.part_node("eye_l") != null, "%s %d hat Augen" % [id, stage])
			ok(box.size.y > last_height, "%s %d ist größer als die Stufe davor" % [id, stage])
			# Die Bewegung darf nirgends tief eintauchen, deshalb feste Phasen statt Zufall.
			var lowest := box.position.y
			for n in 40:
				var moved := UnitFactory.monster(id, stage, n * 0.5)
				lowest = minf(lowest, moved.bounds().position.y)
				moved.free()
			ok(lowest > -0.18, "%s %d steht nicht im Boden (%.2f)" % [id, stage, lowest])
			ok(figure.triangle_count() <= MONSTER_TRIANGLES, "%s %d Dreiecke: %d" % [id, stage, figure.triangle_count()])
			last_height = box.size.y
			figure.free()


func test_stufengroessen_folgen_der_kunstbibel() -> void:
	for id: String in MonsterCatalog.ALL:
		var wanted := [0.85, 1.28, 1.85]
		for stage in range(1, 4):
			var figure := UnitFactory.monster(id, stage)
			ok(absf(figure.height - float(wanted[stage - 1])) < 0.12, "%s %d Höhe: %.2f" % [id, stage, figure.height])
			figure.free()


func test_alle_gegner_und_ersatzfiguren() -> void:
	for id: String in EnemyCatalog.ALL:
		var figure := UnitFactory.enemy(id)
		var budget := BOSS_TRIANGLES if EnemyCatalog.is_boss_id(id) else ENEMY_TRIANGLES
		ok(figure.is_ghost, id + " ist Nebel")
		ok(figure.part_node("eyes") != null, id + " hat Augen")
		ok(figure.triangle_count() <= budget, "%s Dreiecke: %d" % [id, figure.triangle_count()])
		figure.free()
	var fremd := UnitFactory.enemy("gibt_es_nicht")
	ok(fremd.mesh_count() > 0, "unbekannter Gegner bekommt Ersatz")
	fremd.free()
	for stage in range(1, 4):
		var neu := UnitFactory.monster("gibt_es_nicht", stage)
		ok(neu.mesh_count() > 0, "unbekanntes Monster bekommt Ersatz")
		neu.free()


func test_figuren_teilen_ihre_meshes() -> void:
	var a := UnitFactory.enemy("nebling")
	var b := UnitFactory.enemy("nebling")
	var mesh_a := (a.part_node("body") as MeshInstance3D).mesh
	ok(mesh_a == (b.part_node("body") as MeshInstance3D).mesh, "gleiches Mesh für gleiche Art")
	ok((a.part_node("body") as MeshInstance3D).material_override == FigureLook.ghost(), "gemeinsames Material")
	a.free()
	b.free()


func test_animationen_laufen_und_enden_in_ruhe() -> void:
	var figure := UnitFactory.monster("glutfunk", 2)
	figure.appear()
	figure.attack(Vector3(3, 0, 0))
	ok(figure.rotation.y > PI / 4.0 and figure.rotation.y <= PI / 2.0, "Angriff dreht sofort zum Ziel")
	figure.hurt()
	figure.celebrate()
	for i in 240:
		figure.advance(1.0 / 60.0)
	ok(absf(figure.rotation.y) < 0.05, "danach wieder zum Betrachter")
	var pivot := figure.get_node("pivot") as Node3D
	ok(pivot.position.length() < 0.05, "nach der Bewegung wieder am Platz")
	ok(absf(pivot.basis.get_scale().y - 1.0) < 0.05, "Größe wieder normal")
	figure.free()


func test_staerkung_waechst_und_leuchtet() -> void:
	var weak := UnitFactory.monster("moosling", 1)
	var before := weak.get_child_count()
	weak.set_boost(3)
	var with_ring := weak.get_child_count()
	ok(with_ring > before, "Ring und Funken")
	weak.set_boost(4)
	eq(weak.get_child_count(), with_ring + 2 + 1, "Stärke 4: zwei Funken mehr und die Krone")
	var four := weak.get_child_count()
	weak.set_boost(5)
	eq(weak.get_child_count(), four + 2 + 2, "Stärke 5: zwei Funken mehr, Lichtkranz und zweiter Ring")
	weak.free()
	var figure := UnitFactory.monster("moosling", 1)
	var pivot := figure.get_node("pivot") as Node3D
	figure.set_boost(5)
	for i in 60:
		figure.advance(1.0 / 60.0)
	ok(pivot.basis.get_scale().y > 1.15 and pivot.basis.get_scale().y < 1.35, "Stärkung macht rund ein Viertel größer")
	eq(figure.boost, 5, "Stufe der Stärkung")
	figure.set_boost(9)
	eq(figure.boost, BattleSim.MAX_BOOST, "höchstens MAX_BOOST")
	figure.free()


## Die Oberfläche färbt für Silhouetten direkt nach dem Einhängen alle Teile um. Ein
## Bodenschatten, den es da schon gibt, würde zum schwarzen Quadrat.
func test_neue_figur_hat_noch_keine_bodenmarke() -> void:
	for id: String in MonsterCatalog.ALL:
		var figure := UnitFactory.monster(id, 1)
		eq(figure.get_child_count(), 1, id + ": nur der Körper")
		figure.free()


func test_lebensbalken_nur_wenn_verletzt() -> void:
	var figure := UnitFactory.enemy("klotz")
	var before := figure.get_child_count()
	figure.set_health(1.0)
	eq(figure.get_child_count(), before, "heil: kein Balken")
	figure.set_health(0.5)
	eq(figure.get_child_count(), before + 1, "verletzt: Balken")
	figure.free()


func test_verpuffen_und_reichweite() -> void:
	var figure := UnitFactory.monster("zirpel", 1)
	figure.show_range(3.2)
	figure.hide_range()
	figure.vanish()
	ok(figure.is_vanishing(), "verpufft")
	for i in 40:
		figure.advance(1.0 / 60.0)
	ok((figure.get_node("pivot") as Node3D).basis.get_scale().y < 0.05, "am Ende unsichtbar klein")
	figure.free()


## Verpuffen darf nie mehr als zwei Zeichenaufrufe kosten und nie über den Vorrat wachsen.
func test_verpuffen_teilt_sich_einen_vorrat() -> void:
	var parent := Node3D.new()
	var poof := FigurePoof.of(parent)
	ok(FigurePoof.of(parent) == poof, "ein Vorrat je Elternknoten")
	eq(poof.get_child_count(), 2, "Funken und Wölkchen")
	ok(not (poof.get_child(0) as MultiMeshInstance3D).visible, "leer: nichts zu zeichnen")
	poof.burst(Color.WHITE, Vector3.ZERO, 0.5, 1.0, false)
	eq(poof.live(), 12, "Teilchen je Verpuffen")
	eq((poof.get_child(0) as MultiMeshInstance3D).multimesh.visible_instance_count, 6, "halb Funken")
	for i in 100:
		poof.burst(Color.WHITE, Vector3.ZERO, 1.2, 2.0, true)
	eq(poof.live(), FigurePoof.CAPACITY * 2, "Obergrenze")
	eq(poof.get_child_count(), 2, "keine weiteren Knoten")
	poof.advance(FigurePoof.LIFE)
	eq(poof.live(), 0, "abgelaufen")
	ok(not (poof.get_child(1) as MultiMeshInstance3D).visible, "wieder unsichtbar")
	parent.free()


func test_porträtkamera_zeigt_die_ganze_figur() -> void:
	var small := UnitFactory.monster("moosling", 1)
	var big := UnitFactory.monster("moosling", 3)
	var near := UnitFactory.portrait_camera(small)
	var far := UnitFactory.portrait_camera(big)
	ok(far.position.length() > near.position.length(), "größere Figur, weiter weg")
	for node: Node in [small, big, near, far]:
		node.free()


func test_schild_betaeubung_und_phasen() -> void:
	var figure := UnitFactory.enemy("schildwicht")
	var before := figure.get_child_count()
	figure.set_shield(1.0)
	eq(figure.get_child_count(), before + 1, "voller Schild: nur die Kuppel")
	figure.set_shield(0.4)
	eq(figure.get_child_count(), before + 2, "angeschlagen: dazu der Balken")
	figure.set_shield(0.0)
	var dome := figure.get_child(before) as MeshInstance3D
	ok(not dome.visible, "gebrochen: keine Kuppel")
	figure.set_stun("wurzel")
	figure.set_stun("betaeubt")
	figure.advance(0.1)
	eq(figure.stun_kind, "betaeubt", "betäubt")
	figure.set_stun("")
	figure.free()

	var boss := UnitFactory.enemy("nebelfuerst")
	var ward := boss.part_node("orbit_ward")
	var blaze := boss.part_node("fury_l")
	boss.set_phase(1)
	ok(not ward.visible and not blaze.visible, "Phase 1: ohne Zusätze")
	boss.set_phase(2)
	ok(ward.visible and not blaze.visible, "Phase 2: Frostschilde")
	boss.set_phase(3)
	ok(ward.visible and blaze.visible, "Phase 3: Zornflammen")
	ok(boss.triangle_count() <= BOSS_TRIANGLES, "Boss Dreiecke: %d" % boss.triangle_count())
	boss.free()


func test_massensterben_bleibt_begrenzt() -> void:
	var sim := BattleSim.new(MapData.new(), {})
	var views := UnitViews.new()
	views.bind(sim)
	var enemies: Array[EnemyUnit] = []
	var figures: Array[UnitFigure] = []
	for i in UnitViews.MAX_VANISHING + 3:
		var e: EnemyUnit = sim.call("_spawn", "nebling", 1, float(i))
		enemies.append(e)
		figures.append(views.figure_of(e))
	for e in enemies:
		sim.enemy_died.emit(e)
	var shrinking := 0
	for figure in figures:
		ok(figure.is_vanishing(), "jede verschwindet")
		if not figure.is_queued_for_deletion():
			shrinking += 1
	eq(shrinking, UnitViews.MAX_VANISHING, "höchstens so viele schrumpfen zugleich")
	views.free()


func test_gegner_teilen_sich_die_bodenschatten() -> void:
	var sim := BattleSim.new(MapData.new(), {})
	var views := UnitViews.new()
	views.bind(sim)
	var shadows := views.get_child(0) as FigureShadows
	ok(shadows != null and not shadows.visible, "ohne Gegner nichts zu zeichnen")
	var e: EnemyUnit = sim.call("_spawn", "nebling", 1, 1.0)
	sim.call("_spawn", "klotz", 1, 2.0)
	views._process(0.0)
	eq(shadows.multimesh.visible_instance_count, 2, "ein Schatten je Gegner")
	ok(views.figure_of(e).shared_shadow, "die Figur zeichnet keinen eigenen")
	sim.enemy_died.emit(e)
	views._process(0.0)
	eq(shadows.multimesh.visible_instance_count, 2, "beim Schrumpfen bleibt der Schatten")
	views.free()


func test_treffer_wirkt_erst_beim_einschlag() -> void:
	var sim := BattleSim.new(MapData.new(), {"moosling": {"stage": 1, "level": 1}})
	var views := UnitViews.new()
	views.bind(sim)
	var monster := sim.place("moosling", 1)
	sim.start_wave()
	for i in 30:
		sim.tick(1.0 / 30.0)
	var enemy := sim.enemies[0]
	var figure := views.figure_of(enemy)
	views._process(0.0)
	enemy.hp = enemy.max_hp * 0.5
	enemy.last_kind = "treffer"
	sim.enemy_damaged.emit(enemy, 1.0, monster)
	eq(figure.health(), 1.0, "Geschoss fliegt noch")
	views._process(0.1)
	eq(figure.health(), 1.0, "immer noch unterwegs")
	views._process(0.2)
	ok(absf(figure.health() - 0.5) < 0.01, "eingeschlagen")
	enemy.hp = enemy.max_hp * 0.4
	enemy.last_kind = "brand"
	sim.enemy_damaged.emit(enemy, 1.0, monster)
	ok(absf(figure.health() - 0.4) < 0.01, "Brand wirkt sofort")
	enemy.hp = enemy.max_hp * 0.9
	views._process(0.1)
	ok(absf(figure.health() - 0.9) < 0.01, "Heilung zieht den Balken nach")
	views.tempo = 3.0
	enemy.hp = enemy.max_hp * 0.2
	enemy.last_kind = "treffer"
	sim.enemy_damaged.emit(enemy, 1.0, monster)
	views._process(0.1)
	ok(absf(figure.health() - 0.2) < 0.01, "bei Tempo 3 schneller")
	views.free()


func test_ansicht_folgt_der_simulation() -> void:
	var sim := BattleSim.new(MapData.new(), {"moosling": {"stage": 2, "level": 1}})
	var views := UnitViews.new()
	views.bind(sim)
	var monster := sim.place("moosling", 1)
	var figure := views.figure_at(1)
	ok(figure != null, "Figur zum Monster")
	views.show_range(1)
	sim.upgrade(1)
	eq(figure.boost, monster.boost, "Stärkung kommt an")
	sim.start_wave()
	for i in 30:
		sim.tick(1.0 / 30.0)
	ok(not sim.enemies.is_empty() and views.figure_of(sim.enemies[0]) != null, "Figur zum Gegner")
	views._process(1.0 / 30.0)
	sim.sell(1)
	ok(views.figure_at(1) == null and figure.is_vanishing(), "verkauft: Figur verpufft")
	views.free()


func test_faehigkeit_und_todesstoss_warten_auf_den_einschlag() -> void:
	var sim := BattleSim.new(MapData.new(), {"moosling": {"stage": 2, "level": 1}})
	var views := UnitViews.new()
	views.bind(sim)
	views.tempo = 1.0
	var monster := sim.place("moosling", 1)
	var enemy: EnemyUnit = sim.call("_spawn", "klotz", 1, 1.0)
	var figure := views.figure_of(enemy)
	var wait := float(FxAbilities.IMPACT[monster.ability])
	enemy.hp = enemy.max_hp * 0.5
	enemy.last_kind = "faehigkeit"
	sim.enemy_damaged.emit(enemy, 1.0, monster)
	views._process(wait - 0.05)
	eq(figure.health(), 1.0, "Fähigkeit noch unterwegs")
	views._process(0.1)
	ok(absf(figure.health() - 0.5) < 0.01, "Fähigkeit eingeschlagen")
	enemy.hp = 0.0
	enemy.alive = false
	enemy.last_kind = "treffer"
	sim.enemy_damaged.emit(enemy, 1.0, monster)
	sim.enemy_died.emit(enemy)
	ok(not figure.is_vanishing(), "Todesstoß: die Figur steht, bis das Geschoss da ist")
	views._process(0.4)
	ok(figure.is_vanishing(), "beim Einschlag verpufft")
	views.free()


func test_auch_wartende_besiegte_bleiben_begrenzt() -> void:
	var sim := BattleSim.new(MapData.new(), {"moosling": {"stage": 1, "level": 1}})
	var views := UnitViews.new()
	views.bind(sim)
	views.tempo = 1.0
	var monster := sim.place("moosling", 1)
	var figures: Array[UnitFigure] = []
	for i in UnitViews.MAX_VANISHING + 3:
		var e: EnemyUnit = sim.call("_spawn", "nebling", 1, float(i))
		figures.append(views.figure_of(e))
		e.alive = false
		e.last_kind = "treffer"
		sim.enemy_damaged.emit(e, 1.0, monster)
		sim.enemy_died.emit(e)
	var seen := 0
	for figure in figures:
		if not figure.is_queued_for_deletion():
			seen += 1
	eq(seen, UnitViews.MAX_VANISHING, "höchstens so viele Besiegte stehen noch da")
	views.free()
