class_name CampaignHeights
extends SceneryKit
## Der Rand der erhöhten Schauplätze besteht aus mehreren Tiefenebenen.
## Im Vordergrund bleiben Inseln und Bauten unterhalb der Spielhöhe.

const BIOMES := ["windgrat", "glutkessel", "wolkensteg", "sternenwarte", "urquelle"]
const MARBLE := Color("eee3d7")
const SHADE := Color("7a6991")
const JADE := Color("318982")
const IRON := Color("482e41")
const COPPER := Color("d37543")


func build(world: ValleyStage, won: bool) -> void:
	setup(world, won)
	match map.biome:
		"windgrat": _pass()
		"glutkessel": _foundry()
		"wolkensteg": _port()
		"sternenwarte": _orrery()
		"urquelle": _sanctuary()
	finish()


func _clouds(tint: Color) -> void:
	var cloud := stage.material("cloud")
	for i in (4 if stage.low else 9):
		var side := 1.0 if i % 2 else -1.0
		var p := Vector3(side * rng.randf_range(10, 21), rng.randf_range(-6.0, -4.5), 10.0 - 4.7 * (i % 5))
		_start_part()
		for k in 6:
			var size := rng.randf_range(0.7, 1.75)
			var pos := Vector3((k - 3) * 1.29, rng.randf_range(-0.2, 0.2), sin(k * 2.4))
			kit.blob(pos, Vector3(1.54, 0.84, 1.14) * size, tint, tint.darkened(0.12), rng, 0.07, 1, 0.84)
		var vapor := _part(p)
		vapor.material_override = cloud
		_swing(vapor, Vector3(2.6, 0.32, 0.84), 10.0 + i * 0.8)


func _pass() -> void:
	_clouds(Color("f5cdad"))
	var pine := ValleyProps.pine(94, Color("cb602e"), Color("663953"))
	for side: float in [-1.0, 1.0]:
		for i in 8:
			var p := Vector3(side * rng.randf_range(13.9, 18), rng.randf_range(-3.9, -1.45), 0.71 + i * 1.25)
			_spire(p - Vector3.UP * 6.8, 1.24, 2.36, 6.7, Color("855a64"), 6)
			_spire(p - Vector3.UP * 0.34, 2.36, 2.12, 0.42, Color("be864f"))
			for j in 4:
				var at := p + Vector3(cos(j * 2), 0, sin(j * 2)) * rng.randf_range(0.2, 1.8)
				stage.place(pine, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * rng.randf_range(0.54, 1.27)), at), stage.vary())
		var tower := Vector3(side * 13.3, -1.2, 4)
		_spire(tower - Vector3.UP * 6, 1.2, 1.8, 6, Color("6b4d60"))
		for j in 3:
			var p := tower + Vector3.UP * j * 0.8
			_spire(p, 1.06, 0.97, 0.74, Color("ecc487"), 6)
			_spire(p + Vector3.UP * 0.65, 1.42 - j * 0.16, 0.56, 0.61, Color("804244"), 6)
			_pendant(p + Vector3(0, 0.32, 0.94), 0.32, GOLD)
		_gem(tower + Vector3.UP * 2.71, 0.96, 0.2, GOLD)
		_garland(tower + Vector3.UP * 3, Vector3(side * 12.5, 3.0, -5.3), 1.3, 10, Color("c73932"), true)
	# Die Gondel pendelt tief unter der Umgehung zwischen zwei Bergstationen.
	for z: float in [8.6, 8.86]:
		_bar(Vector3(-15, -1.1, z), Vector3(15, -1.1, z), 0.052, BARK)
	_start_part()
	_bar(Vector3.ZERO, Vector3.DOWN * 0.86, 0.086, IRON)
	_block(Vector3.DOWN * 1.32, Vector3(1.94, 1.0, 1.2), Color("a32d29"))
	_block(Vector3.DOWN * 1.08, Vector3(1.98, 0.49, 1.23), Color("ffe4a3"))
	for x: float in [-0.86, 0.0, 0.86]:
		_block(Vector3(x, -1.1, 0.62), Vector3(0.12, 0.77, 0.1), BARK)
	_block(Vector3.DOWN * 0.72, Vector3(2.23, 0.22, 1.54), Color("573549"))
	_swing(_part(Vector3(-6, -1.06, 8.74)), Vector3(16, 0, 0), 16.0, 0.04)
	_flock(Vector3(0, -1.8, -8.7), 3.68, Color("472641"), 3)


