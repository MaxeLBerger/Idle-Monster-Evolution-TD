class_name ValleyStage
extends RefCounted
## Gemeinsames Handwerkszeug beim Aufbau: Wurzelknoten, Plan, Materialien und gebündelte Instanzen.

const SHADERS := "res://assets/world/shaders/"
const CHUNK := Vector2(13.0, 9.5)
const CHUNK_VERTICES := 400

var root: Node3D
var layout: ValleyLayout
var theme: ValleyTheme
var low: bool
var calm: bool
var rng := RandomNumberGenerator.new()
var noise_tex: ImageTexture
var prop_mat: ShaderMaterial
var grass_mat: ShaderMaterial

var _batches: Dictionary = {}
## Lichtpfützen am Boden: [Ort, Radius, Farbe].
var _pools: Array = []


func _init(p_root: Node3D, p_layout: ValleyLayout, p_low: bool, p_calm: bool) -> void:
	root = p_root
	layout = p_layout
	theme = layout.theme
	low = p_low
	calm = p_calm
	rng.seed = 2026 + (hash(layout.map.id) & 0xffff)
	noise_tex = ValleyGround.noise_texture()
	var wind := 0.3 if calm else 1.0
	prop_mat = material("prop", {"wind": wind})
	grass_mat = material("grass", {"wind": wind})


## Neues Shader-Material; die Rauschtextur bekommt jedes, ob es sie braucht oder nicht.
func material(shader: String, params: Dictionary = {}) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADERS + shader + ".gdshader")
	mat.set_shader_parameter("noise_tex", noise_tex)
	for key: String in params:
		mat.set_shader_parameter(key, params[key])
	return mat


func add(mesh: Mesh, mat: Material, at: Transform3D = Transform3D.IDENTITY, shadows: bool = true) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.transform = at
	if not shadows:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)
	return node


## Merkt eine Instanz für ein gemeinsames MultiMesh vor.
func place(mesh: Mesh, at: Transform3D, tint: Color = Color.WHITE, mat: Material = null, shadows: bool = true) -> void:
	# Seitlich und hinten getrennt: was nicht im Bild ist, wird dann gar nicht gezeichnet.
	var chunk := Vector2i.ZERO
	# Nur große Modelle lohnen die Aufteilung, Kleinzeug bliebe sonst viele Zeichenaufrufe.
	if (mesh as ArrayMesh).surface_get_array_len(0) > CHUNK_VERTICES:
		chunk = Vector2i(signi(int(at.origin.x / CHUNK.x)), 0 if at.origin.z > -CHUNK.y else 1)
	var key := "%d/%d/%s" % [mesh.get_instance_id(), int(shadows), chunk]
	if not _batches.has(key):
		_batches[key] = {"mesh": mesh, "mat": mat if mat != null else prop_mat, "at": [], "tint": [], "shadows": shadows}
	_batches[key]["at"].append(at)
	_batches[key]["tint"].append(tint)


## Instanz am Boden, gedreht und skaliert.
func plant(mesh: Mesh, p: Vector2, scale: float, turn: float, tint: Color = Color.WHITE, mat: Material = null,
		shadows: bool = true, lift: float = 0.0) -> void:
	var basis := Basis(Vector3.UP, turn).scaled(Vector3.ONE * scale)
	place(mesh, Transform3D(basis, Vector3(p.x, layout.height(p.x, p.y) + lift, p.y)), tint, mat, shadows)


func vary(amount: float = 0.07) -> Color:
	var v := 1.0 + rng.randf_range(-amount, amount)
	var warm := rng.randf_range(-amount, amount) * 0.6
	return Color(v + warm, v, v - warm)


func flush() -> void:
	for key: String in _batches:
		var batch: Dictionary = _batches[key]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_colors = true
		multi.mesh = batch["mesh"]
		multi.instance_count = batch["at"].size()
		for i in multi.instance_count:
			multi.set_instance_transform(i, batch["at"][i])
			multi.set_instance_color(i, batch["tint"][i])
		var node := MultiMeshInstance3D.new()
		node.multimesh = multi
		node.material_override = batch["mat"]
		if not batch["shadows"]:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(node)
	_batches.clear()


