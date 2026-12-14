extends SceneTree
## Rendert die Entwürfe für das App-Symbol aus den echten Figuren und dem echten Tal.
## Start über symbol.ps1. Argumente: `-- <Ordner>`.
##
## Je Entwurf entstehen die zwei Ebenen des adaptiven Android-Symbols (108 dp, sichtbar sind die
## mittleren 72 dp) und daraus das flache Symbol als Ausschnitt der Mitte. So zeigen alle
## Ausgaben dasselbe Bild.

const CANVAS := 1536
## Anteil der Ebenen, den ein Gerät sichtbar lässt (72 von 108 dp).
const VISIBLE := 2.0 / 3.0

var _dir := "user://symbol"


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_dir = args[0]
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(_dir)
	seed(2026)
	ValleyView.calm_motion = false
	ValleyView.low_detail = false
	var sheets: Array[Image] = []
	sheets.append(await _draft_monster("a_glutfunk"))
	sheets.append(await _draft_spring("b_quellstein"))
	_compare(sheets)
	quit(0)


## A: der Kopf eines Start-Monsters vor dem weichgezeichneten Tal.
func _draft_monster(label: String) -> Image:
	var map := MapData.new()
	var valley_port := _viewport(false)
	var valley := ValleyView.new()
	valley_port.add_child(valley)
	valley.build(map)
	var focus := Vector3(-2.0, 0.6, -1.0)
	_camera(valley_port, focus, Vector3(0.0, 0.42, 1.0), 17.0, 34.0)
	var back := await _shot(valley_port)
	valley_port.queue_free()
	_soften(back, 110)
	_tint(back, Color("2b3f86"), Color("58c6c4"), 0.62)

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
	return _write(label, front, back)


## B: der Quellstein mit Tautropfen im Tal.
func _draft_spring(label: String) -> Image:
	var map := MapData.new()
	var valley_port := _viewport(false)
	var valley := ValleyView.new()
	valley_port.add_child(valley)
	valley.build(map)
	var spring := Vector3(valley.layout.spring.x, 0.0, valley.layout.spring.y)
	var focus := spring + Vector3(0.0, 1.72, 0.0)
	var view_dir := Vector3(0.0, 0.34, 1.0)
	var tan_half := 2.45 / 9.0 / VISIBLE
	var fov := rad_to_deg(atan(tan_half)) * 2.0
	_camera(valley_port, focus, view_dir, 9.0, fov)

	var port := _viewport(true)
	var root_node := Node3D.new()
	port.add_child(root_node)
	# Dasselbe Licht wie im Tal, aber freigestellt.
	for child in valley.find_children("*", "", true, false):
		if child is DirectionalLight3D:
			root_node.add_child(child.duplicate())
		elif child is WorldEnvironment:
			var env := WorldEnvironment.new()
			env.environment = (child as WorldEnvironment).environment.duplicate()
			env.environment.background_mode = Environment.BG_CLEAR_COLOR
			env.environment.glow_enabled = false
			env.environment.fog_enabled = false
			root_node.add_child(env)
	var stage := ValleyStage.new(root_node, valley.layout, false, false)
	var gem := ValleySpring.new()
	root_node.add_child(gem)
	gem.build(stage)
	_camera(port, focus, view_dir, 9.0, fov)
	await _frames(40)
	var front := await _shot(port)
	port.queue_free()

	# Hintergrund: dasselbe Tal, ohne das Becken doppelt scharf zu zeigen.
	var back := await _shot(valley_port)
	valley_port.queue_free()
	_soften(back, 200)
	_tint(back, Color("1d2154"), Color("34628a"), 0.66)
	# Leuchten der Quelle hinter Kristallen und Tautropfen.
	_glow(back, Vector2(0.5, 0.47), 0.3, Color("5fd8d0"), 0.75)
	return _write(label, front, back)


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


## Runder Lichtschein, Ort und Radius als Anteil der Ebene.
func _glow(image: Image, at: Vector2, radius: float, color: Color, strength: float) -> void:
	var center := at * CANVAS
	var reach := radius * CANVAS
	for y in CANVAS:
		for x in CANVAS:
			var d := Vector2(x, y).distance_to(center) / reach
			if d >= 1.0:
				continue
			var pixel := image.get_pixel(x, y)
			image.set_pixel(x, y, pixel.lerp(color, strength * pow(1.0 - d, 1.6)))


## Legt Ebenen und flaches Symbol ab und gibt das Blatt mit den Masken zurück.
func _write(label: String, front: Image, back: Image) -> Image:
	var layers := _dir.path_join(label)
	DirAccess.make_dir_recursive_absolute(layers)
	front.save_png(layers.path_join("vordergrund_voll.png"))
	back.save_png(layers.path_join("hintergrund_voll.png"))
	var full := back.duplicate() as Image
	full.blend_rect(front, Rect2i(0, 0, CANVAS, CANVAS), Vector2i.ZERO)
	var side := roundi(CANVAS * VISIBLE)
	var offset := (CANVAS - side) / 2
	var flat := full.get_region(Rect2i(offset, offset, side, side))
	flat.save_png(layers.path_join("symbol_1024.png"))
	print("SHOT ", layers.path_join("symbol_1024.png"))
	return _sheet(flat)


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


func _compare(sheets: Array[Image]) -> void:
	var out := Image.create_empty(1300, 440 * sheets.size(), false, Image.FORMAT_RGBA8)
	for i in sheets.size():
		out.blit_rect(sheets[i], Rect2i(0, 0, 1300, 440), Vector2i(0, 440 * i))
	out.save_png(_dir.path_join("entwuerfe.png"))
	print("SHOT ", _dir.path_join("entwuerfe.png"))
