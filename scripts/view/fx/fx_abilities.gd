class_name FxAbilities
extends RefCounted
## Die zwölf Fähigkeiten: die Höhepunkte des Kampfs. Alles wird beim Auslösen mit
## Verzögerungen angelegt; Zahlen und Tautropfen warten bis zum Einschlag (IMPACT).

## Sekunden bei Tempo 1, bis die Wirkung trifft.
const IMPACT: Dictionary = {
	"wurzelgriff": 0.18, "dornenwald": 0.22, "glutstoss": 0.22, "sonnenheulen": 0.26,
	"flutwelle": 0.24, "springflut": 0.28, "wirbelwind": 0.2, "wolkenbruch": 0.26,
	"beben": 0.18, "bergsturz": 0.34, "sporenwolke": 0.22, "schlummerhain": 0.28,
	"mondstrahl": 0.14, "sternenschauer": 0.24, "blitzschlag": 0.06, "donnerchor": 0.14,
	"quellstrudel": 0.22, "gezeitenbruch": 0.28, "prismenstoss": 0.18, "kristallgewitter": 0.3,
	"pollenschauer": 0.3, "sternenbluete": 0.34, "flammenschwinge": 0.2, "phoenixglanz": 0.28,
	"rankenfalle": 0.2, "urwaldbann": 0.24, "eishauch": 0.2, "gletscherbruch": 0.28,
	"mondblick": 0.14, "sternenwacht": 0.2, "harzguss": 0.22, "bernsteinschatz": 0.3,
	"sturzflug": 0.12, "himmelszorn": 0.22, "schmelzglut": 0.2, "sonnenaufgang": 0.26,
}
## Kamerawackeln beim Einschlag.
const SHAKE: Dictionary = {
	"dornenwald": 0.25, "glutstoss": 0.4, "sonnenheulen": 0.3, "springflut": 0.35,
	"wolkenbruch": 0.4, "beben": 0.6, "bergsturz": 0.85, "schlummerhain": 0.25,
	"mondstrahl": 0.25, "sternenschauer": 0.4, "blitzschlag": 0.35, "donnerchor": 0.45,
	"quellstrudel": 0.25, "gezeitenbruch": 0.45, "prismenstoss": 0.45, "kristallgewitter": 0.7,
	"flammenschwinge": 0.35, "phoenixglanz": 0.5,
	"urwaldbann": 0.3, "gletscherbruch": 0.55, "sternenwacht": 0.35,
	"bernsteinschatz": 0.6, "sturzflug": 0.35, "himmelszorn": 0.5, "schmelzglut": 0.45, "sonnenaufgang": 0.55,
}
const GOLD := Color("ffd76a")
const VINE := Color("4f8a2a")
## Holz der Ranken; reines Grün verschwindet im Gras.
const BARK := Color("7a4320")
const BARK_DARK := Color("4a2712")
## Gestein für den Bergsturz; die Elementfarbe allein wirkt lila.
const ROCKS: Array[Color] = [Color("8b7d72"), Color("a5917a"), Color("6f6468")]


## at: Mittelpunkt auf dem Feld, targets: EnemyUnits, bei Segen MonsterUnits.
static func cast(kit: FxKit, ability: String, m: MonsterUnit, at: Vector2, targets: Array) -> void:
	var s := FxStyle.of_monster(m)
	var size := FxSizes.monster(m.id, m.stage)
	var home := Vector3(m.pos.x, 0.0, m.pos.y)
	var center := Vector3(at.x, 0.0, at.y)
	var reach := float(m.stats["range"])
	_flourish(kit, home, size, s)
	match ability:
		"wurzelgriff":
			_roots(kit, center, targets, float(AbilityCatalog.ALL[ability]["radius"]), s, false)
		"dornenwald":
			_roots(kit, center, targets, float(AbilityCatalog.ALL[ability]["radius"]), s, true)
		"glutstoss":
			_glow_strike(kit, home + Vector3.UP * size.x, targets, center, s)
		"sonnenheulen":
			_howl(kit, home, size, reach, targets, s)
		"flutwelle":
			_flood(kit, home, reach, targets, s, false)
		"springflut":
			_flood(kit, home, reach, targets, s, true)
		"beben":
			_quake(kit, home, reach, s)
		"bergsturz":
			_rockfall(kit, home, reach, targets, s)
		"blitzschlag":
			_sky_bolts(kit, home + Vector3.UP * size.y, targets, s)
		"donnerchor":
			_thunder_choir(kit, home + Vector3.UP * size.y, reach, targets, s)
		"pollenschauer":
			_pollen(kit, home, reach, targets, s)
		"sternenbluete":
			_star_bloom(kit, home, size, reach, targets, s)
		"wirbelwind":
			_vortex(kit, center, targets, float(AbilityCatalog.ALL[ability]["radius"]), s, false)
		"wolkenbruch":
			_vortex(kit, center, targets, float(AbilityCatalog.ALL[ability]["radius"]), s, true)
		"sporenwolke":
			_spores(kit, center, targets, float(AbilityCatalog.ALL[ability]["radius"]), s, false)
		"schlummerhain":
			_spores(kit, center, targets, float(AbilityCatalog.ALL[ability]["radius"]), s, true)
		"mondstrahl":
			_moon_shower(kit, home + Vector3.UP * size.y, targets, s, false)
		"sternenschauer":
			_moon_shower(kit, home + Vector3.UP * size.y, targets, s, true)
		"quellstrudel":
			_whirlpool(kit, center, targets, float(AbilityCatalog.ALL[ability]["radius"]), s)
		"gezeitenbruch":
			_flood(kit, home, reach, targets, s, true)
		"prismenstoss":
			_prism_burst(kit, home, reach, targets, s, false)
		"kristallgewitter":
			_prism_burst(kit, home, reach, targets, s, true)
		"flammenschwinge":
			_phoenix_wing(kit, home + Vector3.UP * size.x, center, targets, float(AbilityCatalog.ALL[ability]["radius"]), s)
		"phoenixglanz":
			_howl(kit, home, size, reach, targets, s)
		"rankenfalle":
			_roots(kit, center, targets, float(AbilityCatalog.ALL[ability]["radius"]), s, false)
		"urwaldbann":
			_roots(kit, center, targets, float(AbilityCatalog.ALL[ability]["radius"]), s, true)
		"eishauch":
			_vortex(kit, center, targets, float(AbilityCatalog.ALL[ability]["radius"]), s, false)
		"gletscherbruch":
			_prism_burst(kit, home, reach, targets, s, true)
		"mondblick":
			_moon_shower(kit, home + Vector3.UP * size.y, targets, s, false)
		"sternenwacht":
			_thunder_choir(kit, home + Vector3.UP * size.y, reach, targets, s)
		"harzguss":
			_spores(kit, center, targets, float(AbilityCatalog.ALL[ability]["radius"]), s, false)
		"bernsteinschatz":
			_rockfall(kit, home, reach, targets, s)
		"sturzflug":
			_sky_bolts(kit, home + Vector3.UP * size.y, targets, s)
		"himmelszorn":
			_moon_shower(kit, home + Vector3.UP * size.y, targets, s, true)
		"schmelzglut":
			_glow_strike(kit, home + Vector3.UP * size.x, targets, center, s)
		"sonnenaufgang":
			_moon_shower(kit, home + Vector3.UP * size.y, targets, s, true)
		_:
			# Unbekannte Fähigkeit: Welle in Elementfarbe bis zur Reichweite.
			kit.ring_out(home, 0.4, reach, 0.6, Color(s.core, 0.9))
			kit.twinkles(center + Vector3.UP * 0.6, 14, 1.4, s.light, 0.6, 1.8, 0.8)


