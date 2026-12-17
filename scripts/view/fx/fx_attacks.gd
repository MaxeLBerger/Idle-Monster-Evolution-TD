class_name FxAttacks
extends RefCounted
## Je Element ein eigenes Geschoss und ein eigener Einschlag, mit Stufe 1 bis 3 prächtiger.

## Abstand der Spurteilchen in Sekunden.
const TRAIL_STEP := 0.022


## Abschuss an der Schnauze.
static func muzzle(kit: FxKit, shot: FxShot) -> void:
	var s := shot.style
	kit.pop_light(shot.origin, 0.6 + 0.2 * shot.stage, Color(s.light, 0.7), 0.12)
	if shot.stage >= 3:
		kit.ring_out(shot.origin, 0.3, 1.2, 0.3, Color(s.core, 0.7))


## Ort des Geschosses zum Anteil k der Flugbahn.
static func path(shot: FxShot, k: float) -> Vector3:
	var at := shot.origin.lerp(shot.end, k)
	at.y += shot.style.arc * 4.0 * k * (1.0 - k)
	if shot.style.element == "licht":
		var side := (shot.end - shot.origin).cross(Vector3.UP).normalized()
		at += side * sin(k * PI * 2.0) * 0.35
	return at


static func fly(kit: FxKit, shot: FxShot, dt: float) -> void:
	var k := clampf(shot.age / shot.flight, 0.0, 1.0)
	var at := path(shot, k)
	var dir := (at - shot.at).normalized() if at.distance_squared_to(shot.at) > 0.0001 else (shot.end - at).normalized()
	shot.at = at
	FxHeroShots.flight(kit, shot, at, dir)
	shot.trail += dt
	var drop_trail := shot.trail >= TRAIL_STEP
	if drop_trail:
		shot.trail = 0.0
	match shot.style.element:
		"wald":
			_fly_wald(kit, shot, at, dir, drop_trail)
		"feuer":
			_fly_feuer(kit, shot, at, dir, drop_trail)
		"wasser":
			_fly_wasser(kit, shot, at, dir, drop_trail)
		"stein":
			_fly_stein(kit, shot, at, drop_trail)
		"licht":
			_fly_licht(kit, shot, at, drop_trail)
		_:
			_fly_plain(kit, shot, at, drop_trail)


static func impact(kit: FxKit, shot: FxShot) -> void:
	FxHeroShots.impact(kit, shot)
	match shot.style.element:
		"wald":
			_hit_wald(kit, shot)
		"feuer":
			_hit_feuer(kit, shot)
		"wasser":
			_hit_wasser(kit, shot)
		"stein":
			_hit_stein(kit, shot)
		"licht":
			_hit_licht(kit, shot)
		"sturm":
			pass
		_:
			kit.pop_light(shot.end, 1.2, Color(shot.style.light, 0.9))
			kit.burst(shot.end, 6, 4.0, shot.style.core)


## Halo aus zwei Schichten: die deckende liest sich auf heller Wiese, die helle leuchtet.
static func _ball(kit: FxKit, at: Vector3, size: float, core: Color, light: Color) -> void:
	kit.glow.put(at, size * 2.6, Color(core, 0.55))
	kit.orb.put(at, size, core)
	kit.flash.put(at, size * 0.85, Color(light, 0.75))


static func _orbit(shot: FxShot, i: int, count: int, radius: float, dir: Vector3) -> Vector3:
	var side := dir.cross(Vector3.UP)
	side = side.normalized() if side.length_squared() > 0.001 else Vector3.RIGHT
	var up := side.cross(dir).normalized()
	var a := shot.age * 24.0 + TAU * i / count + shot.seed_value
	return (side * cos(a) + up * sin(a)) * radius


