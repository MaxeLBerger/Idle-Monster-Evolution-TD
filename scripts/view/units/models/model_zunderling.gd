class_name ModelZunderling
extends RefCounted
## Feuerlinie (Legendär): Zunderling -> Funkenbär -> Sonnendrache.
## Bleibt gleich: goldene Sonnenmähne, warme Korallen-Schuppen, leuchtender Flammenkamm und Brustsonne.

const GOLD := Color("ffd654")
const CREAM := Color("fff2cf")
const DEEP := Color("8a2824")
const SUN := Color("fff08a")
const IRIS := Color("ffcf42")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _knirps(color)
		2: return _baer(color)
		_: return _drache(color)


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, color: Color, eye: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, color)
	m.ball(Vector3(0, -radii.y * 0.22, radii.z * 0.6), Vector3(radii.x * 0.56, radii.y * 0.42, radii.z * 0.52), CREAM)
	FigureParts.eyes(bp, "head", Vector3.ZERO, radii, eye, IRIS, 28.0, 8.0)
	FigureParts.cheeks(m, Vector3.ZERO, radii, eye * 0.65, GOLD, 50.0, -12.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, radii, eye * 1.15, -20.0)
	return m


static func _knirps(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.88
	bp.radius = 0.36
	bp.accent = GOLD
	var body := bp.part("body", "", Vector3(0, 0.24, -0.04), "")
	body.ball(Vector3.ZERO, Vector3(0.24, 0.22, 0.24), color)
	body.ball(Vector3(0, -0.02, 0.12), Vector3(0.18, 0.16, 0.15), CREAM)
	var radii := Vector3(0.29, 0.26, 0.27)
	_head(bp, Vector3(0, 0.5, 0.04), radii, color, 0.082)
	var tuft := bp.part("tuft", "head", Vector3(0, 0.24, 0.02), "flame", {"phase": 1.0})
	FigureParts.flame(tuft, Vector3.ZERO, 0.11)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var ear := bp.part("ear_" + n, "head", Vector3(side * 0.19, 0.2, -0.02), "ear", {"side": side})
		ear.crystal(Vector3.ZERO, Vector3(side * 0.12, 0.16, -0.06), 0.045, GOLD, {"glow": 0.7})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.13, 0.12, 0.02), side, 0.0 if side < 0.0 else PI)
		leg.ball(Vector3(0, -0.07, 0.04), Vector3(0.085, 0.055, 0.1), DEEP)
	var tail := bp.part("tail", "body", Vector3(0, 0.02, -0.22), "tail")
	tail.tube([Vector3.ZERO, Vector3(0, 0.08, -0.18)], [0.08, 0.05], color, {"end": GOLD})
	var tf := bp.part("tail_flame", "tail", Vector3(0, 0.08, -0.18), "flame", {"phase": 2.0})
	FigureParts.flame(tf, Vector3.ZERO, 0.09)
	HeroFire.zunderling(bp, 1)
	return bp.finish()


static func _baer(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.32
	bp.radius = 0.56
	bp.accent = GOLD
	var body := bp.part("body", "", Vector3(0, 0.48, -0.08), "")
	body.ball(Vector3.ZERO, Vector3(0.34, 0.34, 0.36), color)
	body.ball(Vector3(0, -0.02, 0.16), Vector3(0.25, 0.25, 0.24), CREAM)
	body.ball(Vector3(0, 0.1, 0.36), Vector3.ONE * 0.09, SUN, {"glow": 0.95})
	var radii := Vector3(0.31, 0.28, 0.28)
	_head(bp, Vector3(0, 0.9, 0.1), radii, color, 0.082)
	var mane := bp.part("mane", "head", Vector3(0, 0.26, 0.0), "flame", {"phase": 1.2})
	FigureParts.flame(mane, Vector3.ZERO, 0.16)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var ear := bp.part("ear_" + n, "head", Vector3(side * 0.22, 0.22, -0.03), "ear", {"side": side})
		ear.crystal(Vector3.ZERO, Vector3(side * 0.22, 0.26, -0.1), 0.06, GOLD, {"glow": 0.85})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.18, 0.24, 0.02), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(0, -0.2, 0.04)], [0.1, 0.08], DEEP)
		var arm := bp.part("arm_" + n, "body", Vector3(side * 0.32, 0.12, 0.06), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.16, -0.2, 0.1)], [0.1, 0.085], color)
	var tail := bp.part("tail", "body", Vector3(0, 0.02, -0.34), "tail")
	tail.tube([Vector3.ZERO, Vector3(0, 0.1, -0.32)], [0.11, 0.06], color, {"end": GOLD})
	var tf := bp.part("tail_flame", "tail", Vector3(0, 0.1, -0.32), "flame", {"phase": 2.2})
	FigureParts.flame(tf, Vector3.ZERO, 0.15)
	HeroFire.zunderling(bp, 2)
	return bp.finish()


static func _drache(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.88
	bp.radius = 0.82
	bp.accent = GOLD
	bp.hover = 0.14
	var body := bp.part("body", "", Vector3(0, 0.72, -0.12), "")
	body.ball(Vector3.ZERO, Vector3(0.4, 0.42, 0.48), color)
	body.ball(Vector3(0, -0.02, 0.2), Vector3(0.3, 0.32, 0.3), CREAM)
	body.ball(Vector3(0, 0.14, 0.48), Vector3.ONE * 0.12, SUN, {"glow": 1.0})
	var radii := Vector3(0.33, 0.3, 0.31)
	var head := _head(bp, Vector3(0, 1.28, 0.2), radii, color, 0.082)
	# Sonnenkrone
	for i in 5:
		var a := (i - 2) * 0.42
		head.crystal(Vector3(sin(a) * 0.18, 0.26, cos(a) * 0.08), Vector3(sin(a) * 0.34, 0.56, cos(a) * 0.04 - 0.08), 0.06, GOLD, {"glow": 0.95})
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.32, 0.24, -0.08), "wing", {"side": side, "phase": 0.75})
		wing.leaf(Vector3.ZERO, Vector3(side * 1.02, 0.56, -0.24), 0.3, DEEP, {"end": GOLD, "glow": 0.55, "flat": 0.86})
		wing.leaf(Vector3(0, -0.06, -0.04), Vector3(side * 0.7, -0.16, -0.26), 0.2, color, {"end": SUN, "glow": 0.65, "flat": 0.86})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.22, 0.36, 0.04), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(0, -0.32, 0.04)], [0.12, 0.095], DEEP)
	var tail := bp.part("tail", "body", Vector3(0, 0.02, -0.46), "tail")
	tail.tube([Vector3.ZERO, Vector3(0, 0.12, -0.44), Vector3(0, 0.36, -0.7)], [0.16, 0.1, 0.05], color, {"end": GOLD})
	var tf := bp.part("tail_flame", "tail", Vector3(0, 0.36, -0.7), "flame", {"phase": 2.4})
	FigureParts.flame(tf, Vector3.ZERO, 0.22)
	var orbit := bp.part("orbit", "", Vector3(0, 1.05, 0), "orbit")
	for i in 5:
		var a := TAU * i / 5.0
		FigureParts.star(orbit, Vector3(cos(a) * 0.86, sin(a * 2.0) * 0.24, sin(a) * 0.66), 0.075, SUN if i % 2 == 0 else GOLD)
	HeroFire.zunderling(bp, 3)
	return bp.finish()
