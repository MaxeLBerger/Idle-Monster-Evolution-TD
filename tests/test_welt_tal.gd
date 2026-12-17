extends TestCase
## Aufbau des Tals: jede Karte baut sich, Bauplätze melden ihren Zustand, Modelle sind gültig.

const Karten := preload("res://tests/test_welt_plan.gd")


func test_jede_karte_baut_ein_tal() -> void:
	for map: MapData in Karten.karten():
		var view := ValleyView.new()
		view.build(map)
		eq(view.slots.size(), map.slots.size(), map.id + ": Steinkreise")
		ok(view.spring != null and view.landmarks().size() > 0, map.id + ": Quelle")
		for i in map.slots.size():
			eq(Vector2(view.slots[i].position.x, view.slots[i].position.z), map.slots[i], map.id + ": Lage")
		view.free()


func test_bauplaetze_zeigen_frei_und_gewaehlt() -> void:
	var view := ValleyView.new()
	view.build(MapData.new())
	view.highlight_slots(-1, [], false)
	ok(view.slots.all(func(s: SlotCircle) -> bool: return s.state == SlotCircle.State.IDLE), "ohne Wahl ruhig")
	view.highlight_slots(2, [0, 2], true)
	eq(view.slots[0].state, SlotCircle.State.IDLE, "besetzt")
	eq(view.slots[1].state, SlotCircle.State.FREE, "frei")
	eq(view.slots[2].state, SlotCircle.State.IDLE, "besetzt unter dem Zeiger")
	view.highlight_slots(3, [0], true)
	eq(view.slots[3].state, SlotCircle.State.HOVERED, "unter dem Zeiger")
	view.free()


func test_kraft_der_quelle_bleibt_im_rahmen() -> void:
	var view := ValleyView.new()
	view.build(MapData.new())
	view.set_spring_strength(2.0)
	eq(view.spring.strength, 1.0, "höchstens heil")
	view.set_spring_strength(-1.0)
	eq(view.spring.strength, 0.0, "mindestens erloschen")
	view.free()


func test_sparsame_fassung_hat_weniger_dreiecke() -> void:
	var before := ValleyView.low_detail
	var counts: Array[int] = []
	for low: bool in [false, true]:
		ValleyView.low_detail = low
		var view := ValleyView.new()
		view.build(MapData.new())
		counts.append(_triangles(view))
		view.free()
	ValleyView.low_detail = before
	ok(counts[1] < int(counts[0] * 0.85), "voll %d, sparsam %d" % [counts[0], counts[1]])
	ok(counts[0] < 320000, "volle Fassung im Rahmen: %d Dreiecke" % counts[0])


func test_jede_stimmung_bleibt_im_rahmen() -> void:
	var before := ValleyView.low_detail
	for id: String in MapData.ids():
		var counts: Array[int] = []
		for low: bool in [false, true]:
			ValleyView.low_detail = low
			var view := ValleyView.new()
			view.build(MapData.new(id))
			counts.append(_triangles(view))
			view.free()
		ok(counts[0] < 420000 and counts[1] < counts[0], "%s: voll %d, sparsam %d" % [id, counts[0], counts[1]])
	ValleyView.low_detail = before


func test_leuchtende_karten_haben_bodenlicht() -> void:
	for id: String in ["mondhain", "gluehpilzgrotte", "glutkessel", "sternenwarte", "urquelle"]:
		var view := ValleyView.new()
		view.build(MapData.new(id))
		var lit := false
		for node in view.get_children():
			if node is MeshInstance3D and (node as MeshInstance3D).material_override is ShaderMaterial:
				var mat := (node as MeshInstance3D).material_override as ShaderMaterial
				lit = lit or mat.get_shader_parameter("pool_map") != null
		ok(lit, id + ": Lichtschein am Boden")
		view.free()


func test_modelle_tragen_farbe_und_wind() -> void:
	var mesh := ValleyProps.broadleaf(1, ValleyProps.LEAVES[0])
	var arrays := mesh.surface_get_arrays(0)
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	eq(colors.size(), verts.size(), "jede Ecke hat eine Farbe")
	var rooted := true
	var swaying := false
	for i in verts.size():
		if verts[i].y < 0.5 and colors[i].a > 0.001:
			rooted = false
		if colors[i].a > 0.2:
			swaying = true
	ok(rooted, "der Fuß steht still")
	ok(swaying, "die Krone wiegt sich")


func _triangles(root: Node) -> int:
	var total := 0
	for node in root.find_children("*", "", true, false):
		if node is MultiMeshInstance3D:
			var multi := (node as MultiMeshInstance3D).multimesh
			if multi.mesh is ArrayMesh:
				total += (multi.mesh as ArrayMesh).surface_get_array_len(0) / 3 * multi.instance_count
		elif node is MeshInstance3D and (node as MeshInstance3D).mesh is ArrayMesh:
			var mesh := (node as MeshInstance3D).mesh as ArrayMesh
			var indices := mesh.surface_get_array_index_len(0)
			total += (indices if indices > 0 else mesh.surface_get_array_len(0)) / 3
	return total
