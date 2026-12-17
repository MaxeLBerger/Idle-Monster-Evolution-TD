class_name ModelGlutfunk
extends RefCounted
## Feuerlinie: Glutfunk -> Glutfuchs -> Sonnenwolf.
## Bleibt gleich: große Spitzohren mit dunklen Enden, helle Schnauze, Flammenschweif.

const CREAM := Color("fff0d0")
const DARK := Color("6e2c28")
const GOLD := Color("ffc23a")
const IRIS := Color("ffb02e")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _funke(color)
		2: return _fuchs(color)
		_: return _wolf(color)


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, color: Color, eye: float, muzzle: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, color)
	# Helle Wangen und Schnauze
	for side: float in [-1.0, 1.0]:
		m.ball(Vector3(side * radii.x * 0.42, -radii.y * 0.34, radii.z * 0.55), Vector3(radii.x * 0.48, radii.y * 0.42, radii.z * 0.44), CREAM)
		m.leaf(Vector3(side * radii.x * 0.68, -radii.y * 0.3, radii.z * 0.2), Vector3(side * radii.x * 1.36, -radii.y * 0.52, radii.z * 0.02), radii.y * 0.3, CREAM, {"up": Vector3.BACK})
		m.leaf(Vector3(side * radii.x * 0.72, -radii.y * 0.05, radii.z * 0.1), Vector3(side * radii.x * 1.3, -radii.y * 0.1, -radii.z * 0.1), radii.y * 0.24, color, {"up": Vector3.BACK})
	var mz := Vector3(0, -radii.y * 0.3, radii.z * 0.88)
	m.ball(mz, Vector3(radii.x * 0.38, radii.y * 0.3, radii.z * muzzle), CREAM)
	var tip := mz + Vector3(0, radii.y * 0.14, radii.z * muzzle * 0.86)
	m.ball(tip, Vector3(radii.x * 0.13, radii.y * 0.11, radii.z * 0.09), DARK, {"gloss": 0.8})
	FigureParts.eyes(bp, "head", Vector3.ZERO, radii, eye, IRIS, 29.0, 9.0)
	FigureParts.smile(bp, "head", mz, Vector3(radii.x * 0.38, radii.y * 0.3, radii.z * muzzle), radii.x * 0.3, -26.0)
	return m


static func _ears(bp: FigureBlueprint, radii: Vector3, color: Color, length: float, wide: float) -> void:
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var ear := bp.part("ear_" + n, "head", Vector3(side * radii.x * 0.55, radii.y * 0.68, -radii.z * 0.05), "ear", {"side": side})
		var tip := Vector3(side * length * 0.46, length * 0.95, -length * 0.08)
		var profile: Array = [0.95, 1.0, 0.8, 0.45, 0.06]
		ear.leaf(Vector3.ZERO, tip, wide, color, {"up": Vector3.BACK, "profile": profile, "flat": 0.6, "sides": 10})
		ear.leaf(Vector3(0, length * 0.1, wide * 0.3), tip * 0.72 + Vector3(0, 0, wide * 0.3), wide * 0.55, CREAM, {"up": Vector3.BACK, "profile": profile})
		ear.leaf(tip * 0.62, tip * 1.06, wide * 0.52, DARK, {"up": Vector3.BACK, "profile": [1.0, 0.85, 0.55, 0.05], "flat": 0.55})


static func _legs(bp: FigureBlueprint, spread: float, front: float, back: float, hip: float, thick: float, color: Color) -> void:
	var spots: Array = [["leg_l", -1.0, front, 0.0], ["leg_r", 1.0, front, PI], ["leg_bl", -1.0, back, PI], ["leg_br", 1.0, back, 0.0]]
	for s: Array in spots:
		var m := FigureParts.leg(bp, s[0], Vector3(float(s[1]) * spread, hip, s[2]), s[1], s[3])
		var foot := Vector3(float(s[1]) * spread * 0.12, -hip + thick * 0.8, 0.02)
		m.tube([Vector3.ZERO, foot * 0.55 + Vector3(0, 0, -0.01), foot], [thick * 1.2, thick * 0.85, thick * 0.8], color)
		m.tube([foot * 0.6, foot], [thick * 0.9, thick * 0.86], DARK)
		m.ball(foot + Vector3(0, -thick * 0.2, thick * 0.45), Vector3(thick * 1.1, thick * 0.65, thick * 1.35), DARK)