static func _fly_wald(kit: FxKit, shot: FxShot, at: Vector3, dir: Vector3, trail: bool) -> void:
	var s := shot.style
	var size := 0.34 + 0.09 * shot.stage
	_ball(kit, at, size, s.core, s.light)
	for i in (shot.stage - 1) * 2:
		var o := at + _orbit(shot, i, (shot.stage - 1) * 2, size * 0.8, dir)
		kit.orb.put(o, size * 0.34, s.accent if shot.stage >= 3 else s.light)
	if not trail:
		return
	var l := kit.leaf.emit(at, -dir * 0.6 + kit.ground_dir() * 0.7, 0.35, size * 0.55, 0.03, s.core.lerp(s.dark, kit.rng.randf()))
	l.axis = kit.ground_dir()
	l.spin = kit.rand(-12.0, 12.0)
	l.gravity = 3.0
	kit.glow.emit(at + kit.ground_dir() * 0.12, Vector3.UP * 0.3, 0.3, size * 0.7, 0.05, Color(s.light, 0.6))


static func _fly_feuer(kit: FxKit, shot: FxShot, at: Vector3, dir: Vector3, trail: bool) -> void:
	var s := shot.style
	var size := 0.36 + 0.11 * shot.stage
	kit.streak.put_streak(at - dir * size * 3.0, at + dir * size * 0.3, size * 1.1, Color(s.core, 0.9))
	_ball(kit, at, size, s.core, s.light)
	if shot.stage >= 2:
		for i in 2:
			kit.glow.put(at + _orbit(shot, i, 2, size * 0.85, dir), size * 0.8, s.light)
	if shot.stage >= 3:
		# Kleine Sonne: kreisende Strahlen.
		for i in 6:
			var o := _orbit(shot, i, 6, size * 1.25, dir)
			kit.streak.put_streak(at + o * 0.45, at + o, size * 0.34, s.accent)
	if not trail:
		return
	for i in kit.amount(1 + shot.stage / 2):
		var p := kit.glow.emit(at + kit.ground_dir() * 0.08, -dir * 0.8 + Vector3.UP * kit.rand(0.2, 1.0), kit.rand(0.16, 0.3),
				size * 1.5, 0.05, s.core.lerp(s.dark, kit.rng.randf() * 0.7))
		p.hold = 0.2
	if kit.rng.randf() < 0.35:
		kit.puffs(at, 1, 0.1, Color(0.33, 0.24, 0.24, 0.45), size * 0.9, 0.4, 0.8)


static func _fly_wasser(kit: FxKit, shot: FxShot, at: Vector3, dir: Vector3, trail: bool) -> void:
	var s := shot.style
	var size := 0.32 + 0.1 * shot.stage
	kit.glow.put(at, size * 2.4, Color(s.core, 0.5))
	# Tropfenform: Schweif hinter einem runden Kopf.
	kit.band.put_streak(at - dir * size * 2.6, at + dir * size * 0.2, size * 0.8, Color(s.core, 0.85))
	kit.orb.put(at, size, s.core.lightened(0.12))
	kit.flash.put(at + Vector3.UP * size * 0.12, size * 0.6, Color(s.light, 0.9))
	if shot.stage >= 2:
		for i in (shot.stage - 1) * 2:
			kit.orb.put(at - dir * 0.3 + _orbit(shot, i, (shot.stage - 1) * 2, size * 0.8, dir), size * 0.34, s.light)
	if not trail:
		return
	var p := kit.orb.emit(at - dir * 0.2 + kit.ground_dir() * 0.1, Vector3.UP * kit.rand(-0.2, 0.5), 0.3, size * 0.32, 0.02, s.light)
	p.gravity = 5.0
	if shot.stage >= 3:
		kit.twinkles(at, 1, 0.2, s.accent, 0.4, 0.2, 0.3)


