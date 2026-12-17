class_name CampaignLandscape
extends SceneryKit
## Begehbare Flächen bleiben auf y=0. Der Raum unter den Wegen ist je nach
## Ort Wasser, ein offener Schacht, Magma oder das Wolkenmeer.
const DECKS := {
	"muehle": ["126187", "53cee1", 1, -0.55, "b47342", "714132", "91bc51"],
	"basalt": ["191b3c", "536daa", 0, -7.0, "9996a3", "33364c", "65647c"],
	"geysir": ["08758d", "77faec", 1, -0.45, "f3d9ac", "bf7548", "f9efe0"],
	"spiegelteich": ["151943", "7c78bc", 1, -0.32, "e4d7ed", "8460a5", "67a99e"],
	"windgrat": ["445079", "ecbea5", 0, -7.5, "eac297", "76584d", "b89860"],
	"glutkessel": ["6b1a32", "fd6723", 2, -2.0, "a06351", "382938", "583948"],
	"wolkensteg": ["244679", "9aceec", 0, -5.8, "d99f64", "594574", "71c79a"],
	"sternenwarte": ["0d1033", "414788", 3, -6.5, "7689bc", "2c315e", "464d84"],
	"urquelle": ["6252a3", "ffca8c", 0, -7.0, "dce6fc", "baa08e", "fff1cf"],
}

var finale: bool
var surface_mat: ShaderMaterial


func build(world: ValleyStage, won: bool) -> void:
	setup(world, won)
	if DECKS.has(map.biome):
		_decks(DECKS[map.biome])
	match map.biome:
		"wiese": _orchard()
		"muehle": _mill()
		"sonnenhang": _harvest()
		"klamm": _gorge()
		"basalt": _viaduct()
		"geysir": _terraces()
		"mondhain": _willow()
		"grotte": _cave()
		"spiegelteich": _lake()
		"bernstein": _amber()
		"windgrat": _summit()
		"glutkessel": _forge()
		"wolkensteg": _sails()
		"sternenwarte": _observatory()
		"urquelle": _throne()
	if restored:
		var dust := PackedVector3Array()
		for i in (12 if stage.low else 32):
			var pos := layout.spring + Vector2.from_angle(i * TAU / 32) * rng.randf_range(1.6, 3.2)
			dust.append(Vector3(pos.x, rng.randf_range(0.35, 2.8), pos.y))
		stage.motes(dust, 0.19, Color("ffe6a3"), 3.2, 0.8, 0.27)
	if not kit.is_empty():
		stage.add(kit.mesh(), stage.prop_mat)


