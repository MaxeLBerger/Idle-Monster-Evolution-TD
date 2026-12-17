class_name FxEvents
extends RefCounted
## Einmalige Ereignisse der Gegner, des Nebelfürsten und der Quelle.

const GOLD := Color("ffd76a")
const VEIL := Color("a9d8ff")
const HEAL := Color("9dff8a")
const WEAVE := Color("c995ff")
const SPRING := Color("9ff0e4")


static func ability_ready(kit: FxKit, m: MonsterUnit) -> void:
	var s := FxStyle.of_monster(m)
	var size := FxSizes.monster(m.id, m.stage)
	var foot := Vector3(m.pos.x, 0.0, m.pos.y)
	kit.ring_out(foot, size.z * 3.0, size.z, 0.4, Color(GOLD, 0.9), 0.0, true)
	var star := kit.spark.emit(foot + Vector3.UP * (size.y + 0.45), Vector3.UP * 0.3, 0.6, 0.2, 1.1, GOLD)
	star.spin = 3.0
	star.hold = 0.5
	kit.twinkles(foot + Vector3.UP * size.x, 5, size.z, s.light, 0.34, 1.4, 0.5)


static func shield_broken(kit: FxKit, e: EnemyUnit) -> void:
	var size := FxSizes.enemy(e.id)
	var heart := Vector3(e.pos.x, size.x, e.pos.y)
	kit.pop_light(heart, size.z * 5.0, Color(VEIL, 0.85), 0.18)
	kit.bubble.emit(heart, Vector3.ZERO, 0.22, size.z * 3.0, size.z * 4.6, Color(VEIL, 0.9)).hold = 0.1
	for i in kit.amount(14):
		var dir := (kit.ground_dir() + Vector3.UP * kit.rand(-0.3, 0.9)).normalized()
		var shard := kit.leaf.emit(heart + dir * size.z, dir * kit.rand(2.0, 4.5), kit.rand(0.45, 0.7), kit.rand(0.2, 0.36), 0.05,
				VEIL.lerp(Color.WHITE, kit.rng.randf() * 0.6))
		shard.gravity = 9.0
		shard.drag = 1.5
		shard.axis = dir.cross(Vector3.UP).normalized() if absf(dir.y) < 0.95 else Vector3.RIGHT
		shard.spin = kit.rand(-14.0, 14.0)
		shard.hold = 0.6
	kit.twinkles(heart, 5, size.z, Color.WHITE, 0.4, 0.8, 0.4)


static func shield_restored(kit: FxKit, e: EnemyUnit) -> void:
	var size := FxSizes.enemy(e.id)
	var heart := Vector3(e.pos.x, size.x, e.pos.y)
	kit.bubble.emit(heart, Vector3.ZERO, 0.32, size.z * 5.0, size.z * 2.9, Color(VEIL, 0.95)).hold = 0.5
	kit.ring_out(Vector3(e.pos.x, 0.0, e.pos.y), size.z * 3.0, size.z, 0.32, Color(VEIL, 0.9), 0.0, true)


## Ein Faden von der Weberin zum Geheilten.
static func healed(kit: FxKit, e: EnemyUnit, healer: EnemyUnit) -> void:
	var from := Vector3(healer.pos.x, FxSizes.enemy(healer.id).x, healer.pos.y)
	var to := Vector3(e.pos.x, FxSizes.enemy(e.id).x, e.pos.y)
	var bend := (from + to) * 0.5 + Vector3.UP * 0.9
	var prev := from
	for i in range(1, 6):
		var k := i / 5.0
		var next := from.lerp(bend, k).lerp(bend.lerp(to, k), k)
		var p := kit.band.emit((prev + next) * 0.5, Vector3.ZERO, 0.34, 0.14, 0.14, Color(WEAVE, 0.9), i * 0.025)
		p.axis = (next - prev).normalized()
		p.stretch = prev.distance_to(next) * 1.25 / 0.14
		p.hold = 0.5
		kit.glow.emit(next, Vector3.UP * 0.3, 0.35, 0.34, 0.08, HEAL, i * 0.05)
		prev = next
	for i in kit.amount(3):
		kit.spark.emit(to + kit.ground_dir() * 0.3, Vector3.UP * kit.rand(0.8, 1.6), 0.55, 0.36, 0.08, HEAL, 0.2 + i * 0.06)