static func _fly_stein(kit: FxKit, shot: FxShot, at: Vector3, trail: bool) -> void:
	var s := shot.style
	var size := 0.5 + 0.18 * shot.stage
	var spin := Basis(Vector3(1.0, 0.4, 0.2).normalized(), shot.age * 11.0 + shot.seed_value)
	var color := s.core if shot.stage < 3 else s.core.lerp(s.accent, 0.35)
	kit.rock.put_basis(at, spin.scaled(Vector3.ONE * size), color)
	# Schatten am Boden zeigt, wo der Brocken niedergeht.
	kit.decal.put(Vector3(at.x, 0.14, at.z), size * 1.3, Color(0.16, 0.12, 0.26, 0.3))
	if shot.stage >= 2:
		for i in 2:
			var orbit := Vector3(cos(shot.age * 14.0 + PI * i), sin(shot.age * 9.0 + PI * i) * 0.4, sin(shot.age * 14.0 + PI * i))
			kit.rock.put_basis(at + orbit * size * 0.85, spin.scaled(Vector3.ONE * size * 0.3), s.dark)
	if shot.stage >= 3:
		kit.glow.put(at, size * 2.6, Color(s.accent, 0.75))
		for i in 3:
			var o := spin * Vector3(cos(TAU * i / 3.0), sin(TAU * i / 3.0), 0.0)
			kit.spike.put_basis(at + o * size * 0.3, Basis(Quaternion(Vector3.UP, o)).scaled_local(Vector3(size * 0.28, size * 0.55, size * 0.28)), s.accent)
	if trail:
		kit.puffs(at, 1, 0.12, Color(s.light, 0.5), size * 0.8, 0.3, 0.1)


static func _fly_licht(kit: FxKit, shot: FxShot, at: Vector3, trail: bool) -> void:
	var s := shot.style
	var size := 0.3 + 0.1 * shot.stage
	_ball(kit, at, size, s.core, s.light)
	kit.spark.put(at, size * (3.0 + sin(shot.age * 30.0) * 0.4), Color(s.light, 0.95), shot.age * 6.0)
	if shot.stage >= 2:
		for i in (shot.stage - 1) * 2:
			var a := shot.age * 18.0 + TAU * i / ((shot.stage - 1) * 2)
			var o := Vector3(cos(a), sin(a * 0.5) * 0.3, sin(a)) * size * 1.3
			kit.spark.put(at + o, size * 1.1, s.accent if i % 2 == 0 else s.core)
	if trail:
		kit.twinkles(at, 1, 0.15, s.accent if kit.rng.randf() < 0.5 else s.core, 0.3 + 0.08 * shot.stage, 0.1, 0.4)


static func _fly_plain(kit: FxKit, shot: FxShot, at: Vector3, trail: bool) -> void:
	var size := 0.3 + 0.08 * shot.stage
	_ball(kit, at, size, shot.style.core, shot.style.light)
	if trail:
		kit.glow.emit(at, Vector3.ZERO, 0.25, size, 0.05, Color(shot.style.core, 0.7))


