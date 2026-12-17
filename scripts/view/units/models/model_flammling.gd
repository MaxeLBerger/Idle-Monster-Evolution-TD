class_name ModelFlammling
extends RefCounted
## Feuerlinie (Legendär): Flammling -> Glutgefieder -> Sonnenphönix.
## Bleibt gleich: kugelrundes Feuervögelchen mit Goldschnabel, Federkrone und leuchtenden Schwingen.

const GOLD := Color("ffd44a")
const BREAST := Color("fff1c8")
const EMBER := Color("ff8c2e")
const BEAK := Color("ffae2b")
const IRIS := Color("ffd038")


static func build(stage: int, color: Color) -> FigureBlueprint:
	match stage:
		1: return _kueken(color)
		2: return _gefieder(color)
		_: return _phoenix(color)


static func _head(bp: FigureBlueprint, at: Vector3, radii: Vector3, color: Color, eye: float) -> FigureMesh:
	var m := bp.part("head", "", at, "head")
	m.ball(Vector3.ZERO, radii, color)
	m.ball(Vector3(0, -radii.y * 0.16, radii.z * 0.4), Vector3(radii.x * 0.8, radii.y * 0.68, radii.z * 0.62), BREAST)
	# Kleiner rundlicher Goldschnabel
	m.leaf(Vector3(0, -radii.y * 0.06, radii.z * 0.88), Vector3(0, -radii.y * 0.12, radii.z * 1.24), 0.072, BEAK,
			{"flat": 0.45, "gloss": 0.7, "profile": [0.95, 0.8, 0.45, 0.08]})
	var front := Vector3(radii.x * 0.94, radii.y * 0.92, radii.z * 1.06)
	FigureParts.eyes(bp, "head", Vector3.ZERO, front, eye, IRIS, 29.0, 8.0)
	FigureParts.cheeks(m, Vector3.ZERO, front, eye * 0.7, Color("ff7868"), 50.0, -14.0)
	FigureParts.smile(bp, "head", Vector3(0, -radii.y * 0.08, 0.02), front, eye * 0.95, -24.0)
	return m


static func _crest(bp: FigureBlueprint, y: float, size: float, count: int, color: Color) -> void:
	var crest := bp.part("crest", "head", Vector3(0, y, -0.02), "sway")
	for i in count:
		var t := 0.0 if count == 1 else (float(i) / (count - 1) - 0.5)
		var tip := Vector3(t * size * 1.1, size * (1.0 - absf(t) * 0.35), -size * 0.28)
		crest.leaf(Vector3(t * 0.08, 0, 0), tip, size * 0.3, color if i % 2 == 1 else GOLD,
				{"end": GOLD, "glow": 0.75, "bend": Vector3(0, size * 0.18, 0.04)})


static func _kueken(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 0.87
	bp.radius = 0.38
	bp.accent = GOLD
	var radii := Vector3(0.32, 0.3, 0.3)
	var head := _head(bp, Vector3(0, 0.37, 0.02), radii, color, 0.084)
	# Kugelrundes Küken: Brustflaum direkt am runden Körperkopf
	for i in 5:
		var x := (i - 2) * 0.055
		head.leaf(Vector3(x, -0.18, 0.22), Vector3(x * 1.3, -0.28, 0.26), 0.048, BREAST, {"up": Vector3.BACK})
	_crest(bp, radii.y * 0.9, 0.23, 3, color)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "", Vector3(side * 0.28, 0.34, 0.0), "wing", {"side": side, "phase": 0.9})
		wing.leaf(Vector3.ZERO, Vector3(side * 0.24, -0.04, -0.12), 0.11, color, {"end": GOLD, "glow": 0.4})
		wing.leaf(Vector3(0, -0.03, -0.02), Vector3(side * 0.18, -0.12, -0.14), 0.085, EMBER, {"end": GOLD, "glow": 0.45})
		var foot := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.12, 0.11, 0.04), side, 0.0 if side < 0.0 else PI)
		foot.tube([Vector3.ZERO, Vector3(side * 0.01, -0.07, 0.02)], [0.042, 0.035], BEAK)
		for toe in 3:
			foot.tube([Vector3(side * 0.01, -0.075, 0.02), Vector3(side * (0.01 + (toe - 1) * 0.045), -0.085, 0.1)],
					[0.024, 0.014], BEAK, {"sides": 5})
	var tail := bp.part("tail", "", Vector3(0, 0.28, -0.26), "tail")
	for i in 3:
		var x := (i - 1) * 0.08
		tail.leaf(Vector3.ZERO, Vector3(x * 1.5, 0.16 - absf(x) * 0.3, -0.24), 0.075, color if i == 1 else EMBER, {"end": GOLD, "glow": 0.65})
	HeroFire.flammling(bp, 1)
	return bp.finish()


static func _talons(foot: FigureMesh, side: float, y: float, size: float, col: Color) -> void:
	for toe in 3:
		foot.tube([Vector3(side * 0.015, y, 0.02), Vector3(side * (0.015 + (toe - 1) * 0.048 * size), y - 0.012, 0.11 * size)],
				[0.025 * size, 0.013 * size], col, {"sides": 5})


