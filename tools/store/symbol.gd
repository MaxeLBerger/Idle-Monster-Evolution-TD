extends SceneTree
## Rendert das App-Symbol (Kopf des Glutfunk vor dem weichgezeichneten Tal) aus der echten Figur.
## Start über symbol.ps1. Argumente: `-- <Projektordner>`; schreibt assets/icon/ und das
## Store-Symbol unter docs/store/bilder/.
##
## Gerechnet werden die zwei Ebenen des adaptiven Android-Symbols (108 dp, sichtbar sind die
## mittleren 72 dp); alle anderen Ausgaben sind Ausschnitte daraus und zeigen dasselbe Bild.

const CANVAS := 1536
## Anteil der Ebenen, den ein Gerät sichtbar lässt (72 von 108 dp).
const VISIBLE := 2.0 / 3.0
## Ecken des flachen Symbols (Windows, Fenster, altes Android), Anteil der Kantenlänge.
const ROUNDING := 0.22

var _root_dir := "res://"


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_root_dir = args[0]
	_run.call_deferred()


func _run() -> void:
	seed(2026)
	ValleyView.calm_motion = false
	ValleyView.low_detail = false
	var back := await _background()
	var front := await _monster()
	_write(front, back)
	quit(0)


## Das Tal, weichgezeichnet und abgedunkelt.
func _background() -> Image:
	var port := _viewport(false)
	var valley := ValleyView.new()
	port.add_child(valley)
	valley.build(MapData.new())
	var focus := Vector3(-2.0, 0.6, -1.0)
	_camera(port, focus, Vector3(0.0, 0.42, 1.0), 17.0, 34.0)
	var back := await _shot(port)
	port.queue_free()
	_soften(back, 110)
	_tint(back, Color("2b3f86"), Color("58c6c4"), 0.62)
	return back


## Der Kopf des Glutfunk, freigestellt.
func _monster() -> Image:
	var port := _viewport(true)
	var figure := UnitFactory.monster("glutfunk", 1)
	figure.shared_shadow = true
	port.add_child(figure)
	figure.set_field(true)
	figure.process_mode = Node.PROCESS_MODE_DISABLED
	var camera := UnitFactory.portrait_setup(port, figure)
	var box := _head_box(figure)
	var half := maxf(box.size.x, box.size.y) * 0.5
	var fov := 22.0
	var dir := Vector3(0.2, 0.1, 1.0).normalized()
	# Kopf samt Ohren füllt rund 80 % der sichtbaren Mitte, leicht nach unten gesetzt,
	# damit die Ohren auch unter der runden Maske ganz bleiben.
	var spread := tan(deg_to_rad(fov * 0.5)) * VISIBLE * 0.82
	var aim := box.get_center() + Vector3(0.0, half * 0.08, 0.0)
	camera.fov = fov
	camera.position = aim + dir * (half / spread + box.size.z * 0.5)
	camera.look_at(aim)
	var front := await _shot(port)
	port.queue_free()
	return front


func _head_box(figure: UnitFigure) -> AABB:
	var head: Node3D = figure._nodes["head"]
	var box := AABB()
	var first := true
	var nodes: Array[Node] = [head]
	nodes.append_array(head.find_children("*", "MeshInstance3D", true, false))
	for node in nodes:
		if not node is MeshInstance3D:
			continue
		var mesh := node as MeshInstance3D
		var part := mesh.global_transform * mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


func _viewport(transparent: bool) -> SubViewport:
	var port := SubViewport.new()
	port.size = Vector2i(CANVAS, CANVAS)
	port.own_world_3d = true
	port.transparent_bg = transparent
	port.msaa_3d = Viewport.MSAA_4X
	port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(port)
	return port


func _camera(port: SubViewport, focus: Vector3, dir: Vector3, distance: float, fov: float) -> void:
	var camera := Camera3D.new()
	camera.fov = fov
	camera.far = 320.0
	port.add_child(camera)
	camera.position = focus + dir.normalized() * distance
	camera.look_at(focus)
	camera.current = true


func _frames(count: int) -> void:
	for n in count:
		await process_frame


func _shot(port: SubViewport) -> Image:
	await _frames(30)
	await RenderingServer.frame_post_draw
	var image := port.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


## Weichzeichnen: stark verkleinern und in zwei Stufen wieder vergrößern.
func _soften(image: Image, width: int) -> void:
	image.resize(width, width, Image.INTERPOLATE_LANCZOS)
	image.resize(width / 2, width / 2, Image.INTERPOLATE_LANCZOS)
	image.resize(width * 2, width * 2, Image.INTERPOLATE_CUBIC)
	image.resize(CANVAS, CANVAS, Image.INTERPOLATE_CUBIC)


