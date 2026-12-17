class_name MistAttire
extends MistCraft
## Kleine Silhouetten bleiben über Kopfschmuck, Bewegungen und Farbflächen lesbar.


static func adorn(bp: FigureBlueprint, id: String) -> void:
	var body := mesh(bp, "body")
	match id:
		"nebling":
			var bloom := bp.part("bud", "body", Vector3(0, 0.39, 0.04), "sway", {"kind": "solid"})
			flower(bloom, Vector3(0.13, 0.08, 0.11), 0.135, CREAM)
			for s: float in [-1, 1]:
				plume(bloom, Vector3.ZERO, Vector3(0.38 * s, 0.08, -0.02), 0.106, JADE, Color("d7ff70"))
				for j in 3:
					bead(body, Vector3(s * (0.15 + j * 0.04), -0.017 + abs(j - 1) * 0.024, 0.308 - j * 0.022), 0.02, CREAM)
		"huscher":
			var scarf := bp.part("scarf", "body", Vector3(0, -0.12, -0.12), "stream", {"kind": "solid"})
			arc(scarf, Vector3(0, 0, 0.12), Vector3.RIGHT * 0.238, Vector3.BACK * 0.26, 0.04, ROSE)
			for s: float in [-1, 1]:
				plume(scarf, Vector3(s * 0.18, 0, 0), Vector3(0.32 * s, 0.25, -0.83), 0.09, Color("c23b77"), ROSE, Vector3(0.08, 0.16, 0), Vector3.RIGHT)
				plume(body, Vector3(0.18 * s, 0.18, 0.064), Vector3(s * 0.34, 0.395, -0.165), 0.052, ROSE, GOLD)
				cord(body, [Vector3(s * 0.14, 0.06, 0.28), Vector3(s * 0.234, 0.11, 0.12), Vector3(s * 0.2, 0.17, 0.01)], 0.022, INK)
		"klotz":
			var stone := bp.part("keystone", "body", Vector3(0, 0.52, 0.3), "pulse", {"kind": "solid"})
			gem(stone, Vector3(0, 0.04, 0.206), 0.16, GOLD)
			for s: float in [-1, 1]:
				var fist := mesh(bp, "arm_l" if s < 0 else "arm_r")
				arc(fist, Vector3(s * 0.18, -0.36, 0.12), Vector3.RIGHT * 0.174, Vector3.BACK * 0.18, 0.048, INK)
				for k in 4:
					var v := Vector3(s * (0.15 + k * 0.103), 0.06, -0.14)
					stone.crystal(v, v + Vector3(s * 0.14, 0.3 - k * 0.038, -0.18), 0.095, GOLD if k == 1 else Color("556c91"))
		"motte":
			for s: float in [-1, 1]:
				var wing := mesh(bp, "wing_l" if s < 0 else "wing_r")
				plume(wing, Vector3(0, 0, -0.08), Vector3(0.32 * s, -0.07, -0.63), 0.115, LILAC, ROSE, Vector3(s * 0.11, 0, 0), Vector3.UP)
				for j in 5:
					var p := Vector3(s * (0.19 + j * 0.08), 0.065 + j * 0.017, -0.08 + j * 0.033)
					bead(wing, p, 0.025 + j * 0.003, CREAM if j % 2 else ROSE)
				cord(wing, [Vector3.ZERO, Vector3(0.28 * s, 0.093, 0.21), Vector3(0.56 * s, 0.14, 0.24)], 0.022, INK)
				bead(body, Vector3(s * 0.235, 0.407, 0.22), 0.032, GOLD)
		"panzer":
			var shell := mesh(bp, "shell")
			for s: float in [-1, 1]:
				for j in 3:
					var p := Vector3(0.19 * s, 0.33, j * 0.22 - 0.33)
					plume(shell, p, p + Vector3(0.23 * s, 0.19, -0.21), 0.11, Color("357342"), Color("cbe867"))
					bead(shell, p + Vector3(0, 0.08, 0.02), 0.055, RED)
			var sprig := bp.part("sapling","shell", Vector3(0, 0.38, 0), "sway", {"kind":"solid"})
			for s: float in [-1, 1]:
				plume(sprig, Vector3.ZERO, Vector3(0.27 * s, 0.4, -0.14), 0.13, JADE, Color("d8e94b"))
			bead(sprig, Vector3(0, 0.22, 0), 0.1, RED)
		"irrlicht":
			var halo := mesh(bp, "orbit")
			arc(halo, Vector3.ZERO, Vector3(0.39, 0.046, 0), Vector3.BACK * 0.36, 0.018, ICE, 0, 4.87, 0.25)
			for s: float in [-1, 1]:
				plume(body, Vector3(0.11 * s, 0.04, 0), Vector3(s * 0.4, 0.41, -0.18), 0.087, Color("256fb2"), ICE, Vector3(s * 0.07, -0.09, 0))
				gem(halo, Vector3(s * 0.39, s * 0.046, 0), 0.095, CREAM)
		"schildwicht":
			var ward := mesh(bp, "ward")
			var crest := bp.part("crest","head", Vector3(0, 0.14, -0.05),"sway", {"kind":"solid"})
			for s: float in [-1, 1]:
				for j in 3:
					plume(crest, Vector3(s * 0.14, 0, 0), Vector3(s * (0.49 - j * 0.07), 0.14 + j * 0.16, -0.12), 0.076, Color("4858a8"), ICE)
				arc(ward, Vector3(s * 0.25, 0, 0), Vector3.RIGHT * 0.048, Vector3.UP * 0.15, 0.02, GOLD)
			gem(crest, Vector3(0, 0.14, 0.22), 0.13, GOLD)
		"pflegerin":
			var hat := mesh(bp,"needles")
			flower(hat, Vector3(0.19, -0.074, 0.23), 0.103, ROSE)
			for s: float in [-1, 1]:
				plume(hat, Vector3(s * 0.12, -0.09, 0), Vector3(s * 0.54, 0.16, -0.19), 0.096, JADE, CREAM)
				var thread := mesh(bp,"orbit")
				cord(thread, [Vector3(s * 0.12, 0, 0.41), Vector3(s * 0.53, 0.3, 0.09), Vector3(s * 0.49, 0.54, -0.08)], 0.013, GOLD)
				bead(thread, Vector3(s * 0.49, 0.54, -0.08), 0.055, JADE)
		"blase":
			for j in 3:
				arc(body, Vector3(0, 0.04, 0), Vector3.RIGHT * 0.59, Vector3(0, 0.42, 0.35), 0.018, ICE, j * 2.08, 1.04, 0.31)
			for j in 8:
				var a := j * 2.4
				bead(body, Vector3(cos(a) * 0.38, 0.4, sin(a) * 0.37), 0.075 if j % 3 == 0 else 0.038, ICE)
			var crest := bp.part("bubble_crown","body", Vector3.UP * 0.51,"pulse")
			for j in 3:
				bead(crest, Vector3(j * 0.19 - 0.19, 0.14 if j == 1 else 0, 0), 0.12 if j == 1 else 0.09, Color("9dd5ea"))
		"fetzen":
			var ribbon := bp.part("ribbon","body", Vector3(0, 0.04, -0.08),"stream")
			for s: float in [-1, 1]:
				plume(ribbon, Vector3.ZERO, Vector3(s * 0.18, 0.21, -0.45), 0.077, Color("5577bd"), ICE, Vector3(s * 0.06, 0.04, 0))
			gem(body, Vector3(0, 0.115, 0.092), 0.062, ICE)
		_: _wild(bp, id, body)


