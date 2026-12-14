class_name EnemyModels
extends RefCounted
## Nebelwesen: halb durchscheinend, unten in Fetzen aufgelöst, glühende Augen.
## Jeder Bauplan ist für die Größe REFERENCE entworfen und wird auf den Katalogwert skaliert.

const REFERENCE := {"nebling": 0.45, "huscher": 0.35, "klotz": 0.75, "motte": 0.28, "panzer": 0.55, "nebelfuerst": 1.25}

const EYE_COLD := Color("bffaff")
const EYE_VIOLET := Color("f0c4ff")
const EYE_AMBER := Color("ffcf6e")
const BARK := Color("7b5f4c")


static func build(id: String, color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.ghost = true
	bp.accent = color.lightened(0.35)
	match id:
		"huscher": _huscher(bp, color)
		"klotz": _klotz(bp, color)
		"motte": _motte(bp, color)
		"panzer": _panzer(bp, color)
		"nebelfuerst": _fuerst(bp, color)
		_: _nebling(bp, color)
	return bp.finish()


static func _clear(color: Color) -> Color:
	return Color(color.r, color.g, color.b, 0.0)


## Glühende Schlitz- oder Rundaugen. tilt > 0 wirkt finster.
static func _eyes(bp: FigureBlueprint, parent: String, center: Vector3, radii: Vector3, size: float,
		color: Color, spread: float, pitch: float, tilt: float, tall: float = 1.25) -> void:
	# Beide Augen in einem Teil: ein Zeichenaufruf weniger je Gegner, blinzeln gemeinsam.
	var middle := FigureParts.on_surface(center, radii, 0.0, pitch, 1.0)
	var origin := Vector3(center.x, (middle["pos"] as Vector3).y, (middle["pos"] as Vector3).z)
	var m := bp.part("eyes", parent, origin, "eye", {"kind": "ember"})
	for side: float in [-1.0, 1.0]:
		var at := FigureParts.on_surface(center, radii, spread * side, pitch, 1.02)
		var rot: Vector3 = at["rot"]
		rot.z = tilt * side
		var pos: Vector3 = (at["pos"] as Vector3) - origin
		var out := Basis.from_euler(rot * (PI / 180.0)) * Vector3(0, 0, size * 0.22)
		m.ball(pos, Vector3(size, size * tall, size * 0.45), color, {"rot": rot, "glow": 0.55, "seg": 10, "rings": 7})
		m.ball(pos + out, Vector3(size * 0.55, size * tall * 0.55, size * 0.35), Color.WHITE, {"rot": rot, "glow": 0.8, "seg": 8, "rings": 6})


## Fetzen, die unten aus dem Körper wehen.
static func _wisps(m: FigureMesh, center: Vector3, spread: Vector3, length: float, thick: float, color: Color, count: int, trail: float = 0.0) -> void:
	for i in count:
		var a := TAU * i / count + 0.4
		var from := center + Vector3(sin(a) * spread.x, 0, cos(a) * spread.z)
		var out := Vector3(sin(a), 0, cos(a))
		var long := length * (0.75 + 0.25 * (i % 3) * 0.6)
		m.tube([from, from + out * thick * 0.5 + Vector3(0, -long * 0.55, -trail * 0.5), from + out * thick * 1.3 + Vector3(0, -long, -trail)],
				[thick, thick * 0.6, thick * 0.12], color, {"end": color.lightened(0.2), "alpha_end": 0.05, "wave": 1.0, "sides": 8})


static func _nebling(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 1.0
	bp.radius = 0.45
	bp.hover = 0.12
	var body := bp.part("body", "", Vector3(0, 0.45, 0), "")
	var radii := Vector3(0.38, 0.36, 0.34)
	body.ball(Vector3(0, 0.05, 0), radii, color, {"bottom": color.darkened(0.12), "wave": 0.35, "seg": 22, "rings": 14})
	_wisps(body, Vector3(0, -0.08, 0), Vector3(0.21, 0, 0.19), 0.36, 0.13, color, 6)
	body.tube([Vector3(0, 0.37, -0.01), Vector3(0.02, 0.51, -0.01), Vector3(0.13, 0.56, -0.02), Vector3(0.17, 0.48, -0.02)], [0.11, 0.07, 0.045, 0.02], color.lightened(0.1), {"wave": 0.2})
	_eyes(bp, "body", Vector3(0, 0.05, 0), radii, 0.075, EYE_COLD, 25.0, 8.0, 8.0)
	body.ball(Vector3(0, -0.07, 0.335), Vector3(0.045, 0.03, 0.02), color.darkened(0.6))
	for side: float in [-1.0, 1.0]:
		body.tube([Vector3(side * 0.34, -0.02, 0.05), Vector3(side * 0.46, -0.09, 0.12), Vector3(side * 0.48, -0.16, 0.19)], [0.09, 0.07, 0.04], color, {"wave": 0.35})


static func _huscher(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 0.85
	bp.radius = 0.38
	bp.hover = 0.18
	var body := bp.part("body", "", Vector3(0, 0.36, 0), "", {"rot": Vector3(10, 0, 0)})
	var radii := Vector3(0.25, 0.22, 0.29)
	body.ball(Vector3(0, 0.02, 0.05), radii, color, {"seg": 20})
	body.tube([Vector3(0, 0.03, -0.1), Vector3(0, 0.02, -0.4), Vector3(0, 0.1, -0.68), Vector3(0, 0.2, -0.9)], [0.2, 0.13, 0.07, 0.012], color, {"alpha_end": 0.1, "wave": 0.9, "end": color.lightened(0.25)})
	for side: float in [-1.0, 1.0]:
		body.tube([Vector3(side * 0.14, -0.04, -0.04), Vector3(side * 0.24, -0.09, -0.32), Vector3(side * 0.3, -0.05, -0.62)], [0.09, 0.05, 0.008], color, {"alpha_end": 0.05, "wave": 1.0, "end": color.lightened(0.25)})
		body.leaf(Vector3(side * 0.15, 0.17, 0.04), Vector3(side * 0.37, 0.44, -0.22), 0.09, color.darkened(0.08), {"end": color.lightened(0.3), "profile": [1.0, 0.8, 0.5, 0.25, 0.02], "up": Vector3.BACK, "flat": 0.55, "bend": Vector3(side * 0.05, 0.03, 0)})
		var hand := Vector3(side * 0.2, -0.06, 0.14)
		for f in 3:
			body.tube([hand, hand + Vector3(side * (0.06 + f * 0.035), -0.1, 0.1 - f * 0.035), hand + Vector3(side * (0.07 + f * 0.04), -0.19, 0.12 - f * 0.045)], [0.04, 0.022, 0.006], color.darkened(0.1), {"sides": 5, "wave": 0.3})
	_eyes(bp, "body", Vector3(0, 0.02, 0.05), radii, 0.062, EYE_VIOLET, 29.0, 9.0, 24.0, 0.7)


static func _klotz(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 1.6
	bp.radius = 0.75
	bp.hover = 0.04
	var body := bp.part("body", "", Vector3(0, 0.74, 0), "")
	var radii := Vector3(0.6, 0.55, 0.5)
	body.ball(Vector3(0, 0.04, 0), radii, color, {"bottom": color.darkened(0.15), "wave": 0.2, "seg": 24, "rings": 16})
	# Wolkige Buckel
	for p: Array in [[-0.36, 0.42, -0.08, 0.3], [0.34, 0.46, -0.1, 0.27], [0.02, 0.57, -0.16, 0.27], [-0.47, 0.05, -0.2, 0.28], [0.48, 0.02, -0.18, 0.26], [0.0, 0.1, -0.38, 0.34]]:
		var s: float = p[3]
		body.ball(Vector3(p[0], p[1], p[2]), Vector3(s, s * 0.9, s), color.lightened(0.05), {"seg": 11, "rings": 8})
	_wisps(body, Vector3(0, -0.3, -0.03), Vector3(0.34, 0, 0.28), 0.42, 0.2, color, 7)
	# Steinharte Nebelplatten als Panzer
	var plate := color.darkened(0.28)
	body.rock(Vector3(-0.42, 0.52, 0.06), Vector3(0.23, 0.14, 0.22), plate, 71, {"jitter": 0.18, "rot": Vector3(0, 0, 24)})
	body.rock(Vector3(0.4, 0.56, 0.03), Vector3(0.2, 0.13, 0.2), plate, 72, {"jitter": 0.18, "rot": Vector3(0, 0, -26)})
	body.rock(Vector3(0.0, 0.47, 0.33), Vector3(0.32, 0.11, 0.17), plate, 73, {"jitter": 0.12, "rot": Vector3(24, 0, 0)})
	_eyes(bp, "body", Vector3(0, 0.04, 0), radii, 0.07, EYE_AMBER, 19.0, 24.0, 16.0, 0.75)
	var lips := Vector3(0, 0.02, 0.5)
	body.ball(lips, Vector3(0.14, 0.035, 0.03), color.darkened(0.65))
	for side: float in [-1.0, 1.0]:
		body.crystal(lips + Vector3(side * 0.08, -0.02, 0.01), lips + Vector3(side * 0.09, 0.07, 0.03), 0.026, color.lightened(0.55), {"glow": 0.15})
		var arm := bp.part("arm_" + ("l" if side < 0.0 else "r"), "body", Vector3(side * 0.56, 0.12, 0.06), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.18, -0.24, 0.07), Vector3(side * 0.2, -0.46, 0.15)], [0.19, 0.15, 0.17], color)
		arm.ball(Vector3(side * 0.2, -0.54, 0.18), Vector3(0.23, 0.21, 0.24), color.darkened(0.08))
		for f in 3:
			arm.ball(Vector3(side * (0.09 + f * 0.1), -0.66, 0.33 - f * 0.04), Vector3.ONE * 0.075, color.darkened(0.2))


static func _motte(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 1.05
	bp.radius = 0.34
	bp.hover = 0.42
	var body := bp.part("body", "", Vector3(0, 0.3, 0), "")
	body.ball(Vector3(0, -0.05, -0.14), Vector3(0.11, 0.11, 0.21), color.darkened(0.2), {"rot": Vector3(-18, 0, 0)})
	for i in 3:
		body.ball(Vector3(0, -0.035 - i * 0.022, -0.1 - i * 0.075), Vector3(0.108 - i * 0.012, 0.108 - i * 0.012, 0.028), color.lightened(0.18), {"rot": Vector3(-18, 0, 0)})
	body.rock(Vector3(0, 0.04, 0.02), Vector3(0.15, 0.13, 0.13), color.lightened(0.3), 81, {"jitter": 0.22})
	var radii := Vector3(0.15, 0.14, 0.13)
	var head := Vector3(0, 0.1, 0.15)
	body.ball(head, radii, color)
	_eyes(bp, "body", head, radii, 0.052, EYE_VIOLET, 33.0, 8.0, 14.0, 1.15)
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var root := head + Vector3(side * 0.07, 0.11, 0.02)
		body.leaf(root, root + Vector3(side * 0.17, 0.2, 0.05), 0.05, color.lightened(0.35), {"up": Vector3.BACK, "bend": Vector3(0, 0.04, 0), "profile": [0.15, 0.7, 1.0, 0.7, 0.1]})
		var w := bp.part("wing_" + n, "body", Vector3(side * 0.09, 0.06, -0.02), "wing", {"side": side, "phase": 0.9, "rot": Vector3(18, 0, side * 14.0)})
		var tip := color.lightened(0.28)
		w.leaf(Vector3.ZERO, Vector3(side * 0.62, 0.14, 0.12), 0.23, color, {"flat": 0.93, "end": tip, "alpha_end": 0.75, "profile": [0.12, 0.6, 1.0, 0.95, 0.35]})
		w.leaf(Vector3(0, -0.01, -0.04), Vector3(side * 0.43, 0.02, -0.36), 0.18, color.darkened(0.08), {"flat": 0.93, "end": tip, "alpha_end": 0.6, "profile": [0.12, 0.6, 1.0, 0.85, 0.2]})
		w.ball(Vector3(side * 0.4, 0.13, 0.1), Vector3(0.075, 0.025, 0.075), EYE_VIOLET, {"glow": 0.6, "seg": 10, "rings": 6})
		w.ball(Vector3(side * 0.4, 0.15, 0.1), Vector3(0.032, 0.015, 0.032), color.darkened(0.5), {"seg": 8, "rings": 6})
		body.tube([Vector3(side * 0.07, -0.1, 0.06), Vector3(side * 0.12, -0.22, 0.1), Vector3(side * 0.13, -0.3, 0.07)], [0.028, 0.018, 0.006], color.darkened(0.35), {"sides": 5})


static func _panzer(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 0.85
	bp.radius = 0.62
	var fog := color.lerp(Color("7d86a8"), 0.55)
	var body := bp.part("body", "", Vector3(0, 0.3, -0.04), "")
	body.ball(Vector3.ZERO, Vector3(0.42, 0.24, 0.56), fog, {"wave": 0.12, "seg": 20})
	_wisps(body, Vector3(0, -0.05, -0.3), Vector3(0.22, 0, 0.16), 0.2, 0.11, fog, 4, 0.34)
	# Borkenschale aus überlappenden Platten (fest, nicht durchscheinend)
	var shell := bp.part("shell", "body", Vector3(0, 0.07, -0.02), "", {"kind": "solid"})
	var plates: Array = [[0.21, 0.43, 0.2, 0.19], [-0.02, 0.5, 0.29, 0.21], [-0.26, 0.47, 0.27, 0.2], [-0.47, 0.33, 0.19, 0.16]]
	for i in plates.size():
		var p: Array = plates[i]
		var w: float = p[1]
		var h: float = p[2]
		shell.rock(Vector3(0, 0.06, p[0]), Vector3(w, h, p[3]), BARK.darkened(0.08 * (i % 2)), 90 + i, {"jitter": 0.09, "rot": Vector3(-12 + i * 7, 0, 0)})
		shell.tube([Vector3(-w * 0.82, h * 0.5, float(p[0]) + 0.02), Vector3(0, h * 1.07 + 0.06, p[0]), Vector3(w * 0.82, h * 0.5, float(p[0]) + 0.02)], [0.018, 0.034, 0.018], BARK.lightened(0.18), {"sides": 6})
	for k: Array in [[-0.22, 0.33, -0.02, 0.09], [0.2, 0.34, -0.28, 0.07], [0.05, 0.36, -0.12, 0.05]]:
		var at := Vector3(k[0], k[1], k[2])
		shell.rock(at, Vector3(k[3], k[3] * 0.6, k[3]), Color("6d8c6a"), 99, {"jitter": 0.25})
	shell.crystal(Vector3(-0.14, 0.26, 0.2), Vector3(-0.27, 0.5, 0.26), 0.045, BARK.lightened(0.1), {"glow": 0.0})
	shell.crystal(Vector3(0.18, 0.26, -0.4), Vector3(0.33, 0.45, -0.52), 0.04, BARK.lightened(0.1), {"glow": 0.0})
	var radii := Vector3(0.24, 0.2, 0.19)
	var m := bp.part("head", "", Vector3(0, 0.27, 0.5), "head")
	m.ball(Vector3.ZERO, radii, fog.darkened(0.1))
	_eyes(bp, "head", Vector3.ZERO, radii, 0.058, EYE_AMBER, 31.0, 11.0, 18.0, 0.8)
	m.rock(Vector3(0, 0.15, -0.01), Vector3(0.23, 0.075, 0.16), BARK.darkened(0.2), 97, {"jitter": 0.1, "rot": Vector3(18, 0, 0)})
	for side: float in [-1.0, 1.0]:
		m.tube([Vector3(side * 0.1, -0.1, 0.13), Vector3(side * 0.17, -0.11, 0.28), Vector3(side * 0.06, -0.12, 0.35)], [0.045, 0.032, 0.008], BARK.darkened(0.35), {"sides": 7})

	# Sechs Beine im Dreiergang: zwei Gruppen statt sechs Einzelteile.
	for group in 2:
		var legs := bp.part("leg_%d" % group, "", Vector3.ZERO, "tripod", {"phase": PI * group, "kind": "solid"})
		for i in 3:
			var side := -1.0 if (i + group) % 2 == 0 else 1.0
			var hip := Vector3(side * 0.31, 0.24, 0.24 - i * 0.29)
			legs.tube([hip, hip + Vector3(side * 0.2, 0.05, 0.03), hip + Vector3(side * 0.27, -0.22, 0.07)], [0.065, 0.052, 0.02], color.darkened(0.3), {"sides": 6})

## Der Nebelfürst: hohe Robe, Zackenkrone, Geweih aus Frost, glühendes Herz.
static func _fuerst(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 3.15
	bp.radius = 1.2
	bp.hover = 0.14
	bp.accent = Color("b9a4ff")
	bp.pool = Color(0.42, 0.34, 0.86, 0.6)
	var glow := Color("9ff4ff")
	var dark := color.darkened(0.3)
	var pale := color.lerp(Color("b9c4ea"), 0.45)
	var body := bp.part("body", "", Vector3(0, 0.1, 0), "")
	body.tube([Vector3(0, 0.12, -0.03), Vector3(0, 0.55, -0.02), Vector3(0, 1.05, 0), Vector3(0, 1.5, 0.01), Vector3(0, 1.85, 0.02)],
			[0.78, 0.55, 0.37, 0.45, 0.3], color, {"sides": 20, "steps": 5})
	_wisps(body, Vector3(0, 0.4, -0.04), Vector3(0.6, 0, 0.55), 0.45, 0.23, color, 10)
	# Schleppe
	for side: float in [-1.0, 0.0, 1.0]:
		body.tube([Vector3(side * 0.3, 0.7, -0.35), Vector3(side * 0.56, 0.24, -0.82), Vector3(side * 0.72, 0.1, -1.3)], [0.2, 0.15, 0.02], color, {"wave": 1.0, "alpha_end": 0.05, "end": pale})
	# Saumzacken und Mittelbahn der Robe
	for i in 11:
		var a := TAU * i / 11.0
		var dir := Vector3(sin(a), 0, cos(a))
		body.leaf(dir * 0.38 + Vector3(0, 1.0, 0), dir * 0.82 + Vector3(0, 0.3 + 0.08 * (i % 3), 0), 0.13, dark, {"bend": dir * 0.06, "up": dir, "alpha_end": 0.35, "profile": [0.5, 0.9, 1.0, 0.6, 0.04]})
	body.tube([Vector3(0, 1.45, 0.45), Vector3(0, 1.0, 0.39), Vector3(0, 0.55, 0.57)], [0.13, 0.09, 0.12], dark, {"flat": 0.7, "up": Vector3.BACK})
	for i in 3:
		body.crystal(Vector3(0, 1.08 - i * 0.2, 0.42 + i * 0.05), Vector3(0, 0.99 - i * 0.2, 0.5 + i * 0.05), 0.05, glow, {"glow": 0.9})
	# Schultern mit Frostzacken
	var armor := bp.part("armor", "body", Vector3(0, 1.66, 0), "", {"kind": "solid"})
	for side: float in [-1.0, 1.0]:
		armor.rock(Vector3(side * 0.56, 0.06, -0.02), Vector3(0.31, 0.21, 0.29), dark, 101 + int(side), {"jitter": 0.14, "rot": Vector3(0, 0, -side * 18.0)})
		armor.crystal(Vector3(side * 0.56, 0.16, -0.03), Vector3(side * 0.94, 0.66, -0.16), 0.12, pale, {"glow": 0.12})
		armor.crystal(Vector3(side * 0.72, 0.09, 0.02), Vector3(side * 1.14, 0.27, 0.03), 0.085, pale.darkened(0.15), {"glow": 0.08})
		armor.crystal(Vector3(side * 0.42, 0.18, -0.12), Vector3(side * 0.48, 0.55, -0.36), 0.08, pale.darkened(0.2), {"glow": 0.08})
		armor.tube([Vector3(side * 0.34, 0.12, 0.2), Vector3(side * 0.62, 0.2, 0.22), Vector3(side * 0.83, 0.02, 0.12)], [0.03, 0.04, 0.02], Color("d9b46a"), {"gloss": 0.7})
		# Hoher Kragen
		armor.leaf(Vector3(side * 0.2, 0.12, -0.24), Vector3(side * 0.52, 0.93, -0.42), 0.21, dark, {"up": Vector3.BACK, "flat": 0.75, "profile": [0.55, 0.95, 1.0, 0.6, 0.03], "bend": Vector3(0, 0, -0.08)})
	armor.crystal(Vector3(0, -0.14, 0.4), Vector3(0, 0.14, 0.55), 0.14, glow, {"glow": 0.85})
	armor.tube([Vector3(-0.2, 0.0, 0.42), Vector3(0, -0.18, 0.48), Vector3(0.2, 0.0, 0.42)], [0.022, 0.035, 0.022], Color("d9b46a"), {"gloss": 0.7})
	armor.tube([Vector3(-0.19, 0.04, 0.43), Vector3(0, 0.18, 0.46), Vector3(0.19, 0.04, 0.43)], [0.022, 0.03, 0.022], Color("d9b46a"), {"gloss": 0.7})
	# Kopf: Kapuze, finsteres Antlitz, Augen
	var radii := Vector3(0.34, 0.36, 0.32)
	var head := bp.part("head", "", Vector3(0, 2.3, 0.1), "head")
	head.ball(Vector3(0, 0.03, -0.06), Vector3(0.39, 0.41, 0.34), color, {"top_point": 0.3})
	head.ball(Vector3(0, -0.02, 0.08), Vector3(0.3, 0.31, 0.27), dark.darkened(0.35))
	_eyes(bp, "head", Vector3(0, -0.02, 0.08), Vector3(0.3, 0.31, 0.27), 0.082, glow, 26.0, 8.0, 22.0, 0.55)
	for i in 5:
		var x := (i - 2) * 0.09
		head.leaf(Vector3(x, -0.22, 0.24 - absf(x) * 0.4), Vector3(x * 1.3, -0.52 + absf(x) * 0.8, 0.34 - absf(x) * 0.45), 0.065, pale, {"up": Vector3.BACK, "alpha_end": 0.3, "wave": 0.5})
	var crown := bp.part("crown", "head", Vector3(0, 0.27, 0.0), "", {"kind": "solid"})
	crown.tube([Vector3(-0.27, 0.0, 0.1), Vector3(-0.15, 0.05, 0.26), Vector3(0, 0.07, 0.3), Vector3(0.15, 0.05, 0.26), Vector3(0.27, 0.0, 0.1)], [0.032, 0.042, 0.048, 0.042, 0.032], Color("d9b46a"), {"gloss": 0.75})
	for c: Array in [[0.0, 0.52, 0.29, 0.075], [-0.15, 0.36, 0.25, 0.06], [0.15, 0.36, 0.25, 0.06], [-0.27, 0.27, 0.1, 0.052], [0.27, 0.27, 0.1, 0.052]]:
		var x: float = c[0]
		crown.crystal(Vector3(x, 0.05, c[2]), Vector3(x * 1.35, c[1], float(c[2]) - 0.08), c[3], Color("8d7ad6"), {"glow": 0.2})
	crown.crystal(Vector3(0, 0.02, 0.32), Vector3(0, 0.16, 0.37), 0.045, glow, {"glow": 1.0})
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var antler := bp.part("ear_" + n, "head", Vector3(side * 0.28, 0.2, -0.1), "ear", {"side": side, "kind": "solid"})
		antler.tube([Vector3.ZERO, Vector3(side * 0.33, 0.16, -0.02), Vector3(side * 0.5, 0.46, -0.05), Vector3(side * 0.46, 0.76, -0.08)], [0.07, 0.05, 0.032, 0.008], pale, {"end": glow, "gloss": 0.6})
		antler.tube([Vector3(side * 0.34, 0.17, -0.02), Vector3(side * 0.64, 0.2, 0.02), Vector3(side * 0.8, 0.38, 0.02)], [0.038, 0.025, 0.006], pale, {"end": glow})
		antler.tube([Vector3(side * 0.49, 0.45, -0.05), Vector3(side * 0.68, 0.6, -0.04)], [0.025, 0.006], pale, {"end": glow})
		# Lange Arme mit Klauen
		var arm := bp.part("arm_" + n, "body", Vector3(side * 0.6, 1.62, 0.02), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.34, -0.3, 0.06), Vector3(side * 0.4, -0.65, 0.24), Vector3(side * 0.38, -0.88, 0.37)], [0.17, 0.11, 0.12, 0.17], color, {"end": dark})
		arm.ball(Vector3(side * 0.38, -0.98, 0.43), Vector3(0.13, 0.12, 0.13), pale)
		for f in 4:
			var fx := side * (0.27 + f * 0.085)
			arm.tube([Vector3(side * 0.38, -0.99, 0.44), Vector3(fx, -1.14, 0.59 - absf(f - 1.5) * 0.03), Vector3(fx * 0.97, -1.31, 0.59)], [0.045, 0.028, 0.004], pale, {"sides": 6, "kind": "solid"})
		# Frostfeuer in den Händen
		var orb := bp.part("orb_" + n, "body", Vector3(side * 0.98, 0.98, 0.72), "float", {"phase": side * 2.0, "kind": "ember"})
		orb.ball(Vector3.ZERO, Vector3.ONE * 0.11, glow, {"glow": 0.5, "seg": 12, "rings": 8})
		for i in 3:
			var a := TAU * i / 3.0
			orb.crystal(Vector3(cos(a), 0, sin(a)) * 0.14, Vector3(cos(a), 0.5, sin(a)) * 0.24, 0.03, glow.lightened(0.3), {"glow": 0.8})
	# Kreisende Splitter und Nebelringe
	var shards := bp.part("orbit", "", Vector3(0, 1.75, 0), "orbit", {"kind": "solid"})
	for i in 7:
		var a := TAU * i / 7.0
		var at := Vector3(cos(a) * 1.3, sin(a * 3.0) * 0.34, sin(a) * 1.05)
		shards.crystal(at + Vector3(0, -0.11, 0), at + Vector3(cos(a) * 0.05, 0.19, sin(a) * 0.05), 0.065, Color("a692f0"), {"glow": 0.3})
	var ring := bp.part("orbit_low", "", Vector3(0, 0.22, 0), "orbit", {"phase": 2.0})
	for arc in 3:
		var points: Array = []
		for i in 7:
			var a := TAU * (arc / 3.0 + i / 6.0 * 0.22)
			points.append(Vector3(cos(a) * 1.12, sin(i / 6.0 * PI) * 0.1, sin(a) * 1.12))
		ring.tube(points, [0.02, 0.09, 0.13, 0.14, 0.13, 0.09, 0.02], Color(pale.r, pale.g, pale.b, 0.6), {"sides": 8, "wave": 0.3})
