class_name CampaignLife
extends SceneryKit
## Kleine Szenen zwischen Obstgarten und Herbstwald. Die freien Flecken
## auf der Spielhöhe werden gegen alle Wege, Plätze und die Quelle geprüft.


func build(world: ValleyStage, won: bool) -> void:
	setup(world, won)
	match map.biome:
		"wiese": _apiary()
		"muehle": _millpond()
		"sonnenhang": _sunflowers()
		"klamm": _ravine()
		"basalt": _mines()
		"geysir": _springs()
		"mondhain": _dreams()
		"grotte": _crystals()
		"spiegelteich": _lotus()
		"bernstein": _maples()
	finish()


func _clear(p: Vector2, width: float) -> bool:
	return layout.path_distance(p) > width + 1.24 and layout.slot_distance(p) > width + 1.18 \
			and p.distance_to(layout.spring) > width + layout.spring_radius and p.distance_to(layout.gate) > width + 2.4


func _apiary() -> void:
	for i in 3:
		# Links am Rand: davor steht im Lager das erste Monster des Teams.
		var b := Vector3(-7.2 + i * 1.52, 0.02, 6.8 + sin(i))
		var roof := [Color("c54b32"), GOLD, Color("498c88")][i] as Color
		_block(b + Vector3.UP * 0.33, Vector3(1.16, 0.64, 0.87), Color("e9ab5d"))
		for k in 3:
			_block(b + Vector3.UP * (0.18 + k * 0.22), Vector3(1.19, 0.06, 0.9), BRONZE)
		_block(b + Vector3(0, 0.41, 0.46), Vector3(0.52, 0.11, 0.1), Color("552e27"))
		for side: float in [-1, 1]:
			kit.box(Transform3D(Basis(Vector3.BACK, -side * 0.39), b + Vector3(side * 0.32, 0.87, 0)),
					Vector3(0.78, 0.16, 1.08), roof)
		_roses(b + Vector3.BACK * 0.92, 0.71, 13, Color("ffc64b"))
	_start_part()
	for i in 8:
		var bee := Vector3(cos(i * 2.4) * 2.38, sin(i * 4.1) * 0.47, sin(i * 2.4) * 1.63)
		_bulb(bee, Vector3(0.11, 0.12, 0.19), GOLD, 0)
		_bulb(bee + Vector3.BACK * 0.12, Vector3(0.11, 0.1, 0.08), BARK, 0)
		for side: float in [-1, 1]:
			_bulb(bee + Vector3(side * 0.1, 0.1, 0), Vector3(0.11, 0.04, 0.08), IVORY, 0)
	_rotate(_part(Vector3(-5.6, 1.56, 6.47)), "y", 11.6)
	for i in 5:
		var p := Vector2(-13 + i * 2.44, 1.92 + sin(i))
		if _clear(p, 0.73):
			_roses(Vector3(p.x, 0.01, p.y), 0.9, 14, Color("f7888f"))


# Die Nase folgt immer der Tangente der Ellipse. Versetzte Phasen lassen
# die Küken in der Spur des Muttertiers um die Kurve schwimmen.
func _swim(node: MeshInstance3D, radius: Vector2, seconds: float, phase: float) -> void:
	var center := node.position
	var move := func(t: float) -> void:
		var a := t + phase
		node.position = center + Vector3(radius.x * sin(a), 0.02 * sin(3 * a), -radius.y * cos(a))
		node.rotation.y = -atan2(radius.y * sin(a), radius.x * cos(a))
	move.call(0.0)
	if not stage.calm and node.is_inside_tree():
		node.create_tween().set_loops().tween_method(move, 0.0, TAU, seconds)


func _duck(size: float, head: Color, phase: float) -> void:
	_start_part()
	kit.xform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size), Vector3.ZERO)
	_bulb(Vector3.ZERO, Vector3(0.49, 0.32, 0.34), IVORY)
	_bulb(Vector3(0.33, 0.34, 0), Vector3.ONE * 0.255, head)
	_bulb(Vector3(0.57, 0.31, 0), Vector3(0.23, 0.07, 0.14), GOLD, 0)
	for side: float in [-1, 1]:
		_bulb(Vector3(0.42, 0.41, 0.2 * side), Vector3.ONE * 0.048, BARK, 0)
	for i in 2:
		_ring(Vector3(-0.15 - i * 0.36, -0.07, 0), 0.69 + i * 0.29, 0.025, Color("8edddd"), 0, PI * 0.69, PI * 0.655)
	_swim(_part(Vector3(0.1, -0.46, 8.03)), Vector2(4.14, 1.92), 19.2, phase)


