class_name TalStyle
extends StyleBox
## Gezeichnete Flächen der Oberfläche: Holz, Messing, Pergament. Bleibt bei jeder Größe scharf,
## weil nichts gestreckt wird. Inhaltsränder kommen wie üblich über content_margin_*.

var rim_top: Color = Color("f6d98a")
var rim_bottom: Color = Color("8a6423")
var face_top: Color = Color("5a3a22")
var face_bottom: Color = Color("3a2516")
var edge: Color = Color("1a0f08")
var radius: float = 14.0
## Breite des Messingrands, 0 ohne Rand.
var rim: float = 3.0
## Sichtbare Unterkante (Knopfdicke).
var depth: float = 0.0
var depth_color: Color = Color("24150b")
## Holzmaserung oder Papierflecken.
var grain: int = 0
var grain_color: Color = Color(0.09, 0.04, 0.0, 0.16)
## Zierlinie innen.
var inner_line: Color = Color.TRANSPARENT
var rivets: bool = false
var gloss: float = 0.0
var shadow: float = 0.0
var glow: Color = Color.TRANSPARENT
## Nur ein Rahmen (Fokusring), Fläche bleibt frei.
var ring_only: bool = false
## Gedrückte Knöpfe sinken um so viel ein.
var drop: float = 0.0

var _shadow_box: StyleBoxFlat


func _draw(rid: RID, rect: Rect2) -> void:
	if rect.size.x < 2.0 or rect.size.y < 2.0:
		return
	var r := minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	if ring_only:
		var grown := rect.grow(4.0)
		_outline(rid, grown, r + 4.0, face_top, 3.0)
		_outline(rid, grown.grow(2.0), r + 6.0, edge, 2.0)
		return
	if drop > 0.0:
		rect = rect.grow_individual(0.0, -drop, 0.0, 0.0)
	if shadow > 0.0 or glow.a > 0.0:
		_draw_shadow(rid, rect, r)
	var body := rect
	if depth > 0.0:
		_fill(rid, rect, r, depth_color, depth_color)
		_outline(rid, rect, r, edge, 1.5)
		body.size.y -= depth
	if rim > 0.0:
		_fill(rid, body, r, rim_top, rim_bottom)
		_outline(rid, body, r, edge, 1.5)
		body = body.grow(-rim)
		r = maxf(r - rim, 0.0)
	if body.size.x < 2.0 or body.size.y < 2.0:
		return
	_fill(rid, body, r, face_top, face_bottom)
	if rim > 0.0:
		_outline(rid, body, r, Color(edge, 0.7), 1.5)
	elif edge.a > 0.0:
		_outline(rid, body, r, edge, 1.5)
	if grain > 0:
		_draw_grain(rid, body, r)
	if gloss > 0.0:
		var shine := Rect2(body.position + Vector2(r * 0.5, 2.0), Vector2(body.size.x - r, body.size.y * 0.38))
		if shine.size.x > 4.0 and shine.size.y > 4.0:
			_fill(rid, shine, minf(r * 0.6, shine.size.y * 0.5), Color(1, 1, 1, gloss), Color(1, 1, 1, gloss * 0.15))
	if inner_line.a > 0.0:
		var inset := body.grow(-5.0)
		if inset.size.x > 4.0 and inset.size.y > 4.0:
			_outline(rid, inset, maxf(r - 5.0, 0.0), inner_line, 1.5)
	if rivets and body.size.x > 120.0 and body.size.y > 80.0:
		for corner: Vector2 in [
			body.position + Vector2(13, 13), Vector2(body.end.x - 13, body.position.y + 13),
			Vector2(body.position.x + 13, body.end.y - 13), body.end - Vector2(13, 13),
		]:
			RenderingServer.canvas_item_add_circle(rid, corner + Vector2(0, 1.5), 6.0, edge, true)
			RenderingServer.canvas_item_add_circle(rid, corner, 5.0, rim_bottom, true)
			RenderingServer.canvas_item_add_circle(rid, corner - Vector2(1.2, 1.4), 2.4, rim_top, true)


