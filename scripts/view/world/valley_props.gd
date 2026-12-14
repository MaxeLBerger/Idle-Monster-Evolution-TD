class_name ValleyProps
extends RefCounted
## Modellbaukasten des Tals: jede Funktion baut ein Mesh mit Eckfarben. Ursprung am Boden.

const BARK := Color("7d5639")
const BARK_DARK := Color("63432f")
const WOOD := Color("9a6b45")
const STONE := Color("b2aaa0")
const STONE_DARK := Color("8b8290")
const MOSS := Color("7fa64c")
const RUNE := Color("9ff0e4")

## Laubfarben als Paare oben/unten. Gedämpfter als die Monster.
const LEAVES := [
	[Color("9fc55a"), Color("4f8449")],
	[Color("7fb256"), Color("3f7350")],
	[Color("bcc95c"), Color("67914a")],
]
const BLOSSOM := [Color("f7cdd2"), Color("c98aa8")]


static func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


static func broadleaf(seed_value: int, leaves: Array, simple: bool = false) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	var lean := Vector3(rng.randf_range(-0.22, 0.22), 0.0, rng.randf_range(-0.15, 0.15))
	kit.tube(PackedVector3Array([Vector3(0, -0.2, 0), lean * 0.25 + Vector3(0, 0.55, 0), lean + Vector3(0, 1.45, 0)]),
			PackedFloat32Array([0.27, 0.16, 0.11]), 7, BARK, false)
	for i in 3:
		var a := TAU * i / 3.0 + rng.randf()
		var d := Vector3(cos(a), 0, sin(a))
		kit.tube(PackedVector3Array([d * 0.34 + Vector3(0, -0.08, 0), d * 0.1 + Vector3(0, 0.28, 0)]),
				PackedFloat32Array([0.05, 0.11]), 5, BARK_DARK, false)
	kit.sway = 0.55
	kit.sway_from = 1.0
	kit.sway_to = 3.2
	var crown := lean + Vector3(0, 2.05, 0)
	kit.blob(crown, Vector3(1.02, 0.86, 0.98), leaves[0], leaves[1], rng, 0.13, 1)
	for i in 5:
		var a := TAU * i / 5.0 + rng.randf_range(-0.4, 0.4)
		var at := crown + Vector3(cos(a) * 0.82, rng.randf_range(-0.38, 0.12), sin(a) * 0.78)
		var r := rng.randf_range(0.46, 0.64)
		kit.blob(at, Vector3(r, r * 0.82, r) * (1.08 if simple else 1.0), leaves[0], leaves[1], rng, 0.15, 0 if simple else 1)
	kit.blob(crown + Vector3(rng.randf_range(-0.2, 0.2), 0.72, 0.05), Vector3(0.66, 0.54, 0.66),
			MeshKit.shade(leaves[0], 1.08), leaves[0].lerp(leaves[1], 0.4), rng, 0.13, 0 if simple else 1)
	return kit.mesh()


static func pine(seed_value: int, green: Color, under: Color) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.tube(PackedVector3Array([Vector3(0, -0.2, 0), Vector3(0, 1.0, 0)]), PackedFloat32Array([0.2, 0.12]), 6, BARK_DARK, false)
	kit.sway = 0.4
	kit.sway_from = 0.9
	kit.sway_to = 3.6
	var y := 0.62
	var radius := 1.08
	for i in 5:
		# Nach oben heller und etwas wärmer.
		var color := green.lerp(MeshKit.shade(green, 1.35).lerp(Color("9cbd62"), 0.5), i * 0.14)
		kit.tier(Vector3(0, y, 0), radius, 0.94 - i * 0.04, 7, color, under, rng)
		y += 0.52 - i * 0.02
		radius *= 0.80
	return kit.mesh()


