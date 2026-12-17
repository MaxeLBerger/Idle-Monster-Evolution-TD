class_name ModelPerling
extends RefCounted
## Wasserlinie (Episch): Perling -> Korallenotter -> Gezeitenfürst.
## Bleibt gleich: kugelrunder Seeotter mit hellem Lätzchen, Stupsnase, Muschelzier und Leuchtperle.

const BELLY := Color("fff5e4")
const CORAL := Color("f57d8a")
const PEARL := Color("7ce8ff")
const PEARL_CORE := Color("e8ffff")
const DEEP := Color("1d6f7a")
const NOSE := Color("3b2838")
const IRIS := Color("3de0f5")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _baby(color)
		2: return _otter(color)
		_: return _fuerst(color)


## Fächerförmige Jakobsmuschel aus gerippten Blättern.
static func _shell(m: FigureMesh, at: Vector3, size: float, tilt: Vector3, tint: Color = CORAL) -> void:
	var basis := Basis.from_euler(tilt * (PI / 180.0))
	m.ball(at, Vector3.ONE * size * 0.24, tint.darkened(0.1), {"gloss": 0.45})
	for i in 7:
		var a := lerpf(-0.95, 0.95, float(i) / 6.0)
		var tip := basis * Vector3(sin(a) * size, cos(a) * size * 0.92, 0.04 * size)
		m.leaf(at, at + tip, size * 0.2, tint.lightened(0.08 * (i % 2)), {"up": basis.z, "gloss": 0.45, "flat": 0.72})


static func _pearl(m: FigureMesh, at: Vector3, size: float) -> void:
	m.ball(at, Vector3.ONE * size, PEARL, {"glow": 0.32, "gloss": 0.95, "bottom": Color("3bb4d8")})
	m.ball(at + Vector3(size * 0.32, size * 0.34, size * 0.74), Vector3.ONE * size * 0.26, PEARL_CORE, {"glow": 0.85, "seg": 8, "rings": 6})


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, color: Color, eye: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, color, {"gloss": 0.35})
	m.ball(Vector3(0, -radii.y * 0.16, radii.z * 0.42), Vector3(radii.x * 0.82, radii.y * 0.68, radii.z * 0.62), BELLY)
	# Pausbäckige Otter-Schnauze mit Schnurrhaaren
	for side: float in [-1.0, 1.0]:
		m.ball(Vector3(side * radii.x * 0.2, -radii.y * 0.24, radii.z * 0.92), Vector3(radii.x * 0.24, radii.y * 0.19, radii.z * 0.2), Color.WHITE)
		for w in 2:
			var wy := -radii.y * (0.2 + 0.1 * w)
			m.tube([Vector3(side * radii.x * 0.34, wy, radii.z * 0.92), Vector3(side * radii.x * 0.78, wy - 0.02 + 0.03 * w, radii.z * 0.78)],
					[0.011, 0.006], Color.WHITE, {"sides": 5})
		var n := "l" if side < 0.0 else "r"
		var ear := bp.part("ear_" + n, "head", Vector3(side * radii.x * 0.82, radii.y * 0.56, -0.02), "ear", {"side": side})
		ear.ball(Vector3(side * 0.03, 0.03, 0), Vector3(0.085, 0.085, 0.055), color.darkened(0.08))
		ear.ball(Vector3(side * 0.03, 0.03, 0.025), Vector3(0.05, 0.05, 0.03), CORAL.lightened(0.2))
	m.ball(Vector3(0, -radii.y * 0.12, radii.z * 1.05), Vector3(0.058, 0.044, 0.042), NOSE, {"gloss": 0.85})
	var front := Vector3(radii.x * 0.94, radii.y * 0.92, radii.z * 1.07)
	FigureParts.eyes(bp, "head", Vector3.ZERO, front, eye, IRIS, 29.0, 10.0)
	FigureParts.cheeks(m, Vector3.ZERO, front, eye * 0.68, CORAL.lightened(0.15), 52.0, -14.0)
	FigureParts.smile(bp, "head", Vector3(0, -radii.y * 0.06, 0.04), front, eye * 1.05, -24.0)
	return m


