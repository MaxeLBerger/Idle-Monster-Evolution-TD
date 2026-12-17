class_name ModelLeuchtling
extends RefCounted
## Lichtlinie (Selten): Leuchtling -> Mondfalter -> Astralschwinge.
## Bleibt gleich: flauschiger Pelzkragen, gefiederte Fühler, Mondsichel-Flügel und Laternenbauch.

const FLUFF := Color("fff8e6")
const MINT := Color("9cf5e6")
const GOLD := Color("ffe178")
const DEEP := Color("4e3d69")
const IRIS := Color("6ef2e0")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _kueken(color)
		2: return _falter(color)
		_: return _astral(color)


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, color: Color, eye: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, color.lightened(0.2))
	m.ball(Vector3(0, -radii.y * 0.1, radii.z * 0.42), Vector3(radii.x * 0.82, radii.y * 0.72, radii.z * 0.64), FLUFF)
	var front := Vector3(radii.x * 0.94, radii.y * 0.94, radii.z * 1.07)
	FigureParts.eyes(bp, "head", Vector3.ZERO, front, eye, IRIS, 28.0, 5.0)
	FigureParts.cheeks(m, Vector3.ZERO, front, eye * 0.7, Color("ff94b8"), 50.0, -14.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, front, eye * 1.15, -20.0)
	return m


## Gefiederte Falterfühler mit leuchtenden Spitzen.
static func _antennae(bp: FigureBlueprint, radii: Vector3, length: float, plumes: int) -> void:
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var ant := bp.part("ear_" + n, "head", Vector3(side * radii.x * 0.42, radii.y * 0.82, 0.02), "ear", {"side": side})
		var tip := Vector3(side * length * 0.78, length, -0.05)
		ant.tube([Vector3.ZERO, tip * 0.55 + Vector3(0, 0.05, 0.02), tip], [0.026, 0.02, 0.012], DEEP)
		for i in plumes:
			var t := 0.28 + 0.62 * float(i) / maxf(plumes - 1, 1)
			var base := tip * t
			ant.leaf(base, base + Vector3(side * length * 0.28, length * 0.1, -0.02), 0.032, GOLD, {"glow": 0.4})
		ant.ball(tip, Vector3.ONE * 0.045, MINT, {"glow": 0.95})


static func _ruff(m: FigureMesh, y: float, radius: float, count: int) -> void:
	for i in count:
		var a := TAU * i / count
		m.ball(Vector3(sin(a) * radius, y + 0.02 * (i % 2), cos(a) * radius * 0.9 + 0.04), Vector3.ONE * (radius * 0.48), FLUFF)


static func _kueken(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.86
	bp.radius = 0.38
	bp.accent = MINT
	var body := bp.part("body", "", Vector3(0, 0.24, -0.04), "")
	body.ball(Vector3.ZERO, Vector3(0.22, 0.2, 0.24), color, {"glow": 0.35, "bottom": GOLD})
	body.ball(Vector3(0, -0.02, -0.14), Vector3(0.17, 0.16, 0.18), GOLD, {"glow": 0.9})
	_ruff(body, 0.14, 0.18, 8)
	var radii := Vector3(0.28, 0.26, 0.26)
	_head(bp, Vector3(0, 0.49, 0.05), radii, color, 0.082)
	_antennae(bp, radii, 0.25, 3)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.16, 0.12, -0.04), "wing", {"side": side, "phase": 1.0})
		wing.leaf(Vector3.ZERO, Vector3(side * 0.34, 0.2, -0.16), 0.12, color, {"end": MINT, "glow": 0.25, "flat": 0.86})
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.2, 0.3, 0.07), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.08, -0.08, 0.05)], [0.048, 0.04], FLUFF)
		var foot := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.11, 0.1, 0.03), side, 0.0 if side < 0.0 else PI)
		foot.ball(Vector3(side * 0.01, -0.05, 0.03), Vector3(0.08, 0.05, 0.1), DEEP)
	HeroLight.leuchtling(bp, 1)
	return bp.finish()