## Ranken brechen aus dem Boden, Sporenwolke über der Trefferfläche.
static func _hit_wald(kit: FxKit, shot: FxShot) -> void:
	var s := shot.style
	var stage := shot.stage
	var ground := Vector3(shot.end.x, 0.0, shot.end.z)
	var radius := maxf(shot.splash, 0.9)
	kit.pop_light(shot.end, 1.0 + 0.3 * stage, Color(s.light, 0.8))
	kit.stain(ground, radius * 1.7, 0.8, Color(s.dark, 0.3))
	kit.ring_out(ground, 0.25, radius * (1.0 + 0.08 * stage), 0.42, Color(s.core, 0.9))
	var vines := 3 + stage * 2
	var turn := kit.rand(0.0, TAU)
	for i in kit.amount(vines):
		var a := turn + TAU * i / vines
		var out := Vector3(cos(a), 0.0, sin(a))
		var base := ground + out * radius * kit.rand(0.55, 0.78)
		var length := (0.62 + 0.28 * stage) * kit.rand(0.8, 1.2)
		var width := 0.2 + 0.06 * stage
		var color := s.core.lerp(s.dark, kit.rng.randf() * 0.7)
		var tip := kit.thorn(base, out * kit.rand(0.35, 0.7), width, length, color, 0.6, kit.rand(0.0, 0.06))
		# Zweites Glied knickt nach innen ein: eine greifende Ranke statt eines Stachels.
		var curl := kit.thorn(base.lerp(tip, 0.8), -out * 0.9, width * 0.6, length * 0.6, color.lightened(0.15), 0.55, 0.05)
		if stage >= 2:
			var bloom := kit.spark.emit(curl, Vector3.UP * 0.3, 0.5, 0.25 + 0.08 * stage, 0.1, s.accent, 0.1)
			bloom.hold = 0.6
	kit.puffs(ground + Vector3.UP * 0.35, 3 + stage, radius * 0.7, Color(s.light, 0.36), 0.7 + 0.15 * stage, 0.75, 0.5)
	for i in kit.amount(5 + 4 * stage):
		var off := kit.ground_dir() * kit.rand(0.0, radius)
		var spore := kit.glow.emit(ground + off + Vector3.UP * kit.rand(0.15, 0.6), Vector3.UP * kit.rand(0.3, 0.9) + kit.ground_dir() * 0.3,
				kit.rand(0.5, 0.9), 0.24, 0.05, s.light if i % 3 else s.accent)
		spore.swirl = kit.rand(-2.5, 2.5)
		spore.center = ground
		spore.hold = 0.5
	kit.debris(kit.leaf, ground + Vector3.UP * 0.4, 3 + stage * 2, 2.4, 0.26, s.core.lightened(0.1), 7.0, 0.7)
	if stage >= 3:
		kit.ring_out(ground, 0.4, radius * 1.35, 0.55, Color(s.accent, 0.8), 0.08, true)
		for i in 6:
			var a := turn + TAU * i / 6.0 + 0.3
			var out := Vector3(cos(a), 0.0, sin(a))
			kit.thorn(ground + out * radius * 0.95, -out * 0.35, 0.34, 0.95, s.dark, 0.65, 0.07)
		kit.twinkles(ground + Vector3.UP * 0.5, 8, radius, s.accent, 0.45, 1.4, 0.7)


## Feuerball platzt: Blitz, Glut, Rauch, Rußfleck.
static func _hit_feuer(kit: FxKit, shot: FxShot) -> void:
	var s := shot.style
	var stage := shot.stage
	var at := shot.end
	var ground := Vector3(at.x, 0.0, at.z)
	kit.pop_light(at, 1.3 + 0.55 * stage, Color(s.light, 0.95), 0.14)
	for i in kit.amount(4 + stage * 2):
		var dir := kit.ground_dir()
		var color := s.core if i % 3 == 0 else (s.light if i % 3 == 1 else s.dark)
		var fire := kit.puff.emit(at + dir * 0.25, dir * kit.rand(1.0, 2.6) + Vector3.UP * kit.rand(0.0, 1.4),
				kit.rand(0.24, 0.38), 0.45 + 0.1 * stage, 0.85 + 0.2 * stage, Color(color, 0.95))
		fire.drag = 4.0
		fire.hold = 0.3
	for i in kit.amount(3 + stage * 2):
		var p := kit.glow.emit(at + kit.ground_dir() * 0.15, kit.ground_dir() * kit.rand(0.4, 1.8) + Vector3.UP * kit.rand(0.2, 1.8),
				kit.rand(0.18, 0.34), 0.7 + 0.2 * stage, 0.1, s.core if i % 2 else s.dark.lerp(s.core, 0.4))
		p.drag = 4.0
	kit.burst(at, 5 + 3 * stage, 4.5 + stage, s.light if stage >= 2 else s.core, 0.13 + 0.02 * stage, 9.0, 0.36)
	kit.burst(at, 2 + stage, 3.0, s.core, 0.18, 8.0, 0.45)
	kit.puffs(at + Vector3.UP * 0.2, 1 + stage, 0.4, Color(0.3, 0.2, 0.22, 0.42), 0.7 + 0.12 * stage, 0.6, 1.1)
	kit.ring_out(ground, 0.2, 0.7 + 0.3 * stage, 0.26, Color(s.core, 0.95))
	kit.stain(ground, 0.9 + 0.3 * stage, 1.1, Color(0.23, 0.1, 0.08, 0.34))
	if stage >= 2:
		kit.twinkles(at, 2 + stage, 0.5, s.accent, 0.45, 1.6, 0.4)
	if stage >= 3:
		# Flammensäule und zweiter Ring.
		for i in kit.amount(7):
			var p := kit.streak.emit(ground + kit.ground_dir() * kit.rand(0.0, 0.45) + Vector3.UP * 0.5, Vector3.UP * kit.rand(2.5, 6.0),
					kit.rand(0.22, 0.4), 0.45, 0.05, s.core.lerp(s.light, kit.rng.randf()), kit.rand(0.0, 0.07))
			p.stretch = 3.4
			p.drag = 4.0
		kit.ring_out(ground, 0.3, 2.1, 0.38, Color(s.light, 0.75), 0.05, true)


