class_name FigureMesh
extends RefCounted
## Sammelt runde und kantige Grundformen mit Vertexfarben zu einem einzigen Mesh.
## UV.x = Eigenleuchten, UV.y = Glanz, UV2.x = Wehen (nur Nebel).

var _verts := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()
var _uvs := PackedVector2Array()
var _uv2s := PackedVector2Array()
var _indices := PackedInt32Array()


func is_empty() -> bool:
	return _indices.is_empty()


func vertex_count() -> int:
	return _verts.size()


func bake() -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _verts
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colors
	arrays[Mesh.ARRAY_TEX_UV] = _uvs
	arrays[Mesh.ARRAY_TEX_UV2] = _uv2s
	arrays[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _add(v: Vector3, n: Vector3, c: Color, glow: float, gloss: float, wave: float) -> int:
	_verts.append(v)
	_normals.append(n.normalized())
	# Sanfte Abschattung nach unten gibt den flachen Flächen Volumen.
	var shade := lerpf(0.80, 1.05, clampf(n.normalized().y * 0.5 + 0.5, 0.0, 1.0))
	if glow > 0.0:
		shade = 1.0
	_colors.append(Color(c.r * shade, c.g * shade, c.b * shade, c.a))
	_uvs.append(Vector2(glow, gloss))
	_uv2s.append(Vector2(wave, 0.0))
	return _verts.size() - 1


## Godot sieht Dreiecke im Uhrzeigersinn von vorn; die Reihenfolge richtet sich nach der Normale.
func _tri(a: int, b: int, c: int) -> void:
	var face := (_verts[b] - _verts[a]).cross(_verts[c] - _verts[a])
	if face.length_squared() < 1e-12:
		return
	var out := _normals[a] + _normals[b] + _normals[c]
	_indices.append(a)
	if face.dot(out) > 0.0:
		_indices.append(c)
		_indices.append(b)
	else:
		_indices.append(b)
		_indices.append(c)


## Weiche Kugel oder Ellipse. Optionen: rot (Vector3 in Grad), seg, rings, glow, gloss,
## bottom (Farbe unten), top_point / bottom_point (Zuspitzung 0..1), wave (Wehen unten).
func ball(center: Vector3, radii: Vector3, color: Color, opt: Dictionary = {}) -> FigureMesh:
	# Feinheit nach Größe: kleine Kugeln brauchen kaum Dreiecke (80 Gegner auf Android).
	var biggest := maxf(radii.x, maxf(radii.y, radii.z))
	var detail: Array = [7, 5] if biggest < 0.045 else ([9, 6] if biggest < 0.1 else ([12, 8] if biggest < 0.2 else ([16, 10] if biggest < 0.36 else [20, 12])))
	var seg: int = opt.get("seg", detail[0])
	var rings: int = opt.get("rings", detail[1])
	var glow: float = opt.get("glow", 0.0)
	var gloss: float = opt.get("gloss", 0.0)
	var wave: float = opt.get("wave", 0.0)
	var rot: Vector3 = opt.get("rot", Vector3.ZERO)
	var basis := Basis.from_euler(rot * (PI / 180.0))
	var bottom: Color = opt.get("bottom", color)
	var top_point: float = opt.get("top_point", 0.0)
	var bottom_point: float = opt.get("bottom_point", 0.0)
	var first := _verts.size()
	for r in rings + 1:
		var v := float(r) / rings
		var lat := (v - 0.5) * PI
		for s in seg + 1:
			var lon := TAU * float(s) / seg
			var unit := Vector3(cos(lat) * sin(lon), sin(lat), cos(lat) * cos(lon))
			var p := unit * radii
			var n := unit / radii
			if unit.y > 0.0 and top_point > 0.0:
				var k := pow(unit.y, 2.5) * top_point
				p.y += radii.y * k
				p.x *= 1.0 - 0.55 * k
				p.z *= 1.0 - 0.55 * k
			if unit.y < 0.0 and bottom_point > 0.0:
				p.y -= radii.y * pow(-unit.y, 2.5) * bottom_point
			var col := color.lerp(bottom, clampf(-unit.y * 1.2 + 0.25, 0.0, 1.0))
			var w := wave * clampf(-unit.y + 0.2, 0.0, 1.0)
			_add(center + basis * p, basis * n, col, glow, gloss, w)
	for r in rings:
		for s in seg:
			var i := first + r * (seg + 1) + s
			var j := i + seg + 1
			_tri(i, i + 1, j + 1)
			_tri(i, j + 1, j)
	return self


## Rohr entlang von Punkten mit Radius je Punkt, Enden gerundet. Optionen: sides, glow, gloss,
## end (Farbe am Ende), flat (Querschnitt abplatten 0..1), up (Richtung der flachen Seite),
## wave (Wehen zum Ende hin), alpha_end (Deckkraft am Ende).
func tube(points: Array, radii: Array, color: Color, opt: Dictionary = {}) -> FigureMesh:
	var biggest := 0.0
	for r: float in radii:
		biggest = maxf(biggest, r)
	var sides: int = opt.get("sides", 5 if biggest < 0.025 else (6 if biggest < 0.06 else (8 if biggest < 0.13 else 11)))
	var glow: float = opt.get("glow", 0.0)
	var gloss: float = opt.get("gloss", 0.0)
	var flat: float = opt.get("flat", 0.0)
	var end: Color = opt.get("end", color)
	var wave: float = opt.get("wave", 0.0)
	var alpha_end: float = opt.get("alpha_end", color.a)
	var up: Vector3 = opt.get("up", Vector3.UP)
	var smooth := _smooth(points, radii, opt.get("steps", 3))
	var path: Array = smooth[0]
	var rad: Array = smooth[1]
	var count := path.size()
	var rows: Array = []
	var side_axis := Vector3.ZERO
	for i in count:
		var t := float(i) / (count - 1)
		var tangent: Vector3 = (path[mini(i + 1, count - 1)] - path[maxi(i - 1, 0)]).normalized()
		if side_axis == Vector3.ZERO:
			var ref := up if absf(tangent.dot(up.normalized())) < 0.95 else Vector3.BACK
			side_axis = ref.cross(tangent).normalized()
		else:
			side_axis = (side_axis - tangent * side_axis.dot(tangent)).normalized()
		var up_axis := tangent.cross(side_axis).normalized()
		var col := color.lerp(end, t)
		col.a = lerpf(color.a, alpha_end, t)
		var row: Array = []
		for s in sides + 1:
			var a := TAU * float(s) / sides
			var dir := side_axis * cos(a) + up_axis * sin(a) * (1.0 - flat)
			var nrm := side_axis * cos(a) * (1.0 - flat) + up_axis * sin(a)
			row.append(_add(path[i] + dir * float(rad[i]), nrm, col, glow, gloss, wave * t))
		rows.append(row)
	for i in count - 1:
		for s in sides:
			_tri(rows[i][s], rows[i][s + 1], rows[i + 1][s + 1])
			_tri(rows[i][s], rows[i + 1][s + 1], rows[i + 1][s])
	# Kappen
	for cap: int in [0, count - 1]:
		var out: Vector3 = (path[0] - path[1]) if cap == 0 else (path[count - 1] - path[count - 2])
		out = out.normalized()
		var t := float(cap) / (count - 1)
		var col := color.lerp(end, t)
		col.a = lerpf(color.a, alpha_end, t)
		var tip := _add(path[cap] + out * float(rad[cap]) * 0.85, out, col, glow, gloss, wave * t)
		var ring: Array = []
		for s in sides + 1:
			var a := TAU * float(s) / sides
			var prev: int = rows[cap][s]
			var radial := _normals[prev]
			var p := _verts[prev] + out * float(rad[cap]) * 0.55
			p = path[cap] + (p - path[cap]) - (_verts[prev] - path[cap]) * 0.3
			ring.append(_add(p, (radial + out * 1.4), col, glow, gloss, wave * t))
		for s in sides:
			_tri(rows[cap][s], rows[cap][s + 1], ring[s + 1])
			_tri(rows[cap][s], ring[s + 1], ring[s])
			_tri(ring[s], ring[s + 1], tip)
	return self


## Catmull-Rom-Unterteilung, damit Schwänze und Hörner rund laufen.
func _smooth(points: Array, radii: Array, steps: int) -> Array:
	if points.size() < 3 or steps <= 1:
		return [points, radii]
	var out_p: Array = []
	var out_r: Array = []
	var n := points.size()
	for i in n - 1:
		var p0: Vector3 = points[maxi(i - 1, 0)]
		var p1: Vector3 = points[i]
		var p2: Vector3 = points[i + 1]
		var p3: Vector3 = points[mini(i + 2, n - 1)]
		for k in steps:
			var t := float(k) / steps
			out_p.append(p1.cubic_interpolate(p2, p0, p3, t))
			out_r.append(lerpf(radii[i], radii[i + 1], t))
	out_p.append(points[n - 1])
	out_r.append(radii[n - 1])
	return [out_p, out_r]


## Blatt, Blütenblatt, Flosse oder Flügel: spitz zulaufendes flaches Rohr von base nach tip.
## bend hebt die Mitte an, width ist die halbe Breite.
func leaf(base: Vector3, tip: Vector3, width: float, color: Color, opt: Dictionary = {}) -> FigureMesh:
	var bend: Vector3 = opt.get("bend", Vector3.ZERO)
	var o := opt.duplicate()
	o["flat"] = opt.get("flat", 0.8)
	o["sides"] = opt.get("sides", 6)
	o["steps"] = opt.get("steps", 2)
	var points: Array = []
	var radii: Array = []
	var profile: Array = opt.get("profile", [0.3, 0.85, 1.0, 0.7, 0.12])
	for i in profile.size():
		var t := float(i) / (profile.size() - 1)
		points.append(base.lerp(tip, t) + bend * sin(t * PI))
		radii.append(width * float(profile[i]))
	return tube(points, radii, color, o)


## Kantiger Fels mit sichtbaren Facetten.
func rock(center: Vector3, radii: Vector3, color: Color, seed_value: int, opt: Dictionary = {}) -> FigureMesh:
	var jitter: float = opt.get("jitter", 0.14)
	var glow: float = opt.get("glow", 0.0)
	var rot: Vector3 = opt.get("rot", Vector3.ZERO)
	var basis := Basis.from_euler(rot * (PI / 180.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var t := (1.0 + sqrt(5.0)) * 0.5
	var base: Array[Vector3] = [
		Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1),
	]
	var faces: Array = [
		[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4],
		[11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8],
		[3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1],
	]
	var cache: Dictionary = {}
	var point := func(dir: Vector3) -> Vector3:
		var unit := dir.normalized()
		var key := Vector3i((unit * 1000.0).round())
		if not cache.has(key):
			cache[key] = unit * (1.0 + rng.randf_range(-jitter, jitter))
		return cache[key]
	for f: Array in faces:
		var a: Vector3 = base[f[0]].normalized()
		var b: Vector3 = base[f[1]].normalized()
		var c: Vector3 = base[f[2]].normalized()
		var ab := (a + b).normalized()
		var bc := (b + c).normalized()
		var ca := (c + a).normalized()
		for tri: Array in [[a, ab, ca], [ab, b, bc], [ca, bc, c], [ab, bc, ca]]:
			var p0: Vector3 = point.call(tri[0])
			var p1: Vector3 = point.call(tri[1])
			var p2: Vector3 = point.call(tri[2])
			var tint := color.lightened(rng.randf_range(0.0, 0.07)) if rng.randf() > 0.5 else color.darkened(rng.randf_range(0.0, 0.07))
			_flat_tri(center + basis * (p0 * radii), center + basis * (p1 * radii), center + basis * (p2 * radii), center, tint, glow)
	return self


## Sechseckiger Kristall von base in Richtung tip.
func crystal(base: Vector3, tip: Vector3, radius: float, color: Color, opt: Dictionary = {}) -> FigureMesh:
	var glow: float = opt.get("glow", 0.22)
	var sides: int = opt.get("sides", 6)
	var axis := (tip - base).normalized()
	var ref := Vector3.UP if absf(axis.y) < 0.9 else Vector3.RIGHT
	var x := ref.cross(axis).normalized()
	var z := axis.cross(x).normalized()
	var mid := base.lerp(tip, 0.62)
	var center := base.lerp(tip, 0.5)
	for s in sides:
		var a0 := TAU * float(s) / sides
		var a1 := TAU * float(s + 1) / sides
		var d0 := (x * cos(a0) + z * sin(a0)) * radius
		var d1 := (x * cos(a1) + z * sin(a1)) * radius
		var tint := color.lightened(0.12 * float(s % 3))
		_flat_tri(mid + d0, mid + d1, tip, center, tint.lightened(0.2), glow)
		_flat_tri(base + d0 * 0.6, base + d1 * 0.6, mid + d1, center, tint, glow)
		_flat_tri(base + d0 * 0.6, mid + d1, mid + d0, center, tint, glow)
	return self


func _flat_tri(a: Vector3, b: Vector3, c: Vector3, inside: Vector3, color: Color, glow: float) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.dot((a + b + c) / 3.0 - inside) < 0.0:
		n = -n
	var i := _add(a, n, color, glow, 0.15, 0.0)
	var j := _add(b, n, color, glow, 0.15, 0.0)
	var k := _add(c, n, color, glow, 0.15, 0.0)
	_tri(i, j, k)