func _decks(palette: Array) -> void:
	var surface := PlaneMesh.new()
	surface.size = Vector2(118, 100)
	surface_mat = stage.material("basin", {"deep": Color(palette[0]), "light": Color(palette[1]),
			"kind": 4 if restored and map.biome == "glutkessel" else palette[2], "flow": 0.1 if stage.calm else 1.0})
	stage.add(surface, surface_mat, Transform3D(Basis.IDENTITY, Vector3(0, palette[3], 0)), false)
	var floor_color := Color(palette[4])
	var stone := Color(palette[5])
	var top := Color(palette[6])
	if not stage.low:
		for slot in map.slots:
			_ring(Vector3(slot.x, -0.07, slot.y), 1.43, 0.036, top.lightened(0.25))
	var wood := map.biome in ["muehle", "wolkensteg"]
	var narrow := map.biome in ["spiegelteich", "wolkensteg", "muehle"]
	var span := 2.14 if narrow else 2.64
	var edges := {}
	var junctions: Array[Vector2] = []
	var main := map.path_points(0)
	for i in range(1, map.path_count()):
		var alt := map.path_points(i)
		for j in range(1, main.size() - 1):
			var k := alt.find(main[j])
			if k > 0 and alt[k - 1] != main[j - 1]:
				junctions.append(main[j])
	for index in map.path_count():
		var line := map.path_points(index)
		# Der direkte Steg am Windgrat teilt Anfang und Ende mit dem Umweg.
		if index > 0 and line.size() == 2 and line[0] == main[0] and line[-1] == main[-1]:
			line = PackedVector2Array([main[1], main[-2]])
			junctions.append_array([main[1], main[-2]])
		else:
			_plinth(line[0], 2.18, 5.0, stone, top)
		for j in range(1, line.size()):
			var a := line[j - 1]
			var b := line[j]
			var key := Vector4(a.x, a.y, b.x, b.y)
			if edges.has(key):
				continue
			edges[key] = true
			var length := a.distance_to(b)
			var start := Vector3(a.x, 0, a.y)
			var end := Vector3(b.x, 0, b.y)
			var left := _edge(line, j - 1) * span * 0.5
			var right := _edge(line, j) * span * 0.5
			# Dieselben Eckpunkte für benachbarte Platten, auch an Kurven.
			var count := maxi(1, roundi(length / (0.50 if wood else 1.1)))
			for tile in count:
				var u := float(tile) / count
				var v := float(tile + 1) / count
				var d := (start - left).lerp(end - right, u)
				var e := (start + left).lerp(end + right, u)
				var f := (start + left).lerp(end + right, v)
				var g := (start - left).lerp(end - right, v)
				var tint := floor_color.darkened(rng.randf_range(0.0, 0.11))
				var seam := 0.031 if length > 1 else 0.008
				kit.quad(d, e, e.lerp(f, seam), d.lerp(g, seam), stone.lightened(0.13))
				kit.quad(d.lerp(g, seam), e.lerp(f, seam), f, g, tint)
				if not stage.low and length > 1.4 and tile % 2 == 0:
					for k in [0.105, 0.895]:
						var stud := d.lerp(e, k).lerp(g.lerp(f, k), 0.43)
						kit.disc(stud + Vector3.UP * 0.012, 0.055, 6, BRONZE if wood else GOLD)
			for side: int in [-1, 1]:
				var foot := start + left * side
				var tip := end + right * side
				var trim := GOLD if map.act == 5 or map.biome == "glutkessel" else stone.lightened(0.24)
				var down := Vector3.DOWN * 0.61
				if side > 0:
					kit.quad(foot, foot + down, tip + down, tip, stone)
				else:
					kit.quad(tip, tip + down, foot + down, foot, stone)
				_bar(foot, tip, 0.059, trim)
				_bar(foot + down * 0.84, tip + down * 0.84, 0.042, trim)
				if length > 2.0:
					_rail(foot, tip, wood, stone, trim, span)
	for joint in junctions:
		var hub := Vector3(joint.x, 0.081, joint.y)
		_spire(hub + Vector3.DOWN * 0.78, span * 0.62, span * 0.7, 0.78, stone)
		kit.disc(hub + Vector3.UP * 0.008, span * 0.7, 12, floor_color)
		_ring(hub + Vector3.UP * 0.012, span * 0.53, 0.042, stone.lightened(0.35))
	for slot in map.slots:
		_plinth(slot, 1.56, 4.5, stone, top, 6 if map.biome == "basalt" else 10)
		if map.biome in ["windgrat", "wolkensteg", "urquelle", "sternenwarte", "basalt", "glutkessel"]:
			_collars(Vector3(slot.x, -0.08, slot.y), stone)
		if map.act == 5:
			_ring(Vector3(slot.x, -0.01, slot.y), 1.35, 0.055, GOLD)
	_plinth(layout.spring, layout.spring_radius + 0.88, 5.5, stone, top, 16, -0.16)


func _edge(line: PackedVector2Array, i: int) -> Vector3:
	var d := (line[i] - line[maxi(i - 1, 0)]).normalized()
	var e := (line[mini(i + 1, line.size() - 1)] - line[i]).normalized()
	var tangent := (d + e).normalized()
	return Vector3(-tangent.y, 0, tangent.x) / maxf(0.65, tangent.dot(d if i > 0 else e))


func _rail(a: Vector3, b: Vector3, wood: bool, stone: Color, trim: Color, span: float) -> void:
	var num := maxi(1, ceili(a.distance_to(b) / 2.64))
	var prev := a
	for k in num:
		var post := a.lerp(b, (k + 0.5) / num)
		var point := Vector2(post.x, post.z)
		if layout.slot_distance(point) < 1.21 or layout.path_distance(point) < span * 0.44:
			prev = post
			continue
		if wood or map.biome == "windgrat":
			_bar(post, post + Vector3.UP * 0.58, 0.092, stone)
			_spire(post + Vector3.UP * 0.48, 0.123, 0.123, 0.09, GOLD)
			var mid := post + Vector3.UP * 0.51
			if prev.y > 0.0:
				var knot := prev.lerp(mid, 0.5) - Vector3.UP * 0.21
				_bar(prev, knot, 0.035, IVORY)
				_bar(knot, mid, 0.035, IVORY)
			prev = mid
		elif map.biome in ["glutkessel", "urquelle", "sternenwarte", "spiegelteich"]:
			_spire(post + Vector3.DOWN * 0.58, 0.115, 0.145, 0.75, trim, 6)
			kit.glow = 0.45
			_gem(post + Vector3.UP * 0.16, 0.22, 0.11, IVORY if map.act < 5 else MINT)
			kit.glow = 0


