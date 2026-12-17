class_name ModelFrostling
extends RefCounted
## Wasserlinie (Selten): Frostling -> Eispelz -> Gletscherbär.
## Bleibt gleich: runde Schneekugel-Ohren, weißer Bauch, wachsende Eiskristalle auf Rücken und Schultern.

const SNOW := Color("f2fbff")
const ICE := Color("b4f2ff")
const DEEP := Color("2e6a9c")
const IRIS := Color("4ae4ff")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _knirps(color)
		2: return _luchs(color)
		_: return _baer(color)


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, color: Color, eye: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, color)
	m.ball(Vector3(0, -radii.y * 0.24, radii.z * 0.62), Vector3(radii.x * 0.56, radii.y * 0.42, radii.z * 0.46), SNOW)
	m.ball(Vector3(0, -radii.y * 0.06, radii.z * 0.96), Vector3(radii.x * 0.16, radii.y * 0.12, radii.z * 0.1), DEEP, {"gloss": 0.8})
	FigureParts.eyes(bp, "head", Vector3.ZERO, radii, eye, IRIS, 28.0, 8.0)
	FigureParts.cheeks(m, Vector3.ZERO, radii, eye * 0.65, Color("8fd8ff"), 50.0, -10.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, radii, eye * 1.1, -22.0)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var ear := bp.part("ear_" + n, "head", Vector3(side * radii.x * 0.64, radii.y * 0.72, -0.02), "ear", {"side": side})
		ear.ball(Vector3.ZERO, Vector3.ONE * radii.x * 0.34, color)
		ear.ball(Vector3(0, 0, radii.x * 0.14), Vector3.ONE * radii.x * 0.2, SNOW)
	return m


static func _knirps(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.86
	bp.radius = 0.36
	bp.accent = ICE
	var body := bp.part("body", "", Vector3(0, 0.25, -0.02), "")
	body.ball(Vector3.ZERO, Vector3(0.24, 0.22, 0.23), color)
	body.ball(Vector3(0, -0.03, 0.11), Vector3(0.18, 0.16, 0.14), SNOW)
	var radii := Vector3(0.29, 0.26, 0.26)
	var head := _head(bp, Vector3(0, 0.51, 0.03), radii, color, 0.08)
	head.crystal(Vector3(0, 0.22, 0.0), Vector3(0, 0.36, -0.02), 0.045, ICE, {"glow": 0.6})
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.13, 0.12, 0.02), side, 0.0 if side < 0.0 else PI)
		leg.ball(Vector3(0, -0.07, 0.03), Vector3(0.09, 0.06, 0.11), DEEP)
		var arm := bp.part("arm_" + n, "body", Vector3(side * 0.21, 0.04, 0.04), "arm", {"side": side})
		arm.ball(Vector3(side * 0.07, -0.04, 0.04), Vector3(0.08, 0.07, 0.08), SNOW)
	HeroWater.frostling(bp, 1)
	return bp.finish()


static func _luchs(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.32
	bp.radius = 0.52
	bp.accent = ICE
	var body := bp.part("body", "", Vector3(0, 0.48, -0.08), "")
	body.ball(Vector3.ZERO, Vector3(0.32, 0.3, 0.34), color)
	body.ball(Vector3(0, -0.04, 0.14), Vector3(0.24, 0.22, 0.22), SNOW)
	for side: float in [-1.0, 1.0]:
		body.crystal(Vector3(side * 0.22, 0.22, -0.04), Vector3(side * 0.42, 0.44, -0.1), 0.07, ICE, {"glow": 0.65})
	var radii := Vector3(0.31, 0.28, 0.28)
	_head(bp, Vector3(0, 0.9, 0.08), radii, color, 0.082)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.18, 0.24, 0.02), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(0, -0.2, 0.04)], [0.09, 0.08], color)
		leg.ball(Vector3(0, -0.2, 0.08), Vector3(0.11, 0.07, 0.13), DEEP)
		var arm := bp.part("arm_" + n, "body", Vector3(side * 0.29, 0.1, 0.05), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.14, -0.18, 0.08)], [0.09, 0.08], SNOW)
	HeroWater.frostling(bp, 2)
	return bp.finish()


static func _baer(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.84
	bp.radius = 0.74
	bp.accent = ICE
	var body := bp.part("body", "", Vector3(0, 0.72, -0.06), "")
	body.ball(Vector3.ZERO, Vector3(0.46, 0.48, 0.42), color)
	body.ball(Vector3(0, -0.04, 0.18), Vector3(0.34, 0.36, 0.28), SNOW)
	body.crystal(Vector3(0, 0.1, 0.42), Vector3(0, 0.3, 0.5), 0.08, ICE, {"glow": 0.9})
	for side: float in [-1.0, 1.0]:
		body.crystal(Vector3(side * 0.36, 0.36, -0.04), Vector3(side * 0.68, 0.74, -0.12), 0.12, ICE, {"glow": 0.75})
		body.crystal(Vector3(side * 0.44, 0.22, -0.08), Vector3(side * 0.74, 0.42, -0.18), 0.085, SNOW, {"glow": 0.55})
	var radii := Vector3(0.34, 0.3, 0.3)
	var head := _head(bp, Vector3(0, 1.32, 0.1), radii, color, 0.08)
	head.crystal(Vector3(0, 0.26, 0.05), Vector3(0, 0.52, 0.04), 0.075, ICE, {"glow": 0.95})
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.24, 0.34, 0.02), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(0, -0.28, 0.04)], [0.13, 0.11], color)
		leg.ball(Vector3(0, -0.28, 0.09), Vector3(0.15, 0.09, 0.17), DEEP)
		var arm := bp.part("arm_" + n, "body", Vector3(side * 0.44, 0.18, 0.06), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.22, -0.32, 0.14)], [0.14, 0.13], color)
		arm.ball(Vector3(side * 0.24, -0.36, 0.17), Vector3.ONE * 0.15, SNOW)
	HeroWater.frostling(bp, 3)
	return bp.finish()
