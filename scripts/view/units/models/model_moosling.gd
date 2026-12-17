class_name ModelMoosling
extends RefCounted
## Waldlinie: Moosling -> Mooswart -> Wurzelkoloss.
## Bleibt gleich: rundes Mooshaupt mit hellem Gesicht und der Blattspross, der zur Baumkrone wird.

const FACE := Color("e9e6ae")
const WOOD := Color("8a5f3d")
const BARK := Color("73492f")
const LEAF := Color("93d44f")
const CHEEK := Color("f08a7a")
const IRIS := Color("7fd36b")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _knirps(color)
		2: return _wart(color)
		_: return _koloss(color)


static func _sprout(bp: FigureBlueprint, parent: String, at: Vector3, size: float) -> void:
	var m := bp.part("sprout", parent, at, "sway")
	m.tube([Vector3.ZERO, Vector3(0.012, size * 0.5, 0), Vector3(-0.004, size * 0.95, 0.01)], [size * 0.1, size * 0.08, size * 0.07], WOOD)
	for side: float in [-1.0, 1.0]:
		m.leaf(Vector3(0, size * 0.92, 0), Vector3(side * size * 1.15, size * (1.3 if side > 0.0 else 1.12), 0.02), size * 0.42, LEAF, {"bend": Vector3(0, size * 0.18, 0), "flat": 0.82, "gloss": 0.3})


## Moosbüschel rund um Scheitel und Rücken.
static func _tufts(m: FigureMesh, center: Vector3, radii: Vector3, color: Color, size: float) -> void:
	var spots: Array = [[-75, 40], [-35, 62], [20, 68], [70, 45], [110, 30], [150, 52], [180, 15], [-145, 45], [-115, 20], [135, 2], [-160, 0], [0, 72], [180, 60]]
	for i in spots.size():
		var at := FigureParts.on_surface(center, radii, spots[i][0], spots[i][1], 0.9)
		var s := size * (0.8 + 0.35 * fmod(i * 0.618, 1.0))
		m.rock(at["pos"], Vector3(s, s * 0.75, s), color.darkened(0.12) if i % 2 == 0 else color.lightened(0.08), 11 + i, {"jitter": 0.2})


static func _face(bp: FigureBlueprint, parent: String, m: FigureMesh, center: Vector3, radii: Vector3, eye: float) -> void:
	# Helles Gesichtsfeld, damit die Augen aus der Kamera gut lesbar sind.
	m.ball(center + Vector3(0, -radii.y * 0.1, radii.z * 0.42), Vector3(radii.x * 0.82, radii.y * 0.7, radii.z * 0.64), FACE)
	var front := Vector3(radii.x * 0.9, radii.y * 0.86, radii.z * 1.07)
	FigureParts.eyes(bp, parent, center, front, eye, IRIS, 27.0, 5.0)
	FigureParts.cheeks(m, center, front, eye * 0.72, CHEEK, 49.0, -16.0)
	FigureParts.smile(bp, parent, center, front, eye * 1.2, -22.0)


static func _knirps(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.86
	bp.radius = 0.38
	bp.accent = color
	var radii := Vector3(0.34, 0.31, 0.31)
	var m := bp.part("head", "", Vector3(0, 0.38, 0), "head")
	m.ball(Vector3.ZERO, radii, color, {"bottom": color.darkened(0.22)})
	_tufts(m, Vector3.ZERO, radii, color, 0.11)
	_face(bp, "head", m, Vector3.ZERO, radii, 0.085)
	_sprout(bp, "head", Vector3(0, radii.y * 0.95, -0.02), 0.19)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var foot := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.15, 0.12, 0.04), side, 0.0 if side < 0.0 else PI)
		foot.ball(Vector3(side * 0.02, -0.055, 0.04), Vector3(0.11, 0.07, 0.13), WOOD)
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.3, 0.33, 0.04), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.09, -0.07, 0.04), Vector3(side * 0.12, -0.14, 0.07)], [0.06, 0.052, 0.055], color.darkened(0.1))
	HeroForest.moosling(bp, 1)
	return bp.finish()


