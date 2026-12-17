class_name HeroLight
extends HeroCraft
## Facetten der Mondfalter, schwingende Blütenkelche und nachtblaue Federn.


static func leuchtling(bp: FigureBlueprint, t: int) -> void:
	var k := 0.175 + 0.28 * t
	for s: float in SIDES:
		var wing := mesh(bp, "wing" + suffix(s))
		for j in 2 + t:
			var end := Vector3(s * (1.027 - j * 0.126), 0.574 - j * 0.261, -0.212) * k
			feather(wing, Vector3.ZERO, end, 0.217 * k, NIGHT, HONEY, 0.123 * k)
			var p := end * 0.765 + Vector3(0, 0.087, 0.093) * k
			bead(wing, p, 0.106 * k, NIGHT)
			gem(wing, p + Vector3.BACK * 0.087 * k, 0.092 * k, ICE if j % 2 == 0 else ROSE)
		if t >= 2:
			var tails := bp.part("silk" + suffix(s), "body", Vector3(0.167 * s, 0.04, -0.037), "stream", {"side": s})
			var tip := Vector3(0.442 * s, -0.402, -0.247) * k
			feather(tails, Vector3.ZERO, tip, 0.081 * k, LILAC, CREAM, 0.05)
			FigureParts.star(tails, tip, 0.071 * k, HONEY)
	var head := mesh(bp, "head")
	gem(head, Vector3(0, 0.167, 0.219), 0.064, LILAC)
	if t == 3:
		var moon := bp.part("luna", "head", Vector3(0, 0.4, 0), "spin")
		arc(moon, Vector3.ZERO, Vector3.RIGHT * 0.195, Vector3.UP * 0.195, 0.028, GOLD, 0.84, 4.62)
		FigureParts.star(moon, Vector3.ZERO, 0.09, CREAM)


static func pusteling(bp: FigureBlueprint, t: int) -> void:
	var head := mesh(bp, "head")
	for s: float in SIDES:
		sprig(head, Vector3(0.209 * s, 0.093, 0), s, 0.176)
		flower(head, Vector3(0.239 * s, 0.124, 0.084), 0.072, CREAM)
	if t == 1:
		var m := mesh(bp, "puff")
		arc(m, Vector3(0, 0.295, 0), Vector3.RIGHT * 0.242, Vector3(0, 0.063, 0.21), 0.013, HONEY)
	else:
		var top := mesh(bp, "parasol" if t == 2 else "halo")
		for i in 8:
			var a := i * TAU / 8
			var d := Vector3(cos(a), 0, sin(a)) if t == 2 else Vector3(cos(a), sin(a), 0)
			var p := d * 0.495 - Vector3.UP * 0.079 if t == 2 else d * 0.64
			plume(top, Vector3.ZERO, p, 0.116, CHERRY, ROSE, Vector3.UP * 0.117, Vector3.UP if t == 2 else Vector3.BACK)
			bead(top, p, 0.038, HONEY)
		for j in 3:
			var tassel := mesh(bp, "tendril_" + str(j))
			FigureParts.star(tassel, Vector3((j - 1) * 0.134, -0.155, 0.017), 0.06, CREAM)
	if t == 3:
		pin(bp, "body", Vector3(0, 0.119, 0.333), 0.105, ROSE)


static func glimmer(bp: FigureBlueprint, t: int) -> void:
	var b := mesh(bp, "body")
	var head := mesh(bp, "head")
	var k := 0.31 + t * 0.231
	var dusk := Color("515095")
	tuft(b, Vector3(0, 0.187, 0.094) * k, 0.382 * k, NIGHT, LILAC, 12)
	for s: float in SIDES:
		var wing := mesh(bp, "wing" + suffix(s))
		var p := Vector3(s * 0.136, 0.018, 0.211)
		arc(head, p, Vector3(0.125, 0, -0.059 * s), Vector3.UP * 0.119, 0.019, dusk, 0, TAU)
		for j in 3:
			plume(head, Vector3(0.055 * s, 0.103, 0.201), Vector3(s * (0.223 + 0.068 * j), 0.343 - 0.042 * j, -0.064), 0.051, dusk, SNOW)
		for j in t + 3:
			var tip := Vector3(s * (1.157 - j * 0.135), 0.39 - j * 0.17, -0.173) * k
			feather(wing, Vector3.ZERO, tip, 0.136 * k, NIGHT, LILAC, 0.117 * k)
			FigureParts.star(wing, tip * 0.749 + Vector3(0, 0.079, 0.081) * k, 0.065 * k, HONEY if j % 2 == 0 else SNOW)
		if t == 3:
			for j in 4:
				feather(b, Vector3.ZERO, Vector3(s * (0.474 - j * 0.107), -0.469, -0.523), 0.119, NIGHT, ICE, 0.093)
	if t > 1:
		var crescent := bp.part("moon", "head", Vector3(0, 0.3, 0.131), "heart")
		arc(crescent, Vector3.ZERO, Vector3.RIGHT * 0.121, Vector3.UP * 0.121, 0.029, HONEY, 2.77, 3.892)
		gem(crescent, Vector3.UP * 0.025, 0.079, HONEY)
