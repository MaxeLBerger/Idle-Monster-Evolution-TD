class_name EnemyModels
extends RefCounted
## Nebelwesen: halb durchscheinend, unten in Fetzen aufgelöst, glühende Augen.
## Jeder Bauplan ist für die Größe REFERENCE entworfen und wird auf den Katalogwert skaliert.

const REFERENCE := {"basaltkneifer": 0.56, "blasenkugel": 0.53, "spiegelschwan": 0.58, "harzschnecke": 0.58,
		"kohlenpanzer": 0.62, "wolkenrochen": 0.52, "finsterniskern": 0.55,
		"nebling": 0.45, "huscher": 0.35, "klotz": 0.75, "motte": 0.28, "panzer": 0.55, "nebelfuerst": 1.25,
		"irrlicht": 0.32, "schildwicht": 0.5, "pflegerin": 0.55, "blase": 0.65, "fetzen": 0.25,
		"schnecke": 0.6, "gischtgeist": 0.44, "gischtkern": 0.36, "sporenfluesterer": 0.46,
		"laternenraeuber": 0.42, "sturmwirbel": 0.48, "kristallschemen": 0.56,
		"nebelhirsch": 1.15, "gischtkoloss": 1.3, "schleierkoenigin": 1.22,
		"aschefuerst": 1.32, "nebelfuerst_erwacht": 1.42}

const EYE_COLD := Color("bffaff")
const EYE_VIOLET := Color("f0c4ff")
const EYE_AMBER := Color("ffcf6e")
const BARK := Color("7b5f4c")


static func build(id: String, color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.ghost = true
	bp.accent = color.lightened(0.35)
	match id:
		"basaltkneifer", "blasenkugel", "spiegelschwan", "kohlenpanzer", "wolkenrochen", "finsterniskern":
			_court(bp, id, color)
		"harzschnecke":
			_schnecke(bp, Color("7563b4"))
			var shell: FigureMesh = bp.parts.shell.mesh
			shell.rock(Vector3.ZERO, Vector3(0.52, 0.48, 0.48), Color("ffac2b"), 81, {"glow": 0.22})
			for side: int in [-1, 1]:
				var coil: Array = []
				var widths: Array = []
				for j in 17:
					coil.append(Vector3(side * 0.47, sin(j * 0.58) * j * 0.021, cos(j * 0.58) * j * 0.021))
					widths.append(0.034)
				shell.tube(coil, widths, Color("fff196"), {"sides": 5, "glow": 0.3})
		"huscher": _huscher(bp, color)
		"klotz": _klotz(bp, color)
		"motte": _motte(bp, color)
		"panzer": _panzer(bp, color)
		"nebelfuerst": _fuerst(bp, color)
		"irrlicht": _irrlicht(bp, color)
		"schildwicht": _schildwicht(bp, color)
		"pflegerin": _pflegerin(bp, color)
		"blase": _blase(bp, color)
		"fetzen": _fetzen(bp, color)
		"schnecke": _schnecke(bp, color)
		"gischtgeist": _gischtgeist(bp, color)
		"gischtkern":
			bp.radius = 0.36
			bp.height = 0.87
			bp.hover = 0.22
			var core := bp.part("body", "", Vector3(0, 0.31, 0), "wobble")
			core.rock(Vector3.ZERO, Vector3(0.25, 0.29, 0.23), Color("286a98"), 126)
			_eyes(bp, "body", Vector3.ZERO, Vector3(0.25, 0.29, 0.25), 0.061, EYE_COLD, 26, 6, 14)
		"sporenfluesterer": _sporenfluesterer(bp, color)
		"laternenraeuber": _laternenraeuber(bp, color)
		"sturmwirbel": _sturmwirbel(bp, color)
		"kristallschemen": _kristallschemen(bp, color)
		"nebelhirsch": _nebelhirsch(bp, color)
		"gischtkoloss": _gischtkoloss(bp, color)
		"schleierkoenigin": _schleierkoenigin(bp, color)
		"aschefuerst": _aschefuerst(bp, color)
		"nebelfuerst_erwacht": _fuerst_erwacht(bp, color)
		_: _nebling(bp, color)
	if EnemyCatalog.is_boss_id(id):
		GuardianModels.adorn(bp, id)
	else:
		MistAttire.adorn(bp, id)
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
		var basis := Basis.from_euler(rot * (PI / 180.0))
		var ink := Color("171332")
		var hue := color.lerp(Color("24cde7") if color == EYE_COLD else (Color("ff9422") if color == EYE_AMBER else Color("c570ff")), 0.66)
		var normal := basis.z * size
		m.ball(pos, Vector3(1.16, 1.16 * tall, 0.47) * size, ink, {"rot": rot, "seg": 10, "rings": 5})
		m.ball(pos + normal * 0.24, Vector3(1, tall, 0.47) * size, hue, {"rot": rot, "glow": 0.32, "seg": 10, "rings": 5})
		m.ball(pos + normal * 0.6, Vector3(0.475, tall * 0.66, 0.2) * size, ink, {"rot": rot, "seg": 7, "rings": 4})
		m.ball(pos + normal * 0.78 + basis * Vector3(-0.22, 0.32, 0) * size, Vector3.ONE * size * 0.25, Color.WHITE, {"glow": 0.6, "seg": 5, "rings": 3})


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
	for side: int in [-1, 1]:
		body.leaf(Vector3(0, 0.39, 0), Vector3(side * 0.25, 0.63, -0.07), 0.13, Color("a6db72"), {"flat": 0.45})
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
			[0.78, 0.55, 0.37, 0.45, 0.3], color, {"sides": 16, "steps": 3})
	_wisps(body, Vector3(0, 0.4, -0.04), Vector3(0.6, 0, 0.55), 0.45, 0.23, color, 10)
	# Schleppe
	for side: float in [-1.0, 0.0, 1.0]:
		body.tube([Vector3(side * 0.3, 0.7, -0.35), Vector3(side * 0.56, 0.24, -0.82), Vector3(side * 0.72, 0.1, -1.3)], [0.2, 0.15, 0.02], color, {"wave": 1.0, "alpha_end": 0.05, "end": pale})
	# Saumzacken und Mittelbahn der Robe
	for i in 11:
		var a := TAU * i / 11.0
		var dir := Vector3(sin(a), 0, cos(a))
		body.leaf(dir * 0.38 + Vector3(0, 1.0, 0), dir * 0.82 + Vector3(0, 0.3 + 0.08 * (i % 3), 0), 0.13, dark, {"bend": dir * 0.06, "up": dir, "steps": 1, "alpha_end": 0.35, "profile": [0.5, 0.9, 1.0, 0.6, 0.04]})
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
	_fuerst_phases(bp, glow, pale, dark)
	var ring := bp.part("orbit_low", "", Vector3(0, 0.22, 0), "orbit", {"phase": 2.0})
	for arc in 3:
		var points: Array = []
		for i in 7:
			var a := TAU * (arc / 3.0 + i / 6.0 * 0.22)
			points.append(Vector3(cos(a) * 1.12, sin(i / 6.0 * PI) * 0.1, sin(a) * 1.12))
		ring.tube(points, [0.02, 0.09, 0.13, 0.14, 0.13, 0.09, 0.02], Color(pale.r, pale.g, pale.b, 0.6), {"sides": 8, "wave": 0.3})