## Merkt einen farbigen Lichtschein am Boden vor (billiger als echte Lampen).
func glow_pool(p: Vector2, radius: float, color: Color) -> void:
	_pools.append([p, radius, color])


## Alle Lichtpfützen als kleine Textur über ValleyGround.AREA, oder null ohne Lichter.
func pool_map() -> ImageTexture:
	if _pools.is_empty():
		return null
	var area := ValleyGround.AREA
	var scale := 3.0
	var image := Image.create_empty(int(area.size.x * scale), int(area.size.y * scale), false, Image.FORMAT_RGB8)
	for pool: Array in _pools:
		var p: Vector2 = pool[0]
		var radius: float = pool[1]
		var color: Color = pool[2]
		var lo := Vector2i((p - Vector2(radius, radius) - area.position) * scale)
		var hi := Vector2i((p + Vector2(radius, radius) - area.position) * scale)
		for j in range(maxi(lo.y, 0), mini(hi.y + 1, image.get_height())):
			for i in range(maxi(lo.x, 0), mini(hi.x + 1, image.get_width())):
				var at := area.position + Vector2(i + 0.5, j + 0.5) / scale
				var fade := clampf(1.0 - at.distance_to(p) / radius, 0.0, 1.0)
				if fade > 0.0:
					var add := color * (fade * fade)
					var old := image.get_pixel(i, j)
					image.set_pixel(i, j, Color(minf(old.r + add.r, 1.0), minf(old.g + add.g, 1.0), minf(old.b + add.b, 1.0)))
	return ImageTexture.create_from_image(image)


## Schwebende Lichtpunkte. Jede Stelle bekommt Phase, Tempo, Weite und Helligkeit.
func motes(points: PackedVector3Array, size: float, tint: Color, energy: float, rise: float = 0.0, wander: float = 0.8) -> MultiMeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	multi.mesh = quad
	multi.instance_count = points.size()
	for i in points.size():
		multi.set_instance_transform(i, Transform3D(Basis.IDENTITY, points[i]))
		multi.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf_range(0.5, 1.0), rng.randf_range(0.65, 1.0)))
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = material("motes", {"tint": tint, "energy": energy, "rise": rise, "wander": wander * (0.4 if calm else 1.0)})
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-50, -5, -40), Vector3(100, 20, 80))
	root.add_child(node)
	return node


## Schmetterlinge an den gegebenen Stellen.
func butterflies(points: PackedVector3Array) -> void:
	var kit := MeshKit.new()
	for side: float in [-1.0, 1.0]:
		var root_front := Vector3(0, 0, 0.05)
		var root_back := Vector3(0, 0, -0.04)
		kit.tri(root_front, Vector3(side * 0.15, 0, 0.09), Vector3(side * 0.12, 0, -0.01), Color.WHITE)
		kit.tri(root_front, Vector3(side * 0.12, 0, -0.01), root_back, Color.WHITE)
		kit.tri(root_back, Vector3(side * 0.09, 0, -0.02), Vector3(side * 0.07, 0, -0.09), Color(0.6, 0.6, 0.6))
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.use_custom_data = true
	multi.mesh = kit.mesh()
	multi.instance_count = points.size()
	var colors := theme.butterflies
	for i in points.size():
		multi.set_instance_transform(i, Transform3D(Basis.IDENTITY, points[i]))
		multi.set_instance_color(i, (colors[i % colors.size()] as Color).srgb_to_linear())
		multi.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), 0.0))
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = material("butterfly", {"wander": 0.35 if calm else 1.0, "glow": theme.butterfly_glow})
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 4.0
	root.add_child(node)


## Nebel- oder Gischtschwade.
func puff(at: Vector3, size: Vector2, tint: Color, drift: float = 0.45, speed: float = 0.35) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var mat := material("mist", {"tint": tint, "drift": drift, "speed": speed * (0.4 if calm else 1.0)})
	var node := add(quad, mat, Transform3D(Basis.IDENTITY.scaled(Vector3(size.x, size.y, 1.0)), at), false)
	node.extra_cull_margin = 2.0