static func bush(seed_value: int, leaves: Array, berries: bool) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.sway = 0.35
	kit.sway_from = 0.1
	kit.sway_to = 0.9
	for i in 4:
		var a := TAU * i / 4.0 + rng.randf_range(-0.5, 0.5)
		var off := Vector3(cos(a), 0, sin(a)) * (0.34 if i > 0 else 0.0)
		var r := rng.randf_range(0.30, 0.46) if i > 0 else 0.52
		kit.blob(off + Vector3(0, r * 0.62, 0), Vector3(r, r * 0.86, r), leaves[0], leaves[1], rng, 0.14, 1)
	if berries:
		var color := Color("f2ead2") if seed_value % 2 == 0 else Color("e8a0a0")
		for i in 9:
			var a := rng.randf() * TAU
			var h := rng.randf_range(0.4, 0.8)
			var at := Vector3(cos(a) * 0.45, h, sin(a) * 0.45)
			kit.blob(at, Vector3.ONE * 0.06, color, color.darkened(0.15), rng, 0.1, 0)
	return kit.mesh()


static func rock(seed_value: int, mossy: bool) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.blob(Vector3(0, 0.3, 0), Vector3(0.72, 0.55, 0.62), Color("bcb4a7"), STONE_DARK, rng, 0.3, 1, 0.08)
	kit.blob(Vector3(0.55, 0.12, 0.28), Vector3(0.34, 0.28, 0.3), Color("b4ac9f"), STONE_DARK, rng, 0.28, 0, 0.05)
	if mossy:
		kit.blob(Vector3(-0.08, 0.68, -0.02), Vector3(0.46, 0.17, 0.42), Color("9dbd55"), MOSS.darkened(0.15), rng, 0.22, 1, 0.3)
	return kit.mesh()


## Hohe, gestufte Felsnadel für Schluchten und Wände.
static func crag(seed_value: int) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	var y := 0.0
	var radius := 1.0
	for i in 3:
		var h := rng.randf_range(0.75, 1.1) * (1.0 - i * 0.14)
		var at := Vector3(rng.randf_range(-0.2, 0.2), y + h * 0.45, rng.randf_range(-0.2, 0.2))
		kit.blob(at, Vector3(radius, h * 0.72, radius * rng.randf_range(0.8, 1.0)), Color("b9b0a6"), STONE_DARK, rng, 0.24, 1, 0.05)
		y += h * 0.82
		radius *= 0.74
	kit.blob(Vector3(0, y + 0.05, 0), Vector3(radius * 0.9, 0.16, radius * 0.9), Color("93b552"), MOSS.darkened(0.2), rng, 0.2, 1, 0.3)
	return kit.mesh()


static func stone(seed_value: int, color: Color) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.pebble(Vector3.ZERO, 0.5, 0.34, 6, color, rng)
	return kit.mesh()


static func grass_tuft(seed_value: int, low: Color, high: Color, tall: float) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.sway = 1.0
	kit.sway_from = 0.02
	kit.sway_to = tall
	for i in 7:
		var a := TAU * i / 7.0 + rng.randf_range(-0.5, 0.5)
		var d := Vector3(cos(a), 0, sin(a))
		var base := d * rng.randf_range(0.02, 0.14)
		var side := Vector3(-d.z, 0, d.x) * 0.038
		var tip := base + d * rng.randf_range(0.05, 0.2) * tall * 2.4 + Vector3(0, tall * rng.randf_range(0.65, 1.0), 0)
		_blade(kit, base - side, base + side, tip, low, high)
	return kit.mesh()


static func flower(seed_value: int, petals: Color) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.sway = 0.7
	kit.sway_from = 0.0
	kit.sway_to = 0.3
	for i in 3:
		var base := Vector3(rng.randf_range(-0.17, 0.17), 0, rng.randf_range(-0.17, 0.17))
		var top := base + Vector3(rng.randf_range(-0.04, 0.04), rng.randf_range(0.16, 0.3), rng.randf_range(-0.04, 0.04))
		_blade(kit, base - Vector3(0.016, 0, 0), base + Vector3(0.016, 0, 0), top, Color("4f8a3e"), Color("79a94a"))
		var turn := rng.randf() * TAU
		for k in 5:
			var a := turn + TAU * k / 5.0
			var b := a + TAU / 11.0
			var c := a - TAU / 11.0
			kit.tri(top, top + Vector3(cos(b) * 0.075, 0.03, sin(b) * 0.075), top + Vector3(cos(a) * 0.11, 0.035, sin(a) * 0.11), petals)
			kit.tri(top, top + Vector3(cos(a) * 0.11, 0.035, sin(a) * 0.11), top + Vector3(cos(c) * 0.075, 0.03, sin(c) * 0.075), petals)
		kit.disc(top + Vector3(0, 0.038, 0), 0.032, 6, Color("f2b53d"))
	# Zwei Blätter am Boden.
	for k in 3:
		var a := rng.randf() * TAU
		var d := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-d.z, 0, d.x) * 0.06
		kit.tri(Vector3.ZERO, d * 0.11 + side + Vector3(0, 0.05, 0), d * 0.24 + Vector3(0, 0.03, 0), Color("5c9646"))
		kit.tri(Vector3.ZERO, d * 0.24 + Vector3(0, 0.03, 0), d * 0.11 - side + Vector3(0, 0.05, 0), Color("548c42"))
	return kit.mesh()


