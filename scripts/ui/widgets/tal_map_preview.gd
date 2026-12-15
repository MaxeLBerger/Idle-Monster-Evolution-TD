class_name TalMapPreview
extends Control
## Kleine biomfarbene Zeichnung einer Karte: alle Wege, Bauplätze, Besonderheiten, Tore und Quelle.

const BIOME_GROUND: Dictionary = {
	"wiese": Color("8cbb55"), "muehle": Color("88be60"), "sonnenhang": Color("b8ba52"),
	"klamm": Color("5f9b74"), "basalt": Color("5a6a7e"), "geysir": Color("6cb09e"),
	"mondhain": Color("2a5e6c"), "grotte": Color("324276"), "spiegelteich": Color("264e7a"),
	"bernstein": Color("c48a42"), "windgrat": Color("9a825c"), "glutkessel": Color("584452"),
	"wolkensteg": Color("74b89c"), "sternenwarte": Color("2d4e70"), "urquelle": Color("6e92b8"),
}

var map: MapData
var locked: bool = false


func _init(map_id: String, p_locked: bool = false) -> void:
	map = MapData.new(map_id)
	locked = p_locked
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(360, 210)


## Kartenpunkt in Bildpunkte, Seitenverhältnis bleibt erhalten.
static func to_view(point: Vector2, bounds: Rect2, area: Vector2) -> Vector2:
	var factor := minf(area.x / bounds.size.x, area.y / bounds.size.y)
	return (point - bounds.get_center()) * factor + area * 0.5


func set_map(map_id: String, p_locked: bool = false) -> void:
	map = MapData.new(map_id)
	locked = p_locked
	queue_redraw()


func _draw() -> void:
	var factor := minf(size.x / map.bounds.size.x, size.y / map.bounds.size.y)
	var ground := StyleBoxFlat.new()
	ground.bg_color = BIOME_GROUND.get(map.biome, Color("8cbb55"))
	ground.set_corner_radius_all(16)
	ground.border_color = Color("2b1d14")
	ground.set_border_width_all(3)
	draw_style_box(ground, Rect2(Vector2.ZERO, size))
	# Alle Wege (Hauptweg + Zusatzpfade)
	for p_idx in map.path_count():
		var pts := map.path_points(p_idx)
		var path := PackedVector2Array()
		for point: Vector2 in pts:
			path.append(to_view(point, map.bounds, size))
		draw_polyline(path, Color("8a6a47"), factor * 2.0, true)
		draw_polyline(path, Color("f0d9a4"), factor * 1.4, true)
		for i in range(1, path.size() - 1):
			draw_circle(path[i], factor * 0.7, Color("f0d9a4"), true, -1.0, true)
		draw_circle(path[0], factor * 1.05, Color("6a5a9c"), true, -1.0, true)
	for i in map.slots.size():
		var at := to_view(map.slots[i], map.bounds, size)
		var kind := String(map.slot_special(i).get("kind", ""))
		var rim := Color("5c4a38")
		var fill := Color("d9d2c4")
		match kind:
			"rubble":
				rim = Color("4a424c")
				fill = Color("8b8290")
			"rune":
				rim = Color("2e8a9c")
				fill = Color("8ef0e8")
			"amber":
				rim = Color("a66018")
				fill = Color("ffcb5c")
			"forge":
				rim = Color("9c341e")
				fill = Color("ff9252")
			"sky":
				rim = Color("3c7ab8")
				fill = Color("b6ecff")
		draw_circle(at, factor * 0.72, rim, true, -1.0, true)
		draw_circle(at, factor * 0.5, fill, true, -1.0, true)
	var spring_at := to_view(map.waypoints[map.waypoints.size() - 1], map.bounds, size)
	draw_circle(spring_at, factor * 1.2, Color("2b1d14"), true, -1.0, true)
	draw_circle(spring_at, factor * 0.96, Color("5fc4ea"), true, -1.0, true)
	if locked:
		var veil := ground.duplicate() as StyleBoxFlat
		veil.bg_color = Color(0.12, 0.08, 0.06, 0.66)
		draw_style_box(veil, Rect2(Vector2.ZERO, size))
