class_name ValleyLandmarks
extends RefCounted
## Nebeltor, Wegsteine, Ruinen, Laternen, Steg und Zäune.


static func build(stage: ValleyStage) -> void:
	_path_stones(stage)
	gates(stage)
	_ruins(stage)
	_lanterns(stage)
	if not stage.layout.stream_out.is_empty():
		_bridge(stage)
	_fence(stage)


static func _path_stones(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var kerbs := [ValleyProps.stone(11, Color("c2b7a2")), ValleyProps.stone(12, Color("b0a697")), ValleyProps.stone(13, Color("a59b9c"))]
	var flags := ValleyProps.stone(14, Color("e0cba0"))
	var path := layout.path
	var carry := 0.0
	for i in range(1, path.size()):
		var a := path[i - 1]
		var b := path[i]
		var length := a.distance_to(b)
		var dir := (b - a) / maxf(length, 0.001)
		while carry < length:
			var p := a + dir * carry
			carry += 0.44
			for side: float in [-1.0, 1.0]:
				if rng.randf() < 0.14:
					continue
				var q := p + dir.orthogonal() * side * (MapData.PATH_WIDTH * 0.5 + rng.randf_range(0.06, 0.16)) + dir * rng.randf_range(-0.1, 0.1)
				# Keine Kante quer über den Weg selbst oder ins Quellbecken.
				if layout.path_distance(q) < MapData.PATH_WIDTH * 0.5 or q.distance_to(layout.spring) < layout.spring_radius + 0.65 \
						or layout.water_distance(q) < 0.9:
					continue
				var size := rng.randf_range(0.26, 0.42)
				var basis := Basis(Vector3.UP, atan2(dir.x, dir.y) + rng.randf_range(-0.25, 0.25))
				basis = basis.scaled(Vector3(size * 0.82, size * rng.randf_range(0.6, 0.95), size * 1.2))
				stage.place(kerbs[rng.randi() % 3], Transform3D(basis, Vector3(q.x, -0.015, q.y)), stage.vary(0.08))
			if rng.randf() < 0.4:
				var f := p + dir.orthogonal() * rng.randf_range(-0.55, 0.55)
				var size := rng.randf_range(0.24, 0.55)
				var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size * 0.06, size))
				stage.place(flags, Transform3D(basis, Vector3(f.x, -0.004, f.y)), stage.vary(0.06), null, false)
		carry -= length


static func gates(stage: ValleyStage) -> void:
	_build_gate_at(stage, stage.layout.gate, stage.layout.gate_dir)
	for extra: Dictionary in stage.layout.extra_gates:
		_build_gate_at(stage, extra["pos"] as Vector2, extra["dir"] as Vector2)