func _gear(pos: Vector3, r: float, period: float) -> void:
	_start_part()
	_ring(Vector3.ZERO, r, r * 0.14, COPPER, PI * 0.5)
	for i in 16:
		var a := i * TAU / 16
		var d := Vector3(cos(a), sin(a), 0)
		kit.box(Transform3D(Basis(Vector3.BACK, a), d * r * 1.15), Vector3(0.34, 0.21, 0.3) * r, BRONZE)
		if i % 2 == 0:
			_bar(d * r * 0.19, d * r, r * 0.084, GOLD)
	_bulb(Vector3.ZERO, Vector3.ONE * r * 0.31, COPPER)
	_rotate(_part(pos), "z", period)


func _foundry() -> void:
	var lava := Color("ff6414") if not restored else Color("97384a")
	# Rand aus zerborstener Schlacke, durchzogen von leuchtenden Rissen.
	for i in (48 if stage.low else 112):
		var a := i * 2.4
		var radial := Vector3(cos(a), 0, sin(a))
		var p := radial * Vector3(17.6, 0, 11.6) * rng.randf_range(0.91, 1.23)
		var h := rng.randf_range(0.54, 2.54 if p.z < 0 else 0.96)
		_bulb(p - Vector3.UP * 0.35, Vector3(1.76, h, 1.4), IRON.lightened(rng.randf() * 0.14), 0)
		kit.glow = 0.42
		_gem(p - Vector3.UP * 0.42, h * 1.26, 0.22, lava, 0.44)
		kit.glow = 0
	for side: float in [-1.0, 1.0]:
		var origin := Vector3(side * 9.1, 0, -10.6)
		_block(origin + Vector3.UP, Vector3(5.2, 5.2, 3.4), IRON)
		for j: float in [-1.0, 1.0]:
			var stack := origin + Vector3(j * 1.8, -1, 0.25)
			var height := 5.77 + j * side * 0.68
			_spire(stack, 1.16, 0.69, height, Color("5b3e50"))
			for k in 4:
				_spire(stack + Vector3.UP * (height - k * 0.88), 0.96, 0.94, 0.21, COPPER)
			var vent := stack + Vector3.UP * (height + 0.22)
			kit.glow = 0.98
			kit.disc(vent, 0.72, 10, lava)
			kit.glow = 0
			stage.puff(vent + Vector3.UP * 0.85, Vector2(3.82, 4.1), Color("432e45a8"), 0.69, 0.36)
		for y: float in [0.07, 3.41]:
			_block(origin + Vector3.UP * y, Vector3(5.43, 0.26, 3.61), COPPER)
		for k in 6:
			var band := origin + Vector3(-2.08 + k * 0.83, 2.92, 1.71)
			_block(band, Vector3(0.62, 0.67, 0.16), Color("713547"))
			kit.glow = 0.54
			_block(band + Vector3.BACK * 0.09, Vector3(0.19, 0.41, 0.16), lava)
			kit.glow = 0
		var mouth := origin + Vector3(0, 1.2, 1.74)
		_ring(mouth, 1.22, 0.23, COPPER, PI * 0.5)
		kit.glow = 0.76
		_bulb(mouth, Vector3(1.04, 1.06, 0.21), lava)
		kit.glow = 0
		_cascade(mouth + Vector3.BACK * 0.21, -1.93, 0.58, lava)
		_gear(Vector3(side * 5.36, 1.34, -9.61), 1.49, side * 25)
		_gear(Vector3(side * 2.62, 1.32, -9.61), 0.94, -side * 16)
		_block(Vector3(side * 4.26, 0.45, -10.2), Vector3(5.1, 3.2, 0.85), IRON)
		for j in 6:
			var pos := Vector3(side * (7.7 + j * 1.24), 0.22, 9.44 - j * 0.52)
			_spire(pos - Vector3.UP, 0.32, 0.26, 1.54, IRON)
			_spire(pos + Vector3.UP * 0.43, 0.43, 0.45, 0.16, COPPER)
			kit.glow = 0.64
			_gem(pos + Vector3.UP * 0.59, 0.8, 0.22, lava)
			kit.glow = 0.0
	var bubbles := 6 if stage.low else 12
	for i in bubbles:
		var a := i * TAU / bubbles
		var p := Vector3(cos(a) * 1.38, 0.34, -2.45 + sin(a) * 1.38)
		_start_part()
		kit.glow = 0.81
		_bulb(Vector3.ZERO, Vector3(0.21, 0.3, 0.21), Color("ffbd39"), 0)
		_swing(_part(p), Vector3(0, 0.44 + 0.29 * sin(i * 2.4), 0), 0.51 + 0.1 * (i % 6))