func _collars(p: Vector3, stone: Color) -> void:
	var trim := GOLD if map.act == 5 else stone.lightened(0.26)
	_spire(p + Vector3.DOWN * 0.38, 1.53, 1.62, 0.14, trim, 10)
	_spire(p + Vector3.DOWN * 3.92, 0.98, 1.03, 0.22, trim, 10)
	for i in 6:
		var d := Vector3(cos(i * TAU / 6), 0, sin(i * TAU / 6))
		if map.biome == "wolkensteg":
			if d.z >= 0 and layout.path_distance(Vector2(p.x + d.x * 1.51, p.z + d.z * 1.51)) > 1.24:
				for k in 6:
					_bulb(p + d * (1.51 - k * 0.035) - Vector3.UP * k * 0.28, Vector3.ONE * (0.38 - k * 0.045), Color("4a9562"), 0)
		else:
			_bar(p + d * 1.52 - Vector3.UP * 0.41, p + d * 0.96 - Vector3.UP * 3.78, 0.085, trim, 5)


func _orchard() -> void:
	for tree: Vector3 in [Vector3(14.8, 0, -7), Vector3(-10, 0, 4), Vector3(-6, 0, 6), Vector3(6, 0, -6), Vector3(-13, 0, 1)]:
		var size := 1.25 if tree.x > 13 else 0.82
		_bar(tree - Vector3.UP * 0.5, tree + Vector3.UP * 2.1 * size, 0.36 * size, Color("81442e"))
		for i in 5:
			var dir := Vector3(cos(i * 1.257), 0, sin(i * 1.257))
			var crown := tree + (dir * 1.05 + Vector3.UP * (2.5 + rng.randf())) * size
			_bar(tree + Vector3.UP * size, crown, 0.18 * size, Color("a36736"))
			_bulb(crown, Vector3(1.35, 1.15, 1.25) * size, Color("ffbace") if finale else (Color("a5c939") if i % 2 else Color("69ab39")))
			for j in (5 if restored else 2):
				var fruit := crown + Vector3(rng.randf_range(-0.75, 0.75), rng.randf_range(-0.72, 0.62), 1.05) * size
				_bulb(fruit, Vector3.ONE * 0.17 * size, Color("f54d2e") if j < 3 else Color("fff3dc"), 0)


func _scatter(mesh: ArrayMesh, p: Vector2, height: float, scale: float) -> void:
	var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * scale)
	stage.place(mesh, Transform3D(basis, Vector3(p.x, height, p.y)), stage.vary(0.09))


func _bank(center: Vector2, radius: float, y: float, green: Color, grove := false) -> void:
	var blossom := map.biome == "spiegelteich"
	var leaves: Array = ValleyProps.BLOSSOM if blossom else ValleyProps.LEAVES[1]
	var tree := ValleyProps.broadleaf(29, leaves, stage.low)
	var tuft := ValleyProps.grass_tuft(14, green.darkened(0.33), green.lightened(0.24), 0.46)
	var flower := ValleyProps.flower(21, Color("ffc5dd") if blossom else IVORY)
	var stone := ValleyProps.rock(645, true)
	var reed := ValleyProps.reeds(415)
	if grove:
		_plinth(center, radius, 4.6, Color("695065"), green, 14, y)
	for j in (40 if stage.low else 90):
		var dir := Vector2.from_angle(j * 2.4)
		var p := center + dir * radius * (sqrt(rng.randf()) if j % 3 else 0.97)
		if layout.path_distance(p) < 1.8 or layout.slot_distance(p) < 1.7 or layout.spring.distance_to(p) < 3.1:
			continue
		if j % 3 == 0:
			_scatter(reed if j % 2 else stone, p, y - 0.11, rng.randf_range(0.55, 1.24))
		else:
			_scatter(tuft if j % 2 else flower, p, y, rng.randf_range(0.74, 1.27))
		if j % 9 == 2 and (grove or absf(p.x) > 13.5) and layout.path_distance(p) > 3.4:
			_scatter(tree, p, y, rng.randf_range(0.66, 1.7))


