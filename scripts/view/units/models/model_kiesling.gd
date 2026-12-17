class_name ModelKiesling
extends RefCounted
## Steinlinie: Kiesling -> Felsbock -> Bergriese.
## Bleibt gleich: kantiger Fels, eingerollte Hörner, das Moosbüschel und violette Kristalle.

const HORN := Color("e3cfa6")
const HORN_TIP := Color("a9855c")
const MOSS := Color("8cbf52")
const GEM := Color("c3a2ff")
const IRIS := Color("c99bff")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _kiesel(color)
		2: return _bock(color)
		_: return _riese(color)


static func _face(bp: FigureBlueprint, m: FigureMesh, radii: Vector3, color: Color, eye: float, pitch: float = 6.0) -> void:
	# Glatte helle Gesichtsfläche im rauen Fels
	m.ball(Vector3(0, -radii.y * 0.08, radii.z * 0.45), Vector3(radii.x * 0.8, radii.y * 0.68, radii.z * 0.62), color.lightened(0.3))
	var front := Vector3(radii.x * 0.86, radii.y * 0.82, radii.z * 1.08)
	FigureParts.eyes(bp, "head", Vector3.ZERO, front, eye, IRIS, 28.0, pitch, true)
	FigureParts.cheeks(m, Vector3.ZERO, front, eye * 0.66, Color("e58c9c"), 52.0, -18.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, front, eye * 1.25, -22.0)


## Widderhorn: rollt sich vom Scheitel nach hinten, unten und wieder nach vorn.
static func _horn(m: FigureMesh, side: float, size: float, thick: float) -> void:
	var points: Array = []
	var radii: Array = []
	for i in 13:
		var t := i / 12.0
		var a := t * 1.5 * PI
		var r := size * (1.0 - 0.42 * t)
		points.append(Vector3(side * (size * 0.95 * sin(t * PI * 0.62) + t * size * 0.25), cos(a) * r - size * 0.55, -sin(a) * r))
		radii.append(thick * (1.0 - 0.75 * t))
	m.tube(points, radii, HORN, {"end": HORN_TIP, "sides": 10, "steps": 2, "gloss": 0.3})
	for i in [2, 4, 6, 8]:
		var p: Vector3 = points[i]
		var q: Vector3 = points[i + 1]
		m.tube([p, p.lerp(q, 0.3)], [float(radii[i]) * 1.14, float(radii[i]) * 1.1], HORN_TIP, {"sides": 10})


static func _moss(m: FigureMesh, at: Vector3, size: float) -> void:
	m.rock(at, Vector3(size, size * 0.55, size * 0.9), MOSS, 3, {"jitter": 0.22})
	m.leaf(at, at + Vector3(size * 0.7, size * 1.3, 0), size * 0.32, MOSS.lightened(0.15))
	m.leaf(at, at + Vector3(-size * 0.5, size * 1.0, size * 0.2), size * 0.28, MOSS)


static func _kiesel(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.78
	bp.radius = 0.38
	bp.accent = GEM
	var radii := Vector3(0.34, 0.28, 0.3)
	var m := bp.part("head", "", Vector3(0, 0.37, 0), "head")
	m.rock(Vector3.ZERO, radii, color, 7, {"jitter": 0.07})
	_face(bp, m, radii, color, 0.08)
	_moss(m, Vector3(-0.06, 0.26, -0.02), 0.11)
	m.crystal(Vector3(0.13, 0.2, -0.08), Vector3(0.23, 0.42, -0.12), 0.05, GEM)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var horn := bp.part("ear_" + n, "head", Vector3(side * 0.24, 0.17, 0.02), "ear", {"side": side})
		_horn(horn, side, 0.09, 0.052)
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.31, 0.3, 0.05), "arm", {"side": side})
		arm.rock(Vector3(side * 0.08, -0.08, 0.03), Vector3(0.09, 0.09, 0.09), color.darkened(0.14), 12 + int(side))
		var foot := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.16, 0.13, 0.03), side, 0.0 if side < 0.0 else PI)
		foot.rock(Vector3(side * 0.02, -0.065, 0.03), Vector3(0.12, 0.08, 0.13), color.darkened(0.22), 9 + int(side))
	HeroStone.kiesling(bp, 1)
	return bp.finish()