func _island(p: Vector3, r: float, stone: Color, rim: Color, turf: Color) -> void:
	var v := Vector2(p.x, p.z)
	_plinth(v, r, r * 2.4, stone, turf, 11, p.y)
	_spire(p - Vector3.UP * 0.41, r * 1.01, r * 1.01, 0.21, rim, 11)
	for j in 10:
		var dir := Vector3(cos(j * TAU / 10), 0, sin(j * TAU / 10))
		var ledge := p + dir * (r * 0.81)
		var tail := rng.randf_range(0.58, 1.44) * r
		_spire(ledge - Vector3.UP * (tail + 0.42), 0.04, r * 0.24, tail, stone.lightened(rng.randf() * 0.28), 5)
		if j % 3 == 0:
			_roses(ledge, r * 0.32, 11, Color("f9919c"))
			var vine := ledge + dir * (r * 0.23)
			for k in 6:
				_bulb(vine + Vector3(0, -0.21 * k, sin(k) * 0.09), Vector3.ONE * (0.32 - k * 0.036), JADE, 0)


func _lighthouse(p: Vector3, h: float) -> void:
	_spire(p, 0.86, 0.46, h, MARBLE)
	for i in 3:
		_spire(p + Vector3.UP * (h * i / 3), 0.91 - 0.12 * i, 0.89 - 0.12 * i, 0.28, Color("cb5445"))
	var top := p + Vector3.UP * h
	_spire(top, 0.83, 0.81, 0.17, BRONZE)
	_pendant(top + Vector3.UP * 0.63, 0.69, Color("ffdb68"))
	_spire(top + Vector3.UP, 0.98, 0.1, 0.94, JADE)
	_gem(top + Vector3.UP * 1.89, 0.65, 0.15, GOLD)


func _skyboat(p: Vector3, to: Vector3, color: Color) -> void:
	_start_part()
	var top := Vector3.UP * 2.15
	_bulb(Vector3.ZERO, Vector3(1.43, 0.51, 0.59), Color("a05834"))
	_bulb(top, Vector3(2.42, 0.98, 1.0), IVORY)
	for side: float in [-1.0, 1.0]:
		var start := Vector3(side * 0.68, 0.1, 0)
		_bar(start, start + Vector3(side * 0.66, 1.86, -0.39), 0.049, BARK)
		_bar(start, start + Vector3(side * 0.66, 1.86, 0.39), 0.049, BARK)
		var fin := top + Vector3(1.66, 0, 0)
		kit.box(Transform3D(Basis(Vector3.BACK, side * 0.54), fin + Vector3(0.51, side * 0.42, 0)), Vector3(1.2, 0.53, 0.21), color)
	kit.xform = Transform3D(Basis(Vector3.BACK, PI * 0.5), top)
	for j in range(-2, 3):
		_ring(Vector3.UP * j * 0.71, 1.01 - 0.055 * j * j, 0.082, color if j % 2 else BRONZE)
	kit.xform = Transform3D.IDENTITY
	_pendant(Vector3(-0.74, -0.49, 0), 0.37, GOLD)
	_swing(_part(p), to - p, 16.0, 0.1)


