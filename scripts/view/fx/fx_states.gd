class_name FxStates
extends RefCounted
## Dauerhafte Zeichen, jedes Bild aus dem Zustand gelesen: Aura, Verlangsamung, Wurzeln,
## Betäubung, Brand, Marke, Panzerbruch, Schild, Sprint, Schwäche des Nebelfürsten und die
## Zustände der Monster. Klein und klar, damit das Feld lesbar bleibt.

const GOLD := Color("ffd76a")


static func draw(kit: FxKit, sim: BattleSim, time: float, calm: bool) -> void:
	var monsters := sim.monsters.values()
	for m: MonsterUnit in monsters:
		if float(m.stats.get("aura", 0.0)) > 0.0:
			FxMoments.aura(kit, m, monsters, time, calm)
		_monster(kit, m, time, calm)
	for e in sim.enemies:
		_enemy(kit, sim.map, e, time, calm)


static func _enemy(kit: FxKit, map: MapData, e: EnemyUnit, time: float, calm: bool) -> void:
	var size := FxSizes.enemy(e.id)
	var radius := size.z
	var ground := Vector3(e.pos.x, 0.0, e.pos.y)
	var heart := ground + Vector3.UP * size.x
	var top := ground + Vector3.UP * size.y
	var phase := float(e.get_instance_id() % 997)
	if e.slow_left > 0.0:
		_slowed(kit, e, ground, size, time, phase)
	if e.stun_left > 0.0:
		var fade := clampf(e.stun_left * 4.0, 0.0, 1.0)
		if e.stun_kind == "wurzel":
			_rooted(kit, ground, radius, size.x, fade, phase)
		else:
			for i in 3:
				var a := time * 4.0 + phase + TAU * i / 3.0
				var at := top + Vector3(cos(a) * radius * 0.8, 0.22, sin(a) * radius * 0.5)
				kit.orb.put(at, 0.28 * fade, Color("7a4a10"))
				kit.spark.put(at, 0.74 * fade, Color(1.0, 0.92, 0.35, fade), a * 1.5)
	if e.burn_left > 0.0:
		var fade := clampf(e.burn_left * 3.0, 0.0, 1.0)
		for i in 3:
			var beat := fmod(time * 1.9 + phase * 0.13 + i / 3.0, 1.0)
			var a := phase + TAU * i / 3.0 + time * 0.7
			var at := ground + Vector3(cos(a) * radius * 0.65, size.x * 0.55 + beat * size.y * 0.55, sin(a) * radius * 0.65)
			var flame := (0.2 + radius * 0.3) * (1.0 - beat)
			kit.orb.put(at, flame, Color(1.0, 0.42, 0.08, 0.95 * fade), 0.0, 1.5)
			kit.glow.put(at, flame * 2.2, Color(1.0, 0.62, 0.15, 0.6 * fade))
	if e.mark_left > 0.0:
		var bob := 0.0 if calm else sin(time * 4.0 + phase) * 0.07
		var at := top + Vector3.UP * (0.5 + bob)
		kit.orb.put(at, 0.24, Color("8a2a78"), PI * 0.25)
		kit.spark.put(at, 0.62, Color(1.0, 0.72, 0.9), time * 2.2)
	if e.break_left > 0.0:
		kit.ring.put(ground + Vector3.UP * 0.17, radius * 1.5, Color(1.0, 0.55, 0.2, 0.7), time)
		for i in 3:
			var a := time * 1.6 + phase + TAU * i / 3.0
			var at := heart + Vector3(cos(a) * radius * 1.25, sin(a * 2.0) * 0.15, sin(a) * radius * 1.25)
			kit.rock.put_basis(at, Basis(Vector3(0.5, 1.0, 0.3).normalized(), a * 2.0).scaled(Vector3.ONE * 0.2), Color("c9b08a"))
	if e.shield > 0.0 and e.max_shield > 0.0:
		var left := clampf(e.shield / e.max_shield, 0.0, 1.0)
		var breath := 1.0 if calm else 1.0 + sin(time * 3.0 + phase) * 0.025
		var width := maxf(radius * 2.9, size.y * 1.15) * breath
		kit.bubble.put(heart, width, Color(0.66, 0.86, 1.0, 0.35 + 0.6 * left))
		kit.glow.put(heart, width * 0.9, Color(0.45, 0.65, 1.0, 0.18 * left))
	if e.dash_left > 0.0 or e.push_left > 0.0:
		var ahead := map.position_at(e.distance + 0.2) - map.position_at(maxf(e.distance - 0.2, 0.0))
		var dir := Vector3(ahead.x, 0.0, ahead.y).normalized()
		var side := dir.cross(Vector3.UP)
		var sprint := e.dash_left > 0.0
		var color := Color(0.75, 1.0, 0.98, 0.85) if sprint else Color(0.35, 0.72, 1.0, 0.9)
		# Sprint: Streifen hinter dem Wesen. Rückstoß: Wasser drückt von vorn.
		var lead := -dir if sprint else dir
		for i in 3:
			var off := side * (i - 1) * radius * 0.75 + Vector3.UP * (size.x * (0.6 + 0.35 * i))
			var from := ground + off + lead * radius * 0.7
			kit.band.put_streak(from + lead * (0.9 + 0.3 * (i % 2)), from, 0.16, color)
	if e.phase > 0:
		for i in e.weak.size():
			var element: String = e.weak[i]
			var s := FxStyle.of(element)
			var a := time * 1.3 + TAU * i / maxi(e.weak.size(), 1)
			var at := top + Vector3(cos(a) * radius * 0.9, 0.45, sin(a) * radius * 0.6)
			kit.orb.put(at, 0.52, s.core)
			kit.spark.put(at, 0.85, Color(s.light, 0.9), time * 2.0)
			kit.glow.put(at, 1.15, Color(s.core, 0.55))