func _millpond() -> void:
	_duck(1.1, Color("267365"), 0.27)
	for i in 3:
		_duck(0.62, Color("ffd451"), -0.13 - i * 0.33)
	var reeds := ValleyProps.reeds(846)
	for side: float in [-1, 1]:
		for i in 21:
			var pos := Vector3(side * rng.randf_range(6.7, 7.59), -0.64, rng.randf_range(5.1, 10.87))
			stage.place(reeds, Transform3D(Basis(Vector3.UP, i).scaled(Vector3.ONE * rng.randf_range(0.8, 1.55)), pos))
			var leaf := Vector3(side * rng.randf_range(5.3, 6.7), -0.52, pos.z)
			kit.disc(leaf, rng.randf_range(0.14, 0.49), 9, Color("50a465") if i % 2 else Color("85bc54"))
			if i % 4 == 0:
				_bulb(leaf + Vector3.UP * 0.09, Vector3(0.21, 0.13, 0.21), IVORY, 0)
		var b := Vector3(side * 9.84, -0.12, 8.84)
		_roses(b, 1.48, 29, Color("f57865"))
		for j in 3:
			var c := b + Vector3(side * (j * 0.86 + 1.82), 0.0, -0.9)
			_spire(c, 0.45, 0.4, 1.0, Color("ad6633"))
			for k in [0.18, 0.79]:
				_spire(c + Vector3.UP * k, 0.46, 0.45, 0.09, Color("644e45"))
		for j in 5:
			var pos := Vector3(side * 7.4, 0, -4.7 - j * 1.42)
			_spire(pos - Vector3.UP, 0.21, 0.16, 1.56, BARK)
			_block(pos, Vector3(1.51, 0.21, 1.32), BRONZE)
		_garland(Vector3(side * 7.4, 0.53, -4.7), Vector3(side * 7.4, 0.53, -10.38), 0.17, 7, GOLD, true)
	var bricks := Color("9f4935")
	_block(Vector3(-3.2, 4.14, -10.88), Vector3(0.76, 2.34, 0.84), bricks)
	_block(Vector3(-3.2, 5.11, -10.88), Vector3(0.97, 0.25, 1.04), BARK)
	stage.puff(Vector3(-3.2, 5.6, -10.88), Vector2(2.62, 2.68), Color("fff7e996"), 0.61, 0.39)
	_garland(Vector3(-4, 2.9, -8), Vector3(0, 2.9, -8), 0.45, 7, Color("dc5b33"), true)
	stage.puff(Vector3(0.48, 0.26, -6.68), Vector2(2.46, 1.46), Color("c2fcfca1"), 0.18, 0.78)


func _sunflowers() -> void:
	for i in (38 if stage.low else 68):
		var x := rng.randf_range(-15.8, 15.8)
		var p := Vector2(x, (9.67 if i % 2 else -9.83) + rng.randf_range(-0.58, 0.58))
		if not _clear(p, 0.47):
			continue
		var b := Vector3(p.x, layout.height(p.x, p.y), p.y)
		var flower := b + Vector3(0.18, rng.randf_range(0.81, 1.58), 0)
		kit.sway_from = b.y
		kit.sway_to = flower.y
		kit.sway = 0.87
		_bar(b, flower, 0.064, Color("718634"), 4)
		_bulb(flower, Vector3(0.24, 0.23, 0.14), Color("753e2c"), 0)
		for k in 9:
			var angle := k * TAU / 9
			var dir := Vector3(cos(angle), sin(angle), -0.36 * sin(angle))
			_bulb(flower + dir * 0.29, Vector3(0.17, 0.17, 0.11), Color("ffbf23") if k % 2 else Color("ffdc44"), 0)
		kit.sway = 0
	_flock(Vector3(8.33, 3.21, -9.92), 2.6, Color("945632"), 3)