## Jede Fähigkeit beginnt gleich: man sieht, wer sie wirkt.
static func _flourish(kit: FxKit, home: Vector3, size: Vector3, s: FxStyle) -> void:
	kit.pop_light(home + Vector3.UP * size.x, 3.2, Color(s.light, 0.8), 0.24)
	kit.ring_out(home, 2.4, 0.5, 0.26, Color(s.light, 0.95))
	kit.ring_out(home, 0.5, 2.3, 0.45, Color(s.core, 0.9), 0.1, true)
	var column := kit.streak.emit(home + Vector3.UP * (size.y + 0.9), Vector3.UP * 2.0, 0.4, 0.85, 0.2, Color(s.light, 0.85))
	column.stretch = 4.0
	for i in kit.amount(12):
		var a := TAU * i / 12.0
		var p := kit.spark.emit(home + Vector3(cos(a), 0.15, sin(a)) * size.z * 1.6, Vector3.UP * kit.rand(2.0, 3.6),
				kit.rand(0.45, 0.7), 0.55, 0.1, s.light if i % 2 else GOLD, i * 0.012)
		p.swirl = 4.0
		p.center = home
		p.hold = 0.5


## Ein Lichtstrahl von a nach b, der an Ort und Stelle verblasst.
static func _beam(batch: FxBatch, a: Vector3, b: Vector3, width: float, color: Color, life: float, delay: float = 0.0) -> void:
	var along := b - a
	var length := along.length()
	if length < 0.01:
		return
	var p := batch.emit((a + b) * 0.5, Vector3.ZERO, life, width, width, color, delay)
	p.axis = along / length
	p.stretch = length / width
	p.hold = 0.3


## Gezackter Blitz, der dreimal umspringt.
static func _sky_bolt(kit: FxKit, from: Vector3, to: Vector3, width: float, s: FxStyle, delay: float) -> void:
	var along := to - from
	var side := along.cross(Vector3.BACK)
	side = side.normalized() if side.length_squared() > 0.001 else Vector3.RIGHT
	var steps := clampi(int(along.length() / 0.8) + 2, 3, 8)
	for flicker in (1 if kit.calm else 3):
		var prev := from
		for i in range(1, steps + 1):
			var next := from + along * (float(i) / steps)
			if i < steps:
				next += side * kit.rand(-0.55, 0.55) + Vector3(0, 0, kit.rand(-0.3, 0.3))
			var over := (next - prev).normalized() * width * 0.6
			var wait := delay + flicker * 0.07
			var life := 0.3 if kit.calm else 0.11
			_beam(kit.band, prev - over, next + over, width * 3.0, Color(s.dark, 0.8), life, wait)
			_beam(kit.band, prev - over, next + over, width * 2.2, s.core, life, wait)
			_beam(kit.streak, prev - over, next + over, width * 0.45, s.light, life, wait)
			prev = next


