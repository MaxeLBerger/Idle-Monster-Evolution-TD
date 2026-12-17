class_name HeroWater
extends HeroCraft
## Luftblasen, Korallenfächer und ein Mantel aus Gletschereis.


static func troepfling(bp: FigureBlueprint, t: int) -> void:
	var head := mesh(bp, "head")
	var tip := mesh(bp, "tip")
	var k := 0.53 + t * 0.17
	for s: float in SIDES:
		for i in 3:
			var p := Vector3(s * (0.211 + 0.02 * i), 0.103 + 0.037 * i, 0.175 - 0.045 * i)
			bead(head, p, 0.024 - i * 0.004, SNOW)
		var d := Vector3(s * 0.129, 0.095, -0.014)
		bead(tip, d * k, 0.042 * k, ICE)
		if t == 1:
			var fin := mesh(bp, "arm" + suffix(s))
			for j in 3:
				feather(fin, Vector3.ZERO, Vector3(s * (0.146 - j * 0.025), 0.103 - 0.093 * j, -0.08), 0.043, SEA, ICE, 0.035)
		else:
			var ear := mesh(bp, "ear" + suffix(s))
			for j in 3:
				var p := Vector3(s * (0.24 + 0.072 * sin(j * 1.7)), 0.24 - j * 0.202, -0.132) * k
				feather(ear, Vector3.ZERO, p, 0.074, SEA, JADE, 0.05)
				bead(ear, p, 0.028, SNOW)
			if t == 3:
				var wing := mesh(bp, "wing" + suffix(s))
				for j in 4:
					var v := Vector3(s * (1.09 - j * 0.166), 0.39 - j * 0.236, -0.18)
					feather(wing, Vector3.ZERO, v, 0.13, Color("284ba3"), ICE, 0.174)
					bead(wing, v, 0.043, CREAM)
				var streamer := bp.part("current" + suffix(s), "head", Vector3(s * 0.2, -0.091, 0.19), "stream", {"side": s})
				streamer.tube([Vector3.ZERO, Vector3(s * 0.27, -0.313, 0.1), Vector3(s * 0.53, -0.234, 0.08)], [0.021, 0.017, 0.005], CREAM)
	if t == 3:
		pin(bp, "body", Vector3(0, 0.56, 0.42), 0.12, ICE)


static func perling(bp: FigureBlueprint, t: int) -> void:
	var head := mesh(bp, "head")
	var pearl := mesh(bp, "pearl")
	var k := 0.33 + t * 0.23
	arc(pearl, Vector3.ZERO, Vector3.RIGHT * 0.178 * k, Vector3.UP * 0.178 * k, 0.021, CREAM, -PI, PI)
	for s: float in SIDES:
		for j in 3:
			bead(head, Vector3(0.206 * s, -0.08 + j * 0.024, 0.197 - j * 0.002), 0.013, CREAM)
		var ear := mesh(bp, "ear" + suffix(s))
		arc(ear, Vector3(s * 0.059, -0.058, 0.072), Vector3.RIGHT * 0.045, Vector3.UP * 0.068, 0.012, GOLD)
		bead(ear, Vector3(s * 0.059, -0.124, 0.073), 0.03, SNOW)
		if t >= 2:
			var reef := bp.part("reef" + suffix(s), "body", Vector3(0.21 * s, 0.146, -0.047), "bough", {"side": s})
			for j in 2 + t:
				var end := Vector3(s * (0.55 - j * 0.051), 0.33 - 0.172 * j, -0.29) * k
				feather(reef, Vector3.ZERO, end, 0.088 * k, Color("125e81"), ROSE, 0.12)
				bead(reef, end, 0.034 * k, CREAM)
			if t == 3:
				for j in 3:
					var p := Vector3(s * (0.17 + 0.086 * j), 0.286 + 0.034 * j, -0.11)
					var v := p + Vector3(s * (0.125 + j * 0.024), 0.23 - j * 0.054, 0.06)
					cord(head, [p, v], 0.023, ROSE)
					bead(head, v, 0.045, SNOW)
	if t == 3:
		for i in 7:
			var a := PI * i / 6.0
			bead(pearl, Vector3(cos(a), -sin(a), 0.22) * 0.186, 0.032, HONEY)


static func frostling(bp: FigureBlueprint, t: int) -> void:
	var b := mesh(bp, "body")
	var head := mesh(bp, "head")
	var k := 0.31 + t * 0.23
	var blue := Color("255198")
	tuft(b, Vector3(0, 0.263 * k, 0.034), 0.578 * k, blue, SNOW, 14)
	pin(bp, "body", Vector3(0, 0.057 * k, 0.49 * k), 0.109 * k, ICE, blue)
	for s: float in SIDES:
		var ear := mesh(bp, "ear" + suffix(s))
		bead(ear, Vector3(0, 0.006, 0.046), 0.053, blue)
		for j in 3:
			var p := Vector3(s * 0.214, 0.056 - 0.041 * j, 0.028)
			plume(head, p, p + Vector3(s * 0.177, -0.055 * j, -0.05), 0.056, blue, SNOW)
		if t >= 2:
			var arm := mesh(bp, "arm" + suffix(s))
			var paw := Vector3(s * 0.24, -0.36, 0.17) if t == 3 else Vector3(s * 0.14, -0.18, 0.08)
			arm.rock(paw, Vector3(0.203, 0.211, 0.19) * k, blue, 72)
			claws(arm, paw + Vector3(0, -0.093, 0.074) * k, 0.155 * k, SNOW)
			for j in t:
				var p := Vector3(s * (0.45 + 0.092 * j), 0.22 - j * 0.078, -0.135) * k
				arm.crystal(Vector3(s * 0.07, 0, 0), p, 0.09 * k, ICE, {"glow": 0.19})
				arm.crystal(p * 0.7, p * 1.17, 0.054 * k, SNOW)
			if t == 3:
				for j in 3:
					var d := Vector3(s * (0.19 + j * 0.127), 0.617 - j * 0.12, -0.1)
					head.crystal(Vector3(s * 0.122, 0.15, -0.1), d, 0.079, blue, {"glow": 0.21})
					bead(head, d, 0.035, ICE)