static func _build_gate_at(stage: ValleyStage, gate_pos: Vector2, gate_dir: Vector2) -> void:
	var layout := stage.layout
	var rng := stage.rng
	# Zur Kamera hin eingedreht, damit man in das Tor hineinsieht.
	var facing := gate_dir.lerp(Vector2(0, 1), 0.5).normalized()
	if facing.length() < 0.5:
		facing = Vector2(1, 0)
	var yaw := atan2(facing.x, facing.y)
	var at := Transform3D(Basis(Vector3.UP, yaw), Vector3(gate_pos.x, 0.0, gate_pos.y))
	var kit := MeshKit.new()
	var span := 1.62
	for side: float in [-1.0, 1.0]:
		var y := 0.0
		var i := 0
		while y < 2.5:
			var h := rng.randf_range(0.46, 0.58)
			var width := 0.82 - i * 0.035
			var color := Color("a49cab").lerp(Color("8a8298"), rng.randf())
			kit.box(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.08, 0.08)), Vector3(side * span, y + h * 0.5, 0)),
					Vector3(width, h - 0.03, width), color, rng, 0.045)
			y += h
			i += 1
		kit.box(Transform3D(Basis.IDENTITY, Vector3(side * span, 0.12, 0)), Vector3(1.15, 0.34, 1.1), Color("8d8597"), rng, 0.05)
		kit.blob(Vector3(side * (span + 0.3), 0.3, 0.35), Vector3(0.45, 0.3, 0.4), Color("8fb457"), Color("567d46"), rng, 0.3, 1, 0.3)
	# Bogen aus Keilsteinen; ein Stein ist herausgebrochen.
	var steps := 9
	for i in steps:
		if i == 6:
			continue
		var a := PI * (i + 0.5) / steps
		var pos := Vector3(-cos(a) * span, 2.55 + sin(a) * 1.12, 0)
		kit.box(Transform3D(Basis(Vector3.BACK, PI / 2.0 - a), pos), Vector3(0.6, 0.5, 0.68),
				Color("a9a0b0").lerp(Color("8f869c"), rng.randf()), rng, 0.04)
		if i == 2 or i == 4 or i == 7:
			kit.blob(pos + Vector3(0, 0.27, 0.05), Vector3(0.36, 0.13, 0.34), Color("93b552"), Color("5c8248"), rng, 0.35, 1, 0.3)
	kit.box(Transform3D(Basis.from_euler(Vector3(0.4, 0.5, 0.9)), Vector3(2.2, 0.2, 0.85)), Vector3(0.55, 0.42, 0.6), Color("958da2"), rng, 0.06)
	# Kühle Runen an den Pfeilern.
	kit.glow = 0.9
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var y := 0.75 + i * 0.55
			kit.box(Transform3D(Basis(Vector3.BACK, 0.7 * side * (1.0 if i % 2 == 0 else -1.0)), Vector3(side * span, y, 0.43)),
					Vector3(0.07, 0.3, 0.04), Color("b7a8ff"))
			kit.box(Transform3D(Basis.IDENTITY, Vector3(side * span + 0.11, y + 0.05, 0.43)), Vector3(0.06, 0.12, 0.04), Color("b7a8ff"))
	kit.glow = 0.0
	stage.add(kit.mesh(), stage.prop_mat, at)

	var portal := QuadMesh.new()
	portal.size = Vector2(span * 2.0 - 0.35, 3.55)
	stage.add(portal, stage.material("portal"), at * Transform3D(Basis.IDENTITY, Vector3(0, 1.72, -0.05)), false)

	var light := OmniLight3D.new()
	light.light_color = Color("a99bff")
	light.light_energy = 0.8
	light.omni_range = 5.5
	light.position = at * Vector3(0, 1.6, 0.9)
	stage.root.add_child(light)

	# Schwaden hinter und vor dem Tor.
	var back := -gate_dir
	for i in 7:
		var p := gate_pos + back * rng.randf_range(0.8, 3.6) + back.orthogonal() * rng.randf_range(-1.8, 1.8)
		var y := maxf(layout.height(p.x, p.y), 0.0) + rng.randf_range(0.3, 1.2)
		stage.puff(Vector3(p.x, y, p.y), Vector2(3.0, 1.9) * rng.randf_range(0.8, 1.35), Color(0.74, 0.72, 0.94, 0.42), 0.5, 0.3)
	for i in 5:
		var p := gate_pos + gate_dir * rng.randf_range(0.3, 2.6) + gate_dir.orthogonal() * rng.randf_range(-1.1, 1.1)
		stage.puff(Vector3(p.x, rng.randf_range(0.15, 0.4), p.y), Vector2(2.2, 0.9) * rng.randf_range(0.8, 1.2), Color(0.8, 0.78, 0.98, 0.3), 0.7, 0.25)
	var wisps := PackedVector3Array()
	for i in (8 if stage.low else 18):
		var p := gate_pos + Vector2(rng.randf_range(-1.6, 2.0), rng.randf_range(-1.8, 1.8))
		wisps.append(Vector3(p.x, rng.randf_range(0.4, 2.6), p.y))
	stage.motes(wisps, 0.17, Color("c4b6ff"), 2.0, 0.0, 0.6)


