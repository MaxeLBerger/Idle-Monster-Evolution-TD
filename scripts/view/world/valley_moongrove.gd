class_name ValleyMoongrove
extends RefCounted
## Beiwerk des Mondhains: Mondweiden, leuchtende Pilze, Glockenblumen und Kristalle, Mondstrahlen.
## Was leuchtet, wirft auch einen Schein auf den Boden.

const CYAN := Color("7ff5e0")
const BLUE := Color("8fc4ff")
const VIOLET := Color("c79bff")
const PINK := Color("ff9fd8")


static func build(stage: ValleyStage) -> void:
	_willows(stage)
	_mushrooms(stage)
	_bells(stage)
	_crystals(stage)
	_pond_blooms(stage)
	_moonbeams(stage)
	_landmark_glow(stage)


static func _willows(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var field := layout.field
	var meshes := [_willow(301, CYAN), _willow(302, BLUE), _willow(303, VIOLET)]
	var tints := [CYAN, BLUE, VIOLET]
	var spots := [
		Vector2(-0.34, -0.12), Vector2(-0.12, -0.2), Vector2(0.14, -0.16), Vector2(0.34, -0.1), Vector2(-0.56, 0.3), Vector2(0.56, 0.22),
		Vector2(-0.57, 0.72), Vector2(0.57, 0.7), Vector2(0.56, 1.02), Vector2(-0.55, 1.08),
	]
	var i := 0
	for spot: Vector2 in spots:
		# Angaben relativ zum Feld: x von der Mitte, y von oben (0) nach unten (1).
		var p := Vector2(field.get_center().x + spot.x * field.size.x, field.position.y + spot.y * field.size.y)
		var scale := rng.randf_range(0.95, 1.3)
		i += 1
		if layout.water_distance(p) < 1.8 or layout.path_distance(p) < 2.2 or layout.slot_distance(p) < 2.4 \
				or p.distance_to(layout.gate) < 4.0 or layout.height(p.x, p.y) < -0.8:
			continue
		if layout.hides_field(p, 3.4 * scale, 1.1 * scale):
			scale *= 0.66
		var kind := i % 3
		stage.plant(meshes[kind], p, scale, rng.randf() * TAU, stage.vary(0.05))
		stage.glow_pool(p, 3.6 * scale, (tints[kind] as Color) * 0.34)


## Silberner Stamm, dunkle Krone, daran hängende Schnüre mit leuchtenden Perlen.
static func _willow(seed_value: int, glow: Color) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var kit := MeshKit.new()
	var lean := Vector3(rng.randf_range(-0.35, 0.35), 0, rng.randf_range(-0.2, 0.2))
	kit.tube(PackedVector3Array([Vector3(0, -0.2, 0), lean * 0.3 + Vector3(0, 0.9, 0), lean + Vector3(0, 2.2, 0)]),
			PackedFloat32Array([0.3, 0.17, 0.1]), 7, Color("9a9cc0"), false)
	var crown := lean + Vector3(0, 2.55, 0)
	kit.sway = 0.3
	kit.sway_from = 1.4
	kit.sway_to = 3.2
	kit.blob(crown, Vector3(1.0, 0.62, 0.95), glow.lerp(Color("355a80"), 0.66), Color("1c2a52"), rng, 0.16, 1)
	for i in 4:
		var a := TAU * i / 4.0 + rng.randf()
		var r := rng.randf_range(0.45, 0.62)
		kit.blob(crown + Vector3(cos(a) * 0.8, -0.12, sin(a) * 0.75), Vector3(r, r * 0.66, r), glow.lerp(Color("355a80"), 0.7),
				Color("1c2a52"), rng, 0.18, 1)
	for i in 22:
		var a := TAU * i / 22.0 + rng.randf_range(-0.2, 0.2)
		var reach := rng.randf_range(0.75, 1.3)
		var top := crown + Vector3(cos(a) * reach, rng.randf_range(-0.25, 0.1), sin(a) * reach * 0.95)
		var low := top + Vector3(cos(a) * 0.14, -rng.randf_range(0.55, 1.25), sin(a) * 0.14)
		kit.sway = 0.6
		kit.sway_from = -100.0
		kit.sway_to = -99.0
		kit.tube(PackedVector3Array([top, top.lerp(low, 0.5), low]), PackedFloat32Array([0.016, 0.012, 0.008]), 3, glow.lerp(Color("2c4470"), 0.55),
				false)
		kit.glow = 0.62
		kit.blob(low, Vector3(0.055, 0.085, 0.055), glow, glow, rng, 0.05, 0)
		if i % 3 == 0:
			kit.blob(top.lerp(low, 0.5), Vector3.ONE * 0.04, glow, glow, rng, 0.05, 0)
		kit.glow = 0.0
	return kit.mesh()


static func _mushrooms(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var meshes := [_mushroom(310, CYAN), _mushroom(311, VIOLET), _mushroom(312, BLUE), _mushroom(313, PINK)]
	var tints := [CYAN, VIOLET, BLUE, PINK]
	var area := Rect2(layout.field.position - Vector2(7, 6), layout.field.size + Vector2(14, 10))
	var wanted := 30 if stage.low else 46
	var placed := PackedVector2Array()
	var tries := 0
	while placed.size() < wanted and tries < 2500:
		tries += 1
		var p := Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y))
		var inside := layout.map.bounds.has_point(p)
		if layout.path_distance(p) < 1.55 or layout.slot_distance(p) < 1.7 or layout.water_distance(p) < 1.15 \
				or p.distance_to(layout.spring) < layout.spring_radius + 1.2 or p.distance_to(layout.gate) < 2.6:
			continue
		if layout.height(p.x, p.y) < -0.6 or _crowded(placed, p, 2.2):
			continue
		# Im Feld nur kleine, ringsum dürfen sie groß werden.
		var scale := rng.randf_range(0.55, 0.8) if inside else rng.randf_range(1.3, 2.7)
		if not inside and layout.hides_field(p, 0.8 * scale, 0.5 * scale):
			scale *= 0.55
		placed.append(p)
		var kind := rng.randi() % 4
		stage.plant(meshes[kind], p, scale, rng.randf() * TAU)
		stage.glow_pool(p, 1.2 + 0.9 * scale, (tints[kind] as Color) * 0.42)