## Spritzkrone und Wellenringe.
static func _hit_wasser(kit: FxKit, shot: FxShot) -> void:
	var s := shot.style
	var stage := shot.stage
	var at := shot.end
	var ground := Vector3(at.x, 0.0, at.z)
	kit.pop_light(at, 0.9 + 0.3 * stage, Color(s.light, 0.85))
	for i in kit.amount(7 + 4 * stage):
		var dir := kit.ground_dir()
		var p := kit.orb.emit(at + dir * 0.2, dir * kit.rand(1.2, 2.8) + Vector3.UP * kit.rand(1.6, 3.6) * (0.85 + 0.15 * stage),
				kit.rand(0.35, 0.55), kit.rand(0.2, 0.32) + 0.03 * stage, 0.06, s.light if i % 2 else s.core)
		p.gravity = 12.0
		p.hold = 0.6
	kit.burst(at, 3 + stage, 3.6, s.light, 0.11, 10.0, 0.3)
	var crown := kit.amount(6 + 2 * stage)
	for i in crown:
		var a := TAU * i / crown
		var out := Vector3(cos(a), 0.0, sin(a))
		var jet := kit.band.emit(ground + out * 0.55 + Vector3.UP * 0.35, out * 1.8 + Vector3.UP * kit.rand(2.2, 3.4),
				kit.rand(0.26, 0.36), 0.3 + 0.04 * stage, 0.1, s.core)
		jet.stretch = 3.0
		jet.gravity = 11.0
	kit.stain(ground, 1.1 + 0.35 * stage, 0.9, Color(s.core, 0.34))
	for i in stage + 1:
		kit.ring_out(ground, 0.15, 0.75 + 0.3 * stage, 0.42, Color(s.light if i % 2 == 0 else s.core, 0.85), 0.09 * i, i > 0)
	kit.puffs(at, 2 + stage, 0.45, Color(s.light, 0.3), 0.7, 0.45, 0.4)
	if stage >= 3:
		# Fontäne aus der Quelle.
		for i in kit.amount(6):
			var p := kit.streak.emit(ground + kit.ground_dir() * kit.rand(0.0, 0.3) + Vector3.UP * 0.3, Vector3.UP * kit.rand(3.0, 6.5),
					kit.rand(0.3, 0.45), 0.24, 0.1, s.light)
			p.stretch = 4.0
			p.gravity = 13.0
		kit.twinkles(at, 7, 0.9, s.accent, 0.45, 1.2, 0.6)


