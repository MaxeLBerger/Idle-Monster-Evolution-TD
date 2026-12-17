class_name FigureLook
extends RefCounted
## Alle Materialien und Hilfsmeshes der Figuren, einmal gebaut und von allen geteilt.

static var _cache: Dictionary = {}


static func solid() -> ShaderMaterial:
	return _material("solid", "figur")


## Wie solid(), dazu kräftigerer Saum und dunkler Umriss: für Monster auf dem Spielfeld.
static func solid_field() -> ShaderMaterial:
	if not _cache.has("field_ready"):
		var body := _material("field", "figur_feld")
		var line := _material("outline", "umriss")
		line.render_priority = -1
		body.next_pass = line
		_cache["field_ready"] = body
	return _cache["field_ready"]


## Nebelkörper: zuerst nur Tiefe, dann Farbe (siehe nebel_tiefe.gdshader).
static func ghost() -> ShaderMaterial:
	if not _cache.has("ghost"):
		var depth := _material("ghost_depth", "nebel_tiefe")
		depth.render_priority = -1
		depth.next_pass = _material("ghost_color", "nebel")
		_cache["ghost"] = depth
	return _cache["ghost"]


## Die Seifenhaut darf den Kern nicht in der Tiefenkarte verdecken.
static func film() -> ShaderMaterial:
	var mat := _material("film", "nebel")
	mat.render_priority = 1
	return mat


static func ember() -> ShaderMaterial:
	return _material("ember", "glut")


static func health_bar() -> ShaderMaterial:
	var m := _material("bar", "balken")
	m.render_priority = 10
	return m


## mode: 0 Schatten, 1 Reichweite, 2 Stärkung.
static func ground(mode: int) -> ShaderMaterial:
	var m := _material("ground%d" % mode, "boden")
	m.set_shader_parameter("mode", mode)
	m.render_priority = -2
	return m


static func shield() -> ShaderMaterial:
	var m := _material("shield", "schild")
	m.render_priority = 1
	return m


## Kuppel mit Radius 1, wird je Figur auf ihre Maße gezogen.
static func shield_mesh() -> SphereMesh:
	if not _cache.has("dome"):
		var sphere := SphereMesh.new()
		sphere.radius = 1.0
		sphere.height = 2.0
		sphere.radial_segments = 20
		sphere.rings = 10
		_cache["dome"] = sphere
	return _cache["dome"]


## Wurzeln, die aus dem Boden greifen, für den Radius 1.
static func roots() -> ArrayMesh:
	if not _cache.has("roots"):
		var m := FigureMesh.new()
		var wood := Color("7a5233")
		var leaf := Color("6fbf4a")
		for i in 6:
			var a := TAU * i / 6.0 + 0.3
			var out := Vector3(sin(a), 0, cos(a))
			var side := out.cross(Vector3.UP)
			var tall := 0.75 + 0.2 * (i % 3)
			var top := out * 0.62 + side * 0.28 + Vector3(0, tall, 0)
			m.tube([out * 1.25, out * 1.05 + side * 0.08 + Vector3(0, tall * 0.55, 0), out * 0.88 + side * 0.2 + Vector3(0, tall * 0.95, 0), top],
					[0.17, 0.12, 0.075, 0.015], wood, {"end": wood.lightened(0.25), "sides": 6})
			m.leaf(out * 0.95 + side * 0.15 + Vector3(0, tall * 0.8, 0), out * 1.32 + side * 0.3 + Vector3(0, tall * 1.02, 0), 0.13, leaf, {"glow": 0.12})
		_cache["roots"] = m.bake()
	return _cache["roots"]


## Schwebende Krone für Stärke 4 und 5, Radius 1.
static func crown() -> ArrayMesh:
	if not _cache.has("crown"):
		var m := FigureMesh.new()
		var gold := Color("ffc93c")
		var ring: Array = []
		var thick: Array = []
		for i in 13:
			var a := TAU * i / 12.0
			ring.append(Vector3(sin(a), 0, cos(a)))
			thick.append(0.17)
		m.tube(ring, thick, gold, {"glow": 0.22, "gloss": 0.8, "sides": 6, "steps": 1})
		for i in 6:
			var a := TAU * i / 6.0
			var at := Vector3(sin(a), 0, cos(a))
			m.crystal(at, at * 1.12 + Vector3(0, 0.95 if i % 2 == 0 else 0.62, 0), 0.24, gold, {"glow": 0.35, "sides": 5})
			m.ball(at * 1.16 + Vector3(0, 0.98 if i % 2 == 0 else 0.66, 0), Vector3.ONE * 0.13, Color("fff2b0"), {"glow": 0.8, "seg": 7, "rings": 5})
		_cache["crown"] = m.bake()
	return _cache["crown"]


## Kranz aus Lichtsplittern für Stärke 5, Radius 1.
static func halo() -> ArrayMesh:
	if not _cache.has("halo"):
		var m := FigureMesh.new()
		for i in 8:
			var a := TAU * i / 8.0
			var at := Vector3(sin(a), 0, cos(a))
			var color := Color("fff0a8") if i % 2 == 0 else Color("cfe0ff")
			var tall := 0.3 if i % 2 == 0 else 0.19
			m.crystal(at + Vector3(0, -tall, 0), at + Vector3(0, tall, 0), 0.1, color, {"glow": 0.8, "sides": 4})
			m.crystal(at + Vector3(0, tall * 0.4, 0), at + Vector3(0, -tall, 0), 0.085, color, {"glow": 0.8, "sides": 4})
		_cache["halo"] = m.bake()
	return _cache["halo"]


static func ground_quad() -> PlaneMesh:
	if not _cache.has("quad"):
		var q := PlaneMesh.new()
		q.size = Vector2(2.0, 2.0)
		_cache["quad"] = q
	return _cache["quad"]


static func bar_quad() -> QuadMesh:
	if not _cache.has("bar_quad"):
		var q := QuadMesh.new()
		q.size = Vector2(0.95, 0.16)
		_cache["bar_quad"] = q
	return _cache["bar_quad"]


## Kleine weiche Kugel für Funken und Verpuffen, mit Vertexfarbe.
static func mote(color: Color, glow: float) -> ArrayMesh:
	var key := "mote%s%.2f" % [color.to_html(), glow]
	if not _cache.has(key):
		var m := FigureMesh.new()
		m.ball(Vector3.ZERO, Vector3.ONE, color, {"seg": 8, "rings": 6, "glow": glow})
		_cache[key] = m.bake()
	return _cache[key]


## Vierzackiger Funkelstern in der x-y-Ebene, Radius 1.
static func sparkle(color: Color) -> ArrayMesh:
	var key := "sparkle%s" % color.to_html()
	if not _cache.has(key):
		var m := FigureMesh.new()
		for tip: Vector3 in [Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT]:
			m.leaf(Vector3.ZERO, tip * (1.0 if tip.x == 0.0 else 0.7), 0.24, color, {"glow": 0.8, "up": Vector3.BACK, "profile": [1.0, 0.35, 0.02], "sides": 4, "steps": 1})
		_cache[key] = m.bake()
	return _cache[key]


static func _material(key: String, shader: String) -> ShaderMaterial:
	if not _cache.has(key):
		var m := ShaderMaterial.new()
		m.shader = load("res://scripts/view/units/shaders/%s.gdshader" % shader)
		_cache[key] = m
	return _cache[key]