func _port() -> void:
	_clouds(Color("c2dff4"))
	for side: float in [-1.0, 1.0]:
		var point := Vector3(side * 15.36, -1.74, 0.18 if side < 0 else 5.42)
		_island(point, 2.93, SHADE, GOLD, Color("68b483"))
		_lighthouse(point, 2.77)
		_cascade(point + Vector3(0.67, -0.08, 2.64), -5.77, 0.42, MINT)
		for j in 3:
			var garden := Vector3(side * (9.0 + j * 5), -1.39 + 0.8 * j, -11.2 - j % 2 * 1.6)
			_island(garden, 2.36, Color("615884"), GOLD, Color("69bb8a"))
			if j == 0:
				_lighthouse(garden, 2.13)
			else:
				var tree := ValleyProps.broadleaf(66 + j, ValleyProps.BLOSSOM, stage.low)
				stage.place(tree, Transform3D(Basis.IDENTITY, garden))
		_garland(Vector3(side * 5, 3.8, -9), Vector3(side * 9, 2.25, -11.2), 1.1, 6, Color("4c9dce"), true)
		# Nähte und sanft gebogene Tuchbahnen an den großen Segeln.
		var mast := Vector3(side * 5, -0.1, -9)
		_roses(mast, 1.26, 19, Color("f98383"))
		_garland(mast + Vector3.UP * 1.26, Vector3(0, 2.84, -12.9), 1.3, 8, Color("c74845"), true)
		for j in 3:
			var foot := mast + Vector3.UP * (1.4 + j * 0.83)
			var tip := foot + Vector3(side * (2.6 + j * 0.68), 2.4 if restored else 1.6, -0.6)
			for k in 6:
				var t := k / 6.0
				var next := (k + 1) / 6.0
				var a := foot.lerp(tip, t) + Vector3.BACK * sin(PI * t) * 0.52
				var b := foot.lerp(tip, next) + Vector3.BACK * sin(PI * next) * 0.52
				var c := b + Vector3.UP * (1 - next) * 1.06
				var d := a + Vector3.UP * (1 - t) * 1.06
				var tint := Color("58acbc") if k == 4 else IVORY
				kit.quad(a, b, c, d, tint)
				kit.quad(d, c, b, a, tint)
				_bar(d, c, 0.037, GOLD)
	_island(Vector3(0, -0.66, -13.1), 3.51, SHADE, GOLD, JADE)
	_lighthouse(Vector3(0, -0.67, -13.1), 3.94)
	_cascade(Vector3(0, -0.66, -9.83), -5.8, 0.81, MINT)
	_island(Vector3(-5.71, -3.2, 8.29), 2.72, SHADE, GOLD, Color("6dc191"))
	_roses(Vector3(-5.73, -3.18, 8.17), 1.62, 34, Color("ffd093"))
	_skyboat(Vector3(5, -3.2, 7.8), Vector3(10, -2.6, 6.45), Color("bb433d"))
	_flock(Vector3(1.5, 1.34, -9.61), 3.4, IVORY)


func _planet(p: Vector3, size: float, tint: Color, angle: float) -> void:
	_start_part()
	kit.glow = 0.25
	kit.blob(Vector3.ZERO, Vector3.ONE * size, tint, tint.darkened(0.67), rng, 0.025, 1 if stage.low else 2, 0.83)
	kit.glow = 0.53
	_ring(Vector3.ZERO, size * 1.44, size * 0.08, GOLD, angle)
	_ring(Vector3.ZERO, size * 1.74, size * 0.026, IVORY, angle)
	_bulb(Vector3.RIGHT * size * 1.74, Vector3.ONE * size * 0.17, Color("e4efff"))
	_rotate(_part(p), "y", -36.0 - size * 4)


func _observatory_tower(p: Vector3) -> void:
	var blue := Color("343365")
	_spire(p - Vector3.UP * 7.0, 1.21, 2.42, 8.0, blue, 12)
	for i in 3:
		_ring(p + Vector3.UP * (i * 0.76 - 0.51), 2.42, 0.11, GOLD)
	for j in 12:
		var a := j * PI / 6
		var point := p + Vector3(cos(a), 0, sin(a)) * 2.21
		_bar(point + Vector3.UP * 0.85, point + Vector3.UP * 2.26, 0.145, IVORY)
		_pendant(point + Vector3.UP * 1.59, 0.36, Color("7dc5f7"))
	_spire(p + Vector3.UP * 2.24, 2.65, 2.42, 0.23, GOLD, 12)
	var dome := p + Vector3.UP * 2.38
	kit.blob(dome, Vector3(2.33, 1.98, 2.33), Color("408caa"), blue, rng, 0.018, 2)
	for j in 6:
		kit.xform = Transform3D(Basis(Vector3.UP, PI * j / 6), dome)
		_ring(Vector3.ZERO, 2.27, 0.055, GOLD, PI * 0.5, PI)
	kit.xform = Transform3D.IDENTITY
	_gem(dome + Vector3.UP * 2.2, 0.91, 0.24, GOLD)


