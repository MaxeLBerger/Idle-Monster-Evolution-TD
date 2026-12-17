class_name ModelGlimmer
extends RefCounted
## Lichtlinie (Episch): Glimmer -> Mondkäuzchen -> Sterneneule.
## Bleibt gleich: großer runder Eulenkopf, goldener Schnabel, schimmernde Sternenflügel.

const NIGHT := Color("3e4884")
const GOLD := Color("ffd966")
const STAR := Color("9ef5ff")
const WHITE := Color("f6f9ff")
const IRIS := Color("ffe37a")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _kueken(color)
		2: return _kauz(color)
		_: return _eule(color)


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, color: Color, eye: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, color)
	m.ball(Vector3(0, -radii.y * 0.06, radii.z * 0.45), Vector3(radii.x * 0.85, radii.y * 0.72, radii.z * 0.62), WHITE)
	# Kleiner goldener Schnabel
	m.crystal(Vector3(0, -radii.y * 0.1, radii.z * 0.92), Vector3(0, -radii.y * 0.34, radii.z * 1.18), radii.x * 0.18, GOLD, {"glow": 0.25})
	FigureParts.eyes(bp, "head", Vector3.ZERO, Vector3(radii.x * 0.96, radii.y * 0.96, radii.z * 1.05), eye, IRIS, 28.0, 8.0)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var tuft := bp.part("ear_" + n, "head", Vector3(side * radii.x * 0.56, radii.y * 0.76, 0.0), "ear", {"side": side})
		tuft.leaf(Vector3.ZERO, Vector3(side * 0.24, 0.22, -0.05), 0.08, NIGHT, {"end": GOLD, "glow": 0.3})
	return m


static func _kueken(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.85
	bp.radius = 0.36
	bp.accent = STAR
	var body := bp.part("body", "", Vector3(0, 0.26, -0.02), "")
	body.ball(Vector3.ZERO, Vector3(0.24, 0.23, 0.23), color)
	body.ball(Vector3(0, -0.02, 0.12), Vector3(0.18, 0.17, 0.14), WHITE)
	_head(bp, Vector3(0, 0.52, 0.04), Vector3(0.28, 0.25, 0.26), color, 0.085)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.2, 0.06, -0.02), "wing", {"side": side, "phase": 1.0})
		wing.leaf(Vector3.ZERO, Vector3(side * 0.32, 0.08, -0.1), 0.12, NIGHT, {"end": STAR, "glow": 0.3, "flat": 0.8})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.11, 0.08, 0.02), side, 0.0 if side < 0.0 else PI)
		leg.ball(Vector3(0, -0.05, 0.04), Vector3(0.07, 0.04, 0.09), GOLD)
	HeroLight.glimmer(bp, 1)
	return bp.finish()


static func _kauz(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.32
	bp.radius = 0.55
	bp.accent = STAR
	bp.hover = 0.14
	var body := bp.part("body", "", Vector3(0, 0.42, -0.04), "")
	body.ball(Vector3.ZERO, Vector3(0.26, 0.3, 0.26), color)
	body.ball(Vector3(0, -0.02, 0.14), Vector3(0.2, 0.24, 0.18), WHITE)
	var head := _head(bp, Vector3(0, 0.84, 0.06), Vector3(0.3, 0.27, 0.27), color, 0.085)
	FigureParts.star(head, Vector3(0, 0.28, 0.12), 0.075, GOLD)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.22, 0.12, -0.04), "wing", {"side": side, "phase": 0.9})
		wing.leaf(Vector3.ZERO, Vector3(side * 0.62, 0.28, -0.14), 0.2, NIGHT, {"end": STAR, "glow": 0.4, "flat": 0.85})
		wing.ball(Vector3(side * 0.38, 0.16, -0.08), Vector3.ONE * 0.055, GOLD, {"glow": 0.9})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.12, 0.16, 0.02), side, 0.0 if side < 0.0 else PI)
		leg.ball(Vector3(0, -0.1, 0.05), Vector3(0.08, 0.05, 0.1), GOLD)
	HeroLight.glimmer(bp, 2)
	return bp.finish()


static func _eule(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.86
	bp.radius = 0.78
	bp.accent = STAR
	bp.hover = 0.22
	var body := bp.part("body", "", Vector3(0, 0.64, -0.04), "")
	body.ball(Vector3.ZERO, Vector3(0.32, 0.4, 0.3), color)
	body.ball(Vector3(0, 0.0, 0.16), Vector3(0.25, 0.32, 0.2), WHITE)
	body.crystal(Vector3(0, 0.12, 0.32), Vector3(0, 0.28, 0.42), 0.07, STAR, {"glow": 1.0})
	var head := _head(bp, Vector3(0, 1.18, 0.08), Vector3(0.32, 0.29, 0.28), color, 0.085)
	FigureParts.star(head, Vector3(0, 0.38, 0.12), 0.095, GOLD)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.26, 0.22, -0.06), "wing", {"side": side, "phase": 0.8})
		wing.leaf(Vector3.ZERO, Vector3(side * 0.94, 0.46, -0.2), 0.28, NIGHT, {"end": STAR, "glow": 0.45, "flat": 0.86})
		wing.leaf(Vector3(0, -0.06, 0), Vector3(side * 0.68, -0.18, -0.22), 0.18, color, {"end": GOLD, "glow": 0.4, "flat": 0.86})
		FigureParts.star(wing, Vector3(side * 0.56, 0.26, -0.12), 0.07, GOLD)
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.14, 0.26, 0.02), side, 0.0 if side < 0.0 else PI)
		leg.ball(Vector3(0, -0.14, 0.05), Vector3(0.09, 0.055, 0.12), GOLD)
	var orbit := bp.part("orbit", "", Vector3(0, 1.0, 0), "orbit")
	for i in 5:
		var a := TAU * i / 5.0
		FigureParts.star(orbit, Vector3(cos(a) * 0.82, sin(a * 2.0) * 0.22, sin(a) * 0.65), 0.06, STAR if i % 2 == 0 else GOLD)
	HeroLight.glimmer(bp, 3)
	return bp.finish()
