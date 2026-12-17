class_name ValleyFlora
extends RefCounted
## Bewuchs: Wald, Büsche, Felsen, Gras, Blumen und Kleinzeug. Das Spielfeld bleibt ruhig.


static func build(stage: ValleyStage) -> void:
	_crags(stage)
	_scree(stage)
	_trees(stage)
	_bushes(stage)
	_rocks(stage)
	_grass(stage)
	_flowers(stage)
	_undergrowth(stage)
	_butterflies(stage)


## Gerüttelte Rasterpunkte über einem Rechteck.
static func _spots(stage: ValleyStage, area: Rect2, step: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var z := area.position.y
	var row := 0
	while z < area.end.y:
		var x := area.position.x + (step * 0.5 if row % 2 == 1 else 0.0)
		while x < area.end.x:
			out.append(Vector2(x + stage.rng.randf_range(-0.4, 0.4) * step, z + stage.rng.randf_range(-0.4, 0.4) * step))
			x += step
		z += step
		row += 1
	return out


static func _slope(layout: ValleyLayout, p: Vector2) -> float:
	var h := layout.height(p.x, p.y)
	var worst := 0.0
	for o: Vector2 in [Vector2(0.5, 0), Vector2(-0.5, 0), Vector2(0, 0.5), Vector2(0, -0.5)]:
		worst = maxf(worst, absf(layout.height(p.x + o.x, p.y + o.y) - h))
	return worst


## Schroffe Felsen rahmen Tor und Wasserfall.
static func _crags(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var meshes := [ValleyProps.crag(61), ValleyProps.crag(62), ValleyProps.crag(63)]
	var back := -layout.gate_dir
	var side := back.orthogonal()
	var spots := [
		[layout.gate + back * 1.0 + side * 3.1, 1.25], [layout.gate + back * 1.2 - side * 3.0, 1.45],
		[layout.gate + back * 3.2 + side * 3.0, 1.9], [layout.gate + back * 3.6 - side * 2.8, 2.1],
		[layout.gate + back * 0.2 - side * 4.6, 0.9], [layout.gate + back * 5.6 + side * 1.2, 1.7],
	]
	var fall := layout.fall_foot
	spots.append_array([
		[fall + Vector2(-2.1, -0.2), 1.35], [fall + Vector2(2.0, -0.35), 1.5], [fall + Vector2(-3.4, 0.35), 0.85],
		[fall + Vector2(3.5, 0.3), 1.05], [fall + Vector2(-1.7, -2.6), 1.0],
	])
	for spot: Array in spots:
		var p: Vector2 = spot[0]
		var scale: float = spot[1]
		if layout.path_distance(p) < 1.0 + scale or layout.slot_distance(p) < 1.6 + scale or layout.water_distance(p) < 0.7 + scale * 0.4:
			continue
		if layout.hides_field(p, scale * 2.2, scale * 0.6):
			scale *= 0.6
		stage.plant(meshes[rng.randi() % 3], p, scale, rng.randf() * TAU, stage.theme.rock_tint * stage.vary(0.06), null, true, -0.2)


## Felsblöcke brechen die glatten Wände auf.
static func _scree(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var meshes := [ValleyProps.rock(133, false), ValleyProps.rock(134, true), ValleyProps.crag(135)]
	var field := layout.field
	for p in _spots(stage, Rect2(field.position.x - 9.0, field.position.y - 11.0, field.size.x + 18.0, 10.5), 1.45):
		if layout.water_distance(p) < 1.9 or layout.path_distance(p) < 2.2:
			continue
		var h := layout.height(p.x, p.y)
		if h < -4.0 or _slope(layout, p) < 0.75 or rng.randf() > 0.55:
			continue
		var pick := rng.randi() % 3
		var scale := rng.randf_range(0.6, 1.25) * (0.7 if pick == 2 else 1.0)
		stage.plant(meshes[pick], p, scale, rng.randf() * TAU, stage.theme.rock_tint * stage.vary(0.07), null, true, -0.45)


static func _trees(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var broad := []
	var theme := stage.theme
	for i in 3:
		broad.append(ValleyProps.broadleaf(100 + i, theme.leaves[i], stage.low))
	var blossom := ValleyProps.broadleaf(104, theme.blossom, stage.low)
	var pines := [ValleyProps.pine(110, theme.pine_dark, theme.pine_under), ValleyProps.pine(111, theme.pine_light, theme.pine_under)]
	# Zwei Blütenbäume hüten die Quelle.
	for o: Vector2 in [Vector2(2.9, -2.9), Vector2(-3.3, 4.6), Vector2(4.2, 2.6)]:
		var p := layout.spring + o
		if layout.water_distance(p) > 1.4 and layout.path_distance(p) > 2.4 and not layout.hides_field(p, 3.0, 0.9):
			stage.plant(blossom, p, rng.randf_range(0.82, 1.0), rng.randf() * TAU, stage.vary(0.04))
	for p in _spots(stage, Rect2(-36, -27, 72, 47), theme.tree_step + (0.3 if stage.low else 0.0)):
		var outside := layout.outside_distance(p)
		if outside < 0.9 or layout.water_distance(p) < 2.0 or layout.path_distance(p) < 3.0 \
				or p.distance_to(layout.gate) < 4.2 or p.distance_to(layout.spring) < 4.8:
			continue
		var h := layout.height(p.x, p.y)
		if h < -1.6 or _slope(layout, p) > 0.9:
			continue
		var wood := layout.noise(p.x, p.y, 0.11)
		var hills := h > 1.0
		# Am offenen Talrand stehen nur einzelne Bäume, damit der Blick in die Ferne geht.
		var open := p.y < layout.field.position.y and not hills and absf(p.x - layout.field.get_center().x) < layout.field.size.x * 0.36
		if open:
			if wood < 0.3 or p.y < layout.field.position.y - 5.5:
				continue
		elif wood < -0.14:
			continue
		var conifer := hills or layout.noise(p.x + 90.0, p.y, 0.1) > 0.02 - theme.conifer_bias
		var scale := rng.randf_range(0.62, 1.25) * (0.72 if outside < 2.5 or open else 1.0)
		if layout.hides_field(p, (3.8 if conifer else 3.3) * scale, 1.0 * scale):
			continue
		var mesh: ArrayMesh = pines[rng.randi() % 2] if conifer else broad[rng.randi() % 3]
		stage.plant(mesh, p, scale, rng.randf() * TAU, stage.vary(0.08), null, outside < (6.0 if stage.low else 12.0), -0.05)


static func _bushes(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var meshes := [
		ValleyProps.bush(120, stage.theme.leaves[0], false), ValleyProps.bush(121, stage.theme.leaves[1], false),
		ValleyProps.bush(122, stage.theme.leaves[2], true), ValleyProps.bush(123, stage.theme.leaves[0], true),
	]
	for p in _spots(stage, Rect2(-30, -22, 60, 40), 2.05 if stage.low else 1.75):
		if layout.outside_distance(p) < 0.1 or layout.water_distance(p) < 1.2 or layout.path_distance(p) < 1.75 \
				or p.distance_to(layout.gate) < 2.8 or p.distance_to(layout.spring) < 3.0 or layout.slot_distance(p) < 1.8:
			continue
		if layout.noise(p.x, p.y, 0.23) < 0.08 or layout.height(p.x, p.y) < -1.0 or _slope(layout, p) > 0.8:
			continue
		var scale := rng.randf_range(0.6, 1.05)
		if layout.hides_field(p, 1.0 * scale, 0.6 * scale):
			scale *= 0.55
			if layout.hides_field(p, 1.0 * scale, 0.6 * scale):
				continue
		stage.plant(meshes[rng.randi() % 4], p, scale, rng.randf() * TAU, stage.vary(0.08))


static func _rocks(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var meshes := [ValleyProps.rock(130, true), ValleyProps.rock(131, false), ValleyProps.rock(132, true)]
	for p in _spots(stage, Rect2(-34, -24, 68, 43), 2.9):
		if layout.outside_distance(p) < 0.2 or layout.water_distance(p) < 1.3 or layout.path_distance(p) < 2.0 \
				or p.distance_to(layout.spring) < 2.9:
			continue
		var h := layout.height(p.x, p.y)
		if h < -3.0:
			continue
		var steep := _slope(layout, p)
		if rng.randf() > (0.75 if steep > 0.4 else 0.22):
			continue
		var scale := rng.randf_range(0.45, 1.15)
		if layout.hides_field(p, 0.9 * scale, 0.7 * scale):
			continue
		stage.plant(meshes[rng.randi() % 3], p, scale, rng.randf() * TAU, stage.theme.rock_tint * stage.vary(0.07), null, true, -0.08 - steep * 0.2)


static func _grass(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var shades := stage.theme.grass
	var short := [
		ValleyProps.grass_tuft(140, shades[0], shades[1], 0.2),
		ValleyProps.grass_tuft(141, shades[2], shades[3], 0.17),
	]
	var long := [
		ValleyProps.grass_tuft(142, shades[4], shades[5], 0.36),
		ValleyProps.grass_tuft(143, shades[6], shades[7], 0.44),
	]
	var bounds := layout.map.bounds
	# Im Feld kurz und licht, in Flecken.
	for p in _spots(stage, bounds.grow(0.6), 1.35 if stage.low else 0.85):
		if layout.path_distance(p) < 1.25 or layout.slot_distance(p) < 1.3 or layout.water_distance(p) < 1.15:
			continue
		if layout.noise(p.x, p.y, 0.3) < 0.06:
			continue
		stage.plant(short[rng.randi() % 2], p, rng.randf_range(0.75, 1.15), rng.randf() * TAU, stage.vary(0.09), stage.grass_mat, false)
	# Ringsum dichter und höher.
	var around := Rect2(-26, -17, 52, 33)
	for p in _spots(stage, around, 0.95 if stage.low else 0.62):
		if bounds.grow(0.6).has_point(p) or layout.path_distance(p) < 1.15 or layout.water_distance(p) < 1.1:
			continue
		var n := layout.noise(p.x, p.y, 0.2)
		var near_path := layout.path_distance(p) < 1.7
		if n < -0.08 and not near_path:
			continue
		var h := layout.height(p.x, p.y)
		if h < -1.0 or _slope(layout, p) > 0.5:
			continue
		var tall: bool = n > 0.2 and not layout.hides_field(p, 0.5, 0.2)
		var mesh: ArrayMesh = long[rng.randi() % 2] if tall else short[rng.randi() % 2]
		stage.plant(mesh, p, rng.randf_range(0.8, 1.3), rng.randf() * TAU, stage.vary(0.09), stage.grass_mat, false)
	# Büschel säumen den Weg auch im Feld.
	var path := layout.path
	for i in range(1, path.size()):
		var a := path[i - 1]
		var b := path[i]
		var steps := int(a.distance_to(b) / 0.75)
		for k in steps:
			var side := 1.0 if rng.randf() < 0.5 else -1.0
			var p := a.lerp(b, (k + rng.randf()) / maxi(steps, 1)) + (b - a).normalized().orthogonal() * side * rng.randf_range(1.12, 1.4)
			if layout.path_distance(p) < 1.08 or layout.slot_distance(p) < 1.2 or layout.water_distance(p) < 1.1:
				continue
			stage.plant(short[rng.randi() % 2], p, rng.randf_range(0.85, 1.25), rng.randf() * TAU, stage.vary(0.09), stage.grass_mat, false)


static func _flowers(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var petals := stage.theme.flowers
	var kinds := []
	for i in 4:
		kinds.append(ValleyProps.flower(150 + i, petals[i]))
	for c in _spots(stage, Rect2(-22, -15, 44, 29), 2.7 if stage.low else 2.2):
		if layout.noise(c.x + 30.0, c.y, 0.24) < 0.1:
			continue
		var kind: ArrayMesh = kinds[rng.randi() % 4]
		var inside := layout.map.bounds.has_point(c)
		for i in rng.randi_range(2, 3 if inside else 6):
			var p := c + Vector2(rng.randf_range(-0.8, 0.8), rng.randf_range(-0.6, 0.6))
			if layout.path_distance(p) < 1.35 or layout.slot_distance(p) < 1.45 or layout.water_distance(p) < 1.15:
				continue
			if layout.height(p.x, p.y) < -0.8 or _slope(layout, p) > 0.4:
				continue
			stage.plant(kind, p, rng.randf_range(0.8, 1.15) * (0.85 if inside else 1.1), rng.randf() * TAU,
					Color.WHITE, stage.grass_mat, false)


static func _butterflies(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var points := PackedVector3Array()
	var wanted := 6 if stage.low else 12
	var tries := 0
	while points.size() < wanted and tries < 500:
		tries += 1
		var p := Vector2(rng.randf_range(-16, 16), rng.randf_range(-12, 12))
		if layout.path_distance(p) < 2.0 or layout.height(p.x, p.y) < -0.3:
			continue
		points.append(Vector3(p.x, layout.height(p.x, p.y) + rng.randf_range(0.5, 1.1), p.y))
	stage.butterflies(points)


static func _undergrowth(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var mush := [ValleyProps.mushrooms(160), ValleyProps.mushrooms(161)]
	var fern := ValleyProps.fern(162)
	var stump := ValleyProps.stump(163)
	var pebble := ValleyProps.stone(164, Color("bbb3a4"))
	for p in _spots(stage, Rect2(-24, -16, 48, 31), 2.6):
		if layout.path_distance(p) < 1.6 or layout.slot_distance(p) < 1.6 or layout.water_distance(p) < 1.2 \
				or p.distance_to(layout.spring) < 2.7:
			continue
		if layout.height(p.x, p.y) < -0.8 or _slope(layout, p) > 0.5:
			continue
		var roll := rng.randf()
		if layout.map.bounds.has_point(p):
			# Im Feld nur flache Kiesel und selten ein Pilz.
			if roll < 0.2:
				stage.plant(pebble, p, rng.randf_range(0.2, 0.36), rng.randf() * TAU, stage.vary(), null, false, -0.03)
			elif roll < 0.25:
				stage.plant(mush[rng.randi() % 2], p, 0.75, rng.randf() * TAU)
		elif roll < 0.4:
			stage.plant(fern, p, rng.randf_range(0.7, 1.15), rng.randf() * TAU, stage.vary(0.08), stage.grass_mat, false)
		elif roll < 0.55:
			stage.plant(mush[rng.randi() % 2], p, rng.randf_range(0.9, 1.35), rng.randf() * TAU)
		elif roll < 0.62 and not layout.hides_field(p, 0.4, 0.5):
			stage.plant(stump, p, rng.randf_range(0.8, 1.15), rng.randf() * TAU)
		elif roll < 0.9:
			stage.plant(pebble, p, rng.randf_range(0.25, 0.6), rng.randf() * TAU, stage.vary(), null, false, -0.03)