static func _wild(bp: FigureBlueprint, id: String, body: FigureMesh) -> void:
	match id:
		"schnecke", "harzschnecke":
			var amber := id == "harzschnecke"
			var shell := mesh(bp,"shell")
			var hue := GOLD if amber else ICE
			var r := 0.45 if amber else 0.37
			for s: float in [-1, 1]:
				if not amber:
					var path: Array = []
					for j in 27:
						var d := j * 0.012
						path.append(Vector3(s * sqrt(r * r - d * d), d * sin(j * 0.46), d * cos(j * 0.46)))
					cord(shell, path, 0.031, ICE)
				bead(mesh(bp,"head"), Vector3(s * 0.14, 0.32, 0.16), 0.046, hue)
				for j in 4:
					var v := Vector3(s * 0.23, 0.17, 0.16 - j * 0.14)
					if amber:
						shell.crystal(v, v + Vector3(0.19 * s, 0.36 + 0.18 * sin(j), -0.18), 0.115, Color("dd6414"), {"glow": 0.14})
					else:
						plume(shell, v, v + Vector3(0.17 * s, 0.21, -0.19), 0.09, Color("337486"), JADE)
			var stem := bp.part("sprout","shell", Vector3.UP * r,"sway", {"kind":"solid"})
			flower(stem, Vector3(0, 0.08, 0.09), 0.158, RED if amber else CREAM)
			for s: float in [-1, 1]:
				plume(stem, Vector3.ZERO, Vector3(0.29 * s, 0.23, -0.12), 0.103, Color("973338") if amber else JADE, hue)
		"gischtgeist":
			var spray := bp.part("spray","body", Vector3.UP * 0.24,"sway")
			for j in 9:
				var a := j * TAU / 9
				bead(spray, Vector3(0.22 * cos(a), 0.06, 0.2 * sin(a)), 0.074 + 0.04 * sin(j), Color("e7fbff"))
			for s: float in [-1, 1]:
				for j in 3:
					plume(spray, Vector3.ZERO, Vector3(s * (0.12 + j * 0.12), 0.47 - j * 0.12, -0.4), 0.085, Color("216cba"), ICE)
				bead(body, Vector3(0.27 * s, -0.05, 0.16), 0.051, CREAM)
		"gischtkern":
			var split := bp.part("split","body", Vector3.ZERO,"orbit", {"kind":"solid"})
			for j in 6:
				var a := j * TAU / 6
				var d := Vector3(cos(a), 0, sin(a))
				split.crystal(d * 0.24 - Vector3.UP * 0.14, d * 0.41 + Vector3.UP * (0.04 if j % 2 else -0.06), 0.082, ICE, {"glow": 0.32})
			gem(body, Vector3.UP * 0.28, 0.2, ICE)
		"sporenfluesterer":
			var spores := bp.part("spores","body", Vector3.UP * 0.24,"orbit", {"kind":"solid"})
			arc(spores, Vector3.ZERO, Vector3.RIGHT * 0.407, Vector3.BACK * 0.392, 0.03, ROSE)
			for j in 9:
				var a := j * TAU / 9
				var d := Vector3(cos(a), 0, sin(a))
				cord(spores, [d * 0.38, d * 0.46 - Vector3.UP * (0.14 + sin(j) * 0.09)], 0.012, LILAC)
				bead(spores, d * 0.46 - Vector3.UP * (0.14 + sin(j) * 0.09), 0.037, ICE)
			for j in 3:
				var p := Vector3(j * 0.14 - 0.14, 0.35, -0.07)
				var q := p + Vector3(p.x * 0.44, 0.23 if j == 1 else 0.125, 0)
				cord(body, [p, q], 0.033, CREAM)
				body.ball(q, Vector3(0.12, 0.08, 0.12), ROSE, {"seg": 8,"rings": 5})
		"laternenraeuber":
			var lamp := mesh(bp,"lantern")
			for s: float in [-1, 1]:
				arc(lamp, Vector3.UP * s * 0.1, Vector3.RIGHT * 0.11, Vector3.BACK * 0.11, 0.024, GOLD)
				plume(body, Vector3(0.13 * s, 0.19, 0.04), Vector3(0.31 * s, 0.48, -0.05), 0.092, INK, ROSE)
				cord(body, [Vector3(s * 0.24, 0.01, 0.1), Vector3(s * 0.24, 0.09, 0.19), Vector3(s * 0.13, 0.15, 0.21)], 0.042, INK)
			for j in 4:
				var d := Vector3(cos(j * PI / 2), 0, sin(j * PI / 2))
				cord(lamp, [d * 0.09 + Vector3.DOWN * 0.11, d * 0.126, d * 0.09 + Vector3.UP * 0.11], 0.017, INK)
			arc(lamp, Vector3.UP * 0.11, Vector3.RIGHT * 0.07, Vector3.UP * 0.12, 0.016, GOLD, 0, PI)
			gem(lamp, Vector3.DOWN * 0.17, 0.098, RED)
			cord(body, [Vector3(0.2, 0, 0), Vector3(0.36, 0.18, 0.09), Vector3(0.42, 0.26, 0.26)], 0.043, INK)
		_: _peaks(bp, id, body)