static func _crowded(placed: PackedVector2Array, p: Vector2, gap: float) -> bool:
	for other in placed:
		if other.distance_to(p) < gap:
			return true
	return false


static func _mushroom(seed_value: int, glow: Color) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var kit := MeshKit.new()
	for i in 4:
		var at := Vector3(rng.randf_range(-0.3, 0.3), 0, rng.randf_range(-0.3, 0.3))
		var h := rng.randf_range(0.18, 0.55) * (1.0 if i < 2 else 0.6)
		var r := h * rng.randf_range(0.5, 0.72)
		kit.glow = 0.12
		kit.tube(PackedVector3Array([at, at + Vector3(0.02, h, 0.0)]), PackedFloat32Array([r * 0.3, r * 0.2]), 6, Color("d8d4f0"), false)
		kit.glow = 0.55
		kit.tier(at + Vector3(0.02, h * 0.82, 0), r, r * 0.72, 7, glow.lerp(Color("4a4a9a"), 0.25), glow, rng, 0.14)
		kit.glow = 0.9
		for k in 3:
			var a := rng.randf() * TAU
			kit.blob(at + Vector3(cos(a) * r * 0.45, h * 0.82 + r * 0.44, sin(a) * r * 0.45), Vector3.ONE * r * 0.11, Color.WHITE, glow, rng, 0.05, 0)
		kit.glow = 0.0
	return kit.mesh()


