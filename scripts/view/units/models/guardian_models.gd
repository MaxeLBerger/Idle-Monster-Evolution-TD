class_name GuardianModels
extends MistCraft
## Die Form jeder Krone und die beweglichen Glieder greifen die Zauber im Kampf auf.


static func adorn(bp: FigureBlueprint, id: String) -> void:
	match id:
		"nebelhirsch": _stag(bp)
		"gischtkoloss": _tide(bp)
		"schleierkoenigin": _moon(bp)
		"aschefuerst": _forge(bp)
		"nebelfuerst_erwacht": _eclipse(bp)
		"nebelfuerst":
			var crown := mesh(bp, "crown")
			for s: float in [-1, 1]:
				cord(crown, [Vector3(0, 0.07, 0.35), Vector3(s * 0.26, 0.18, 0.24), Vector3(s * 0.6, 0.51, 0)], 0.036, GOLD)
				gem(crown, Vector3(s * 0.6, 0.52, 0), 0.17, ICE)
			bp.parts.orbit_low.role = "cyclone"


static func _stag(bp: FigureBlueprint) -> void:
	bp.height = 3.28
	bp.radius = 1.18
	var body := mesh(bp,"body")
	body.tube([Vector3(0, 0, 0.29), Vector3(0, 0.37, 0.46), Vector3(0, 0.79, 0.63)], [0.44, 0.34, 0.237], Color("365878"))
	var head := mesh(bp,"head")
	head.ball(Vector3(0, -0.12, 0.3), Vector3(0.216, 0.18, 0.225), Color("b1cdc4"))
	head.ball(Vector3(0, -0.08, 0.49), Vector3(0.146, 0.084, 0.08), INK)
	var collar := bp.part("collar","body", Vector3(0, 0.38, 0.46),"", {"kind":"solid"})
	arc(collar, Vector3.ZERO, Vector3.RIGHT * 0.38, Vector3(0, -0.13, 0.37), 0.071, GOLD)
	gem(collar, Vector3(0, -0.29, 0.43), 0.27, JADE)
	var sun := bp.part("sun","head", Vector3(0, 0.72, -0.18),"dial", {"kind":"solid"})
	arc(sun, Vector3.ZERO, Vector3.RIGHT * 0.41, Vector3.UP * 0.41, 0.042, GOLD)
	for i in 12:
		var v := Vector3(cos(i * PI / 6), sin(i * PI / 6), 0)
		plume(sun, v * 0.125, v * 0.375, 0.064, RED, GOLD)
	bead(sun, Vector3.ZERO, 0.146, CREAM, 0.47)
	for s: float in [-1, 1]:
		var ant := mesh(bp,"ear_l" if s < 0 else "ear_r")
		# Mehrere Verzweigungen, von außen nach innen heller.
		for i in 4:
			var root := Vector3(s * (0.39 + i * 0.085), 0.36 + 0.12 * i, -0.06)
			var tip := root + Vector3(s * (0.62 - i * 0.155), 0.31 + i * 0.1, -0.21)
			ant.tube([root, root.lerp(tip, 0.65) + Vector3.DOWN * 0.18, tip], [0.08, 0.052, 0.012], Color("a66739"), {"end": GOLD})
			plume(ant, tip - Vector3.UP * 0.19, tip + Vector3(s * 0.15, 0.12, -0.01), 0.085, JADE, CREAM)
			bead(ant, tip, 0.05, GOLD)
		flower(ant, Vector3(s * 0.27, 0.22, 0.04), 0.178, CREAM)
		plume(head, Vector3(s * 0.24, 0.02, 0), Vector3(s * 0.66, 0.24, -0.15), 0.142, Color("263a55"), JADE)
		for j in 4:
			var p := Vector3(s * 0.37, 0.37, 0.38 - j * 0.26)
			plume(body, p, p + Vector3(0.17 * s, -0.18, -0.28), 0.15, Color("155964"), JADE, Vector3.UP * 0.11, Vector3(s, 1, 0))
			bead(body, p + Vector3(0.12 * s, -0.1, 0), 0.051, GOLD)
		for front in 2:
			var leg := bp.part("hoof%d_%d"%[int(s), front],"body", Vector3(s * 0.3, -0.09, 0.43 if front else -0.46),"hoof",
					{"phase": PI if (s > 0) == (front == 1) else 0.0, "kind":"solid"})
			var knee := Vector3(0, -0.42, 0.1 if front else -0.14)
			leg.tube([Vector3.ZERO, knee, Vector3(0, -0.73, 0.04)], [0.164, 0.086, 0.065], Color("365870"), {"end": INK})
			leg.rock(Vector3(0, -0.73, 0.077), Vector3(0.106, 0.105, 0.15), GOLD, 30)
			bead(leg, knee, 0.1, JADE)
		var rush := bp.part("ribbon%d"%int(s),"body", Vector3(0.31 * s, 0.28, -0.43),"stream", {"side": s,"from_phase": 2})
		for k in 3:
			plume(rush, Vector3.ZERO, Vector3(s * (0.84 - k * 0.23), 0.29 * k, -1.58), 0.14, JADE, CREAM, Vector3(s * 0.24, 0.37, 0), Vector3(s, 0.4, 0))