static func mushrooms(seed_value: int) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	for i in 3:
		var at := Vector3(rng.randf_range(-0.25, 0.25), 0, rng.randf_range(-0.25, 0.25))
		var h := rng.randf_range(0.14, 0.34)
		var r := h * rng.randf_range(0.55, 0.75)
		kit.tube(PackedVector3Array([at, at + Vector3(0, h, 0)]), PackedFloat32Array([r * 0.34, r * 0.24]), 6, Color("efe3c8"), false)
		var cap := Color("d96a45") if seed_value % 2 == 0 else Color("c79a62")
		kit.tier(at + Vector3(0, h * 0.86, 0), r, r * 0.78, 6, cap, Color("e8d8b8"), rng, 0.06)
	return kit.mesh()


static func fern(seed_value: int) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.sway = 0.45
	kit.sway_from = 0.1
	kit.sway_to = 0.55
	for i in 7:
		var a := TAU * i / 7.0 + rng.randf_range(-0.3, 0.3)
		var d := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-d.z, 0, d.x)
		var length := rng.randf_range(0.5, 0.8)
		var prev := Vector3.ZERO
		for k in range(1, 5):
			var t := k / 4.0
			var next := d * length * t + Vector3(0, sin(t * PI * 0.82) * length * 0.62, 0)
			var w := 0.17 * (1.0 - t * 0.8)
			var mid := prev.lerp(next, 0.4)
			var color := Color("4c8a48").lerp(Color("8cba54"), t)
			kit.tri(prev, mid + side * w, next, color)
			kit.tri(prev, next, mid - side * w, MeshKit.shade(color, 0.88))
			prev = next
	return kit.mesh()


static func reeds(seed_value: int) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.sway = 0.8
	kit.sway_from = 0.1
	kit.sway_to = 0.9
	for i in 9:
		var base := Vector3(rng.randf_range(-0.24, 0.24), -0.1, rng.randf_range(-0.24, 0.24))
		var tip := base + Vector3(rng.randf_range(-0.16, 0.16), rng.randf_range(0.55, 1.0), rng.randf_range(-0.16, 0.16))
		var side := Vector3(0.028, 0, 0).rotated(Vector3.UP, rng.randf() * TAU)
		_blade(kit, base - side, base + side, tip, Color("547d3f"), Color("a9bd62"))
		if i % 3 == 0:
			kit.tube(PackedVector3Array([tip.lerp(base, 0.22), tip.lerp(base, 0.02)]), PackedFloat32Array([0.035, 0.028]), 5, Color("8a5a38"), true)
	return kit.mesh()


static func lily(seed_value: int) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	for i in 3:
		var at := Vector3(rng.randf_range(-0.4, 0.4), i * 0.003, rng.randf_range(-0.4, 0.4))
		var r := rng.randf_range(0.14, 0.24)
		var turn := rng.randf() * TAU
		for k in 8:
			var a := turn + TAU * k / 9.0
			var b := turn + TAU * (k + 1) / 9.0
			kit.tri(at, at + Vector3(cos(b), 0, sin(b)) * r, at + Vector3(cos(a), 0, sin(a)) * r, Color("6faa4e"))
		if i == 0:
			kit.tier(at + Vector3(0, 0.03, 0), 0.11, 0.1, 6, Color("fbe3e8"), Color("e9a9bd"), rng, -0.5)
	return kit.mesh()