static func _falter(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.28
	bp.radius = 0.56
	bp.accent = MINT
	bp.hover = 0.15
	var body := bp.part("body", "", Vector3(0, 0.38, -0.04), "")
	body.ball(Vector3(0, 0.04, 0), Vector3(0.22, 0.25, 0.22), color)
	# Leuchtender Laternenleib hinten
	body.ball(Vector3(0, -0.14, -0.14), Vector3(0.19, 0.2, 0.22), GOLD, {"glow": 0.9, "bottom_point": 0.4})
	_ruff(body, 0.22, 0.21, 9)
	var radii := Vector3(0.29, 0.27, 0.26)
	var head := _head(bp, Vector3(0, 0.76, 0.06), radii, color, 0.082)
	head.crystal(Vector3(0, 0.18, 0.18), Vector3(0, 0.34, 0.24), 0.045, MINT, {"glow": 0.95})
	_antennae(bp, radii, 0.34, 4)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.15, 0.18, -0.06), "wing", {"side": side, "phase": 0.9})
		wing.leaf(Vector3.ZERO, Vector3(side * 0.62, 0.42, -0.18), 0.22, color,
				{"end": MINT, "glow": 0.25, "flat": 0.88, "bend": Vector3(0, 0.1, 0)})
		wing.leaf(Vector3(0, -0.04, 0), Vector3(side * 0.45, -0.16, -0.22), 0.15, MINT.lerp(color, 0.4),
				{"end": GOLD, "glow": 0.3, "flat": 0.88})
		wing.ball(Vector3(side * 0.38, 0.24, -0.12), Vector3(0.065, 0.065, 0.025), MINT, {"glow": 0.95, "seg": 8, "rings": 6})
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.2, 0.48, 0.08), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.1, -0.12, 0.08)], [0.052, 0.042], FLUFF)
		var foot := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.11, 0.18, 0.02), side, 0.0 if side < 0.0 else PI)
		foot.tube([Vector3.ZERO, Vector3(side * 0.02, -0.12, 0.02)], [0.052, 0.04], DEEP)
	HeroLight.leuchtling(bp, 2)
	return bp.finish()


static func _astral(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.86
	bp.radius = 0.78
	bp.accent = MINT
	bp.hover = 0.22
	var body := bp.part("body", "", Vector3(0, 0.62, -0.04), "")
	body.ball(Vector3(0, 0.08, 0), Vector3(0.25, 0.32, 0.24), color)
	body.ball(Vector3(0, -0.22, -0.16), Vector3(0.22, 0.26, 0.25), GOLD, {"glow": 0.95, "bottom_point": 0.55})
	for i in 3:
		body.tube([Vector3(-0.16, -0.14 - i * 0.09, -0.05), Vector3(0, -0.14 - i * 0.09, -0.36), Vector3(0.16, -0.14 - i * 0.09, -0.05)],
				[0.018, 0.024, 0.018], MINT, {"glow": 0.85, "sides": 6})
	_ruff(body, 0.34, 0.25, 11)
	body.crystal(Vector3(0, 0.16, 0.2), Vector3(0, 0.32, 0.3), 0.068, MINT, {"glow": 1.0})
	var radii := Vector3(0.3, 0.28, 0.28)
	var head := _head(bp, Vector3(0, 1.14, 0.08), radii, color, 0.08)
	_antennae(bp, radii, 0.44, 5)
	# Mondsichel-Krone auf der Stirn
	for side: float in [-1.0, 1.0]:
		head.tube([Vector3(0, 0.28, 0.14), Vector3(side * 0.15, 0.36, 0.11), Vector3(side * 0.2, 0.49, 0.07)],
				[0.04, 0.028, 0.012], GOLD, {"glow": 0.7})
	FigureParts.star(head, Vector3(0, 0.44, 0.12), 0.085, MINT)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.18, 0.26, -0.08), "wing", {"side": side, "phase": 0.8})
		# Obere Sternenschwinge und untere Schwalbenschwanz-Sichel
		wing.leaf(Vector3.ZERO, Vector3(side * 0.92, 0.58, -0.24), 0.3, color,
				{"end": MINT, "glow": 0.3, "flat": 0.88, "bend": Vector3(0, 0.16, 0)})
		wing.leaf(Vector3(side * 0.06, 0.04, 0.02), Vector3(side * 0.7, 0.44, -0.18), 0.13, FLUFF,
				{"glow": 0.4, "flat": 0.88})
		wing.leaf(Vector3(0, -0.06, 0), Vector3(side * 0.64, -0.22, -0.26), 0.21, MINT.lerp(color, 0.35),
				{"end": GOLD, "glow": 0.35, "flat": 0.88})
		wing.tube([Vector3(side * 0.46, -0.18, -0.22), Vector3(side * 0.56, -0.48, -0.32), Vector3(side * 0.44, -0.66, -0.36)],
				[0.055, 0.032, 0.014], MINT, {"end": GOLD, "glow": 0.65})
		FigureParts.star(wing, Vector3(side * 0.54, 0.34, -0.14), 0.075, MINT)
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.23, 0.76, 0.1), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.13, -0.16, 0.1)], [0.06, 0.048], FLUFF)
		arm.ball(Vector3(side * 0.14, -0.18, 0.12), Vector3.ONE * 0.052, GOLD, {"glow": 0.9})
		var foot := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.13, 0.3, 0.02), side, 0.0 if side < 0.0 else PI)
		foot.tube([Vector3.ZERO, Vector3(side * 0.02, -0.18, 0.02)], [0.06, 0.045], DEEP)
	var orbit := bp.part("orbit", "", Vector3(0, 0.95, 0), "orbit")
	for i in 5:
		var a := TAU * i / 5.0
		FigureParts.star(orbit, Vector3(cos(a) * 0.82, sin(a * 2.0) * 0.24, sin(a) * 0.64), 0.062, MINT if i % 2 == 0 else GOLD)
	HeroLight.leuchtling(bp, 3)
	return bp.finish()