static func _roots(kit: FxKit, center: Vector3, targets: Array, radius: float, s: FxStyle, forest: bool) -> void:
	kit.stain(center, radius * 2.2, 2.6 if forest else 1.6, Color(0.17, 0.3, 0.08, 0.42))
	kit.ring_out(center, 0.2, radius, 0.4, Color(s.light, 0.95))
	kit.ring_out(center, 0.2, radius * 1.15, 0.55, Color(s.core, 0.9), 0.08, true)
	# Ranken rund um jeden Gepackten, zur Mitte gebogen.
	for e: EnemyUnit in targets:
		var size := FxSizes.enemy(e.id)
		var foot := Vector3(e.pos.x, 0.0, e.pos.y)
		var turn := kit.rand(0.0, TAU)
		for i in kit.amount(4):
			var a := turn + TAU * i / 4.0
			var out := Vector3(cos(a), 0.0, sin(a))
			var tip := kit.thorn(foot + out * (size.z + 0.3), -out * 0.45, 0.4, size.y * 1.05, BARK, 0.95, 0.08 + 0.03 * i)
			kit.thorn(foot + out * (size.z + 0.3) + (tip - foot - out * (size.z + 0.3)) * 0.8, -out * 1.6, 0.22, size.z * 1.4, s.core.lightened(0.15), 0.85, 0.16 + 0.03 * i)
		kit.debris(kit.leaf, foot + Vector3.UP * 0.4, 4, 2.4, 0.3, s.core.lightened(0.15), 6.0, 0.9)
	# Dickicht über der Fläche, von innen nach außen.
	var thorns := kit.amount(38 if forest else 12)
	for i in thorns:
		var far := sqrt((i + 0.5) / thorns)
		var a := i * 2.39996
		var out := Vector3(cos(a), 0.0, sin(a))
		var at := center + out * radius * far
		var length := kit.rand(0.55, 1.0) * (1.5 if forest else 0.9)
		var color := BARK.lerp(BARK_DARK, kit.rng.randf()) if i % 3 != 1 else VINE.lerp(s.core, kit.rng.randf() * 0.6)
		var tip := kit.thorn(at, out * kit.rand(-0.45, 0.45), 0.28 + (0.14 if forest else 0.0), length, color,
				(2.0 if forest else 0.9) * kit.rand(0.85, 1.1), far * 0.18)
		if forest and i % 3 == 0:
			var bloom := kit.spark.emit(tip, Vector3.UP * 0.12, 1.3, 0.55, 0.35, s.accent, far * 0.18 + 0.15)
			bloom.hold = 0.7
			kit.orb.emit(tip, Vector3.UP * 0.12, 1.3, 0.2, 0.16, Color("ff9ec4"), far * 0.18 + 0.15).hold = 0.7
	kit.puffs(center + Vector3.UP * 0.5, 14 if forest else 6, radius, Color(s.light, 0.34), 1.3 if forest else 0.9, 1.1, 0.6)
	for i in kit.amount(30 if forest else 14):
		var spore := kit.glow.emit(center + kit.ground_dir() * kit.rand(0.0, radius) + Vector3.UP * kit.rand(0.2, 0.9),
				Vector3.UP * kit.rand(0.4, 1.4), kit.rand(0.7, 1.4), 0.3, 0.05, s.light if i % 3 else s.accent, kit.rand(0.05, 0.3))
		spore.swirl = kit.rand(-2.0, 2.0)
		spore.center = center


## Ein einziger gewaltiger Feuerkomet.
static func _glow_strike(kit: FxKit, mouth: Vector3, targets: Array, center: Vector3, s: FxStyle) -> void:
	var size := Vector3(0.6, 1.0, 0.5)
	if not targets.is_empty():
		size = FxSizes.enemy((targets[0] as EnemyUnit).id)
	var hit := center + Vector3.UP * size.x
	var t: float = IMPACT["glutstoss"]
	for i in 14:
		var k := i / 14.0
		var at := mouth.lerp(hit, k) + Vector3.UP * sin(k * PI) * 0.7
		var wait := k * t
		kit.orb.emit(at, Vector3.ZERO, 0.13, 0.55 + k * 0.5, 0.2, s.core, wait)
		kit.glow.emit(at, Vector3.UP * 0.5, 0.3, 1.3 + k, 0.1, Color(s.core.lerp(s.dark, kit.rng.randf()), 0.9), wait).hold = 0.2
		kit.flash.emit(at, Vector3.ZERO, 0.11, 0.6 + k * 0.5, 0.1, Color(s.light, 0.9), wait)
	kit.flash.emit(hit, Vector3.ZERO, 0.22, 3.6 if not kit.calm else 2.0, 5.0, Color(s.light, 0.9 if not kit.calm else 0.4), t).hold = 0.15
	for i in kit.amount(24):
		var dir := kit.ground_dir()
		var color := s.core if i % 3 == 0 else (s.light if i % 3 == 1 else s.dark)
		var fire := kit.puff.emit(hit + dir * 0.3, dir * kit.rand(1.5, 4.2) + Vector3.UP * kit.rand(0.0, 2.4),
				kit.rand(0.3, 0.55), 1.1, kit.rand(1.9, 2.7), Color(color, 0.95), t)
		fire.drag = 4.0
		fire.hold = 0.35
	for i in kit.amount(24):
		var dir := kit.ground_dir() * kit.rand(0.4, 1.0) + Vector3.UP * kit.rand(0.2, 1.4)
		var spark := kit.streak.emit(hit, dir.normalized() * kit.rand(4.0, 8.0), kit.rand(0.3, 0.6), 0.2, 0.08, s.light if i % 2 else s.core, t)
		spark.stretch = 4.0
		spark.gravity = 9.0
		spark.drag = 1.5
	for i in kit.amount(9):
		var flame := kit.streak.emit(center + kit.ground_dir() * kit.rand(0.0, 0.6) + Vector3.UP * 0.8, Vector3.UP * kit.rand(3.0, 7.5),
				kit.rand(0.28, 0.5), 0.6, 0.06, s.core.lerp(s.light, kit.rng.randf()), t + kit.rand(0.0, 0.1))
		flame.stretch = 3.6
		flame.drag = 3.5
	kit.puffs(center + Vector3.UP * 1.4, 7, 0.9, Color(0.3, 0.19, 0.2, 0.5), 1.2, 1.1, 1.6)
	kit.ring_out(center, 0.3, 3.0, 0.38, Color(s.core, 0.95), t)
	kit.ring_out(center, 0.3, 4.2, 0.55, Color(s.light, 0.85), t + 0.07, true)
	kit.stain(center, 3.4, 2.4, Color(0.2, 0.07, 0.05, 0.45), t)