## Die Dunstblase zerplatzt, ihre Fetzen fliegen.
static func split(kit: FxKit, parent: EnemyUnit, children: Array) -> void:
	var size := FxSizes.enemy(parent.id)
	var heart := Vector3(parent.pos.x, size.x, parent.pos.y)
	var color: Color = EnemyCatalog.ALL.get(parent.id, {}).get("color", Color("8898b0"))
	var pale := color.lightened(0.4)
	kit.pop_light(heart, size.z * 4.5, Color(pale, 0.8), 0.2)
	kit.bubble.emit(heart, Vector3.ZERO, 0.24, size.z * 2.0, size.z * 5.5, Color(pale, 0.95)).hold = 0.1
	for i in kit.amount(14):
		var dir := kit.ground_dir() + Vector3.UP * kit.rand(0.2, 1.4)
		var p := kit.orb.emit(heart, dir * kit.rand(1.5, 3.4), kit.rand(0.4, 0.65), kit.rand(0.14, 0.3), 0.05, pale)
		p.gravity = 10.0
		p.hold = 0.6
	for child: EnemyUnit in children:
		var to := Vector3(child.pos.x, FxSizes.enemy(child.id).x, child.pos.y)
		for n in 5:
			var k := n / 5.0
			kit.puff.emit(heart.lerp(to, k) + Vector3.UP * sin(k * PI) * 0.8, Vector3.ZERO, 0.28, 0.45, 0.2, Color(pale, 0.8), k * 0.14)


static func dashed(kit: FxKit, e: EnemyUnit) -> void:
	var size := FxSizes.enemy(e.id)
	var foot := Vector3(e.pos.x, 0.0, e.pos.y)
	kit.puffs(foot + Vector3.UP * size.x, 5, 0.5, Color(0.78, 0.97, 0.98, 0.6), 0.55, 0.35, 0.2)
	kit.ring_out(foot, 0.2, size.z * 2.6, 0.3, Color(0.7, 1.0, 0.98, 0.85), 0.0, true)


## Der Nebelfürst wechselt die Phase: Ruf, Beben, neue Schwäche.
static func boss_phase(kit: FxKit, boss: EnemyUnit) -> void:
	var size := FxSizes.enemy(boss.id)
	var foot := Vector3(boss.pos.x, 0.0, boss.pos.y)
	var heart := foot + Vector3.UP * size.x
	var color := FxGuardians.tint(boss)
	if not boss.weak.is_empty():
		color = FxStyle.of(String(boss.weak[0])).core
	kit.pop_light(heart, 7.0, Color(color.lightened(0.4), 0.8), 0.35)
	for i in 3:
		kit.ring_out(foot, 0.8, 5.0 + i * 1.5, 0.7, Color(color if i != 1 else FxGuardians.tint(boss), 0.9), i * 0.14, i > 0)
	for i in kit.amount(30):
		var dir := kit.ground_dir()
		var p := kit.puff.emit(heart + dir * size.z * 0.7, dir * kit.rand(2.5, 5.5) + Vector3.UP * kit.rand(-0.5, 2.5),
				kit.rand(0.55, 1.0), 0.9, 1.9, Color(FxGuardians.tint(boss), 0.62))
		p.drag = 2.5
		p.hold = 0.3
	# Die neuen Schwächen fliegen als Lichter nach oben.
	for w in boss.weak.size():
		var s := FxStyle.of(String(boss.weak[w]))
		var from := foot + Vector3((w - 0.5) * 1.2, size.y, 0.0)
		kit.orb.emit(from, Vector3.UP * 1.0, 1.1, 0.3, 0.85, s.core, 0.2).hold = 0.7
		kit.spark.emit(from, Vector3.UP * 1.0, 1.1, 0.6, 2.0, s.light, 0.2).hold = 0.6


static func summoned(kit: FxKit, minions: Array, hue := Color("b48cff")) -> void:
	for e: EnemyUnit in minions:
		var size := FxSizes.enemy(e.id)
		var foot := Vector3(e.pos.x, 0.0, e.pos.y)
		kit.ring_out(foot, 1.2, 0.2, 0.45, Color(hue, 0.95))
		kit.stain(foot, 1.3, 0.7, Color(0.2, 0.1, 0.36, 0.6))
		var column := kit.streak.emit(foot + Vector3.UP * 1.1, Vector3.ZERO, 0.4, 0.55, 0.15, Color(hue, 0.85))
		column.stretch = 4.0
		kit.puffs(foot + Vector3.UP * size.x, 4, 0.5, Color(hue, 0.63), 0.6, 0.5, 0.5)