func _mill() -> void:
	var grass := Color("89bc58")
	_plinth(Vector2(0, 0), 4.3, 2.0, Color("935c3f"), grass, 14, -0.15)
	for side: int in [-1, 1]:
		_plinth(Vector2(14 * side, 6), 7.7, 3.2, Color("795141"), grass, 14, -0.22)
		_bank(Vector2(side * 14, 6), 7.7, -0.22, grass)
		_bank(Vector2(side * 13, -9), 6.7, -0.18, grass, true)
	_bank(Vector2(-1, -10), 4.4, -0.23, grass)
	_bank(Vector2.ZERO, 4.3, -0.15, grass)
	_plinth(Vector2(-1, -10), 4.4, 3.0, Color("755961"), grass, 12, -0.23)
	var wood := Color("75442c")
	_block(Vector3(-2, 1.45, -10), Vector3(4.5, 3.4, 3.7), Color("ffdf9a"))
	for side: int in [-1, 1]:
		kit.box(Transform3D(Basis(Vector3.BACK, -side * 0.55), Vector3(-2 + side * 1.18, 3.65, -10)), Vector3(3.0, 0.26, 4.4), Color("d34b29"))
	for i in 5:
		_block(Vector3(-4 + i, 1.45, -8.13), Vector3(0.18, 3.3, 0.18), wood)
		if i < 4:
			kit.glow = 0.68 if restored else 0.08
			_block(Vector3(-3.5 + i, 1.9, -8.1), Vector3(0.56, 0.8, 0.14), GOLD)
			kit.glow = 0.0
	var wheel := MeshKit.new()
	for i in 16:
		var angle := TAU * i / 16
		var point := Vector3(cos(angle), sin(angle), 0)
		wheel.box(Transform3D(Basis(Vector3.BACK, angle), point * 1.8), Vector3(0.3, 0.74, 0.85), Color("ae6833"))
		if i % 2 == 0:
			wheel.box(Transform3D(Basis(Vector3.BACK, angle), point * 0.86), Vector3(1.84, 0.18, 0.22), wood)
	var node := stage.add(wheel.mesh(), stage.prop_mat, Transform3D(Basis.IDENTITY, Vector3(0.42, 1.52, -7.3)))
	_rotate(node, "z", 9.0 if restored else 19.0)


func _harvest() -> void:
	for z: float in [-8.7, -3.0, 3.0, 8.7]:
		for i in 46:
			var x := i * 0.56 - 12.5
			var p := Vector2(x, z)
			if layout.path_distance(p) < 1.65 or layout.slot_distance(p) < 1.5:
				continue
			_block(Vector3(x, 0.11, z + 0.43), Vector3(0.55, 0.33, 0.36), Color("ac7351"))
			for j in 5:
				var base := Vector3(x + rng.randf_range(-0.26, 0.26), 0, z - rng.randf() * 0.65)
				var end := base + Vector3(0.1, rng.randf_range(0.46, 0.82), 0)
				_bar(base, end, 0.044, Color("df8a22"), 4)
				_bar(end, end + Vector3(0.08, 0.23, 0), 0.085, Color("ffdf57"), 5)
	var sun := Vector3(2, 2.35, -9.1)
	kit.glow = 0.56 if restored else 0.22
	_ring(sun, 2.18, 0.32, GOLD, 1.34)
	_ring(sun, 1.50, 0.12, IVORY, 1.34)
	for i in 16:
		var ray := Vector3(cos(i * PI / 8), sin(i * PI / 8), 0)
		_bar(sun + ray * 2.32, sun + ray * (3.4 if i % 2 else 3.0), 0.11, GOLD)


func _gorge() -> void:
	for x: float in [-6, 0, 5.5]:
		for z in [-6.0, 5.0]:
			if layout.path_distance(Vector2(x, z)) > 1.65 and layout.slot_distance(Vector2(x, z)) > 2.0:
				_bulb(Vector3(x, 0.15, z), Vector3(1.26, 1.7, 1.3), Color("68839a"))
	for x in [-9.0, -3.0]:
		stage.puff(Vector3(x, 0.34, -1), Vector2(4, 1.4), Color("82e6ff55"), 0.46, 0.25)


