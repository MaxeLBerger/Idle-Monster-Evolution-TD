class_name HeroCompanions
extends HeroCraft
## Sechs neue Linien. Kopfgröße und Körperproportionen wachsen getrennt.
## Die Silhouette entwickelt sich durch Rad, Schlote, Fluke, Grabklauen, Segel oder Uhrwerk.


static func build(id: String, t: int, color: Color) -> FigureBlueprint:
	var bp := FigureBlueprint.new()
	bp.height = [0.86, 1.3, 1.86][t - 1]
	bp.radius = [0.38, 0.565, 0.79][t - 1]
	var k: float = [0.49, 0.73, 1.0][t - 1]
	var r := 0.217 + 0.044 * t
	var iris: Color = {"klettling": LIME, "russling": HONEY, "wogling": ICE, "schuerfling": JADE, "segling": GOLD, "taktling": ROSE}[id]
	bp.accent = iris
	match id:
		"klettling": _peacock(bp, t, k, r, color)
		"russling": _newt(bp, t, k, r, color)
		"wogling": _whale(bp, t, k, r, color)
		"schuerfling": _badger(bp, t, k, r, color)
		"segling": _ray(bp, t, k, r, color)
		"taktling": _bell(bp, t, k, r, color)
	_adorn(bp, id, t, k, r)
	return bp.finish()


static func _face(bp: FigureBlueprint, p: Vector3, dims: Vector3, c: Color, beak := false) -> FigureMesh:
	var m := bp.part("head", "", p, "head")
	m.ball(Vector3.ZERO, dims, c, {"gloss": 0.41})
	FigureParts.eyes(bp, "head", Vector3.ZERO, dims, 0.084, bp.accent, 29.0, 7.0)
	FigureParts.cheeks(m, Vector3.ZERO, dims, 0.049, Color("fe9978"))
	if beak:
		m.crystal(Vector3(0, -0.032, dims.z * 0.956), Vector3(0, -0.089, dims.z + 0.133), 0.068, HONEY)
	else:
		FigureParts.smile(bp, "head", Vector3.ZERO, dims, 0.125)
	return m


static func _peacock(bp: FigureBlueprint, t: int, k: float, r: float, c: Color) -> void:
	var b := bp.part("body", "", Vector3(0, 0.561, -0.052) * k)
	b.ball(Vector3.ZERO, Vector3(0.315, 0.367, 0.42) * k, SEA)
	tuft(b, Vector3(0, 0.194, 0.103) * k, 0.399 * k, c, LIME, 11)
	var head := _face(bp, Vector3(0, 1.189 * k - 0.045, 0.179 * k), Vector3(r, r * 0.97, r), c, true)
	for j in 3:
		var tip := Vector3((j - 1) * 0.149 * k, r + 0.244 * k, -0.035)
		cord(head, [Vector3.UP * r * 0.73, tip], 0.014, c)
		flower(head, tip, 0.059 * k, CREAM if j == 1 else ROSE)
	for s: float in SIDES:
		var foot := FigureParts.leg(bp, "leg" + suffix(s), Vector3(s * 0.163, 0.349, 0) * k, s, 0.0 if s < 0 else PI)
		foot.tube([Vector3.ZERO, Vector3(0, -0.28, 0.026) * k], [0.067 * k, 0.043 * k], GOLD)
		claws(foot, Vector3(0, -0.28, 0.019) * k, 0.127 * k, GOLD)
		var wing := bp.part("wing" + suffix(s), "body", Vector3(s * 0.245, 0.142, 0.003) * k, "wing", {"side": s})
		for j in 3:
			feather(wing, Vector3.ZERO, Vector3(s * 0.153, 0.071 - j * 0.159, -0.461) * k, 0.127 * k, SEA, LIME, 0.079)
		var tail := bp.part("fan" + suffix(s), "body", Vector3(0, -0.053, -0.183) * k, "fan", {"side": s})
		var n := 1 + 2 * t
		for i in n:
			var a := 1.659 * (i + 0.5) / n
			var end := Vector3(s * sin(a), cos(a), -0.393) * (1.02 + 0.118 * t) * k
			feather(tail, Vector3.ZERO, end, 0.211 * k, NIGHT, JADE, 0.034)
			var p := end * 0.857 + Vector3(0, 0.019, 0.085) * k
			for j in 3:
				var col: Color = [LIME, SEA, HONEY if i % 2 == 0 else ROSE][j]
				bead(tail, p + Vector3.BACK * 0.051 * j * k, (0.133 - 0.036 * j) * k, col)