## Irrlicht: flackernde Flamme mit heißem Kern und langem Schweif, sichtbar auf dem Sprung.
static func _irrlicht(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 0.95
	bp.radius = 0.32
	bp.hover = 0.3
	bp.pool = Color(0.35, 0.95, 0.9, 0.3)
	var shell := Color(color, 0.62)
	var body := bp.part("body", "", Vector3(0, 0.24, 0), "", {"rot": Vector3(8, 0, 0)})
	var radii := Vector3(0.22, 0.21, 0.21)
	body.ball(Vector3.ZERO, radii, shell, {"top_point": 0.5, "glow": 0.12, "seg": 18, "rings": 12})
	var core := bp.part("core", "body", Vector3(0, -0.02, 0), "flame", {"kind": "ember"})
	core.ball(Vector3.ZERO, Vector3(0.14, 0.14, 0.13), color.lightened(0.55), {"top_point": 0.7, "glow": 0.4, "seg": 14, "rings": 10})
	# Flammenzungen: eine große Locke und zwei kleine.
	var tip := bp.part("tip", "body", Vector3(0, 0.17, -0.02), "flame", {"phase": 1.0})
	tip.tube([Vector3.ZERO, Vector3(0.02, 0.17, -0.02), Vector3(0.11, 0.3, -0.05), Vector3(0.21, 0.31, -0.07)],
			[0.13, 0.075, 0.035, 0.006], shell, {"end": color.lightened(0.6), "alpha_end": 0.35, "glow": 0.25})
	for side: float in [-1.0, 1.0]:
		var lick := bp.part("lick_" + ("l" if side < 0.0 else "r"), "body", Vector3(side * 0.13, 0.09, -0.04), "flame", {"phase": side * 2.0})
		lick.tube([Vector3.ZERO, Vector3(side * 0.09, 0.09, -0.03), Vector3(side * 0.1, 0.2, -0.06)],
				[0.07, 0.04, 0.005], shell, {"end": color.lightened(0.5), "alpha_end": 0.25, "glow": 0.2})
	body.tube([Vector3(0, -0.04, -0.1), Vector3(0, -0.07, -0.34), Vector3(0.04, 0.0, -0.56), Vector3(-0.02, 0.1, -0.76)],
			[0.15, 0.09, 0.05, 0.006], shell, {"end": color.lightened(0.5), "alpha_end": 0.05, "wave": 0.9, "glow": 0.2})
	_eyes(bp, "body", Vector3.ZERO, radii, 0.064, EYE_AMBER, 28.0, 6.0, 18.0, 0.9)
	var sparks := bp.part("orbit", "", Vector3(0, 0.14, 0), "orbit", {"kind": "ember"})
	for i in 3:
		var a := TAU * i / 3.0
		sparks.ball(Vector3(cos(a) * 0.36, sin(a * 2.0) * 0.1, sin(a) * 0.36), Vector3.ONE * (0.035 - i * 0.006), color.lightened(0.5), {"glow": 0.5})


## Schleierwächter: breite Schultern, spitze Kapuze, Nebelschild vor dem Bauch.
static func _schildwicht(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 1.25
	bp.radius = 0.52
	bp.hover = 0.07
	var dark := color.darkened(0.3)
	var pale := color.lightened(0.45)
	var gold := Color("d9b46a")
	var body := bp.part("body", "", Vector3(0, 0.1, 0), "")
	body.tube([Vector3(0, 0.12, -0.02), Vector3(0, 0.38, -0.02), Vector3(0, 0.64, -0.01)], [0.34, 0.27, 0.29], color, {"sides": 18})
	_wisps(body, Vector3(0, 0.18, -0.03), Vector3(0.26, 0, 0.23), 0.22, 0.13, color, 7)
	var armor := bp.part("armor", "body", Vector3(0, 0.66, 0), "", {"kind": "solid"})
	for side: float in [-1.0, 1.0]:
		armor.rock(Vector3(side * 0.34, 0.03, -0.02), Vector3(0.2, 0.14, 0.2), dark, 111 + int(side), {"jitter": 0.1, "rot": Vector3(0, 0, -side * 22.0)})
		armor.crystal(Vector3(side * 0.36, 0.1, -0.02), Vector3(side * 0.56, 0.32, -0.08), 0.06, pale, {"glow": 0.15})
	var radii := Vector3(0.23, 0.22, 0.21)
	var head := bp.part("head", "", Vector3(0, 0.92, 0.04), "head")
	head.ball(Vector3(0, 0.02, -0.03), Vector3(0.27, 0.27, 0.24), color, {"top_point": 0.75})
	head.ball(Vector3(0, -0.02, 0.05), radii, dark.darkened(0.3))
	_eyes(bp, "head", Vector3(0, -0.02, 0.05), radii, 0.058, EYE_COLD, 27.0, 4.0, 4.0, 0.7)
	head.crystal(Vector3(0, 0.15, 0.2), Vector3(0, 0.3, 0.24), 0.035, EYE_COLD, {"glow": 0.8})
	# Der Schild: Eisnebel mit Goldrand und leuchtendem Zeichen.
	var ward := bp.part("ward", "body", Vector3(0, 0.34, 0.37), "sway", {"kind": "solid", "rot": Vector3(-6, 0, 0)})
	ward.ball(Vector3.ZERO, Vector3(0.25, 0.3, 0.06), color.lerp(Color("c6dcff"), 0.4), {"bottom_point": 0.3, "gloss": 0.7, "seg": 18, "rings": 12})
	ward.tube([Vector3(0, -0.38, 0.01), Vector3(-0.2, -0.17, 0.03), Vector3(-0.26, 0.08, 0.03), Vector3(-0.17, 0.26, 0.03),
			Vector3(0, 0.31, 0.04), Vector3(0.17, 0.26, 0.03), Vector3(0.26, 0.08, 0.03), Vector3(0.2, -0.17, 0.03), Vector3(0, -0.38, 0.01)],
			[0.028, 0.028, 0.028, 0.028, 0.028, 0.028, 0.028, 0.028, 0.028], gold, {"gloss": 0.7, "sides": 7})
	FigureParts.star(ward, Vector3(0, -0.01, 0.075), 0.12, EYE_COLD)
	for side: float in [-1.0, 1.0]:
		body.tube([Vector3(side * 0.34, 0.5, 0.0), Vector3(side * 0.4, 0.3, 0.2), Vector3(side * 0.25, 0.27, 0.36)], [0.1, 0.08, 0.075], color)


## Dunstweberin: hohe Gestalt mit breiter Haube, hält ein leuchtendes Knäuel, das heilt.
static func _pflegerin(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 1.4
	bp.radius = 0.46
	bp.hover = 0.14
	bp.pool = Color(0.55, 1.0, 0.72, 0.28)
	var mend := Color("b6ffd2")
	var dark := color.darkened(0.3)
	var pale := color.lightened(0.4)
	var body := bp.part("body", "", Vector3(0, 0.1, 0), "")
	body.tube([Vector3(0, 0.1, -0.02), Vector3(0, 0.34, -0.02), Vector3(0, 0.6, 0.0), Vector3(0, 0.8, 0.01)], [0.35, 0.21, 0.14, 0.13], color, {"sides": 18})
	_wisps(body, Vector3(0, 0.16, -0.03), Vector3(0.27, 0, 0.25), 0.24, 0.12, color, 7)
	body.tube([Vector3(-0.16, 0.74, 0.08), Vector3(0, 0.68, 0.17), Vector3(0.16, 0.74, 0.08)], [0.04, 0.055, 0.04], pale)
	var radii := Vector3(0.21, 0.2, 0.19)
	var head := bp.part("head", "", Vector3(0, 1.04, 0.02), "head")
	head.ball(Vector3.ZERO, radii, color.lightened(0.1))
	_eyes(bp, "head", Vector3.ZERO, radii, 0.05, EYE_VIOLET, 27.0, -2.0, -10.0, 1.0)
	# Breite Haube mit Dutt und zwei Nadeln.
	head.ball(Vector3(0, 0.15, -0.05), Vector3(0.4, 0.055, 0.37), dark, {"rot": Vector3(-14, 0, 0), "seg": 22})
	head.ball(Vector3(0, 0.23, -0.08), Vector3(0.17, 0.13, 0.16), color)
	var needles := bp.part("needles", "head", Vector3(0, 0.32, -0.09), "", {"kind": "solid"})
	for side: float in [-1.0, 1.0]:
		needles.tube([Vector3(-side * 0.12, -0.08, 0), Vector3(side * 0.25, 0.2, 0)], [0.018, 0.012], Color("d9b46a"), {"gloss": 0.7, "sides": 6})
		needles.ball(Vector3(side * 0.25, 0.2, 0), Vector3.ONE * 0.035, mend, {"glow": 0.7})
	# Lange Arme, die das Knäuel halten.
	for side: float in [-1.0, 1.0]:
		body.tube([Vector3(side * 0.11, 0.68, 0.0), Vector3(side * 0.36, 0.53, 0.16), Vector3(side * 0.17, 0.52, 0.4)], [0.07, 0.042, 0.035], color.lightened(0.12))
		body.ball(Vector3(side * 0.16, 0.52, 0.41), Vector3.ONE * 0.055, pale)
	var yarn := bp.part("yarn", "body", Vector3(0, 0.57, 0.43), "float", {"kind": "solid"})
	yarn.ball(Vector3.ZERO, Vector3.ONE * 0.11, mend, {"glow": 0.45})
	for k in 3:
		var tilt := Basis.from_euler(Vector3(k * 1.05 + 0.3, k * 0.7, k * 0.5))
		var loop: Array = []
		for i in 9:
			var a := TAU * i / 8.0
			loop.append(tilt * Vector3(cos(a) * 0.125, 0, sin(a) * 0.125))
		yarn.tube(loop, [0.013, 0.013, 0.013, 0.013, 0.013, 0.013, 0.013, 0.013, 0.013], mend.lightened(0.4), {"glow": 0.6, "sides": 4, "steps": 2})
	var threads := bp.part("orbit", "", Vector3(0, 0.34, 0), "orbit", {"kind": "solid"})
	for arc in 3:
		var points: Array = []
		for i in 6:
			var a := TAU * (arc / 3.0 + i / 5.0 * 0.24)
			points.append(Vector3(cos(a) * 0.46, sin(i / 5.0 * PI) * 0.09 + arc * 0.07, sin(a) * 0.46))
		threads.tube(points, [0.004, 0.018, 0.022, 0.022, 0.018, 0.004], mend, {"glow": 0.6, "sides": 4, "steps": 2})
		threads.ball(points[5], Vector3.ONE * 0.03, mend, {"glow": 0.8})


## Dunstblase: durchsichtiger Ball, in dem die drei Fetzen schon zappeln.
static func _blase(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 1.45
	bp.radius = 0.62
	bp.hover = 0.16
	var skin := Color(color.lightened(0.15), 0.42)
	var body := bp.part("body", "", Vector3(0, 0.66, 0), "wobble")
	var radii := Vector3(0.58, 0.55, 0.55)
	body.ball(Vector3.ZERO, radii, skin, {"seg": 28, "rings": 18})
	_wisps(body, Vector3(0, -0.46, -0.03), Vector3(0.24, 0, 0.2), 0.2, 0.11, color, 6)
	# Glanzlichter wie auf einer Seifenblase.
	var shine: Array = []
	for i in 5:
		var at := FigureParts.on_surface(Vector3.ZERO, radii, -66.0 + i * 8.0, 24.0 + i * 9.0 - i * i * 0.6, 1.015)
		shine.append(at["pos"])
	body.tube(shine, [0.006, 0.022, 0.028, 0.02, 0.006], Color(1, 1, 1, 0.75), {"sides": 6, "glow": 0.1})
	_eyes(bp, "body", Vector3.ZERO, radii, 0.095, EYE_VIOLET, 20.0, 15.0, -8.0, 0.7)
	body.ball(Vector3(0, 0.01, 0.55), Vector3(0.075, 0.055, 0.02), color.darkened(0.6))
	var brood := bp.part("brood", "body", Vector3(0, -0.05, 0), "float", {"kind": "solid"})
	var brood_eyes := bp.part("brood_eyes", "brood", Vector3.ZERO, "", {"kind": "ember"})
	var shred := color.darkened(0.45)
	for i in 3:
		var a := TAU * i / 3.0 + 0.9
		var out := Vector3(sin(a), 0, cos(a))
		var at := out * 0.27 + Vector3(0, -0.16 + 0.07 * i, 0)
		brood.ball(at, Vector3.ONE * 0.13, shred, {"seg": 10, "rings": 7})
		for s: float in [-1.0, 1.0]:
			var side := out.cross(Vector3.UP) * s
			brood.tube([at, at + side * 0.14 + Vector3(0, 0.1, 0)], [0.06, 0.006], shred, {"sides": 5})
			brood_eyes.ball(at + out * 0.12 + side * 0.048 + Vector3(0, 0.02, 0), Vector3.ONE * 0.028, EYE_COLD, {"glow": 0.6})


## Nebelfetzen: ein abgerissenes Stückchen Dunst, zackig und flatterig.
static func _fetzen(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 0.62
	bp.radius = 0.27
	bp.hover = 0.22
	var body := bp.part("body", "", Vector3(0, 0.19, 0), "")
	var radii := Vector3(0.15, 0.14, 0.13)
	body.ball(Vector3.ZERO, radii, color, {"seg": 14, "rings": 10})
	for p: Array in [[-0.26, 0.21, -0.02], [-0.09, 0.3, -0.06], [0.2, 0.25, -0.04], [-0.3, -0.02, -0.03], [0.29, 0.04, -0.05]]:
		var tip := Vector3(p[0], p[1], p[2])
		body.leaf(tip * 0.25, tip, 0.075, color.darkened(0.08), {"end": color.lightened(0.3), "alpha_end": 0.3, "up": Vector3.BACK, "profile": [1.0, 0.7, 0.3, 0.03], "bend": Vector3(0, 0.03, 0)})
	for x: float in [-0.07, 0.08]:
		body.tube([Vector3(x, -0.07, -0.03), Vector3(x * 1.8, -0.18, -0.12), Vector3(x * 1.2, -0.22, -0.25)],
				[0.07, 0.035, 0.005], color, {"alpha_end": 0.05, "wave": 1.0})
	_eyes(bp, "body", Vector3.ZERO, radii, 0.05, EYE_COLD, 28.0, 5.0, -12.0, 1.2)

## Was beim Nebelfürsten erst später erscheint: ab Phase 2 Frostschilde, ab Phase 3 Zornflammen.
static func _fuerst_phases(bp: FigureBlueprint, glow: Color, pale: Color, dark: Color) -> void:
	var ward := bp.part("orbit_ward", "", Vector3(0, 1.25, 0), "orbit", {"kind": "solid", "from_phase": 2, "phase": 1.0})
	for i in 4:
		var a := TAU * i / 4.0
		var out := Vector3(cos(a), 0, sin(a))
		var side := out.cross(Vector3.UP)
		var at := out * 1.55
		ward.crystal(at + Vector3(0, -0.45, 0), at + out * 0.05 + Vector3(0, 0.55, 0), 0.19, pale, {"glow": 0.35})
		for s: float in [-1.0, 1.0]:
			ward.crystal(at + side * s * 0.17 + Vector3(0, -0.2, 0), at + side * s * 0.33 + Vector3(0, 0.26, 0), 0.09, glow.darkened(0.15), {"glow": 0.45})

	var fire := Color("ff4f7a")
	var hot := Color("ffc46b")
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var blaze := bp.part("fury_" + n, "body", Vector3(side * 0.6, 1.86, -0.08), "flame", {"kind": "ember", "from_phase": 3, "phase": side})
		blaze.ball(Vector3(0, 0.2, 0), Vector3(0.17, 0.27, 0.15), fire, {"top_point": 0.9, "glow": 0.3, "seg": 12, "rings": 10})
		blaze.ball(Vector3(side * 0.16, 0.08, 0), Vector3(0.1, 0.17, 0.09), fire.darkened(0.15), {"top_point": 0.9, "glow": 0.3, "seg": 8, "rings": 8})
		blaze.ball(Vector3(0, 0.13, 0.11), Vector3(0.08, 0.14, 0.07), hot, {"top_point": 0.7, "glow": 0.5, "seg": 8, "rings": 8})
	var mane := bp.part("fury_crown", "head", Vector3(0, 0.3, -0.18), "flame", {"kind": "ember", "from_phase": 3, "phase": 2.0})
	for p: Array in [[0.0, 0.62, 0.19], [-0.24, 0.44, 0.13], [0.24, 0.44, 0.13]]:
		var x: float = p[0]
		var h: float = p[1]
		var w: float = p[2]
		mane.tube([Vector3(x, -0.05, 0), Vector3(x * 1.3, h * 0.55, -0.06), Vector3(x * 1.55, h, -0.2)], [w, w * 0.6, 0.01], fire, {"end": hot, "glow": 0.4})
	var cracks := bp.part("fury_cracks", "body", Vector3(0, 1.3, 0), "", {"kind": "ember", "from_phase": 3})
	for k: Array in [[[-0.06, 0.2, 0.46], [-0.17, -0.04, 0.45], [-0.1, -0.3, 0.4], [-0.2, -0.55, 0.45]],
			[[0.08, 0.14, 0.46], [0.2, -0.1, 0.44], [0.14, -0.4, 0.42], [0.27, -0.66, 0.47]]]:
		var points: Array = []
		for q: Array in k:
			points.append(Vector3(q[0], q[1], q[2]))
		cracks.tube(points, [0.012, 0.028, 0.022, 0.006], fire, {"end": dark.lerp(hot, 0.7), "glow": 0.5, "sides": 5})


## Nebelschnecke: schweres Schneckenhaus aus Nebelfels und Fühler.
static func _schnecke(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 0.95
	bp.radius = 0.6
	var body := bp.part("body", "", Vector3(0, 0.22, 0.05), "")
	body.ball(Vector3(0, 0, 0.06), Vector3(0.32, 0.2, 0.48), color, {"seg": 16, "rings": 10})
	_wisps(body, Vector3(0, -0.06, -0.2), Vector3(0.22, 0, 0.16), 0.18, 0.1, color, 4, 0.25)
	var shell := bp.part("shell", "body", Vector3(0, 0.34, -0.14), "", {"kind": "solid"})
	shell.ball(Vector3.ZERO, Vector3(0.38, 0.36, 0.38), color.darkened(0.26), {"seg": 16, "rings": 10})
	shell.tube([Vector3(-0.34, 0.0, 0.0), Vector3(0, 0.34, 0.06), Vector3(0.34, 0.0, 0.0)], [0.05, 0.065, 0.05], color.lightened(0.2), {"sides": 6})
	var head := bp.part("head", "", Vector3(0, 0.34, 0.44), "head")
	var radii := Vector3(0.2, 0.18, 0.2)
	head.ball(Vector3.ZERO, radii, color.lightened(0.08), {"seg": 14, "rings": 10})
	_eyes(bp, "head", Vector3.ZERO, radii, 0.052, EYE_COLD, 28.0, 10.0, 10.0)
	for side: float in [-1.0, 1.0]:
		head.tube([Vector3(side * 0.08, 0.12, 0.06), Vector3(side * 0.14, 0.32, 0.16)], [0.025, 0.015], color.lightened(0.25), {"sides": 5})


## Gischtgeist: sprudelnde Wassernebel-Gestalt mit Schaumkrone.
static func _gischtgeist(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 1.05
	bp.radius = 0.44
	bp.hover = 0.24
	var body := bp.part("body", "", Vector3(0, 0.36, 0), "")
	var radii := Vector3(0.32, 0.34, 0.3)
	body.ball(Vector3.ZERO, radii, color, {"top_point": 0.4, "wave": 0.45, "seg": 18, "rings": 12})
	_wisps(body, Vector3(0, -0.16, -0.02), Vector3(0.2, 0, 0.18), 0.32, 0.12, color.lightened(0.25), 5, 0.15)
	for side: float in [-1.0, 1.0]:
		body.leaf(Vector3(side * 0.24, 0.1, 0.0), Vector3(side * 0.46, 0.28, -0.16), 0.1, color.lightened(0.35), {"flat": 0.7})
	_eyes(bp, "body", Vector3.ZERO, radii, 0.068, EYE_COLD, 26.0, 8.0, 14.0)


## Sporenflüsterer: schwebende Pilzkappe aus Nebel mit leuchtenden Sporen.
static func _sporenfluesterer(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 1.15
	bp.radius = 0.46
	bp.hover = 0.22
	var body := bp.part("body", "", Vector3(0, 0.32, 0), "")
	var radii := Vector3(0.24, 0.26, 0.22)
	body.ball(Vector3.ZERO, radii, color, {"seg": 16, "rings": 10})
	_wisps(body, Vector3(0, -0.16, 0), Vector3(0.18, 0, 0.16), 0.3, 0.1, color, 6)
	body.ball(Vector3(0, 0.26, -0.02), Vector3(0.42, 0.14, 0.4), Color("913ba6"), {"seg": 16, "rings": 8})
	for i in 4:
		var a := TAU * i / 4.0
		body.ball(Vector3(cos(a) * 0.24, 0.34, sin(a) * 0.24), Vector3.ONE * 0.055, EYE_COLD, {"glow": 0.7, "seg": 8, "rings": 6})
	_eyes(bp, "body", Vector3.ZERO, radii, 0.062, EYE_VIOLET, 26.0, 4.0, -6.0)


## Laternenräuber: flinker Kapuzenschemen mit schwebender goldener Beutelaterne.
static func _laternenraeuber(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 1.05
	bp.radius = 0.42
	bp.hover = 0.18
	var body := bp.part("body", "", Vector3(0, 0.32, 0), "", {"rot": Vector3(12, 0, 0)})
	var radii := Vector3(0.26, 0.28, 0.25)
	body.ball(Vector3.ZERO, radii, color, {"top_point": 0.6, "seg": 16, "rings": 10})
	_wisps(body, Vector3(0, -0.16, -0.04), Vector3(0.18, 0, 0.16), 0.28, 0.1, color, 5, 0.2)
	_eyes(bp, "body", Vector3.ZERO, radii, 0.062, EYE_AMBER, 26.0, 8.0, 18.0)
	var orb := bp.part("lantern", "body", Vector3(0.42, 0.03, 0.26), "lantern", {"kind": "solid"})
	orb.ball(Vector3.ZERO, Vector3.ONE * 0.11, EYE_AMBER, {"glow": 0.9, "seg": 10, "rings": 8})


## Sturmwirbel: kreiselnder Nebeltrichter mit wirbelnden Bändern.
static func _sturmwirbel(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 1.2
	bp.radius = 0.48
	bp.hover = 0.2
	var body := bp.part("body", "", Vector3(0, 0.18, 0), "")
	body.tube([Vector3(0, 0.0, 0), Vector3(0, 0.34, 0), Vector3(0, 0.72, 0)], [0.1, 0.26, 0.38], color, {"sides": 14, "wave": 0.4})
	body.leaf(Vector3(0, 0.88, 0), Vector3(0.12, 0.92, -0.88), 0.14, Color("f45333"), {"flat": 0.3, "wave": 0.9})
	var radii := Vector3(0.36, 0.31, 0.37)
	body.ball(Vector3(0, 0.66, 0), radii, color.lightened(0.12), {"seg": 16, "rings": 10})
	_eyes(bp, "body", Vector3(0, 0.66, 0), radii, 0.065, EYE_COLD, 26.0, 8.0, 16.0)
	var orbit := bp.part("orbit", "", Vector3(0, 0.46, 0), "orbit")
	for i in 3:
		var a := TAU * i / 3.0
		orbit.leaf(Vector3(cos(a) * 0.36, 0.0, sin(a) * 0.36), Vector3(cos(a + 0.9) * 0.46, 0.14, sin(a + 0.9) * 0.46), 0.09, color.lightened(0.3), {"flat": 0.8})


## Kristallschemen: schwebender Nebelkern im Kristallkäfig.
static func _kristallschemen(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 1.3
	bp.radius = 0.54
	bp.hover = 0.24
	var body := bp.part("body", "", Vector3(0, 0.46, 0), "")
	var radii := Vector3(0.32, 0.38, 0.3)
	body.ball(Vector3.ZERO, radii, color, {"seg": 16, "rings": 10})
	_wisps(body, Vector3(0, -0.24, 0), Vector3(0.22, 0, 0.2), 0.28, 0.12, color, 5)
	_eyes(bp, "body", Vector3.ZERO, radii, 0.068, EYE_VIOLET, 26.0, 6.0, 12.0)
	var orbit := bp.part("orbit", "", Vector3(0, 0.31, 0), "orbit", {"kind": "solid"})
	for i in 4:
		var a := TAU * i / 4.0
		orbit.crystal(Vector3(cos(a) * 0.48, -0.14, sin(a) * 0.48), Vector3(cos(a) * 0.52, 0.26, sin(a) * 0.52), 0.08, color.lightened(0.35), {"glow": 0.45})


## Akt-I-Boss: Nebelhirsch mit mächtigem Geweih und schwebender Mähne.
static func _nebelhirsch(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 2.65
	bp.radius = 1.05
	bp.accent = EYE_COLD
	bp.pool = Color(0.35, 0.65, 0.72, 0.5)
	bp.hover = 0.0
	var body := bp.part("body", "", Vector3(0, 0.9, -0.12), "")
	body.ball(Vector3.ZERO, Vector3(0.55, 0.48, 0.8), color, {"seg": 18, "rings": 12})
	_wisps(body, Vector3(0, -0.28, -0.1), Vector3(0.42, 0, 0.55), 0.55, 0.18, color, 7)
	var head := bp.part("head", "", Vector3(0, 1.72, 0.56), "head")
	var radii := Vector3(0.35, 0.354, 0.38)
	head.ball(Vector3.ZERO, radii, color.lightened(0.08), {"seg": 16, "rings": 10})
	_eyes(bp, "head", Vector3.ZERO, radii, 0.08, EYE_COLD, 28.0, 10.0, 16.0)
	for side: float in [-1.0, 1.0]:
		var ant := bp.part("ear_" + ("l" if side < 0.0 else "r"), "head", Vector3(side * 0.24, 0.24, -0.06), "ear", {"side": side, "kind": "solid"})
		ant.tube([Vector3.ZERO, Vector3(side * 0.42, 0.36, -0.06), Vector3(side * 0.62, 0.82, -0.14)], [0.07, 0.045, 0.012], color.lightened(0.4), {"end": EYE_COLD})
		ant.tube([Vector3(side * 0.38, 0.34, -0.06), Vector3(side * 0.76, 0.42, 0.08)], [0.04, 0.012], color.lightened(0.4), {"end": EYE_COLD})
	var orbit := bp.part("orbit", "", Vector3(0, 1.4, 0), "orbit", {"from_phase": 2})
	for i in 5:
		var a := TAU * i / 5.0
		orbit.leaf(Vector3(cos(a) * 1.1, 0, sin(a) * 1.0), Vector3(cos(a) * 1.35, 0.22, sin(a) * 1.2), 0.14, EYE_COLD, {"glow": 0.45})


## Akt-II-Boss: Gischtkoloss mit schweren Felsschultern und Wasserherz.
static func _gischtkoloss(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 2.9
	bp.radius = 1.18
	bp.hover = 0.08
	bp.accent = EYE_COLD
	bp.pool = Color(0.25, 0.65, 0.85, 0.55)
	var body := bp.part("body", "", Vector3(0, 1.15, 0), "")
	var radii := Vector3(0.84, 0.82, 0.7)
	body.ball(Vector3.ZERO, radii, color, {"seg": 18, "rings": 12})
	_wisps(body, Vector3(0, -0.58, 0), Vector3(0.55, 0, 0.45), 0.5, 0.24, color.lightened(0.2), 7)
	_eyes(bp, "body", Vector3(0, 0.12, 0), radii, 0.136, EYE_COLD, 24.0, 22.0, 18.0)
	var armor := bp.part("armor", "body", Vector3(0, 0.35, 0), "", {"kind": "solid"})
	armor.crystal(Vector3(0, -0.22, 0.66), Vector3(0, 0.16, 0.82), 0.16, EYE_COLD, {"glow": 0.9})
	for side: float in [-1.0, 1.0]:
		var plate := bp.part("plate%d" % int(side), "body", Vector3(0, 0.35, 0), "", {"kind": "solid"})
		plate.rock(Vector3(side * 0.78, 0.45, 0.0), Vector3(0.45, 0.34, 0.42), color.darkened(0.32), 201 + int(side), {"jitter": 0.16})
		var arm := bp.part("arm_" + ("l" if side < 0.0 else "r"), "body", Vector3(side * 0.82, 0.15, 0.06), "arm", {"side": side})
		arm.tube([Vector3.ZERO, Vector3(side * 0.32, -0.55, 0.14), Vector3(side * 0.34, -0.95, 0.25)], [0.24, 0.2, 0.24], color)
	var ward := bp.part("orbit_ward", "", Vector3(0, 1.3, 0), "orbit", {"kind": "solid", "from_phase": 2})
	for i in 4:
		var a := TAU * i / 4.0
		ward.rock(Vector3(cos(a) * 1.45, 0, sin(a) * 1.35), Vector3(0.24, 0.32, 0.2), color.darkened(0.2), 210 + i, {"jitter": 0.15})


## Akt-III-Boss: Schleierkönigin mit Mondkrone und schwebenden Seidenringen.
static func _schleierkoenigin(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 2.95
	bp.radius = 1.1
	bp.hover = 0.22
	bp.accent = EYE_VIOLET
	bp.pool = Color(0.5, 0.38, 0.88, 0.55)
	var body := bp.part("body", "", Vector3(0, 0.2, 0), "")
	body.tube([Vector3(0, 0.1, 0), Vector3(0, 0.95, 0), Vector3(0, 1.75, 0)], [0.76, 0.38, 0.34], color, {"sides": 16})
	_wisps(body, Vector3(0, 0.3, 0), Vector3(0.55, 0, 0.5), 0.45, 0.2, color.lightened(0.2), 8)
	var head := bp.part("head", "", Vector3(0, 2.24, 0.08), "head")
	var radii := Vector3(0.365, 0.368, 0.33)
	head.ball(Vector3.ZERO, radii, color.lightened(0.1), {"seg": 16, "rings": 10})
	_eyes(bp, "head", Vector3.ZERO, radii, 0.078, EYE_VIOLET, 26.0, 6.0, -8.0)
	var crown := bp.part("crown", "head", Vector3(0, 0.3, 0), "", {"kind": "solid"})
	for side: float in [-1.0, 1.0]:
		crown.tube([Vector3(0, 0.0, 0.1), Vector3(side * 0.28, 0.24, 0.06), Vector3(side * 0.22, 0.58, 0.0)], [0.05, 0.04, 0.015], Color("d9b46a"), {"gloss": 0.7})
	crown.crystal(Vector3(0, 0.08, 0.18), Vector3(0, 0.42, 0.2), 0.08, EYE_COLD, {"glow": 0.95})
	var orbit := bp.part("orbit", "", Vector3(0, 1.35, 0), "orbit", {"kind": "solid"})
	for i in 6:
		var a := TAU * i / 6.0
		orbit.ball(Vector3(cos(a) * 1.15, sin(a * 2.0) * 0.28, sin(a) * 1.0), Vector3.ONE * 0.1, EYE_VIOLET if i % 2 == 0 else EYE_COLD, {"glow": 0.85, "seg": 8, "rings": 6})


## Akt-IV-Boss: Aschefürst mit Rauchschwingen und glühendem Kupferkern.
static func _aschefuerst(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 3.05
	bp.radius = 1.2
	bp.hover = 0.2
	bp.accent = EYE_AMBER
	bp.pool = Color(0.85, 0.42, 0.28, 0.55)
	var body := bp.part("body", "", Vector3(0, 0.3, 0), "")
	body.tube([Vector3(0, 0.1, 0), Vector3(0, 1.0, 0), Vector3(0, 1.85, 0)], [0.72, 0.46, 0.42], color, {"sides": 16})
	_wisps(body, Vector3(0, 0.32, 0), Vector3(0.55, 0, 0.5), 0.45, 0.22, color, 8)
	var head := bp.part("head", "", Vector3(0, 2.34, 0.1), "head")
	var radii := Vector3(0.35, 0.36, 0.33)
	head.ball(Vector3.ZERO, radii, color.darkened(0.2), {"seg": 16, "rings": 10})
	_eyes(bp, "head", Vector3.ZERO, radii, 0.084, EYE_AMBER, 26.0, 10.0, 22.0)
	var armor := bp.part("armor", "body", Vector3(0, 1.45, 0), "", {"kind": "solid"})
	armor.crystal(Vector3(0, -0.12, 0.45), Vector3(0, 0.22, 0.62), 0.16, EYE_AMBER, {"glow": 0.95})
	for side: float in [-1.0, 1.0]:
		var wing := bp.part("wing_" + ("l" if side < 0.0 else "r"), "body", Vector3(side * 0.42, 1.6, -0.14), "mantle", {"side": side})
		wing.leaf(Vector3.ZERO, Vector3(side * 1.45, 0.72, -0.35), 0.42, color.darkened(0.15), {"end": EYE_AMBER, "glow": 0.45, "flat": 0.85})
	var orbit := bp.part("orbit", "", Vector3(0, 1.5, 0), "orbit", {"from_phase": 2, "kind": "ember"})
	for i in 5:
		var a := TAU * i / 5.0
		orbit.ball(Vector3(cos(a) * 1.25, sin(a * 2.0) * 0.3, sin(a) * 1.1), Vector3.ONE * 0.11, EYE_AMBER, {"glow": 0.9, "seg": 8, "rings": 6})


## Akt-V-Endboss: Uralter Nebelfürst (Erwachte Form) mit goldenem Urquell-Kern.
static func _fuerst_erwacht(bp: FigureBlueprint, color: Color) -> void:
	bp.height = 3.87
	bp.radius = 1.53
	bp.hover = 0.19
	bp.accent = EYE_AMBER
	bp.pool = Color(0.58, 0.46, 0.95, 0.68)
	var body := bp.part("body", "", Vector3(0, 1.25, 0), "")
	body.tube([Vector3.DOWN, Vector3.ZERO, Vector3.UP * 0.78], [0.87, 0.48, 0.72], color, {"sides": 16})
	_wisps(body, Vector3(0, -0.67, 0), Vector3(0.62, 0, 0.64), 0.57, 0.19, color, 9)
	var head := bp.part("head", "body", Vector3(0, 1.23, 0.14), "head")
	var radii := Vector3(0.49, 0.51, 0.45)
	head.ball(Vector3.ZERO, radii, Color("1e163b"))
	_eyes(bp, "head", Vector3.ZERO, radii, 0.13, EYE_AMBER, 25, 7, 22, 0.95)


static func _court(bp: FigureBlueprint, id: String, color: Color) -> void:
	bp.height = 1.24
	bp.radius = 0.55
	bp.hover = 0.16
	var body := bp.part("body", "", Vector3(0, 0.49, 0), "")
	var radii := Vector3(0.42, 0.38, 0.39)
	match id:
		"basaltkneifer":
			bp.hover = 0.04
			radii = Vector3(0.44, 0.31, 0.34)
			body.rock(Vector3.ZERO, radii, color, 31)
			for side: int in [-1, 1]:
				var claw := bp.part("claw%d" % side, "body", Vector3(side * 0.33, -0.03, 0.16), "arm", {"side": side})
				claw.rock(Vector3(side * 0.18, 0, 0.18), Vector3(0.22, 0.23, 0.26), color, 71)
				for tip in [-0.13, 0.13]:
					claw.crystal(Vector3(side * 0.21, tip, 0.27), Vector3(side * 0.13, tip, 0.56), 0.125, color.lightened(0.3))
				for k in 3:
					var v := Vector3(side * 0.5, -0.1, -0.17 * k)
					body.tube([Vector3.ZERO, v, v + Vector3(side * 0.12, -0.32, 0)], [0.09, 0.088, 0.02], color)
		"blasenkugel":
			body.ball(Vector3.ZERO, radii, color)
			for i in 12:
				var dir := Vector3(cos(TAU * i / 12), sin(TAU * i / 12), 0)
				body.crystal(dir * 0.33, dir * 0.50, 0.067, EYE_VIOLET)
			var bubble := bp.part("bubble", "body", Vector3.ZERO, "float", {"kind": "film"})
			bubble.ball(Vector3.ZERO, Vector3.ONE * 0.59, Color(0.61, 0.87, 1, 0.1), {"glow": 0.12})
			bubble.ball(Vector3(-0.2, 0.36, 0.41), Vector3(0.11, 0.065, 0.048), Color.WHITE, {"glow": 0.6})
		"spiegelschwan":
			bp.height = 1.56
			body.ball(Vector3(0, -0.1, -0.14), Vector3(0.38, 0.26, 0.51), color)
			body.tube([Vector3(0, -0.05, 0.16), Vector3(0, 0.2, 0.32), Vector3(0, 0.48, 0.15), Vector3(0, 0.68, 0.32)], [0.22, 0.115, 0.11, 0.17], color)
			var head := bp.part("head", "body", Vector3(0, 0.68, 0.36), "head")
			radii = Vector3(0.23, 0.19, 0.21)
			head.ball(Vector3.ZERO, radii, color)
			head.crystal(Vector3(0, -0.05, 0.13), Vector3(0, -0.1, 0.48), 0.096, EYE_AMBER)
			for side: int in [-1, 1]:
				var wing := bp.part("wing%d" % side, "body", Vector3(side * 0.26, 0, 0), "wing", {"side": side})
				for j in 4:
					wing.crystal(Vector3.ZERO, Vector3(side * (0.25 + 0.1 * j), 0.08 + j * 0.13, -0.7 + 0.1 * j), 0.13, color.lightened(j * 0.09), {"glow": 0.17})
				head.crystal(Vector3(side * 0.07, 0.09, 0), Vector3(side * 0.17, 0.32, -0.12), 0.06, EYE_VIOLET)
			_eyes(bp, "head", Vector3.ZERO, radii, 0.058, EYE_COLD, 29, 10, 4)
			return
		"kohlenpanzer":
			bp.hover = 0.02
			radii = Vector3(0.33, 0.28, 0.35)
			body.ball(Vector3.ZERO, radii, color)
			var shell := bp.part("carapace", "body", Vector3(0, 0.14, -0.26))
			shell.ball(Vector3.ZERO, Vector3(0.52, 0.41, 0.57), Color("ff681c"), {"glow": 0.45})
			for i in 8:
				var a := i * TAU / 8.0
				shell.rock(Vector3(cos(a) * 0.39, 0.07, sin(a) * 0.42), Vector3(0.22, 0.29, 0.22), color.darkened(0.32), 71 + i)
			shell.rock(Vector3(0, 0.36, 0), Vector3(0.35, 0.17, 0.37), color, 35)
			for i in 4:
				body.ball(Vector3(0.34 if i % 2 else -0.34, -0.25, -0.54 if i < 2 else 0.08), Vector3(0.17, 0.2, 0.17), color)
		"wolkenrochen":
			bp.hover = 0.35
			radii = Vector3(0.38, 0.22, 0.48)
			body.ball(Vector3.ZERO, radii, color)
			for side: int in [-1, 1]:
				var sail := bp.part("wing%d" % side, "body", Vector3(side * 0.24, 0, 0), "fin", {"side": side})
				sail.leaf(Vector3.ZERO, Vector3(side * 0.79, 0.28, -0.27), 0.34, Color("365ea5"), {"flat": 0.67, "end": Color("7ee2e8")})
				sail.tube([Vector3.ZERO, Vector3(side * 0.29, 0.08, 0.28), Vector3(side * 0.79, 0.28, -0.27)], [0.09, 0.05, 0.025], EYE_AMBER)
			var tail := bp.part("tail", "body", Vector3(0, 0, -0.29), "tail")
			tail.tube([Vector3.ZERO, Vector3(0, -0.08, -0.5), Vector3(0, 0.1, -0.95)], [0.11, 0.05, 0.012], color)
		"finsterniskern":
			body.ball(Vector3.ZERO, radii, color.darkened(0.38))
			var orbit := bp.part("eclipse", "body", Vector3.ZERO, "orbit", {"kind": "ember"})
			var line: Array = []
			var thickness: Array = []
			for i in 25:
				var angle := TAU * i / 24
				line.append(Vector3(0.72 * cos(angle), -0.22 + 0.16 * cos(angle), 0.65 * sin(angle)))
				thickness.append(0.032)
			orbit.tube(line, thickness, EYE_AMBER, {"glow": 0.9, "sides": 5})
			orbit.ball(line[0], Vector3.ONE * 0.1, EYE_AMBER, {"glow": 0.9})
	_eyes(bp, "body", Vector3.ZERO, radii, 0.074, EYE_COLD, 27, 8, 8)