func _viaduct() -> void:
	for i in 118:
		var x := rng.randf_range(-22, 22)
		var z := rng.randf_range(-16, 16)
		var p := Vector2(x, z)
		if layout.path_distance(p) < 3 or layout.slot_distance(p) < 2.8 or p.distance_to(layout.spring) < 4:
			continue
		var y := rng.randf_range(-5, 2.4 if z < -7 else -1.0)
		_plinth(p, rng.randf_range(1.15, 2.55), 10, Color("353550"), Color("535575"), 6, y)
	for x in range(-4, 14, 4):
		_bar(Vector3(x, -8, 0), Vector3(x, -0.18, 0), 0.72, Color("50495e"), 6)
		_ring(Vector3(x + 2, -2.55, 0.82), 2.0, 0.38, Color("76677c"), PI / 2, PI)
		for side: int in [-1, 1]:
			var p := Vector3(x, 0.0, side * 1.18)
			_bar(p, p + Vector3.UP, 0.12, Color("51435b"))
			kit.glow = 0.85 if restored or x % 8 == 0 else 0.14
			_bulb(p + Vector3.UP, Vector3(0.17, 0.32, 0.17), GOLD, 0)
			kit.glow = 0.0


func _terraces() -> void:
	for i in 36:
		var p := Vector2.from_angle(i * TAU / 36) * Vector2(17, 12) * rng.randf_range(0.89, 1.24)
		var radius := minf(rng.randf_range(1.6, 4.6), minf(layout.path_distance(p) - 1.44, layout.slot_distance(p) - 1.55))
		if radius < 1.3:
			continue
		var y := rng.randf_range(-0.2, 2.3 if p.y < 0 else 0.22)
		var center := Vector3(p.x, y + 0.06, p.y)
		_plinth(p, radius, 4.5, Color("b66241"), Color("d98c56"), 14, y)
		kit.disc(center, radius * 0.82, 16, Color("34b3c2").lerp(Color("71ecdc"), rng.randf()))
		_ring(center, radius * 0.82, 0.14, IVORY)
		for j in 9:
			var dir := Vector3(cos(j * 2.4), 0, sin(j * 2.4))
			_bulb(center + dir * (radius * 0.92), Vector3(0.62, 0.46, 0.65) * rng.randf_range(0.31, 1.4), Color("e9b786"), 0)
		if i % (6 if restored else 3) == 0:
			stage.puff(center + Vector3.UP, Vector2(3.4, 3.8), Color("fff9dc70"), 0.38, 0.68)
		if i % 4 == 1 and radius > 1.57:
			_jet(center, minf(radius, 3.1) * (0.67 if p.y > 0 else 1.0), i)


func _jet(center: Vector3, height: float, index: int) -> void:
	_ring(center + Vector3.UP * 0.04, 0.78, 0.046, Color("bcfcf4"))
	_start_part()
	for i in 7:
		var dir := Vector3(cos(i * 2.4), 0, sin(i * 2.4))
		var top := Vector3.UP * height * (1.0 - 0.086 * i) + dir * (i * 0.083)
		kit.glow = 0.21
		kit.tube(PackedVector3Array([dir * 0.32, top * 0.62, top]), PackedFloat32Array([0.24, 0.13, 0.048]), 5, Color("76e9ef"))
		_bulb(top + Vector3.UP * 0.22, Vector3.ONE * 0.13, Color("dffffa"), 0)
		_bulb(top + dir * 0.31, Vector3.ONE * 0.084, Color("effffc"), 0)
	var jet := _part(center)
	jet.scale.y = 0.48
	if not stage.calm and jet.is_inside_tree():
		var flow := jet.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		flow.tween_property(jet, "scale:y", 1.0, 0.61 + index * 0.024)
		flow.tween_property(jet, "scale:y", 0.14, 1.31)
		flow.tween_interval(0.8 + 0.51 * (index % 5))


