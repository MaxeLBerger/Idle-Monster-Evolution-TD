class_name ValleyCampaignDecor
extends RefCounted
## Biomspezifische Bauwerke und Verschönerungen für alle 15 Kampagnen-Karten.
## Alles bleibt abseits von Weg und Bauplätzen, geteilte Meshes für hohe Bildrate.


static func build(stage: ValleyStage) -> void:
	match stage.theme.biome:
		"wiese":
			_cottage(stage, Vector2(-10.5, -11.4))
			_petal_drift(stage, Color("ffd8e4"))
		"muehle":
			_watermill(stage, Vector2(0.0, -11.6))
			_petal_drift(stage, Color("fff0b8"))
		"sonnenhang":
			_windmill(stage, Vector2(-8.5, -11.8))
			_petal_drift(stage, Color("ffe082"))
		"klamm":
			_rainbow(stage)
		"basalt":
			_basalt_columns(stage)
		"geysir":
			_geyser_vents(stage)
		"mondhain", "spiegelteich":
			_floating_lanterns(stage)
		"grotte":
			_floating_lanterns(stage)
			_grotto_crystals(stage)
		"bernstein":
			_aqueduct(stage)
			_petal_drift(stage, Color("ff9e42"))
		"windgrat":
			_prayer_flags(stage)
			_wind_streaks(stage)
		"glutkessel":
			_forge_pillars(stage)
			_ember_rise(stage)
		"wolkensteg":
			_floating_isles(stage)
			_rainbow(stage)
		"sternenwarte":
			_astrolabe(stage)
			_floating_lanterns(stage)
		"urquelle":
			_amphitheater(stage)
			_floating_isles(stage)
	_special_slot_glows(stage)


## Gemütliches Hüter-Häuschen mit Holzwänden, rotem Dach und Schornsteinrauch.
static func _cottage(stage: ValleyStage, p: Vector2) -> void:
	var layout := stage.layout
	var h := layout.height(p.x, p.y)
	if h < -0.5 or layout.water_distance(p) < 2.2:
		return
	var kit := MeshKit.new()
	var rng := stage.rng
	# Sockel & Wände
	kit.box(Transform3D(Basis.IDENTITY, Vector3(0, 0.2, 0)), Vector3(2.4, 0.45, 1.9), Color("9a9498"), rng, 0.03)
	kit.box(Transform3D(Basis.IDENTITY, Vector3(0, 1.0, 0)), Vector3(2.2, 1.25, 1.7), Color("efe2c4"), rng, 0.02)
	# Fachwerk-Balken
	for x: float in [-1.06, 0.0, 1.06]:
		kit.box(Transform3D(Basis.IDENTITY, Vector3(x, 1.0, 0.87)), Vector3(0.14, 1.25, 0.08), Color("7d5639"))
	# Warmes leuchtendes Fenster und Holztür
	kit.box(Transform3D(Basis.IDENTITY, Vector3(-0.45, 0.72, 0.87)), Vector3(0.45, 0.76, 0.08), Color("6b442a"))
	kit.glow = 0.85
	kit.box(Transform3D(Basis.IDENTITY, Vector3(0.52, 1.05, 0.87)), Vector3(0.42, 0.42, 0.06), Color("ffd87a"))
	kit.glow = 0.0
	# Satteldach in Ziegelrot (Kunstbibel #d96a45)
	for side: float in [-1.0, 1.0]:
		kit.box(Transform3D(Basis(Vector3.RIGHT, side * 0.62), Vector3(0, 2.02, side * 0.56)),
				Vector3(2.65, 0.16, 1.38), Color("d96a45"), rng, 0.02)
	# Schornstein
	kit.box(Transform3D(Basis.IDENTITY, Vector3(0.7, 2.35, -0.35)), Vector3(0.36, 0.85, 0.36), Color("8c828a"), rng, 0.02)
	var at := Transform3D(Basis(Vector3.UP, 0.25), Vector3(p.x, h - 0.15, p.y))
	stage.add(kit.mesh(), stage.prop_mat, at)
	stage.puff(Vector3(p.x + 0.6, h + 3.0, p.y - 0.2), Vector2(1.4, 1.4), Color(0.95, 0.92, 0.90, 0.26), 0.35, 0.4)