func _ravine() -> void:
	var fern := ValleyProps.fern(67)
	for x: float in [-13.84, -6.1, 0, 5.66, 12.22]:
		var b := Vector3(x, 0.0, -9.44)
		for k in 4:
			var v := b + Vector3(k * 0.43, 0, sin(k))
			stage.place(fern, Transform3D(Basis(Vector3.UP, k).scaled(Vector3.ONE * 1.8), v))
		for j in 4:
			var pos := b + Vector3(j * 0.42, 5.32 - sin(x * j), -0.96)
			var end := pos - Vector3.UP * rng.randf_range(1.34, 4.36)
			_bar(pos, end, 0.062, Color("38605a"))
			for k in 9:
				_bulb(pos.lerp(end, k * 0.12) + Vector3(sin(k * 3.5) * 0.22, 0, 0.11), Vector3(0.29, 0.37, 0.2), Color("469a65"), 0)
	_flock(Vector3(2.3, 3.71, -9.35), 2.85, IVORY)
	for side: float in [-1, 1]:
		_roses(Vector3(side * 12.28, 0.11, 8.62), 1.56, 21, Color("6fcaf6"))


func _mines() -> void:
	for side: float in [-1, 1]:
		var b := Vector3(7.84 * side, 2.72, -10.82)
		_spire(b + Vector3(0, -11.1, -0.63), 1.23, 1.24, 11, Color("51587b"), 6)
		_spire(b - Vector3.UP * 0.31, 0.15, 0.12, 1.52, BRONZE)
		_pendant(b + Vector3.UP * 1.51, 0.57, GOLD)
		_cascade(b, -6.97, 0.9, Color("51bad8"))
		_garland(b + Vector3.UP * 1.2, Vector3(0, 4.12, -10), 0.94, 8, GOLD)
	_spire(Vector3(0, -7.6, -10), 1.37, 1.02, 11.72, Color("4a4b70"), 6)
	_gem(Vector3(0, 4.1, -10), 1.47, 0.41, MINT)
	for i in 58:
		var x := rng.randf_range(-18, 18)
		var z := rng.randf_range(7.67, 11.17) if i % 2 else rng.randf_range(-12.4, -9.11)
		var p := Vector2(x, z)
		if not _clear(p, 1.72):
			continue
		var b := Vector3(x, (-1.88 if z > 0 else 1.09) + rng.randf_range(-1.18, 0.72), z)
		_spire(b - Vector3.UP * 7.8, 0.78, 1.04, 7.8, Color("464769"), 6)
		for k in 4:
			var d := Vector3(cos(k * 1.6), 0, sin(k * 1.6))
			kit.glow = 0.25
			_gem(b + d * 0.42, rng.randf_range(0.41, 1.82), 0.25, Color("68cfd6") if i % 3 else Color("9484ec"), d.x * 0.54)
			kit.glow = 0.0
	for j in 5:
		var x := j * 3.22 - 2
		for side: float in [-1, 1]:
			var p := Vector3(x, -0.11, side * 1.27)
			_bar(p, p + Vector3.UP * 0.66, 0.09, BRONZE)
			_pendant(p + Vector3.UP * 0.8, 0.33, GOLD)
	_flock(Vector3(3.43, -1.74, 5.8), 2.04, Color("252340"), 3)


func _springs() -> void:
	for i in 12:
		var a := i * TAU / 12
		var b := Vector3(cos(a) * 18.4, 0.1, sin(a) * 13.72)
		var rear := b.z < -2.0
		for j in (5 if rear else 2):
			var p := b + Vector3(cos(j * 2.4), 0.0, sin(j * 2.4)) * 1.68
			var h := rng.randf_range(1.44, 4.81 if rear else 1.61)
			_spire(p - Vector3.UP, 1.33, 0.58, h, Color("be7046"), 6)
			_spire(p + Vector3.UP * (h - 1.11), 0.72, 0.61, 0.38, IVORY)
			_roses(p + Vector3.UP * (h - 0.74), 0.45, 6, Color("ff9966"), Color("56886e"))
		if rear:
			_spire(b - Vector3.UP, 1.64, 1.26, 4.0, Color("d78756"))
			_cascade(b + Vector3(0, 3.04, 0.96), -0.41, 0.61, Color("55e4d7"))