## Aufprall des Brockens: Staubring, Splitter, Steinzacken.
static func _hit_stein(kit: FxKit, shot: FxShot) -> void:
	var s := shot.style
	var stage := shot.stage
	var ground := Vector3(shot.end.x, 0.0, shot.end.z)
	var radius := maxf(shot.splash, 1.0)
	kit.pop_light(shot.end, 1.1 + 0.3 * stage, Color(s.light, 0.75))
	dust_ring(kit, ground, radius * (1.0 + 0.1 * stage), 10 + 3 * stage, Color(0.87, 0.78, 0.62, 0.72), 0.0)
	kit.ring_out(ground, 0.3, radius * 1.1, 0.34, Color(s.light, 0.85))
	kit.stain(ground, radius * 1.3, 1.2, Color(0.25, 0.19, 0.24, 0.32))
	kit.debris(kit.rock, ground + Vector3.UP * 0.35, 4 + 3 * stage, 2.6, 0.22 + 0.03 * stage, s.core, 13.0, 0.75)
	if stage >= 2:
		var spikes := 2 * stage + 1
		var turn := kit.rand(0.0, TAU)
		var color := s.dark if stage < 3 else s.accent
		for i in spikes:
			var a := turn + TAU * i / spikes
			var out := Vector3(cos(a), 0.0, sin(a))
			kit.thorn(ground + out * radius * 0.6, out * 0.4, 0.26 + 0.05 * stage, 0.4 + 0.22 * stage, color, 0.65, 0.03)
	if stage >= 3:
		dust_ring(kit, ground, radius * 1.55, 12, Color(0.93, 0.87, 0.76, 0.55), 0.1)
		kit.ring_out(ground, 0.4, radius * 1.7, 0.45, Color(s.accent, 0.85), 0.08, true)
		kit.twinkles(ground + Vector3.UP * 0.4, 7, radius * 0.8, s.accent, 0.45, 1.5, 0.55)


static func dust_ring(kit: FxKit, ground: Vector3, radius: float, count: int, color: Color, delay: float) -> void:
	var n := kit.amount(count)
	for i in n:
		var a := TAU * i / n + kit.rand(-0.15, 0.15)
		var out := Vector3(cos(a), 0.0, sin(a))
		var p := kit.puff.emit(ground + out * radius * 0.25 + Vector3.UP * 0.22, out * radius * 2.9 + Vector3.UP * kit.rand(0.0, 0.5),
				kit.rand(0.38, 0.55), 0.45, kit.rand(0.7, 0.95), color, delay)
		p.drag = 4.0
		p.roll = kit.rand(-0.6, 0.6)
		p.hold = 0.3


## Sternenblitz mit schwebenden Blütenblättern.
static func _hit_licht(kit: FxKit, shot: FxShot) -> void:
	var s := shot.style
	var stage := shot.stage
	var at := shot.end
	var ground := Vector3(at.x, 0.0, at.z)
	kit.pop_light(at, 1.0 + 0.4 * stage, Color(s.light, 0.9))
	var star := kit.spark.emit(at, Vector3.ZERO, 0.28, 1.2 + 0.55 * stage, 0.3, s.light)
	star.spin = 3.0
	var glow := kit.spark.emit(at, Vector3.ZERO, 0.34, 1.7 + 0.7 * stage, 0.4, Color(s.core, 0.8))
	glow.roll = PI * 0.25
	glow.spin = -2.0
	kit.ring_out(ground, 0.2, 0.8 + 0.3 * stage, 0.4, Color(s.core, 0.85))
	kit.twinkles(at, 4 + 3 * stage, 0.6, s.accent, 0.36, 1.3, 0.6)
	kit.debris(kit.leaf, at, 2 + stage * 2, 1.6, 0.24, s.core.lightened(0.15), 3.0, 0.8)
	if stage >= 3:
		# Lichtsäule.
		kit.streak.emit(ground + Vector3.UP * 1.7, Vector3.ZERO, 0.34, 0.95, 0.15, Color(s.light, 0.8)).stretch = 3.6
		kit.ring_out(ground, 0.5, 2.0, 0.5, Color(s.accent, 0.85), 0.07, true)