## Wassermühle mit hölzernem Mühlrad.
static func _watermill(stage: ValleyStage, p: Vector2) -> void:
	_cottage(stage, p)
	var h := stage.layout.height(p.x + 1.4, p.y + 0.4)
	var kit := MeshKit.new()
	for i in 8:
		var a := TAU * i / 8.0
		var dir := Vector3(0, sin(a), cos(a))
		kit.box(Transform3D(Basis(Vector3.RIGHT, a), dir * 0.6), Vector3(0.35, 0.1, 0.9), Color("8a5e3c"))
	stage.add(kit.mesh(), stage.prop_mat, Transform3D(Basis.IDENTITY, Vector3(p.x + 1.4, maxf(h, 0.4) + 0.9, p.y + 0.4)))


## Windrad auf dem Sonnenhang.
static func _windmill(stage: ValleyStage, p: Vector2) -> void:
	var h := stage.layout.height(p.x, p.y)
	var kit := MeshKit.new()
	var rng := stage.rng
	kit.tube(PackedVector3Array([Vector3(0, -0.2, 0), Vector3(0, 3.2, 0)]), PackedFloat32Array([0.95, 0.55]), 8, Color("ece0c2"), true)
	kit.tier(Vector3(0, 3.1, 0), 0.72, 0.85, 8, Color("d96a45"), Color("a64d32"), rng, 0.08)
	for i in 4:
		var a := i * PI * 0.5 + 0.35
		kit.box(Transform3D(Basis(Vector3.BACK, a), Vector3(cos(a) * 1.15, 2.7 + sin(a) * 1.15, 0.7)),
				Vector3(2.2, 0.38, 0.06), Color("f5e9c8"))
	stage.add(kit.mesh(), stage.prop_mat, Transform3D(Basis(Vector3.UP, 0.22), Vector3(p.x, h - 0.1, p.y)))


## Sanfter Regenbogen-Schimmer in der Gischt.
static func _rainbow(stage: ValleyStage) -> void:
	var foot := stage.layout.fall_foot
	var colors: Array[Color] = [Color("ff8a7a"), Color("ffd86b"), Color("7ce8a8"), Color("7fd8ff")]
	var points := PackedVector3Array()
	for i in (18 if stage.low else 36):
		var t := float(i) / (17.0 if stage.low else 35.0)
		var a := PI * (0.12 + 0.76 * t)
		points.append(Vector3(foot.x + cos(a) * 3.0, 0.6 + sin(a) * 2.5, foot.y + 1.0))
	for k in colors.size():
		var band := PackedVector3Array()
		for pt in points:
			band.append(pt + Vector3(0, k * 0.14, 0))
		stage.motes(band, 0.24, colors[k], 1.2, 0.0, 0.15)


