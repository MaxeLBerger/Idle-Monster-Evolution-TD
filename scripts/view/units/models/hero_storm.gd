class_name HeroStorm
extends HeroCraft
## Gedrehte Widderhörner, leitende Flügeldecken und ein gefiederter Greif.


static func wolkling(bp: FigureBlueprint, t: int) -> void:
	var head := mesh(bp, "head")
	var k: float = [0.48, 0.74, 1.0][t - 1]
	for s: float in SIDES:
		var horn := mesh(bp, "ear" + suffix(s))
		var path := [Vector3.ZERO]
		var widths := [0.105 * k]
		for j in 14:
			var a := j * 0.446
			var r := 0.291 - j * 0.0145
			path.append(Vector3(s * (0.291 - r * cos(a)), 0.103 + r * sin(a), 0.072 + j * 0.011) * k)
			widths.append((0.101 - 0.006 * j) * k)
		horn.tube(path, widths, Color("28478d"), {"end": HONEY, "steps": 1})
		for j in [3, 6, 9, 12]:
			bead(horn, path[j], (0.121 - j * 0.006) * k, HONEY)
		if t >= 2:
			var wing := mesh(bp, "wing" + suffix(s))
			for j in 4:
				feather(wing, Vector3.ZERO, Vector3(s * (0.91 - j * 0.122), 0.353 - j * 0.163, -0.163) * k, 0.113 * k, SEA, SNOW, 0.09)
		else:
			plume(head, Vector3(s * 0.18, -0.12, 0.04), Vector3(s * 0.391, -0.146, -0.076), 0.065, SEA, ICE)
	pin(bp, "body", Vector3(0, 0.027, 0.536) * k, 0.095 * k, HONEY, SEA)


static func zirpel(bp: FigureBlueprint, t: int) -> void:
	var k := 0.29 + t * 0.235
	var shell := mesh(bp, "body")
	for s: float in SIDES:
		var plate := mesh(bp, "deck" + suffix(s)) if t == 3 else shell
		var root := Vector3.ZERO if t == 3 else Vector3(s * 0.242, 0.21, 0) * k
		var extent := Vector3(s * 0.182, -0.158, -0.341) * k
		plate.ball(root + extent * 0.46, Vector3(0.168, 0.246, 0.392) * k, NIGHT, {"seg": 10, "rings": 6, "gloss": 0.84})
		for j in 3:
			var p := root + Vector3(s * 0.227, -0.009, -0.196 * j) * k
			cord(plate, [p + Vector3(0, 0.125, 0) * k, p, p + Vector3(0, -0.076, 0.105) * k, p + Vector3(0, -0.206, 0) * k], 0.026 * k, HONEY, 0.56)
		var wing := mesh(bp, "wing" + suffix(s))
		for j in 2:
			var p := Vector3(s * (0.911 - j * 0.126), 0.194 - j * 0.109, -0.18 - 0.152 * j) * k
			feather(wing, Vector3.ZERO, p, 0.094 * k, SEA, ICE, 0.134 * k)
		if t >= 2:
			var mandible := bp.part("mandible" + suffix(s), "head", Vector3(s * 0.13, -0.124, 0.123), "pincer", {"side": s})
			mandible.tube([Vector3.ZERO, Vector3(s * 0.133, -0.071, 0.144) * k, Vector3(s * 0.188, 0.025, 0.271) * k, Vector3(s * 0.102, 0.089, 0.319) * k], [0.061, 0.067, 0.042, 0.006], NIGHT, {"end": GOLD})
	if t == 3:
		pin(bp, "body", Vector3(0, 0.368, -0.235), 0.143, ICE, NIGHT)


static func falkling(bp: FigureBlueprint, t: int) -> void:
	var k: float = [0.433, 0.729, 1.0][t - 1]
	var blue := Color("1f3474")
	var b := mesh(bp, "body")
	tuft(b, Vector3(0, 0.228, 0.195) * k, 0.427 * k, blue, SNOW, 13)
	for s: float in SIDES:
		var head := mesh(bp, "head")
		for j in 3:
			var p := Vector3(s * 0.103, 0.139, 0.177)
			feather(head, p, Vector3(s * (0.367 + j * 0.045), 0.301 - j * 0.151, -0.089), 0.068, blue, ICE, 0.017)
		var wing := mesh(bp, "wing" + suffix(s))
		for i in t + 4:
			var d := Vector3(s * (1.226 - i * 0.085), 0.618 - i * 0.145, -0.182 - i * 0.057) * k
			feather(wing, Vector3.ZERO, d, 0.145 * k, blue, Color("48c3ea"), 0.136 * k)
			var spot := d * 0.72 + Vector3(0, 0.1, 0.066) * k
			wing.crystal(spot, d + Vector3.BACK * 0.011, 0.039 * k, HONEY if i % 2 == 0 else SNOW)
		var fan := bp.part("rudder" + suffix(s), "body", Vector3(0, 0, -0.228) * k, "stream", {"side": s})
		for j in 3:
			feather(fan, Vector3.ZERO, Vector3(s * (0.49 - j * 0.129), 0.102 - j * 0.107, -0.621) * k, 0.115 * k, blue, HONEY, 0.112)
	if t >= 2:
		pin(bp, "body", Vector3(0, 0.06, 0.483) * k, 0.093 * k, ICE)
	for key: String in bp.order:
		if bp.parts[key].role == "leg":
			var foot := Vector3(0, -bp.origin_of(key).y + 0.055, 0.056)
			mesh(bp, key).ball(foot, Vector3(0.122, 0.088, 0.154) * k, GOLD)
			claws(mesh(bp, key), foot, 0.116 * k, blue)
