class_name ValleyGorge
extends RefCounted
## Beiwerk der Wasserfallklamm: Felstrümmer am Wandfuß, Ranken von den Kanten, Hängebrücke und Gischt.


static func build(stage: ValleyStage) -> void:
	_rubble(stage)
	_vines(stage)
	_rope_bridge(stage)
	_mist(stage)
	_field_stones(stage)


## Abgebrochene Blöcke und Nadeln am Fuß der Wände.
static func _rubble(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var field := layout.field
	var meshes := [ValleyProps.crag(201), ValleyProps.crag(202), ValleyProps.rock(203, true), ValleyProps.rock(204, false)]
	var spots := PackedVector2Array()
	var x := field.position.x - 1.0
	while x < field.end.x + 1.0:
		spots.append(Vector2(x + rng.randf_range(-0.4, 0.4), field.position.y - rng.randf_range(0.0, 0.9)))
		x += 1.9
	var z := field.position.y
	while z < field.end.y + 3.0:
		spots.append(Vector2(field.position.x - rng.randf_range(0.3, 1.2), z))
		spots.append(Vector2(field.end.x + rng.randf_range(0.3, 1.2), z + 0.9))
		z += 2.3
	for p in spots:
		var scale := rng.randf_range(0.5, 1.15)
		if layout.water_distance(p) < 1.0 + scale * 0.6 or layout.path_distance(p) < 1.4 + scale or layout.slot_distance(p) < 1.6 + scale \
				or p.distance_to(layout.gate) < 3.4:
			continue
		var pick := rng.randi() % 4
		if layout.hides_field(p, scale * (2.2 if pick < 2 else 1.0), scale * 0.6):
			scale *= 0.55
		stage.plant(meshes[pick], p, scale, rng.randf() * TAU, stage.theme.rock_tint * stage.vary(0.08), null, true, -0.2)


## Ranken hängen von den Felsstufen.
static func _vines(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var field := layout.field
	var meshes := [_vine(210), _vine(211), _vine(212)]
	for level: float in [2.3, 4.6]:
		var x := field.position.x - 1.0
		while x < field.end.x + 1.0:
			x += rng.randf_range(0.7, 1.7)
			if rng.randf() > 0.6 or _near_fall(layout, x, 2.2):
				continue
			# Von vorn nach hinten gehen, bis die Stufe erreicht ist.
			var z := field.position.y
			while z > field.position.y - 7.0 and layout.height(x, z) < level:
				z -= 0.12
			if layout.height(x, z) < level:
				continue
			var at := Vector3(x, layout.height(x, z) + 0.05, z + 0.32)
			var basis := Basis(Vector3.UP, rng.randf_range(-0.3, 0.3)).scaled(Vector3.ONE * rng.randf_range(0.8, 1.35))
			stage.place(meshes[rng.randi() % 3], Transform3D(basis, at), stage.vary(0.1), null, false)


static func _near_fall(layout: ValleyLayout, x: float, reach: float) -> bool:
	if absf(x - layout.fall_foot.x) < reach:
		return true
	for foot in layout.side_falls:
		if absf(x - foot.x) < reach * 0.7:
			return true
	return false


static func _vine(seed_value: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var kit := MeshKit.new()
	for i in 4:
		var at := Vector3(rng.randf_range(-0.45, 0.45), rng.randf_range(-0.05, 0.05), rng.randf_range(-0.06, 0.1))
		var length := rng.randf_range(0.6, 1.7)
		var steps := int(length / 0.14)
		var prev := at
		for k in range(1, steps + 1):
			var t := float(k) / steps
			# Wiegen nur unten: Gewicht wächst mit der Länge (Ranken hängen, der Ursprung ist oben).
			kit.sway = 0.45 * t
			kit.sway_from = -100.0
			kit.sway_to = -99.0
			var next := at + Vector3(sin(t * 5.0 + i) * 0.07, -length * t, sin(t * 3.0 + i * 2.0) * 0.04 + 0.04 * t)
			var color := Color("3f7a4a").lerp(Color("8fbf5a"), rng.randf())
			kit.tri(prev + Vector3(-0.018, 0, 0), next, prev + Vector3(0.018, 0, 0), Color("35603f"))
			var side := 1.0 if k % 2 == 0 else -1.0
			var leaf := prev.lerp(next, 0.5)
			kit.tri(leaf, leaf + Vector3(side * 0.16, -0.03, 0.05), leaf + Vector3(side * 0.07, -0.14, 0.03), color)
			kit.tri(leaf, leaf + Vector3(side * 0.07, -0.14, 0.03), leaf + Vector3(side * 0.16, -0.03, 0.05), color)
			prev = next
	return kit.mesh()


## Schmale Hängebrücke hoch vor dem großen Wasserfall.
static func _rope_bridge(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var cx := clampf(layout.fall_foot.x, layout.field.position.x + 6.0, layout.field.end.x - 6.0)
	var z := layout.field.position.y - 1.75
	var half := 5.2
	var ends: Array[Vector3] = []
	for side: float in [-1.0, 1.0]:
		var x := cx + side * half
		ends.append(Vector3(x, maxf(layout.height(x, z), 2.6) + 0.5, z))
	var kit := MeshKit.new()
	var planks := 30
	for i in planks:
		var t := (i + 0.5) / planks
		var p := ends[0].lerp(ends[1], t) + Vector3(0, -sin(t * PI) * 0.75, 0)
		var tilt := atan2(ends[1].y - ends[0].y - cos(t * PI) * PI * 0.75, half * 2.0)
		kit.box(Transform3D(Basis(Vector3.BACK, tilt), p), Vector3(half * 2.0 / planks - 0.07, 0.08, 0.9),
				Color("a87850").lerp(Color("7d5639"), rng.randf()), rng, 0.02)
	for edge: float in [-0.45, 0.45]:
		var rope := PackedVector3Array()
		var radii := PackedFloat32Array()
		for i in 13:
			var t := i / 12.0
			rope.append(ends[0].lerp(ends[1], t) + Vector3(0, 0.62 - sin(t * PI) * 0.7, edge))
			radii.append(0.035)
		kit.tube(rope, radii, 4, Color("c2a372"), false)
		for i in range(1, 12, 2):
			var t := i / 12.0
			var low := ends[0].lerp(ends[1], t) + Vector3(0, -sin(t * PI) * 0.75, edge)
			kit.tube(PackedVector3Array([low, rope[i]]), PackedFloat32Array([0.018, 0.018]), 3, Color("b3955f"), false)
	for end in ends:
		for edge: float in [-0.5, 0.5]:
			kit.tube(PackedVector3Array([end + Vector3(0, -2.6, edge), end + Vector3(0, 0.95, edge)]), PackedFloat32Array([0.12, 0.09]), 6,
					Color("6b4a33"), true)
	stage.add(kit.mesh(), stage.prop_mat)


## Gischtnebel kriecht am Wandfuß entlang.
static func _mist(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var field := layout.field
	var x := field.position.x
	while x < field.end.x:
		var p := Vector2(x, field.position.y - rng.randf_range(0.2, 1.2))
		stage.puff(Vector3(p.x, rng.randf_range(0.3, 0.9), p.y), Vector2(4.2, 1.5) * rng.randf_range(0.8, 1.2),
				Color(0.82, 0.94, 1.0, 0.13), 0.6, 0.2)
		x += 4.4 if stage.low else 3.3
	for foot in layout.side_falls:
		stage.puff(Vector3(foot.x, 1.0, foot.y + 0.3), Vector2(3.0, 2.2), Color(0.9, 0.98, 1.0, 0.34), 0.3, 0.8)
	stage.puff(Vector3(layout.fall_foot.x, 1.5, layout.fall_foot.y + 0.4), Vector2(4.6, 3.2), Color(0.9, 0.98, 1.0, 0.3), 0.3, 0.8)
	var drops := PackedVector3Array()
	for i in (30 if stage.low else 70):
		var p := Vector2(rng.randf_range(field.position.x, field.end.x), field.position.y - rng.randf_range(-0.3, 1.5))
		drops.append(Vector3(p.x, rng.randf_range(0.3, 4.0), p.y))
	stage.motes(drops, 0.09, Color("e6f8ff"), 1.0, 0.0, 0.9)


## Flache Steine und Farne in den Kehren, klein gehalten.
static func _field_stones(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var stones := [ValleyProps.stone(220, Color("9fa3b4")), ValleyProps.stone(221, Color("8b90a6"))]
	var fern := ValleyProps.fern(222)
	var bounds := layout.map.bounds.grow(1.0)
	var count := 0
	var tries := 0
	while count < 70 and tries < 1500:
		tries += 1
		var p := Vector2(rng.randf_range(bounds.position.x, bounds.end.x), rng.randf_range(bounds.position.y, bounds.end.y))
		if layout.path_distance(p) < 1.45 or layout.slot_distance(p) < 1.55 or layout.water_distance(p) < 1.2:
			continue
		count += 1
		if count % 5 == 0:
			stage.plant(fern, p, rng.randf_range(0.45, 0.7), rng.randf() * TAU, stage.vary(0.08), stage.grass_mat, false)
		else:
			stage.plant(stones[count % 2], p, rng.randf_range(0.18, 0.5), rng.randf() * TAU, stage.vary(), null, false, -0.04)
