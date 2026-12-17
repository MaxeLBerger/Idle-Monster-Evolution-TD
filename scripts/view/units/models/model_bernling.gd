class_name ModelBernling
extends RefCounted
## Steinlinie (Selten): Bernling -> Harzpanzer -> Bernsteindrache.
## Bleibt gleich: warmer Honig-Bernsteinpanzer, leuchtender Kern, wachsende Bernsteinstacheln und Schwanz.

const AMBER := Color("ffb642")
const SHELL := Color("a85c24")
const CREAM := Color("fff0c8")
const IRIS := Color("ffde59")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _gecko(color)
		2: return _saurier(color)
		_: return _drache(color)


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, color: Color, eye: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, color)
	m.ball(Vector3(0, -radii.y * 0.25, radii.z * 0.56), Vector3(radii.x * 0.62, radii.y * 0.42, radii.z * 0.54), CREAM)
	FigureParts.eyes(bp, "head", Vector3.ZERO, radii, eye, IRIS, 30.0, 10.0)
	FigureParts.cheeks(m, Vector3.ZERO, radii, eye * 0.62, AMBER, 52.0, -10.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, radii, eye * 1.15, -20.0)
	return m


static func _gecko(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.84
	bp.radius = 0.38
	bp.accent = AMBER
	var body := bp.part("body", "", Vector3(0, 0.24, -0.06), "")
	body.ball(Vector3.ZERO, Vector3(0.24, 0.2, 0.26), color)
	body.ball(Vector3(0, 0.14, -0.04), Vector3(0.2, 0.12, 0.22), AMBER, {"glow": 0.45})
	var head := _head(bp, Vector3(0, 0.46, 0.08), Vector3(0.28, 0.24, 0.27), color, 0.08)
	head.crystal(Vector3(0, 0.2, -0.02), Vector3(0, 0.34, -0.06), 0.05, AMBER, {"glow": 0.65})
	for s: Array in [["leg_l", -1.0, 0.08, 0.0], ["leg_r", 1.0, 0.08, PI], ["leg_bl", -1.0, -0.18, PI], ["leg_br", 1.0, -0.18, 0.0]]:
		var m := FigureParts.leg(bp, s[0], Vector3(float(s[1]) * 0.16, 0.14, s[2]), s[1], s[3])
		m.ball(Vector3(0, -0.09, 0.03), Vector3(0.08, 0.06, 0.1), SHELL)
	var tail := bp.part("tail", "body", Vector3(0, 0.02, -0.24), "tail")
	tail.tube([Vector3.ZERO, Vector3(0, 0.04, -0.18), Vector3(0, 0.16, -0.26)], [0.09, 0.07, 0.04], color, {"end": AMBER})
	HeroStone.bernling(bp, 1)
	return bp.finish()


static func _saurier(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.28
	bp.radius = 0.56
	bp.accent = AMBER
	var body := bp.part("body", "", Vector3(0, 0.46, -0.1), "")
	body.ball(Vector3.ZERO, Vector3(0.36, 0.3, 0.42), color)
	body.ball(Vector3(0, 0.2, -0.06), Vector3(0.32, 0.18, 0.36), SHELL)
	for i in 3:
		body.crystal(Vector3(0, 0.32, 0.12 - i * 0.18), Vector3(0, 0.56, 0.08 - i * 0.18), 0.075, AMBER, {"glow": 0.65})
	var head := _head(bp, Vector3(0, 0.84, 0.22), Vector3(0.31, 0.26, 0.29), color, 0.082)
	for side: float in [-1.0, 1.0]:
		head.crystal(Vector3(side * 0.16, 0.18, -0.04), Vector3(side * 0.28, 0.38, -0.12), 0.055, AMBER, {"glow": 0.7})
	for s: Array in [["leg_l", -1.0, 0.14, 0.0], ["leg_r", 1.0, 0.14, PI], ["leg_bl", -1.0, -0.32, PI], ["leg_br", 1.0, -0.32, 0.0]]:
		var m := FigureParts.leg(bp, s[0], Vector3(float(s[1]) * 0.24, 0.3, s[2]), s[1], s[3])
		m.tube([Vector3.ZERO, Vector3(0, -0.24, 0.04)], [0.1, 0.085], SHELL)
	var tail := bp.part("tail", "body", Vector3(0, 0.04, -0.4), "tail")
	tail.tube([Vector3.ZERO, Vector3(0, 0.06, -0.32), Vector3(0, 0.2, -0.52)], [0.14, 0.1, 0.06], color, {"end": AMBER})
	tail.ball(Vector3(0, 0.22, -0.56), Vector3.ONE * 0.13, AMBER, {"glow": 0.7})
	HeroStone.bernling(bp, 2)
	return bp.finish()


static func _drache(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.84
	bp.radius = 0.78
	bp.accent = AMBER
	var body := bp.part("body", "", Vector3(0, 0.68, -0.12), "")
	body.ball(Vector3.ZERO, Vector3(0.42, 0.38, 0.5), color)
	body.ball(Vector3(0, -0.04, 0.2), Vector3(0.3, 0.28, 0.32), CREAM)
	body.crystal(Vector3(0, 0.12, 0.48), Vector3(0, 0.3, 0.6), 0.09, AMBER, {"glow": 0.95})
	for i in 4:
		body.crystal(Vector3(0, 0.36, 0.16 - i * 0.18), Vector3(0, 0.7, 0.1 - i * 0.18), 0.09, AMBER, {"glow": 0.8})
	var head := _head(bp, Vector3(0, 1.24, 0.26), Vector3(0.34, 0.29, 0.32), color, 0.082)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		head.crystal(Vector3(side * 0.18, 0.22, -0.05), Vector3(side * 0.38, 0.56, -0.18), 0.075, AMBER, {"glow": 0.85})
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.32, 0.26, -0.06), "wing", {"side": side, "phase": 0.8})
		wing.leaf(Vector3.ZERO, Vector3(side * 0.84, 0.44, -0.24), 0.24, SHELL, {"end": AMBER, "glow": 0.45, "flat": 0.84})
	for s: Array in [["leg_l", -1.0, 0.18, 0.0], ["leg_r", 1.0, 0.18, PI], ["leg_bl", -1.0, -0.38, PI], ["leg_br", 1.0, -0.38, 0.0]]:
		var m := FigureParts.leg(bp, s[0], Vector3(float(s[1]) * 0.28, 0.44, s[2]), s[1], s[3])
		m.tube([Vector3.ZERO, Vector3(0, -0.38, 0.04)], [0.13, 0.1], SHELL)
	var tail := bp.part("tail", "body", Vector3(0, 0.02, -0.48), "tail")
	tail.tube([Vector3.ZERO, Vector3(0, 0.08, -0.42), Vector3(0, 0.32, -0.74)], [0.18, 0.12, 0.06], color, {"end": AMBER})
	tail.ball(Vector3(0, 0.34, -0.78), Vector3.ONE * 0.16, AMBER, {"glow": 0.9})
	HeroStone.bernling(bp, 3)
	return bp.finish()
