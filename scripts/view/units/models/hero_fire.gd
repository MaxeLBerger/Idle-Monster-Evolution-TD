class_name HeroFire
extends HeroCraft
## Fuchsfeuer, Pfauenaugen in Phönixfedern und ein Sonnendrache mit dunklen Flügelrippen.


static func glutfunk(bp: FigureBlueprint, t: int) -> void:
	var head := mesh(bp, "head")
	var rust := Color("a23737")
	var k := 0.38 + 0.216 * t
	for s: float in SIDES:
		plume(head, Vector3(s * 0.134, 0.152, 0.192), Vector3(s * 0.263, 0.232, 0.058), 0.04, rust, CREAM)
		var ear := mesh(bp, "ear" + suffix(s))
		arc(ear, Vector3(s * 0.078, 0.041, 0.079), Vector3.RIGHT * 0.043, Vector3.UP * 0.068, 0.01, GOLD)
		if t >= 2:
			var scarf := bp.part("flare" + suffix(s), "body", Vector3(s * 0.196, 0.157, 0.216), "stream", {"side": s})
			for j in t:
				var p := Vector3(s * (0.39 - j * 0.07), 0.296 - 0.234 * j, -0.73) * k
				feather(scarf, Vector3.ZERO, p, 0.107 * k, rust, HONEY, 0.179)
			if t == 3:
				var mane := mesh(bp, "mane")
				for j in 4:
					plume(mane, Vector3(s * 0.18, 0.114 - j * 0.051, -0.032), Vector3(s * (0.38 + j * 0.055), 0.504 - j * 0.16, -0.151), 0.087, rust, RED)
	if t > 1:
		pin(bp, "body", Vector3(0, 0.084, 0.643) * k, 0.107 * k, HONEY, rust)


static func flammling(bp: FigureBlueprint, t: int) -> void:
	var head := mesh(bp, "head")
	var k: float = [0.35, 0.68, 1.0][t - 1]
	var wine := Color("94204c")
	for s: float in SIDES:
		var wing := mesh(bp, "wing" + suffix(s))
		for j in 3 + t:
			var end := Vector3(s * (1.319 - j * 0.108), 0.682 - j * 0.239, -0.223) * k
			feather(wing, Vector3.ZERO, end, 0.16 * k, wine, HONEY, 0.201 * k)
			var p := end * 0.757 + Vector3(0, 0.126, 0.079) * k
			if j % 2 == 0:
				bead(wing, p, 0.078 * k, wine)
				bead(wing, p + Vector3.BACK * 0.034 * k, 0.057 * k, CREAM)
		for j in 3:
			plume(head, Vector3(0.188 * s, 0.103 - 0.041 * j, 0.142), Vector3(0.346 * s, 0.223 - 0.124 * j, -0.038), 0.045, wine, HONEY)
		if t == 3:
			var tail := mesh(bp, "tail" + ("_0" if s < 0 else "_2"))
			for j in 3:
				feather(tail, Vector3.ZERO, Vector3(s * (0.81 - j * 0.198), 0.131 - 0.155 * j, -0.91), 0.158, wine, RED, 0.246)
	if t >= 2:
		tuft(mesh(bp, "body"), Vector3(0, 0.18, 0.101), 0.405 * k, wine, CREAM, 12)
		pin(bp, "body", Vector3(0, 0.011, 0.366), 0.092, HONEY, wine)


static func zunderling(bp: FigureBlueprint, t: int) -> void:
	if t > 1:
		feet(bp, 0.061 + 0.026 * t, Color("562449"), t > 1)
	var b := mesh(bp, "body")
	var head := mesh(bp, "head")
	var k := t * 0.217 + 0.37
	var coal := Color("562449")
	var molten := Color("e53422")
	for s: float in SIDES:
		var p := Vector3(s * 0.217, 0.101, -0.084)
		var tip := Vector3(s * (0.37 + t * 0.06), 0.283 + t * 0.074, -0.18)
		head.tube([p, p.lerp(tip, 0.6) - Vector3.UP * 0.105, tip], [0.094, 0.083, 0.006], coal, {"end": HONEY})
		for j in 3:
			plume(head, p - Vector3.UP * j * 0.07, p + Vector3(s * (0.222 + j * 0.024), 0.122 - j * 0.139, -0.034), 0.086, coal, RED)
		if t == 2:
			var arm := mesh(bp, "arm" + suffix(s))
			arm.rock(Vector3(s * 0.135, -0.207, 0.072), Vector3.ONE * 0.154, coal, 2)
			claws(arm, Vector3(s * 0.135, -0.245, 0.093), 0.119, HONEY)
		if t == 3:
			var wing := mesh(bp, "wing" + suffix(s))
			for j in 5:
				var elbow := Vector3(s * 0.459, 0.369, 0)
				var end := Vector3(s * (1.158 - j * 0.137), 0.517 - j * 0.221, -0.17)
				plume(wing, elbow * 0.63, end, 0.219, coal, molten, Vector3.UP * 0.083)
				cord(wing, [Vector3.ZERO, elbow, end + Vector3.BACK * 0.064], 0.033, HONEY)
				wing.crystal(end, end + Vector3(s * 0.039, -0.107, 0), 0.037, CREAM)
			var arm := bp.part("arm" + suffix(s), "body", Vector3(s * 0.29, 0.151, 0.166), "arm", {"side": s})
			arm.tube([Vector3.ZERO, Vector3(s * 0.187, -0.19, 0.137), Vector3(s * 0.108, -0.31, 0.36)], [0.125, 0.096, 0.122], molten, {"end": coal})
			claws(arm, Vector3(s * 0.108, -0.31, 0.36), 0.14, GOLD)
	tuft(b, Vector3(0, 0.272 * k, 0), 0.489 * k, coal, molten, 12)
	var disk := bp.part("sundial", "body", Vector3(0, 0.116, 0.534) * k, "sunwheel")
	arc(disk, Vector3.ZERO, Vector3.RIGHT * k * 0.168, Vector3.UP * k * 0.168, 0.019, coal)
	for i in 4 * t:
		var a := i * TAU / (4 * t)
		var d := Vector3(cos(a), sin(a), 0)
		disk.crystal(d * 0.137 * k, d * 0.232 * k, 0.032, HONEY)
