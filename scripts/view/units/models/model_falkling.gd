class_name ModelFalkling
extends RefCounted
## Sturmlinie (Legendär): Falkling -> Sturmschwinge -> Donnergreif.
## Bleibt gleich: weißer Brustkranz, goldener Schnabel, blaue Federohren, blitzende Schwingen.

const WHITE := Color("f4fbff")
const GOLD := Color("ffd65c")
const STORM := Color("2e62a8")
const BOLT := Color("9ef5ff")
const IRIS := Color("ffde52")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _falke(color)
		2: return _schwinge(color)
		_: return _greif(color)


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, color: Color, eye: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, WHITE)
	m.ball(Vector3(0, radii.y * 0.25, -radii.z * 0.15), Vector3(radii.x * 0.96, radii.y * 0.72, radii.z * 0.85), color)
	m.crystal(Vector3(0, -radii.y * 0.08, radii.z * 0.92), Vector3(0, -radii.y * 0.3, radii.z * 1.32), radii.x * 0.22, GOLD, {"glow": 0.25})
	FigureParts.eyes(bp, "head", Vector3.ZERO, Vector3(radii.x * 0.96, radii.y * 0.96, radii.z * 1.04), eye, IRIS, 28.0, 10.0)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var ear := bp.part("ear_" + n, "head", Vector3(side * radii.x * 0.56, radii.y * 0.64, -0.05), "ear", {"side": side})
		ear.leaf(Vector3.ZERO, Vector3(side * 0.28, 0.22, -0.18), 0.085, color, {"end": BOLT, "glow": 0.35})
	return m


static func _falke(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.86
	bp.radius = 0.38
	bp.accent = BOLT
	bp.hover = 0.1
	var body := bp.part("body", "", Vector3(0, 0.24, -0.04), "")
	body.ball(Vector3.ZERO, Vector3(0.22, 0.22, 0.24), color)
	body.ball(Vector3(0, -0.02, 0.12), Vector3(0.17, 0.17, 0.15), WHITE)
	_head(bp, Vector3(0, 0.5, 0.05), Vector3(0.27, 0.24, 0.26), color, 0.082)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.19, 0.08, -0.04), "wing", {"side": side, "phase": 0.9})
		wing.leaf(Vector3.ZERO, Vector3(side * 0.42, 0.18, -0.14), 0.14, STORM, {"end": BOLT, "glow": 0.35, "flat": 0.85})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.11, 0.1, 0.02), side, 0.0 if side < 0.0 else PI)
		leg.ball(Vector3(0, -0.06, 0.04), Vector3(0.07, 0.045, 0.09), GOLD)
	HeroStorm.falkling(bp, 1)
	return bp.finish()


static func _schwinge(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.32
	bp.radius = 0.58
	bp.accent = BOLT
	bp.hover = 0.18
	var body := bp.part("body", "", Vector3(0, 0.44, -0.08), "")
	body.ball(Vector3.ZERO, Vector3(0.26, 0.28, 0.34), color)
	body.ball(Vector3(0, 0.02, 0.16), Vector3(0.22, 0.23, 0.22), WHITE)
	var head := _head(bp, Vector3(0, 0.84, 0.12), Vector3(0.29, 0.26, 0.28), color, 0.082)
	head.crystal(Vector3(0, 0.22, 0.08), Vector3(0, 0.4, 0.0), 0.055, GOLD, {"glow": 0.85})
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.22, 0.14, -0.06), "wing", {"side": side, "phase": 0.85})
		wing.leaf(Vector3.ZERO, Vector3(side * 0.72, 0.36, -0.18), 0.22, STORM, {"end": BOLT, "glow": 0.45, "flat": 0.86})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.14, 0.18, 0.04), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(0, -0.14, 0.04)], [0.06, 0.045], GOLD)
	HeroStorm.falkling(bp, 2)
	return bp.finish()


static func _greif(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.88
	bp.radius = 0.82
	bp.accent = BOLT
	bp.hover = 0.22
	var body := bp.part("body", "", Vector3(0, 0.66, -0.14), "")
	body.ball(Vector3.ZERO, Vector3(0.34, 0.34, 0.48), color)
	body.ball(Vector3(0, 0.06, 0.24), Vector3(0.3, 0.3, 0.3), WHITE)
	body.crystal(Vector3(0, 0.14, 0.5), Vector3(0, 0.32, 0.6), 0.08, BOLT, {"glow": 1.0})
	var head := _head(bp, Vector3(0, 1.18, 0.22), Vector3(0.31, 0.28, 0.3), color, 0.082)
	head.crystal(Vector3(0, 0.25, 0.1), Vector3(0, 0.52, 0.04), 0.075, GOLD, {"glow": 0.95})
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.28, 0.24, -0.06), "wing", {"side": side, "phase": 0.75})
		wing.leaf(Vector3.ZERO, Vector3(side * 1.04, 0.56, -0.22), 0.3, STORM, {"end": BOLT, "glow": 0.55, "flat": 0.88})
		wing.leaf(Vector3(0, -0.06, -0.04), Vector3(side * 0.72, -0.12, -0.26), 0.19, GOLD, {"end": WHITE, "glow": 0.45, "flat": 0.88})
	for s: Array in [["leg_l", -1.0, 0.18, 0.0], ["leg_r", 1.0, 0.18, PI], ["leg_bl", -1.0, -0.36, PI], ["leg_br", 1.0, -0.36, 0.0]]:
		var m := FigureParts.leg(bp, s[0], Vector3(float(s[1]) * 0.22, 0.4, s[2]), s[1], s[3])
		m.tube([Vector3.ZERO, Vector3(0, -0.34, 0.04)], [0.085, 0.065], GOLD)
	var orbit := bp.part("orbit", "", Vector3(0, 1.0, 0), "orbit")
	for i in 5:
		var a := TAU * i / 5.0
		orbit.crystal(Vector3(cos(a) * 0.85, sin(a * 2.0) * 0.2, sin(a) * 0.66), Vector3(cos(a) * 0.95, sin(a * 2.0) * 0.2 + 0.18, sin(a) * 0.72), 0.055, BOLT if i % 2 == 0 else GOLD, {"glow": 0.95})
	HeroStorm.falkling(bp, 3)
	return bp.finish()