static func _bock(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.25
	bp.radius = 0.55
	bp.accent = GEM
	var body := bp.part("body", "", Vector3(0, 0.51, -0.17), "")
	body.rock(Vector3.ZERO, Vector3(0.3, 0.27, 0.42), color, 13, {"jitter": 0.11})
	body.rock(Vector3(0, 0.06, 0.2), Vector3(0.28, 0.3, 0.25), color.lightened(0.05), 14, {"jitter": 0.1})
	_moss(body, Vector3(-0.05, 0.27, -0.12), 0.15)
	body.crystal(Vector3(0.07, 0.22, -0.2), Vector3(0.18, 0.54, -0.34), 0.07, GEM)
	body.crystal(Vector3(-0.08, 0.2, -0.3), Vector3(-0.19, 0.42, -0.46), 0.055, GEM)
	body.crystal(Vector3(0.0, 0.23, -0.3), Vector3(0.02, 0.4, -0.5), 0.04, GEM.lightened(0.3))
	var tail := bp.part("tail", "", Vector3(0, 0.6, -0.57), "tail")
	tail.rock(Vector3(0, 0.02, -0.04), Vector3(0.09, 0.1, 0.1), color.darkened(0.15), 15)
	var radii := Vector3(0.28, 0.26, 0.26)
	var m := bp.part("head", "", Vector3(0, 0.9, 0.22), "head")
	m.rock(Vector3.ZERO, radii, color, 16, {"jitter": 0.06})
	_face(bp, m, radii, color, 0.078, 8.0)
	m.rock(Vector3(0, -0.24, 0.18), Vector3(0.09, 0.11, 0.08), color.darkened(0.12), 17, {"jitter": 0.2})
	_moss(m, Vector3(0, 0.25, 0.02), 0.085)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var horn := bp.part("ear_" + n, "head", Vector3(side * 0.18, 0.2, -0.02), "ear", {"side": side})
		_horn(horn, side, 0.21, 0.105)
	var spots: Array = [["leg_l", -1.0, 0.06, 0.0], ["leg_r", 1.0, 0.06, PI], ["leg_bl", -1.0, -0.4, PI], ["leg_br", 1.0, -0.4, 0.0]]
	for s: Array in spots:
		var side: float = s[1]
		var leg := FigureParts.leg(bp, s[0], Vector3(side * 0.21, 0.4, s[2]), side, s[3])
		leg.rock(Vector3(side * 0.02, -0.11, 0), Vector3(0.11, 0.17, 0.12), color.darkened(0.06), 18 + int(side), {"jitter": 0.1})
		leg.tube([Vector3(side * 0.03, -0.22, 0.01), Vector3(side * 0.035, -0.34, 0.03)], [0.07, 0.085], color.darkened(0.2))
		leg.rock(Vector3(side * 0.035, -0.35, 0.04), Vector3(0.105, 0.06, 0.12), Color("564b66"), 23 + int(side), {"jitter": 0.08})
	HeroStone.kiesling(bp, 2)
	return bp.finish()


static func _riese(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.85
	bp.radius = 0.84
	bp.accent = GEM
	var body := bp.part("body", "", Vector3(0, 0.82, -0.04), "")
	body.rock(Vector3(0, 0.08, 0), Vector3(0.5, 0.42, 0.37), color, 31, {"jitter": 0.1})
	body.rock(Vector3(0, -0.26, 0.02), Vector3(0.33, 0.22, 0.27), color.darkened(0.16), 32, {"jitter": 0.12})
	# Kristallherz mit Adern
	body.crystal(Vector3(0, -0.1, 0.3), Vector3(0, 0.2, 0.45), 0.12, Color("a86bf0"), {"glow": 0.3})
	for v: Array in [[-0.24, 0.17, 0.3], [0.25, -0.1, 0.32], [-0.15, -0.2, 0.3]]:
		body.tube([Vector3(0, 0.02, 0.37), Vector3(float(v[0]) * 0.55, float(v[1]) * 0.3, 0.385), Vector3(v[0], v[1], v[2])], [0.02, 0.014, 0.004], Color("a86bf0"), {"glow": 0.35, "sides": 5})
	for side: float in [-1.0, 1.0]:
		body.rock(Vector3(side * 0.53, 0.34, -0.03), Vector3(0.3, 0.25, 0.3), color.lightened(0.06), 33 + int(side), {"jitter": 0.12})
		body.crystal(Vector3(side * 0.55, 0.48, -0.05), Vector3(side * 0.72, 0.95, -0.14), 0.1, GEM)
		body.crystal(Vector3(side * 0.68, 0.46, 0.0), Vector3(side * 0.96, 0.7, 0.02), 0.07, GEM.lightened(0.2))
		body.crystal(Vector3(side * 0.4, 0.5, -0.14), Vector3(side * 0.4, 0.78, -0.34), 0.065, GEM.darkened(0.1))
	_moss(body, Vector3(-0.5, 0.58, 0.08), 0.17)
	_moss(body, Vector3(0.14, 0.46, -0.18), 0.2)
	var radii := Vector3(0.28, 0.25, 0.26)
	var m := bp.part("head", "", Vector3(0, 1.34, 0.24), "head")
	m.rock(Vector3.ZERO, radii, color.lightened(0.04), 35, {"jitter": 0.06})
	_face(bp, m, radii, color, 0.07, 9.0)
	# Steinbart und Krone
	for i in 5:
		var x := (i - 2) * 0.085
		m.rock(Vector3(x, -0.21 - 0.03 * (2 - absi(i - 2)), 0.18 - absf(x) * 0.3), Vector3(0.06, 0.09, 0.055), color.darkened(0.12), 40 + i, {"jitter": 0.2})
	for c: Array in [[0.0, 0.25], [-0.11, 0.17], [0.11, 0.17]]:
		var x: float = c[0]
		m.crystal(Vector3(x, 0.19, 0.02), Vector3(x * 1.7, 0.19 + float(c[1]), 0.0), 0.046, Color("d9bcff"), {"glow": 0.8})
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var horn := bp.part("ear_" + n, "head", Vector3(side * 0.2, 0.17, -0.04), "ear", {"side": side})
		_horn(horn, side, 0.29, 0.13)
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.64, 1.1, 0.0), "arm", {"side": side})
		arm.rock(Vector3(side * 0.11, -0.22, 0.02), Vector3(0.16, 0.22, 0.17), color.darkened(0.08), 45 + int(side), {"jitter": 0.12})
		arm.rock(Vector3(side * 0.16, -0.62, 0.12), Vector3(0.27, 0.27, 0.29), color.lightened(0.03), 47 + int(side), {"jitter": 0.1})
		for f in 3:
			arm.rock(Vector3(side * (0.04 + f * 0.13), -0.72, 0.36 - f * 0.05), Vector3(0.075, 0.09, 0.08), color.darkened(0.14), 50 + f, {"jitter": 0.14})
		arm.crystal(Vector3(side * 0.3, -0.54, 0.12), Vector3(side * 0.52, -0.44, 0.16), 0.06, GEM)
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.25, 0.48, -0.02), side, 0.0 if side < 0.0 else PI)
		leg.rock(Vector3(side * 0.04, -0.18, 0), Vector3(0.18, 0.21, 0.19), color.darkened(0.2), 55 + int(side), {"jitter": 0.11})
		leg.rock(Vector3(side * 0.06, -0.39, 0.07), Vector3(0.22, 0.12, 0.26), color.darkened(0.1), 57 + int(side), {"jitter": 0.09})
	var orbit := bp.part("orbit", "", Vector3(0, 0.55, 0), "orbit")
	for i in 4:
		var a := TAU * i / 4.0 + 0.5
		var at := Vector3(cos(a) * 0.98, sin(a * 2.0) * 0.18, sin(a) * 0.72)
		orbit.rock(at, Vector3(0.07, 0.085, 0.07), color, 60 + i, {"jitter": 0.2})
		orbit.crystal(at, at + Vector3(0, 0.13, 0), 0.028, GEM, {"glow": 0.8})
	HeroStone.kiesling(bp, 3)
	return bp.finish()