func _orrery() -> void:
	# Zwei Kuppeln und ein äußerer Zahnkranz bilden den Rahmen der Sternenuhr.
	for side: float in [-1.0, 1.0]:
		_observatory_tower(Vector3(side * 11.61, -0.81, -8.67))
		_planet(Vector3(side * 13.86, -1.9, 4.7), 1.8 if side < 0 else 2.48,
				Color("57d2da") if side < 0 else Color("e49d68"), 0.24 if side < 0 else -0.5)
		var prev := Vector3(side * 16.9, -4.67, -9.0)
		for j in 12:
			var star := Vector3(side * rng.randf_range(15.8, 21.8), -4.55, -8.2 + j * 1.6)
			kit.glow = 0.65
			_bar(prev, star, 0.024, Color("76a8eb"), 4)
			_gem(star, 0.33, 0.15, IVORY)
			prev = star
		kit.glow = 0
	_start_part()
	var brass := Color("b5804e")
	_ring(Vector3.ZERO, 11.74, 0.23, brass)
	_ring(Vector3.ZERO, 12.47, 0.068, GOLD)
	for j in 72:
		var a := j * TAU / 72
		var d := Vector3(cos(a), 0, sin(a))
		_block(d * 11.78, Vector3(0.86 if j % 3 else 1.52, 0.34, 0.23), GOLD if j % 3 == 0 else brass, -a)
		if j % 6 == 0:
			kit.glow = 0.71
			_gem(d * 12.7, 0.81, 0.23, MINT)
			kit.glow = 0.0
	_rotate(_part(Vector3.DOWN * 1.05), "y", -153.0)
	_start_part()
	for j in 5:
		var a := j * TAU / 5
		_bulb(Vector3(2.96 * cos(a), 0.32 * sin(a), 2.96 * sin(a)), Vector3.ONE * 0.33, Color("a9ebff"))
	_rotate(_part(Vector3(0, 1.65, -10.6)), "y", 17)
	_planet(Vector3(-4.2, -3.42, -14.15), 1.38, Color("b782e5"), 0.67)


func _pavilion(p: Vector3, r: float) -> void:
	_island(p, r, SHADE, GOLD, MARBLE)
	for j in 8:
		var a := j * PI * 0.25
		var b := p + Vector3(cos(a), 0, sin(a)) * r * 0.66
		_spire(b, 0.28, 0.19, r * 1.18, IVORY)
		_spire(b + Vector3.UP * r * 1.1, 0.28, 0.34, r * 0.15, GOLD)
	var top := p + Vector3.UP * r * 1.25
	for j in 8:
		var a := j * PI * 0.25
		var b := top + Vector3(cos(a), 0, sin(a)) * r * 0.89
		_bar(b + Vector3.UP * 0.27, top + Vector3.UP * (r * 0.88 + 0.31), 0.064, GOLD, 5)
	_spire(top, r * 1.02, r * 0.86, 0.25, GOLD)
	_spire(top + Vector3.UP * 0.25, r * 0.86, 0.09, r * 0.88, JADE)
	_gem(top + Vector3.UP * r * 0.93, 1.1, 0.22, GOLD)
	kit.glow = 0.81
	_gem(p, r * 1.08, r * 0.28, MINT)
	kit.glow = 0
	_cascade(p + Vector3.BACK * (r - 0.16), -6.94, r * 0.24, Color("7ed9f4"))


