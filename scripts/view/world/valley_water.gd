class_name ValleyWater
extends RefCounted
## Bach, Wasserfall samt Teich, Seerosen und Schilf.


static func build(stage: ValleyStage) -> void:
	var layout := stage.layout
	var theme := layout.theme
	var mat := stage.material("water", {"flow": 0.9, "froth": 0.5, "deep": theme.water_deep, "shallow": theme.water_shallow,
			"glow": theme.water_glow})
	if not layout.stream_in.is_empty():
		_ribbon(stage, layout.stream_in, mat, 0.0)
	if not layout.stream_out.is_empty():
		_ribbon(stage, layout.stream_out, mat, 0.004)
	var fall_mat := stage.material("waterfall", {"body": theme.fall_body, "foam": theme.fall_foam})
	var wide := 1.35 if theme.kind == ValleyTheme.Kind.GORGE else 1.0
	_waterfall(stage, fall_mat, layout.fall_foot, wide, 1.75)
	for foot in layout.side_falls:
		_waterfall(stage, fall_mat, foot, 0.95, 1.3)
	_banks(stage, layout.stream_in)
	_banks(stage, layout.stream_out)


static func _ribbon(stage: ValleyStage, line: PackedVector2Array, mat: ShaderMaterial, lift: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var along := 0.0
	var half := ValleyLayout.STREAM_HALF + 0.14
	for i in line.size():
		var prev := line[maxi(i - 1, 0)]
		var next := line[mini(i + 1, line.size() - 1)]
		var side := (next - prev).normalized().orthogonal() * half
		if i > 0:
			along += line[i - 1].distance_to(line[i])
		for s in 2:
			var p := line[i] + side * (1.0 if s == 0 else -1.0)
			st.set_uv(Vector2(s, along))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(p.x, ValleyLayout.WATER_Y + lift, p.y))
	for i in line.size() - 1:
		var k := i * 2
		for index: int in [k, k + 2, k + 1, k + 1, k + 2, k + 3]:
			st.add_index(index)
	stage.add(st.commit(), mat, Transform3D.IDENTITY, false)


