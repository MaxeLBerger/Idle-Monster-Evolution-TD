class_name ModelKristalling
extends RefCounted
## Steinlinie (Episch): Kristalling -> Edelpanzer -> Prismakoloss.
## Bleibt gleich: putzige Schildkröte mit Kulleraugen und leuchtendem Kristalldom auf dem Rücken.

const SKIN := Color("b8b0d8")
const BELLY := Color("efe4d2")
const SHELL := Color("594c7a")
const CYAN := Color("7af6ff")
const GOLD := Color("ffd96a")
const PINK := Color("ff92e2")
const IRIS := Color("6ef2ff")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _schildi(color)
		2: return _panzer(color)
		_: return _prisma(color)


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, eye: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, SKIN, {"bottom": SKIN.darkened(0.14)})
	m.ball(Vector3(0, -radii.y * 0.18, radii.z * 0.42), Vector3(radii.x * 0.8, radii.y * 0.64, radii.z * 0.62), BELLY)
	var front := Vector3(radii.x * 0.94, radii.y * 0.92, radii.z * 1.07)
	FigureParts.eyes(bp, "head", Vector3.ZERO, front, eye, IRIS, 30.0, 7.0, true)
	FigureParts.cheeks(m, Vector3.ZERO, front, eye * 0.68, Color("f08db4"), 52.0, -14.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, front, eye * 1.2, -20.0)
	return m


static func _legs(bp: FigureBlueprint, spread: float, front: float, back: float, hip: float, size: float) -> void:
	for s: Array in [["leg_l", -1.0, front, 0.0], ["leg_r", 1.0, front, PI], ["leg_bl", -1.0, back, PI], ["leg_br", 1.0, back, 0.0]]:
		var side: float = s[1]
		var leg := FigureParts.leg(bp, s[0], Vector3(side * spread, hip, s[2]), side, s[3])
		leg.rock(Vector3(side * 0.03, -hip * 0.48, 0.02), Vector3(size, hip * 0.56, size * 1.15), SKIN.darkened(0.12), 11 + int(side))
		leg.ball(Vector3(side * 0.04, -hip + size * 0.34, size * 0.4), Vector3(size * 0.95, size * 0.45, size * 1.15), SHELL)