static func _tide(bp: FigureBlueprint) -> void:
	bp.height = 3.14
	var dark := Color("244165")
	var aqua := Color("18bbbe")
	var mask := mesh(bp,"armor")
	arc(mask, Vector3(0, -0.46, 0.68), Vector3.RIGHT * 0.36, Vector3.UP * 0.33, 0.085, dark)
	mask.ball(Vector3(0, -0.46, 0.69), Vector3(0.31, 0.28, 0.13), aqua, {"glow": 0.41})
	var wheel := bp.part("turbine","armor", Vector3(0, -0.46, 0.844),"dial", {"kind":"solid"})
	for i in 8:
		var a := i * TAU / 8
		plume(wheel, Vector3.ZERO, Vector3(0.316 * cos(a), 0.31 * sin(a), 0), 0.062, ICE, CREAM, Vector3(-sin(a), cos(a), 0) * 0.07)
	bead(wheel, Vector3(0, 0, 0.048), 0.123, GOLD)
	for i in 7:
		var x := i * 0.155 - 0.465
		var p := Vector3(x, 0.23, -0.13)
		mask.rock(p + Vector3.UP * 0.14, Vector3(0.185, 0.26, 0.24), dark, 33 + i)
		mask.crystal(p, p + Vector3(x * 0.53, 0.93 - absf(x), -0.15), 0.161, ICE if i % 2 else aqua)
	for s: float in [-1, 1]:
		var plate := mesh(bp,"plate%d"%int(s))
		var arm := mesh(bp,"arm_l" if s < 0 else "arm_r")
		bp.parts["arm_l" if s < 0 else "arm_r"].role = "breaker"
		for j in 4:
			var v := Vector3(s * (0.7 + j * 0.19), 0.33, -0.035)
			plate.rock(v, Vector3(0.23, 0.56 - 0.061 * j, 0.48), dark.lightened(j * 0.061), 31 + j)
			plate.crystal(v, v + Vector3(0.17 * s, 0.91 - j * 0.08, -0.1), 0.129, ICE)
			bead(plate, v + Vector3(0, 0.31, 0.4), 0.103, Color("77ded0"))
		var knuckle := Vector3(0.34 * s, -0.85, 0.29)
		arm.rock(knuckle, Vector3(0.47, 0.38, 0.51), dark, 75)
		for j in 3:
			arm.rock(knuckle + Vector3(0.22 * (j - 1), -0.07, 0.33), Vector3(0.146, 0.265, 0.157), Color("4381a2"), 42 + j)
		arc(arm, knuckle + Vector3.UP * 0.29, Vector3.RIGHT * 0.39, Vector3.BACK * 0.41, 0.083, aqua, 0, TAU, 0.37)
		var jet := bp.part("spout%d"%int(s),"body", Vector3(s * 0.65, 0.35, 0),"jet", {"side": s,"from_phase": 2 if s < 0 else 3})
		for j in 4:
			var crest := Vector3(s * (0.3 + j * 0.153), 1.27 - j * 0.11, j * 0.13 - 0.32)
			jet.tube([Vector3.ZERO, crest * 0.57, crest, crest + Vector3(s * 0.22, -0.17, 0)], [0.17, 0.13, 0.081, 0.03], aqua, {"end": ICE,"wave": 0.46})
			bead(jet, crest + Vector3(0.27 * s, 0.046, 0.08), 0.078, CREAM)
		mask.tube([Vector3(0.09 * s, 0.35, 0.61), Vector3(0.43 * s, 0.51, 0.44), Vector3(s * 0.72, 0.54, 0.12)], [0.094, 0.135, 0.041], dark)


