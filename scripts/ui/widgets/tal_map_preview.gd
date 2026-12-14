class_name TalMapPreview
extends Control
## Kleine Zeichnung einer Karte: Weg, Bauplätze, Nebeltor und Quelle.

var map: MapData
var locked: bool = false


func _init(map_id: String, p_locked: bool = false) -> void:
	map = MapData.new(map_id)
	locked = p_locked
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(360, 232)


## Kartenpunkt in Bildpunkte, Seitenverhältnis bleibt erhalten.
static func to_view(point: Vector2, bounds: Rect2, area: Vector2) -> Vector2:
	var factor := minf(area.x / bounds.size.x, area.y / bounds.size.y)
	return (point - bounds.get_center()) * factor + area * 0.5


func _draw() -> void:
	var factor := minf(size.x / map.bounds.size.x, size.y / map.bounds.size.y)
	var ground := StyleBoxFlat.new()
	ground.bg_color = Color("8cbb55")
	ground.set_corner_radius_all(18)
	ground.border_color = Color("2b1d14")
	ground.set_border_width_all(3)
	draw_style_box(ground, Rect2(Vector2.ZERO, size))
	var path := PackedVector2Array()
	for point: Vector2 in map.waypoints:
		path.append(to_view(point, map.bounds, size))
	draw_polyline(path, Color("8a6a47"), factor * 2.1, true)
	draw_polyline(path, Color("f0d9a4"), factor * 1.5, true)
	for i in range(1, path.size() - 1):
		draw_circle(path[i], factor * 0.75, Color("f0d9a4"), true, -1.0, true)
	for point: Vector2 in map.slots:
		var at := to_view(point, map.bounds, size)
		draw_circle(at, factor * 0.75, Color("5c4a38"), true, -1.0, true)
		draw_circle(at, factor * 0.52, Color("d9d2c4"), true, -1.0, true)
	draw_circle(path[0], factor * 1.1, Color("6a5a9c"), true, -1.0, true)
	draw_circle(path[path.size() - 1], factor * 1.25, Color("2b1d14"), true, -1.0, true)
	draw_circle(path[path.size() - 1], factor * 1.0, Color("5fc4ea"), true, -1.0, true)
	if locked:
		var veil := ground.duplicate() as StyleBoxFlat
		veil.bg_color = Color(0.12, 0.08, 0.06, 0.66)
		draw_style_box(veil, Rect2(Vector2.ZERO, size))