static func _wart(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.3
	bp.radius = 0.5
	bp.accent = color
	var body := bp.part("body", "", Vector3(0, 0.47, -0.03), "")
	body.ball(Vector3.ZERO, Vector3(0.34, 0.33, 0.29), color.darkened(0.06), {"bottom": color.darkened(0.3)})
	body.ball(Vector3(0, -0.04, 0.17), Vector3(0.23, 0.22, 0.15), FACE.darkened(0.04))
	# Blattkragen
	for i in 11:
		var a := TAU * i / 11.0 + 0.3
		var base := Vector3(sin(a) * 0.2, 0.25, cos(a) * 0.17)
		var tip := Vector3(sin(a) * 0.47, 0.11 + 0.03 * (i % 3), cos(a) * 0.38)
		body.leaf(base, tip, 0.11, LEAF if i % 2 == 0 else color.lightened(0.1), {"bend": Vector3(0, 0.07, 0), "gloss": 0.2})
	# Pilze auf dem Rücken
	for p: Array in [[-0.22, 0.2, -0.25, 0.13], [0.17, 0.06, -0.31, 0.09]]:
		var at := Vector3(p[0], p[1], p[2])
		var top := at + Vector3(p[0] * 0.5, 0.16, -0.1)
		body.tube([at, top], [0.045, 0.038], Color("f1e6c8"))
		body.ball(top + Vector3(0, 0.02, 0), Vector3(p[3], p[3] * 0.62, p[3]), Color("e2653f"), {"gloss": 0.35, "bottom": Color("f1d9b8")})
		for d in 4:
			var spot := FigureParts.on_surface(top + Vector3(0, 0.02, 0), Vector3(p[3], p[3] * 0.62, p[3]), d * 90.0 + 30.0, 48.0, 0.97)
			body.ball(spot["pos"], Vector3(p[3] * 0.18, p[3] * 0.18, p[3] * 0.08), Color("fff3dc"), {"rot": spot["rot"], "seg": 8, "rings": 6})
	var radii := Vector3(0.34, 0.29, 0.3)
	var m := bp.part("head", "", Vector3(0, 0.87, 0.07), "head")
	m.ball(Vector3.ZERO, radii, color, {"bottom": color.darkened(0.18)})
	_tufts(m, Vector3.ZERO, radii, color, 0.12)
	_face(bp, "head", m, Vector3.ZERO, radii, 0.088)
	_sprout(bp, "head", Vector3(0, radii.y * 0.96, -0.02), 0.2)
	# Zweighörner
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var horn := bp.part("ear_" + n, "head", Vector3(side * 0.22, 0.18, -0.04), "ear", {"side": side})
		horn.tube([Vector3.ZERO, Vector3(side * 0.16, 0.14, -0.02), Vector3(side * 0.2, 0.3, -0.04)], [0.052, 0.038, 0.024], WOOD)
		horn.tube([Vector3(side * 0.13, 0.12, -0.02), Vector3(side * 0.28, 0.17, 0.0)], [0.028, 0.018], WOOD)
		horn.leaf(Vector3(side * 0.28, 0.17, 0), Vector3(side * 0.4, 0.22, 0.02), 0.06, LEAF)
		horn.leaf(Vector3(side * 0.2, 0.3, -0.04), Vector3(side * 0.24, 0.43, -0.03), 0.055, LEAF, {"up": Vector3.BACK})
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.34, 0.63, 0.04), "arm", {"side": side})
		arm.ball(Vector3.ZERO, Vector3(0.11, 0.1, 0.1), color.darkened(0.1))
		arm.tube([Vector3.ZERO, Vector3(side * 0.13, -0.16, 0.05), Vector3(side * 0.14, -0.32, 0.13)], [0.075, 0.065, 0.085], WOOD)
		for f in 3:
			arm.tube([Vector3(side * 0.14, -0.33, 0.13), Vector3(side * (0.1 + f * 0.055), -0.43, 0.19 - f * 0.02)], [0.038, 0.022], BARK, {"sides": 6})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.18, 0.24, 0.0), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(side * 0.03, -0.16, 0.03)], [0.11, 0.1], BARK)
		leg.ball(Vector3(side * 0.045, -0.18, 0.08), Vector3(0.13, 0.065, 0.16), WOOD)
	HeroForest.moosling(bp, 2)
	return bp.finish()


