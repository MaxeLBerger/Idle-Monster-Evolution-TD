class_name FxAssets
extends RefCounted
## Alle Texturen, Meshes und Materialien der Effekte, per Code erzeugt und nur einmal.

const DIGIT_SHADER := "res://assets/fx/digits.gdshader"
const GLYPHS := "0123456789k+"
const GLYPH_W := 40
const GLYPH_H := 56

static var _textures: Dictionary = {}
static var _meshes: Dictionary = {}
static var _materials: Dictionary = {}


## "glow", "orb", "puff", "star", "streak", "disc", "bubble", "drop", "digits", "vignette"
static func texture(kind: String) -> Texture2D:
	if not _textures.has(kind):
		match kind:
			"glow":
				_textures[kind] = _paint(64, 64, func(u: float, v: float) -> Color:
					var r := Vector2(u, v).length()
					return Color(1, 1, 1, pow(clampf(1.0 - r, 0.0, 1.0), 2.0)))
			"orb":
				_textures[kind] = _paint(64, 64, func(u: float, v: float) -> Color:
					var r := Vector2(u, v).length()
					var shine := clampf(1.0 - Vector2(u + 0.3, v + 0.34).length() * 2.2, 0.0, 1.0)
					var shade := lerpf(1.0, 0.72, clampf((v + u * 0.4) * 0.8, 0.0, 1.0))
					var c := Color(shade, shade, shade).lerp(Color.WHITE, shine)
					c.a = clampf((0.94 - r) * 14.0, 0.0, 1.0)
					return c)
			"puff":
				_textures[kind] = _paint(64, 64, func(u: float, v: float) -> Color:
					var a := 0.0
					for blob: Vector3 in [Vector3(0, 0.05, 0.82), Vector3(-0.46, 0.14, 0.46),
							Vector3(0.48, 0.16, 0.42), Vector3(-0.18, -0.38, 0.46), Vector3(0.3, -0.3, 0.44)]:
						var d := Vector2(u - blob.x, v - blob.y).length() / blob.z
						a = maxf(a, clampf((1.0 - d) * 1.5, 0.0, 1.0))
					var shade := lerpf(1.0, 0.8, clampf(v * 0.9 + 0.3, 0.0, 1.0))
					return Color(shade, shade, shade, a))
			"star":
				_textures[kind] = _paint(64, 64, func(u: float, v: float) -> Color:
					var x := absf(u)
					var y := absf(v)
					var arms := clampf(1.0 - (sqrt(x) + sqrt(y)), 0.0, 1.0) * 2.4
					var heart := pow(clampf(1.0 - Vector2(u, v).length() * 2.6, 0.0, 1.0), 1.5)
					return Color(1, 1, 1, clampf(arms + heart, 0.0, 1.0)))
			"streak":
				_textures[kind] = _paint(64, 32, func(u: float, v: float) -> Color:
					var along := clampf((1.0 - absf(u)) * 3.0, 0.0, 1.0)
					var across := pow(clampf(1.0 - absf(v), 0.0, 1.0), 1.4)
					return Color(1, 1, 1, along * across))
			"disc":
				_textures[kind] = _paint(64, 64, func(u: float, v: float) -> Color:
					var r := Vector2(u, v).length()
					return Color(1, 1, 1, clampf((1.0 - r) * 2.2, 0.0, 1.0)))
			"bubble":
				# Schleier: heller Rand, fast leere Mitte, ein Glanzlicht.
				_textures[kind] = _paint(96, 96, func(u: float, v: float) -> Color:
					var r := Vector2(u, v).length()
					var rim := clampf(1.0 - absf(r - 0.86) * 11.0, 0.0, 1.0)
					var film := 0.2 * clampf(r * r, 0.0, 1.0) if r < 0.9 else 0.0
					var shine := clampf(1.0 - Vector2(u + 0.42, v + 0.46).length() * 4.5, 0.0, 1.0)
					var c := Color.WHITE.lerp(Color(0.72, 0.86, 1.0), 1.0 - shine)
					c.a = clampf(maxf(rim, film) + shine * 0.9, 0.0, 1.0)
					return c)
			"drop":
				_textures[kind] = _paint(48, 48, func(u: float, v: float) -> Color:
					# Tautropfen: Kreis unten, Spitze oben, dunkle Kontur.
					var q := Vector2(u, v - 0.2)
					var d := q.length() - 0.58
					if q.y < 0.0:
						var t := clampf(-q.y / 1.0, 0.0, 1.0)
						d = minf(d, absf(q.x) - 0.58 * (1.0 - t) * (1.0 - t * 0.15))
						if q.y < -1.0:
							d = 1.0
					var shine := clampf(1.0 - Vector2(u + 0.2, v - 0.05).length() * 3.6, 0.0, 1.0)
					var fill := Color("2fbfd0").lerp(Color("c6fff2"), clampf(0.6 - v * 0.8, 0.0, 1.0))
					fill = fill.lerp(Color.WHITE, shine * 1.5)
					var c := Color("0f3f52").lerp(fill, clampf(-(d + 0.1) * 24.0, 0.0, 1.0))
					c.a = clampf(-d * 24.0, 0.0, 1.0)
					return c)
			"vignette":
				_textures[kind] = _paint(64, 64, func(u: float, v: float) -> Color:
					var r := Vector2(u, v).length() / 1.41421
					return Color(1, 1, 1, pow(clampf((r - 0.3) / 0.7, 0.0, 1.0), 1.5)))
			"digits":
				_textures[kind] = _digits()
	return _textures[kind]


