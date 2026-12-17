class_name ModelPusteling
extends RefCounted
## Lichtlinie: Pusteling -> Lichtschirm -> Sternenblüte.
## Bleibt gleich: rosiges Rundgesicht, Blütenblätter, die goldenen Lichtkugeln.

const PUFF := Color("fff8fc")
const STEM := Color("8fcf6a")
const CORE := Color("ffd650")
const STAR := Color("fff2a8")
const IRIS := Color("ff7ac0")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _puste(color)
		2: return _schirm(color)
		_: return _bluete(color)


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, color: Color, eye: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, color, {"gloss": 0.15})
	m.ball(Vector3(0, -radii.y * 0.12, radii.z * 0.4), Vector3(radii.x * 0.84, radii.y * 0.74, radii.z * 0.66), color.lightened(0.5))
	var front := Vector3(radii.x * 0.94, radii.y * 0.94, radii.z * 1.08)
	FigureParts.eyes(bp, "head", Vector3.ZERO, front, eye, IRIS, 27.0, 5.0)
	FigureParts.cheeks(m, Vector3.ZERO, front, eye * 0.74, Color("ff6fa8"), 50.0, -15.0)
	FigureParts.smile(bp, "head", Vector3.ZERO, front, eye * 1.15, -20.0)
	return m


## Schirmchen einer Pusteblume: dünner Stiel mit flauschiger Kugel.
static func _seed(m: FigureMesh, from: Vector3, to: Vector3, size: float) -> void:
	m.tube([from, to], [0.008, 0.008], PUFF.darkened(0.1), {"sides": 5})
	m.rock(to, Vector3.ONE * size, PUFF, int(absf(to.x * 913.0 + to.y * 531.0 + to.z * 117.0)) + 1, {"jitter": 0.35, "glow": 0.16})


static func _puff(m: FigureMesh, center: Vector3, reach: float, size: float, count: int) -> void:
	m.ball(center, Vector3.ONE * size * 0.9, CORE, {"glow": 0.5})
	for i in count:
		var y := 1.0 - (i + 0.5) / count * 1.45
		var r := sqrt(maxf(0.0, 1.0 - y * y))
		var a := i * 2.39996
		_seed(m, center, center + Vector3(cos(a) * r, y, sin(a) * r) * reach, size)


static func _arms(bp: FigureBlueprint, spread: float, y: float, length: float) -> void:
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var arm := bp.part("arm_" + n, "", Vector3(side * spread, y, 0.03), "arm", {"side": side})
		arm.leaf(Vector3.ZERO, Vector3(side * length, -length * 0.45, length * 0.25), length * 0.34, STEM, {"bend": Vector3(0, length * 0.15, 0), "gloss": 0.2})


static func _puste(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.92
	bp.radius = 0.36
	bp.accent = STAR
	var radii := Vector3(0.28, 0.27, 0.26)
	var m := _head(bp, Vector3(0, 0.35, 0), radii, color, 0.078)
	# Kelchblätter als Kragen
	for i in 8:
		var a := TAU * i / 8.0 + 0.4
		m.leaf(Vector3(sin(a) * 0.12, -0.2, cos(a) * 0.12), Vector3(sin(a) * 0.36, -0.2, cos(a) * 0.34), 0.085, color.darkened(0.08) if i % 2 == 0 else STEM, {"bend": Vector3(0, -0.04, 0)})
	var puff := bp.part("puff", "head", Vector3(0, 0.22, -0.05), "sway")
	puff.tube([Vector3.ZERO, Vector3(0, 0.12, -0.02)], [0.035, 0.028], STEM)
	_puff(puff, Vector3(0, 0.17, -0.02), 0.2, 0.062, 18)
	_arms(bp, 0.24, 0.26, 0.17)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var foot := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.12, 0.1, 0.05), side, 0.0 if side < 0.0 else PI)
		foot.ball(Vector3(side * 0.01, -0.05, 0.03), Vector3(0.09, 0.06, 0.11), STEM.darkened(0.15))
	HeroLight.pusteling(bp, 1)
	return bp.finish()


