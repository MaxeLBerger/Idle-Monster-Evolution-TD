class_name FxMoments
extends RefCounted
## Aufstellen, Stärken, Zurückrufen, Verpuffen, Quelle, Wellen und die dauerhaften Zeichen
## (Aura, Verlangsamung).

const GOLD := Color("ffd76a")
const MIST := Color("8f86b8")
const SPRING := Color("9ff0e4")


## Höhe der Schnauze je Entwicklungsstufe.
static func mouth(stage: int) -> float:
	return 0.55 + 0.25 * clampi(stage, 1, 3)


static func placed(kit: FxKit, m: MonsterUnit) -> void:
	var s := FxStyle.of_monster(m)
	var ground := Vector3(m.pos.x, 0.0, m.pos.y)
	kit.pop_light(ground + Vector3.UP * 0.7, 2.0 + 0.4 * m.stage, Color(s.light, 0.8), 0.22)
	FxAttacks.dust_ring(kit, ground, 1.2, 12, Color(0.93, 0.86, 0.68, 0.7), 0.0)
	kit.ring_out(ground, 0.3, 1.5 + 0.2 * m.stage, 0.45, Color(s.core, 0.95))
	kit.ring_out(ground, 0.3, 2.2 + 0.2 * m.stage, 0.55, Color(s.light, 0.6), 0.08, true)
	# Lichtsäule, aus der das Monster tritt.
	kit.streak.emit(ground + Vector3.UP * 1.5, Vector3.ZERO, 0.42, 1.2, 0.2, Color(s.light, 0.7)).stretch = 2.8
	kit.twinkles(ground + Vector3.UP * 0.4, 6 + 4 * m.stage, 0.9, s.accent, 0.42, 1.8, 0.7)
	kit.debris(kit.leaf, ground + Vector3.UP * 0.2, 6, 2.2, 0.24, s.core.lightened(0.1), 7.0, 0.7)
	if m.stage >= 3:
		kit.ring_out(ground, 0.5, 3.2, 0.7, Color(GOLD, 0.8), 0.16, true)


static func upgraded(kit: FxKit, m: MonsterUnit) -> void:
	var s := FxStyle.of_monster(m)
	var ground := Vector3(m.pos.x, 0.0, m.pos.y)
	kit.pop_light(ground + Vector3.UP * mouth(m.stage), 1.8 + 0.3 * m.boost, Color(GOLD, 0.8), 0.2)
	kit.ring_out(ground, 1.6, 0.6, 0.35, Color(GOLD, 0.9))
	kit.ring_out(ground, 0.5, 1.6 + 0.35 * m.boost, 0.55, Color(s.light, 0.85), 0.25, true)
	# Aufsteigende Spirale.
	var n := kit.amount(10 + 5 * m.boost)
	for i in n:
		var a := TAU * i / 7.0
		var at := ground + Vector3(cos(a), 0.0, sin(a)) * 0.9 + Vector3.UP * 0.1
		var p := kit.spark.emit(at, Vector3.UP * 2.1, 0.65, 0.46, 0.14, GOLD if i % 2 == 0 else s.light, i * 0.022)
		p.center = ground
		p.swirl = 5.5
		p.hold = 0.6
	# So viele große Sterne wie die neue Stärke.
	for i in m.boost:
		var at := ground + Vector3((i - (m.boost - 1) * 0.5) * 0.55, mouth(m.stage) + 0.75, 0.0)
		var star := kit.spark.emit(at, Vector3.UP * 0.35, 0.9, 0.15, 0.75, GOLD, 0.2 + i * 0.09)
		star.hold = 0.65
		kit.orb.emit(at, Vector3.UP * 0.35, 0.8, 0.12, 0.26, GOLD, 0.2 + i * 0.09).hold = 0.65