static func _newt(bp: FigureBlueprint, t: int, k: float, r: float, c: Color) -> void:
	var coal := Color("452439")
	var b := bp.part("body", "", Vector3(0, 0.482, -0.112) * k)
	b.ball(Vector3.ZERO, Vector3(0.39, 0.32, 0.67) * k, coal)
	var head := _face(bp, Vector3(0, 0.766, 0.497) * k, Vector3(1.16 * r, 0.891 * r, r), c)
	head.ball(Vector3(0, -0.33 * r, 0), Vector3(1.11 * r, 0.604 * r, r * 0.954), CREAM)
	for s: float in SIDES:
		for j in 3:
			var ear := bp.part("frill" + str(j) + suffix(s), "head", Vector3(s * r, 0.104 - j * 0.092, 0), "frill", {"side": s, "phase": j * 0.83})
			var tip := Vector3(s * (0.302 + j * 0.04), 0.261 - j * 0.187, -0.164) * k
			feather(ear, Vector3.ZERO, tip, 0.096 * k, coal, RED, 0.062)
			bead(ear, tip, 0.047 * k, HONEY)
		for j in 2:
			var foot := FigureParts.leg(bp, "leg" + str(j) + suffix(s), Vector3(s * 0.242, 0.367, 0.231 - 0.698 * j) * k, s, PI * j)
			foot.tube([Vector3.ZERO, Vector3(s * 0.242, -0.065, 0) * k, Vector3(s * 0.205, -0.276, 0.091) * k], [0.114 * k, 0.093 * k, 0.125 * k], c, {"end": coal})
			claws(foot, Vector3(s * 0.205, -0.281, 0.091) * k, 0.128 * k, RED)
		for i in t:
			var p := Vector3(s * (0.184 + i * 0.036), 0.199, -0.034 - i * 0.193) * k
			var end := p + Vector3(s * (0.128 + 0.102 * i), (0.351 if t == 1 else 0.64) - 0.102 * i, -0.195) * k
			b.tube([p, end], [0.152 * k, 0.122 * k], coal, {"sides": 7})
			band(b, end, 0.124 * k, RED)
			bead(b, end + Vector3.UP * 0.037 * k, 0.102 * k, HONEY, 0.62)
			if i == 0:
				var flame := bp.part("flare" + suffix(s), "body", end, "flame", {"side": s, "phase": s * 1.35})
				FigureParts.flame(flame, Vector3.ZERO, (0.125 if t == 1 else 0.248) * k)
	var tail := bp.part("tail", "body", Vector3(0, 0, -0.45) * k, "tail")
	tail.tube([Vector3.ZERO, Vector3(0.275, 0.071, -0.498) * k, Vector3(0.527, 0.34, -0.543) * k], [0.226 * k, 0.128 * k, 0.026 * k], c, {"end": GOLD})