func _willow() -> void:
	if restored:
		var stars := PackedVector3Array()
		for i in 9:
			stars.append(Vector3(-9 + i * 2.15, 2.9 + sin(i * 1.68), -9.6))
			if i > 0:
				_bar(stars[i - 1], stars[i], 0.025, IVORY)
		stage.motes(stars, 0.55, IVORY, 4.0, 0.0, 0.0)
	var moon := Vector3(0, 2.0, -9.5)
	kit.glow = 0.62 if restored else 0.35
	for i in 26:
		var t := i / 25.0
		var point := moon + Vector3(-cos((t - 0.5) * 3.8) * 2.1, sin((t - 0.5) * 3.8) * 2.1, 0)
		_bulb(point, Vector3.ONE * (0.06 + sin(t * PI) * 0.46), IVORY, 0)
	kit.glow = 0.0
	for side: int in [-1, 1]:
		var root := Vector3(side * 14, 0, -6.3)
		_bar(root, root + Vector3.UP * 3, 0.58, Color("57315d"))
		for i in 9:
			var crown := root + Vector3(rng.randf_range(-2.2, 2.2), rng.randf_range(3.2, 4.1), rng.randf_range(-1, 1))
			_bar(root + Vector3.UP * 2, crown, 0.16, Color("704568"))
			_bulb(crown, Vector3(1.3, 1.1, 1.15), Color("b580ea"))
			_bar(crown, crown - Vector3.UP * rng.randf_range(1.8, 3.2), 0.14, Color("d394f5"))


func _cave() -> void:
	_bulb(Vector3(0, 0, -17), Vector3(32, 8, 4), Color("252044"))
	if restored:
		var spores := PackedVector3Array()
		for i in 84:
			var p := map.position_at(map.length() * i / 84)
			spores.append(Vector3(p.x, 0.2, p.y))
		stage.motes(spores, 0.12, Color("89ffed"), 1.45, 0.2, 0.14)
	for i in 48:
		var a := TAU * i / 48.0
		var p := Vector3(cos(a) * 18, 0, sin(a) * 12)
		_bulb(p, Vector3(3.2, 5 if p.z < 0 else 1.6, 2.7), Color("373468"))
	for i in (18 if stage.low else 32):
		var a := TAU * i / (18 if stage.low else 32)
		var pos := Vector3(cos(a) * 15, 0, sin(a) * 9.2)
		if layout.path_distance(Vector2(pos.x, pos.z)) < 2.5 or layout.slot_distance(Vector2(pos.x, pos.z)) < 2.35:
			continue
		var h := rng.randf_range(1.8, 4.2) if pos.z < 0 else rng.randf_range(0.5, 1.35)
		var head := pos + Vector3(0.2, h, 0)
		var col := Color("fb68e9") if i % 2 else Color("4aeaeb")
		_bar(pos - Vector3.UP * 0.4, head, h * 0.13, Color("baa3fa"))
		kit.glow = 0.5 if restored else 0.26
		_bulb(head, Vector3(0.56, 0.24, 0.56) * h, col)
		for j in 6:
			_bulb(head + Vector3(cos(j * 1.047) * 0.36, 0.18, sin(j * 1.047) * 0.36) * h, Vector3.ONE * h * 0.066, IVORY, 0)
		kit.glow = 0.0
	for light: Vector2 in MapData.SPORE_LIGHTS:
		stage.glow_pool(light, 2.8, Color("74f8ed"))
		_ring(Vector3(light.x, 0.02, light.y), 2.4, 0.047, Color("a6ffed"))


func _lake() -> void:
	for side: int in [-1, 1]:
		_bank(Vector2(side * 10, -13.6), 5.4, -0.1, Color("637e91"), true)
		_bank(Vector2(side * 18.5, 7.6), 4.0, -0.1, Color("637e91"), true)
		for i in 8:
			var p := Vector3(side * (4 + i * 1.85), 0, -10)
			_bar(p - Vector3.UP, p + Vector3.UP * 1.3, 0.12, Color("a58189"))
			kit.glow = 0.76
			_bulb(p + Vector3.UP * 1.64, Vector3(0.28, 0.51, 0.28), Color("ffc0ab"))
			kit.glow = 0
	var arch := Vector3(0, 1.95, -9.2)
	_ring(arch, 2.5, 0.28, IVORY, PI / 2, PI)
	_ring(arch, 2.12, 0.075, GOLD, PI / 2, PI)
	for side: int in [-1, 1]:
		var base := arch + Vector3(side * 2.5, -2.35, 0)
		_bar(base, base + Vector3.UP * 2.4, 0.34, IVORY)
		_block(base, Vector3(1.5, 1.1, 1.5), Color("cca9e2"))
	# Gebrochene Reflexion in flachen Bändern.
	for i in (31 if restored else 17):
		var a := PI * i / 30
		_block(Vector3(cos(a) * 2.5, -0.27, -8.9 + sin(a) * 1.41), Vector3(0.6, 0.01, 0.06), Color("ae90c4"))
	for i in (48 if stage.low else 90):
		var p := Vector2(rng.randf_range(-18, 18), rng.randf_range(-10, 10))
		if layout.path_distance(p) < 1.9 or layout.slot_distance(p) < 1.65:
			continue
		var lily := Vector3(p.x, -0.27, p.y)
		kit.disc(lily, rng.randf_range(0.4, 1.02), 9, Color("458983"))
		if i % 3 == 0:
			kit.glow = 0.28 if restored else 0.08
			for j in 6:
				_bulb(lily + Vector3(0.2 * cos(j), 0.18, 0.2 * sin(j)), Vector3(0.17, 0.26, 0.16), Color("ff9cde"), 0)
			kit.glow = 0.0