## Verwitterte Säule, oben abgebrochen, mit Moos.
static func pillar(seed_value: int, height: float) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.box(Transform3D(Basis.IDENTITY, Vector3(0, 0.14, 0)), Vector3(1.0, 0.3, 1.0), STONE_DARK.lightened(0.12), rng, 0.04)
	var y := 0.28
	while y < height:
		var h := minf(rng.randf_range(0.42, 0.62), height - y + 0.2)
		var off := Vector3(rng.randf_range(-0.04, 0.04), 0, rng.randf_range(-0.04, 0.04))
		kit.tube(PackedVector3Array([off + Vector3(0, y, 0), off + Vector3(0, y + h - 0.025, 0)]),
				PackedFloat32Array([0.34, 0.33]), 8, MeshKit.shade(STONE, rng.randf_range(0.93, 1.08)), true, rng.randf() * 0.3)
		y += h
	kit.blob(Vector3(0.05, y, 0), Vector3(0.36, 0.14, 0.34), Color("9dbd55"), MOSS.darkened(0.2), rng, 0.3, 1, 0.3)
	return kit.mesh()


static func fallen_drum(seed_value: int) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.tube(PackedVector3Array([Vector3(-0.55, 0.24, 0), Vector3(0.45, 0.3, 0)]), PackedFloat32Array([0.33, 0.33]), 8, STONE, true)
	kit.disc(Vector3(-0.551, 0.24, 0), 0.0, 3, STONE)
	kit.blob(Vector3(-0.1, 0.56, 0), Vector3(0.4, 0.1, 0.25), Color("93b552"), MOSS.darkened(0.2), rng, 0.3, 1, 0.3)
	kit.box(Transform3D(Basis.from_euler(Vector3(0.3, 0.7, 0.1)), Vector3(0.85, 0.12, 0.35)), Vector3(0.45, 0.3, 0.38), STONE_DARK.lightened(0.15), rng, 0.05)
	return kit.mesh()


## Aufrechter Stein mit leuchtender Rune auf der Südseite.
static func rune_stone(seed_value: int, height: float) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	var w := height * 0.34
	kit.tube(PackedVector3Array([Vector3(0, -0.1, 0), Vector3(0, height * 0.55, 0), Vector3(0.04, height, 0)]),
			PackedFloat32Array([w, w * 0.92, w * 0.52]), 6, MeshKit.shade(STONE_DARK, 1.12), true, PI / 6.0)
	kit.blob(Vector3(0.04, height, 0), Vector3(w * 0.62, w * 0.3, w * 0.62), Color("93b552"), MOSS.darkened(0.2), rng, 0.3, 1, 0.3)
	# Die Rune: ein paar kurze Striche knapp vor der Vorderseite.
	kit.glow = 1.0
	var z := w * 0.9
	var mid := height * 0.55
	var u := height * 0.09
	for seg: Array in [[Vector2(0, -1.4), Vector2(0, 1.4)], [Vector2(0, 1.4), Vector2(0.8, 0.6)],
			[Vector2(0.8, 0.6), Vector2(0, 0)], [Vector2(0, -0.3), Vector2(-0.75, -1.0)]]:
		var a: Vector2 = seg[0] * u
		var b: Vector2 = seg[1] * u
		var side := (b - a).orthogonal().normalized() * u * 0.17
		kit.quad(Vector3(a.x - side.x, mid + a.y - side.y, z), Vector3(b.x - side.x, mid + b.y - side.y, z),
				Vector3(b.x + side.x, mid + b.y + side.y, z), Vector3(a.x + side.x, mid + a.y + side.y, z), RUNE)
	return kit.mesh()


