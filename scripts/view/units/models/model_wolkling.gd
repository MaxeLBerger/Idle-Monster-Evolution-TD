class_name ModelWolkling
extends RefCounted
## Sturmlinie (Gewöhnlich): Wolkling -> Böenhüpfer -> Himmelswidder.
## Bleibt gleich: flauschiger Wolkenpelz, lange Wind-Schlappohren und der goldene Blitzschweif.

const WOOL := Color("f4fbff")
const FACE := Color("ffe9d6")
const HOOF := Color("3b3654")
const GOLD := Color("ffd447")
const SPARK := Color("9ef4ff")
const IRIS := Color("39b8f0")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _lamm(color)
		2: return _huepfer(color)
		_: return _widder(color)


## Flauschige Wolkenbällchen rund um Kopf oder Rücken.
static func _fluff(m: FigureMesh, center: Vector3, radii: Vector3, tint: Color, size: float, count: int) -> void:
	for i in count:
		var yaw := -150.0 + 300.0 * float(i) / maxf(count - 1, 1)
		var pitch := 24.0 + 34.0 * fmod(i * 0.618, 1.0)
		var at := FigureParts.on_surface(center, radii, yaw, pitch, 0.92)
		var s := size * (0.85 + 0.3 * fmod(i * 0.37, 1.0))
		m.ball(at["pos"], Vector3(s, s * 0.88, s), WOOL.lerp(tint, 0.25 if i % 2 == 0 else 0.1), {"gloss": 0.15})


static func _ears(bp: FigureBlueprint, radii: Vector3, color: Color, length: float, width: float) -> void:
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var ear := bp.part("ear_" + n, "head", Vector3(side * radii.x * 0.78, radii.y * 0.32, -0.02), "ear", {"side": side})
		var tip := Vector3(side * length * 0.92, length * 0.24, -length * 0.28)
		ear.leaf(Vector3.ZERO, tip, width, color, {"bend": Vector3(0, length * 0.22, 0), "end": WOOL, "gloss": 0.25})
		ear.leaf(Vector3(0, -0.01, 0.02), tip * 0.76 + Vector3(0, -0.01, 0.02), width * 0.55, FACE, {"bend": Vector3(0, length * 0.16, 0)})


static func _spark_tail(bp: FigureBlueprint, at: Vector3, scale: float) -> void:
	var tail := bp.part("tail", "", at, "tail")
	tail.ball(Vector3(0, 0.02, -0.04) * scale, Vector3.ONE * 0.1 * scale, WOOL)
	var pts: Array = [
		Vector3(0, 0.04, -0.08) * scale,
		Vector3(0.05, 0.16, -0.18) * scale,
		Vector3(-0.04, 0.2, -0.24) * scale,
		Vector3(0.03, 0.36, -0.34) * scale,
	]
	tail.tube(pts, [0.036 * scale, 0.03 * scale, 0.025 * scale, 0.012 * scale], GOLD, {"glow": 0.85, "sides": 5, "steps": 1})


static func _face(bp: FigureBlueprint, m: FigureMesh, radii: Vector3, eye: float) -> void:
	m.ball(Vector3(0, -radii.y * 0.12, radii.z * 0.44), Vector3(radii.x * 0.78, radii.y * 0.66, radii.z * 0.62), FACE)
	var front := Vector3(radii.x * 0.9, radii.y * 0.86, radii.z * 1.07)
	FigureParts.eyes(bp, "head", Vector3.ZERO, front, eye, IRIS, 27.0, 6.0)
	FigureParts.cheeks(m, Vector3.ZERO, front, eye * 0.7, Color("ff94a2"), 50.0, -14.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, front, eye * 1.15, -20.0)