func _amber() -> void:
	if restored:
		var drops := PackedVector3Array()
		for i in 38:
			drops.append(Vector3(-9.4 + i * 0.5, 4.65, layout.field.position.y - 3.6))
		stage.motes(drops, 0.24, Color("ffbf55"), 2, 0.15, 0.18)
	for x: int in [-12, 5, 13]:
		var p := Vector3(x, 0, -7.4)
		kit.glow = 0.52 if restored else 0.22
		kit.tube(PackedVector3Array([p, p + Vector3(0.38, 2.2, 0), p + Vector3(1, 4.4, 0)]), PackedFloat32Array([0.85, 1.48, 0.08]), 6, Color("ff991c"))
		kit.glow = 0
		for i in 6:
			var end := p + Vector3(3.6 * cos(i), 0.04, 2.9 * sin(i))
			kit.tube(PackedVector3Array([p + Vector3.UP * 2.3, p.lerp(end, 0.48) + Vector3.UP * 0.5, end]), PackedFloat32Array([0.43, 0.35, 0.04]), 6, Color("6b3522"))
	for i in range(1, layout.path.size()):
		var p := layout.path[i]
		var q := layout.path[i - 1]
		var offset := (p - q).orthogonal().normalized()
		for side: int in [-1, 1]:
			var a := p + offset * side
			var b := q + offset * side
			_bar(Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y), 0.13, Color("7a3928"))


func _summit() -> void:
	var pine := ValleyProps.pine(25, Color("b76b39"), Color("714253"))
	for i in 48:
		var z := rng.randf_range(-17.0, -9.0) if i < 32 else rng.randf_range(8.7, 16.0)
		var x := rng.randf_range(-23, 23)
		var p := Vector3(x, -9, z)
		var h := rng.randf_range(6.7, 13.7 if z < 0 else 6.9)
		var peak := p + Vector3(0.5, h, -0.44)
		var shoulder := p.lerp(peak, 0.78)
		kit.tube(PackedVector3Array([p, shoulder, peak]), PackedFloat32Array([4.3, 1.38, 0.15]), 6, Color("8c6571").lightened(rng.randf() * 0.24))
		kit.tube(PackedVector3Array([shoulder, peak]), PackedFloat32Array([1.4, 0.19]), 6, Color("f7dbca"))
		if i % 3 == 0:
			stage.puff(shoulder, Vector2(6.2, 2.0), Color("fff1d464"), 0.87, 0.3)
		for j in 3:
			_scatter(pine, Vector2(x + j - 1, z + 1.5), shoulder.y - 0.92, rng.randf_range(0.56, 1.26))
	for x in range(-13, 14, 3):
		var p := Vector2(x, -4)
		_plinth(p, 2.6, 11, Color("725360"), Color("a8865c"), 6, -0.34)
		if x % 2 == 0:
			var pole := Vector3(x, -0.45, -5.7)
			_bar(pole, pole + Vector3.UP * 3, 0.085, Color("74473c"))
			var tip := pole + Vector3.UP * 2.8
			kit.sway = 1.0
			kit.tri(tip, tip - Vector3.UP * 0.8, tip + Vector3(2.0 if restored else 1.4, -0.32, 0), Color("ff462c") if x % 4 else GOLD)
			kit.sway = 0