static func _ruins(stage: ValleyStage) -> void:
	var layout := stage.layout
	var field := layout.field
	var rng := stage.rng
	var w := field.size.x
	var top := field.position.y
	var mid := field.get_center().x
	var tall := ValleyProps.pillar(41, 2.3)
	var short := ValleyProps.pillar(42, 1.25)
	var drum := ValleyProps.fallen_drum(43)
	var rune_a := ValleyProps.rune_stone(44, 1.7)
	var rune_b := ValleyProps.rune_stone(45, 1.15)
	var spots := [
		[tall, Vector2(mid - w * 0.14, top - 2.2), 1.1], [short, Vector2(mid - w * 0.055, top - 2.7), 1.1],
		[tall, Vector2(mid + w * 0.035, top - 2.5), 0.9], [drum, Vector2(mid - w * 0.09, top - 1.1), 1.0],
		[drum, Vector2(mid + w * 0.12, top - 1.6), 0.8], [rune_a, Vector2(mid - w * 0.29, top - 1.4), 1.0],
		[rune_b, Vector2(mid + w * 0.2, top - 1.2), 1.0], [rune_b, Vector2(layout.spring.x - 1.3, layout.spring.y - 2.9), 1.0],
		[rune_a, Vector2(layout.spring.x + 2.7, layout.spring.y - 0.9), 0.85], [short, Vector2(field.position.x - 0.8, field.end.y - 3.0), 0.9],
		[drum, Vector2(mid - w * 0.33, field.end.y + 1.3), 0.8], [rune_b, Vector2(mid + w * 0.19, field.end.y + 1.6), 0.8],
	]
	for spot: Array in spots:
		var p: Vector2 = spot[1]
		if layout.water_distance(p) < 1.3 or layout.path_distance(p) < 1.6 or layout.slot_distance(p) < 1.9:
			continue
		if layout.height(p.x, p.y) < -0.3 or layout.hides_field(p, 1.6 * float(spot[2]) if p.y > field.end.y else 1.0, 0.5):
			continue
		var turn := rng.randf_range(-0.3, 0.3)
		stage.plant(spot[0], p, spot[2], turn, Color.WHITE)


static func _lanterns(stage: ValleyStage) -> void:
	var layout := stage.layout
	var mesh := ValleyProps.lantern(51)
	var points := layout.map.waypoints
	for i in range(1, points.size() - 1):
		var out := ((points[i] - points[i - 1]).normalized() - (points[i + 1] - points[i]).normalized()).normalized()
		var p := points[i] + out * 1.75
		if layout.slot_distance(p) < 1.7 or layout.water_distance(p) < 1.2 or layout.path_distance(p) < 1.3:
			continue
		_lamp(stage, mesh, p, 0.9)
	# Zwei Laternen begrüßen an der Quelle.
	for side: float in [-1.0, 1.0]:
		var p := layout.spring - layout.spring_dir * 3.4 + layout.spring_dir.orthogonal() * side * 1.75
		if layout.water_distance(p) > 0.9 and layout.path_distance(p) > 1.2 and layout.slot_distance(p) > 1.5:
			_lamp(stage, mesh, p, 1.0)


## Eine Laterne; nachts liegt ihr warmer Schein auf dem Boden.
static func _lamp(stage: ValleyStage, mesh: ArrayMesh, p: Vector2, scale: float) -> void:
	stage.plant(mesh, p, scale, 0.0)
	if stage.theme.kind == ValleyTheme.Kind.MOONGROVE:
		stage.glow_pool(p, 3.0, Color("ffb45a") * 0.42)


