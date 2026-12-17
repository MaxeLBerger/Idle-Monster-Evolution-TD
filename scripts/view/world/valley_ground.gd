class_name ValleyGround
extends RefCounted
## Gelände samt Abstandskarte für Weg, Wasser und Bauplätze.

const AREA := Rect2(-44, -34, 88, 58)
const CELL := 0.75
const MAP_SCALE := 6.0
const RANGE := 4.0


static func terrain(layout: ValleyLayout) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var cols := int(AREA.size.x / CELL)
	var rows := int(AREA.size.y / CELL)
	var pts := PackedVector3Array()
	pts.resize((cols + 1) * (rows + 1))
	for j in rows + 1:
		for i in cols + 1:
			# Verrückte Ecken, damit die Facetten nicht nach Raster aussehen.
			var x := AREA.position.x + i * CELL + rng.randf_range(-0.26, 0.26)
			var z := AREA.position.y + j * CELL + rng.randf_range(-0.26, 0.26)
			pts[j * (cols + 1) + i] = Vector3(x, layout.height(x, z), z)
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	for j in rows:
		for i in cols:
			var a := pts[j * (cols + 1) + i]
			var b := pts[j * (cols + 1) + i + 1]
			var c := pts[(j + 1) * (cols + 1) + i + 1]
			var d := pts[(j + 1) * (cols + 1) + i]
			var faces := [[a, b, c], [a, c, d]] if (i + j) % 2 == 0 else [[a, b, d], [b, c, d]]
			for f: Array in faces:
				var p0: Vector3 = f[0]
				var p1: Vector3 = f[1]
				var p2: Vector3 = f[2]
				var n := (p2 - p0).cross(p1 - p0).normalized()
				if n.y < 0.0:
					n = -n
				# Im flachen Spielfeld ist der Tonunterschied leise, an Hängen deutlich.
				var spread := 0.018 if n.y > 0.985 else (0.065 if n.y > 0.8 else 0.13)
				# Die hohen Wände der Klamm brechen in deutlich getrennte Flächen.
				if layout.theme.kind == ValleyTheme.Kind.GORGE and n.y <= 0.8:
					spread = 0.3
				var tone := 0.5 + rng.randf_range(-spread, spread) * 0.5
				for p: Vector3 in [p0, p1, p2]:
					verts.append(p)
					normals.append(n)
					colors.append(Color(tone, tone, tone))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Abstandskarte: R Weg, G Wasser, B Bauplätze (je 0..RANGE Meter).
static func field_map(layout: ValleyLayout) -> ImageTexture:
	var w := int(AREA.size.x * MAP_SCALE)
	var h := int(AREA.size.y * MAP_SCALE)
	var data := PackedByteArray()
	data.resize(w * h * 4)
	data.fill(255)
	_stamp_line(data, w, h, 0, layout.path, 0.0)
	for extra in layout.extra_paths:
		_stamp_line(data, w, h, 0, extra, 0.0)
	_stamp_line(data, w, h, 1, layout.stream_in, 0.0)
	_stamp_line(data, w, h, 1, layout.stream_out, 0.0)
	var pool := layout.fall_foot + Vector2(0, 0.7)
	_stamp_line(data, w, h, 1, PackedVector2Array([pool, pool]), 1.2)
	for foot in layout.side_falls:
		var small := foot + Vector2(0, 0.6)
		_stamp_line(data, w, h, 1, PackedVector2Array([small, small]), 0.85)
	_stamp_line(data, w, h, 1, PackedVector2Array([layout.spring, layout.spring]), layout.spring_radius - ValleyLayout.STREAM_HALF)
	for slot in layout.map.slots:
		_stamp_line(data, w, h, 2, PackedVector2Array([slot, slot]), 0.0)
	var image := Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, data)
	return ImageTexture.create_from_image(image)


static func _stamp_line(data: PackedByteArray, w: int, h: int, channel: int, line: PackedVector2Array, shrink: float) -> void:
	var reach := RANGE + shrink
	for s in range(1, line.size()):
		var a := line[s - 1]
		var b := line[s]
		var lo := (a.min(b) - Vector2(reach, reach) - AREA.position) * MAP_SCALE
		var hi := (a.max(b) + Vector2(reach, reach) - AREA.position) * MAP_SCALE
		var ab := b - a
		var len2 := maxf(ab.length_squared(), 0.000001)
		for j in range(maxi(0, int(lo.y)), mini(h, int(hi.y) + 1)):
			var y := AREA.position.y + (j + 0.5) / MAP_SCALE
			for i in range(maxi(0, int(lo.x)), mini(w, int(hi.x) + 1)):
				var p := Vector2(AREA.position.x + (i + 0.5) / MAP_SCALE, y)
				var t := clampf((p - a).dot(ab) / len2, 0.0, 1.0)
				var v := int(clampf((p.distance_to(a + ab * t) - shrink) / RANGE, 0.0, 1.0) * 255.0)
				var at := (j * w + i) * 4 + channel
				if v < data[at]:
					data[at] = v


static func noise_texture() -> ImageTexture:
	var noise := FastNoiseLite.new()
	noise.seed = 4711
	noise.frequency = 0.028
	noise.fractal_octaves = 3
	var image := noise.get_seamless_image(256, 256)
	image.convert(Image.FORMAT_L8)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