static func _gefieder(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.29
	bp.radius = 0.58
	bp.accent = GOLD
	bp.hover = 0.15
	var body := bp.part("body", "", Vector3(0, 0.42, -0.04), "")
	body.ball(Vector3.ZERO, Vector3(0.26, 0.3, 0.25), color, {"bottom": EMBER})
	body.ball(Vector3(0, 0.0, 0.12), Vector3(0.19, 0.23, 0.15), BREAST)
	body.crystal(Vector3(0, 0.1, 0.22), Vector3(0, 0.22, 0.29), 0.048, GOLD, {"glow": 0.9})
	var radii := Vector3(0.28, 0.26, 0.26)
	_head(bp, Vector3(0, 0.82, 0.08), radii, color, 0.08)
	_crest(bp, radii.y * 0.88, 0.32, 3, color)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.22, 0.16, -0.02), "wing", {"side": side, "phase": 0.8})
		for f: Array in [[0.66, 0.34, 0.16, color], [0.6, 0.08, 0.14, EMBER], [0.45, -0.14, 0.11, GOLD]]:
			wing.leaf(Vector3.ZERO, Vector3(side * float(f[0]), float(f[1]), -0.1), float(f[2]), f[3],
					{"end": GOLD, "glow": 0.55, "flat": 0.84, "bend": Vector3(0, 0.08, 0)})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.12, 0.18, 0.03), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(side * 0.015, -0.13, 0.02)], [0.045, 0.035], BEAK)
		_talons(leg, side, -0.13, 1.05, BEAK)
	var tail := bp.part("tail", "", Vector3(0, 0.32, -0.24), "tail")
	for side: float in [-1.0, 1.0]:
		tail.tube([Vector3.ZERO, Vector3(side * 0.14, -0.06, -0.28), Vector3(side * 0.22, 0.16, -0.52)],
				[0.055, 0.042, 0.018], color, {"end": GOLD, "glow": 0.75})
		FigureParts.flame(tail, Vector3(side * 0.22, 0.12, -0.54), 0.1)
	HeroFire.flammling(bp, 2)
	return bp.finish()


static func _phoenix(color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = 1.87
	bp.radius = 0.84
	bp.accent = GOLD
	bp.hover = 0.22
	var body := bp.part("body", "", Vector3(0, 0.64, -0.05), "")
	body.ball(Vector3.ZERO, Vector3(0.32, 0.38, 0.3), color, {"bottom": EMBER})
	body.ball(Vector3(0, 0.02, 0.15), Vector3(0.23, 0.28, 0.17), BREAST)
	FigureParts.star(body, Vector3(0, 0.12, 0.32), 0.1, GOLD)
	var radii := Vector3(0.29, 0.27, 0.27)
	var head := _head(bp, Vector3(0, 1.14, 0.12), radii, color, 0.078)
	_crest(bp, radii.y * 0.88, 0.44, 5, color)
	FigureParts.star(head, Vector3(0, 0.22, 0.24), 0.068, GOLD)
	# Sonnenkranz hinter dem Haupt
	var halo := bp.part("halo", "", Vector3(0, 1.2, -0.18), "spin")
	for i in 8:
		var a := TAU * i / 8.0 + PI * 0.125
		var dir := Vector3(cos(a), sin(a), 0)
		halo.leaf(dir * 0.24, dir * 0.5 + Vector3(0, 0, -0.04), 0.085,
				GOLD if i % 2 == 0 else EMBER, {"glow": 0.75, "up": Vector3.BACK})
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var wing := bp.part("wing_" + n, "body", Vector3(side * 0.27, 0.22, -0.02), "wing", {"side": side, "phase": 0.8})
		var feathers: Array = [
			[1.06, 0.58, 0.21, color],
			[1.0, 0.26, 0.19, EMBER],
			[0.82, -0.03, 0.17, color.lightened(0.08)],
			[0.58, -0.26, 0.14, GOLD],
		]
		for f: Array in feathers:
			wing.leaf(Vector3.ZERO, Vector3(side * float(f[0]), float(f[1]), -0.1), float(f[2]), f[3],
					{"end": GOLD, "glow": 0.65, "flat": 0.85, "bend": Vector3(0, 0.12, 0)})
		wing.leaf(Vector3(side * 0.06, 0.08, 0.04), Vector3(side * 0.72, 0.42, -0.04), 0.11, BREAST, {"glow": 0.75, "flat": 0.85})
		var leg := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.14, 0.28, 0.04), side, 0.0 if side < 0.0 else PI)
		leg.tube([Vector3.ZERO, Vector3(side * 0.015, -0.18, 0.02)], [0.055, 0.042], GOLD, {"glow": 0.3})
		_talons(leg, side, -0.18, 1.2, GOLD)
	# Drei wallende Phönix-Schweiffedern mit Flammenenden
	for i in 3:
		var side := float(i - 1)
		var t := bp.part("tail_%d" % i, "", Vector3(side * 0.08, 0.5, -0.3), "tail", {"phase": i * 1.4})
		t.tube([Vector3.ZERO, Vector3(side * 0.22, -0.12, -0.34), Vector3(side * 0.36, 0.16, -0.64), Vector3(side * 0.32, 0.5, -0.6)],
				[0.072, 0.065, 0.05, 0.02], color if i != 1 else EMBER, {"end": GOLD, "glow": 0.8})
		var tip := bp.part("tail_flame_%d" % i, "tail_%d" % i, Vector3(side * 0.32, 0.46, -0.6), "flame", {"phase": i * 1.4})
		FigureParts.flame(tip, Vector3.ZERO, 0.13)
	var orbit := bp.part("orbit", "", Vector3(0, 0.96, 0), "orbit")
	for i in 4:
		var a := TAU * i / 4.0
		var at := Vector3(cos(a) * 0.84, sin(a * 2.0) * 0.22, sin(a) * 0.66)
		FigureParts.flame(orbit, at - Vector3(0, 0.06, 0), 0.085)
	HeroFire.flammling(bp, 3)
	return bp.finish()