func _sanctuary() -> void:
	_clouds(Color("eccade"))
	# Oberer Säulengang, untere Quellgärten, darüber der offene Sonnenring.
	for i in 12:
		var x := (i - 5.5) * 2.44
		var z := -12.4 + x * x * 0.016
		var p := Vector3(x, -0.84, z)
		_spire(p - Vector3.UP * 7.0, 0.86, 0.52, 9.65, MARBLE)
		_spire(p + Vector3.UP * 2.52, 0.74, 0.79, 0.21, GOLD)
		_gem(p + Vector3.UP * 2.72, 0.84, 0.22, GOLD)
		if i < 11:
			var center := Vector3(x + 1.22, p.y + 2.39, -12.4 + (x + 1.22) * (x + 1.22) * 0.016)
			kit.xform = Transform3D(Basis(Vector3.UP, -atan((x + 1.22) * 0.032)), center)
			_ring(Vector3.ZERO, 1.28, 0.23, MARBLE, PI * 0.5, PI)
			_ring(Vector3.ZERO, 1.44, 0.074, GOLD, PI * 0.5, PI)
			kit.xform = Transform3D.IDENTITY
			_pendant(center + Vector3.UP * 0.55, 0.51, Color("71f4ec"))
	for side: float in [-1.0, 1.0]:
		_pavilion(Vector3(side * 16.24, -2.04, -0.22), 2.66)
		_pavilion(Vector3(side * 6.72, -0.94, -9.14), 2.23)
		for j in 4:
			var point := Vector3(side * (6.4 + j * 2.33), -3.32 - j * 0.3, 8.86 + sin(j) * 0.86)
			if side < 0:
				point.z += 2.8
			_island(point, 2.05, SHADE, GOLD, Color("55af92"))
			if j % 2:
				var tree := ValleyProps.broadleaf(45 + j, ValleyProps.BLOSSOM, stage.low)
				stage.place(tree, Transform3D(Basis.IDENTITY, point))
			else:
				_gem(point, 1.48, 0.4, IVORY)
			_cascade(point + Vector3.BACK * 1.88, -7, 0.42, MINT)
	for side: float in [-1, 1]:
		var start := Vector3(6.7 * side, -0.34, -0.98)
		_garland(start, Vector3(15.03 * side, 0.86, 1.01), 1.63, 7, MINT)
		var rear := Vector3(side * 14.5, 0.46, -15.75)
		_island(rear, 3.47, SHADE, GOLD, JADE)
		_gem(rear, 3.4, 0.8, Color("70e8df"))
		_cascade(rear + Vector3.BACK * 3.27, -6.9, 0.48, MINT)
	var pool := Vector3(8.67, -3.48, 4.93)
	_island(pool, 2.48, SHADE, GOLD, JADE)
	kit.disc(pool + Vector3.UP * 0.07, 1.76, 16, Color("66d7d4"))
	_ring(pool + Vector3.UP * 0.09, 1.74, 0.11, IVORY)
	_cascade(pool + Vector3.BACK * 1.95, -7, 0.55, MINT)
	for i in 6:
		var root := pool + Vector3(cos(i * TAU / 6), 0, sin(i * TAU / 6)) * 0.91
		_gem(root, 1.28, 0.24, IVORY)
	_start_part()
	kit.glow = 0.72
	_gem(Vector3.ZERO, 1.76, 0.42, MINT)
	_swing(_part(pool + Vector3.UP * 0.7), Vector3.UP * 0.52, 2.8)
	var pivot := Vector3(0, 2, -6.5)
	_start_part()
	for i in 24:
		var a := i * TAU / 24
		var dir := Vector3(cos(a), sin(a), 0)
		kit.glow = 0.38
		kit.tube(PackedVector3Array([dir * 3.27, dir * 3.6, dir * (4.38 if i % 3 == 0 else 3.84)]),
				PackedFloat32Array([0.06, 0.19, 0.01]), 4, GOLD)
		kit.glow = 0.94
		_bulb(dir * 2.98, Vector3.ONE * 0.11, IVORY, 0)
	_ring(Vector3.ZERO, 3.42, 0.032, GOLD, PI * 0.5)
	_rotate(_part(pivot), "z", 94.0)
	_flock(Vector3(-0.2, 2.9, -10.36), 4.38, IVORY, 5)