## Sonnenheulen: Sonne über dem Wolf, Feuerringe bis zur Reichweite, alles steht in Flammen.
static func _howl(kit: FxKit, home: Vector3, size: Vector3, reach: float, targets: Array, s: FxStyle) -> void:
	var sun := home + Vector3.UP * (size.y + 0.9)
	var disc := kit.spark.emit(sun, Vector3.UP * 0.4, 0.9, 1.2, 4.2, GOLD)
	disc.spin = 1.2
	disc.hold = 0.55
	kit.orb.emit(sun, Vector3.UP * 0.4, 0.85, 0.5, 1.15, Color("ffc23c")).hold = 0.6
	kit.glow.emit(sun, Vector3.UP * 0.4, 0.9, 2.0, 4.6, Color(s.core, 0.7)).hold = 0.4
	for i in 10:
		var a := TAU * i / 10.0
		var dir := Vector3(cos(a), sin(a) * 0.55, 0.0)
		_beam(kit.streak, sun + dir * 0.6, sun + dir * 2.3, 0.24, Color(s.light, 0.9), 0.55, 0.06)
	kit.ring_out(home, 0.6, reach, 0.42, Color(GOLD, 1.0))
	kit.ring_out(home, 0.6, reach, 0.52, Color(s.core, 0.9), 0.1)
	kit.ring_out(home, 0.6, reach * 1.1, 0.65, Color(s.light, 0.8), 0.2, true)
	var rim := kit.amount(28)
	for i in rim:
		var a := TAU * i / rim
		var out := Vector3(cos(a), 0.0, sin(a))
		var lick := kit.puff.emit(home + out * 0.8 + Vector3.UP * 0.25, out * (reach - 0.8) / 0.34, 0.45, 0.6, 1.1,
				Color(s.core if i % 2 else GOLD, 0.8), 0.04)
		lick.drag = 2.2
	for e: EnemyUnit in targets:
		var foot := Vector3(e.pos.x, 0.0, e.pos.y)
		var wait := clampf(Vector2(e.pos.x - home.x, e.pos.y - home.z).length() / maxf(reach, 0.1), 0.0, 1.0) * 0.26
		for i in kit.amount(4):
			var flame := kit.streak.emit(foot + kit.ground_dir() * 0.3 + Vector3.UP * 0.6, Vector3.UP * kit.rand(2.5, 5.0),
					kit.rand(0.3, 0.5), 0.45, 0.05, s.core.lerp(GOLD, kit.rng.randf()), wait)
			flame.stretch = 3.4
			flame.drag = 3.0
		kit.puff.emit(foot + Vector3.UP * 0.5, Vector3.UP * 0.9, 0.4, 0.7, 1.4, Color(s.core, 0.85), wait)
		kit.stain(foot, 1.3, 1.5, Color(0.22, 0.08, 0.05, 0.35), wait)


## Flutwelle und Springflut: ein Wellenkamm läuft ringförmig nach außen.
static func _flood(kit: FxKit, home: Vector3, reach: float, targets: Array, s: FxStyle, spring_tide: bool) -> void:
	var waves := 3 if spring_tide else 1
	for w in waves:
		var wait := w * 0.11
		kit.ring_out(home, 0.6, reach, 0.46, Color(s.core, 0.95), wait)
		kit.ring_out(home, 0.7, reach * 1.04, 0.46, Color(s.light, 0.95), wait + 0.04, true)
		var crest := kit.amount(40 if spring_tide else 30)
		for i in crest:
			var a := TAU * (i + 0.5 * w) / crest
			var out := Vector3(cos(a), 0.0, sin(a))
			var p := kit.orb.emit(home + out * 0.7 + Vector3.UP * 0.35, out * (reach - 0.7) / 0.4 + Vector3.UP * kit.rand(0.6, 2.0),
					0.42, kit.rand(0.34, 0.55), 0.18, s.core if i % 2 else s.light, wait)
			p.gravity = 5.0
			p.hold = 0.65
	kit.stain(home, reach * 2.0, 1.2 if spring_tide else 0.8, Color(s.core, 0.2 if spring_tide else 0.13), 0.1)
	for e: EnemyUnit in targets:
		var size := FxSizes.enemy(e.id)
		var foot := Vector3(e.pos.x, 0.0, e.pos.y)
		var wait := clampf(Vector2(e.pos.x - home.x, e.pos.y - home.z).length() / maxf(reach, 0.1), 0.0, 1.0) * 0.28
		for i in kit.amount(7):
			var dir := kit.ground_dir()
			var p := kit.orb.emit(foot + Vector3.UP * size.x + dir * 0.2, dir * kit.rand(1.0, 2.6) + Vector3.UP * kit.rand(2.4, 4.6),
					kit.rand(0.4, 0.6), kit.rand(0.2, 0.36), 0.06, s.light if i % 2 else s.core, wait)
			p.gravity = 12.0
			p.hold = 0.6
		kit.ring_out(foot, 0.2, size.z + 0.8, 0.4, Color(s.light, 0.9), wait, true)
	if spring_tide:
		for i in 10:
			var a := TAU * i / 10.0
			var base := home + Vector3(cos(a), 0.0, sin(a)) * 1.3
			var jet := kit.band.emit(base + Vector3.UP * 0.6, Vector3.UP * kit.rand(4.0, 7.0), 0.6, 0.42, 0.12, s.core, i * 0.012)
			jet.stretch = 4.0
			jet.gravity = 14.0
			var foam := kit.band.emit(base + Vector3.UP * 0.7, Vector3.UP * kit.rand(4.0, 7.0), 0.55, 0.18, 0.06, s.light, i * 0.012)
			foam.stretch = 4.6
			foam.gravity = 14.0
		kit.puffs(home + Vector3.UP * 0.7, 16, reach * 0.55, Color(s.light, 0.4), 1.3, 0.9, 0.7)
		kit.twinkles(home + Vector3.UP, 16, reach * 0.6, s.accent, 0.6, 1.6, 0.9)


## Risse im Boden vom Riesen aus bis zum Rand.
static func _cracks(kit: FxKit, home: Vector3, reach: float, count: int) -> void:
	var turn := kit.rand(0.0, TAU)
	for i in count:
		var a := turn + TAU * i / count
		var from := home + Vector3(cos(a), 0.0, sin(a)) * 0.7
		var steps := 4
		for step in steps:
			a += kit.rand(-0.3, 0.3)
			var length := (reach - 0.7) / steps
			var to := from + Vector3(cos(a), 0.0, sin(a)) * length
			var mid := (from + to) * 0.5 + Vector3.UP * 0.14
			var width := 0.42 * (1.0 - step / float(steps + 1))
			var p := kit.decal.emit(mid, Vector3.ZERO, 1.5, width, width, Color(0.16, 0.09, 0.1, 0.95), step * 0.035)
			p.roll = atan2(-(to.z - from.z), to.x - from.x) - PI * 0.5
			p.stretch = length * 1.35 / width
			p.hold = 0.6
			from = to


