class_name ValleySpring
extends Node3D
## Die Quelle am Wegende: Becken, Kristalle, schwebender Tautropfen, Licht und aufsteigende Funken.

var strength: float = 1.0

var _gem: Node3D
var _light: OmniLight3D
var _water: ShaderMaterial
var _beam: ShaderMaterial
var _sparks: ShaderMaterial
var _time: float = 0.0
var _flash: float = 0.0
var _calm: bool = false


func build(stage: ValleyStage) -> void:
	var layout := stage.layout
	_calm = stage.calm
	position = Vector3(layout.spring.x, 0.0, layout.spring.y)
	var rng := stage.rng
	var kit := MeshKit.new()
	var entry := (-layout.spring_dir).angle()
	var inflow := entry + PI
	if layout.stream_in.size() > 1:
		inflow = (layout.stream_in[layout.stream_in.size() - 3] - layout.spring).angle()
	var outflow := entry + PI
	if layout.stream_out.size() > 1:
		outflow = (layout.stream_out[2] - layout.spring).angle()
	var radius := layout.spring_radius
	# Ein kleines Becken (Quelle mitten im Feld) bleibt ohne äußere Stufe, damit die Bauplätze Luft haben.
	var roomy := radius > 1.8
	# Gemauertes Becken: Stufe und Kranz aus behauenen Blöcken; zum Weg hin eine Schwelle, an den Bächen Lücken.
	kit.disc(Vector3(0, -0.05, 0), radius, 24, Color("3f8f98"))
	var steps := 24
	for i in steps:
		var a := TAU * (i + 0.5) / steps
		if not roomy or absf(angle_difference(a, inflow)) < 0.36 or absf(angle_difference(a, outflow)) < 0.36:
			continue
		var color := Color("cfc3ae").lerp(Color("aea3ac"), rng.randf())
		kit.box(Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a), 0, sin(a)) * (radius + 0.42) + Vector3(0, 0.02, 0)),
				Vector3(0.42, 0.16, TAU * (radius + 0.42) / steps - 0.06), color, rng, 0.02)
	var count := 18
	for i in count:
		var a := TAU * (i + 0.5) / count
		if absf(angle_difference(a, inflow)) < 0.34 or absf(angle_difference(a, outflow)) < 0.34:
			continue
		var low := absf(angle_difference(a, entry)) < 0.6
		var dir := Vector3(cos(a), 0, sin(a))
		var high := 0.2 if low else 0.46
		var color := Color("e9ddc4").lerp(Color("cabdbb"), rng.randf())
		var turn := Basis(Vector3.UP, -a)
		kit.box(Transform3D(turn, dir * radius + Vector3(0, high * 0.5 - 0.02, 0)), Vector3(0.4, high, TAU * radius / count - 0.07),
				color, rng, 0.018)
		if not low:
			kit.box(Transform3D(turn, dir * radius + Vector3(0, high + 0.02, 0)), Vector3(0.47, 0.09, TAU * radius / count - 0.12),
					color.lightened(0.12), rng, 0.012)
			kit.glow = 1.0
			kit.box(Transform3D(turn, dir * (radius + 0.215) + Vector3(0, 0.2, 0)), Vector3(0.03, 0.17, 0.08), ValleyProps.RUNE)
			kit.glow = 0.0
			if i % 4 == 1:
				kit.blob(dir * (radius + 0.12) + Vector3(0, high + 0.05, 0), Vector3(0.22, 0.09, 0.22), Color("a3c255"), Color("6d9543"),
						rng, 0.3, 1, 0.3)
	# Vier Obelisken im Halbrund hinter dem Becken.
	var tall := ValleyProps.obelisk(70, 2.2)
	var short := ValleyProps.obelisk(71, 1.5)
	for a: float in [-2.6, -2.05, -1.05, -0.5]:
		var at := layout.spring + Vector2(cos(a), sin(a)) * (radius + 1.05)
		if layout.water_distance(at) > 0.95 and layout.path_distance(at) > 1.4 and layout.slot_distance(at) > 1.6:
			stage.plant(tall if absf(a + 1.55) < 0.6 else short, at, 1.0, (-PI / 2.0 - a) * 0.3)
	# Fels in der Mitte mit Kristallen.
	kit.blob(Vector3(0, 0.14, -0.1), Vector3(0.8, 0.44, 0.72), Color("b9b0a8"), Color("7d7688"), rng, 0.25, 1, 0.1)
	for c: Array in [[Vector3(0, 0.35, -0.12), Vector3(0.02, 1.0, -0.05), 1.65, 0.27], [Vector3(0.36, 0.3, 0.02), Vector3(0.45, 1.0, 0.15), 1.0, 0.17],
			[Vector3(-0.38, 0.28, -0.04), Vector3(-0.5, 1.0, 0.05), 0.9, 0.16], [Vector3(-0.08, 0.3, 0.32), Vector3(-0.15, 1.0, 0.55), 0.65, 0.12],
			[Vector3(0.2, 0.3, -0.38), Vector3(0.2, 1.0, -0.6), 0.8, 0.13]]:
		_crystal(kit, c[0], (c[1] as Vector3).normalized(), c[2], c[3])
	stage.add(kit.mesh(), stage.prop_mat, transform)

	_water = stage.material("water", {
		"radial": true, "flow": 0.6, "glow": 0.5, "froth": 0.0, "rings": 1.0,
		"deep": Color("c4fff2"), "shallow": Color("2fa6c2"),
	})
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 28:
		for corner: int in [0, 2, 1]:
			var a := TAU * (i + (1 if corner == 2 else 0)) / 28.0
			var r := 0.0 if corner == 0 else radius - 0.12
			st.set_uv(Vector2(0.0 if corner == 0 else 1.0, a / TAU))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(cos(a) * r, 0.14, sin(a) * r))
	_add_child_mesh(st.commit(), _water, Vector3.ZERO)

	# Schwebender Tautropfen.
	_gem = Node3D.new()
	_gem.position = Vector3(0, 2.75, -0.14)
	_gem.scale = Vector3.ONE * 1.45
	add_child(_gem)
	var drop := MeshKit.new()
	drop.glow = 0.75
	var rim := PackedVector3Array()
	for i in 6:
		var a := TAU * i / 6.0
		rim.append(Vector3(cos(a) * 0.24, 0.0, sin(a) * 0.24))
	for i in 6:
		var j := (i + 1) % 6
		drop.tri(rim[i], Vector3(0, 0.46, 0), rim[j], MeshKit.shade(Color("9ff0e4"), 0.82 + 0.18 * (i % 2)))
		drop.tri(rim[j], Vector3(0, -0.27, 0), rim[i], MeshKit.shade(Color("6fd4d8"), 0.8 + 0.2 * (i % 2)))
	var gem_mesh := MeshInstance3D.new()
	gem_mesh.mesh = drop.mesh()
	gem_mesh.material_override = stage.prop_mat
	gem_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_gem.add_child(gem_mesh)
	stage.puff(position + Vector3(0, 2.8, -0.14), Vector2(2.6, 2.6), Color(0.62, 0.96, 0.9, 0.34), 0.02, 0.8)
	stage.puff(position + Vector3(0, 0.55, 0.2), Vector2(5.6, 2.2), Color(0.7, 1.0, 0.93, 0.12), 0.2, 0.5)

	var beam := CylinderMesh.new()
	beam.top_radius = 1.7
	beam.bottom_radius = 0.95
	beam.height = 6.0
	beam.radial_segments = 20
	beam.cap_top = false
	beam.cap_bottom = false
	_beam = stage.material("beam", {"strength": 0.28})
	_add_child_mesh(beam, _beam, Vector3(0, 3.1, 0))

	_light = OmniLight3D.new()
	_light.light_color = Color("8ef0e2")
	_light.light_energy = 1.8
	_light.omni_range = 8.5
	_light.position = Vector3(0, 1.5, 0.3)
	add_child(_light)

	var points := PackedVector3Array()
	for i in (14 if stage.low else 30):
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * (radius - 0.3)
		points.append(position + Vector3(cos(a) * r, 0.2, sin(a) * r))
	_sparks = stage.motes(points, 0.2, Color("b8fff0"), 2.4, 2.8, 0.35).material_override