static func _baby(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.86
	bp.radius = 0.38
	bp.accent = PEARL
	var body := bp.part("body", "", Vector3(0, 0.24, -0.03), "")
	body.ball(Vector3.ZERO, Vector3(0.24, 0.22, 0.23), color, {"bottom": DEEP})
	body.ball(Vector3(0, -0.01, 0.11), Vector3(0.18, 0.18, 0.15), BELLY)
	var orb := bp.part("pearl", "body", Vector3(0, 0.0, 0.27), "float")
	_shell(orb, Vector3(0, -0.05, -0.02), 0.12, Vector3(72, 0, 0), CORAL)
	_pearl(orb, Vector3(0, 0.02, 0.01), 0.078)
	var radii := Vector3(0.3, 0.27, 0.27)
	var head := _head(bp, Vector3(0, 0.51, 0.04), radii, color, 0.082)
	_shell(head, Vector3(-0.08, radii.y * 0.88, -0.02), 0.17, Vector3(-22, 12, 18))
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.21, 0.3, 0.08), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * -0.05, -0.05, 0.15)], [0.062, 0.055], color.darkened(0.06))
		var foot := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.13, 0.1, 0.03), side, 0.0 if side < 0.0 else PI)
		foot.ball(Vector3(side * 0.02, -0.05, 0.05), Vector3(0.105, 0.05, 0.135), DEEP)
	var tail := bp.part("tail", "", Vector3(0, 0.18, -0.22), "tail")
	tail.leaf(Vector3.ZERO, Vector3(0, 0.04, -0.26), 0.11, DEEP, {"flat": 0.72, "end": color.lightened(0.15)})
	HeroWater.perling(bp, 1)
	return bp.finish()


static func _otter(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.28
	bp.radius = 0.52
	bp.accent = PEARL
	var body := bp.part("body", "", Vector3(0, 0.44, -0.04), "")
	body.ball(Vector3.ZERO, Vector3(0.28, 0.34, 0.26), color, {"bottom": DEEP})
	body.ball(Vector3(0, -0.02, 0.13), Vector3(0.21, 0.27, 0.16), BELLY)
	for side: float in [-1.0, 1.0]:
		_shell(body, Vector3(side * 0.26, 0.2, 0.02), 0.19, Vector3(15, side * -55, side * -35))
	var orb := bp.part("pearl", "body", Vector3(0, 0.05, 0.33), "float")
	_shell(orb, Vector3(0, -0.06, -0.02), 0.15, Vector3(72, 0, 0), CORAL)
	_pearl(orb, Vector3(0, 0.02, 0.01), 0.095)
	var radii := Vector3(0.31, 0.27, 0.28)
	var head := _head(bp, Vector3(0, 0.9, 0.06), radii, color, 0.082)
	# Korallenkrönchen
	for side: float in [-1.0, 1.0]:
		head.tube([Vector3(side * 0.1, 0.22, 0.02), Vector3(side * 0.2, 0.36, -0.02), Vector3(side * 0.24, 0.45, -0.03)],
				[0.04, 0.03, 0.02], CORAL)
		head.tube([Vector3(side * 0.17, 0.32, -0.01), Vector3(side * 0.3, 0.37, 0.01)], [0.025, 0.018], CORAL)
	_pearl(head, Vector3(0, 0.28, 0.12), 0.052)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.27, 0.58, 0.06), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.06, -0.1, 0.16), Vector3(side * -0.04, -0.14, 0.26)], [0.078, 0.066, 0.06], color)
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.16, 0.2, 0.01), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(side * 0.03, -0.13, 0.03)], [0.1, 0.085], DEEP)
		leg.ball(Vector3(side * 0.04, -0.15, 0.09), Vector3(0.12, 0.05, 0.16), DEEP)
	var tail := bp.part("tail", "", Vector3(0, 0.26, -0.24), "tail")
	tail.leaf(Vector3.ZERO, Vector3(0, 0.08, -0.44), 0.16, color.darkened(0.1), {"flat": 0.72, "end": PEARL})
	HeroWater.perling(bp, 2)
	return bp.finish()