static func _whale(bp: FigureBlueprint, t: int, k: float, r: float, c: Color) -> void:
	bp.hover = 0.149 * k
	var b := bp.part("body", "", Vector3(0, 0.548, -0.165) * k)
	b.tube([Vector3(0, 0, 0.47) * k, Vector3.ZERO, Vector3(0, 0.122, -0.516) * k, Vector3(0, 0.344, -0.845) * k], [0.354 * k, 0.42 * k, 0.241 * k, 0.087 * k], SEA, {"end": c})
	var head := _face(bp, Vector3(0, 0.561, 0.223) * k, Vector3(r * 1.42, r * 1.11, r * 1.321), c)
	head.ball(Vector3(0, -0.51 * r, 0.012), Vector3(1.327 * r, 0.718 * r, 1.154 * r), SNOW)
	var tail := bp.part("tail", "body", Vector3(0, 0.337, -0.831) * k, "fluke")
	for s: float in SIDES:
		feather(tail, Vector3.ZERO, Vector3(s * 0.626, 0.379, -0.296) * k, 0.17 * k, c, ICE, 0.017)
		var wing := bp.part("flipper" + suffix(s), "body", Vector3(s * 0.334, 0.017, 0.134) * k, "flipper", {"side": s})
		for j in t:
			feather(wing, Vector3.ZERO, Vector3(s * (0.653 - 0.085 * j), 0.005 - 0.144 * j, -0.314) * k, 0.141 * k, SEA, ICE, 0.122)
		for j in 3:
			bead(head, Vector3(s * (0.67 + j * 0.171), 0.596, 0.863 - j * 0.145) * r, 0.029 - j * 0.004, SNOW)
	if t == 3:
		head.crystal(Vector3(0, 0.721, 0.55) * r, Vector3(0, 0.387, 1.034), 0.099, HONEY, {"glow": 0.34})
	var jet := bp.part("spout", "head", Vector3.UP * r, "spout")
	for i in 2 * t + 1:
		var d := Vector3(cos(i * 2.39), 0, sin(i * 2.39))
		var p := d * k * 0.315 + Vector3.UP * k * (0.435 + 0.097 * cos(i * 2))
		jet.tube([Vector3.ZERO, Vector3.UP * k * 0.251, p * 0.674 + Vector3.UP * 0.167 * k, p], [0.071 * k, 0.062 * k, 0.041 * k, 0.008 * k], ICE, {"end": SNOW})
		bead(jet, p + Vector3.UP * k * 0.072, 0.058 * k, ICE)


static func _badger(bp: FigureBlueprint, t: int, k: float, r: float, c: Color) -> void:
	var b := bp.part("body", "", Vector3(0, 0.528, -0.104) * k)
	b.ball(Vector3.ZERO, Vector3(0.455, 0.473, 0.447) * k, NIGHT)
	var head := _face(bp, Vector3(0, 1.012, 0.18) * k, Vector3(r * 1.147, r * 0.92, r), c)
	head.ball(Vector3(0, -0.079, r * 0.86), Vector3(0.141, 0.093, 0.131), CREAM)
	bead(head, Vector3(0, -0.048, r + 0.086), 0.071, INK, 0.0)
	pin(bp, "head", Vector3(0, 0.693, 0.696) * r, 0.114 * k, HONEY, NIGHT)
	for s: float in SIDES:
		bead(head, Vector3(s * 0.898, 0.58, 0) * r, 0.114, INK, 0.0)
		feather(head, Vector3(s * 0.344, 0.498, 0.816) * r, Vector3(s * 1.295, 0.301, 0.185) * r, 0.084, INK, CREAM, 0.031)
		var leg := FigureParts.leg(bp, "leg" + suffix(s), Vector3(s * 0.216, 0.218, 0.142) * k, s, 0.0 if s < 0 else PI)
		leg.ball(Vector3(0, -0.103, 0.054) * k, Vector3(0.166, 0.12, 0.216) * k, c)
		var arm := bp.part("arm" + suffix(s), "body", Vector3(s * 0.342, 0.117, 0.053) * k, "arm", {"side": s})
		var paw := Vector3(s * 0.237, -0.264, 0.193) * k
		arm.tube([Vector3.ZERO, paw], [0.146 * k, 0.205 * k], c)
		arm.rock(paw, Vector3(0.25, 0.262, 0.31) * k, INK, 8)
		band(arm, paw, 0.259 * k, GOLD)
		for j in 3:
			var root := paw + Vector3((j - 1) * 0.139, 0, 0.139) * k
			arm.crystal(root, root + Vector3(0, -0.142, 0.348) * k, 0.098 * k, CREAM)
		for j in t:
			var p := Vector3(s * (0.45 + j * 0.187), 0.727 - j * 0.176, -0.38) * k
			b.crystal(Vector3(s * 0.217, 0, 0) * k, p, 0.139 * k, JADE)
			b.rock(p * 0.557, Vector3.ONE * 0.193 * k, c, 54 + j)