## 1: unversehrt, 0: erloschen. Für spätere Anbindung an die Leben der Quelle.
func set_strength(ratio: float) -> void:
	strength = clampf(ratio, 0.0, 1.0)
	_water.set_shader_parameter("glow", 0.06 + 0.36 * strength)
	_beam.set_shader_parameter("strength", 0.28 * strength)
	_sparks.set_shader_parameter("energy", 0.6 + 1.8 * strength)


func flash() -> void:
	_flash = 0.35 if _calm else 1.0


func _process(delta: float) -> void:
	_time += delta
	_flash = maxf(0.0, _flash - delta * 2.0)
	var speed := 0.4 if _calm else 1.0
	_gem.position.y = 2.75 + sin(_time * 1.4) * 0.14 * speed
	_gem.rotation.y += delta * 0.6 * speed
	_light.light_energy = (0.5 + 1.3 * strength) * (1.0 + 0.1 * sin(_time * 1.7)) + _flash * 2.5


func _add_child_mesh(mesh: Mesh, mat: Material, at: Vector3) -> void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = at
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _crystal(kit: MeshKit, base: Vector3, axis: Vector3, length: float, radius: float) -> void:
	kit.glow = 0.28
	var tip := base + axis * length
	var neck := base + axis * length * 0.74
	kit.tube(PackedVector3Array([base, neck]), PackedFloat32Array([radius * 0.82, radius]), 6, Color("7fdde0"), false)
	var side := axis.cross(Vector3.FORWARD).normalized()
	var other := axis.cross(side).normalized()
	for i in 6:
		var a := TAU * i / 6.0
		var b := TAU * (i + 1) / 6.0
		var p := neck + (side * cos(a) + other * sin(a)) * radius
		var q := neck + (side * cos(b) + other * sin(b)) * radius
		var n := (q - p).cross(tip - p)
		var color := MeshKit.shade(Color("b6fbf0"), 0.82 + 0.16 * (i % 3) * 0.5)
		if n.dot((p + q) * 0.5 - base - axis * length * 0.7) >= 0.0:
			kit.tri(p, q, tip, color)
		else:
			kit.tri(q, p, tip, color)
	kit.glow = 0.0