func _dreams() -> void:
	for side: float in [-1, 1]:
		var begin := Vector3(side * 13.91, 3.17, -6.49)
		var end := Vector3(side * 2.22, 3.01, -9.55)
		_garland(begin, end, 1.38, 9, Color("ffda9d"))
		_spire(end - Vector3.UP * 3.5, 0.15, 0.09, 3.56, Color("8c758e"))
		for j in 6:
			var x := side * (3.3 + j * 2.1)
			var pos := Vector3(x, 0.03, 9.02 + sin(j))
			if not _clear(Vector2(pos.x, pos.z), 0.57):
				continue
			_roses(pos, 0.88, 14, Color("be85e5"), Color("406ba7"))
			_start_part()
			_pendant(Vector3.ZERO, 0.56, Color("fff3ae"))
			_swing(_part(pos + Vector3.UP * 0.88), Vector3(0.32, 0.74, 0), 2.4 + j * 0.47, 0.2)
	_start_part()
	for i in 9:
		var p := Vector3(cos(i * 0.698) * 2.27, sin(i * 0.698) * 2.27, 0)
		kit.glow = 0.68
		_gem(p - Vector3.UP * 0.13, 0.39, 0.12, Color("ffee96"))
	_rotate(_part(Vector3(0, 2.11, -9.5)), "z", 42)


func _crystals() -> void:
	# Unterschiedliche Größen brechen die gleichmäßige Silhouette der Felswand.
	for i in (38 if stage.low else 77):
		var a := i * 2.4
		var p := Vector3(16.88 * cos(a), 0.28, 11.48 * sin(a))
		var rear := p.z < 0
		if not _clear(Vector2(p.x, p.z), 1.16):
			continue
		p.y = rng.randf_range(0.5, 2.62 if rear else 1.23)
		var h := rng.randf_range(0.5, 3.48 if rear else 1.34)
		_bulb(p, Vector3(1.26, h * 0.57, 1.2), Color("453874"), 0)
		var c := Color("3294c7") if i % 3 else Color("8d56d4")
		for j in 4:
			var root := p + Vector3(cos(j * 1.7), 0, sin(j * 1.7)) * 0.54
			kit.glow = 0.18
			_gem(root, h * (0.78 + j * 0.17), 0.31, c.lightened(j * 0.069), sin(j * 2.4) * 0.58)
			kit.glow = 0
		if not rear and i % 2:
			for j in 3:
				var stalk := p + Vector3(j * 0.38, h * 0.46, 0)
				var cap := stalk + Vector3(0.05, 0.42 + j * 0.17, 0)
				_bar(stalk, cap, 0.085, Color("a094df"))
				kit.glow = 0.58
				_bulb(cap, Vector3(0.31, 0.18, 0.31), Color("ff97ca"), 0)
				kit.glow = 0
	for i in 6:
		var pos := Vector3((i - 2.5) * 4.24, 4.08, -12.06)
		_spire(pos + Vector3.UP * 4, 0.92, 0.07, -4.85, Color("675295"), 5)
		_start_part()
		kit.glow = 0.86
		_gem(Vector3.ZERO, 0.48, 0.14, MINT)
		var drop := _part(pos - Vector3.UP)
		if not stage.calm and drop.is_inside_tree():
			var drip := drop.create_tween().set_loops()
			drip.tween_interval(0.63 + i * 0.47)
			drip.tween_property(drop, "position:y", -0.53, 0.87).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			drip.tween_property(drop, "position:y", pos.y - 1.0, 0.0)
	var spores := PackedVector3Array()
	for i in (24 if stage.low else 72):
		var a := i * 2.4
		spores.append(Vector3(14 * cos(a), rng.randf_range(0.4, 3.4), 8.76 * sin(a)))
	stage.motes(spores, 0.27, Color("b0faff"), 2.85, 1.44, 0.73)