static func _quake(kit: FxKit, home: Vector3, reach: float, s: FxStyle) -> void:
	_cracks(kit, home, reach, 9)
	kit.ring_out(home, 0.5, reach, 0.42, Color(s.light, 0.95), 0.05)
	kit.ring_out(home, 0.5, reach * 1.08, 0.55, Color(GOLD, 0.8), 0.13, true)
	FxAttacks.dust_ring(kit, home, reach * 0.45, 14, Color(0.87, 0.77, 0.6, 0.75), 0.05)
	FxAttacks.dust_ring(kit, home, reach * 0.85, 22, Color(0.9, 0.82, 0.66, 0.65), 0.16)
	for i in kit.amount(34):
		var at := home + kit.ground_dir() * reach * sqrt(kit.rng.randf()) + Vector3.UP * 0.15
		var rock := kit.rock.emit(at, Vector3.UP * kit.rand(3.0, 6.5), kit.rand(0.55, 0.85), kit.rand(0.3, 0.65), 0.14,
				ROCKS[i % ROCKS.size()], kit.rand(0.05, 0.22))
		rock.gravity = 14.0
		rock.hold = 0.7
		rock.axis = Vector3(1, 0.3, 0.5).normalized()
		rock.spin = kit.rand(-9.0, 9.0)


## Bergsturz: Felsen fallen auf jeden Gegner, die Panzerung zerspringt.
static func _rockfall(kit: FxKit, home: Vector3, reach: float, targets: Array, s: FxStyle) -> void:
	_cracks(kit, home, reach, 6)
	var spots: Array[Vector3] = []
	for e: EnemyUnit in targets:
		spots.append(Vector3(e.pos.x, FxSizes.enemy(e.id).x, e.pos.y))
	for i in 6:
		var at := home + kit.ground_dir() * reach * kit.rand(0.35, 1.0)
		spots.append(at + Vector3.UP * 0.2)
	var fall: float = IMPACT["bergsturz"]
	for i in spots.size():
		var spot := spots[i]
		var real := i < targets.size()
		var width := (1.15 if real else 0.7) * kit.rand(0.85, 1.15)
		var wait := 0.0 if real else kit.rand(0.0, 0.2)
		var from := spot + Vector3(kit.rand(-1.2, 1.2), 7.0, kit.rand(-0.6, 0.6))
		var boulder := kit.rock.emit(from, (spot - from) / fall, fall, width, width, ROCKS[i % ROCKS.size()], wait)
		boulder.axis = Vector3(0.7, 0.2, 0.6).normalized()
		boulder.spin = kit.rand(-8.0, 8.0)
		var streak := kit.band.emit(from, (spot - from) / fall, fall, width * 0.7, width * 0.5, Color(s.light, 0.55), wait)
		streak.stretch = 3.2
		var ground := Vector3(spot.x, 0.0, spot.z)
		kit.stain(ground, width * 1.8, 1.6, Color(0.2, 0.14, 0.2, 0.4), wait + fall)
		kit.ring_out(ground, 0.3, width * 2.0, 0.36, Color(s.light, 0.9), wait + fall)
		FxAttacks.dust_ring(kit, ground, width * 1.3, 9, Color(0.88, 0.8, 0.66, 0.75), wait + fall)
		for n in kit.amount(5):
			var dir := kit.ground_dir()
			var chip := kit.rock.emit(spot, dir * kit.rand(1.5, 3.5) + Vector3.UP * kit.rand(2.0, 4.5), 0.75, kit.rand(0.18, 0.34), 0.08,
					ROCKS[n % ROCKS.size()], wait + fall)
			chip.gravity = 13.0
			chip.bounce = true
			chip.spin = kit.rand(-10.0, 10.0)
			chip.axis = dir
			chip.hold = 0.7
		if real:
			kit.flash.emit(spot, Vector3.ZERO, 0.18, 1.8, 2.6, Color(s.light, 0.35 if kit.calm else 0.8), fall)
			for n in kit.amount(4):
				var a := TAU * n / 4.0 + 0.4
				var out := Vector3(cos(a), 0.0, sin(a))
				kit.thorn(ground + out * 0.8, out * 0.5, 0.3, 0.85, s.accent, 0.8, fall + 0.02)


static func _sky_bolts(kit: FxKit, crown: Vector3, targets: Array, s: FxStyle) -> void:
	var sky := crown + Vector3.UP * 2.6
	_sky_bolt(kit, crown, sky, 0.14, s, 0.0)
	kit.spark.emit(sky, Vector3.ZERO, 0.35, 1.4, 2.6, Color(s.light, 0.95))
	var i := 0
	for e: EnemyUnit in targets:
		var size := FxSizes.enemy(e.id)
		var at := Vector3(e.pos.x, size.x, e.pos.y)
		var ground := Vector3(e.pos.x, 0.0, e.pos.y)
		var wait := 0.03 + i * 0.045
		_sky_bolt(kit, at + Vector3(kit.rand(-1.0, 1.0), 7.5, 0.0), at, 0.2, s, wait)
		kit.flash.emit(at, Vector3.ZERO, 0.16, 2.0, 3.0, Color(s.light, 0.3 if kit.calm else 0.85), wait)
		var star := kit.spark.emit(at, Vector3.ZERO, 0.3, 2.2, 0.4, s.light, wait)
		star.spin = 4.0
		kit.ring_out(ground, 0.25, 1.4, 0.35, Color(s.core, 0.95), wait)
		kit.stain(ground, 1.4, 1.2, Color(0.17, 0.14, 0.32, 0.45), wait)
		for n in kit.amount(6):
			var dir := kit.ground_dir() * kit.rand(0.5, 1.0) + Vector3.UP * kit.rand(0.3, 1.3)
			var spark := kit.streak.emit(at, dir.normalized() * kit.rand(3.0, 6.0), 0.34, 0.14, 0.05, s.core, wait)
			spark.stretch = 3.6
			spark.gravity = 9.0
		i += 1