## Sechseckige Basaltsäulen entlang der Klamm.
static func _basalt_columns(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var kit := MeshKit.new()
	kit.tube(PackedVector3Array([Vector3(0, -0.3, 0), Vector3(0, 2.4, 0)]), PackedFloat32Array([0.52, 0.48]), 6, Color("4b5064"), true)
	var col := kit.mesh()
	var field := layout.field
	var x := field.position.x - 1.5
	while x <= field.end.x + 1.5:
		var p := Vector2(x, field.position.y - rng.randf_range(0.8, 2.2))
		if layout.water_distance(p) > 2.2 and layout.path_distance(p) > 2.0:
			stage.plant(col, p, rng.randf_range(0.75, 1.5), rng.randf() * TAU, stage.vary(0.08))
		x += 2.6


## Dampfende Sinter-Geysire mit leuchtend türkisen Öffnungen.
static func _geyser_vents(stage: ValleyStage) -> void:
	var layout := stage.layout
	var kit := MeshKit.new()
	var rng := stage.rng
	kit.tier(Vector3(0, 0, 0), 0.95, 0.65, 8, Color("e6dec8"), Color("b4afa6"), rng, 0.15)
	kit.glow = 0.85
	kit.disc(Vector3(0, 0.64, 0), 0.36, 8, Color("6cf2e4"))
	kit.glow = 0.0
	var mesh := kit.mesh()
	for p: Vector2 in [Vector2(-4.5, 2.0), Vector2(3.5, 3.0), Vector2(-4.5, -3.5), Vector2(10.5, -2.5)]:
		if layout.path_distance(p) > 1.7 and layout.slot_distance(p) > 1.9:
			stage.plant(mesh, p, 0.95, rng.randf() * TAU)
			stage.puff(Vector3(p.x, 1.3, p.y), Vector2(2.2, 2.4), Color(0.86, 0.98, 1.0, 0.34), 0.25, 0.85)
			stage.glow_pool(p, 2.8, Color("5ef2e6") * 0.35)


## Schwebende Mondlaternen rund um die Nacht-Karten.
static func _floating_lanterns(stage: ValleyStage) -> void:
	var rng := stage.rng
	var points := PackedVector3Array()
	var count := 12 if stage.low else 22
	for i in count:
		var a := TAU * i / count
		var r := rng.randf_range(12.5, 17.0)
		points.append(Vector3(cos(a) * r, rng.randf_range(1.6, 4.2), sin(a) * r * 0.62))
	stage.motes(points, 0.36, Color("ffd27d"), 2.4, 0.18, 0.55)


## Riesen-Kristallgruppen am Rand der Glühpilz-Grotte.
static func _grotto_crystals(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var kit := MeshKit.new()
	kit.glow = 0.72
	kit.tube(PackedVector3Array([Vector3.ZERO, Vector3(0.1, 2.1, 0)]), PackedFloat32Array([0.34, 0.04]), 5, Color("c78cff"), true)
	kit.tube(PackedVector3Array([Vector3(0.28, 0, 0.15), Vector3(0.6, 1.35, 0.25)]), PackedFloat32Array([0.22, 0.03]), 5, Color("72f2e8"), true)
	var mesh := kit.mesh()
	for x: float in [-13.0, -5.0, 5.0, 13.0]:
		var p := Vector2(x, layout.field.position.y - 1.4)
		if layout.water_distance(p) > 2.2:
			stage.plant(mesh, p, rng.randf_range(0.85, 1.25), rng.randf() * TAU)
			stage.glow_pool(p, 3.8, Color("b482ff") * 0.4)


## Altes Stein-Aquädukt im Hintergrund des Bernsteinhains.
static func _aqueduct(stage: ValleyStage) -> void:
	var layout := stage.layout
	var kit := MeshKit.new()
	var rng := stage.rng
	var z := layout.field.position.y - 3.6
	for i in 5:
		var x := -10.0 + i * 5.0
		kit.box(Transform3D(Basis.IDENTITY, Vector3(x, 2.2, 0)), Vector3(0.85, 4.6, 0.9), Color("b8a898"), rng, 0.03)
		if i < 4:
			kit.box(Transform3D(Basis.IDENTITY, Vector3(x + 2.5, 4.2, 0)), Vector3(4.8, 0.72, 0.95), Color("c4b4a0"), rng, 0.02)
	stage.add(kit.mesh(), stage.prop_mat, Transform3D(Basis.IDENTITY, Vector3(0, 0.0, z)))


## Bunte Gebetsfahnen auf dem Windgrat.
static func _prayer_flags(stage: ValleyStage) -> void:
	var layout := stage.layout
	var kit := MeshKit.new()
	var colors: Array[Color] = [Color("ff8c52"), Color("ffd966"), Color("7ce8e0"), Color("d8a4ff")]
	for side: float in [-1.0, 1.0]:
		var x := side * 12.5
		var z := layout.field.position.y - 1.2
		var h := layout.height(x, z)
		kit.tube(PackedVector3Array([Vector3(x, h - 0.2, z), Vector3(x, h + 3.2, z)]), PackedFloat32Array([0.1, 0.06]), 6, Color("7d5639"), true)
		for k in 4:
			kit.box(Transform3D(Basis(Vector3.UP, 0.2), Vector3(x + side * -0.55 - k * side * 0.45, h + 2.7 - k * 0.14, z)),
					Vector3(0.42, 0.52, 0.04), colors[k % colors.size()])
	stage.add(kit.mesh(), stage.prop_mat)


static func _wind_streaks(stage: ValleyStage) -> void:
	var rng := stage.rng
	var points := PackedVector3Array()
	for i in (18 if stage.low else 34):
		points.append(Vector3(rng.randf_range(-16, 16), rng.randf_range(0.8, 3.8), rng.randf_range(-10, 10)))
	stage.motes(points, 0.2, Color("e6f8ff"), 1.6, 0.0, 1.8)


## Glühende Schmiedesäulen im Glutkessel.
static func _forge_pillars(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var kit := MeshKit.new()
	kit.box(Transform3D(Basis.IDENTITY, Vector3(0, 1.3, 0)), Vector3(0.9, 2.8, 0.9), Color("4c4252"), rng, 0.04)
	kit.glow = 0.9
	kit.box(Transform3D(Basis.IDENTITY, Vector3(0, 1.4, 0.47)), Vector3(0.18, 1.9, 0.05), Color("ff9e38"))
	kit.glow = 0.0
	var mesh := kit.mesh()
	for x: float in [-11.0, -3.5, 3.5, 11.0]:
		var p := Vector2(x, layout.field.position.y - 1.5)
		if layout.water_distance(p) > 2.0:
			stage.plant(mesh, p, 1.0, rng.randf_range(-0.2, 0.2))
			stage.glow_pool(p, 3.6, Color("ff8c38") * 0.42)


static func _ember_rise(stage: ValleyStage) -> void:
	var rng := stage.rng
	var points := PackedVector3Array()
	for i in (24 if stage.low else 48):
		points.append(Vector3(rng.randf_range(-17, 17), rng.randf_range(0.2, 2.2), rng.randf_range(-11, 11)))
	stage.motes(points, 0.16, Color("ffbe54"), 2.8, 1.1, 0.7)


## Schwebende Felsinseln im Wolkenmeer.
static func _floating_isles(stage: ValleyStage) -> void:
	var rng := stage.rng
	var kit := MeshKit.new()
	kit.tier(Vector3(0, 0.5, 0), 1.6, 0.65, 7, Color("7ccca0"), Color("549678"), rng, 0.1)
	kit.tier(Vector3(0, -0.5, 0), 1.45, -1.5, 7, Color("9698b2"), Color("646888"), rng, 0.16)
	var isle := kit.mesh()
	for spot: Array in [[-18.0, 2.2, -16.0, 1.1], [18.5, 3.0, -15.5, 1.25], [-9.0, 4.2, -20.0, 0.9], [10.0, 3.6, -21.0, 1.0]]:
		stage.place(isle, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * float(spot[3])),
				Vector3(float(spot[0]), float(spot[1]), float(spot[2]))), Color.WHITE, null, false)


## Messing-Sternenringe für die Sternenwarte.
static func _astrolabe(stage: ValleyStage) -> void:
	var kit := MeshKit.new()
	kit.glow = 0.8
	for r: float in [2.6, 4.2]:
		var pts := PackedVector3Array()
		var rad := PackedFloat32Array()
		for i in 25:
			var a := TAU * i / 24.0
			pts.append(Vector3(cos(a) * r, 0.08, sin(a) * r))
			rad.append(0.055)
		kit.tube(pts, rad, 5, Color("ffd86b"), false)
	stage.add(kit.mesh(), stage.prop_mat, Transform3D(Basis.IDENTITY, Vector3(-1.0, 0.0, 3.0)), false)
	stage.glow_pool(Vector2(-1.0, 3.0), 5.2, Color("ffdc72") * 0.34)


## Monumentale Säulenreihe für den Thron der Urquelle.
static func _amphitheater(stage: ValleyStage) -> void:
	var layout := stage.layout
	var kit := MeshKit.new()
	var rng := stage.rng
	kit.tube(PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 3.6, 0)]), PackedFloat32Array([0.45, 0.38]), 8, Color("f0e8d4"), true)
	kit.box(Transform3D(Basis.IDENTITY, Vector3(0, 3.7, 0)), Vector3(1.1, 0.3, 1.1), Color("ffd66b"), rng, 0.02)
	var pillar := kit.mesh()
	for i in 6:
		var a := lerpf(-0.9, 0.9, i / 5.0)
		var p := Vector2(sin(a) * 16.5, layout.field.position.y - 1.6 - cos(a) * 1.4)
		if layout.water_distance(p) > 2.2:
			stage.plant(pillar, p, 1.15, a)
			stage.glow_pool(p, 3.2, Color("ffe28a") * 0.32)


static func _petal_drift(stage: ValleyStage, tint: Color) -> void:
	var rng := stage.rng
	var points := PackedVector3Array()
	for i in (14 if stage.low else 28):
		points.append(Vector3(rng.randf_range(-16, 16), rng.randf_range(0.6, 3.4), rng.randf_range(-10, 10)))
	stage.motes(points, 0.16, tint, 1.4, -0.15, 1.1)


## Leuchtende Bodenkreise unter besonderen Bauplätzen (Runen, Bernstein, Schmiede, Himmel).
static func _special_slot_glows(stage: ValleyStage) -> void:
	var map := stage.layout.map
	for slot_key: Variant in map.special_slots:
		var idx := int(slot_key)
		if idx < 0 or idx >= map.slots.size():
			continue
		var kind := String((map.special_slots[slot_key] as Dictionary).get("kind", ""))
		var col := Color.TRANSPARENT
		match kind:
			"rune": col = Color("5ef2e6") * 0.38
			"amber": col = Color("ffbe42") * 0.42
			"forge": col = Color("ff7a38") * 0.44
			"sky": col = Color("9ce8ff") * 0.42
		if col.a > 0.0:
			stage.glow_pool(map.slots[idx], 2.0, col)