static func _peaks(bp: FigureBlueprint, id: String, body: FigureMesh) -> void:
	match id:
		"sturmwirbel":
			var storm := mesh(bp, "orbit")
			bp.parts.orbit.role = "cyclone"
			for j in 3:
				var path: Array = []
				for k in 24:
					var d := k / 23.0
					var a := j * TAU / 3 + 5.4 * d
					var r := 0.21 + 0.38 * d
					path.append(Vector3(r * cos(a), -0.22 + 0.48 * d, r * sin(a)))
				cord(storm, path, 0.027, ICE if j % 2 else CREAM, 0.17)
				plume(storm, path[19], path[-1]+Vector3.UP * 0.17, 0.095, RED, GOLD)
			for s: float in [-1, 1]:
				plume(body, Vector3(0, 0.8, 0), Vector3(s * 0.43, 1.08, -0.27), 0.14, Color("3a5499"), ICE)
		"kristallschemen":
			var helm := bp.part("prism","body", Vector3(0, 0.2, 0),"pulse", {"kind":"solid"})
			for j in 9:
				var d := Vector3(cos(j * TAU / 9), 0, sin(j * TAU / 9))
				helm.crystal(d * 0.24, d * 0.43 + Vector3.UP * (0.31 + sin(2.4 * j) * 0.13), 0.11, ICE if j % 3 else LILAC, {"glow": 0.19})
			gem(helm, Vector3.UP * 0.31, 0.29, LILAC)
			var orbit := mesh(bp,"orbit")
			arc(orbit, Vector3.ZERO, Vector3.RIGHT * 0.49, Vector3.BACK * 0.49, 0.018, GOLD)
			for s: float in [-1, 1]:
				plume(body, Vector3(0.13 * s, -0.15, 0), Vector3(s * 0.37, -0.42, 0.15), 0.13, INK, LILAC)
		"basaltkneifer":
			for s: float in [-1, 1]:
				var claw := mesh(bp,"claw%d" % int(s))
				arc(claw, Vector3(s * 0.18, 0, 0.19), Vector3.RIGHT * 0.238, Vector3.UP * 0.245, 0.031, Color("2a4664"))
				for j in 3:
					var p := Vector3(s * 0.26, 0.18, 0.09 - j * 0.14)
					body.crystal(p, p + Vector3(s * 0.18, 0.31 - j * 0.06, -0.23), 0.112, Color("26acbc"))
					bead(claw, Vector3(s * (0.13 + j * 0.065), 0.19, 0.21), 0.054, ICE)
			var heart := bp.part("heart","body", Vector3(0, 0.29, 0),"pulse", {"kind":"solid"})
			gem(heart, Vector3.ZERO, 0.21, ROSE)
		"blasenkugel":
			var foam := bp.part("foam","body", Vector3.DOWN * 0.17,"orbit", {"kind":"solid"})
			for j in 8:
				var v := Vector3(cos(j * PI / 4), 0, sin(j * PI / 4))
				var p := v * 0.53 + Vector3.UP * (0.11 * sin(j * 2.35))
				bead(foam, p, 0.096, ICE if j % 2 else LILAC)
				bead(foam, p + Vector3.UP * 0.076 + v * 0.048, 0.03, Color.WHITE)
			arc(foam, Vector3.ZERO, Vector3.RIGHT * 0.58, Vector3(0, 0.085, 0.54), 0.019, Color("47e7d2"))
			for j in 3:
				arc(body, Vector3.ZERO, Vector3(0.55, 0, 0.17), Vector3.UP * 0.57, 0.026, ICE, j * 2.1, 1.18)
			for s: float in [-1, 1]:
				plume(body, Vector3(s * 0.19, 0.1, 0), Vector3(s * 0.54, 0.56, -0.3), 0.135, Color("398aaa"), ICE)
		"spiegelschwan":
			var head := mesh(bp,"head")
			for s: float in [-1, 1]:
				plume(head, Vector3(s * 0.11, 0.07, 0), Vector3(s * 0.3, 0.32, -0.2), 0.08, GOLD, CREAM)
				var wing := mesh(bp,"wing%d"%int(s))
				for j in 5:
					var v := Vector3(s * (0.32 + 0.118 * j), 0.01 + 0.11 * j, -0.87 + 0.04 * j)
					plume(wing, Vector3.ZERO, v, 0.135, Color("4e71af"), Color("eae8ff"), Vector3(0, 0.17, 0), Vector3(s, 0, 1))
					bead(wing, v * 0.72 + Vector3(0.063 * s, 0.1, 0.045), 0.043, GOLD)
			gem(head, Vector3(0, 0.21, 0.09), 0.125, ROSE)
			arc(body, Vector3(0, 0.225, 0.32), Vector3.RIGHT * 0.126, Vector3.BACK * 0.126, 0.032, GOLD)
		"kohlenpanzer":
			var shell := mesh(bp,"carapace")
			for s: float in [-1, 1]:
				for j in 3:
					var v := Vector3(0.22 * s, 0.36, 0.2 - j * 0.19)
					shell.crystal(v, v + Vector3(s * 0.16, 0.26 + j * 0.04, -0.21), 0.128, INK)
					cord(shell, [v + Vector3(0, 0.06, 0), v + Vector3(s * 0.3, -0.04, 0), v + Vector3(s * 0.34, -0.32, 0)], 0.023, RED, 0.55)
				plume(body, Vector3(0.27 * s, -0.12, 0.16), Vector3(s * 0.39, 0.14, 0.43), 0.07, GOLD, CREAM)
			var fire := bp.part("vent","carapace", Vector3(0, 0.46, -0.03),"flame", {"kind":"ember"})
			for j in 3:
				plume(fire, Vector3.ZERO, Vector3((j - 1) * 0.18, 0.23 if j != 1 else 0.44, -0.25), 0.124, RED, GOLD)
		"wolkenrochen":
			for s: float in [-1, 1]:
				var sail := mesh(bp,"wing%d"%int(s))
				for j in 4:
					plume(sail, Vector3(s * j * 0.09, 0, 0), Vector3(s * (0.31 + j * 0.17), 0.18 + j * 0.04, -0.83 + j * 0.16), 0.157, Color("327faa"), ICE, Vector3(0, 0.072, 0), Vector3.UP)
					bead(sail, Vector3(s * (0.16 + 0.14 * j), 0.228 + j * 0.025, -0.18 + j * 0.033), 0.053, CREAM)
				body.tube([Vector3(s * 0.16, 0, 0.33), Vector3(0.32 * s, 0.01, 0.52), Vector3(0.31 * s, 0.14, 0.65)], [0.06, 0.044, 0.008], GOLD)
			bead(mesh(bp,"tail"), Vector3(0, 0.1, -0.95), 0.106, ICE, 0.78)
		"finsterniskern":
			var ring := mesh(bp,"eclipse")
			arc(ring, Vector3.DOWN * 0.19, Vector3(0.76, -0.17, 0), Vector3.BACK * 0.7, 0.021, LILAC)
			for j in 12:
				var a := j * TAU / 12
				var d := Vector3(0.72 * cos(a), -0.22 + 0.16 * cos(a), 0.65 * sin(a))
				ring.crystal(d * 0.96, d * 1.23, 0.062, GOLD)
			var halo := bp.part("night","body", Vector3(0, 0.08, -0.21),"dial", {"kind":"solid"})
			arc(halo, Vector3.ZERO, Vector3.RIGHT * 0.52, Vector3.UP * 0.52, 0.066, LILAC)
			for j in 10:
				var d := Vector3(cos(j * TAU / 10), sin(j * TAU / 10), 0)
				halo.crystal(d * 0.55, d * (0.78 if j % 2 else 0.64), 0.102, Color("6341b4"))