static func _thunder_choir(kit: FxKit, crown: Vector3, reach: float, targets: Array, s: FxStyle) -> void:
	var home := Vector3(crown.x, 0.0, crown.z)
	for i in 3:
		kit.ring_out(home, 0.5, reach, 0.45, Color(s.core if i % 2 == 0 else s.light, 0.95), i * 0.09, i > 0)
	var i := 0
	for e: EnemyUnit in targets:
		var size := FxSizes.enemy(e.id)
		var at := Vector3(e.pos.x, size.x, e.pos.y)
		var wait := 0.02 + i * 0.012
		# Bei vielen Zielen nur die ersten mit eigenem Bogen, sonst verschwindet das Feld.
		if i < 14:
			_sky_bolt(kit, crown, at, 0.11, s, wait)
		kit.spark.emit(at, Vector3.ZERO, 0.28, 1.5, 0.3, s.light, wait)
		kit.ring_out(Vector3(at.x, 0.0, at.z), 0.2, 0.9, 0.3, Color(s.core, 0.9), wait, true)
		i += 1
	var shell := kit.amount(18)
	for n in shell:
		var a := TAU * n / shell
		var out := Vector3(cos(a), 0.0, sin(a))
		var note := kit.spark.emit(crown + out * 0.5, out * reach * 2.0, 0.5, 0.65, 0.15, s.core if n % 2 else s.accent)
		note.drag = 2.0
		note.spin = 6.0


## Pollen rieseln über die Verbündeten.
static func _pollen(kit: FxKit, home: Vector3, reach: float, allies: Array, s: FxStyle) -> void:
	kit.ring_out(home, 0.5, reach, 0.6, Color(s.core, 0.85))
	kit.stain(home, reach * 2.0, 1.6, Color(s.core, 0.1), 0.15)
	for i in kit.amount(70):
		var at := home + kit.ground_dir() * reach * sqrt(kit.rng.randf()) + Vector3.UP * kit.rand(1.8, 4.2)
		var color: Color = [s.core, GOLD, s.dark][i % 3]
		var p := kit.glow.emit(at, Vector3.DOWN * kit.rand(1.2, 2.4), kit.rand(0.9, 1.6), kit.rand(0.24, 0.4), 0.1, color, kit.rand(0.0, 0.5))
		p.swirl = kit.rand(-1.4, 1.4)
		p.center = home
		p.hold = 0.6
		if i % 3 == 0:
			kit.orb.emit(at, Vector3.DOWN * 1.6, 1.2, 0.2, 0.17, color, kit.rand(0.0, 0.5))
	for ally: MonsterUnit in allies:
		_bless_mark(kit, ally, s)


static func _bless_mark(kit: FxKit, ally: MonsterUnit, s: FxStyle) -> void:
	var size := FxSizes.monster(ally.id, ally.stage)
	var foot := Vector3(ally.pos.x, 0.0, ally.pos.y)
	var wait := 0.3
	kit.ring_out(foot, 0.3, size.z * 2.6, 0.5, Color(GOLD, 0.95), wait)
	kit.pop_light(foot + Vector3.UP * size.x, 1.6, Color(s.light, 0.6), 0.2)
	for i in kit.amount(7):
		var p := kit.spark.emit(foot + kit.ground_dir() * size.z + Vector3.UP * 0.3, Vector3.UP * kit.rand(1.6, 3.2),
				kit.rand(0.5, 0.8), kit.rand(0.35, 0.55), 0.05, GOLD if i % 2 else s.accent, wait + kit.rand(0.0, 0.2))
		p.hold = 0.5


## Eine große Blüte aus Sternenlicht.
static func _star_bloom(kit: FxKit, home: Vector3, size: Vector3, reach: float, allies: Array, s: FxStyle) -> void:
	var heart := home + Vector3.UP * (size.y + 0.6)
	var star := kit.spark.emit(heart, Vector3.UP * 0.3, 1.1, 1.0, 4.6, s.light)
	star.spin = 1.4
	star.hold = 0.55
	var back := kit.spark.emit(heart, Vector3.UP * 0.3, 1.1, 0.8, 3.4, Color(s.core, 0.95))
	back.roll = PI * 0.25
	back.spin = -1.0
	back.hold = 0.55
	kit.glow.emit(heart, Vector3.ZERO, 0.9, 2.0, 4.0, Color(s.core, 0.6)).hold = 0.4
	for i in 8:
		var a := TAU * i / 8.0
		var out := Vector3(cos(a), sin(a) * 0.6, 0.15)
		var petal := kit.leaf.emit(heart + out * 0.5, out * 2.2, 0.9, 0.9, 0.6, s.core.lightened(0.1 * (i % 2)), 0.05)
		petal.basis = Basis(Vector3.BACK, a - PI * 0.5)
		petal.drag = 2.6
		petal.hold = 0.65
	for w in 3:
		kit.ring_out(home, 0.5, reach * (0.7 + 0.15 * w), 0.7, Color(s.accent if w == 1 else s.core, 0.9), w * 0.14, w > 0)
	kit.stain(home, reach * 2.0, 2.0, Color(s.light, 0.17), 0.2)
	for i in kit.amount(46):
		var at := home + kit.ground_dir() * reach * sqrt(kit.rng.randf()) + Vector3.UP * kit.rand(2.5, 5.5)
		var fall := kit.rand(0.35, 0.6)
		var p := kit.spark.emit(at, Vector3.DOWN * (at.y - 0.3) / fall, fall, kit.rand(0.45, 0.8), 0.3,
				s.accent if i % 2 else s.light, kit.rand(0.1, 0.7))
		p.spin = kit.rand(-3.0, 3.0)
		p.hold = 0.8
	for ally: MonsterUnit in allies:
		var mouth := Vector3(ally.pos.x, FxSizes.monster(ally.id, ally.stage).x, ally.pos.y)
		if mouth.distance_to(heart) > 0.8:
			_beam(kit.streak, heart, mouth, 0.3, Color(s.light, 0.85), 0.55, 0.22)
		_bless_mark(kit, ally, s)


