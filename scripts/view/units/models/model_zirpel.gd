class_name ModelZirpel
extends RefCounted
## Sturmlinie: Zirpel -> Donnerkäfer -> Gewitterhorn.
## Bleibt gleich: gelber Käferpanzer mit dunkler Naht, Fühler mit Funkenkugeln, Flirrflügel.

const DARK := Color("4b3450")
const BELLY := Color("fff0b4")
const SPARK := Color("8ff0ff")
const WING := Color("d9f6ff")
const IRIS := Color("4fd8ff")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _zirpe(color)
		2: return _donner(color)
		_: return _gewitter(color)


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, color: Color, eye: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, color, {"gloss": 0.55})
	m.ball(Vector3(0, -radii.y * 0.2, radii.z * 0.42), Vector3(radii.x * 0.78, radii.y * 0.62, radii.z * 0.64), BELLY)
	var front := Vector3(radii.x * 0.95, radii.y * 0.95, radii.z * 1.08)
	FigureParts.eyes(bp, "head", Vector3.ZERO, front, eye, IRIS, 29.0, 8.0)
	FigureParts.cheeks(m, Vector3.ZERO, front, eye * 0.66, Color("ff9a5c"), 54.0, -15.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, front, eye * 1.2, -20.0)
	return m


static func _antennae(bp: FigureBlueprint, radii: Vector3, length: float, zigzag: float) -> void:
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var a := bp.part("antenna_" + n, "head", Vector3(side * radii.x * 0.4, radii.y * 0.8, 0.02), "sway", {"side": side, "phase": side})
		var tip := Vector3(side * length * 0.7, length, 0.03)
		var points: Array = [Vector3.ZERO, tip * 0.36 + Vector3(-side * zigzag, zigzag, 0), tip * 0.64 + Vector3(side * zigzag, -zigzag, 0), tip]
		a.tube(points, [0.022, 0.018, 0.016, 0.014], DARK, {"sides": 6, "steps": 1 if zigzag > 0.0 else 4})
		a.ball(tip, Vector3.ONE * (0.042 + length * 0.04), SPARK, {"glow": 0.9})


## Zickzack-Blitz als leuchtende Zeichnung.
static func _bolt(m: FigureMesh, points: Array, thick: float) -> void:
	var radii: Array = []
	for i in points.size():
		radii.append(thick * (1.0 - 0.6 * float(i) / (points.size() - 1)))
	m.tube(points, radii, SPARK, {"glow": 0.85, "sides": 5, "steps": 1})


static func _shell(m: FigureMesh, radii: Vector3, color: Color) -> void:
	m.ball(Vector3.ZERO, radii, color, {"gloss": 0.75, "bottom": color.darkened(0.25)})
	# Naht in der Mitte und Punkte auf den Flügeldecken
	var seam: Array = []
	var widths: Array = []
	for i in 9:
		var a := lerpf(0.1, 0.96, i / 8.0) * PI
		seam.append(Vector3(0, sin(a) * radii.y * 1.005, cos(a) * radii.z * 1.005))
		widths.append(radii.x * 0.055)
	m.tube(seam, widths, DARK, {"sides": 6, "steps": 1})
	for side: float in [-1.0, 1.0]:
		for d: Array in [[112, 34, 0.17], [63, 30, 0.12], [152, 24, 0.11]]:
			var at := FigureParts.on_surface(Vector3.ZERO, radii, side * float(d[0]), d[1], 0.985)
			var s := radii.x * float(d[2])
			m.ball(at["pos"], Vector3(s, s, s * 0.35), DARK, {"rot": at["rot"], "gloss": 0.6, "seg": 10, "rings": 8})


static func _wings(bp: FigureBlueprint, parent: String, at: Vector3, length: float, width: float) -> void:
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var w := bp.part("wing_" + n, parent, Vector3(at.x * side, at.y, at.z), "wing", {"side": side, "phase": 1.0})
		w.leaf(Vector3.ZERO, Vector3(side * length, length * 0.42, -length * 0.42), width, WING, {"glow": 0.2, "flat": 0.9, "gloss": 0.8, "profile": [0.2, 0.75, 1.0, 0.9, 0.2]})
		w.tube([Vector3.ZERO, Vector3(side * length * 0.9, length * 0.39, -length * 0.37)], [0.014, 0.006], SPARK, {"glow": 0.6, "sides": 5})


static func _legs(bp: FigureBlueprint, spread: float, height: float, thick: float, zs: Array) -> void:
	for i in zs.size():
		for side: float in [-1.0, 1.0]:
			var name := "leg_%d%s" % [i, "l" if side < 0.0 else "r"]
			var leg := FigureParts.leg(bp, name, Vector3(side * spread, height, zs[i]), side, PI * ((i + (0 if side < 0.0 else 1)) % 2))
			var knee := Vector3(side * height * 0.55, height * 0.08, 0.02)
			var foot := Vector3(side * height * 0.7, -height + thick, 0.06)
			leg.tube([Vector3.ZERO, knee, foot], [thick * 1.1, thick, thick * 0.8], DARK, {"sides": 8, "steps": 2})
			leg.ball(foot + Vector3(0, 0, thick * 0.5), Vector3(thick * 1.25, thick, thick * 1.5), DARK.lightened(0.1))