static func _schirm(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.3
	bp.radius = 0.52
	bp.accent = STAR
	bp.hover = 0.2
	var body := bp.part("body", "", Vector3(0, 0.3, -0.02), "")
	body.ball(Vector3(0, 0.02, 0), Vector3(0.17, 0.2, 0.16), color.lightened(0.2), {"bottom_point": 0.5})
	for i in 9:
		var a := TAU * i / 9.0
		body.leaf(Vector3(sin(a) * 0.1, 0.12, cos(a) * 0.1), Vector3(sin(a) * 0.26, -0.14, cos(a) * 0.24), 0.085, color if i % 2 == 0 else color.lightened(0.3), {"bend": Vector3(sin(a), 0, cos(a)) * 0.06, "up": Vector3(sin(a), 0, cos(a))})
	body.ball(Vector3(0, 0.09, 0.17), Vector3.ONE * 0.05, CORE, {"glow": 1.0})
	var radii := Vector3(0.29, 0.28, 0.27)
	var m := _head(bp, Vector3(0, 0.66, 0.02), radii, color, 0.082)
	# Blütenschirm, nach hinten geneigt, damit das Gesicht frei bleibt
	var dome := bp.part("parasol", "head", Vector3(0, 0.27, -0.09), "sway", {"rot": Vector3(-24, 0, 0)})
	dome.tube([Vector3(0, -0.04, 0), Vector3(0, 0.12, 0)], [0.035, 0.03], STEM)
	for i in 10:
		var a := TAU * i / 10.0
		var dir := Vector3(sin(a), 0, cos(a))
		var col := color.darkened(0.06) if i % 2 == 0 else color.lightened(0.28)
		dome.leaf(Vector3(0, 0.23, 0), dir * 0.53 + Vector3(0, 0.02, 0), 0.17, col, {"bend": Vector3(0, 0.12, 0), "flat": 0.85, "profile": [0.2, 0.7, 1.0, 0.85, 0.15], "gloss": 0.25})
		dome.ball(dir * 0.53 + Vector3(0, -0.01, 0), Vector3.ONE * 0.033, STAR, {"glow": 1.0, "seg": 8, "rings": 6})
	_puff(dome, Vector3(0, 0.3, 0), 0.11, 0.043, 9)
	_arms(bp, 0.18, 0.4, 0.22)
	for i in 3:
		var x := (i - 1) * 0.11
		var t := bp.part("tendril_%d" % i, "body", Vector3(x, -0.14, -0.03), "sway", {"phase": i * 2.1})
		t.tube([Vector3.ZERO, Vector3(x * 0.7, -0.12, -0.04), Vector3(x * 1.3, -0.2, 0.01)], [0.026, 0.018, 0.012], STEM, {"sides": 6})
		t.ball(Vector3(x * 1.3, -0.22, 0.01), Vector3.ONE * 0.038, CORE, {"glow": 0.9})
	HeroLight.pusteling(bp, 2)
	return bp.finish()


static func _bluete(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.9
	bp.radius = 0.72
	bp.accent = STAR
	bp.hover = 0.24
	var body := bp.part("body", "", Vector3(0, 0.52, -0.02), "")
	body.ball(Vector3(0, 0.08, 0), Vector3(0.18, 0.27, 0.16), color.lightened(0.25))
	for ring: Array in [[11, 0.34, -0.3, 0.14, 0.0], [9, 0.24, -0.14, 0.11, 0.35]]:
		var count: int = ring[0]
		for i in count:
			var a := TAU * i / count + float(ring[4])
			var dir := Vector3(sin(a), 0, cos(a))
			var col := color.darkened(0.08) if int(ring[0]) == 11 else color.lightened(0.34)
			body.leaf(dir * 0.1 + Vector3(0, 0.2, 0), dir * float(ring[1]) * 1.25 + Vector3(0, float(ring[2]), 0), ring[3], col, {"bend": dir * 0.07, "up": dir, "gloss": 0.2})
	body.crystal(Vector3(0, 0.14, 0.14), Vector3(0, 0.3, 0.22), 0.065, CORE, {"glow": 1.0})
	var radii := Vector3(0.3, 0.29, 0.28)
	var m := _head(bp, Vector3(0, 1.1, 0.07), radii, color, 0.08)
	# Sternblüte als Strahlenkranz hinter dem Kopf
	var halo := bp.part("halo", "", Vector3(0, 1.16, -0.2), "spin", {"rot": Vector3(-18, 0, 0)})
	for i in 8:
		var a := TAU * i / 8.0 + PI * 0.5
		var dir := Vector3(cos(a), sin(a), 0)
		var long := 0.82 if i % 2 == 0 else 0.68
		halo.leaf(dir * 0.16, dir * long + Vector3(0, 0, 0.05), 0.2, color, {"up": Vector3.BACK, "flat": 0.86, "bend": Vector3(0, 0, -0.1), "profile": [0.4, 0.85, 1.0, 0.62, 0.04], "end": color.lightened(0.25), "gloss": 0.2})
		halo.leaf(dir * 0.2 + Vector3(0, 0, 0.04), dir * long * 0.66 + Vector3(0, 0, 0.07), 0.085, STAR, {"up": Vector3.BACK, "flat": 0.82, "glow": 0.25, "profile": [0.5, 1.0, 0.75, 0.04]})
		FigureParts.star(halo, dir * (long + 0.08) + Vector3(0, 0, 0.06), 0.055 if i % 2 == 0 else 0.042, STAR)
	# Kleine Sternenkrone
	for s: Array in [[0.0, 0.42, 0.1], [-0.18, 0.34, 0.065], [0.18, 0.34, 0.065]]:
		m.tube([Vector3(float(s[0]) * 0.5, radii.y * 0.82, 0.02), Vector3(s[0], s[1], 0.04)], [0.016, 0.012], STEM, {"sides": 5})
		FigureParts.star(m, Vector3(s[0], s[1], 0.04), s[2], CORE)
	for i in 3:
		var side := -1.0 if i == 0 else 1.0
		if i < 2:
			m.leaf(Vector3(side * 0.2, 0.18, 0.02), Vector3(side * 0.45, 0.25, -0.03), 0.085, color.lightened(0.3), {"bend": Vector3(0, 0.06, 0)})
	_arms(bp, 0.19, 0.68, 0.3)
	for i in 3:
		var x := (i - 1) * 0.13
		var t := bp.part("tendril_%d" % i, "body", Vector3(x, -0.18, -0.03), "sway", {"phase": i * 2.1})
		t.tube([Vector3.ZERO, Vector3(x * 0.8, -0.17, -0.04), Vector3(x * 1.4, -0.3, 0.02)], [0.03, 0.02, 0.013], STEM, {"sides": 6})
		FigureParts.star(t, Vector3(x * 1.4, -0.33, 0.02), 0.055, CORE)
	var orbit := bp.part("orbit", "", Vector3(0, 0.82, 0), "orbit")
	for i in 5:
		var a := TAU * i / 5.0
		FigureParts.star(orbit, Vector3(cos(a) * 0.78, sin(a * 2.0) * 0.24, sin(a) * 0.62), 0.06, STAR)
	HeroLight.pusteling(bp, 3)
	return bp.finish()