## Schlanker Quellstein mit Rune und schwebendem Kristallsplitter.
static func obelisk(seed_value: int, height: float) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.box(Transform3D(Basis.IDENTITY, Vector3(0, 0.1, 0)), Vector3(0.62, 0.22, 0.62), Color("b4a9b0"), rng, 0.02)
	kit.tube(PackedVector3Array([Vector3(0, 0.18, 0), Vector3(0, height * 0.8, 0)]), PackedFloat32Array([0.27, 0.18]), 4,
			Color("d8ccb8"), false, PI / 4.0)
	kit.tube(PackedVector3Array([Vector3(0, height * 0.8, 0), Vector3(0, height, 0)]), PackedFloat32Array([0.22, 0.02]), 4,
			Color("c4b7c0"), false, PI / 4.0)
	kit.blob(Vector3(0.1, 0.22, 0.2), Vector3(0.24, 0.12, 0.18), Color("a3c255"), Color("6d9543"), rng, 0.3, 1, 0.3)
	kit.glow = 1.2
	var z := 0.19
	for i in 3:
		var y := height * (0.32 + i * 0.14)
		var lean := 1.0 if i % 2 == 0 else -1.0
		kit.box(Transform3D(Basis(Vector3.BACK, 0.6 * lean), Vector3(0, y, z - i * 0.012)), Vector3(0.045, 0.18, 0.04), RUNE)
		kit.box(Transform3D(Basis.IDENTITY, Vector3(0.06 * lean, y + 0.03, z - i * 0.012)), Vector3(0.045, 0.07, 0.04), RUNE)
	var top := Vector3(0, height + 0.32, 0)
	for i in 4:
		var a := TAU * i / 4.0
		var b := TAU * (i + 1) / 4.0
		var p := top + Vector3(cos(a), 0, sin(a)) * 0.11
		var q := top + Vector3(cos(b), 0, sin(b)) * 0.11
		kit.tri(p, top + Vector3(0, 0.2, 0), q, Color("b6fbf0"))
		kit.tri(q, top - Vector3(0, 0.14, 0), p, Color("7fdde0"))
	return kit.mesh()


static func lantern(seed_value: int) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.pebble(Vector3.ZERO, 0.34, 0.16, 6, STONE_DARK.lightened(0.15), rng)
	kit.tube(PackedVector3Array([Vector3(0, 0.12, 0), Vector3(0, 0.78, 0)]), PackedFloat32Array([0.12, 0.1]), 6, STONE, false)
	kit.box(Transform3D(Basis.IDENTITY, Vector3(0, 0.82, 0)), Vector3(0.42, 0.1, 0.42), STONE_DARK.lightened(0.2), rng, 0.02)
	kit.glow = 1.3
	kit.box(Transform3D(Basis.IDENTITY, Vector3(0, 1.01, 0)), Vector3(0.24, 0.26, 0.24), Color("ffd27a"))
	kit.glow = 0.0
	for x: float in [-0.15, 0.15]:
		for z: float in [-0.15, 0.15]:
			kit.box(Transform3D(Basis.IDENTITY, Vector3(x, 1.02, z)), Vector3(0.07, 0.3, 0.07), STONE)
	kit.tier(Vector3(0, 1.17, 0), 0.4, 0.3, 4, Color("7d7688"), Color("66606f"), rng, 0.05)
	return kit.mesh()


static func stump(seed_value: int) -> ArrayMesh:
	var rng := _rng(seed_value)
	var kit := MeshKit.new()
	kit.tube(PackedVector3Array([Vector3(0, -0.05, 0), Vector3(0, 0.34, 0)]), PackedFloat32Array([0.34, 0.27]), 8, BARK, false)
	kit.disc(Vector3(0, 0.34, 0), 0.27, 8, Color("d6ab74"), 0.0)
	kit.disc(Vector3(0, 0.343, 0), 0.14, 8, Color("c39258"), 0.0)
	for i in 4:
		var a := TAU * i / 4.0 + rng.randf()
		var d := Vector3(cos(a), 0, sin(a))
		kit.tube(PackedVector3Array([d * 0.55 + Vector3(0, -0.06, 0), d * 0.22 + Vector3(0, 0.14, 0)]),
				PackedFloat32Array([0.05, 0.1]), 5, BARK_DARK, false)
	return kit.mesh()


static func _blade(kit: MeshKit, left: Vector3, right: Vector3, tip: Vector3, low: Color, high: Color) -> void:
	var mid_l := left.lerp(tip, 0.55)
	var mid_r := right.lerp(tip, 0.55)
	mid_l = mid_l.lerp(mid_r, 0.18)
	mid_r = mid_r.lerp(mid_l, 0.18)
	var mid := low.lerp(high, 0.55)
	kit.tri(left, right, mid_r, low.lerp(mid, 0.4))
	kit.tri(left, mid_r, mid_l, mid)
	kit.tri(mid_l, mid_r, tip, high)
