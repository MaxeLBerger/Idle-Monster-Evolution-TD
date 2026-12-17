class_name ModelTroepfling
extends RefCounted
## Wasserlinie: Tröpfling -> Bachmolch -> Quellwächter.
## Bleibt gleich: heller Bauch, Flossen mit hellen Spitzen und der Tropfen auf der Stirn.

const BELLY := Color("dcf7ff")
const DEEP := Color("2474b8")
const FIN := Color("2fc4bd")
const TIP := Color("a6fff0")
const IRIS := Color("46d8ff")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _tropfen(color)
		2: return _molch(color)
		_: return _waechter(color)


static func _fin(m: FigureMesh, base: Vector3, tip: Vector3, width: float, up: Vector3 = Vector3.BACK) -> void:
	m.leaf(base, tip, width, FIN, {"up": up, "gloss": 0.6, "end": TIP, "profile": [0.45, 0.95, 1.0, 0.65, 0.08]})


static func _droplet(m: FigureMesh, at: Vector3, size: float) -> void:
	m.ball(at, Vector3(size, size, size), TIP, {"top_point": 0.9, "glow": 0.5, "gloss": 0.9, "seg": 12, "rings": 10})
	m.ball(at + Vector3(size * 0.35, size * 0.25, size * 0.85), Vector3.ONE * size * 0.24, Color.WHITE, {"glow": 0.7, "seg": 8, "rings": 6})


static func _tropfen(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.88
	bp.radius = 0.37
	bp.accent = TIP
	var radii := Vector3(0.33, 0.3, 0.3)
	var m := bp.part("head", "", Vector3(0, 0.36, 0), "head")
	m.ball(Vector3.ZERO, radii, color, {"top_point": 0.62, "gloss": 0.75, "bottom": DEEP.lerp(color, 0.4)})
	m.ball(Vector3(0, -0.11, 0.16), Vector3(0.23, 0.17, 0.17), BELLY, {"gloss": 0.5})
	m.ball(Vector3(-0.14, 0.22, 0.19), Vector3(0.035, 0.065, 0.02), Color.WHITE, {"rot": Vector3(-28, -30, 30), "glow": 0.6, "seg": 10, "rings": 8})
	FigureParts.eyes(bp, "head", Vector3.ZERO, radii, 0.088, IRIS, 28.0, 5.0)
	FigureParts.cheeks(m, Vector3.ZERO, radii, 0.052, Color("ff9ec0"), 52.0, -13.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, radii, 0.11, -18.0)
	var drop := bp.part("tip", "head", Vector3(0, 0.46, 0), "float")
	_droplet(drop, Vector3(0, 0.04, 0), 0.055)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.29, 0.3, 0.02), "arm", {"side": side})
		_fin(arm, Vector3.ZERO, Vector3(side * 0.2, -0.08, 0.04), 0.1)
		var foot := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.14, 0.11, 0.06), side, 0.0 if side < 0.0 else PI)
		foot.ball(Vector3(side * 0.02, -0.06, 0.06), Vector3(0.11, 0.05, 0.13), DEEP, {"gloss": 0.6})
	var tail := bp.part("tail", "", Vector3(0, 0.24, -0.27), "tail")
	_fin(tail, Vector3.ZERO, Vector3(0, 0.12, -0.24), 0.11, Vector3.RIGHT)
	HeroWater.troepfling(bp, 1)
	return bp.finish()


## Kiemenfächer an den Kopfseiten.
static func _gills(bp: FigureBlueprint, radii: Vector3, size: float) -> void:
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var g := bp.part("ear_" + n, "head", Vector3(side * radii.x * 0.84, 0.02, -radii.z * 0.12), "ear", {"side": side})
		_fin(g, Vector3.ZERO, Vector3(side * size * 0.82, size * 0.85, -size * 0.18), size * 0.24)
		_fin(g, Vector3.ZERO, Vector3(side * size * 1.18, size * 0.22, -size * 0.14), size * 0.24)
		_fin(g, Vector3.ZERO, Vector3(side * size * 0.95, -size * 0.38, -size * 0.1), size * 0.2)