static func _lamm(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.86
	bp.radius = 0.38
	bp.accent = GOLD
	var body := bp.part("body", "", Vector3(0, 0.26, -0.07), "")
	body.ball(Vector3.ZERO, Vector3(0.25, 0.21, 0.26), WOOL, {"bottom": color.lightened(0.2)})
	_fluff(body, Vector3.ZERO, Vector3(0.25, 0.21, 0.26), color, 0.1, 7)
	var radii := Vector3(0.3, 0.27, 0.27)
	var head := bp.part("head", "", Vector3(0, 0.5, 0.08), "head")
	head.ball(Vector3.ZERO, radii, color.lightened(0.25))
	_fluff(head, Vector3(0, 0.06, -0.03), radii, color, 0.11, 9)
	head.ball(Vector3(0, radii.y * 0.92, 0.03), Vector3(0.12, 0.1, 0.11), WOOL)
	_face(bp, head, radii, 0.082)
	_ears(bp, radii, color, 0.28, 0.095)
	for s: Array in [["leg_l", -1.0, 0.06, 0.0], ["leg_r", 1.0, 0.06, PI], ["leg_bl", -1.0, -0.18, PI], ["leg_br", 1.0, -0.18, 0.0]]:
		var side: float = s[1]
		var leg := FigureParts.leg(bp, s[0], Vector3(side * 0.13, 0.14, s[2]), side, s[3])
		leg.tube([Vector3.ZERO, Vector3(side * 0.01, -0.09, 0.01)], [0.062, 0.052], color.darkened(0.08))
		leg.ball(Vector3(side * 0.01, -0.11, 0.03), Vector3(0.065, 0.04, 0.08), HOOF, {"gloss": 0.5})
	_spark_tail(bp, Vector3(0, 0.3, -0.29), 0.9)
	HeroStorm.wolkling(bp, 1)
	return bp.finish()


static func _huepfer(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.28
	bp.radius = 0.52
	bp.accent = GOLD
	bp.hover = 0.12
	var body := bp.part("body", "", Vector3(0, 0.42, -0.1), "")
	body.ball(Vector3.ZERO, Vector3(0.3, 0.27, 0.36), color.lightened(0.15), {"bottom": color.darkened(0.08)})
	# Flauschiger Wolkenkragen um die Brust
	for i in 9:
		var a := TAU * i / 9.0
		body.ball(Vector3(sin(a) * 0.24, 0.14 + 0.03 * (i % 2), cos(a) * 0.22 + 0.1), Vector3.ONE * 0.13, WOOL)
	var radii := Vector3(0.31, 0.28, 0.28)
	var head := bp.part("head", "", Vector3(0, 0.79, 0.15), "head")
	head.ball(Vector3.ZERO, radii, color.lightened(0.2))
	_fluff(head, Vector3(0, 0.06, -0.03), radii, color, 0.115, 9)
	_face(bp, head, radii, 0.082)
	_ears(bp, radii, color, 0.42, 0.12)
	# Kleine goldene Hörnchen
	for side: float in [-1.0, 1.0]:
		head.tube([Vector3(side * 0.13, 0.22, 0.04), Vector3(side * 0.2, 0.36, -0.02), Vector3(side * 0.16, 0.44, -0.08)],
				[0.045, 0.032, 0.014], GOLD, {"glow": 0.35, "gloss": 0.6})
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.26, 0.14, 0.0), "wing", {"side": side, "phase": 0.8})
		wing.leaf(Vector3.ZERO, Vector3(side * 0.42, 0.24, -0.18), 0.13, WOOL, {"end": SPARK, "glow": 0.25})
	for s: Array in [["leg_l", -1.0, 0.08, 0.0], ["leg_r", 1.0, 0.08, PI], ["leg_bl", -1.0, -0.28, PI], ["leg_br", 1.0, -0.28, 0.0]]:
		var side: float = s[1]
		var leg := FigureParts.leg(bp, s[0], Vector3(side * 0.17, 0.26, s[2]), side, s[3])
		leg.tube([Vector3.ZERO, Vector3(side * 0.02, -0.18, 0.02)], [0.075, 0.058], color)
		leg.ball(Vector3(side * 0.02, -0.21, 0.04), Vector3(0.075, 0.048, 0.095), HOOF, {"gloss": 0.55})
	_spark_tail(bp, Vector3(0, 0.5, -0.42), 1.25)
	HeroStorm.wolkling(bp, 2)
	return bp.finish()