static func recalled(kit: FxKit, m: MonsterUnit) -> void:
	var s := FxStyle.of_monster(m)
	var ground := Vector3(m.pos.x, 0.0, m.pos.y)
	var heart := ground + Vector3.UP * 0.7
	kit.ring_out(ground, 1.8, 0.2, 0.34, Color(s.light, 0.9))
	for i in kit.amount(16):
		var dir := kit.ground_dir()
		var from := heart + dir * kit.rand(0.9, 1.4) + Vector3.UP * kit.rand(-0.4, 0.4)
		var p := kit.glow.emit(from, (heart - from) / 0.28, 0.28, 0.42, 0.1, s.light, kit.rand(0.0, 0.06))
		p.hold = 0.7
	var column := kit.streak.emit(heart + Vector3.UP * 0.6, Vector3.UP * 7.0, 0.36, 0.8, 0.15, Color(s.light, 0.85), 0.2)
	column.stretch = 3.0
	kit.puffs(heart, 6, 0.8, Color(1.0, 0.97, 0.9, 0.55), 0.8, 0.45, 0.5)
	kit.twinkles(heart, 7, 0.6, s.accent, 0.38, 2.4, 0.6)


static func spawned(kit: FxKit, at: Vector3, size: float, color: Color) -> void:
	kit.puffs(at + Vector3.UP * size, 3, size, Color(color.lightened(0.35), 0.5), size * 1.8, 0.45, 0.3)


## Verpuffen eines Nebelwesens.
static func vanished(kit: FxKit, at: Vector3, size: float, color: Color, boss: bool) -> void:
	var ground := Vector3(at.x, 0.0, at.z)
	var pale := color.lightened(0.45)
	kit.pop_light(at, size * 3.4, Color(pale.lightened(0.4), 0.65), 0.16)
	var n := kit.amount(5 + int(size * 6.0))
	for i in n:
		var dir := kit.ground_dir()
		var p := kit.puff.emit(at + dir * size * 0.3, dir * kit.rand(0.8, 2.2) * (0.6 + size) + Vector3.UP * kit.rand(0.2, 1.6),
				kit.rand(0.38, 0.65), size * kit.rand(1.0, 1.5), size * kit.rand(1.7, 2.4),
				Color(pale if i % 3 else color.lightened(0.2), 0.82))
		p.drag = 4.0
		p.roll = kit.rand(-1.0, 1.0)
		p.spin = kit.rand(-1.5, 1.5)
		p.hold = 0.25
	kit.ring_out(ground, size * 0.5, size * 2.6, 0.32, Color(pale, 0.55), 0.0, true)
	kit.twinkles(at, 3, size, pale.lightened(0.4), 0.3, 1.4, 0.55)
	# Die Augen lösen sich zuletzt.
	for side: float in [-0.35, 0.35]:
		var eye := kit.glow.emit(at + Vector3(side * size, size * 0.2, size * 0.5), Vector3.UP * 1.1, 0.5, 0.22 + size * 0.2, 0.05, Color("f2fbff"))
		eye.hold = 0.5
	if boss:
		for wave in 3:
			kit.ring_out(ground, 0.5, 4.0 + wave * 1.6, 0.8, Color(pale, 0.75), 0.18 * wave, wave > 0)
		for i in kit.amount(26):
			var dir := kit.ground_dir()
			var p := kit.puff.emit(at + dir * kit.rand(0.0, size), dir * kit.rand(2.0, 5.0) + Vector3.UP * kit.rand(0.0, 2.5),
					kit.rand(0.7, 1.3), size * 0.9, size * 1.8, Color(pale, 0.75), kit.rand(0.0, 0.25))
			p.drag = 2.5
			p.hold = 0.3
		kit.twinkles(at + Vector3.UP, 24, size * 2.0, GOLD, 0.6, 2.6, 1.1)
		kit.pop_light(at, size * 7.0, Color(1.0, 0.95, 0.85, 0.7), 0.35)