func _forge() -> void:
	for i in 18:
		var a := TAU * i / 18
		var p := Vector2(cos(a) * 16.8, sin(a) * 10.8)
		_plinth(p, 3, 5, Color("3c2334"), Color("563444"), 7, rng.randf_range(-1, 0.35))
	var base := Vector3(0, -2.1, -2.45)
	_bar(base, base + Vector3.UP * 2.4, 2.15, Color("462c38"), 12)
	for i in 3:
		_ring(base + Vector3.UP * (1.45 + i * 0.6), 2.12, 0.12, Color("b66537"))
	kit.glow = 0.86 if not restored else 0.22
	kit.disc(base + Vector3.UP * 2.45, 1.85, 18, Color("ff831c"))
	for j in 12:
		var a := TAU * j / 12
		var pos := base + Vector3(2.13 * cos(a), 1.86, 2.13 * sin(a))
		_bar(pos, pos - Vector3.UP * 1.3, 0.11, Color("ff752d"))
	kit.glow = 0
	stage.glow_pool(Vector2(0, -2), 6, Color("ff7722"))


func _sails() -> void:
	for x in [-1.0, 13.5, -13.5]:
		var z := 0.0 if x == -1 else -6.0
		_plinth(Vector2(x, z), 4, 6, Color("7478a1"), Color("8ac778"), 10, -0.32)
	for side: int in [-1, 1]:
		var pos := Vector3(side * 5, -0.1, -9)
		_bank(Vector2(side * 13, -6.8), 3.45, -0.25, Color("8ac778"))
		_plinth(Vector2(pos.x, pos.z), 1.75, 4.2, Color("8483b8"), Color("9bd593"))
		_bar(pos, pos + Vector3.UP * 4.0, 0.088, GOLD)
		for j in 3:
			var base := pos + Vector3.UP * (1.4 + j * 0.83)
			var tip := base + Vector3(side * (2.6 + j * 0.68), 2.4 if restored else 1.6, -0.6)
			_bar(base, tip, 0.05, GOLD)
			_bar(base + Vector3.UP * 0.76, tip, 0.062, IVORY)
			_bar(base + Vector3.UP * 0.52, tip, 0.12, IVORY)
			_bar(base + Vector3.UP * 0.25, tip, 0.12, Color("ffd889"))


func _observatory() -> void:
	if restored:
		_bar(Vector3(0, -0.16, -3), Vector3(0, -0.16, -10.6), 0.15, GOLD)
	var center := Vector3.ZERO
	for r in [4.1, 6.0, 8.5, 10.6]:
		_ring(center - Vector3.UP * 0.4, r, 0.12, GOLD)
	for j in 24:
		var dir := Vector3(cos(j * PI / 12), 0, sin(j * PI / 12))
		_bar(dir * 8.5 - Vector3.UP * 0.38, dir * 10.6 - Vector3.UP * 0.38, 0.07, GOLD)
	for spot in map.slots:
		_bar(Vector3(0, -0.43, 0), Vector3(spot.x, -0.43, spot.y), 0.17, Color("a2794c"))
	var pivot := Vector3(0, 1.65, -10.6)
	_plinth(Vector2(0, -10.6), 2.6, 8, Color("4a467a"), Color("7565bc"))
	_ring(pivot, 2.32, 0.12, GOLD, 0.58)
	_ring(pivot, 2.15, 0.14, GOLD, 1.45)
	kit.glow = 0.8
	_bulb(pivot, Vector3.ONE * 0.79, Color("ffce66"))


func _throne() -> void:
	_plinth(Vector2.ZERO, 4.42, 6, Color("b9a2c2"), IVORY, 16, -0.25)
	for i in 12:
		var a := TAU * i / 12
		_ring(Vector3(0, -0.2, 0), 5.2, 0.15, GOLD, 0, 0.41, a)
		var p := Vector3(5.2 * cos(a), -0.19, 5.2 * sin(a))
		_bar(p, p.normalized() * 4.1, 0.12, GOLD)
	var center := Vector3(0, 2, -6.5)
	for i in 8:
		_ring(center, 3.05, 0.27, GOLD, 1.45, PI / 4 if restored else 0.61, PI * i / 4)
	kit.glow = 0.56
	_ring(center, 2.48, 0.09, IVORY, 1.45)
	for x in [-0.5, 0.0, 0.5]:
		_bar(center + Vector3(x, -2.8, 0), center + Vector3(x, 4.6, 0), 0.14, Color("90fff1"))
	var sparks := PackedVector3Array()
	for i in 36:
		sparks.append(center + Vector3(rng.randf_range(-1.3, 1.3), rng.randf_range(-1.5, 5), 0))
	stage.motes(sparks, 0.25, Color("fff5bf"), 3, 1.3, 0.3)