static func _widder(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.86
	bp.radius = 0.76
	bp.accent = GOLD
	bp.hover = 0.2
	# Tragendes Wolkenkissen unter dem Himmelswidder
	var cloud := bp.part("cloud", "", Vector3(0, 0.16, -0.06), "wobble")
	for p: Array in [[0.0, 0.0, 0.04, 0.34], [-0.3, -0.02, 0.02, 0.24], [0.3, -0.02, 0.02, 0.24],
			[-0.18, -0.03, -0.24, 0.25], [0.18, -0.03, -0.24, 0.25], [0.0, 0.02, 0.26, 0.22]]:
		var s: float = p[3]
		cloud.ball(Vector3(p[0], p[1], p[2]), Vector3(s, s * 0.58, s * 0.9), WOOL, {"bottom": color.darkened(0.1)})
	var body := bp.part("body", "", Vector3(0, 0.66, -0.1), "")
	body.ball(Vector3.ZERO, Vector3(0.38, 0.35, 0.46), color.lightened(0.12), {"bottom": color.darkened(0.12)})
	for i in 12:
		var a := TAU * i / 12.0
		body.ball(Vector3(sin(a) * 0.33, 0.18 + 0.04 * (i % 2), cos(a) * 0.3 + 0.12), Vector3.ONE * 0.16, WOOL)
	body.crystal(Vector3(0, 0.12, 0.44), Vector3(0, 0.28, 0.56), 0.068, GOLD, {"glow": 0.95})
	var radii := Vector3(0.32, 0.29, 0.29)
	var head := bp.part("head", "", Vector3(0, 1.18, 0.22), "head")
	head.ball(Vector3.ZERO, radii, color.lightened(0.2))
	_fluff(head, Vector3(0, 0.08, -0.04), radii, color, 0.12, 10)
	_face(bp, head, radii, 0.078)
	_ears(bp, radii, color, 0.48, 0.13)
	# Geschwungene goldene Widderhörner und Blitzkrone
	for side: float in [-1.0, 1.0]:
		var pts: Array = []
		var rads: Array = []
		for i in 10:
			var t := float(i) / 9.0
			var a := t * PI * 1.35
			var r := 0.22 * (1.0 - 0.32 * t)
			pts.append(Vector3(side * (0.16 + 0.22 * sin(t * PI * 0.7)), 0.2 + cos(a) * r * 0.85, -sin(a) * r))
			rads.append(lerpf(0.072, 0.02, t))
		head.tube(pts, rads, GOLD, {"glow": 0.4, "gloss": 0.7})
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.32, 0.24, -0.04), "wing", {"side": side, "phase": 0.8})
		for f: Array in [[0.72, 0.48, 0.17], [0.82, 0.18, 0.15], [0.6, -0.08, 0.12]]:
			wing.leaf(Vector3.ZERO, Vector3(side * float(f[0]), float(f[1]), -0.2), float(f[2]), WOOL, {"end": SPARK, "glow": 0.3})
		wing.leaf(Vector3(0, 0.04, 0.02), Vector3(side * 0.56, 0.36, -0.14), 0.08, GOLD, {"glow": 0.8})
	FigureParts.star(head, Vector3(0, 0.42, 0.06), 0.11, GOLD)
	for s: Array in [["leg_l", -1.0, 0.12, 0.0], ["leg_r", 1.0, 0.12, PI], ["leg_bl", -1.0, -0.34, PI], ["leg_br", 1.0, -0.34, 0.0]]:
		var side: float = s[1]
		var leg := FigureParts.leg(bp, s[0], Vector3(side * 0.22, 0.44, s[2]), side, s[3])
		leg.tube([Vector3.ZERO, Vector3(side * 0.02, -0.22, 0.02)], [0.09, 0.072], color)
		leg.ball(Vector3(side * 0.02, -0.25, 0.04), Vector3(0.085, 0.055, 0.105), GOLD, {"gloss": 0.7, "glow": 0.25})
	_spark_tail(bp, Vector3(0, 0.76, -0.54), 1.55)
	var orbit := bp.part("orbit", "", Vector3(0, 0.95, 0), "orbit")
	for i in 4:
		var a := TAU * i / 4.0
		var at := Vector3(cos(a) * 0.84, sin(a * 2.0) * 0.2, sin(a) * 0.66)
		orbit.ball(at, Vector3(0.085, 0.06, 0.075), WOOL, {"glow": 0.25})
		FigureParts.star(orbit, at + Vector3(0, 0.07, 0), 0.045, GOLD)
	HeroStorm.wolkling(bp, 3)
	return bp.finish()