static func _moon(bp: FigureBlueprint) -> void:
	bp.height = 3.26
	var dress := bp.part("silk","body", Vector3.ZERO,"sway", {"kind":"solid"})
	for i in 12:
		var a := i * TAU / 12
		var d := Vector3(cos(a), 0, sin(a))
		var hip := d * 0.41 + Vector3.UP * 0.97
		var hem := d * 1.04 + Vector3.UP * (0.16 + 0.12 * sin(a * 4))
		plume(dress, hip, hem, 0.245, Color("422877"), ROSE if i % 2 else LILAC, d * 0.14, d)
		cord(dress, [hip, d * 0.71 + Vector3.UP * 0.56, hem], 0.022, GOLD)
		bead(dress, hem, 0.064, CREAM)
	arc(dress, Vector3.UP * 0.99, Vector3.RIGHT * 0.42, Vector3.BACK * 0.42, 0.062, GOLD)
	flower(dress, Vector3(0, 1.05, 0.47), 0.19, ROSE)
	var crown := mesh(bp,"crown")
	for j in 9:
		var a := j * PI / 8
		crown.crystal(Vector3(cos(a) * 0.27, 0.0, 0.09), Vector3(cos(a) * 0.56, sin(a) * 0.55, -0.09), 0.096, LILAC if j % 2 else ROSE)
	for s: float in [-1, 1]:
		var arm := bp.part("silk%d"%int(s),"body", Vector3(s * 0.3, 1.56, 0),"conductor", {"side": s,"kind":"solid"})
		arm.tube([Vector3.ZERO, Vector3(0.35 * s, -0.31, 0.08), Vector3(0.64 * s, -0.11, 0.39)], [0.124, 0.072, 0.132], Color("593288"), {"end": LILAC})
		bead(arm, Vector3(s * 0.69, -0.057, 0.43), 0.12, CREAM)
		for j in 3:
			plume(arm, Vector3(s * 0.38, -0.21, 0.2), Vector3(s * (0.33 + 0.2 * j), -0.98 + 0.14 * j, -0.44), 0.129, Color("613a9e"), ROSE)
		flower(arm, Vector3(0, 0, 0.12), 0.224, LILAC)
		var wing := bp.part("veil%d"%int(s),"body", Vector3(s * 0.18, 1.36, -0.22),"mantle", {"side": s})
		for j in 7:
			var a := -0.65 + j * 0.29
			var tip := Vector3(s * (1.07 + 0.34 * sin(a)) * cos(a), 1.43 * sin(a), -0.39)
			plume(wing, Vector3.ZERO, tip, 0.244, Color("422368"), ROSE if j % 3 == 0 else LILAC, Vector3(s * 0.16, -0.05, 0))
			cord(wing, [Vector3.ZERO, tip * 0.56 + Vector3(s * 0.19, 0, 0.09), tip], 0.024, CREAM)
			bead(wing, tip, 0.068, ICE)
		var moon := bp.part("moon%d"%int(s),"body", Vector3(0.84 * s, 1.97, -0.56),"sway", {"kind":"solid","from_phase": 2 if s < 0 else 3})
		moon.tube([Vector3(s * 0.17, -0.58, 0), Vector3(s * 0.49, -0.28, 0), Vector3(s * 0.57, 0.08, 0), Vector3(s * 0.43, 0.53, 0), Vector3(0, 0.83, 0)], [0.01, 0.092, 0.13, 0.08, 0.01], GOLD, {"end": CREAM,"glow": 0.44})
		gem(moon, Vector3(0, 0.43, 0), 0.193, ICE)
		gem(crown, Vector3(s * 0.37, -0.39, 0.17), 0.172, GOLD)
	arc(dress, Vector3(0, 1.62, 0), Vector3.RIGHT * 0.39, Vector3(0, -0.21, 0.38), 0.057, GOLD)
	gem(dress, Vector3(0, 1.39, 0.415), 0.21, ICE)


