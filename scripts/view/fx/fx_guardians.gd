class_name FxGuardians
extends RefCounted
## Zeichnet in die vorhandenen Partikelstapel. Die Linien beim Aufladen
## lesen das tatsächliche Ziel und die Restzeit aus der Simulation.

const PALETTE := {
	"nebelhirsch": [Color("ffba36"), Color("76ffd2")],
	"gischtkoloss": [Color("25dbfa"), Color("d9ffff")],
	"schleierkoenigin": [Color("d36bfa"), Color("ffdbc9")],
	"aschefuerst": [Color("ff542c"), Color("ffcd5c")],
	"nebelfuerst_erwacht": [Color("946cff"), Color("ffe082")],
	"nebelfuerst": [Color("7857d8"), Color("a6faff")],
}


static func tint(boss: EnemyUnit, index := 0) -> Color:
	if boss.id == "aschefuerst" and boss.phase == 2:
		return Color("57c4ff") if index == 0 else Color("daffff")
	return PALETTE.get(boss.id, PALETTE["nebelfuerst"])[index]


static func point(p: Vector2, height := 0.21) -> Vector3:
	return Vector3(p.x, height, p.y)


static func radial(a: float) -> Vector3:
	return Vector3(cos(a), 0, sin(a))


static func charge(kit: FxKit, sim: BattleSim, boss: EnemyUnit) -> void:
	var core := tint(boss)
	var light := tint(boss, 1)
	var progress := 1.0 - boss.cast_left / GuardianArts.CHARGE
	var turn := 0.0 if kit.calm else progress * 2.7
	var at := point(boss.cast_target)
	var radius := float(GuardianArts.RULES[boss.id].radius)
	var focus := point(boss.pos, 1.56)
	kit.ring.put(at, radius, Color(core, 0.89))
	kit.wave.put(at, radius * (1.0 - 0.8 * progress), Color(light, 0.8))
	for j in 16:
		var a := j * TAU / 16 - PI / 2
		var p := at + radial(a) * radius
		kit.orb.put(p, 0.27 if j < progress * 16 else 0.129, light if j < progress * 16 else core)
	match boss.id:
		"nebelhirsch":
			var prev := point(boss.pos)
			for j in range(1, 9):
				var p := point(sim.map.position_at(boss.distance + j * 0.41, boss.path_index))
				var side := (p - prev).cross(Vector3.UP).normalized()
				for s: float in [-1, 1]:
					kit.band.put_streak(prev + side * s * 0.5, p, 0.143, light)
				prev = p
			for i in 10:
				var a := i * TAU / 10 + turn * 0.34
				var d := radial(a)
				kit.band.put_streak(at + d * 0.55, at + d * (1.8 if i % 2 else 1.26), 0.18, core)
		"gischtkoloss":
			for j in 4:
				var prev := at + radial(j * PI / 2 + turn) * radius
				for i in range(1, 13):
					var u := i / 12.0
					var p := at + radial(j * PI / 2 + turn + 2 * u) * radius * (1 - u * 0.74) + Vector3.UP * u * progress * 1.9
					kit.band.put_streak(prev, p, 0.18, Color(core, 0.83))
					if i % 2 == 0:
						kit.bubble.put(p, 0.33, light)
					prev = p
		"schleierkoenigin":
			for j in 7:
				var prev := at + radial(j * TAU / 7) * radius
				for i in range(1, 9):
					var a := (j + i / 8.0) * TAU / 7
					var p := at + radial(a) * radius * (1 - 0.24 * sin(i * PI / 8)) + Vector3.UP * 0.58 * sin(i * PI / 8)
					kit.band.put_streak(prev, p, 0.102, light)
					prev = p
			for ally: EnemyUnit in sim.enemies_within(boss.cast_target, radius):
				if not ally.is_boss() and ally.mark_left <= 0.0 and ally.shield <= 0.0:
					kit.wave.put(point(ally.pos), 0.77, light)
		"aschefuerst":
			var comet := at + Vector3.UP * (1.25 + 4.08 * (1 - progress))
			kit.glow.put(comet, 2.4, core)
			kit.orb.put(comet, 0.75, light)
			kit.band.put_streak(at, comet, 0.11, Color(core, 0.71))
			kit.band.put_streak(focus, comet, 0.09, Color(light, 0.7))
			for j in 6:
				var d := radial(j * TAU / 6 + turn)
				kit.rock.put_basis(comet + d * 0.56, Basis(d, turn).scaled(Vector3.ONE * 0.27), core)
				kit.band.put_streak(at + d * 1.13, at + d * 1.62, 0.22, light)
		"nebelfuerst_erwacht":
			for path in sim.active_paths(boss.wave):
				var gate := point(sim.map.path_points(path)[0], 1.22)
				kit.ring.put(point(sim.map.path_points(path)[0]), 1.77, light)
				var prev := gate
				for j in range(1, 15):
					var u := j / 14.0
					var p := gate.lerp(focus, u) + Vector3.UP * sin(u * PI) * 2.37
					kit.band.put_streak(prev, p, 0.124, Color(core, 0.78))
					if j % 3 == 0:
						kit.spark.put(p, 0.47, light, turn)
					prev = p
				kit.orb.put(gate.lerp(focus, progress) + Vector3.UP * sin(progress * PI) * 2.37, 0.53, light)
			for j in 8:
				var a := j * TAU / 8 + turn * 0.47
				kit.band.put_streak(at + radial(a) * radius, at + radial(a + TAU * 3 / 8) * radius, 0.096, light)
		"nebelfuerst":
			for j in 12:
				var p := at + radial(j * TAU / 12 + turn) * radius * (1 - 0.5 * progress)
				kit.puff.put(p + Vector3.UP * progress * 1.44, 1.27, Color(core, 0.5))
				kit.streak.put_streak(p, p + Vector3.UP * 1.65, 0.21, light)


