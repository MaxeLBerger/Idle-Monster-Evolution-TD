class_name FxHeroShots
extends RefCounted
## Farbpaare gehören zur Linie. Flugzeit, Trefferfarbe und Bogen bleiben vom Element abgeleitet.
const INKS := {
	"moosling": ["62c941", "ffce58"], "pilzling": ["f94357", "ffe7c0"], "rankling": ["27af76", "ff86b4"], "klettling": ["1cafa3", "fff355"],
	"glutfunk": ["ff8434", "fff178"], "flammling": ["fa3d48", "ffcf52"], "zunderling": ["ffb426", "ff5631"], "russling": ["ff4e21", "ffb82b"],
	"troepfling": ["20bafe", "80ffd5"], "perling": ["10cda6", "ff95b7"], "frostling": ["58dafa", "b0a7ff"], "wogling": ["367bec", "84fff2"],
	"wolkling": ["7bc7f1", "ffedad"], "zirpel": ["ffda19", "6b86ff"], "falkling": ["4399fa", "ffe661"], "segling": ["25cedc", "efc969"],
	"kiesling": ["a27b66", "ffbf53"], "kristalling": ["bc78ff", "6bffff"], "bernling": ["ff942c", "fff390"], "schuerfling": ["2ebfa1", "ffb959"],
	"leuchtling": ["f5ca45", "99edff"], "pusteling": ["fc70af", "fdfa93"], "glimmer": ["ac8fff", "f5d96a"], "taktling": ["de91ff", "ffdf54"]
}


static func flight(kit: FxKit, shot: FxShot, at: Vector3, dir: Vector3) -> void:
	if shot.monster == null:
		return
	var s := shot.style
	var k := 0.56 + 0.192 * shot.stage
	var x := dir.cross(Vector3.UP).normalized()
	if x.is_zero_approx():
		x = Vector3.RIGHT
	var y := x.cross(dir).normalized()
	var back := at - dir * 0.49 * k
	var spin := shot.age * 18.0 + shot.seed_value
	match shot.monster.id:
		"moosling", "klettling", "flammling", "pusteling":
			# Die beiden Federn klappen wie die Schwingen des Besitzers auf.
			var n := 2 if shot.monster.id == "flammling" else 1
			for i in n:
				for side: float in [-1, 1]:
					var p := back + (x * side * (0.538 - i * 0.186) + y * 0.24 * cos(spin)) * k
					kit.band.put_streak(at, p, 0.213 * k, s.accent if i == 0 else s.light)
					if shot.monster.id == "klettling":
						kit.orb.put(p, 0.167, s.light)
		"pilzling", "perling", "troepfling", "wogling":
			for j in 3:
				var p := back + (x * cos(spin + j * 2.094) + y * sin(spin + j * 2.094)) * 0.302 * k
				if shot.monster.id == "pilzling":
					kit.orb.put(p, 0.184, s.accent)
				else:
					kit.bubble.put(p, 0.296 * k, s.accent)
		"frostling", "kristalling", "schuerfling", "rankling":
			for j in 4:
				var d := x * cos(spin + j * PI / 2) + y * sin(spin + j * PI / 2)
				kit.band.put_streak(at + dir * 0.175, back + d * 0.372 * k, 0.146, s.accent)
				kit.spark.put(back + d * 0.371 * k, 0.232, s.light, spin)
		"kiesling", "bernling", "russling":
			for j in 3:
				var p := back + (x * cos(spin + j * 2.094) + y * sin(spin + j * 2.094)) * 0.295 * k
				kit.rock.put_basis(p, Basis(x, spin).scaled(Vector3.ONE * 0.162 * k), s.accent)
		"leuchtling", "glimmer", "taktling":
			for j in 6:
				var d := x * cos(spin + j * PI / 3) + y * sin(spin + j * PI / 3)
				var p := at + d * 0.449 * k
				kit.spark.put(p, 0.228, s.accent, spin)
				if shot.monster.id == "taktling":
					kit.band.put_streak(at, p, 0.054, s.core)
		"glutfunk", "zunderling":
			for side: float in [-1, 1]:
				var p := back + (x * cos(spin) + y * sin(spin)) * side * 0.41 * k
				kit.streak.put_streak(at, p, 0.196, s.light)
				kit.streak.put_streak(p, back - dir * 0.61, 0.131, s.accent)


static func impact(kit: FxKit, shot: FxShot) -> void:
	var s := shot.style
	if shot.monster == null or kit.quality < 0.44:
		return
	var p := shot.end
	var n := kit.amount(shot.stage + 2) if not kit.calm else 2
	match shot.monster.id:
		"frostling", "kristalling", "schuerfling", "rankling":
			for i in n:
				var d := FxHeroArts.spoke(i, n)
				var ground := Vector3(p.x, 0.166, p.z) + d * 0.326
				kit.thorn(ground, d * 0.7, 0.113, 0.427 + 0.121 * shot.stage, s.accent, 0.484)
		"klettling", "pilzling", "flammling":
			kit.debris(kit.leaf, p, n, 2.214, 0.314, s.accent, 7.64, 0.614)
		"wogling", "russling", "taktling":
			if shot.charged:
				kit.ring_out(p, 0.13, shot.splash if shot.splash > 0 else 1.33, 0.53, s.accent)
				kit.twinkles(p, 2 * n, 1.02, s.light, 0.449)
				if shot.monster.id == "russling":
					kit.debris(kit.rock, p, 2 * n, 3.8, 0.256, s.dark, 8.0, 0.84)
		"glimmer", "leuchtling", "perling", "bernling":
			for i in n:
				var v := FxHeroArts.spoke(i, n)
				var star := kit.spark.emit(p + v * 0.413, Vector3.UP * 0.91, 0.477, 0.355, 0.016, s.accent)
				star.center = p
				star.swirl = 4.61


static func wind(kit: FxKit, shot: FxShot, alpha: float) -> void:
	var base := Vector3(shot.monster.pos.x, shot.end.y, shot.monster.pos.y)
	var axis := base.direction_to(shot.end)
	var right := axis.cross(Vector3.UP).normalized()
	var s := shot.style
	var end := base + axis * shot.reach
	var progress := clampf(shot.age / shot.linger, 0, 1)
	for side: float in [-1, 1]:
		var prev := shot.origin
		for i in range(1, 10):
			var p := shot.origin.lerp(end, i / 9.0) + right * side * 0.255 * sin(i * 0.837 + progress * PI)
			kit.band.put_streak(prev, p, 0.158, Color(s.core if side < 0 else s.accent, alpha))
			prev = p
	for e: EnemyUnit in shot.victims:
		kit.spark.put(FxHeroArts.pos(e), alpha * 0.8, Color(s.light, alpha), progress * PI)
