class_name ModelPilzling
extends RefCounted
## Waldlinie (Selten): Pilzling -> Sporenwicht -> Myzelkönig.
## Bleibt gleich: pummeliger heller Pilzstiel mit Kulleraugen unter dem getupften Schirmhut.

const STEM := Color("fff3dc")
const GILL := Color("f2d5ad")
const SPOT := Color("fffaf0")
const SPORE := Color("a8ff9e")
const MOSS := Color("6ebc4f")
const IRIS := Color("ffb340")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _pilz(color)
		2: return _wicht(color)
		_: return _koenig(color)


## Gewölbter Pilzhut mit hellen Tupfen und weicher Unterseite.
static func _cap(m: FigureMesh, at: Vector3, wide: float, tall: float, color: Color, glow_spots: bool = false) -> void:
	m.ball(at, Vector3(wide, tall, wide * 0.96), color, {"top_point": 0.22, "gloss": 0.35, "bottom": color.darkened(0.22)})
	m.ball(at + Vector3(0, -tall * 0.34, 0), Vector3(wide * 0.88, tall * 0.38, wide * 0.84), GILL)
	var rings: Array = [[0.0, 74.0, 0.22], [-55.0, 40.0, 0.19], [55.0, 42.0, 0.19], [-125.0, 36.0, 0.17],
			[125.0, 38.0, 0.17], [180.0, 44.0, 0.2], [0.0, 28.0, 0.15]]
	for r: Array in rings:
		var spot := FigureParts.on_surface(at, Vector3(wide, tall, wide * 0.96), float(r[0]), float(r[1]), 0.985)
		var s := wide * float(r[2])
		var col := SPORE if glow_spots and float(r[1]) < 35.0 else SPOT
		m.ball(spot["pos"], Vector3(s, s * 0.85, s * 0.32), col, {"rot": spot["rot"], "glow": 0.55 if col == SPORE else 0.08, "seg": 10, "rings": 8})


static func _face(bp: FigureBlueprint, m: FigureMesh, radii: Vector3, eye: float) -> void:
	var front := Vector3(radii.x * 0.95, radii.y * 0.92, radii.z * 1.06)
	FigureParts.eyes(bp, "head", Vector3.ZERO, front, eye, IRIS, 26.0, 3.0)
	FigureParts.cheeks(m, Vector3.ZERO, front, eye * 0.72, Color("ff8c82"), 48.0, -14.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, front, eye * 1.15, -20.0)


static func _pilz(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.85
	bp.radius = 0.4
	bp.accent = SPORE
	var radii := Vector3(0.24, 0.24, 0.23)
	var head := bp.part("head", "", Vector3(0, 0.3, 0.02), "head")
	head.ball(Vector3.ZERO, radii, STEM, {"bottom": STEM.darkened(0.14)})
	_face(bp, head, radii, 0.078)
	var cap := bp.part("cap", "head", Vector3(0, 0.3, -0.02), "sway", {"rot": Vector3(-8, 0, 0)})
	_cap(cap, Vector3.ZERO, 0.4, 0.23, color)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.22, 0.28, 0.04), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.1, -0.08, 0.05)], [0.058, 0.052], STEM.darkened(0.06))
		var foot := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.11, 0.1, 0.03), side, 0.0 if side < 0.0 else PI)
		foot.ball(Vector3(side * 0.02, -0.05, 0.03), Vector3(0.095, 0.06, 0.115), MOSS.darkened(0.15))
	HeroForest.pilzling(bp, 1)
	return bp.finish()


static func _wicht(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.28
	bp.radius = 0.52
	bp.accent = SPORE
	var body := bp.part("body", "", Vector3(0, 0.36, -0.02), "")
	body.ball(Vector3.ZERO, Vector3(0.26, 0.26, 0.24), STEM.darkened(0.05), {"bottom": STEM.darkened(0.2)})
	# Mooskragen mit kleinen Seitenpilzen
	for i in 10:
		var a := TAU * i / 10.0 + 0.2
		body.leaf(Vector3(sin(a) * 0.18, 0.18, cos(a) * 0.16), Vector3(sin(a) * 0.38, 0.06, cos(a) * 0.34), 0.09,
				MOSS if i % 2 == 0 else MOSS.lightened(0.14), {"bend": Vector3(0, 0.05, 0)})
	for side: float in [-1.0, 1.0]:
		var base := Vector3(side * 0.26, 0.14, -0.12)
		body.tube([base, base + Vector3(side * 0.07, 0.12, -0.03)], [0.038, 0.03], STEM)
		_cap(body, base + Vector3(side * 0.08, 0.15, -0.03), 0.11, 0.07, color.lightened(0.06))
	var radii := Vector3(0.26, 0.24, 0.25)
	var head := bp.part("head", "", Vector3(0, 0.72, 0.04), "head")
	head.ball(Vector3.ZERO, radii, STEM)
	_face(bp, head, radii, 0.08)
	var cap := bp.part("cap", "head", Vector3(0, 0.34, -0.04), "sway", {"rot": Vector3(-11, 0, 0)})
	_cap(cap, Vector3.ZERO, 0.5, 0.27, color, true)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.25, 0.5, 0.04), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.14, -0.12, 0.08), Vector3(side * 0.16, -0.2, 0.15)], [0.068, 0.058, 0.052], STEM)
		arm.ball(Vector3(side * 0.17, -0.22, 0.18), Vector3.ONE * 0.065, SPORE, {"glow": 0.9})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.14, 0.18, 0.01), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(side * 0.02, -0.11, 0.02)], [0.095, 0.085], STEM.darkened(0.14))
		leg.ball(Vector3(side * 0.03, -0.13, 0.05), Vector3(0.11, 0.058, 0.135), MOSS.darkened(0.2))
	HeroForest.pilzling(bp, 2)
	return bp.finish()