static func _forge(bp: FigureBlueprint) -> void:
	bp.height = 3.52
	var armor := mesh(bp,"armor")
	var black := Color("342339")
	var brass := Color("aa5134")
	var helm := bp.part("helm","head", Vector3.ZERO,"", {"kind":"solid"})
	helm.rock(Vector3(0, 0.17, -0.07), Vector3(0.46, 0.33, 0.4), black, 47)
	helm.crystal(Vector3(0, 0.19, 0.36), Vector3(0, -0.19, 0.42), 0.118, brass)
	for i in 10:
		var a := i * TAU / 10
		var d := Vector3(cos(a), 0, sin(a))
		plume(armor, d * 0.43, d * 0.96 - Vector3.UP * 1.26, 0.279, black, brass, Vector3.ZERO, d)
		cord(armor, [d * 0.48, d * 0.68 - Vector3.UP * 0.68, d * 0.99 - Vector3.UP * 1.22], 0.031, RED, 0.48)
	var fire := bp.part("furnace","head", Vector3(0, 0.32, -0.11),"flame", {"kind":"ember"})
	for i in 7:
		var x := 0.123 * (i - 3)
		plume(fire, Vector3(x * 0.46, 0, 0), Vector3(x, 0.99 - absf(x) * 1.5, -0.18), 0.151, RED, GOLD, Vector3(0.078, 0, 0))
	var wheel := bp.part("kiln","armor", Vector3(0, 0, 0.54),"dial", {"kind":"solid"})
	arc(wheel, Vector3.ZERO, Vector3.RIGHT * 0.328, Vector3.UP * 0.324, 0.071, GOLD)
	for i in 10:
		var dir := Vector3(cos(TAU * i / 10), sin(TAU * i / 10), 0)
		wheel.rock(dir * 0.38, Vector3.ONE * 0.085, brass, i)
	bead(wheel, Vector3.ZERO, 0.237, RED, 0.58)
	for s: float in [-1, 1]:
		helm.tube([Vector3(0.27 * s, 0.17, 0), Vector3(0.64 * s, 0.26, 0), Vector3(0.77 * s, 0.56, 0), Vector3(0.64 * s, 0.83, -0.12)], [0.15, 0.135, 0.09, 0.013], brass, {"end": GOLD})
		helm.rock(Vector3(s * 0.31, -0.087, 0.16), Vector3(0.134, 0.24, 0.12), black, 73)
		armor.rock(Vector3(0.67 * s, 0.08, 0), Vector3(0.48, 0.34, 0.55), black, 35)
		for j in 3:
			var p := Vector3(s * (0.48 + 0.22 * j), 0.11, 0.41)
			armor.crystal(p, p + Vector3(0.093 * s, 0.36, 0), 0.095, brass)
			bead(armor, p, 0.064, GOLD)
		var arm := bp.part("gauntlet%d"%int(s),"armor", Vector3(0.73 * s, 0, 0),"breaker", {"side": s,"kind":"solid"})
		arm.tube([Vector3.ZERO, Vector3(0.31 * s, -0.48, 0.17), Vector3(0.35 * s, -0.86, 0.54)], [0.215, 0.142, 0.29], black)
		for j in 3:
			arc(arm, Vector3(s * 0.34, -0.52 - 0.16 * j, 0.23 + 0.15 * j), Vector3.RIGHT * (0.23 + 0.042 * j), Vector3(0, 0.19, 0.18), 0.056, GOLD if j == 1 else brass)
		arm.rock(Vector3(s * 0.36, -0.91, 0.62), Vector3(0.31, 0.266, 0.32), black, 71)
		var wing := mesh(bp,"wing_l" if s < 0 else "wing_r")
		for j in 5:
			var tip := Vector3(s * (1.43 - 0.13 * j), 0.89 - j * 0.37, -0.42)
			plume(wing, Vector3.ZERO, tip, 0.205, black, RED, Vector3(0.25 * s, 0.11, 0))
			cord(wing, [Vector3.ZERO, tip * 0.49 + Vector3(0.21 * s, 0.17, 0.11), tip], 0.033, GOLD, 0.27)
		var sparks := bp.part("flare%d"%int(s),"armor", Vector3(0.72 * s, 0.33, 0),"flame", {"kind":"ember","from_phase": 3})
		for j in 4:
			plume(sparks, Vector3.ZERO, Vector3(s * (0.24 + j * 0.19), 0.88 - j * 0.16, -0.37), 0.126, RED, GOLD)
	var frost := bp.part("frost","armor", Vector3.ZERO,"", {"kind":"solid","from_phase": 2})
	for s: float in [-1, 1]:
		for j in 6:
			var v := Vector3(s * (0.36 + 0.12 * j), 0.075, 0.54 - 0.046 * j)
			frost.crystal(v, v + Vector3(0.22 * s, 0.6 + 0.27 * sin(j), 0.03), 0.16, ICE, {"glow": 0.32})