static func _schildi(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.83
	bp.radius = 0.4
	bp.accent = CYAN
	var body := bp.part("body", "", Vector3(0, 0.24, -0.08), "")
	body.rock(Vector3(0, 0.04, 0), Vector3(0.28, 0.21, 0.3), SHELL, 4, {"jitter": 0.08})
	body.ball(Vector3(0, -0.07, 0.02), Vector3(0.24, 0.11, 0.26), BELLY)
	# Drei bunte Babykristalle auf dem Panzer
	body.crystal(Vector3(0, 0.18, -0.02), Vector3(0, 0.56, -0.06), 0.085, color, {"glow": 0.65})
	body.crystal(Vector3(-0.12, 0.15, -0.06), Vector3(-0.24, 0.44, -0.12), 0.06, CYAN, {"glow": 0.75})
	body.crystal(Vector3(0.12, 0.15, -0.06), Vector3(0.24, 0.44, -0.12), 0.06, PINK, {"glow": 0.7})
	var radii := Vector3(0.25, 0.23, 0.24)
	_head(bp, Vector3(0, 0.38, 0.22), radii, 0.076)
	_legs(bp, 0.18, 0.08, -0.22, 0.16, 0.085)
	var tail := bp.part("tail", "", Vector3(0, 0.22, -0.35), "tail")
	tail.crystal(Vector3.ZERO, Vector3(0, 0.08, -0.18), 0.045, CYAN, {"glow": 0.7})
	HeroStone.kristalling(bp, 1)
	return bp.finish()


static func _panzer(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.26
	bp.radius = 0.56
	bp.accent = CYAN
	var body := bp.part("body", "", Vector3(0, 0.4, -0.12), "")
	body.rock(Vector3(0, 0.06, 0), Vector3(0.4, 0.3, 0.44), SHELL, 9, {"jitter": 0.09})
	body.ball(Vector3(0, -0.1, 0.03), Vector3(0.34, 0.15, 0.38), BELLY)
	# Panzerkranz und facettierter Kristalldom
	for i in 10:
		var a := TAU * i / 10.0
		body.rock(Vector3(sin(a) * 0.38, -0.02, cos(a) * 0.42), Vector3(0.1, 0.07, 0.1), SHELL.lightened(0.12), 20 + i, {"jitter": 0.12})
	body.crystal(Vector3(0, 0.24, -0.03), Vector3(0, 0.84, -0.1), 0.135, color, {"glow": 0.75})
	for c: Array in [[-0.17, 0.2, -0.08, -0.36, 0.68, -0.18, 0.09, CYAN], [0.17, 0.2, -0.08, 0.36, 0.68, -0.18, 0.09, PINK],
			[-0.1, 0.22, 0.12, -0.2, 0.58, 0.2, 0.075, GOLD], [0.1, 0.22, 0.12, 0.2, 0.58, 0.2, 0.075, CYAN]]:
		body.crystal(Vector3(c[0], c[1], c[2]), Vector3(c[3], c[4], c[5]), float(c[6]), c[7], {"glow": 0.8})
	var radii := Vector3(0.28, 0.25, 0.27)
	var head := _head(bp, Vector3(0, 0.58, 0.34), radii, 0.078)
	head.crystal(Vector3(0, 0.18, 0.12), Vector3(0, 0.38, 0.22), 0.052, CYAN, {"glow": 0.9})
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var ear := bp.part("ear_" + n, "head", Vector3(side * 0.21, 0.12, -0.02), "ear", {"side": side})
		ear.crystal(Vector3.ZERO, Vector3(side * 0.16, 0.14, -0.08), 0.042, color.lightened(0.25), {"glow": 0.7})
	_legs(bp, 0.28, 0.12, -0.34, 0.28, 0.12)
	var tail := bp.part("tail", "", Vector3(0, 0.36, -0.54), "tail")
	tail.tube([Vector3.ZERO, Vector3(0, 0.04, -0.18)], [0.075, 0.05], SKIN)
	tail.crystal(Vector3(0, 0.04, -0.15), Vector3(0, 0.16, -0.34), 0.065, CYAN, {"glow": 0.85})
	HeroStone.kristalling(bp, 2)
	return bp.finish()


static func _prisma(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.85
	bp.radius = 0.82
	bp.accent = CYAN
	var body := bp.part("body", "", Vector3(0, 0.58, -0.14), "")
	body.rock(Vector3(0, 0.08, 0), Vector3(0.54, 0.4, 0.58), SHELL, 31, {"jitter": 0.09})
	body.ball(Vector3(0, -0.16, 0.04), Vector3(0.45, 0.2, 0.5), BELLY.darkened(0.06))
	for i in 12:
		var a := TAU * i / 12.0
		body.rock(Vector3(sin(a) * 0.52, -0.03, cos(a) * 0.56), Vector3(0.13, 0.09, 0.13), SHELL.lightened(0.14), 40 + i, {"jitter": 0.12})
	# Strahlende Prismen-Kathedrale auf dem Rückenpanzer
	body.crystal(Vector3(0, 0.34, -0.04), Vector3(0, 1.26, -0.12), 0.19, color.lightened(0.15), {"glow": 0.88})
	var gems: Array = [
		[-0.24, 0.3, -0.06, -0.52, 1.04, -0.16, 0.13, CYAN],
		[0.24, 0.3, -0.06, 0.52, 1.04, -0.16, 0.13, PINK],
		[-0.18, 0.32, 0.16, -0.38, 0.9, 0.28, 0.11, GOLD],
		[0.18, 0.32, 0.16, 0.38, 0.9, 0.28, 0.11, CYAN],
		[-0.2, 0.28, -0.28, -0.42, 0.86, -0.5, 0.11, PINK],
		[0.2, 0.28, -0.28, 0.42, 0.86, -0.5, 0.11, GOLD],
		[0.0, 0.28, -0.34, 0.0, 0.92, -0.62, 0.12, CYAN],
	]
	for c: Array in gems:
		body.crystal(Vector3(c[0], c[1], c[2]), Vector3(c[3], c[4], c[5]), float(c[6]), c[7], {"glow": 0.85})
	var radii := Vector3(0.31, 0.27, 0.29)
	var head := _head(bp, Vector3(0, 0.82, 0.48), radii, 0.078)
	# Prismenkrone auf der Stirn
	head.crystal(Vector3(0, 0.2, 0.12), Vector3(0, 0.5, 0.22), 0.068, GOLD, {"glow": 1.0})
	for side: float in [-1.0, 1.0]:
		head.crystal(Vector3(side * 0.12, 0.19, 0.08), Vector3(side * 0.26, 0.42, 0.14), 0.05, CYAN, {"glow": 0.95})
		var n := "l" if side < 0.0 else "r"
		var ear := bp.part("ear_" + n, "head", Vector3(side * 0.24, 0.12, -0.03), "ear", {"side": side})
		ear.crystal(Vector3.ZERO, Vector3(side * 0.24, 0.18, -0.1), 0.055, PINK, {"glow": 0.85})
	_legs(bp, 0.4, 0.18, -0.44, 0.42, 0.165)
	for name: String in ["leg_l", "leg_r"]:
		var fore: FigureMesh = bp.parts[name]["mesh"]
		var side: float = bp.parts[name]["side"]
		fore.crystal(Vector3(side * 0.12, -0.12, 0.04), Vector3(side * 0.28, 0.08, 0.08), 0.052, CYAN, {"glow": 0.8})
	var tail := bp.part("tail", "", Vector3(0, 0.5, -0.7), "tail")
	tail.tube([Vector3.ZERO, Vector3(0, 0.05, -0.24)], [0.1, 0.068], SKIN)
	tail.crystal(Vector3(0, 0.05, -0.2), Vector3(0, 0.22, -0.46), 0.09, GOLD, {"glow": 0.95})
	var orbit := bp.part("orbit", "", Vector3(0, 1.05, -0.08), "orbit")
	var cols: Array = [CYAN, GOLD, PINK, color.lightened(0.25)]
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		var at := Vector3(cos(a) * 0.92, sin(a * 2.0) * 0.18, sin(a) * 0.74)
		orbit.crystal(at - Vector3(0, 0.09, 0), at + Vector3(0, 0.12, 0), 0.05, cols[i], {"glow": 0.95})
	HeroStone.kristalling(bp, 3)
	return bp.finish()