static func _fuerst(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.86
	bp.radius = 0.76
	bp.accent = PEARL
	var body := bp.part("body", "", Vector3(0, 0.66, -0.04), "")
	body.ball(Vector3.ZERO, Vector3(0.37, 0.46, 0.34), color, {"bottom": DEEP})
	body.ball(Vector3(0, -0.02, 0.17), Vector3(0.27, 0.36, 0.2), BELLY)
	# Großer Muschelschild auf dem Rücken und Wellenmantel
	_shell(body, Vector3(0, 0.06, -0.3), 0.58, Vector3(-16, 180, 0), CORAL)
	for side: float in [-1.0, 1.0]:
		_shell(body, Vector3(side * 0.36, 0.3, 0.02), 0.25, Vector3(16, side * -55, side * -32))
		for i in 3:
			body.leaf(Vector3(side * 0.26, 0.16 - i * 0.15, -0.16), Vector3(side * 0.66, -0.12 - i * 0.14, -0.32),
					0.13, color.lightened(0.18), {"end": PEARL, "glow": 0.3, "bend": Vector3(0, 0.07, 0)})
	var orb := bp.part("pearl", "body", Vector3(0, 0.08, 0.42), "float")
	_shell(orb, Vector3(0, -0.08, -0.03), 0.2, Vector3(72, 0, 0), CORAL)
	_pearl(orb, Vector3(0, 0.03, 0.02), 0.125)
	var radii := Vector3(0.32, 0.28, 0.29)
	var head := _head(bp, Vector3(0, 1.24, 0.08), radii, color, 0.08)
	# Korallen- und Perlenkrone
	_shell(head, Vector3(0, 0.25, 0.02), 0.26, Vector3(-12, 0, 0), CORAL.lightened(0.1))
	_pearl(head, Vector3(0, 0.34, 0.1), 0.068)
	for side: float in [-1.0, 1.0]:
		head.tube([Vector3(side * 0.16, 0.22, -0.02), Vector3(side * 0.32, 0.42, -0.05), Vector3(side * 0.36, 0.58, -0.06)],
				[0.05, 0.036, 0.02], CORAL, {"glow": 0.2})
		head.tube([Vector3(side * 0.26, 0.36, -0.04), Vector3(side * 0.46, 0.44, -0.02)], [0.03, 0.018], CORAL)
		_pearl(head, Vector3(side * 0.36, 0.6, -0.06), 0.04)
		var n := "l" if side < 0.0 else "r"
		var arm := bp.part("arm_" + n, "", Vector3(side * 0.37, 0.88, 0.06), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.1, -0.16, 0.18), Vector3(side * -0.02, -0.24, 0.34)], [0.1, 0.086, 0.078], color)
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.22, 0.28, 0.0), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(side * 0.03, -0.2, 0.03)], [0.135, 0.115], DEEP)
		leg.ball(Vector3(side * 0.05, -0.23, 0.11), Vector3(0.15, 0.065, 0.2), DEEP)
	var tail := bp.part("tail", "", Vector3(0, 0.34, -0.32), "tail")
	tail.leaf(Vector3.ZERO, Vector3(0, 0.12, -0.62), 0.22, color.darkened(0.1), {"flat": 0.72, "end": PEARL, "glow": 0.2})
	var orbit := bp.part("orbit", "", Vector3(0, 0.96, 0), "orbit")
	for i in 5:
		var a := TAU * i / 5.0
		_pearl(orbit, Vector3(cos(a) * 0.84, sin(a * 2.0) * 0.22, sin(a) * 0.66), 0.055 + 0.012 * (i % 2))
	HeroWater.perling(bp, 3)
	return bp.finish()