## Der Fall folgt der Geländelinie von der Felskante bis in den Teich.
static func _waterfall(stage: ValleyStage, fall_mat: ShaderMaterial, foot: Vector2, wide: float, pool_radius: float) -> void:
	var layout := stage.layout
	var theme := layout.theme
	var x := foot.x
	var back := layout.field.position.y
	var reach := 6.0 if theme.kind == ValleyTheme.Kind.GORGE else 4.6
	var profile := PackedVector3Array()
	var z := back - reach
	var top := layout.height(x, z)
	var last_y := top + 0.2
	while z <= foot.y + 0.25:
		var y := layout.height(x, z)
		# Wasser fällt nie bergauf und schießt an der Kante etwas vor.
		last_y = minf(last_y, maxf(y + 0.16, ValleyLayout.WATER_Y))
		profile.append(Vector3(x, last_y, z + 0.28))
		z += 0.22
	var total := 0.0
	for i in range(1, profile.size()):
		total += profile[i].distance_to(profile[i - 1])
	for layer: Array in [[1.0, 0.0, 1.0, 0.0], [0.58, 0.16, 0.85, -0.42], [0.34, 0.11, 0.7, 0.55]]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var run := 0.0
		for i in profile.size():
			if i > 0:
				run += profile[i].distance_to(profile[i - 1])
			var t := run / maxf(total, 0.01)
			var half: float = float(layer[0]) * lerpf(0.75, 1.15, t) * wide
			for s in 2:
				st.set_uv(Vector2(s, t))
				st.set_color(Color(1, 1, 1, layer[2]))
				st.add_vertex(profile[i] + Vector3((-half if s == 0 else half) + float(layer[3]) * wide, 0.0, layer[1]))
		for i in profile.size() - 1:
			var k := i * 2
			for index: int in [k, k + 1, k + 2, k + 1, k + 3, k + 2]:
				st.add_index(index)
		stage.add(st.commit(), fall_mat, Transform3D.IDENTITY, false)
	# Zulauf oben auf der Wand.
	var lip := PackedVector2Array([Vector2(x + 0.3, back - reach - 4.4), Vector2(x - 0.2, back - reach - 2.0), Vector2(x, back - reach + 0.2)])
	var upper := stage.material("water", {"flow": 1.6, "deep": theme.water_deep, "shallow": theme.water_shallow, "glow": theme.water_glow})
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var along := 0.0
	for i in lip.size():
		if i > 0:
			along += lip[i].distance_to(lip[i - 1])
		for s in 2:
			st.set_uv(Vector2(s, along))
			st.set_normal(Vector3.UP)
			var p := lip[i] + Vector2(-0.8 if s == 0 else 0.8, 0.0) * wide
			st.add_vertex(Vector3(p.x, layout.height(lip[i].x, lip[i].y) + 0.14, p.y))
	for i in lip.size() - 1:
		var k := i * 2
		for index: int in [k, k + 1, k + 2, k + 1, k + 3, k + 2]:
			st.add_index(index)
	stage.add(st.commit(), upper, Transform3D.IDENTITY, false)
	# Teich, Gischt und Felsen rundherum.
	var pool := foot + Vector2(0, 0.7 if pool_radius > 1.5 else 0.6)
	var disc := SurfaceTool.new()
	disc.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 20:
		for corner: int in [0, 2, 1]:
			var a := TAU * (i + (1 if corner == 2 else 0)) / 20.0
			var r := 0.0 if corner == 0 else pool_radius
			disc.set_uv(Vector2(0.0 if corner == 0 else 1.0, a / TAU))
			disc.set_normal(Vector3.UP)
			disc.add_vertex(Vector3(pool.x + cos(a) * r, ValleyLayout.WATER_Y + 0.008, pool.y + sin(a) * r))
	stage.add(disc.commit(), stage.material("water", {"flow": 1.1, "radial": true, "glow": theme.water_glow,
			"deep": theme.water_deep.lightened(0.08), "shallow": theme.water_shallow.lightened(0.08)}), Transform3D.IDENTITY, false)
	var base_y := ValleyLayout.WATER_Y + 0.3
	var spray_tint := theme.fall_foam
	for i in 5:
		var at := Vector3(x + stage.rng.randf_range(-1.1, 1.1) * wide, base_y + stage.rng.randf_range(-0.1, 0.35),
				foot.y + stage.rng.randf_range(0.0, 0.7))
		stage.puff(at, Vector2(1.5, 1.0) * stage.rng.randf_range(0.8, 1.3) * wide, Color(spray_tint, 0.38), 0.25, 1.1)
	var spray := PackedVector3Array()
	for i in (10 if stage.low else 24):
		spray.append(Vector3(x + stage.rng.randf_range(-0.9, 0.9) * wide, 0.0, foot.y + stage.rng.randf_range(0.1, 0.8)))
	stage.motes(spray, 0.14, theme.fall_foam.lightened(0.2), 1.3, 1.3 * wide, 0.3)


static func _banks(stage: ValleyStage, line: PackedVector2Array) -> void:
	if line.is_empty():
		return
	var layout := stage.layout
	var rocks := [ValleyProps.stone(31, Color("b0a89d")), ValleyProps.stone(32, Color("98909c"))]
	var reeds := ValleyProps.reeds(33)
	var lily := ValleyProps.lily(34)
	for i in range(1, line.size()):
		var a := line[i - 1]
		var b := line[i]
		var side := (b - a).normalized().orthogonal()
		for k in 4:
			var p := a.lerp(b, (k + stage.rng.randf()) / 4.0)
			var sign := 1.0 if stage.rng.randf() < 0.5 else -1.0
			var q := p + side * sign * stage.rng.randf_range(0.95, 1.25)
			if layout.path_distance(q) < 1.2 or layout.slot_distance(q) < 1.3 or q.distance_to(layout.spring) < layout.spring_radius + 0.3:
				continue
			var roll := stage.rng.randf()
			if roll < 0.55:
				stage.plant(rocks[k % 2], q, stage.rng.randf_range(0.4, 0.85), stage.rng.randf() * TAU, stage.vary(), null, true, -0.02)
			elif roll < 0.72:
				stage.plant(reeds, q - side * sign * 0.25, stage.rng.randf_range(0.7, 1.05), stage.rng.randf() * TAU, stage.vary(),
						stage.grass_mat, false)
			elif roll < 0.8:
				var mid := p + side * stage.rng.randf_range(-0.4, 0.4)
				stage.place(lily, Transform3D(Basis(Vector3.UP, stage.rng.randf() * TAU),
						Vector3(mid.x, ValleyLayout.WATER_Y + 0.03, mid.y)), Color.WHITE, stage.grass_mat, false)