static func _ray(bp: FigureBlueprint, t: int, k: float, r: float, c: Color) -> void:
	# Die großen Segel schlagen tief: hoch genug schweben, dass sie den Boden nicht streifen.
	bp.hover = 0.45 * k
	var b := bp.part("body", "", Vector3(0, 0.591, -0.178) * k)
	b.ball(Vector3.ZERO, Vector3(0.427, 0.204, 0.593) * k, SEA)
	var head := _face(bp, Vector3(0, 0.601, 0.227) * k, Vector3(r * 1.302, r * 0.837, r), c)
	for s: float in SIDES:
		var fin := bp.part("sail" + suffix(s), "body", Vector3(s * 0.299, 0.028, 0.09) * k, "sail", {"side": s})
		for j in 3 + t:
			var p := Vector3(s * (0.183 - 0.037 * j), 0.03, 0.31 - 0.151 * j) * k
			var end := Vector3(s * (0.801 + t * 0.15 - 0.137 * j), 0.494 - j * 0.101, -0.332 - j * 0.139) * k
			plume(fin, p, end, 0.216 * k, NIGHT, ICE, Vector3.UP * k * 0.159, Vector3.UP)
			var tip := end + Vector3.UP * k * 0.059
			cord(fin, [p, p.lerp(tip, 0.5) + Vector3.UP * k * 0.217, tip], 0.017 * k, HONEY if j % 2 == 0 else SNOW)
			bead(fin, end, 0.054 * k, GOLD)
		feather(head, Vector3(s * r, 0, 0), Vector3(s * 1.74, 0.701, 0.312) * r, 0.074, SEA, HONEY, 0.062)
		var tail := bp.part("tail" + suffix(s), "body", Vector3(0, 0, -0.443) * k, "stream", {"side": s})
		var end := Vector3(s * 0.286, 0.244, -0.912) * k
		cord(tail, [Vector3.ZERO, Vector3(s * 0.217, 0.035, -0.434) * k, end], 0.026 * k, SEA)
		gem(tail, end, 0.113 * k, HONEY)
	for i in t:
		var p := Vector3(0, 0.109, -0.196 * i) * k
		plume(b, p, p + Vector3(0, 0.556 - i * 0.091, -0.379) * k, 0.161 * k, SEA, ICE, Vector3.UP * 0.065, Vector3.RIGHT)


static func _bell(bp: FigureBlueprint, t: int, k: float, r: float, c: Color) -> void:
	bp.hover = 0.124 * k
	var b := bp.part("body", "", Vector3(0, 0.503, -0.062) * k, "wobble")
	b.tube([Vector3(0, -0.24, 0) * k, Vector3.ZERO, Vector3.UP * 0.314 * k], [0.468 * k, 0.245 * k, 0.217 * k], NIGHT, {"end": c, "sides": 14})
	band(b, Vector3.DOWN * 0.241 * k, 0.441 * k, GOLD)
	var head := _face(bp, Vector3(0, 0.996, 0.067) * k, Vector3.ONE * r, c)
	var pend := bp.part("pendulum", "body", Vector3.ZERO, "pendulum")
	cord(pend, [Vector3.ZERO, Vector3.DOWN * 0.369 * k], 0.026 * k, GOLD)
	bead(pend, Vector3.DOWN * 0.386 * k, 0.112 * k, CREAM)
	for s: float in SIDES:
		plume(head, Vector3(s * 0.174, 0.14, 0), Vector3(s * 0.47, 0.24, -0.009), 0.084, NIGHT, ROSE)
		var wing := bp.part("wing" + suffix(s), "body", Vector3(s * 0.201, 0.254, 0), "wing", {"side": s})
		for j in 1 + t:
			var p := Vector3(s * (0.703 - 0.099 * j), 0.552 - 0.302 * j, -0.267) * k
			feather(wing, Vector3.ZERO, p, 0.151 * k, LILAC, ROSE, 0.121 * k)
			FigureParts.star(wing, p, 0.076 * k, HONEY)
		var arm := bp.part("arm" + suffix(s), "body", Vector3(0.202 * s, 0.047, 0.099) * k, "arm", {"side": s})
		bead(arm, Vector3(0.128 * s, -0.06, 0.089) * k, 0.089 * k, SNOW)
	var watch := bp.part("watch", "head", Vector3(0, 0.084, -0.222) * k, "sunwheel")
	var radius := 0.535 + 0.05 * t
	arc(watch, Vector3.ZERO, Vector3.RIGHT * radius * k, Vector3.UP * radius * k, 0.026 * k, HONEY)
	for i in 12:
		var d := Vector3(cos(i * PI / 6), sin(i * PI / 6), 0) * k
		watch.crystal(d * radius, d * (radius + 0.108 if i % 3 == 0 else radius + 0.064), 0.029 * k, CREAM)
	if t > 1:
		pin(bp, "head", Vector3(0, 0.215, 0.203), 0.083, HONEY, NIGHT)