static func _zirpe(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.86
	bp.radius = 0.4
	bp.accent = SPARK
	var body := bp.part("body", "", Vector3(0, 0.32, -0.1), "")
	_shell(body, Vector3(0.28, 0.24, 0.29), color)
	var radii := Vector3(0.26, 0.23, 0.21)
	_head(bp, Vector3(0, 0.43, 0.17), radii, color, 0.078)
	_antennae(bp, radii, 0.3, 0.0)
	_wings(bp, "body", Vector3(0.09, 0.2, -0.02), 0.34, 0.11)
	_legs(bp, 0.17, 0.2, 0.038, [0.06, -0.2])
	HeroStorm.zirpel(bp, 1)
	return bp.finish()


static func _donner(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.28
	bp.radius = 0.6
	bp.accent = SPARK
	var body := bp.part("body", "", Vector3(0, 0.55, -0.19), "")
	_shell(body, Vector3(0.39, 0.34, 0.42), color)
	body.ball(Vector3(0, -0.14, 0.08), Vector3(0.3, 0.2, 0.36), BELLY.darkened(0.08))
	for side: float in [-1.0, 1.0]:
		_bolt(body, [Vector3(side * 0.14, 0.34, 0.02), Vector3(side * 0.27, 0.27, -0.1), Vector3(side * 0.18, 0.27, -0.17), Vector3(side * 0.28, 0.17, -0.3)], 0.03)
	var radii := Vector3(0.29, 0.26, 0.24)
	var m := _head(bp, Vector3(0, 0.74, 0.27), radii, color, 0.08)
	# Nashorn mit geladener Spitze
	m.tube([Vector3(0, 0.17, 0.14), Vector3(0, 0.33, 0.27), Vector3(0, 0.52, 0.25)], [0.085, 0.052, 0.02], DARK, {"gloss": 0.7})
	m.ball(Vector3(0, 0.54, 0.248), Vector3.ONE * 0.04, SPARK, {"glow": 1.0})
	_antennae(bp, radii, 0.36, 0.045)
	_wings(bp, "body", Vector3(0.14, 0.27, -0.02), 0.56, 0.18)
	_legs(bp, 0.27, 0.34, 0.052, [0.14, -0.14, -0.41])
	HeroStorm.zirpel(bp, 2)
	return bp.finish()


static func _gewitter(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.9
	bp.radius = 0.8
	bp.accent = SPARK
	bp.hover = 0.16
	var body := bp.part("body", "", Vector3(0, 0.66, -0.2), "")
	_shell(body, Vector3(0.46, 0.41, 0.48), color)
	body.ball(Vector3(0, -0.16, 0.1), Vector3(0.36, 0.25, 0.42), BELLY.darkened(0.1))
	for i in 3:
		body.ball(Vector3(0, -0.33 + i * 0.035, -0.04 - i * 0.14), Vector3(0.21 - i * 0.04, 0.07, 0.07), SPARK, {"glow": 0.8})
	for side: float in [-1.0, 1.0]:
		_bolt(body, [Vector3(side * 0.16, 0.41, 0.04), Vector3(side * 0.34, 0.31, -0.1), Vector3(side * 0.22, 0.32, -0.19), Vector3(side * 0.36, 0.18, -0.34)], 0.038)
		# Aufgeklappte Flügeldecken
		var deck := bp.part("deck_" + ("l" if side < 0.0 else "r"), "body", Vector3(side * 0.26, 0.24, -0.04), "wing", {"side": side})
		deck.leaf(Vector3.ZERO, Vector3(side * 0.62, 0.48, -0.2), 0.23, color, {"up": Vector3.BACK, "gloss": 0.75, "flat": 0.72, "end": Color("ff9d2e"), "bend": Vector3(0, 0.1, 0)})
		deck.tube([Vector3(0, 0.02, 0.05), Vector3(side * 0.34, 0.36, -0.04), Vector3(side * 0.6, 0.47, -0.16)], [0.035, 0.027, 0.012], DARK, {"sides": 6})
	_wings(bp, "body", Vector3(0.2, 0.22, -0.12), 0.95, 0.27)
	var radii := Vector3(0.3, 0.27, 0.26)
	var m := _head(bp, Vector3(0, 1.06, 0.28), radii, color, 0.078)
	# Gegabeltes Donnerhorn
	m.tube([Vector3(0, 0.2, 0.08), Vector3(0, 0.45, 0.2), Vector3(0, 0.66, 0.19)], [0.12, 0.085, 0.065], DARK, {"gloss": 0.7})
	for side: float in [-1.0, 1.0]:
		m.tube([Vector3(0, 0.62, 0.19), Vector3(side * 0.2, 0.76, 0.17), Vector3(side * 0.25, 0.97, 0.12)], [0.065, 0.045, 0.016], DARK, {"gloss": 0.7})
		m.ball(Vector3(side * 0.252, 0.99, 0.117), Vector3.ONE * 0.048, SPARK, {"glow": 1.0})
		m.crystal(Vector3(side * 0.19, 0.15, 0.04), Vector3(side * 0.44, 0.38, 0.0), 0.05, SPARK, {"glow": 0.8})
	m.tube([Vector3(0, -0.19, 0.19), Vector3(0, -0.18, 0.37), Vector3(0, -0.08, 0.44)], [0.06, 0.042, 0.016], DARK, {"gloss": 0.7})
	_antennae(bp, radii, 0.4, 0.055)
	_legs(bp, 0.32, 0.42, 0.064, [0.18, -0.16, -0.48])
	var orbit := bp.part("orbit", "", Vector3(0, 0.85, -0.05), "orbit")
	for i in 3:
		var a := TAU * i / 3.0
		var at := Vector3(cos(a) * 0.95, sin(a * 2.0) * 0.2, sin(a) * 0.75)
		_bolt(orbit, [at + Vector3(0.04, 0.14, 0), at + Vector3(-0.04, 0.02, 0), at + Vector3(0.035, 0.0, 0), at + Vector3(-0.03, -0.13, 0)], 0.028)
	HeroStorm.zirpel(bp, 3)
	return bp.finish()