## "quad", "ring", "ring_thin", "rock", "leaf", "spike"
static func mesh(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"quad":
				var quad := QuadMesh.new()
				quad.size = Vector2.ONE
				_meshes[kind] = quad
			"ring":
				_meshes[kind] = _ring(0.62, 0.86, 1.0, 36)
			"ring_thin":
				_meshes[kind] = _ring(0.86, 0.95, 1.0, 40)
			"rock":
				_meshes[kind] = _rock()
			"leaf":
				_meshes[kind] = _leaf()
			"spike":
				_meshes[kind] = _spike(5)
	return _meshes[kind]


static func material(kind: String) -> Material:
	if not _materials.has(kind):
		match kind:
			"glow":
				_materials[kind] = _flat("glow", true, false, 3)
			"flash":
				_materials[kind] = _flat("glow", true, true, 7)
			"spark":
				_materials[kind] = _flat("star", true, true, 6)
			"orb":
				_materials[kind] = _flat("orb", false, false, 2)
			"puff":
				_materials[kind] = _flat("puff", false, false, 0)
			"bubble":
				_materials[kind] = _flat("bubble", false, false, 1)
			"band":
				_materials[kind] = _flat("streak", false, false, 1)
			"streak":
				_materials[kind] = _flat("streak", true, false, 4)
			"ring":
				_materials[kind] = _flat("", true, false, -2)
			"decal":
				_materials[kind] = _flat("disc", false, false, -3)
			"solid":
				var solid := StandardMaterial3D.new()
				solid.vertex_color_use_as_albedo = true
				solid.vertex_color_is_srgb = true
				solid.roughness = 1.0
				solid.cull_mode = BaseMaterial3D.CULL_DISABLED
				# Etwas Eigenlicht, damit die kleinen Teile auch im Schatten farbig bleiben.
				solid.emission_enabled = true
				solid.emission = Color(0.09, 0.08, 0.1)
				_materials[kind] = solid
			"digits":
				var shader := ShaderMaterial.new()
				shader.shader = load(DIGIT_SHADER)
				shader.set_shader_parameter("atlas", texture("digits"))
				shader.set_shader_parameter("cells", float(GLYPHS.length()))
				shader.render_priority = 20
				_materials[kind] = shader
	return _materials[kind]


static func _flat(tex: String, additive: bool, on_top: bool, priority: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.no_depth_test = on_top
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.disable_receive_shadows = true
	m.disable_fog = true
	m.render_priority = priority
	if tex != "":
		m.albedo_texture = texture(tex)
	return m


## Malt ein Bild; die Funktion bekommt Koordinaten von -1 bis 1.
static func _paint(w: int, h: int, pixel: Callable) -> ImageTexture:
	var image := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			image.set_pixel(x, y, pixel.call((x + 0.5) / w * 2.0 - 1.0, (y + 0.5) / h * 2.0 - 1.0))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


## Flacher Ring in der XY-Ebene, außen und innen weich auslaufend.
static func _ring(inner: float, mid: float, outer: float, steps: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var radii: Array[float] = [inner, mid, outer]
	var alphas: Array[float] = [0.0, 1.0, 0.0]
	for i in steps:
		var a0 := TAU * i / steps
		var a1 := TAU * (i + 1) / steps
		for band in 2:
			var corners: Array = [[a0, band], [a0, band + 1], [a1, band + 1], [a0, band], [a1, band + 1], [a1, band]]
			for c: Array in corners:
				var r: int = c[1]
				st.set_color(Color(1, 1, 1, alphas[r]))
				st.add_vertex(Vector3(cos(c[0]), sin(c[0]), 0.0) * radii[r])
	return st.commit()


## Kantiger Brocken mit sichtbaren Facetten, Durchmesser rund 1.
static func _rock() -> ArrayMesh:
	var t := (1.0 + sqrt(5.0)) * 0.5
	var points: Array[Vector3] = [
		Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1),
	]
	var jitter: Array[float] = [1.0, 0.78, 0.9, 1.08, 0.82, 1.0, 1.12, 0.86, 0.95, 0.8, 1.05, 0.9]
	for i in points.size():
		points[i] = points[i].normalized() * 0.55 * jitter[i]
	var faces: Array[int] = [
		0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8,
		3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1,
	]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0, faces.size(), 3):
		_triangle(st, points[faces[i]], points[faces[i + 1]], points[faces[i + 2]], 1.0 - 0.14 * (i % 9) / 9.0)
	return st.commit()


## Spitzes Blatt mit leichtem Knick, Länge 1.
static func _leaf() -> ArrayMesh:
	var tip := Vector3(0, 0.5, 0)
	var stem := Vector3(0, -0.5, 0)
	var left := Vector3(-0.28, 0.02, 0.1)
	var right := Vector3(0.28, 0.02, 0.1)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_triangle(st, tip, left, stem, 1.0)
	_triangle(st, tip, stem, right, 0.84)
	return st.commit()


## Kegel mit Fuß im Ursprung, Länge 1 nach +Y, Fußbreite 1. Ranken, Wurzeln, Steinzacken.
static func _spike(sides: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in sides:
		var a0 := TAU * i / sides
		var a1 := TAU * (i + 1) / sides
		var p0 := Vector3(cos(a0), 0.0, sin(a0)) * 0.5
		var p1 := Vector3(cos(a1), 0.0, sin(a1)) * 0.5
		_triangle(st, p0, p1, Vector3(0, 1, 0), 1.0 - 0.18 * (i % 2))
	return st.commit()


static func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, shade: float) -> void:
	var normal := (c - a).cross(b - a).normalized()
	for p: Vector3 in [a, b, c]:
		st.set_color(Color(shade, shade, shade))
		st.set_normal(normal)
		st.add_vertex(p)


## Eigene, runde Ziffern mit Kontur: Rot = Füllung, Alpha = Kontur samt Füllung.
static func _digits() -> ImageTexture:
	var glyphs: Array = _strokes()
	var image := Image.create_empty(GLYPH_W * GLYPHS.length(), GLYPH_H, false, Image.FORMAT_RGBA8)
	var origin := Vector2(8, 9)
	var span := Vector2(GLYPH_W - 16, GLYPH_H - 18)
	for g in GLYPHS.length():
		var segments: PackedVector2Array = PackedVector2Array()
		for line: Array in glyphs[g]:
			for i in line.size() - 1:
				segments.append(origin + (line[i] as Vector2) * span)
				segments.append(origin + (line[i + 1] as Vector2) * span)
		for y in GLYPH_H:
			for x in GLYPH_W:
				var p := Vector2(x + 0.5, y + 0.5)
				var d := 1000.0
				for s in range(0, segments.size(), 2):
					var a := segments[s]
					var ab := segments[s + 1] - a
					var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
					d = minf(d, p.distance_squared_to(a + ab * t))
				d = sqrt(d)
				image.set_pixel(g * GLYPH_W + x, y,
						Color(clampf(4.4 - d, 0.0, 1.0), 0.0, 0.0, clampf(8.0 - d, 0.0, 1.0)))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


static func _strokes() -> Array:
	var six: Array = [Vector2(.72, .08), Vector2(.45, .17), Vector2(.27, .4), Vector2(.2, .66), Vector2(.29, .9),
		Vector2(.5, 1.0), Vector2(.72, .91), Vector2(.8, .72), Vector2(.71, .55), Vector2(.5, .48),
		Vector2(.31, .54), Vector2(.21, .68)]
	var nine: Array = six.map(func(p: Vector2) -> Vector2: return Vector2.ONE - p)
	return [
		[_oval(Vector2(.5, .5), Vector2(.34, .5))],
		[[Vector2(.24, .2), Vector2(.58, 0), Vector2(.58, 1)]],
		[[Vector2(.18, .24), Vector2(.3, .05), Vector2(.52, 0), Vector2(.74, .08), Vector2(.82, .26),
			Vector2(.74, .45), Vector2(.18, 1), Vector2(.86, 1)]],
		[[Vector2(.19, .09), Vector2(.45, 0), Vector2(.71, .07), Vector2(.79, .24), Vector2(.68, .41),
			Vector2(.44, .47), Vector2(.71, .54), Vector2(.83, .74), Vector2(.72, .93), Vector2(.45, 1),
			Vector2(.18, .9)]],
		[[Vector2(.66, 1), Vector2(.66, 0), Vector2(.12, .7), Vector2(.9, .7)]],
		[[Vector2(.78, 0), Vector2(.28, 0), Vector2(.23, .47), Vector2(.5, .39), Vector2(.73, .47),
			Vector2(.83, .69), Vector2(.73, .91), Vector2(.48, 1), Vector2(.18, .91)]],
		[six],
		[[Vector2(.16, 0), Vector2(.84, 0), Vector2(.42, 1)]],
		[_oval(Vector2(.5, .25), Vector2(.26, .25)), _oval(Vector2(.5, .74), Vector2(.33, .26))],
		[nine],
		[[Vector2(.22, 0), Vector2(.22, 1)], [Vector2(.78, .34), Vector2(.23, .7)], [Vector2(.45, .56), Vector2(.8, 1)]],
		[[Vector2(.5, .22), Vector2(.5, .78)], [Vector2(.12, .5), Vector2(.88, .5)]],
	]


static func _oval(center: Vector2, radius: Vector2) -> Array:
	var out: Array = []
	for i in 17:
		var a := TAU * i / 16.0
		out.append(center + Vector2(cos(a), sin(a)) * radius)
	return out