## Ein Gegner hat die Quelle erreicht.
static func spring_hit(kit: FxKit, spring: Vector3, weight: int) -> void:
	var heavy := 1.0 + minf(weight, 10) * 0.12
	kit.pop_light(spring + Vector3.UP * 0.8, 3.0 * heavy, Color(SPRING, 0.85), 0.22)
	kit.ring_out(spring, 0.3, 3.0 * heavy, 0.5, Color(SPRING, 0.95))
	kit.ring_out(spring, 0.3, 4.5 * heavy, 0.65, Color(1.0, 0.36, 0.55, 0.85), 0.07, true)
	for i in kit.amount(int(14 * heavy)):
		var dir := kit.ground_dir()
		var p := kit.orb.emit(spring + Vector3.UP * 0.4 + dir * 0.2, dir * kit.rand(1.0, 3.0) + Vector3.UP * kit.rand(2.5, 5.5),
				kit.rand(0.4, 0.7), kit.rand(0.24, 0.42), 0.08, SPRING if i % 2 == 0 else Color("e6fffb"))
		p.gravity = 11.0
		p.hold = 0.6
	kit.puffs(spring + Vector3.UP * 0.6, int(6 * heavy), 1.4, Color(0.5, 0.42, 0.72, 0.65), 1.5, 0.75, 0.7)


static func wave_start(kit: FxKit, map: MapData, calm: bool) -> void:
	var gate := Vector3(map.waypoints[0].x, 0.0, map.waypoints[0].y)
	kit.ring_out(gate, 0.3, 2.6, 0.7, Color(0.7, 0.62, 1.0, 0.85))
	kit.puffs(gate + Vector3.UP * 0.6, 12, 1.6, Color(0.66, 0.66, 0.86, 0.6), 1.5, 1.1, 0.7)
	kit.pop_light(gate + Vector3.UP, 3.5, Color(0.68, 0.6, 1.0, 0.45 if calm else 0.75), 0.35)
	# Lichtpunkte laufen den Weg entlang und zeigen, woher der Nebel wohin zieht.
	var length := map.length()
	var d := 0.6
	var i := 0
	while d < length:
		var at := map.position_at(d)
		var delay := d / 34.0
		var p := kit.puff.emit(Vector3(at.x, 0.2, at.y), Vector3.UP * 0.5, 0.6, 0.5, 1.2, Color(0.6, 0.52, 0.86, 0.7), delay)
		p.hold = 0.3
		kit.glow.emit(Vector3(at.x, 0.35, at.y), Vector3.ZERO, 0.45, 0.3, 0.9, Color(0.72, 0.6, 1.0, 0.8), delay).hold = 0.3
		if i % 3 == 0:
			kit.ring_out(Vector3(at.x, 0.0, at.y), 0.15, 0.75, 0.5, Color(0.7, 0.6, 1.0, 0.75), delay)
		d += 1.1
		i += 1


static func wave_won(kit: FxKit, spring: Vector3, monsters: Array, calm: bool) -> void:
	kit.ring_out(spring, 0.5, 5.0, 0.9, Color(SPRING, 0.8), 0.0, true)
	kit.ring_out(spring, 0.5, 8.0, 1.2, Color(GOLD, 0.7), 0.15, true)
	kit.twinkles(spring + Vector3.UP * 0.8, 18, 1.6, GOLD, 0.95, 2.4, 1.1)
	for m: MonsterUnit in monsters:
		var s := FxStyle.of_monster(m)
		var head := Vector3(m.pos.x, mouth(m.stage), m.pos.y)
		for i in kit.amount(6 if calm else 12):
			var dir := kit.ground_dir()
			var p := kit.spark.emit(head, dir * kit.rand(0.5, 1.8) + Vector3.UP * kit.rand(3.0, 5.5), kit.rand(0.7, 1.1),
					kit.rand(0.55, 0.85), 0.12, GOLD if i % 2 == 0 else s.light, kit.rand(0.0, 0.3))
			p.gravity = 7.0
			p.spin = kit.rand(-4.0, 4.0)
			p.hold = 0.55
		kit.ring_out(Vector3(m.pos.x, 0.0, m.pos.y), 0.3, 1.4, 0.6, Color(GOLD, 0.75), 0.1)
		kit.debris(kit.leaf, head, 4 if calm else 9, 2.4, 0.24, s.core.lightened(0.2), 4.0, 1.3)