static func release(kit: FxKit, boss: EnemyUnit, targets: PackedVector2Array, sim: BattleSim) -> void:
	var core := tint(boss)
	var light := tint(boss, 1)
	var at := point(boss.cast_target)
	var radius := float(GuardianArts.RULES[boss.id].radius)
	var count := 6 if kit.calm else kit.amount(18)
	kit.ring_out(at, 0.38, radius, 0.58, core)
	kit.ring_out(at, 0.38, radius * 1.05, 0.85, light, 0.11, true)
	kit.pop_light(at + Vector3.UP * 0.67, radius * 0.81, Color(core, 0.53), 0.22)
	match boss.id:
		"nebelhirsch":
			for j in 9:
				var p := point(sim.map.position_at(boss.distance + j * 0.34, boss.path_index))
				kit.ring_out(p, 0.16, 0.74, 0.49, light, j * 0.094, true)
				for s: float in [-1, 1]:
					var d := radial(j * 0.21) * s
					var petal := kit.leaf.emit(p + d * 0.27, d * 1.13 + Vector3.UP * 2.4, 0.96, 0.34, 0.08, core, j * 0.09)
					petal.gravity = 5.2
					petal.spin = 4.7 * s
			kit.twinkles(at, count, 1.6, light, 0.43, 2.23)
		"gischtkoloss":
			for i in count:
				var d := radial(i * TAU / count)
				var p := at + d * radius * 0.78
				var t := 0.038 * (i % 4)
				kit.thorn(p, d * 0.23, 0.36, 1.18 + 0.74 * sin(i * 2.4), core, 0.83, t)
				kit.bubble.emit(p, Vector3.UP * 3.1 - d, 1.12, 0.65, 0.04, light, t).gravity = 4.3
				kit.streak.emit(p, Vector3.UP * 4.68 + d, 0.76, 0.29, 0.08, light, t).stretch = 5.3
				kit.ring_out(p, 0.14, 0.87, 0.64, light, t, true)
		"schleierkoenigin":
			for j in count:
				var a := j * TAU / count
				var d := radial(a)
				var star := kit.spark.emit(at + d * radius, Vector3.UP * (2 + sin(a * 3)) - d * 1.91, 1.42, 0.74, 0.0, light)
				star.center = at
				star.swirl = 1.86
				star.spin = 1.7
				kit.leaf.emit(at + d * 1.65, d * 1.48 + Vector3.UP * 1.36, 1.11, 0.49, 0.04, core).spin = 3.8
		"aschefuerst":
			kit.stain(at, 2.8, 1.42, Color(core, 0.68))
			kit.debris(kit.rock, at, count, 3.84, 0.41, core, 9.8, 1.11)
			for i in 8:
				var d := radial(i * TAU / 8)
				kit.thorn(at + d * 1.24, d * 0.48, 0.27, 0.96 + 0.37 * sin(i * 2.4), core, 0.93, 0.08)
			kit.burst(at, count, 6.11, light, 0.27, 9.0, 0.86)
		"nebelfuerst_erwacht":
			for j in count:
				var a := j * TAU / count
				var p := at + radial(a) * radius
				var d := Vector3(0.65, 5.6, 0.36)
				var beam := kit.streak.emit(p + d, -d * 2.5, 0.41, 0.37, 0.13, light, j * 0.023)
				beam.stretch = 8.31
				kit.spark.emit(p, Vector3.UP, 0.53, 1.13, 0.0, light, 0.38 + j * 0.023)
			for i in sim.active_paths(boss.wave):
				var gate := point(sim.map.path_points(i)[0])
				kit.ring_out(gate, 2.39, 0.12, 0.87, core)
				kit.twinkles(gate, 8, 1.45, light, 0.65, 2.4)
		"nebelfuerst":
			kit.puffs(at, count, 2.36, Color(core, 0.61), 1.85, 1.36, 1.55)
	for i in mini(12, targets.size()):
		var end := point(targets[i], 1.1)
		var start := point(boss.pos, 1.85)
		kit.ring_out(end, 0.92, 0.2, 0.41, light)
		for j in (2 if kit.calm else 7):
			var p := kit.orb.emit(start, (end - start) / 0.38, 0.4, 0.32, 0.17, light, 0.034 * j)
			p.hold = 0.93