static func _eclipse(bp: FigureBlueprint) -> void:
	var night := Color("29234e")
	var bronze := Color("b16c40")
	var mask := bp.part("mask","head", Vector3.ZERO,"", {"kind":"solid"})
	var robe := bp.part("regalia","body", Vector3.ZERO,"", {"kind":"solid"})
	for j in 12:
		var a := j * TAU / 12
		var d := Vector3(cos(a), 0, sin(a))
		plume(robe, d * 0.49, d * 1.14 - Vector3.UP * 0.97, 0.27, night, Color("4e45ac") if j % 2 else LILAC, Vector3.ZERO, d)
		cord(robe, [d * 0.53, d * 0.89 - Vector3.UP * 0.57, d * 1.18 - Vector3.UP * 0.99], 0.033, GOLD)
		gem(robe, d * 1.16 - Vector3.UP, 0.115, ICE)
	var halo := bp.part("halo","body", Vector3(0, 0.77, -0.79),"dial", {"kind":"solid"})
	arc(halo, Vector3.ZERO, Vector3.RIGHT * 1.72, Vector3.UP * 1.72, 0.093, GOLD)
	arc(halo, Vector3.ZERO, Vector3.RIGHT * 1.49, Vector3.UP * 1.49, 0.037, ICE)
	for j in 24:
		var a := j * TAU / 24
		var d := Vector3(cos(a), sin(a), 0)
		halo.crystal(d * 1.46, d * (2.06 if j % 3 == 0 else 1.83), 0.081, ICE if j % 3 else CREAM, {"glow": 0.19})
		if j % 3 == 0:
			bead(halo, d * 1.73 + Vector3.BACK * 0.08, 0.133, night)
			bead(halo, d * 1.73 + Vector3.BACK * 0.19, 0.084, LILAC)
	for s: float in [-1, 1]:
		mask.tube([Vector3(0, 0.16, 0.48), Vector3(s * 0.38, 0.33, 0.34), Vector3(s * 0.76, 0.58, 0.03), Vector3(s * 0.93, 0.93, -0.13)], [0.094, 0.155, 0.1, 0.014], bronze, {"end": GOLD})
		for j in 3:
			var p := Vector3(0.39 * s, -0.14 * j + 0.07, 0.28)
			plume(mask, p, p + Vector3(0.57 * s, -0.06 - j * 0.13, -0.24), 0.106, GOLD, CREAM)
		var arm := bp.part("oracle%d"%int(s),"body", Vector3(0.6 * s, 0.59, 0),"conductor", {"kind":"solid","side": s})
		arm.rock(Vector3.ZERO, Vector3(0.42, 0.39, 0.45), night, 35)
		for j in 3:
			var p := Vector3(s * (0.39 + j * 0.24), 0.32 - j * 0.24, 0.21)
			arm.crystal(p, p + Vector3(s * 0.55, 0.49, 0), 0.25, bronze if j % 2 else GOLD)
			gem(arm, p + Vector3.BACK * 0.17, 0.18, ICE)
		arm.tube([Vector3.ZERO, Vector3(0.58 * s, -0.76, 0.23), Vector3(0.95 * s, -0.48, 0.93)], [0.21, 0.114, 0.32], night)
		for j in 4:
			var p := Vector3(s * (0.72 + j * 0.15), -0.44, 0.88)
			arm.tube([p, p + Vector3(0.16 * s, 0.08, 0.27), p + Vector3(0.1 * s, 0.33, 0.39)], [0.09, 0.063, 0.01], bronze, {"end": GOLD})
		var orb := bp.part("star%d"%int(s),"oracle%d"%int(s), Vector3(s * 0.97, 0.03, 1.04),"float", {"kind":"solid","phase": s})
		bead(orb, Vector3.ZERO, 0.231, ICE if s < 0 else ROSE, 0.66)
		arc(orb, Vector3.ZERO, Vector3(0.33, 0.16, 0), Vector3.BACK * 0.33, 0.034, CREAM)
		var pinion := bp.part("pinion%d"%int(s),"body", Vector3(s * 0.42, 0.34, -0.41),"mantle", {"kind":"solid","side": s,"from_phase": 2})
		for j in 6:
			var tip := Vector3(s * (1.9 - 0.145 * j), 1.11 - j * 0.45, -0.4)
			plume(pinion, Vector3.ZERO, tip, 0.274, Color("563b93"), ICE, Vector3(s * 0.16, 0.26, 0))
			pinion.crystal(tip * 0.7, tip * 1.12, 0.118, CREAM)
	for j in 5:
		var x := (j - 2) * 0.154
		mask.crystal(Vector3(x, 0.32, 0.22), Vector3(x * 1.48, 1.16 - absf(x) * 1.43, 0.06), 0.118, GOLD if j % 2 else ICE)
	gem(mask, Vector3(0, 0.34, 0.48), 0.216, ROSE)
	var heart := bp.part("heart","body", Vector3(0, 0.18, 0.63),"pulse", {"kind":"solid"})
	bead(heart, Vector3.ZERO, 0.34, Color("5121a8"))
	gem(heart, Vector3(0, 0, 0.24), 0.38, ICE)
	for j in 3:
		var wheel := bp.part("seal%d"%j,"body", Vector3(0, 0.18, 0.72),"dial", {"kind":"solid","side": -1 if j % 2 else 1,"from_phase": [0, 3, 4][j]})
		var radius := 0.46 + 0.18 * j
		arc(wheel, Vector3.ZERO, Vector3.RIGHT * radius, Vector3.UP * radius, 0.045, GOLD if j < 2 else ICE)
		for i in 6:
			var d := Vector3(cos(i * PI / 3), sin(i * PI / 3), 0)
			wheel.crystal(d * radius, d * (radius + 0.18), 0.088, CREAM if j < 2 else ROSE)