## Nebelhauch: Schwaden ziehen vom Fürsten zu den Monstern.
static func breath(kit: FxKit, boss: EnemyUnit, monsters: Array) -> void:
	var size := FxSizes.enemy(boss.id)
	var mouth := Vector3(boss.pos.x, size.x, boss.pos.y)
	var hue := FxGuardians.tint(boss)
	var phases: Array = EnemyCatalog.ALL[boss.id].get("phases", [])
	var rule: Dictionary = phases[boss.phase - 1] if boss.phase > 0 and boss.phase <= phases.size() else {}
	kit.ring_out(Vector3(boss.pos.x, 0.0, boss.pos.y), 0.8, float(rule.get("breath", {}).get("radius", 4.0)), 0.55, Color(hue, 0.85))
	for m: MonsterUnit in monsters:
		var to := Vector3(m.pos.x, FxSizes.monster(m.id, m.stage).x, m.pos.y)
		for i in kit.amount(12):
			var time := kit.rand(0.32, 0.5)
			var p := kit.puff.emit(mouth + kit.ground_dir() * 0.4, (to - mouth) / time, time, 0.5, kit.rand(0.9, 1.4),
					Color(hue, 0.62), i * 0.018)
			p.hold = 0.75
		kit.puffs(to, 4, 0.7, Color(hue, 0.58), 0.9, 0.8, 0.5)


## Die Quelle bekommt Leben zurück.
static func life_restored(kit: FxKit, spring: Vector3) -> void:
	kit.pop_light(spring + Vector3.UP, 4.5, Color(SPRING, 0.85), 0.3)
	var column := kit.streak.emit(spring + Vector3.UP * 2.6, Vector3.UP * 0.8, 0.9, 1.4, 0.4, Color(SPRING, 0.85))
	column.stretch = 3.8
	column.hold = 0.4
	kit.ring_out(spring, 0.4, 3.2, 0.7, Color(SPRING, 0.95))
	kit.ring_out(spring, 0.4, 4.4, 0.95, Color(GOLD, 0.85), 0.14, true)
	for i in kit.amount(26):
		var p := kit.spark.emit(spring + kit.ground_dir() * kit.rand(0.2, 1.6) + Vector3.UP * 0.4, Vector3.UP * kit.rand(1.0, 2.8),
				kit.rand(0.8, 1.4), kit.rand(0.35, 0.65), 0.05, GOLD if i % 3 == 0 else SPRING, kit.rand(0.0, 0.4))
		p.swirl = 1.8
		p.center = spring


## Sieg nach Welle 10: Feuerwerk über dem Tal.
static func campaign_won(kit: FxKit, bounds: Rect2) -> void:
	var colors: Array[Color] = [GOLD, Color("ff8ac8"), Color("7fe4ff"), Color("b6f56a"), Color("ffa24a")]
	for i in 9:
		var at := Vector3(bounds.position.x + bounds.size.x * kit.rand(0.1, 0.9), kit.rand(2.8, 4.6),
				bounds.position.y + bounds.size.y * kit.rand(0.1, 0.8))
		var color := colors[i % colors.size()]
		var wait := i * 0.2
		var rise := kit.streak.emit(Vector3(at.x, 0.4, at.z), Vector3.UP * (at.y - 0.4) / 0.3, 0.3, 0.2, 0.12, color, wait)
		rise.stretch = 5.0
		kit.flash.emit(at, Vector3.ZERO, 0.22, 2.5, 3.6, Color(color, 0.25 if kit.calm else 0.7), wait + 0.3)
		for n in kit.amount(22):
			var dir := Vector3(kit.rand(-1, 1), kit.rand(-1, 1), kit.rand(-1, 1)).normalized()
			var p := kit.spark.emit(at, dir * kit.rand(2.0, 4.5), kit.rand(0.7, 1.2), 0.55, 0.08, color if n % 4 else Color.WHITE, wait + 0.3)
			p.gravity = 2.2
			p.drag = 2.2
			p.hold = 0.55
