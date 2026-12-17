class_name ValleyBackdrop
extends RefCounted
## Himmel, Licht, Dunst, ferne Gipfel, Wolkenmeer und Glühwürmchen.


static func build(stage: ValleyStage) -> void:
	_environment(stage)
	_lights(stage)
	if not CampaignLandscape.DECKS.has(stage.theme.biome):
		_distance(stage)
	_fireflies(stage)


static func _environment(stage: ValleyStage) -> void:
	var theme := stage.theme
	var sky := Sky.new()
	sky.sky_material = stage.material("sky", theme.sky)
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = theme.ambient
	env.ambient_light_energy = theme.ambient_energy
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = theme.exposure
	env.tonemap_white = 6.0
	env.glow_enabled = true
	env.glow_intensity = theme.glow_intensity
	env.glow_strength = 0.95
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = theme.glow_threshold
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = theme.fog_color
	env.fog_light_energy = 0.95
	env.fog_depth_begin = theme.fog_begin
	env.fog_depth_end = theme.fog_end
	env.fog_density = theme.fog_density
	env.fog_sky_affect = 0.0
	env.adjustment_enabled = true
	env.adjustment_saturation = theme.saturation
	env.adjustment_contrast = theme.contrast
	if not stage.low and RenderingServer.get_current_rendering_method() == "forward_plus":
		env.ssao_enabled = true
		env.ssao_radius = 0.9
		env.ssao_intensity = 2.0
		env.ssao_power = 1.4
	var node := WorldEnvironment.new()
	node.environment = env
	stage.root.add_child(node)


static func _lights(stage: ValleyStage) -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sonne"
	var theme := stage.theme
	sun.rotation_degrees = theme.sun_rotation
	sun.light_color = theme.sun_color
	sun.light_energy = theme.sun_energy
	sun.shadow_enabled = true
	sun.shadow_blur = 1.3
	sun.directional_shadow_max_distance = 62.0 if stage.low else 85.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if stage.low else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1 = 0.45
	sun.directional_shadow_blend_splits = not stage.low
	stage.root.add_child(sun)
	# Kühles Gegenlicht vom Himmel, damit Schatten nie grau werden.
	var fill := DirectionalLight3D.new()
	fill.name = "Himmelslicht"
	fill.rotation_degrees = Vector3(-28, 125, 0)
	fill.light_color = theme.fill_color
	fill.light_energy = theme.fill_energy
	fill.light_specular = 0.0
	fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	stage.root.add_child(fill)
	if theme.front_energy > 0.0:
		var front := DirectionalLight3D.new()
		front.name = "Vorderlicht"
		front.rotation_degrees = Vector3(-22, 14, 0)
		front.light_color = theme.front_color
		front.light_energy = theme.front_energy
		front.light_specular = 0.0
		front.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		stage.root.add_child(front)


static func _distance(stage: ValleyStage) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	var kit := MeshKit.new()
	var rock := [Color("385f6c"), Color("464d80"), Color("5a548a"), Color("cdadbf")]
	var wood := [Color("2f5560"), Color("35636a"), Color("437270"), Color("5f8f7c")]
	# Höhenzug und zwei Bergketten: [Tiefe, Gipfelhöhe, Breite, Abstand, Nähe, Farben].
	for chain: Array in [[-37.0, -8.6, 8.0, 8.5, 1.0, wood], [-54.0, -15.5, 13.0, 15.0, 0.75, rock], [-80.0, -24.0, 19.0, 17.0, 0.0, rock]]:
		var x := -95.0
		while x < 95.0:
			var forest: bool = chain[5] == wood
			var sway := 0.4 if forest else 1.0
			var peak := Vector3(x + rng.randf_range(-4, 4), float(chain[1]) + rng.randf_range(-4.5, 3.5) * sway,
					float(chain[0]) + rng.randf_range(-5, 5) * sway)
			# Im Mondhain bleibt in der Mitte eine Senke, in der der Mond steht.
			if stage.theme.kind == ValleyTheme.Kind.MOONGROVE:
				peak.y -= 9.0 * (1.0 - smoothstep(7.0, 20.0, absf(peak.x)))
			var radius := float(chain[2]) * rng.randf_range(0.75, 1.25)
			_peak(kit, peak, radius, float(chain[4]), chain[5], rng)
			if forest:
				_firs(kit, peak, radius, rng)
			x += float(chain[3]) * rng.randf_range(0.6, 1.15)
	var mat := stage.material("far", {"fade_from": -34.0, "fade_to": -17.0, "haze": stage.theme.far_haze, "tint": stage.theme.far_tint})
	stage.add(kit.mesh(), mat, Transform3D.IDENTITY, false)
	var sea := PlaneMesh.new()
	sea.size = Vector2(300, 78)
	var clouds := stage.material("cloudsea", {"deep": stage.theme.cloud_deep, "crest": stage.theme.cloud_crest})
	stage.add(sea, clouds, Transform3D(Basis.IDENTITY, Vector3(0, -33.0, -50.0)), false)