static func _koenig(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.86
	bp.radius = 0.76
	bp.accent = SPORE
	var body := bp.part("body", "", Vector3(0, 0.58, -0.03), "")
	body.ball(Vector3.ZERO, Vector3(0.36, 0.38, 0.33), STEM.darkened(0.06), {"bottom": Color("8a6a4f")})
	# Königsmantel aus Moos, Blattkragen und Leuchtpilzen
	for i in 12:
		var a := TAU * i / 12.0
		var dir := Vector3(sin(a), 0, cos(a))
		body.leaf(dir * 0.22 + Vector3(0, 0.24, 0), dir * (0.48 if dir.z > 0.3 else 0.58) + Vector3(0, 0.02 if dir.z > 0.3 else -0.16, 0),
				0.12, MOSS if i % 2 == 0 else MOSS.darkened(0.14), {"bend": Vector3(0, 0.07, 0)})
	for p: Array in [[-0.36, 0.16, -0.16, 0.15], [0.36, 0.18, -0.14, 0.14], [-0.22, 0.02, -0.34, 0.12], [0.24, 0.04, -0.32, 0.13]]:
		var base := Vector3(p[0], p[1], p[2])
		body.tube([base, base + Vector3(float(p[0]) * 0.22, 0.16, -0.05)], [0.048, 0.036], STEM)
		_cap(body, base + Vector3(float(p[0]) * 0.25, 0.2, -0.05), float(p[3]), float(p[3]) * 0.62, color.lightened(0.05), true)
	body.crystal(Vector3(0, 0.04, 0.28), Vector3(0, 0.18, 0.38), 0.065, Color("72f09a"), {"glow": 0.9})
	var radii := Vector3(0.28, 0.26, 0.27)
	var head := bp.part("head", "", Vector3(0, 1.08, 0.08), "head")
	head.ball(Vector3.ZERO, radii, STEM)
	_face(bp, head, radii, 0.08)
	# Zweistöckiger Kaiserhut mit Sporenspross
	var cap := bp.part("cap", "head", Vector3(0, 0.38, -0.05), "sway", {"rot": Vector3(-12, 0, 0)})
	_cap(cap, Vector3.ZERO, 0.66, 0.3, color, true)
	_cap(cap, Vector3(0, 0.27, -0.02), 0.34, 0.18, color.lightened(0.1), true)
	for side: float in [-1.0, 1.0]:
		cap.leaf(Vector3(0, 0.42, -0.02), Vector3(side * 0.16, 0.52, 0.02), 0.06, MOSS.lightened(0.15), {"bend": Vector3(0, 0.04, 0)})
	cap.ball(Vector3(0, 0.47, 0.0), Vector3.ONE * 0.052, SPORE, {"glow": 1.0})
	for i in 10:
		var a := TAU * i / 10.0
		cap.ball(Vector3(cos(a) * 0.56, -0.1, sin(a) * 0.53), Vector3.ONE * 0.036, SPORE, {"glow": 1.0, "seg": 8, "rings": 6})
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.36, 0.78, 0.04), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.18, -0.18, 0.1), Vector3(side * 0.2, -0.34, 0.2)], [0.095, 0.08, 0.07], STEM)
		arm.ball(Vector3(side * 0.2, -0.37, 0.23), Vector3.ONE * 0.095, SPORE, {"glow": 1.0})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.2, 0.26, 0.0), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(side * 0.03, -0.18, 0.02)], [0.13, 0.115], STEM.darkened(0.16))
		leg.ball(Vector3(side * 0.04, -0.21, 0.06), Vector3(0.145, 0.075, 0.175), MOSS.darkened(0.24))
	var orbit := bp.part("orbit", "", Vector3(0, 1.05, 0), "orbit")
	for i in 5:
		var a := TAU * i / 5.0
		var at := Vector3(cos(a) * 0.82, sin(a * 2.0) * 0.24, sin(a) * 0.64)
		orbit.ball(at, Vector3.ONE * 0.052, SPORE, {"glow": 1.0, "seg": 8, "rings": 6})
	HeroForest.pilzling(bp, 3)
	return bp.finish()
