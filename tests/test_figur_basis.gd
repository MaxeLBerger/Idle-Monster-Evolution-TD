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
			ok(box.position.y > -0.15, "%s %d steht nicht im Boden" % [id, stage])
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
		var budget := BOSS_TRIANGLES if id == "nebelfuerst" else ENEMY_TRIANGLES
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
	var figure := UnitFactory.monster("moosling", 1)
	var pivot := figure.get_node("pivot") as Node3D
	figure.set_boost(3)
	for i in 60:
		figure.advance(1.0 / 60.0)
	ok(pivot.basis.get_scale().y > 1.1, "Stärkung macht größer")
	eq(figure.boost, 3, "Stufe der Stärkung")
	figure.set_boost(9)
	eq(figure.boost, 3, "höchstens 3")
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
	var poof := FigurePoof.new()
	poof.setup(Color.WHITE, 0.5, 1.0, false)
	ok(poof.get_child_count() >= 8, "Funken")
	poof.free()
	figure.free()


func test_porträtkamera_zeigt_die_ganze_figur() -> void:
	var small := UnitFactory.monster("moosling", 1)
	var big := UnitFactory.monster("moosling", 3)
	var near := UnitFactory.portrait_camera(small)
	var far := UnitFactory.portrait_camera(big)
	ok(far.position.length() > near.position.length(), "größere Figur, weiter weg")
	for node: Node in [small, big, near, far]:
		node.free()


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