func _lotus() -> void:
	for i in 13:
		var x := [-14.1, -12.64, -10.52, -7.34, -6.48, -5.3, -1.32, 0.11, 6.14, 7.31, 8.77, 12.62, 14.43][i] as float
		var p := Vector3(x, -0.25, 9.79 + sin(i * 2.38) * 1.26)
		if not _clear(Vector2(p.x, p.z), 0.62):
			continue
		var radius := rng.randf_range(0.37, 1.03)
		kit.disc(p, radius, 10, Color("318783"))
		kit.glow = 0.24
		for j in 9:
			var dir := Vector3(cos(j * TAU / 9), 0.84, sin(j * TAU / 9))
			var peak := p + dir * (0.47 * radius)
			kit.tube(PackedVector3Array([p, peak + Vector3.UP * 0.055, peak + Vector3.UP * 0.31]),
					PackedFloat32Array([0.11, 0.19, 0.01]), 5, Color("ff9fdb") if j % 3 else IVORY)
		kit.glow = 0.75
		_bulb(p + Vector3.UP * 0.52, Vector3.ONE * 0.19, GOLD)
		kit.glow = 0
		stage.glow_pool(Vector2(p.x, p.z), 1.86, Color("df5994") * 0.58)
		if i % 3 == 0:
			_start_part()
			_ring(Vector3.ZERO, radius * 1.41, 0.031, Color("ae93e2"), 0, PI * 1.63)
			_rotate(_part(p + Vector3.UP * 0.024), "y", 12.0 + i)
	var pivot := Vector3(0, 1.94, -9.2)
	_start_part()
	kit.glow = 0.8
	for i in 18:
		var a := PI * i / 9
		var d := Vector3(cos(a), sin(a), 0.0)
		_bulb(d * 1.65, Vector3.ONE * (0.14 if i % 3 else 0.27), Color("ffd8a2"))
	_rotate(_part(pivot), "z", 28)
	kit.glow = 0.56
	_bulb(pivot, Vector3.ONE * 0.71, Color("fff0d6"))
	kit.glow = 0
	for side: float in [-1, 1]:
		_garland(Vector3(side * 2.51, 2.02, -9.2), Vector3(side * 10, 3.25, -10.47), 1.24, 8, Color("ffa9ce"))
	# Koi unter der hellen Oberfläche im ruhigen Vordergrund.
	for i in 3:
		_start_part()
		var orange := Color("ffa266")
		_bulb(Vector3.ZERO, Vector3(0.56, 0.075, 0.22), Color("ffe6de"))
		_bulb(Vector3(0.26, 0.06, 0), Vector3(0.18, 0.06, 0.16), orange, 0)
		for j in [-1.0, 1.0]:
			_bar(Vector3(-0.41, 0, 0), Vector3(-0.74, 0, j * 0.16), 0.065, orange, 4)
		_swim(_part(Vector3(-2 + 2.41 * i, -0.25, 8.67 + 0.37 * sin(i))), Vector2(2.93, 1.14), 12.86 + i * 1.6, 0.58 * i)


func _maples() -> void:
	var z := layout.field.position.y - 3.6
	for i in 4:
		var p := Vector3(-7.5 + 5.0 * i, 1.56, z)
		_ring(p, 2.38, 0.36, Color("cd9a73"), PI / 2, PI)
		_ring(p, 2.02, 0.11, GOLD, PI / 2, PI)
		_cascade(p + Vector3(0, 2.94, 0.59), -0.3, 0.27, Color("ff9c22"))
	for i in [0, 1, 3, 6, 8, 9, 11]:
		var p := Vector2(-14.65 + i * 2.64, 8.87 + sin(i * 1.68) * 1.44)
		if not _clear(p, 0.89):
			continue
		var root := Vector3(p.x, 0, p.y)
		_roses(root, rng.randf_range(0.7, 1.56), 17, Color("ffb644"), Color("a6422e"))
		for j in 5:
			var v := root + Vector3(0.38 * cos(j), 0, 0.58 * sin(j))
			kit.glow = 0.23
			_gem(v, rng.randf_range(0.44, 1.21), 0.21, Color("ffab1c"), cos(j) * 0.31)
			kit.glow = 0
	for x: float in [-12, 5, 13]:
		_start_part()
		for j in 12:
			var a := j * TAU / 12
			var pos := Vector3(cos(a) * 2.36, 0.68 * sin(3 * a), sin(a) * 1.63)
			_bulb(pos, Vector3(0.25, 0.056, 0.16), Color("ffbc4c") if j % 2 else Color("ed5e31"), 0)
		_rotate(_part(Vector3(x, 2.2, -7.4)), "y", -9.42 - x * 0.1)