static func _slowed(kit: FxKit, e: EnemyUnit, ground: Vector3, size: Vector3, time: float, phase: float) -> void:
	var fade := clampf(e.slow_left * 2.0, 0.0, 1.0)
	var s := FxStyle.of("wasser")
	var radius := size.z
	kit.ring.put(ground + Vector3.UP * 0.16, radius * 1.6 + sin(time * 5.0 + phase) * 0.06, Color(s.light, 0.8 * fade))
	kit.orb.put(ground + Vector3.UP * size.x, radius * 2.3, Color(s.core, 0.24 * fade))
	for i in 3:
		var a := time * 3.2 + phase + TAU * i / 3.0
		var at := ground + Vector3(cos(a) * radius * 1.2, size.x * (0.8 + 0.5 * sin(a * 2.0 + i)), sin(a) * radius * 1.2)
		kit.spark.put(at, 0.3, Color(s.light, 0.9 * fade), a)


## Ranken halten die Beine fest.
static func _rooted(kit: FxKit, ground: Vector3, radius: float, heart: float, fade: float, phase: float) -> void:
	kit.decal.put(ground + Vector3.UP * 0.13, radius * 3.0, Color(0.16, 0.26, 0.08, 0.5 * fade))
	for i in 5:
		var a := phase + TAU * i / 5.0
		var out := Vector3(cos(a), 0.0, sin(a))
		var base := ground + out * radius * 1.15 + Vector3.UP * 0.05
		var up := (Vector3.UP - out * 0.55).normalized()
		var length := heart * 1.05 * fade
		var turn := Basis(Quaternion(Vector3.UP, up))
		kit.spike.put_basis(base, turn.scaled_local(Vector3(0.26, length, 0.26)), FxAbilities.BARK.lightened(0.08 * (i % 2)))
		var tip := base + up * length * 0.8
		var curl := Basis(Quaternion(Vector3.UP, (Vector3.UP * 0.35 - out).normalized()))
		kit.spike.put_basis(tip, curl.scaled_local(Vector3(0.14, length * 0.55, 0.14)), FxAbilities.VINE.lightened(0.22))


static func _monster(kit: FxKit, m: MonsterUnit, time: float, calm: bool) -> void:
	var size := FxSizes.monster(m.id, m.stage)
	var ground := Vector3(m.pos.x, 0.0, m.pos.y)
	var top := ground + Vector3.UP * size.y
	if m.daze_left > 0.0:
		for i in 4:
			var a := time * 3.0 + TAU * i / 4.0
			var at := top + Vector3(cos(a) * 0.55, 0.2 + sin(a * 2.0) * 0.1, sin(a) * 0.4)
			kit.orb.put(at, 0.24, Color("4a3a72"))
			kit.spark.put(at, 0.5, Color(0.78, 0.66, 1.0), -a)
		kit.puff.put(top + Vector3.UP * 0.1, 1.2, Color(0.5, 0.42, 0.72, 0.45), time * 0.6)
	if m.haste_left > 0.0:
		var fade := clampf(m.haste_left * 2.0, 0.0, 1.0)
		kit.ring.put(ground + Vector3.UP * 0.18, size.z * 1.9, Color(1.0, 0.75, 0.3, 0.75 * fade), time * 3.0)
		for i in 4:
			var beat := fmod(time * 1.4 + i * 0.25, 1.0)
			var a := TAU * i / 4.0 + 0.6
			var from := ground + Vector3(cos(a) * size.z * 1.4, 0.2 + beat * size.y, sin(a) * size.z * 1.4)
			kit.streak.put_streak(from, from + Vector3.UP * 0.45, 0.14, Color(1.0, 0.86, 0.4, (1.0 - beat) * fade))
	# Nur bei Handbedienung: bereit und wartet auf den Tipp.
	if not m.ability.is_empty() and m.ability_left <= 0.0 and not m.autocast and m.daze_left <= 0.0:
		var beat := 0.5 if calm else 0.5 + 0.5 * sin(time * 5.0)
		kit.wave.put(ground + Vector3.UP * 0.2, size.z * 2.1 + beat * 0.18, Color(1.0, 0.86, 0.35, 0.65 + 0.35 * beat))
		kit.spark.put(top + Vector3.UP * (0.45 + beat * 0.12), 0.6, GOLD, time)