## Ein kleiner Bogensteg über den Abfluss.
static func _bridge(stage: ValleyStage) -> void:
	var line := stage.layout.stream_out
	var walked := 0.0
	var at := Vector2.INF
	var dir := Vector2.ZERO
	for i in range(1, line.size()):
		walked += line[i - 1].distance_to(line[i])
		if walked > 4.2:
			at = line[i]
			dir = (line[i] - line[i - 1]).normalized()
			break
	if at == Vector2.INF:
		return
	var across := dir.orthogonal()
	var yaw := atan2(across.x, across.y)
	var rng := stage.rng
	var kit := MeshKit.new()
	for i in 9:
		var z := lerpf(-1.45, 1.45, i / 8.0)
		var y := 0.34 * cos(z / 1.45 * PI * 0.5)
		var tilt := 0.34 * PI * 0.5 / 1.45 * sin(z / 1.45 * PI * 0.5)
		kit.box(Transform3D(Basis(Vector3.RIGHT, tilt), Vector3(0, y, z)), Vector3(1.25, 0.09, 0.32),
				Color("a87850").lerp(Color("8b603f"), rng.randf()), rng, 0.02)
	for side: float in [-0.62, 0.62]:
		for z: float in [-1.35, 0.0, 1.35]:
			var y := 0.34 * cos(z / 1.45 * PI * 0.5)
			kit.box(Transform3D(Basis.IDENTITY, Vector3(side, y + 0.3, z)), Vector3(0.11, 0.62, 0.11), Color("7d5639"), rng, 0.015)
		var rail := PackedVector3Array()
		var radii := PackedFloat32Array()
		for k in 7:
			var z := lerpf(-1.4, 1.4, k / 6.0)
			rail.append(Vector3(side, 0.34 * cos(z / 1.45 * PI * 0.5) + 0.6, z))
			radii.append(0.055)
		kit.tube(rail, radii, 5, Color("b3855a"), false)
	stage.add(kit.mesh(), stage.prop_mat, Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, 0.0, at.y)))


## Ein alter, lückenhafter Weidezaun rahmt den Vordergrund.
static func _fence(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var z := layout.map.bounds.end.y + 0.75
	var x := layout.map.bounds.position.x + 0.5
	var post := MeshKit.new()
	post.box(Transform3D(Basis.IDENTITY, Vector3(0, 0.3, 0)), Vector3(0.14, 0.7, 0.14), Color("8d6242"), rng, 0.02)
	post.tier(Vector3(0, 0.63, 0), 0.12, 0.12, 4, Color("a87850"), Color("8d6242"), rng, 0.0)
	var post_mesh := post.mesh()
	var bar := MeshKit.new()
	bar.box(Transform3D.IDENTITY, Vector3(1.0, 0.085, 0.06), Color("a87850"), rng, 0.012)
	var bar_mesh := bar.mesh()
	while x < layout.map.bounds.end.x - 1.0:
		var p := Vector2(x, z + layout.noise(x, 3.0, 0.3) * 0.5)
		var q := Vector2(x + 1.3, z + layout.noise(x + 1.3, 3.0, 0.3) * 0.5)
		x += 1.3
		if layout.noise(p.x, 11.0, 0.14) < -0.05 or layout.water_distance(p) < 1.6 or layout.water_distance(q) < 1.6 \
				or layout.path_distance(p) < 1.4 or layout.slot_distance(p) < 1.5:
			continue
		stage.plant(post_mesh, p, 1.0, rng.randf_range(-0.2, 0.2), stage.vary())
		stage.plant(post_mesh, q, 1.0, rng.randf_range(-0.2, 0.2), stage.vary())
		var mid := (p + q) * 0.5
		var span := p.distance_to(q)
		var yaw := -(q - p).angle()
		for y: float in [0.26, 0.48]:
			var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, rng.randf_range(-0.05, 0.05)) * Basis.from_scale(Vector3(span, 1, 1))
			stage.place(bar_mesh, Transform3D(basis, Vector3(mid.x, layout.height(mid.x, mid.y) + y, mid.y)), stage.vary())