## Wirbelwind und Wolkenbruch: kreisende Sturmbänder, Wölkchen und Blitzeinschläge.
static func _vortex(kit: FxKit, center: Vector3, targets: Array, radius: float, s: FxStyle, storm: bool) -> void:
	for w in (3 if storm else 2):
		kit.ring_out(center, 0.3, radius * (0.85 + 0.15 * w), 0.45, Color(s.light if w % 2 == 0 else s.core, 0.9), w * 0.08, w > 0)
	kit.puffs(center + Vector3.UP * 0.4, 14 if storm else 8, radius * 0.8, Color(0.95, 0.98, 1.0, 0.48), 1.2 if storm else 0.85, 1.0, 0.65)
	for i in kit.amount(28 if storm else 18):
		var a := TAU * i / (28.0 if storm else 18.0)
		var r := radius * kit.rand(0.25, 0.95)
		var at := center + Vector3(cos(a) * r, kit.rand(0.15, 1.4), sin(a) * r)
		var p := kit.spark.emit(at, Vector3.UP * kit.rand(1.4, 3.4), kit.rand(0.45, 0.85), 0.45, 0.1, s.light if i % 2 == 0 else GOLD, kit.rand(0.0, 0.15))
		p.swirl = 6.5 if storm else 4.5
		p.center = center
		p.hold = 0.5
	if storm:
		var shown := 0
		for e: EnemyUnit in targets:
			if shown >= 8:
				break
			var hit := Vector3(e.pos.x, FxSizes.enemy(e.id).x, e.pos.y)
			_sky_bolt(kit, hit + Vector3(kit.rand(-0.8, 0.8), 6.0, 0.0), hit, 0.14, s, 0.06 + shown * 0.025)
			shown += 1


## Sporenwolke und Schlummerhain: leuchtender Pilzring und schwebende Sporenwolken.
static func _spores(kit: FxKit, center: Vector3, targets: Array, radius: float, s: FxStyle, grove: bool) -> void:
	var spore_col := Color("a8ff9e")
	var cap_col := Color("e25d52")
	kit.stain(center, radius * 2.1, 2.0 if grove else 1.4, Color(0.22, 0.36, 0.14, 0.38))
	kit.ring_out(center, 0.25, radius, 0.48, Color(spore_col, 0.95))
	if grove:
		kit.ring_out(center, 0.35, radius * 1.15, 0.6, Color(GOLD, 0.85), 0.1, true)
	var mushrooms := kit.amount(14 if grove else 8)
	for i in mushrooms:
		var a := TAU * i / mushrooms
		var out := Vector3(cos(a), 0.0, sin(a))
		var base := center + out * radius * kit.rand(0.65, 0.98)
		var tip := kit.thorn(base, out * 0.2, 0.24, 0.55 if grove else 0.38, Color("fff0d4"), 1.2 if grove else 0.8, i * 0.015)
		kit.orb.emit(tip, Vector3.ZERO, 1.2 if grove else 0.8, 0.38 if grove else 0.26, 0.22, cap_col, i * 0.015).hold = 0.7
	kit.puffs(center + Vector3.UP * 0.45, 14 if grove else 9, radius * 0.85, Color(spore_col, 0.36), 1.25 if grove else 0.95, 1.1, 0.7)
	for i in kit.amount(28 if grove else 18):
		var at := center + kit.ground_dir() * kit.rand(0.0, radius) + Vector3.UP * kit.rand(0.2, 1.1)
		var p := kit.glow.emit(at, Vector3.UP * kit.rand(0.4, 1.3), kit.rand(0.75, 1.35), 0.36, 0.08,
				spore_col if i % 2 == 0 else GOLD, kit.rand(0.02, 0.22))
		p.swirl = kit.rand(-2.2, 2.2)
		p.center = center
		p.hold = 0.55
	for e: EnemyUnit in targets:
		var foot := Vector3(e.pos.x, 0.4, e.pos.y)
		kit.spark.emit(foot, Vector3.UP * 0.8, 0.55, 0.7, 0.2, spore_col, 0.14)


## Mondstrahl und Sternenschauer: silbrig-goldene Lichtsäulen und Sternschnuppen von oben.
static func _moon_shower(kit: FxKit, crown: Vector3, targets: Array, s: FxStyle, shower: bool) -> void:
	var mint := Color("9ef5e8")
	kit.spark.emit(crown + Vector3.UP * 0.8, Vector3.UP * 0.4, 0.5, 1.4, 2.4, mint).spin = 2.0
	var idx := 0
	for e: EnemyUnit in targets:
		var size := FxSizes.enemy(e.id)
		var hit := Vector3(e.pos.x, size.x, e.pos.y)
		var ground := Vector3(e.pos.x, 0.0, e.pos.y)
		var wait := 0.04 + idx * 0.045
		var sky := hit + Vector3(kit.rand(-1.4, 1.4) if shower else 0.0, 6.5, kit.rand(-0.5, 0.5))
		_beam(kit.band, sky, hit, 0.42 if not shower else 0.32, Color(mint, 0.85), 0.32, wait)
		_beam(kit.streak, sky, hit, 0.16, Color.WHITE, 0.3, wait)
		var star := kit.spark.emit(hit, Vector3.ZERO, 0.38, 2.1, 0.4, GOLD if idx % 2 else mint, wait + 0.04)
		star.spin = 3.5
		kit.ring_out(ground, 0.2, 1.35, 0.38, Color(mint, 0.92), wait + 0.04)
		for n in kit.amount(5):
			var dir := kit.ground_dir() + Vector3.UP * kit.rand(0.5, 1.4)
			kit.spark.emit(hit, dir.normalized() * kit.rand(2.2, 4.5), 0.45, 0.36, 0.08, GOLD if n % 2 else s.light, wait + 0.04)
		idx += 1


