class_name MeshKit
extends RefCounted
## Sammelt Dreiecke mit Eckfarben zu einem Low-Poly-Mesh.
## Eckfarbe: RGB ist die Farbe (sRGB), Alpha das Windgewicht. UV2.x ist das Eigenleuchten.
## Dreiecke werden gegen den Uhrzeigersinn angegeben, von außen gesehen.

var xform := Transform3D.IDENTITY
## Eigenleuchten aller folgenden Flächen.
var glow: float = 0.0
## Windgewicht wächst von sway_from bis sway_to (Höhe im Mesh) auf sway.
var sway: float = 0.0
var sway_from: float = 0.0
var sway_to: float = 1.0

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()
var _g := PackedVector2Array()


func tri(a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	_push(a, n, color)
	_push(c, n, color)
	_push(b, n, color)


func tri_smooth(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3, color: Color) -> void:
	_push(a, na, color)
	_push(c, nc, color)
	_push(b, nb, color)


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	tri(a, b, c, color)
	tri(a, c, d, color)


## Flaches Vieleck als Fächer um die Mitte.
func disc(center: Vector3, radius: float, sides: int, color: Color, turn: float = 0.0) -> void:
	for i in sides:
		var a := turn + TAU * i / sides
		var b := turn + TAU * (i + 1) / sides
		tri(center, center + Vector3(cos(b), 0, sin(b)) * radius, center + Vector3(cos(a), 0, sin(a)) * radius, color)


## Verjüngter Schlauch entlang von Punkten, etwa für Stämme, Säulen und Äste.
func tube(points: PackedVector3Array, radii: PackedFloat32Array, sides: int, color: Color, cap: bool = true, turn: float = 0.0) -> void:
	var rings: Array[PackedVector3Array] = []
	var axis := Vector3.UP
	for i in points.size():
		if i < points.size() - 1:
			axis = (points[i + 1] - points[i]).normalized()
		var side := axis.cross(Vector3.FORWARD if absf(axis.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
		var other := axis.cross(side).normalized()
		var ring := PackedVector3Array()
		for k in sides:
			var a := turn + TAU * k / sides
			ring.append(points[i] + (side * cos(a) + other * sin(a)) * radii[i])
		rings.append(ring)
	for i in points.size() - 1:
		for k in sides:
			var j := (k + 1) % sides
			var mid := (rings[i][k] + rings[i][j] + rings[i + 1][k] + rings[i + 1][j]) * 0.25
			var out := mid - (points[i] + points[i + 1]) * 0.5
			_quad_out(rings[i][k], rings[i][j], rings[i + 1][j], rings[i + 1][k], out, color)
	if cap:
		var last := points.size() - 1
		var tip := points[last]
		var dir := (points[last] - points[last - 1]).normalized()
		for k in sides:
			_tri_out(tip, rings[last][k], rings[last][(k + 1) % sides], dir, color)


## Kantige Kugel mit Beulen: Laub, Büsche, Felsen. soft mischt die Flächennormale zur Kugelnormale.
func blob(center: Vector3, radii: Vector3, color_top: Color, color_bottom: Color, rng: RandomNumberGenerator,
		jitter: float = 0.18, sub: int = 1, soft: float = 0.45) -> void:
	var ico := _icosphere(sub)
	var dirs: PackedVector3Array = ico[0]
	var faces: PackedInt32Array = ico[1]
	var spin := Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU))
	var pts := PackedVector3Array()
	var nor := PackedVector3Array()
	for d in dirs:
		var dir := spin * d
		pts.append(center + dir * radii * (1.0 + rng.randf_range(-jitter, jitter)))
		nor.append((dir / radii).normalized())
	for f in range(0, faces.size(), 3):
		var a := pts[faces[f]]
		var b := pts[faces[f + 1]]
		var c := pts[faces[f + 2]]
		var n := (b - a).cross(c - a).normalized()
		var na := nor[faces[f]]
		var nb := nor[faces[f + 1]]
		var nc := nor[faces[f + 2]]
		if n.dot(na + nb + nc) < 0.0:
			var t := b
			b = c
			c = t
			var tn := nb
			nb = nc
			nc = tn
			n = -n
		var height := clampf(((a.y + b.y + c.y) / 3.0 - center.y) / maxf(radii.y, 0.001) * 0.6 + 0.5, 0.0, 1.0)
		var color := color_bottom.lerp(color_top, height)
		color = shade(color, rng.randf_range(0.95, 1.05))
		tri_smooth(a, b, c, n.lerp(na, soft).normalized(), n.lerp(nb, soft).normalized(), n.lerp(nc, soft).normalized(), color)


## Kegel mit gezacktem, hängendem Rand: eine Etage einer Tanne.
func tier(base: Vector3, radius: float, height: float, sides: int, color: Color, under: Color,
		rng: RandomNumberGenerator, droop: float = 0.18) -> void:
	var rim := PackedVector3Array()
	var turn := rng.randf() * TAU
	for i in sides * 2:
		var a := turn - TAU * i / (sides * 2)
		var long := i % 2 == 0
		var r := radius * (rng.randf_range(0.92, 1.1) if long else rng.randf_range(0.62, 0.74))
		var y := -droop * radius if long else droop * radius * 0.25
		rim.append(base + Vector3(cos(a) * r, y, sin(a) * r))
	var apex := base + Vector3(rng.randf_range(-0.04, 0.04), height, rng.randf_range(-0.04, 0.04))
	var heart := base + Vector3(0, height * 0.12, 0)
	for i in rim.size():
		var p := rim[i]
		var q := rim[(i + 1) % rim.size()]
		var out := (p + q) * 0.5 - base
		_tri_out(apex, p, q, Vector3(out.x, radius * 0.8, out.z), shade(color, rng.randf_range(0.94, 1.06)))
		_tri_out(heart, p, q, Vector3(out.x * 0.2, -1.0, out.z * 0.2), under)


## Quader mit leicht verzogenen Ecken (Mauersteine, Platten, Balken).
func box(at: Transform3D, size: Vector3, color: Color, rng: RandomNumberGenerator = null, jitter: float = 0.0) -> void:
	var p := PackedVector3Array()
	for i in 8:
		var v := Vector3(size.x * (0.5 if i & 1 else -0.5), size.y * (0.5 if i & 2 else -0.5), size.z * (0.5 if i & 4 else -0.5))
		if rng != null:
			v += Vector3(rng.randf_range(-jitter, jitter), rng.randf_range(-jitter, jitter), rng.randf_range(-jitter, jitter))
		p.append(at * v)
	var faces := [[0, 1, 3, 2], [4, 6, 7, 5], [0, 2, 6, 4], [1, 5, 7, 3], [2, 3, 7, 6], [0, 4, 5, 1]]
	for f: Array in faces:
		var mid := (p[f[0]] + p[f[1]] + p[f[2]] + p[f[3]]) * 0.25
		_quad_out(p[f[0]], p[f[1]], p[f[2]], p[f[3]], mid - at.origin, color)


## Unregelmäßiger, oben abgeflachter Stein, Unterkante bei center.y.
func pebble(center: Vector3, radius: float, height: float, sides: int, color: Color, rng: RandomNumberGenerator) -> void:
	var low := PackedVector3Array()
	var high := PackedVector3Array()
	var turn := rng.randf() * TAU
	for i in sides:
		var a := turn + TAU * i / sides + rng.randf_range(-0.2, 0.2)
		var r := radius * rng.randf_range(0.82, 1.15)
		var dir := Vector3(cos(a), 0, sin(a))
		low.append(center + dir * r)
		high.append(center + dir * r * 0.74 + Vector3(0, height * rng.randf_range(0.82, 1.1), 0))
	var top := center + Vector3(0, height * 1.12, 0)
	for i in sides:
		var j := (i + 1) % sides
		var out := (low[i] + low[j]) * 0.5 - center
		_quad_out(low[i], low[j], high[j], high[i], out + Vector3(0, height * 0.3, 0), shade(color, 0.93))
		_tri_out(top, high[i], high[j], Vector3.UP, shade(color, rng.randf_range(1.02, 1.1)))


func is_empty() -> bool:
	return _v.is_empty()


func mesh() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _v
	arrays[Mesh.ARRAY_NORMAL] = _n
	arrays[Mesh.ARRAY_COLOR] = _c
	arrays[Mesh.ARRAY_TEX_UV2] = _g
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


static func shade(color: Color, factor: float) -> Color:
	return Color(minf(color.r * factor, 1.0), minf(color.g * factor, 1.0), minf(color.b * factor, 1.0), color.a)


func _push(p: Vector3, n: Vector3, color: Color) -> void:
	var at := xform * p
	_v.append(at)
	_n.append((xform.basis * n).normalized())
	color.a = sway * clampf(inverse_lerp(sway_from, sway_to, p.y), 0.0, 1.0) if sway != 0.0 and sway_to != sway_from else 0.0
	_c.append(color)
	_g.append(Vector2(glow, 0.0))


## Dreieck so drehen, dass seine Vorderseite in Richtung out zeigt.
func _tri_out(a: Vector3, b: Vector3, c: Vector3, out: Vector3, color: Color) -> void:
	if (b - a).cross(c - a).dot(out) >= 0.0:
		tri(a, b, c, color)
	else:
		tri(a, c, b, color)


func _quad_out(a: Vector3, b: Vector3, c: Vector3, d: Vector3, out: Vector3, color: Color) -> void:
	_tri_out(a, b, c, out, color)
	_tri_out(a, c, d, out, color)


static func _icosphere(sub: int) -> Array:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var verts := PackedVector3Array()
	for v: Vector3 in [
		Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1),
	]:
		verts.append(v.normalized())
	var faces := PackedInt32Array([
		0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11,
		1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8,
		3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9,
		4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1,
	])
	for step in sub:
		var cache: Dictionary = {}
		var next := PackedInt32Array()
		for f in range(0, faces.size(), 3):
			var idx := [faces[f], faces[f + 1], faces[f + 2]]
			var mid := []
			for k in 3:
				var a: int = idx[k]
				var b: int = idx[(k + 1) % 3]
				var key := Vector2i(mini(a, b), maxi(a, b))
				if not cache.has(key):
					cache[key] = verts.size()
					verts.append((verts[a] + verts[b]).normalized())
				mid.append(cache[key])
			for tri_idx: Array in [[idx[0], mid[0], mid[2]], [idx[1], mid[1], mid[0]], [idx[2], mid[2], mid[1]], [mid[0], mid[1], mid[2]]]:
				for i: int in tri_idx:
					next.append(i)
		faces = next
	return [verts, faces]