## Buschiger Schwanz mit Flamme an der Spitze.
static func _tail(bp: FigureBlueprint, name: String, at: Vector3, points: Array, radii: Array, color: Color, flame: float, phase: float) -> void:
	var t := bp.part(name, "", at, "tail", {"phase": phase})
	t.tube(points, radii, color, {"end": GOLD, "sides": 12})
	var f := bp.part(name + "_flame", name, points[points.size() - 1], "flame", {"phase": phase})
	FigureParts.flame(f, Vector3(0, -flame * 0.35, 0), flame)


static func _funke(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.92
	bp.radius = 0.36
	bp.accent = GOLD
	var body := bp.part("body", "", Vector3(0, 0.24, -0.08), "")
	body.ball(Vector3.ZERO, Vector3(0.2, 0.18, 0.23), color)
	body.ball(Vector3(0, -0.02, 0.11), Vector3(0.14, 0.14, 0.13), CREAM)
	var radii := Vector3(0.31, 0.26, 0.26)
	var m := _head(bp, Vector3(0, 0.49, 0.06), radii, color, 0.08, 0.34)
	FigureParts.cheeks(m, Vector3.ZERO, radii, 0.05, Color("ff8a70"), 50.0, -6.0)
	_ears(bp, radii, color, 0.32, 0.12)
	var tuft := bp.part("tuft", "head", Vector3(0, radii.y * 0.82, 0.04), "flame", {"phase": 2.0})
	FigureParts.flame(tuft, Vector3.ZERO, 0.075)
	_legs(bp, 0.12, 0.07, -0.19, 0.17, 0.055, color)
	_tail(bp, "tail", Vector3(0, 0.25, -0.27), [Vector3.ZERO, Vector3(0, 0.06, -0.15), Vector3(0, 0.24, -0.19)], [0.06, 0.11, 0.075], color, 0.11, 0.0)
	HeroFire.glutfunk(bp, 1)
	return bp.finish()


static func _fuchs(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.34
	bp.radius = 0.5
	bp.accent = GOLD
	var body := bp.part("body", "", Vector3(0, 0.5, -0.17), "")
	body.ball(Vector3.ZERO, Vector3(0.24, 0.24, 0.38), color, {"rot": Vector3(-10, 0, 0)})
	body.ball(Vector3(0, 0.1, 0.24), Vector3(0.23, 0.27, 0.22), color)
	body.ball(Vector3(0, -0.06, 0.04), Vector3(0.19, 0.17, 0.34), CREAM, {"rot": Vector3(-10, 0, 0)})
	# Brustkrause
	for i in 7:
		var x := (i - 3) * 0.075
		body.leaf(Vector3(x * 0.7, 0.19, 0.38 - absf(x) * 0.3), Vector3(x * 1.35, -0.06 + absf(x) * 0.5, 0.47 - absf(x) * 0.55), 0.075, CREAM, {"up": Vector3.BACK, "bend": Vector3(0, 0, 0.04)})
	var radii := Vector3(0.31, 0.26, 0.27)
	_head(bp, Vector3(0, 0.89, 0.2), radii, color, 0.08, 0.48)
	_ears(bp, radii, color, 0.45, 0.14)
	var tuft := bp.part("tuft", "head", Vector3(0, radii.y * 0.84, 0.06), "flame", {"phase": 2.0})
	FigureParts.flame(tuft, Vector3.ZERO, 0.085)
	_legs(bp, 0.19, 0.1, -0.4, 0.4, 0.07, color)
	_tail(bp, "tail", Vector3(0, 0.54, -0.5), [Vector3.ZERO, Vector3(0, 0.02, -0.26), Vector3(0, 0.26, -0.4), Vector3(0, 0.56, -0.32)], [0.09, 0.2, 0.19, 0.07], color, 0.17, 0.0)
	HeroFire.glutfunk(bp, 2)
	return bp.finish()


static func _wolf(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.85
	bp.radius = 0.72
	bp.accent = GOLD
	var body := bp.part("body", "", Vector3(0, 0.74, -0.2), "")
	body.ball(Vector3.ZERO, Vector3(0.33, 0.33, 0.52), color, {"rot": Vector3(-14, 0, 0)})
	body.ball(Vector3(0, 0.14, 0.32), Vector3(0.34, 0.4, 0.3), color)
	body.ball(Vector3(0, -0.07, 0.07), Vector3(0.27, 0.24, 0.45), CREAM, {"rot": Vector3(-14, 0, 0)})
	for i in 7:
		var x := (i - 3) * 0.1
		body.leaf(Vector3(x * 0.7, 0.3, 0.55 - absf(x) * 0.35), Vector3(x * 1.3, -0.1 + absf(x) * 0.55, 0.67 - absf(x) * 0.65), 0.1, CREAM, {"up": Vector3.BACK, "bend": Vector3(0, 0, 0.06)})
	body.crystal(Vector3(0, 0.08, 0.66), Vector3(0, 0.24, 0.74), 0.07, Color("ffe35c"), {"glow": 0.9})
	var radii := Vector3(0.31, 0.27, 0.28)
	var m := _head(bp, Vector3(0, 1.34, 0.34), radii, color, 0.076, 0.55)
	_ears(bp, radii, color, 0.5, 0.15)
	m.crystal(Vector3(0, radii.y * 0.62, radii.z * 0.8), Vector3(0, radii.y * 1.24, radii.z * 0.86), 0.055, Color("fff08a"), {"glow": 1.0})
	for side: float in [-1.0, 1.0]:
		m.leaf(Vector3(side * 0.05, radii.y * 0.6, radii.z * 0.8), Vector3(side * 0.22, radii.y * 0.82, radii.z * 0.45), 0.03, GOLD, {"glow": 0.5, "up": Vector3.BACK})
	# Sonnenmähne: Strahlenkranz aus Flammen hinter dem Kopf
	var mane := bp.part("mane", "", Vector3(0, 1.28, 0.1), "spin")
	mane.ball(Vector3(0, 0, -0.02), Vector3(0.4, 0.4, 0.17), color.lightened(0.05))
	for i in 14:
		var a := TAU * i / 14.0 + PI * 0.5
		var dir := Vector3(cos(a), sin(a), 0)
		var long := 0.66 if i % 2 == 0 else 0.54
		var col := GOLD if i % 2 == 0 else Color("ff8a26")
		mane.leaf(dir * 0.24 + Vector3(0, 0, -0.03), dir * long + Vector3(0, 0, -0.17), 0.12, col, {"glow": 0.3, "up": Vector3.BACK, "profile": [0.7, 1.0, 0.75, 0.4, 0.04], "bend": Vector3(-dir.y, dir.x, 0) * 0.07})
	_legs(bp, 0.27, 0.12, -0.52, 0.6, 0.095, color)
	for name: String in ["leg_l", "leg_r", "leg_bl", "leg_br"]:
		var paw: FigureMesh = bp.parts[name]["mesh"]
		var side: float = bp.parts[name]["side"]
		paw.tube([Vector3(side * 0.03, -0.42, 0.01), Vector3(side * 0.032, -0.47, 0.015)], [0.11, 0.105], GOLD, {"gloss": 0.7, "glow": 0.2})
	_tail(bp, "tail", Vector3(0, 0.86, -0.66), [Vector3.ZERO, Vector3(0, 0.1, -0.28), Vector3(0, 0.42, -0.42), Vector3(0, 0.82, -0.3)], [0.09, 0.19, 0.18, 0.07], color, 0.19, 0.0)
	_tail(bp, "tail_l", Vector3(-0.1, 0.78, -0.64), [Vector3.ZERO, Vector3(-0.24, 0.0, -0.26), Vector3(-0.53, 0.22, -0.32), Vector3(-0.68, 0.52, -0.2)], [0.08, 0.16, 0.15, 0.06], color, 0.15, 1.7)
	_tail(bp, "tail_r", Vector3(0.1, 0.78, -0.64), [Vector3.ZERO, Vector3(0.24, 0.0, -0.26), Vector3(0.53, 0.22, -0.32), Vector3(0.68, 0.52, -0.2)], [0.08, 0.16, 0.15, 0.06], color, 0.15, 3.4)
	HeroFire.glutfunk(bp, 3)
	return bp.finish()
