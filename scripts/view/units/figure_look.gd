class_name FigureLook
extends RefCounted
## Alle Materialien und Hilfsmeshes der Figuren, einmal gebaut und von allen geteilt.

static var _cache: Dictionary = {}


static func solid() -> ShaderMaterial:
	return _material("solid", "figur")


## Nebelkörper: zuerst nur Tiefe, dann Farbe (siehe nebel_tiefe.gdshader).
static func ghost() -> ShaderMaterial:
	if not _cache.has("ghost"):
		var depth := _material("ghost_depth", "nebel_tiefe")
		depth.render_priority = -1
		depth.next_pass = _material("ghost_color", "nebel")
		_cache["ghost"] = depth
	return _cache["ghost"]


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