## Zackige Tannensilhouetten auf dem Höhenzug.
static func _firs(kit: MeshKit, top: Vector3, radius: float, rng: RandomNumberGenerator) -> void:
	for i in 16:
		var off := rng.randf_range(-1.0, 1.0)
		var at := top + Vector3(off * radius * 0.75, -absf(off) * radius * 0.55 - rng.randf_range(0.3, 1.2), rng.randf_range(0.2, 2.6))
		var h := rng.randf_range(1.5, 2.8)
		var color := Color("2c5560").lerp(Color("417268"), rng.randf())
		for k in 3:
			var a := -PI * 0.5 + TAU * k / 3.0
			var b := -PI * 0.5 + TAU * (k + 1) / 3.0
			_face(kit, at + Vector3(cos(a) * h * 0.3, 0, -sin(a) * h * 0.3), at + Vector3(cos(b) * h * 0.3, 0, -sin(b) * h * 0.3),
					at + Vector3(0, h, 0), color, at, 1.0)


static func _peak(kit: MeshKit, top: Vector3, radius: float, near: float, colors: Array, rng: RandomNumberGenerator) -> void:
	var sides := 9
	var base_y := -40.0
	var rings: Array[PackedVector3Array] = []
	var turn := rng.randf() * TAU
	for level: Array in [[0.0, 1.45], [0.42, 0.92], [0.68, 0.55], [0.86, 0.24]]:
		var ring := PackedVector3Array()
		for i in sides:
			var a := turn - TAU * i / sides
			var r: float = radius * float(level[1]) * rng.randf_range(0.7, 1.3)
			var y := lerpf(base_y, top.y, float(level[0])) + rng.randf_range(-1.4, 1.4) * (1.0 - float(level[0]) * 0.6)
			ring.append(Vector3(top.x + cos(a) * r, y, top.z + sin(a) * r * 0.55))
		rings.append(ring)
	for level in 3:
		for i in sides:
			var j := (i + 1) % sides
			var color: Color = colors[level + (1 if level == 2 and i % 3 == 0 else 0)]
			color.a = near
			_face(kit, rings[level][i], rings[level][j], rings[level + 1][j], color, top, near)
			_face(kit, rings[level][i], rings[level + 1][j], rings[level + 1][i], color, top, near)
	for i in sides:
		_face(kit, rings[3][i], rings[3][(i + 1) % sides], top, colors[3], top, near)


static func _face(kit: MeshKit, a: Vector3, b: Vector3, c: Vector3, color: Color, peak: Vector3, near: float) -> void:
	var out := (a + b + c) / 3.0 - Vector3(peak.x, (a.y + b.y + c.y) / 3.0, peak.z)
	# Das Windgewicht dient hier als Nähe; MeshKit setzt Alpha aus sway.
	kit.sway = near
	kit.sway_from = -1000.0
	kit.sway_to = -999.0
	if (b - a).cross(c - a).dot(out + Vector3(0, 0.5, 0)) >= 0.0:
		kit.tri(a, b, c, color)
	else:
		kit.tri(a, c, b, color)


static func _fireflies(stage: ValleyStage) -> void:
	var layout := stage.layout
	var rng := stage.rng
	var points := PackedVector3Array()
	var wanted := stage.theme.firefly_count
	if stage.low:
		wanted /= 2
	var tries := 0
	while points.size() < wanted and tries < 2000:
		tries += 1
		var p := Vector2(rng.randf_range(-20, 20), rng.randf_range(-13, 12))
		if layout.outside_distance(p) <= 0.0 and layout.path_distance(p) < 2.4:
			continue
		var h := layout.height(p.x, p.y)
		if h < -0.6:
			continue
		points.append(Vector3(p.x, h + rng.randf_range(0.4, 1.9), p.y))
	stage.motes(points, 0.26, stage.theme.firefly, 2.8, 0.0, 0.85)
