class_name ModelRankling
extends RefCounted
## Waldlinie (Episch): Rankling -> Dornenläufer -> Waldgeweih.
## Bleibt gleich: Eichelkappe, Blätterohren, wachsendes blühendes Geweih.

const BARK := Color("7d5536")
const CREAM := Color("eef5d0")
const BLOOM := Color("ffd66b")
const LEAF := Color("7ed456")
const IRIS := Color("9ef564")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _knirps(color)
		2: return _laeufer(color)
		_: return _geweih(color)


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, color: Color, eye: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, color)
	m.ball(Vector3(0, -radii.y * 0.22, radii.z * 0.56), Vector3(radii.x * 0.65, radii.y * 0.48, radii.z * 0.5), CREAM)
	# Eichelkappe aus Rinde
	m.ball(Vector3(0, radii.y * 0.62, -radii.z * 0.08), Vector3(radii.x * 0.96, radii.y * 0.5, radii.z * 0.96), BARK)
	FigureParts.eyes(bp, "head", Vector3.ZERO, radii, eye, IRIS, 28.0, 4.0)
	FigureParts.cheeks(m, Vector3.ZERO, radii, eye * 0.62, Color("ff9f7c"), 50.0, -14.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, radii, eye * 1.15, -20.0)
	return m


static func _antlers(bp: FigureBlueprint, radii: Vector3, length: float, branches: int) -> void:
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var ant := bp.part("ear_" + n, "head", Vector3(side * radii.x * 0.45, radii.y * 0.88, -0.02), "ear", {"side": side})
		var mid := Vector3(side * length * 0.42, length * 0.52, -0.04)
		var tip := Vector3(side * length * 0.72, length, -0.1)
		ant.tube([Vector3.ZERO, mid, tip], [0.055, 0.036, 0.015], BARK)
		ant.leaf(mid, mid + Vector3(side * 0.16, 0.12, 0.06), 0.06, LEAF)
		if branches >= 2:
			var fork := mid + Vector3(side * length * 0.4, length * 0.22, 0.06)
			ant.tube([mid, fork], [0.032, 0.012], BARK)
			ant.ball(fork, Vector3.ONE * 0.05, BLOOM, {"glow": 0.75})
		if branches >= 3:
			var crown := tip + Vector3(-side * 0.12, 0.22, 0.05)
			ant.tube([tip, crown], [0.025, 0.01], BARK)
			ant.ball(crown, Vector3.ONE * 0.065, BLOOM, {"glow": 0.95})


static func _knirps(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.88
	bp.radius = 0.36
	bp.accent = BLOOM
	var body := bp.part("body", "", Vector3(0, 0.24, -0.03), "")
	body.ball(Vector3.ZERO, Vector3(0.22, 0.2, 0.22), color)
	body.ball(Vector3(0, -0.02, 0.1), Vector3(0.15, 0.14, 0.14), CREAM)
	var radii := Vector3(0.3, 0.26, 0.27)
	_head(bp, Vector3(0, 0.49, 0.04), radii, color, 0.08)
	_antlers(bp, radii, 0.24, 1)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.12, 0.14, 0.02), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(0, -0.11, 0.02)], [0.06, 0.05], BARK)
		var arm := bp.part("arm_" + n, "body", Vector3(side * 0.2, 0.05, 0.04), "arm", {"side": side})
		arm.leaf(Vector3.ZERO, Vector3(side * 0.18, -0.05, 0.08), 0.06, LEAF)
	HeroForest.rankling(bp, 1)
	return bp.finish()


static func _laeufer(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.36
	bp.radius = 0.52
	bp.accent = BLOOM
	var body := bp.part("body", "", Vector3(0, 0.52, -0.14), "")
	body.ball(Vector3.ZERO, Vector3(0.24, 0.24, 0.38), color)
	body.ball(Vector3(0, -0.05, 0.05), Vector3(0.18, 0.17, 0.32), CREAM)
	for i in 5:
		var a := (i - 2) * 0.35
		body.leaf(Vector3(sin(a) * 0.16, 0.16, 0.24), Vector3(sin(a) * 0.3, 0.0, 0.38), 0.07, LEAF)
	var radii := Vector3(0.3, 0.26, 0.27)
	_head(bp, Vector3(0, 0.9, 0.18), radii, color, 0.08)
	_antlers(bp, radii, 0.44, 2)
	for s: Array in [["leg_l", -1.0, 0.12, 0.0], ["leg_r", 1.0, 0.12, PI], ["leg_bl", -1.0, -0.34, PI], ["leg_br", 1.0, -0.34, 0.0]]:
		var m := FigureParts.leg(bp, s[0], Vector3(float(s[1]) * 0.17, 0.4, s[2]), s[1], s[3])
		m.tube([Vector3.ZERO, Vector3(0, -0.36, 0.02)], [0.068, 0.052], BARK)
	var tail := bp.part("tail", "body", Vector3(0, 0.08, -0.36), "tail")
	tail.leaf(Vector3.ZERO, Vector3(0, 0.18, -0.24), 0.1, LEAF, {"end": BLOOM})
	HeroForest.rankling(bp, 2)
	return bp.finish()


static func _geweih(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.88
	bp.radius = 0.72
	bp.accent = BLOOM
	var body := bp.part("body", "", Vector3(0, 0.74, -0.18), "")
	body.ball(Vector3.ZERO, Vector3(0.32, 0.34, 0.52), color)
	body.ball(Vector3(0, -0.06, 0.08), Vector3(0.24, 0.24, 0.44), CREAM)
	body.crystal(Vector3(0, 0.14, 0.54), Vector3(0, 0.3, 0.62), 0.075, BLOOM, {"glow": 0.95})
	for i in 7:
		var x := (i - 3) * 0.095
		body.leaf(Vector3(x * 0.7, 0.28, 0.42), Vector3(x * 1.25, -0.04, 0.58), 0.09, LEAF, {"end": BLOOM})
	var radii := Vector3(0.31, 0.28, 0.28)
	_head(bp, Vector3(0, 1.22, 0.28), radii, color, 0.08)
	_antlers(bp, radii, 0.68, 3)
	for s: Array in [["leg_l", -1.0, 0.2, 0.0], ["leg_r", 1.0, 0.2, PI], ["leg_bl", -1.0, -0.44, PI], ["leg_br", 1.0, -0.44, 0.0]]:
		var m := FigureParts.leg(bp, s[0], Vector3(float(s[1]) * 0.22, 0.56, s[2]), s[1], s[3])
		m.tube([Vector3.ZERO, Vector3(0, -0.52, 0.02)], [0.085, 0.06], BARK)
	var orbit := bp.part("orbit", "", Vector3(0, 1.05, 0), "orbit")
	for i in 4:
		var a := TAU * i / 4.0
		orbit.ball(Vector3(cos(a) * 0.72, sin(a * 2.0) * 0.18, sin(a) * 0.58), Vector3.ONE * 0.055, BLOOM, {"glow": 0.9})
	HeroForest.rankling(bp, 3)
	return bp.finish()