## Der Nebel verschlingt die Quelle.
static func defeat(kit: FxKit, spring: Vector3) -> void:
	for i in 70:
		var dir := kit.ground_dir()
		var from := spring + dir * kit.rand(1.5, 5.5) + Vector3.UP * kit.rand(0.3, 1.4)
		var mist := Color(0.66, 0.66, 0.86, 0.42) if i % 3 else Color(0.48, 0.42, 0.7, 0.45)
		var p := kit.puff.emit(from, (spring - from) * kit.rand(0.35, 0.6), kit.rand(1.6, 2.6), kit.rand(1.2, 2.0), kit.rand(2.8, 4.2),
				mist, kit.rand(0.0, 0.9))
		p.drag = 0.8
		p.spin = kit.rand(-0.6, 0.6)
		p.hold = 0.55
	for i in 4:
		kit.ring_out(spring, 5.5, 0.4, 0.9, Color(0.66, 0.45, 1.0, 0.8), i * 0.32, i % 2 == 1)
	kit.stain(spring, 6.0, 3.0, Color(0.16, 0.1, 0.3, 0.45), 0.3)
	# Die letzten Lichter der Quelle steigen auf.
	for i in 22:
		var p := kit.glow.emit(spring + kit.ground_dir() * kit.rand(0.0, 1.0), Vector3.UP * kit.rand(0.8, 2.2), kit.rand(1.4, 2.4),
				kit.rand(0.25, 0.45), 0.05, SPRING, kit.rand(0.1, 1.0))
		p.swirl = kit.rand(-2.0, 2.0)
		p.center = spring


## Dauerhafter Lichtschein um ein Monster mit Aura, plus Glanz über den Gestärkten.
static func aura(kit: FxKit, m: MonsterUnit, monsters: Array, time: float, calm: bool) -> void:
	var s := FxStyle.of_monster(m)
	var radius := float(m.stats.get("range", 3.0))
	var ground := Vector3(m.pos.x, 0.0, m.pos.y)
	var breath := 0.5 if calm else 0.5 + 0.5 * sin(time * 2.2)
	kit.wave.put(ground + Vector3.UP * 0.08, radius, Color(s.core, 0.18 + 0.08 * breath), time * 0.3)
	kit.ring.put(ground + Vector3.UP * 0.075, 1.15 + 0.12 * breath, Color(s.light, 0.4))
	kit.decal.put(ground + Vector3.UP * 0.055, radius * 1.9, Color(s.light, 0.05 + 0.03 * breath))
	var motes := 2 + m.stage * 2
	for i in motes:
		var a := time * 0.55 + TAU * i / motes
		var lift := 0.45 + 0.3 * sin(time * 1.7 + i * 2.1)
		var at := ground + Vector3(cos(a) * radius * 0.93, lift, sin(a) * radius * 0.93)
		kit.spark.put(at, 0.3 + 0.08 * m.stage, Color(s.light, 0.85), time + i)
		kit.glow.put(at, 0.4, Color(s.core, 0.5))
	for other: MonsterUnit in monsters:
		if other != m and m.pos.distance_to(other.pos) <= radius:
			var bob := 0.0 if calm else sin(time * 3.0 + other.slot) * 0.08
			var at := Vector3(other.pos.x, mouth(other.stage) + 0.95 + bob, other.pos.y)
			kit.spark.put(at, 0.42, Color(s.accent, 0.95), time * 1.4)
			kit.glow.put(at, 0.7, Color(s.core, 0.45))


## Wasserschimmer um verlangsamte Gegner.
static func slowed(kit: FxKit, e: EnemyUnit, size: float, time: float) -> void:
	var fade := clampf(e.slow_left * 2.0, 0.0, 1.0)
	var s := FxStyle.of("wasser")
	var ground := Vector3(e.pos.x, 0.0, e.pos.y)
	var phase := fmod(float(e.get_instance_id() % 997), TAU)
	kit.ring.put(ground + Vector3.UP * 0.085, size * 1.7 + sin(time * 5.0 + phase) * 0.06, Color(s.light, 0.8 * fade))
	kit.orb.put(ground + Vector3.UP * size, size * 2.5, Color(s.core, 0.26 * fade))
	for i in 3:
		var a := time * 3.2 + phase + TAU * i / 3.0
		var at := ground + Vector3(cos(a) * size * 1.25, size * (0.7 + 0.6 * sin(a * 2.0 + i)), sin(a) * size * 1.25)
		kit.spark.put(at, 0.3, Color(s.light, 0.9 * fade), a)