## Mischt einen runden Verlauf darüber: innen hell, zum Rand dunkel.
func _tint(image: Image, outer: Color, inner: Color, strength: float) -> void:
	var half := CANVAS * 0.5
	for y in CANVAS:
		for x in CANVAS:
			var d := clampf(Vector2(x - half, y - half * 0.9).length() / (half * 0.85), 0.0, 1.0)
			var shade := inner.lerp(outer, smoothstep(0.1, 1.0, d))
			var pixel := image.get_pixel(x, y).lerp(shade, strength + (1.0 - strength) * 0.35 * d)
			image.set_pixel(x, y, Color(pixel, 1.0))


## Legt alle Größen ab, dazu ein Blatt mit den Masken zum Ansehen (nicht im Repository).
func _write(front: Image, back: Image) -> void:
	var icons := _root_dir.path_join("assets/icon")
	DirAccess.make_dir_recursive_absolute(icons)
	_save(_scaled(front, 432), icons.path_join("adaptiv_vordergrund.png"))
	var opaque := _scaled(back, 432)
	opaque.convert(Image.FORMAT_RGB8)
	_save(opaque, icons.path_join("adaptiv_hintergrund.png"))
	_save(_scaled(_silhouette(front), 432), icons.path_join("adaptiv_einfarbig.png"))

	var full := back.duplicate() as Image
	full.blend_rect(front, Rect2i(0, 0, CANVAS, CANVAS), Vector2i.ZERO)
	var side := roundi(CANVAS * VISIBLE)
	var offset := (CANVAS - side) / 2
	var flat := full.get_region(Rect2i(offset, offset, side, side))
	_save(_masked(flat, 512, ROUNDING), icons.path_join("symbol.png"))
	_save(_masked(flat, 192, ROUNDING), icons.path_join("symbol_192.png"))
	# Google Play will das Quadrat ohne eigene Ecken, 32 Bit.
	_save(_scaled(flat, 512), _root_dir.path_join("docs/store/bilder/symbol_512.png"))
	_save(_sheet(flat), "user://symbol_blatt.png")


func _save(image: Image, path: String) -> void:
	if image.save_png(path) != OK:
		push_error("Symbol nicht gespeichert: " + path)
		return
	print("SHOT %s %dx%d" % [ProjectSettings.globalize_path(path), image.get_width(), image.get_height()])


func _scaled(image: Image, size: int) -> Image:
	var copy := image.duplicate() as Image
	copy.resize(size, size, Image.INTERPOLATE_LANCZOS)
	return copy


## Ebene für Androids einfarbige Symbole: nur die hellen Flächen, Augen und Umriss bleiben Löcher.
func _silhouette(front: Image) -> Image:
	var out := front.duplicate() as Image
	for y in CANVAS:
		for x in CANVAS:
			var pixel := out.get_pixel(x, y)
			var alpha := pixel.a * smoothstep(0.22, 0.34, pixel.get_luminance())
			out.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	return out


## Eine Zeile: eckig, rund (Android), groß abgerundet, dazu die Größen 96 und 48 px.
func _sheet(flat: Image) -> Image:
	var sheet := Image.create_empty(1300, 440, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("20232b"))
	var x := 30
	for radius: float in [0.0, 0.5, 0.22]:
		var tile := _masked(flat, 360, radius)
		sheet.blend_rect(tile, Rect2i(0, 0, 360, 360), Vector2i(x, 40))
		x += 390
	for size: int in [96, 48]:
		var tile := _masked(flat, size, 0.5 if size == 96 else 0.22)
		sheet.blend_rect(tile, Rect2i(0, 0, size, size), Vector2i(x + 4, 100 if size == 96 else 260))
	return sheet


func _masked(flat: Image, size: int, radius: float) -> Image:
	var tile := flat.duplicate() as Image
	tile.resize(size, size, Image.INTERPOLATE_LANCZOS)
	var r := radius * size
	for y in size:
		for x in size:
			var p := Vector2(x + 0.5, y + 0.5)
			var near := p.clamp(Vector2(r, r), Vector2(size - r, size - r))
			var alpha := clampf(r - p.distance_to(near) + 0.5, 0.0, 1.0) if r > 0.0 else 1.0
			var color := tile.get_pixel(x, y)
			color.a *= alpha
			tile.set_pixel(x, y, color)
	return tile