static func _bells(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var meshes := [_bell(320, BLUE), _bell(321, CYAN), _bell(322, PINK)]
	var area := Rect2(layout.field.position - Vector2(6, 5), layout.field.size + Vector2(12, 9))
	var clusters := 20 if stage.low else 32
	var done := 0
	var tries := 0
	while done < clusters and tries < 2000:
		tries += 1
		var c := Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y))
		if layout.noise(c.x + 50.0, c.y, 0.21) < -0.05:
			continue
		var inside := layout.map.bounds.has_point(c)
		var kind := rng.randi() % 3
		var any := false
		for i in (2 if inside else 4):
			var p := c + Vector2(rng.randf_range(-0.7, 0.7), rng.randf_range(-0.5, 0.5))
			if layout.path_distance(p) < 1.4 or layout.slot_distance(p) < 1.55 or layout.water_distance(p) < 1.15 \
					or layout.height(p.x, p.y) < -0.6 or p.distance_to(layout.spring) < layout.spring_radius + 0.9:
				continue
			any = true
			stage.plant(meshes[kind], p, rng.randf_range(0.55, 0.75) if inside else rng.randf_range(0.8, 1.35), rng.randf() * TAU)
		if any:
			done += 1


## Gebogener Stiel mit hängender Leuchtglocke.
static func _bell(seed_value: int, glow: Color) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var kit := MeshKit.new()
	kit.sway = 0.6
	kit.sway_from = 0.0
	kit.sway_to = 0.5
	for i in 3:
		var base := Vector3(rng.randf_range(-0.16, 0.16), 0, rng.randf_range(-0.16, 0.16))
		var a := rng.randf() * TAU
		var out := Vector3(cos(a), 0, sin(a))
		var h := rng.randf_range(0.28, 0.5)
		var bend := base + Vector3(0, h, 0) + out * 0.04
		var tip := bend + out * 0.14 + Vector3(0, -0.04, 0)
		kit.tube(PackedVector3Array([base, bend, tip]), PackedFloat32Array([0.014, 0.01, 0.007]), 3, Color("3f7a78"), false)
		kit.glow = 0.95
		kit.tier(tip + Vector3(0, -0.11, 0), 0.075, 0.11, 6, glow.lerp(Color.WHITE, 0.2), glow, rng, 0.25)
		kit.glow = 0.0
		var side := Vector3(-out.z, 0, out.x) * 0.05
		kit.tri(base, base + out * 0.12 + side + Vector3(0, 0.07, 0), base + out * 0.26 + Vector3(0, 0.04, 0), Color("2f6a6c"))
		kit.tri(base, base + out * 0.26 + Vector3(0, 0.04, 0), base + out * 0.12 - side + Vector3(0, 0.07, 0), Color("2a5c66"))
	return kit.mesh()


static func _crystals(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var meshes := [_crystal(330, CYAN), _crystal(331, VIOLET)]
	var tints := [CYAN, VIOLET]
	var area := Rect2(layout.field.position - Vector2(5, 6), layout.field.size + Vector2(10, 8))
	var placed := PackedVector2Array()
	var tries := 0
	while placed.size() < 12 and tries < 1500:
		tries += 1
		var p := Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y))
		if layout.map.bounds.grow(0.5).has_point(p) or layout.path_distance(p) < 2.0 or layout.water_distance(p) < 1.2 \
				or p.distance_to(layout.gate) < 3.0 or _crowded(placed, p, 4.5):
			continue
		var scale := rng.randf_range(0.7, 1.4)
		if layout.height(p.x, p.y) < -0.6 or layout.hides_field(p, 1.3 * scale, 0.5 * scale):
			continue
		placed.append(p)
		var kind := placed.size() % 2
		stage.plant(meshes[kind], p, scale, rng.randf() * TAU, Color.WHITE, null, true, -0.1)
		stage.glow_pool(p, 2.4 * scale, (tints[kind] as Color) * 0.36)


