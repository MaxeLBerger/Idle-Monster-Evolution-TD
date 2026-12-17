class_name HeroForest
extends HeroCraft
## Blüten und Rindenschichten, leuchtende Lamellen und ein Geweih aus Kletterrosen.


static func moosling(bp: FigureBlueprint, t: int) -> void:
	var head := mesh(bp, "head")
	var stem := mesh(bp, "sprout")
	if t == 1:
		flower(stem, Vector3(0.083, 0.128, 0.056), 0.103, CREAM)
		sprig(stem, Vector3(0.07, 0.1, 0.018), 1, 0.15)
	else:
		var b := mesh(bp, "body")
		var at := Vector3(0, 0.035, 0.42) if t == 2 else Vector3(0, 0, 0.445)
		pin(bp, "body", at, 0.106 if t == 2 else 0.142, LIME, BARK)
		for s: float in SIDES:
			var hand := mesh(bp, "arm" + suffix(s))
			var scale := 0.57 if t == 2 else 1.0
			for i in 3:
				var p := Vector3(s * (0.085 + i * 0.045), -0.18 - i * 0.055, 0.097) * scale
				plume(hand, p, p + Vector3(s * 0.26, 0.31 - i * 0.08, -0.04) * scale, 0.103 * scale, Color("206142"), LIME)
				bead(hand, p + Vector3(0, 0, 0.073) * scale, 0.042 * scale, HONEY)
			if t == 3:
				var twig := bp.part("bough" + suffix(s), "arm" + suffix(s), Vector3(s * 0.12, 0.044, 0), "bough", {"side": s})
				twig.tube([Vector3.ZERO, Vector3(s * 0.33, 0.11, 0), Vector3(s * 0.47, 0.4, -0.12)], [0.085, 0.064, 0.018], BARK)
				sprig(twig, Vector3(s * 0.37, 0.21, -0.05), s, 0.252)
				flower(twig, Vector3(s * 0.438, 0.31, 0.015), 0.123, ROSE)
			else:
				sprig(mesh(bp, "ear" + suffix(s)), Vector3(s * 0.22, 0.16, 0), s, 0.185)
	for s: float in SIDES:
		bead(head, Vector3(s * 0.267, -0.038, 0.212), 0.023, HONEY)
		bead(head, Vector3(s * 0.293, 0.007, 0.179), 0.014, CREAM)


static func pilzling(bp: FigureBlueprint, t: int) -> void:
	var cap := mesh(bp, "cap")
	var r: float = [0.39, 0.49, 0.65][t - 1]
	var trim := bp.part("gills", "cap", Vector3(0, -r * 0.22, 0), "gills")
	var n := 6 + 2 * t
	for j in n:
		var d := Vector3(cos(j * TAU / n), 0, sin(j * TAU / n))
		var p := d * r
		bead(trim, p * 0.964, 0.019 + 0.006 * t, CREAM if j % 2 == 0 else HONEY)
		plume(cap, p * 0.47 - Vector3.UP * r * 0.32, p - Vector3.UP * r * 0.105, 0.034, CHERRY, Color("ffb278"))
	if t >= 2:
		var p := Vector3(-0.26, 0.14, 0.286) * r * 1.83
		sprig(cap, p, -1, 0.19)
		flower(cap, p + Vector3(-0.087, 0.034, 0.017), 0.104, CREAM)
	if t == 3:
		for i in 7:
			var a := i * TAU / 7
			var d := Vector3(cos(a), 0, sin(a))
			cap.crystal(d * 0.185 + Vector3.UP * 0.22, d * 0.335 + Vector3.UP * (0.45 + 0.09 * sin(a)), 0.072, HONEY, {"glow": 0.32})
		pin(bp, "body", Vector3(0, 0.073, 0.36), 0.093, CHERRY)


static func rankling(bp: FigureBlueprint, t: int) -> void:
	if t > 1:
		feet(bp, 0.047 + 0.023 * t, BARK)
	var head := mesh(bp, "head")
	var body := mesh(bp, "body")
	var r := 0.24 + 0.054 * t
	tuft(body, Vector3(0, r * 0.51, r * 0.35), r, Color("106654"), LIME, 9)
	for s: float in SIDES:
		var root := Vector3(s * 0.184, 0.164, 0.06)
		plume(head, root, root + Vector3(s * 0.286, 0.057, -0.047), 0.09, Color("196349"), LIME)
		flower(head, root + Vector3(0, 0.016, 0.109), 0.068, ROSE if s > 0 else CREAM)
		var ear := mesh(bp, "ear" + suffix(s))
		if t == 1:
			sprig(ear, Vector3(s * 0.093, 0.116, 0), s, 0.18)
		else:
			var k := 0.64 if t == 2 else 1.0
			for j in t:
				var base := Vector3(s * (0.05 + 0.109 * j), 0.054 + 0.16 * j, 0)
				var end := base + Vector3(s * (0.48 - 0.092 * j), 0.25, -0.096) * k
				ear.tube([base, base.lerp(end, 0.69) - Vector3.UP * 0.08, end], [0.056, 0.042, 0.008], BARK, {"end": GOLD})
				sprig(ear, end, s, 0.19 * k)
				if j % 2 == 0:
					flower(ear, end + Vector3.BACK * 0.06, 0.096 * k, ROSE)
			var vine := bp.part("vine" + suffix(s), "body", Vector3(s * r * 0.74, 0.068, 0), "bough", {"side": s})
			var tip := Vector3(s * 0.26, -0.28, -r * 1.3) * k
			cord(vine, [Vector3.ZERO, Vector3(s * 0.167, 0.08, -0.13), tip], 0.037, JADE)
			sprig(vine, tip, s, 0.198)
			bead(vine, tip, 0.057, CHERRY)
	if t == 3:
		pin(bp, "body", Vector3(0, 0.041, 0.429), 0.118, ROSE)