## Quellstrudel: kreisender Wassertrichter mit aufsteigenden Perlenblasen.
static func _whirlpool(kit: FxKit, center: Vector3, targets: Array, radius: float, s: FxStyle) -> void:
	kit.stain(center, radius * 2.1, 1.5, Color(s.core, 0.28))
	for w in 3:
		kit.ring_out(center, radius * (1.0 - 0.15 * w), 0.25, 0.45, Color(s.light if w % 2 == 0 else s.core, 0.92), w * 0.08, w > 0)
	for i in kit.amount(26):
		var a := TAU * i / 26.0
		var r := radius * kit.rand(0.3, 1.0)
		var at := center + Vector3(cos(a) * r, kit.rand(0.1, 0.7), sin(a) * r)
		var bubble := kit.orb.emit(at, Vector3.UP * kit.rand(1.0, 2.6), kit.rand(0.5, 0.9), kit.rand(0.22, 0.4), 0.08,
				s.light if i % 2 == 0 else Color("e6ffff"), kit.rand(0.0, 0.14))
		bubble.swirl = 5.5
		bubble.center = center
		bubble.hold = 0.6
	for e: EnemyUnit in targets:
		var foot := Vector3(e.pos.x, 0.0, e.pos.y)
		kit.ring_out(foot, 0.2, 1.0, 0.35, Color(s.light, 0.9), 0.14, true)


## Prismenstoß und Kristallgewitter: bunte Kristallstacheln brechen hervor.
static func _prism_burst(kit: FxKit, home: Vector3, reach: float, targets: Array, s: FxStyle, storm: bool) -> void:
	var cols: Array[Color] = [Color("7af6ff"), GOLD, Color("ff92e2"), s.accent]
	if storm:
		_cracks(kit, home, reach, 7)
		kit.ring_out(home, 0.5, reach, 0.45, Color(cols[0], 0.92))
		kit.ring_out(home, 0.5, reach * 1.08, 0.56, Color(cols[2], 0.85), 0.1, true)
	var idx := 0
	for e: EnemyUnit in targets:
		if idx >= 12:
			break
		var foot := Vector3(e.pos.x, 0.0, e.pos.y)
		var wait := 0.04 + idx * 0.02
		for n in kit.amount(4):
			var a := TAU * n / 4.0 + idx * 0.5
			var out := Vector3(cos(a), 0.0, sin(a))
			kit.thorn(foot + out * 0.55, -out * 0.25, 0.28, 0.95 if storm else 0.78, cols[(n + idx) % cols.size()], 0.85, wait)
		kit.spark.emit(foot + Vector3.UP * 0.6, Vector3.ZERO, 0.35, 1.7, 0.3, cols[idx % cols.size()], wait + 0.05)
		kit.ring_out(foot, 0.2, 1.2, 0.34, Color(cols[0], 0.9), wait + 0.05)
		idx += 1
	for i in kit.amount(24 if storm else 14):
		var base := home if storm else (Vector3((targets[0] as EnemyUnit).pos.x, 0.0, (targets[0] as EnemyUnit).pos.y) if not targets.is_empty() else home)
		var span := reach if storm else 1.8
		var at := base + kit.ground_dir() * kit.rand(0.2, span) + Vector3.UP * kit.rand(0.3, 1.8)
		var shard := kit.spark.emit(at, Vector3.UP * kit.rand(1.2, 3.0), kit.rand(0.45, 0.85), 0.5, 0.1, cols[i % cols.size()], kit.rand(0.0, 0.18))
		shard.spin = kit.rand(-5.0, 5.0)
		shard.hold = 0.5


## Flammenschwinge: feuriger Sichelbogen vom Phönix zum Zielgebiet.
static func _phoenix_wing(kit: FxKit, mouth: Vector3, center: Vector3, _targets: Array, radius: float, s: FxStyle) -> void:
	var t: float = IMPACT["flammenschwinge"]
	for i in 12:
		var k := float(i) / 11.0
		var at := mouth.lerp(center + Vector3.UP * 0.45, k) + Vector3.UP * sin(k * PI) * 0.5
		kit.streak.emit(at, Vector3.UP * 0.6, 0.22, 0.9 + k * 0.6, 0.2, GOLD if i % 2 == 0 else s.core, k * t)
	kit.ring_out(center, 0.3, radius, 0.38, Color(GOLD, 0.95), t)
	kit.ring_out(center, 0.3, radius * 1.15, 0.52, Color(s.core, 0.88), t + 0.06, true)
	kit.stain(center, radius * 2.0, 1.8, Color(0.22, 0.08, 0.05, 0.4), t)
	for i in kit.amount(22):
		var dir := kit.ground_dir()
		var fire := kit.puff.emit(center + dir * kit.rand(0.1, radius * 0.6) + Vector3.UP * 0.25,
				dir * kit.rand(1.4, 3.6) + Vector3.UP * kit.rand(0.6, 2.4), kit.rand(0.3, 0.55), 0.85, 1.6,
				Color(GOLD if i % 3 == 0 else s.core, 0.92), t)
		fire.drag = 3.5
		fire.hold = 0.35
	for i in kit.amount(14):
		var feather := kit.leaf.emit(center + Vector3.UP * 0.5, kit.ground_dir() * kit.rand(1.8, 4.2) + Vector3.UP * kit.rand(1.5, 3.8),
				kit.rand(0.45, 0.75), 0.34, 0.1, GOLD if i % 2 == 0 else s.core, t)
		feather.gravity = 5.0
		feather.spin = kit.rand(-10.0, 10.0)