static func _crystal(seed_value: int, glow: Color) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var kit := MeshKit.new()
	kit.blob(Vector3(0, 0.08, 0), Vector3(0.5, 0.2, 0.45), Color("6a68a0"), Color("39386a"), rng, 0.3, 1, 0.1)
	for i in 5:
		var a := TAU * i / 5.0 + rng.randf()
		var lean := 0.0 if i == 0 else rng.randf_range(0.25, 0.55)
		var axis := Vector3(cos(a) * lean, 1.0, sin(a) * lean).normalized()
		var base := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 0 else 0.22)
		var length := rng.randf_range(0.9, 1.3) if i == 0 else rng.randf_range(0.4, 0.75)
		var radius := length * 0.13
		kit.glow = 0.38
		kit.tube(PackedVector3Array([base, base + axis * length * 0.74]), PackedFloat32Array([radius * 0.8, radius]), 5,
				glow.lerp(Color("5a62c0"), 0.3), false)
		kit.glow = 0.55
		kit.tube(PackedVector3Array([base + axis * length * 0.74, base + axis * length]), PackedFloat32Array([radius, 0.008]), 5,
				glow.lerp(Color.WHITE, 0.25), false)
		kit.glow = 0.0
	return kit.mesh()


## Leuchtende Seerosen auf Mondteich und Bach.
static func _pond_blooms(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var bloom := _lotus(340)
	var feet := layout.side_falls.duplicate()
	feet.append(layout.fall_foot)
	for foot in feet:
		var pool := foot + Vector2(0, 0.7)
		for i in 4:
			var a := rng.randf_range(0.1, PI - 0.1)
			var p := pool + Vector2(cos(a), sin(a)) * rng.randf_range(0.6, 1.35)
			stage.place(bloom, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.2)),
					Vector3(p.x, ValleyLayout.WATER_Y + 0.03, p.y)), Color.WHITE, null, false)
		stage.glow_pool(pool, 3.6, Color("5f8cff") * 0.3)


static func _lotus(seed_value: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var kit := MeshKit.new()
	kit.disc(Vector3.ZERO, 0.26, 9, Color("2f7a78"))
	kit.glow = 0.7
	kit.tier(Vector3(0, 0.03, 0), 0.15, 0.11, 7, Color("e8f4ff"), Color("9fd4ff"), rng, -0.55)
	kit.tier(Vector3(0, 0.07, 0), 0.08, 0.09, 6, Color("fff0c8"), Color("e8c8ff"), rng, -0.5)
	return kit.mesh()


## Schräge Bündel Mondlicht zwischen den Bäumen.
static func _moonbeams(stage: ValleyStage) -> void:
	var layout := stage.layout
	var field := layout.field
	var mat := stage.material("beam", {"tint": Color("a9c4ff"), "strength": 0.1})
	for spot: Array in [[Vector2(-0.3, -0.05), 1.3], [Vector2(0.06, -0.12), 0.8], [Vector2(0.4, 0.04), 1.6], [Vector2(-0.52, 0.55), 1.0]]:
		var rel: Vector2 = spot[0]
		var wide: float = spot[1]
		var p := Vector2(field.get_center().x + rel.x * field.size.x, field.position.y + rel.y * field.size.y)
		var beam := CylinderMesh.new()
		beam.top_radius = wide * 0.45
		beam.bottom_radius = wide
		beam.height = 11.0
		beam.radial_segments = 14
		beam.cap_top = false
		beam.cap_bottom = false
		var basis := Basis(Vector3.BACK, -0.42)
		stage.add(beam, mat, Transform3D(basis, Vector3(p.x, 0.0, p.y) + basis * Vector3(0, 5.2, 0)), false)


## Quelle, Tor und Laternen färben den Boden.
static func _landmark_glow(stage: ValleyStage) -> void:
	var layout := stage.layout
	stage.glow_pool(layout.spring, 5.5, Color("3fe8d8") * 0.34)
	stage.glow_pool(layout.gate, 4.5, Color("8a6cff") * 0.36)