static func _wide_face(bp: FigureBlueprint, m: FigureMesh, radii: Vector3, color: Color, eye: float) -> void:
	m.ball(Vector3.ZERO, radii, color, {"gloss": 0.7})
	m.ball(Vector3(0, -radii.y * 0.34, radii.z * 0.34), Vector3(radii.x * 0.78, radii.y * 0.6, radii.z * 0.72), BELLY, {"gloss": 0.5})
	var front := Vector3(radii.x * 0.93, radii.y * 0.95, radii.z * 1.07)
	FigureParts.eyes(bp, "head", Vector3.ZERO, front, eye, IRIS, 32.0, 14.0)
	FigureParts.cheeks(m, Vector3.ZERO, front, eye * 0.66, Color("ff9ec0"), 52.0, -12.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, front, radii.x * 0.52, -17.0)


static func _molch(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.25
	bp.radius = 0.52
	bp.accent = TIP
	var body := bp.part("body", "", Vector3(0, 0.44, -0.05), "")
	body.ball(Vector3.ZERO, Vector3(0.25, 0.31, 0.24), color, {"gloss": 0.6, "bottom": DEEP.lerp(color, 0.35)})
	body.ball(Vector3(0, -0.03, 0.13), Vector3(0.18, 0.25, 0.14), BELLY, {"gloss": 0.4})
	for i in 3:
		_fin(body, Vector3(0, 0.2 - i * 0.14, -0.2 - i * 0.01), Vector3(0, 0.25 - i * 0.14, -0.42 - i * 0.02), 0.08, Vector3.RIGHT)
	var radii := Vector3(0.39, 0.26, 0.3)
	var m := bp.part("head", "", Vector3(0, 0.89, 0.07), "head")
	_wide_face(bp, m, radii, color, 0.087)
	for s: Array in [[-0.17, 0.19, -0.07], [0.2, 0.16, -0.12], [0.03, 0.235, -0.14]]:
		m.ball(Vector3(s[0], s[1], s[2]), Vector3(0.055, 0.035, 0.055), DEEP, {"gloss": 0.7, "seg": 10, "rings": 8})
	_gills(bp, radii, 0.25)
	var drop := bp.part("tip", "head", Vector3(0, 0.34, 0.02), "float")
	_droplet(drop, Vector3(0, 0.05, 0), 0.065)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.23, 0.58, 0.05), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.14, -0.11, 0.09), Vector3(side * 0.16, -0.2, 0.16)], [0.075, 0.06, 0.055], color, {"gloss": 0.6})
		for f in 3:
			arm.ball(Vector3(side * (0.11 + f * 0.05), -0.23, 0.2 - f * 0.015), Vector3.ONE * 0.034, TIP, {"gloss": 0.6, "seg": 8, "rings": 6})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.18, 0.22, 0.0), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(side * 0.05, -0.15, 0.06)], [0.11, 0.075], color, {"gloss": 0.6})
		leg.ball(Vector3(side * 0.07, -0.17, 0.12), Vector3(0.12, 0.048, 0.15), DEEP, {"gloss": 0.6})
	var tail := bp.part("tail", "", Vector3(0, 0.3, -0.22), "tail")
	tail.tube([Vector3.ZERO, Vector3(0.12, -0.14, -0.26), Vector3(0.36, -0.12, -0.32), Vector3(0.55, 0.08, -0.24), Vector3(0.6, 0.32, -0.16)], [0.17, 0.13, 0.095, 0.065, 0.035], color, {"end": FIN, "gloss": 0.6})
	_fin(tail, Vector3(0.58, 0.28, -0.17), Vector3(0.66, 0.6, -0.1), 0.12)
	_fin(tail, Vector3(0.24, -0.05, -0.32), Vector3(0.38, 0.22, -0.4), 0.09)
	HeroWater.troepfling(bp, 2)
	return bp.finish()