## Punkte eines abgerundeten Rechtecks im Uhrzeigersinn, ohne doppelte Punkte.
static func rounded_points(rect: Rect2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var rr := clampf(r, 0.0, minf(rect.size.x, rect.size.y) * 0.5)
	if rr < 0.5:
		out.append(rect.position)
		out.append(Vector2(rect.end.x, rect.position.y))
		out.append(rect.end)
		out.append(Vector2(rect.position.x, rect.end.y))
		return out
	var centers: Array[Vector2] = [
		rect.position + Vector2(rr, rr), Vector2(rect.end.x - rr, rect.position.y + rr),
		rect.end - Vector2(rr, rr), Vector2(rect.position.x + rr, rect.end.y - rr),
	]
	var starts: Array[float] = [PI, PI * 1.5, 0.0, PI * 0.5]
	var steps := clampi(int(rr * 0.5) + 2, 3, 12)
	for c in 4:
		for i in steps + 1:
			var a := starts[c] + PI * 0.5 * i / float(steps)
			var p := centers[c] + Vector2(cos(a), sin(a)) * rr
			if out.is_empty() or out[out.size() - 1].distance_to(p) > 0.05:
				out.append(p)
	if out.size() > 1 and out[0].distance_to(out[out.size() - 1]) <= 0.05:
		out.remove_at(out.size() - 1)
	return out


func _fill(rid: RID, rect: Rect2, r: float, top: Color, bottom: Color) -> void:
	var points := rounded_points(rect, r)
	var colors := PackedColorArray()
	colors.resize(points.size())
	for i in points.size():
		colors[i] = top.lerp(bottom, clampf((points[i].y - rect.position.y) / rect.size.y, 0.0, 1.0))
	RenderingServer.canvas_item_add_polygon(rid, points, colors)


func _outline(rid: RID, rect: Rect2, r: float, color: Color, width: float) -> void:
	var points := rounded_points(rect, r)
	points.append(points[0])
	RenderingServer.canvas_item_add_polyline(rid, points, PackedColorArray([color]), width, true)


func _draw_shadow(rid: RID, rect: Rect2, r: float) -> void:
	if _shadow_box == null:
		_shadow_box = StyleBoxFlat.new()
	var has_glow := glow.a > 0.0
	_shadow_box.bg_color = Color(0, 0, 0, 0.25) if not has_glow else Color(glow, 0.5)
	_shadow_box.shadow_color = glow if has_glow else Color(0.07, 0.04, 0.02, 0.45)
	_shadow_box.shadow_size = int(16.0 if has_glow else shadow)
	_shadow_box.shadow_offset = Vector2.ZERO if has_glow else Vector2(0, shadow * 0.45)
	_shadow_box.set_corner_radius_all(int(r))
	_shadow_box.draw(rid, rect)


## Feste Zufallsfolge: dieselbe Fläche sieht bei jedem Neuzeichnen gleich aus.
func _draw_grain(rid: RID, rect: Rect2, r: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = grain * 7919
	var inset := minf(maxf(r, 6.0), rect.size.x * 0.25)
	var lines := clampi(int(rect.size.y / 16.0), 1, 26)
	for i in lines:
		var y := rect.position.y + rect.size.y * (i + 0.5 + rng.randf_range(-0.3, 0.3)) / lines
		var left := rect.position.x + inset * 0.6 + rng.randf() * rect.size.x * 0.25
		var right := rect.end.x - inset * 0.6 - rng.randf() * rect.size.x * 0.25
		if right - left < 16.0:
			continue
		var points := PackedVector2Array()
		var phase := rng.randf() * TAU
		for s in 9:
			var x := lerpf(left, right, s / 8.0)
			points.append(Vector2(x, clampf(y + sin(phase + s * 0.9) * 1.8, rect.position.y + 2.0, rect.end.y - 2.0)))
		RenderingServer.canvas_item_add_polyline(rid, points, PackedColorArray([grain_color]), rng.randf_range(1.0, 2.2), true)


func _get_draw_rect(rect: Rect2) -> Rect2:
	return rect.grow(maxf(shadow * 2.0, 22.0))


func _get_minimum_size() -> Vector2:
	return Vector2.ZERO