## Ab der zweiten Form entfaltet sich der Schmuck mit den eigenen Bewegungen des Tiers.
static func _adorn(bp: FigureBlueprint, id: String, t: int, k: float, r: float) -> void:
	var head := mesh(bp, "head")
	var b := mesh(bp, "body")
	if t == 1:
		return
	match id:
		"klettling":
			pin(bp, "body", Vector3(0, 0.06, 0.438) * k, 0.119 * k, JADE)
			for s: float in SIDES:
				var tail := mesh(bp, "fan" + suffix(s))
				if t == 3:
					for j in 4:
						var end := Vector3(s * (1.304 - j * 0.201), -0.15 - j * 0.055, -0.36)
						feather(tail, Vector3.ZERO, end, 0.143, NIGHT, LIME, 0.017)
						flower(tail, end, 0.094, ROSE)
					var vine := mesh(bp, "wing" + suffix(s))
					sprig(vine, Vector3(s * 0.146, -0.035, -0.082), s, 0.314)
		"russling":
			for s: float in SIDES:
				var brow := Vector3(s * 0.088, 0.136, 0.173)
				plume(head, brow, brow + Vector3(s * 0.268, 0.06, -0.117), 0.053, CHERRY, HONEY)
				var shoulder := bp.part("magma" + suffix(s), "body", Vector3(s * 0.312, 0.092, 0.077) * k, "prism", {"side": s})
				for j in t:
					var d := Vector3(s * (0.255 + 0.137 * j), 0.411 - 0.152 * j, -0.317) * k
					shoulder.rock(d * 0.586, Vector3(0.224, 0.171, 0.237) * k, NIGHT, 22 + j)
					shoulder.crystal(d * 0.17, d * 1.285, 0.148 * k, RED)
					cord(shoulder, [d * 0.36 + Vector3.BACK * 0.185, d * 0.753 + Vector3.BACK * 0.21, d * 1.094], 0.027, HONEY, 0.42)
				if t == 3:
					head.tube([Vector3(s * 0.173, 0.101, 0.076), Vector3(s * 0.356, 0.266, 0), Vector3(s * 0.307, 0.512, -0.046)], [0.094, 0.08, 0.008], INK, {"end": GOLD})
					var leg := mesh(bp, "leg0" + suffix(s))
					leg.rock(Vector3(s * 0.223, -0.192, 0.058), Vector3(0.196, 0.193, 0.202), NIGHT, 29)
					claws(leg, Vector3(s * 0.202, -0.244, 0.148), 0.157, HONEY)
			if t == 3:
				gem(head, Vector3(0, 0.215, 0.239), 0.104, HONEY)
		"wogling":
			var sea := Color("24417b")
			for s: float in SIDES:
				var fin := mesh(bp, "flipper" + suffix(s))
				for i in 3:
					var d := Vector3(s * (0.568 + i * 0.119), 0.496 - i * 0.162, -0.325) * k
					feather(fin, Vector3.ZERO, d, 0.125 * k, sea, CREAM, 0.117 * k)
				if t == 3:
					for j in 3:
						var start := Vector3(0.167 * s, 0.164, 0.139)
						var end := Vector3(s * (0.504 + j * 0.156), 0.67 - j * 0.206, -0.234)
						head.tube([start, start.lerp(end, 0.557) + Vector3.DOWN * 0.159, end], [0.12, 0.081, 0.014], sea, {"end": GOLD})
						bead(head, end, 0.061, ICE)
			if t == 3:
				var current := bp.part("halo", "body", Vector3(0, 0.315, -0.473), "sunwheel")
				arc(current, Vector3.ZERO, Vector3.RIGHT * 0.744, Vector3.UP * 0.712, 0.027, GOLD)
				for j in 12:
					bead(current, Vector3(cos(j * PI / 6) * 0.744, sin(j * PI / 6) * 0.712, 0), 0.047, ICE)
		"schuerfling":
			tuft(b, Vector3(0, 0.183, 0.025) * k, 0.536 * k, BARK, CREAM, 13)
			for s: float in SIDES:
				var arm := mesh(bp, "arm" + suffix(s))
				for j in t:
					var p := Vector3(s * 0.318, -0.083 - j * 0.076, 0.219) * k
					arm.rock(p, Vector3(0.222, 0.12, 0.245) * k, Color("24786e"), 31 + j)
					arm.crystal(p, p + Vector3(0.344 * s, 0.211, 0) * k, 0.082, JADE)
					cord(arm, [p + Vector3(0.199 * s, 0.075, 0.022) * k, p + Vector3(0.179 * s, 0, 0.172) * k, p + Vector3(0, 0.059, 0.253) * k], 0.019, GOLD)
				if t == 3:
					for i in 3:
						var p := Vector3(s * (0.105 + i * 0.113), 0.187, 0.039)
						head.crystal(p, p + Vector3(s * 0.141, 0.487 - i * 0.128, -0.119), 0.102, JADE)
					sprig(head, Vector3(0.207 * s, 0.228, 0.094), s, 0.221)
		"segling":
			for s: float in SIDES:
				var fin := mesh(bp, "sail" + suffix(s))
				for i in t:
					var p := Vector3(s * 0.197, 0.063, -0.139 * i) * k
					var end := Vector3(s * (0.907 - i * 0.132), -0.171 - i * 0.116, -0.47) * k
					feather(fin, p, end, 0.118 * k, SEA, ICE, -0.075)
					gem(fin, end, 0.071 * k, HONEY)
				if t == 3:
					var streamer := bp.part("whisker" + suffix(s), "head", Vector3(0.274 * s, -0.068, 0.16), "stream", {"side": s})
					var end := Vector3(s * 0.739, 0.074, 0.12)
					streamer.tube([Vector3.ZERO, Vector3(s * 0.456, -0.182, 0.163), end], [0.038, 0.026, 0.012], CREAM)
					FigureParts.star(streamer, end, 0.096, HONEY)
					head.crystal(Vector3(s * 0.113, 0.151, 0.129), Vector3(s * 0.315, 0.684, -0.146), 0.089, SEA)
					cord(head, [Vector3(0, 0.174, 0.246), Vector3(s * 0.194, 0.315, 0.058), Vector3(s * 0.315, 0.684, -0.146)], 0.025, HONEY)
					var clouds := bp.part("vortex" + suffix(s), "body", Vector3(s * 0.82, 0.367, 0.04), "sunwheel", {"side": s})
					arc(clouds, Vector3.ZERO, Vector3.RIGHT * 0.267, Vector3.UP * 0.267, 0.034, HONEY, 0, 4.87)
					for i in 4:
						bead(clouds, Vector3(cos(i * 1.2), sin(i * 1.2), 0) * 0.268, 0.049, ICE)
			gem(head, Vector3(0, 0.183, 0.208), 0.104, HONEY)
		"taktling":
			tuft(b, Vector3(0, 0.083, 0) * k, 0.576 * k, NIGHT, ROSE, 12)
			var dial := mesh(bp, "watch")
			for j in 12:
				var a := j * PI / 6
				var d := Vector3(cos(a), sin(a), 0) * k
				bead(dial, d * (0.535 + t * 0.05), 0.043 * k, LILAC)
				if t == 3:
					dial.crystal(d * 0.694, d * 0.938, 0.069, HONEY if j % 2 == 0 else ROSE)
			for s: float in SIDES:
				var staff := mesh(bp, "arm" + suffix(s))
				var end := Vector3(s * 0.478, 0.079, 0.101) * k
				cord(staff, [Vector3(0.12 * s, -0.056, 0.089) * k, end], 0.026, GOLD)
				gem(staff, end, 0.113 * k, ICE)
				if t == 3:
					var ribbon := bp.part("trail" + suffix(s), "body", Vector3(s * 0.18, -0.073, 0), "stream", {"side": s})
					feather(ribbon, Vector3.ZERO, Vector3(s * 0.616, -0.384, -0.163), 0.123, LILAC, HONEY, -0.101)
					plume(head, Vector3(s * 0.119, 0.238, 0.046), Vector3(s * 0.332, 0.563, -0.027), 0.083, NIGHT, GOLD)