static func _koloss(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.85
	bp.radius = 0.78
	bp.accent = Color("d8ff7a")
	var body := bp.part("body", "", Vector3(0, 0.74, -0.04), "")
	body.rock(Vector3.ZERO, Vector3(0.46, 0.42, 0.36), BARK, 5, {"jitter": 0.09})
	body.ball(Vector3(0, -0.02, 0.2), Vector3(0.3, 0.3, 0.19), WOOD)
	# Leuchtende Lebensringe im Holz
	for r: Array in [[0.0, -0.06, 0.075], [-0.14, -0.22, 0.04], [0.15, -0.24, 0.032]]:
		body.ball(Vector3(r[0], r[1], 0.385 - absf(float(r[0])) * 0.35), Vector3(r[2], r[2], r[2] * 0.4), Color("e4ff7a"), {"glow": 1.0})
	# Moosschultern
	for side: float in [-1.0, 1.0]:
		body.rock(Vector3(side * 0.42, 0.25, -0.02), Vector3(0.27, 0.19, 0.26), color, 21 + int(side), {"jitter": 0.18})
		body.rock(Vector3(side * 0.55, 0.18, -0.07), Vector3(0.17, 0.13, 0.18), color.darkened(0.14), 31 + int(side), {"jitter": 0.2})
	body.rock(Vector3(0, 0.3, -0.22), Vector3(0.38, 0.24, 0.24), color.darkened(0.08), 41, {"jitter": 0.16})
	var radii := Vector3(0.31, 0.27, 0.27)
	var m := bp.part("head", "", Vector3(0, 1.22, 0.24), "head")
	m.ball(Vector3.ZERO, radii, color, {"bottom": color.darkened(0.15)})
	_tufts(m, Vector3.ZERO, radii, color, 0.105)
	_face(bp, "head", m, Vector3.ZERO, radii, 0.078)
	# Moosbart
	for i in 7:
		var x := (i - 3) * 0.062
		var long := 0.2 - absf(x) * 0.45
		m.leaf(Vector3(x, -0.17, 0.2 - absf(x) * 0.3), Vector3(x * 1.25, -0.2 - long, 0.25 - absf(x) * 0.3), 0.055, LEAF if i % 2 == 0 else color, {"up": Vector3.BACK})
	# Astgeweih
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var horn := bp.part("ear_" + n, "head", Vector3(side * 0.2, 0.17, -0.06), "ear", {"side": side})
		horn.tube([Vector3.ZERO, Vector3(side * 0.2, 0.17, 0), Vector3(side * 0.3, 0.38, -0.02), Vector3(side * 0.28, 0.54, -0.04)], [0.065, 0.048, 0.033, 0.018], WOOD)
		horn.tube([Vector3(side * 0.22, 0.2, 0), Vector3(side * 0.43, 0.25, 0.02), Vector3(side * 0.53, 0.36, 0.02)], [0.038, 0.025, 0.014], WOOD)
		horn.leaf(Vector3(side * 0.53, 0.36, 0.02), Vector3(side * 0.66, 0.42, 0.04), 0.07, LEAF)
		horn.leaf(Vector3(side * 0.28, 0.54, -0.04), Vector3(side * 0.3, 0.69, -0.02), 0.065, LEAF, {"up": Vector3.BACK})
		# Wurzelarme
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.52, 0.98, 0.0), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.2, -0.24, 0.04), Vector3(side * 0.2, -0.54, 0.16), Vector3(side * 0.19, -0.72, 0.22)], [0.14, 0.12, 0.17, 0.15], BARK)
		arm.tube([Vector3(side * 0.02, 0.06, -0.06), Vector3(side * 0.27, -0.26, 0.0), Vector3(side * 0.18, -0.5, 0.26)], [0.05, 0.045, 0.035], WOOD)
		for f in 3:
			arm.tube([Vector3(side * 0.19, -0.72, 0.22), Vector3(side * (0.07 + f * 0.11), -0.92, 0.33 - f * 0.05)], [0.07, 0.035], WOOD, {"sides": 7})
		arm.rock(Vector3(side * 0.17, -0.2, -0.02), Vector3(0.15, 0.11, 0.15), color, 51 + int(side), {"jitter": 0.2})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.25, 0.42, -0.04), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(side * 0.06, -0.2, 0.02), Vector3(side * 0.08, -0.36, 0.05)], [0.16, 0.14, 0.17], BARK)
		for f in 3:
			leg.tube([Vector3(side * 0.08, -0.34, 0.05), Vector3(side * (-0.02 + f * 0.11), -0.39, 0.24 - f * 0.03)], [0.09, 0.04], WOOD, {"sides": 7})
	# Baumkrone: der Spross von früher, ausgewachsen
	var crown := bp.part("sprout", "body", Vector3(0, 0.42, -0.3), "sway")
	crown.tube([Vector3.ZERO, Vector3(0.02, 0.3, -0.08), Vector3(-0.01, 0.55, -0.06)], [0.12, 0.09, 0.07], BARK)
	for p: Array in [[0.0, 0.76, -0.08, 0.3], [-0.31, 0.62, -0.05, 0.23], [0.32, 0.64, -0.04, 0.23], [-0.15, 0.89, -0.13, 0.19], [0.17, 0.91, -0.1, 0.18], [0.0, 0.6, -0.24, 0.22]]:
		var s: float = p[3]
		crown.rock(Vector3(p[0], p[1], p[2]), Vector3(s, s * 0.82, s), LEAF.lerp(color, fmod(s * 13.0, 1.0)), int(s * 1000.0), {"jitter": 0.14})
	for b: Array in [[-0.34, 0.77, 0.12], [0.11, 1.04, 0.05], [0.42, 0.72, 0.13], [-0.08, 0.74, 0.22], [0.24, 0.55, 0.17]]:
		var at := Vector3(b[0], b[1], b[2])
		for i in 5:
			var a := TAU * i / 5.0
			crown.ball(at + Vector3(cos(a), sin(a), 0) * 0.05, Vector3(0.042, 0.042, 0.022), Color("ffd7ea"), {"glow": 0.15, "seg": 8, "rings": 6})
		crown.ball(at + Vector3(0, 0, 0.02), Vector3.ONE * 0.032, Color("ffe35c"), {"glow": 1.0, "seg": 8, "rings": 6})
	var fireflies := bp.part("orbit", "", Vector3(0, 1.3, 0), "orbit")
	for i in 4:
		var a := TAU * i / 4.0
		fireflies.ball(Vector3(cos(a) * 0.82, sin(a * 2.0) * 0.28, sin(a) * 0.6), Vector3.ONE * 0.035, Color("eaff8a"), {"glow": 1.0, "seg": 8, "rings": 6})
	HeroForest.moosling(bp, 3)
	return bp.finish()