static func _waechter(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.85
	bp.radius = 0.74
	bp.accent = TIP
	# Eingerollter Leib am Boden, aus dem sich der Wächter erhebt
	var coil := bp.part("coil", "", Vector3(0, 0, -0.08), "")
	var spiral: Array = []
	var thick: Array = []
	for i in 17:
		var t := i / 16.0
		var a := t * TAU * 1.42 + PI * 0.65
		var r := lerpf(0.58, 0.14, t)
		spiral.append(Vector3(sin(a) * r, lerpf(0.09, 0.38, t * t), cos(a) * r * 0.86))
		thick.append(lerpf(0.07, 0.25, minf(t * 1.5, 1.0)))
	coil.tube(spiral, thick, color, {"sides": 12, "gloss": 0.6, "steps": 2})
	_fin(coil, spiral[0], spiral[0] + Vector3(0.28, 0.32, 0.06), 0.14)
	var body := bp.part("body", "", Vector3(0, 0.42, -0.02), "")
	body.tube([Vector3(0, -0.08, -0.1), Vector3(0, 0.22, -0.16), Vector3(0, 0.55, -0.06), Vector3(0, 0.82, 0.08)], [0.29, 0.26, 0.21, 0.18], color, {"sides": 14, "gloss": 0.65})
	for i in 5:
		var y := 0.02 + i * 0.15
		var z := 0.12 - 0.09 * sin(i * 0.8) + (0.04 if i > 3 else 0.0)
		body.ball(Vector3(0, y, z), Vector3(0.19 - i * 0.017, 0.085, 0.085), BELLY, {"gloss": 0.55})
	body.crystal(Vector3(0, 0.5, 0.13), Vector3(0, 0.64, 0.22), 0.07, Color("7afcff"), {"glow": 1.0})
	for i in 4:
		_fin(body, Vector3(0, 0.62 - i * 0.18, -0.24), Vector3(0, 0.78 - i * 0.18, -0.54), 0.12, Vector3.RIGHT)
	# Flossenschwingen
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.2, 0.55, -0.16), "wing", {"side": side})
		for f: Array in [[0.82, 0.55, 0.17], [0.95, 0.19, 0.15], [0.74, -0.14, 0.13]]:
			var tip := Vector3(side * float(f[0]), float(f[1]), -0.14)
			wing.tube([Vector3.ZERO, tip * 0.55 + Vector3(0, 0.1, 0), tip], [0.045, 0.028, 0.012], DEEP, {"gloss": 0.7})
			_fin(wing, Vector3(0, -0.02, -0.02), tip * 0.96 + Vector3(0, -0.05, -0.02), f[2])
		var arm := bp.part("arm_" + n, "body", Vector3(side * 0.22, 0.48, 0.02), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.18, -0.12, 0.12), Vector3(side * 0.17, -0.19, 0.28)], [0.09, 0.07, 0.065], color, {"gloss": 0.6})
		arm.ball(Vector3(side * 0.17, -0.2, 0.33), Vector3.ONE * 0.075, TIP, {"glow": 0.4, "gloss": 0.9})
	var radii := Vector3(0.35, 0.26, 0.29)
	var m := bp.part("head", "", Vector3(0, 1.4, 0.16), "head")
	_wide_face(bp, m, radii, color, 0.08)
	_gills(bp, radii, 0.32)
	# Kristallkrone
	for c: Array in [[0.0, 0.44, 0.075], [-0.15, 0.34, 0.058], [0.15, 0.34, 0.058], [-0.26, 0.23, 0.045], [0.26, 0.23, 0.045]]:
		var x: float = c[0]
		var base := Vector3(x, radii.y * 0.82 - absf(x) * 0.28, -0.04)
		m.crystal(base, base + Vector3(x * 0.5, c[1] * 0.72, -0.05), c[2], Color("8ff4ff"), {"glow": 0.55})
	var drop := bp.part("tip", "head", Vector3(0, 0.19, radii.z * 0.92), "float")
	_droplet(drop, Vector3(0, 0.02, 0), 0.048)
	var orbit := bp.part("orbit", "", Vector3(0, 0.95, 0), "orbit")
	for i in 5:
		var a := TAU * i / 5.0
		var at := Vector3(cos(a) * 0.82, sin(a * 2.0) * 0.22, sin(a) * 0.66)
		_droplet(orbit, at, 0.06 + 0.015 * (i % 2))
	HeroWater.troepfling(bp, 3)
	return bp.finish()
