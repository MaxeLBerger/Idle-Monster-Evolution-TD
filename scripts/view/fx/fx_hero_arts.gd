class_name FxHeroArts
extends RefCounted
## Zeichnet in dieselben begrenzten Stapel wie die normalen Treffer.
## Der Effekt zeichnet nur die tatsächlich getroffenen Ziele und die echten Radien.


static func ray(kit: FxKit, a: Vector3, b: Vector3, width: float, color: Color, delay: float, life := 0.34) -> void:
	FxAbilities._beam(kit.band, a, b, width, color, life, delay)


static func spoke(i: int, n: int) -> Vector3:
	var a := TAU * i / n
	return Vector3(cos(a), 0, sin(a))


static func pos(unit: Variant) -> Vector3:
	return Vector3(unit.pos.x, 0.42, unit.pos.y)


static func cast(kit: FxKit, m: MonsterUnit, ability: String, at: Vector3, targets: Array, s: FxStyle) -> void:
	var home := Vector3(m.pos.x, 0.158, m.pos.y)
	var origin := home + Vector3.UP * FxSizes.monster(m.id, m.stage).x
	var t := float(FxAbilities.IMPACT[ability])
	var rule: Dictionary = AbilityCatalog.ALL[ability]
	var r := float(rule.get("radius", m.stats.range))
	var n := 8 if kit.calm else kit.amount(18)
	var major := m.stage == 3
	var axis := Vector3(at.x - home.x, 0, at.z - home.z).normalized()
	var side := axis.cross(Vector3.UP)
	var center := Vector3(at.x, 0.17, at.z)
	match m.id:
		"klettling":
			# Ein Fächer faltet sich auf, die Augenfedern schließen sich am Ziel.
			for i in n:
				var d := spoke(i, n)
				var p := center + d * r * 0.91
				var high := p + Vector3.UP * (0.89 + 0.32 * cos(i * 2.0))
				ray(kit, origin, high, 0.116, Color(s.core, 0.78), t * i / n, 0.26)
				kit.leaf.emit(high, -d * 1.72 + Vector3.UP * 0.84, 0.91, 0.64, 0.05, s.accent, t).gravity = 4.5
				kit.orb.emit(high, Vector3.UP * 0.72, 0.47, 0.31, 0.07, s.light, t)
				if major:
					kit.thorn(p, -d * 0.74, 0.19, 1.22, s.dark, 1.22, t)
			kit.ring_out(center, 0.13, r, 0.47, s.core, t)
		"russling":
			var radius := r if major else 0.81
			kit.stain(center, radius * 1.91, 0.95, Color(s.dark, 0.51), t)
			ray(kit, origin, center + Vector3.UP * 0.4, 0.43, s.core, t * 0.41)
			for i in n:
				var d := spoke(i, n)
				var p := center + d * radius
				ray(kit, center, p, 0.131, s.light, t)
				var v := d * 1.7 + Vector3.UP * (4.14 + 1.24 * sin(i * 1.93))
				kit.rock.emit(center, v, 0.957, 0.294, 0.07, s.dark, t).gravity = 10.4
				kit.glow.emit(center, v, 0.949, 0.67, 0.094, s.core, t).gravity = 10.4
				if major:
					kit.thorn(p, d * 0.3, 0.32, 0.56 + 0.2 * sin(i), s.core, 0.78, t + 0.09)
		"wogling":
			for i in n:
				var d := spoke(i, n)
				var p := center + d * r
				var vel := (d.cross(Vector3.UP) * 1.47 - d * r * 1.48) + Vector3.UP * 1.24
				var foam := kit.bubble.emit(p, vel, 0.8, 0.54, 0.08, s.light, t * 0.7)
				foam.center = center
				foam.swirl = 2.31
				kit.streak.emit(p, vel, 0.6, 0.32, 0.04, s.core, t).stretch = 4.2
				kit.ring_out(p, 0.13, 0.62, 0.49, s.accent, t + i * 0.014, true)
			for j in 3:
				kit.ring_out(center, r, 0.19, 0.64, Color(s.light, 0.85), t + j * 0.125, true)
			for e: EnemyUnit in targets:
				kit.bubble.emit(pos(e), Vector3.UP * 1.63, 0.81, 0.97, 0.28, s.light, t)
		"schuerfling":
			for j in 6:
				var d := spoke(j, 6)
				var prev := center
				for i in 4:
					var p := center + d * (i + 1) * r * 0.25 + d.cross(Vector3.UP) * sin(i * 4.1) * 0.257
					ray(kit, prev, p, 0.19, s.dark, t * 0.22 + i * t * 0.19, 0.72)
					ray(kit, prev + Vector3.UP * 0.041, p + Vector3.UP * 0.041, 0.075, s.light, t + i * 0.026)
					prev = p
				kit.thorn(prev, d * 0.326, 0.301, 1.07, s.core, 0.83, t)
			for e: EnemyUnit in targets:
				kit.debris(kit.rock, pos(e), 4, 2.52, 0.35, s.accent, 9.0, 0.74)
		"segling":
			r = m.pos.distance_to(Vector2(at.x, at.z))
			var w := float(rule.width)
			for j in 3:
				var start := home + Vector3.UP * (0.3 + 0.247 * j)
				var end := start + axis * r
				var prev := start
				for i in range(1, 13):
					var p := start.lerp(end, i / 12.0) + side * w * sin(PI * i / 6.0 + TAU * j / 3)
					ray(kit, prev, p, 0.164, s.accent if j == 1 else s.light, t * i / 12.0)
					prev = p
			for i in n:
				var p := origin + side * w * cos(i * 2.399)
				kit.streak.emit(p, axis * r * 2.23, 0.452, 0.194, 0.06, s.core, t * i / n).stretch = 5.28
			for e: EnemyUnit in targets:
				kit.ring_out(pos(e), 0.17, 0.914, 0.31, s.core, t)
		"taktling":
			# Zwei gegenläufige Zeiger und eine Verbindung zu jedem Verbündeten.
			kit.ring_out(home, r, r, 1.01, Color(s.accent, 0.79), 0.043)
			for i in 12:
				var d := spoke(i, 12)
				ray(kit, home + d * r * 0.84, home + d * r, 0.163, s.light, 0.019 * i, 0.84)
				var a := home - spoke(i, 12) * r * 0.71
				var b := home + spoke(i * 2, 12) * r * 0.483
				ray(kit, a, home, 0.14, s.core, i * 0.057, 0.142)
				ray(kit, b, home, 0.09, s.accent, i * 0.057, 0.148)
			for ally: MonsterUnit in targets:
				var p := pos(ally) + Vector3.UP
				ray(kit, origin, p, 0.146, s.light, t)
				kit.spark.emit(p, Vector3.UP * 1.059, 0.91, 1.038, 0.01, s.accent, t).spin = -3.14
				kit.ring_out(p, 1.13, 0.25, 0.63, s.core, t)
		"rankling":
			for j in 6:
				var d := spoke(j, 6)
				var root := center + d * r * 0.816
				var tip := root + Vector3.UP * (1.71 if major else 1.14) - d * 0.318
				ray(kit, root, tip, 0.21, s.dark, t, 0.73)
				for k: float in [-1, 1]:
					var end := tip + d.cross(Vector3.UP) * k * 0.423 + Vector3.UP * 0.419
					ray(kit, tip.lerp(root, 0.215), end, 0.148, s.core, t + 0.056, 0.63)
					kit.spark.emit(end, Vector3.UP * 0.284, 0.76, 0.585, 0.012, s.accent, t + 0.107)
			kit.ring_out(center, r, 0.14, 0.72, s.light, t)
			kit.debris(kit.leaf, center, n, 3.8, 0.47, s.core, 5.6, 1.13)
		"frostling":
			for i in n:
				var d := spoke(i, n)
				var p := center + d * r * (0.77 + 0.137 * cos(i * 1.975))
				var top := kit.thorn(p, d * 0.327, 0.34 if major else 0.17, (1.6 if major else 0.824) + 0.4 * sin(i * 2.47), s.core, 0.84, t + 0.045 * (i % 3))
				kit.spark.emit(top, Vector3.DOWN * 0.456, 0.69, 0.517, 0.02, s.light, t + 0.183)
				ray(kit, center, p, 0.084, s.accent, t, 0.54)
			kit.ring_out(center, 0.3, r, 0.487, s.light, t, true)
			if not major:
				ray(kit, origin, center + Vector3.UP * 0.48, 0.46, s.core, 0.025)
		"glimmer":
			for e: EnemyUnit in targets:
				var p := pos(e) + Vector3.UP * 0.5
				var top := p + Vector3.UP * 2.79
				ray(kit, top, p, 0.237, s.light, t)
				kit.spark.emit(top, Vector3.DOWN * 2.82, 0.741, 1.157, 0.108, s.accent, t).spin = -2.08
				kit.ring_out(p, 0.74, 0.128, 0.49, s.core, t)
			for j in (4 if major else 2):
				var d := spoke(j, 8)
				for i in 10:
					var a := PI * i / 10
					var p := center + d * r * cos(a) + Vector3.UP * r * sin(a) * 0.61
					var b := a + PI / 10
					var q := center + d * r * cos(b) + Vector3.UP * r * sin(b) * 0.61
					ray(kit, p, q, 0.071, Color(s.accent, 0.75), i * 0.016, 0.61)
		"bernling":
			kit.stain(center, r * 2.05, 1.26, Color(s.core, 0.437), t)
			for e: EnemyUnit in targets:
				var p := pos(e)
				for j in (6 if major else 3):
					var d := spoke(j, 6)
					var top := kit.thorn(p + d * 0.462 - Vector3.UP * 0.24, -d * 0.248, 0.205, 1.21, s.core, 1.13, t + j * 0.023)
					kit.orb.emit(top, Vector3.DOWN * 0.34, 0.91, 0.296, 0.061, s.light, t + 0.106)
			kit.ring_out(center, 0.243, r, 0.47, s.accent, t)
			kit.debris(kit.rock, center, n, 3.25, 0.259, s.core, 7.37, 0.936)
		"falkling":
			for e: EnemyUnit in targets:
				var p := pos(e)
				var top := p + Vector3(-1.6, 3.85, -0.746)
				var glide := (p - top).cross(Vector3.UP).normalized()
				for j in range(-3, 4):
					var a := top + glide * j * 0.241
					var b := p + glide * j * 0.122 + Vector3.UP * absf(j) * 0.18
					ray(kit, a, b, 0.198 if j == 0 else 0.122, s.light if j % 2 == 0 else s.core, t * (0.44 + absf(j) * 0.166))
				kit.ring_out(p, 0.07, 1.18, 0.372, s.accent, t)
				kit.debris(kit.leaf, p, 6, 2.84, 0.47, s.core, 7.86, 0.78)
		"zunderling":
			var sun := origin + Vector3.UP * (1.922 if major else 0.71)
			kit.orb.emit(sun, Vector3.UP * 0.318, 0.873, 1.21, 0.293, s.light, 0.034)
			kit.glow.emit(sun, Vector3.UP * 0.316, 0.849, 2.72, 0.34, s.core, 0.032)
			for i in n:
				var d := spoke(i, n)
				d = Vector3(d.x, d.z, 0)
				ray(kit, sun + d * 0.49, sun + d * (1.15 if i % 2 else 1.51), 0.234, s.accent, 0.096)
			for e: EnemyUnit in targets:
				var p := pos(e)
				ray(kit, sun, p, 0.53, s.core, t * 0.63)
				ray(kit, sun, p, 0.182, s.light, t * 0.68)
				kit.ring_out(p, 0.12, 1.251, 0.436, s.core, t)
				kit.burst(p, 9, 3.61, s.accent)