## Kettenblitz: jedes Bild neu gezackt, von Ziel zu Ziel.
static func lightning(kit: FxKit, shot: FxShot) -> void:
	var s := shot.style
	var fade := 1.0 - clampf(shot.age / shot.linger, 0.0, 1.0)
	var alpha := clampf(fade * 2.2, 0.0, 1.0)
	if shot.monster != null and shot.monster.id == "segling":
		FxHeroShots.wind(kit, shot, alpha)
		return
	# Zackenmuster hält rund 45 ms, dann springt es um.
	var pattern := (0 if kit.calm else int(shot.age / 0.045) * 31) + int(shot.seed_value * 100.0)
	var from := shot.origin
	var volley := shot.monster != null and int(shot.monster.stats.get("volley", 0)) > 0
	for i in shot.victims.size():
		var e := shot.victims[i]
		var to := _body(e)
		var start := shot.origin if volley else from
		var width := (0.11 + 0.035 * shot.stage) * (1.0 if i == 0 or volley else 0.8)
		_bolt(kit, start, to, pattern + i * 7, width, s, alpha)
		if shot.stage >= 3:
			_bolt(kit, start, to, pattern + i * 7 + 3, width * 0.55, s, alpha * 0.85)
		kit.glow.put(to, 0.8 + 0.25 * shot.stage, Color(s.dark, 0.6 * alpha))
		kit.spark.put(to, (0.9 + 0.3 * shot.stage) * fade + 0.3, Color(s.light, alpha), pattern * 1.3)
		from = to
	kit.spark.put(shot.origin, (0.7 + 0.25 * shot.stage) * fade, Color(s.light, alpha), -pattern * 0.7)


static func lightning_start(kit: FxKit, shot: FxShot) -> void:
	var s := shot.style
	for i in shot.victims.size():
		var at := _body(shot.victims[i])
		var ground := Vector3(at.x, 0.0, at.z)
		kit.pop_light(at, 1.0 + 0.25 * shot.stage, Color(s.light, 0.75), 0.1)
		kit.burst(at, 2 + shot.stage, 4.0, s.core if i % 2 == 0 else s.light, 0.1, 8.0, 0.28)
		kit.stain(ground, 0.8, 0.5, Color(s.dark, 0.3))
		if shot.stage >= 2:
			kit.ring_out(ground, 0.15, 0.6 + 0.2 * shot.stage, 0.25, Color(s.core, 0.85), 0.0, shot.stage < 3)
		if shot.stage >= 3:
			kit.twinkles(at, 2, 0.4, s.accent, 0.4, 1.0, 0.4)


static func _body(e: EnemyUnit) -> Vector3:
	return Vector3(e.pos.x, FxSizes.enemy(e.id).x, e.pos.y)


static func _bolt(kit: FxKit, from: Vector3, to: Vector3, pattern: int, width: float, s: FxStyle, alpha: float) -> void:
	var along := to - from
	var length := along.length()
	if length < 0.05:
		return
	var side := along.cross(Vector3.UP)
	side = side.normalized() if side.length_squared() > 0.001 else Vector3.RIGHT
	var up := side.cross(along).normalized()
	var steps := clampi(int(length / 0.45) + 1, 2, 8)
	var prev := from
	for i in range(1, steps + 1):
		var k := float(i) / steps
		var next := from + along * k
		if i < steps:
			var h := hash(pattern * 131 + i)
			next += side * (((h % 1000) / 500.0 - 1.0) * 0.32) + up * ((((h / 1000) % 1000) / 500.0 - 1.0) * 0.24)
		# Kurz verlängert, damit die Glieder ohne Lücke aneinanderliegen.
		var over := (next - prev).normalized() * width * 0.7
		kit.band.put_streak(prev - over, next + over, width * 3.4, Color(s.dark, 0.75 * alpha))
		kit.band.put_streak(prev - over, next + over, width * 2.0, Color(s.core, alpha))
		kit.streak.put_streak(prev - over, next + over, width * 0.6, Color(1, 1, 1, alpha))
		if i < steps and (hash(pattern + i * 17) % 7) == 0:
			var fork := next + side * (0.55 if i % 2 == 0 else -0.55) + up * 0.25
			kit.streak.put_streak(next, fork, width * 1.1, Color(s.light, 0.8 * alpha))
		prev = next
