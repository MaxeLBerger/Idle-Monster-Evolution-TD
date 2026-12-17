class_name HeroStone
extends HeroCraft
## Gestein mit Erzadern, irisierende Kristallplatten und bernsteinfarbene Drachenschuppen.


static func kiesling(bp: FigureBlueprint, t: int) -> void:
	var head := mesh(bp, "head")
	for s: float in SIDES:
		var ear := mesh(bp, "ear" + suffix(s))
		var p := Vector3(s * 0.058, 0.012, 0.071)
		arc(ear, p, Vector3.RIGHT * 0.094, Vector3.UP * 0.093, 0.021, Color("5b4051"))
		gem(ear, p + Vector3.BACK * 0.043, 0.085, HONEY)
		if t == 1:
			sprig(head, Vector3(0.023, 0.277, 0.026), s, 0.172)
		else:
			var b := mesh(bp, "body")
			for i in 3:
				var v := Vector3(s * (0.241 + i * 0.031), 0.104 - i * 0.091, 0.307)
				b.rock(v, Vector3(0.117, 0.133, 0.102), NIGHT, 30 + i)
				gem(b, v + Vector3.BACK * 0.094, 0.056, GOLD)
			if t == 3:
				var arm := mesh(bp, "arm" + suffix(s))
				for i in 4:
					var q := Vector3(s * (0.125 + i * 0.048), 0.131 - i * 0.193, 0.194)
					arm.rock(q, Vector3(0.24, 0.158, 0.13), Color("645076"), 32 + i)
					cord(arm, [q + Vector3(s * 0.127, 0.048, 0.106), q + Vector3(0, 0, 0.146), q + Vector3(-s * 0.121, 0.064, 0.102)], 0.022, HONEY, 0.42)
				sprig(arm, Vector3(s * 0.113, 0.263, 0.113), s, 0.233)
	if t > 1:
		pin(bp, "body", Vector3(0, 0.014, 0.47), 0.049 * t, LILAC, GOLD)


static func kristalling(bp: FigureBlueprint, t: int) -> void:
	var head := mesh(bp, "head")
	var k := t * 0.24 + 0.31
	for s: float in SIDES:
		var p := Vector3(s * 0.213, 0.021, 0)
		for i in 2:
			head.crystal(p, p + Vector3(s * (0.143 + i * 0.085), 0.173 - 0.139 * i, -0.054) * k, 0.057, ICE if i == 0 else LILAC)
		var plate := bp.part("prism" + suffix(s), "body", Vector3(s * 0.297 * k, 0.173 * k, 0.07), "prism", {"side": s})
		for j in t + 1:
			var root := Vector3(0, 0, -0.207 * j) * k
			var tip := root + Vector3(s * (0.414 + j * 0.033), 0.29 + 0.135 * j, -0.095) * k
			plate.rock(root, Vector3(0.232, 0.218, 0.198) * k, NIGHT, 20 + j)
			var color: Color = [ICE, LILAC, ROSE, CREAM][j]
			plate.crystal(root, tip, 0.163 * k, color, {"glow": 0.23})
			cord(plate, [root + Vector3.BACK * 0.151 * k, tip], 0.019 * k, SNOW, 0.32)
			gem(plate, root + Vector3(0.193 * s, -0.029, 0.059) * k, 0.092 * k, HONEY)
	if t == 3:
		var crown := bp.part("compass", "body", Vector3(0, 0.88, -0.17), "dial")
		arc(crown, Vector3.ZERO, Vector3.RIGHT * 0.475, Vector3.UP * 0.475, 0.026, GOLD)
		for j in 8:
			var v := Vector3(cos(PI * j / 4), sin(PI * j / 4), 0)
			crown.crystal(v * 0.414, v * 0.631, 0.058, CREAM)


static func bernling(bp: FigureBlueprint, t: int) -> void:
	if t > 1:
		feet(bp, 0.063 + 0.028 * t, Color("6b3242"), t == 3)
	var b := mesh(bp, "body")
	var head := mesh(bp, "head")
	var k := 0.24 * t + 0.31
	var resin := Color("ea7114")
	var wood := Color("6b3242")
	var amber := Color("ffc639")
	tuft(b, Vector3(0, 0.236 * k, 0), 0.46 * k, wood, amber, 9)
	for s: float in SIDES:
		var base := Vector3(s * 0.167, 0.132, 0.047)
		plume(head, base, base + Vector3(s * 0.234, 0.083, -0.12), 0.085, wood, CREAM)
		bead(head, Vector3(s * 0.201, -0.063, 0.207), 0.037, resin)
		for i in t:
			var q := Vector3(s * (0.32 + i * 0.054), 0.065, -0.182 * i) * k
			b.rock(q, Vector3(0.194, 0.29, 0.206) * k, wood, 95 + i)
			b.rock(q + Vector3.RIGHT * s * 0.094 * k, Vector3(0.145, 0.23, 0.176) * k, resin, 95 + i, {"glow": 0.19})
			b.crystal(q, q + Vector3(0.164 * s, 0.44, -0.134) * k, 0.106 * k, amber)
		if t >= 2:
			head.tube([base, Vector3(s * 0.327, 0.323, -0.06), Vector3(s * 0.47, 0.42, -0.385) * k], [0.102, 0.059, 0.006], wood, {"end": amber})
		if t == 3:
			var wing := mesh(bp, "wing" + suffix(s))
			for j in 5:
				var end := Vector3(s * (0.943 - j * 0.098), 0.514 - 0.189 * j, -0.246)
				feather(wing, Vector3.ZERO, end, 0.147, wood, resin, 0.117)
				cord(wing, [Vector3.ZERO, end * 0.72 + Vector3(0, 0.156, 0.066), end], 0.028, amber)
				bead(wing, end, 0.039, CREAM)
	var tail := mesh(bp, "tail")
	for i in 3:
		gem(tail, Vector3(0, 0.063 + i * 0.033, -0.156 - i * 0.158) * k, (0.083 + 0.027 * i) * k, amber)
	pin(bp, "body", Vector3(0, 0.09, 0.52) * k, 0.106 * k, amber, wood)
