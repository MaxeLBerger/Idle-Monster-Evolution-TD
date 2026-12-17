extends SceneTree
## Figurenschau: stellt alle Figuren auf, fotografiert sie und misst die Bildrate.
## Start über figurenschau.ps1. Argumente: `-- <Ordner> [blaetter|spiel|bewegung|portraets|last|kampf]`.

const LINES: Array[String] = [
	"moosling", "glutfunk", "troepfling", "kiesling", "zirpel", "pusteling",
	"wolkling", "pilzling", "leuchtling", "perling", "kristalling", "flammling",
]
const FOES: Array[String] = ["nebling", "huscher", "klotz", "motte", "panzer", "nebelfuerst"]
const NEW_FOES: Array[String] = ["irrlicht", "schildwicht", "pflegerin", "blase", "fetzen"]

var _dir := "user://figuren"
var _mode := "alles"
var _stage: Node3D
var _camera: Camera3D


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_dir = args[0]
	if args.size() > 1:
		_mode = args[1]
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(_dir)
	if _mode == "kampf":
		# Eigener Aufbau mit dem echten Tal, deshalb ohne die Bühne.
		await _battle()
		quit(0)
		return
	_build_stage()
	if _mode in ["alles", "blaetter"]:
		await _sheets()
	if _mode in ["alles", "spiel"]:
		await _game_view()
	if _mode in ["alles", "zustand"]:
		await _states()
	if _mode in ["alles", "bewegung"]:
		await _motion()
	if _mode in ["alles", "portraets"]:
		await _portraits()
	if _mode in ["alles", "last"]:
		await _load_test()
	quit(0)


func _build_stage() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("a8cfe0")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("b9bdf0")
	env.environment.ambient_light_energy = 0.6
	env.environment.glow_enabled = true
	env.environment.glow_intensity = 0.35
	env.environment.glow_bloom = 0.0
	env.environment.glow_hdr_threshold = 1.1
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -38, 0)
	sun.light_color = Color("ffe3b0")
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(200, 200)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("80ad55")
	mat.roughness = 1.0
	ground.material_override = mat
	root.add_child(ground)
	_camera = Camera3D.new()
	root.add_child(_camera)
	_stage = Node3D.new()
	root.add_child(_stage)


func _clear() -> void:
	for child in _stage.get_children():
		_stage.remove_child(child)
		child.free()


func _look(target: Vector3, pitch: float, distance: float, fov: float = 30.0, yaw: float = 0.0) -> void:
	var dir := Vector3(0, sin(deg_to_rad(pitch)), cos(deg_to_rad(pitch))).rotated(Vector3.UP, deg_to_rad(yaw))
	_camera.fov = fov
	_camera.position = target + dir * distance
	_camera.basis = Basis.looking_at(-dir)
	_camera.make_current()


func _put(figure: UnitFigure, at: Vector3, yaw: float = 0.0) -> UnitFigure:
	figure.position = at
	figure.rotation.y = deg_to_rad(yaw)
	figure.face(figure.rotation.y)
	_stage.add_child(figure)
	return figure


func _save(label: String, wait: int = 24) -> void:
	for n in wait:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := _dir.path_join(label + ".png")
	if root.get_texture().get_image().save_png(path) != OK:
		push_error("Bild nicht gespeichert: " + path)
		quit(1)
		return
	print("SHOT ", path)


## Je drei Linien mit allen Stufen, schräg von vorn, dazu die Nebelwesen.
func _sheets() -> void:
	@warning_ignore("integer_division")
	var pages := (LINES.size() + 2) / 3
	for page in pages:
		_clear()
		for row in 3:
			var idx := page * 3 + row
			if idx >= LINES.size():
				break
			var id := LINES[idx]
			for stage in 3:
				_put(UnitFactory.monster(id, stage + 1), Vector3((stage - 1) * 2.3 + (0.2 if stage == 2 else 0.0), 0, (row - 1) * 3.4), 14.0)
		_look(Vector3(0.1, 0.55, 0.15), 40.0, 17.5, 30.0)
		await _save("monster_%d" % (page + 1))
	_clear()
	for i in 5:
		_put(UnitFactory.enemy(FOES[i]), Vector3((i - 2) * 1.75, 0, 1.6), 16.0)
	var boss := _put(UnitFactory.enemy("nebelfuerst"), Vector3(0, 0, -1.8), 10.0)
	boss.set_health(0.62)
	var hurt_one := _stage.get_child(2) as UnitFigure
	hurt_one.set_health(0.4)
	_look(Vector3(0, 0.95, -0.1), 27.0, 15.5, 30.0)
	await _save("gegner")
	_look(Vector3(0, 1.6, -1.8), 18.0, 9.0, 30.0)
	await _save("nebelfuerst")
	_clear()
	for i in NEW_FOES.size():
		_put(UnitFactory.enemy(NEW_FOES[i]), Vector3((i - 2) * 1.6, 0, 0.6), 16.0)
		_put(UnitFactory.enemy(FOES[i]), Vector3((i - 2) * 1.6, 0, -1.9), 16.0)
	_look(Vector3(0, 0.6, -0.4), 27.0, 14.0, 30.0)
	await _save("gegner_neu")
	_look(Vector3(0, 0.6, 0.6), 24.0, 9.5, 36.0)
	await _save("gegner_neu_nah")
	# Nahaufnahme je Linie, um Details zu prüfen
	for id in LINES:
		_clear()
		for stage in 3:
			_put(UnitFactory.monster(id, stage + 1), Vector3([-1.55, -0.15, 1.75][stage], 0, 0), 20.0)
		_look(Vector3(0.1, 0.8, 0), 22.0, 8.2, 30.0)
		await _save("linie_" + id)


## Echte Kampfszene mit Tal, Kamera und UnitViews.
func _battle() -> void:
	var map := MapData.new()
	var team := {}
	var stages := [3, 2, 1, 3, 2, 1]
	for i in mini(LINES.size(), 6):
		team[LINES[i]] = {"stage": stages[i], "level": 3}
	var sim := BattleSim.new(map, team)
	sim.tau = 99999
	var battle := Node3D.new()
	root.add_child(battle)
	var valley := ValleyView.new()
	battle.add_child(valley)
	valley.build(map)
	var rig := CameraRig.new()
	battle.add_child(rig)
	rig.setup(map.bounds)
	var units := UnitViews.new()
	battle.add_child(units)
	units.bind(sim)
	var slots := [2, 1, 6, 7, 3, 5]
	for i in mini(LINES.size(), 6):
		sim.place(LINES[i], slots[i])
	sim.upgrade(2)
	sim.upgrade(2)
	sim.upgrade(6)
	for wave in [9, 10]:
		sim.wave = wave - 1
		sim.start_wave()
		for i in 60 * (13 if wave == 10 else 9):
			sim.tick(1.0 / 60.0)
			if i % 6 == 0:
				await process_frame
		units.show_range(2)
		await _save("kampf_welle_%d" % wave, 3)
		while sim.wave_active and not sim.lost:
			sim.tick(1.0 / 20.0)
		await _save("kampf_nach_%d" % wave, 40)


## So sieht man sie im Kampf: Kamera wie CameraRig bei 16:9.
func _game_view() -> void:
	_clear()
	for i in LINES.size():
		for stage in 3:
			_put(UnitFactory.monster(LINES[i], stage + 1), Vector3(-11.0 + i * 4.4, 0, -4.5 + stage * 3.4))
	for i in FOES.size():
		var foe := _put(UnitFactory.enemy(FOES[i]), Vector3(-11.0 + i * 4.4, 0, 6.4), 63.0)
		foe.set_health(0.7)
	var strong := _stage.get_child(1) as UnitFigure
	strong.set_boost(3)
	strong.show_range(3.1)
	(_stage.get_child(4) as UnitFigure).set_boost(2)
	_look(Vector3(0, 0, 0), 52.0, 30.7, 40.0)
	await _save("spielansicht", 40)


## Stärkungen 1 bis 5, Schild, Betäubung, Wurzeln und die Phasen des Nebelfürsten.
func _states() -> void:
	for id: String in ["moosling", "glutfunk", "zirpel"]:
		_clear()
		for level in BattleSim.MAX_BOOST:
			_put(UnitFactory.monster(id, 1), Vector3((level - 2) * 1.9, 0, 1.3), 12.0).set_boost(level + 1)
			_put(UnitFactory.monster(id, 3), Vector3((level - 2) * 2.7, 0, -2.0), 12.0).set_boost(level + 1)
		_look(Vector3(0, 0.6, -0.2), 34.0, 15.5, 36.0)
		await _save("staerke_" + id, 40)
	_clear()
	_put(UnitFactory.enemy("schildwicht"), Vector3(-4.2, 0, 0), 12.0).set_shield(1.0)
	var half := _put(UnitFactory.enemy("schildwicht"), Vector3(-2.6, 0, 0), 12.0)
	half.set_shield(0.35)
	half.set_health(0.8)
	var gone := _put(UnitFactory.enemy("nebling"), Vector3(-1.1, 0, 0), 12.0)
	gone.set_shield(1.0)
	gone.set_shield(0.0)
	_put(UnitFactory.enemy("klotz"), Vector3(0.7, 0, 0), 12.0).set_stun("wurzel")
	_put(UnitFactory.enemy("huscher"), Vector3(2.4, 0, 0), 12.0).set_stun("wurzel")
	_put(UnitFactory.enemy("nebling"), Vector3(3.8, 0, 0), 12.0).set_stun("betaeubt")
	_put(UnitFactory.monster("kiesling", 2), Vector3(5.4, 0, 0), 12.0).set_stun("betaeubt")
	_look(Vector3(0.6, 0.6, 0), 30.0, 12.5, 40.0)
	await _save("zustaende", 40)
	_clear()
	for i in 3:
		var boss := _put(UnitFactory.enemy("nebelfuerst"), Vector3((i - 1) * 4.6, 0, 0), 8.0)
		boss.set_phase(i + 1)
		boss.set_health([1.0, 0.6, 0.3][i])
		if i == 1:
			boss.set_shield(0.8)
	_look(Vector3(0, 1.7, 0), 24.0, 18.5, 34.0)
	await _save("phasen", 90)


## Angriff, Treffer, Freude, Auftauchen und Verpuffen als Bildfolge.
func _motion() -> void:
	var ids := ["moosling", "glutfunk", "troepfling", "kiesling", "zirpel", "pusteling"]
	for step: Array in [["ruhe", 0], ["ausholen", 4], ["schlag", 11], ["treffer", 3], ["freude", 20], ["auftauchen", 14], ["verpuffen", 10]]:
		_clear()
		var figures: Array[UnitFigure] = []
		for i in ids.size():
			figures.append(_put(UnitFactory.monster(ids[i], 2), Vector3((i - 2.5) * 1.55, 0, 0), 20.0))
		figures.append(_put(UnitFactory.enemy("nebling"), Vector3(-2.3, 0, 2.1), 20.0))
		figures.append(_put(UnitFactory.enemy("klotz"), Vector3(0.0, 0, 2.3), 20.0))
		figures.append(_put(UnitFactory.enemy("panzer"), Vector3(2.4, 0, 2.1), 30.0))
		_look(Vector3(0, 0.6, 0.6), 30.0, 13.0, 30.0)
		for n in 10:
			await process_frame
		for figure in figures:
			match step[0]:
				"ausholen", "schlag": figure.attack(figure.position + Vector3(1.0, 0, 2.0))
				"treffer":
					figure.hurt()
					figure.set_health(0.5)
				"freude": figure.celebrate()
				"auftauchen": figure.appear()
				"verpuffen": figure.vanish()
		await _save("bewegung_" + str(step[0]), int(step[1]))


## Porträts wie im Lager: eigene Welt, durchsichtiger Hintergrund, ein Licht.
func _portraits() -> void:
	_clear()
	var sheet := Image.create(6 * 256, 4 * 256, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("6b4a33"))
	for row in 4:
		for col in 6:
			var view := SubViewport.new()
			view.size = Vector2i(256, 256)
			view.own_world_3d = true
			view.transparent_bg = true
			view.msaa_3d = Viewport.MSAA_4X
			view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			root.add_child(view)
			var figure := UnitFactory.monster(LINES[col], row + 1) if row < 3 else UnitFactory.enemy(FOES[col])
			view.add_child(figure)
			UnitFactory.portrait_setup(view, figure)
			for n in 6:
				await process_frame
			await RenderingServer.frame_post_draw
			var image := view.get_texture().get_image()
			image.convert(Image.FORMAT_RGBA8)
			sheet.blend_rect(image, Rect2i(0, 0, 256, 256), Vector2i(col * 256, row * 256))
			view.queue_free()
	var path := _dir.path_join("portraets.png")
	sheet.save_png(path)
	print("SHOT ", path)


## 80 verletzte Gegner und 10 gestärkte Monster: Bildrate und Zeichenaufrufe ohne Begrenzung.
func _load_test() -> void:
	for id in LINES:
		for stage in 3:
			_count(UnitFactory.monster(id, stage + 1), "%s_%d" % [id, stage + 1])
	for id in FOES + NEW_FOES:
		_count(UnitFactory.enemy(id), id)
	_clear()
	_look(Vector3(0, 0, 0), 52.0, 30.7, 40.0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await _measure("leer")
	var foes: Array[UnitFigure] = []
	for i in 80:
		var kinds := FOES.slice(0, 5) + NEW_FOES
		var foe := _put(UnitFactory.enemy(kinds[i % 10]), Vector3(-12.0 + (i % 16) * 1.6, 0, -5.0 + floorf(i / 16.0) * 2.4), 90.0)
		foe.set_health(0.6)
		if i % 10 == 6:
			foe.set_shield(0.7)
		if i % 7 == 0:
			foe.set_stun("betaeubt" if i % 2 == 0 else "wurzel")
		foes.append(foe)
	_put(UnitFactory.enemy("nebelfuerst"), Vector3(12.5, 0, 7.0)).set_phase(3)
	for i in 10:
		var m := _put(UnitFactory.monster(LINES[i % 6], 3), Vector3(-11.0 + i * 2.3, 0, 7.0))
		m.set_field(true)
		m.set_boost(BattleSim.MAX_BOOST)
	await _measure("80_gegner", foes)
	await _save("last", 2)


func _measure(label: String, moving: Array[UnitFigure] = []) -> void:
	for n in 30:
		await process_frame
	var frames := 240
	var start := Time.get_ticks_usec()
	var script_us := 0
	for n in frames:
		for f in moving:
			f.position.x += 0.012
			if f.position.x > 13.0:
				f.position.x = -13.0
		# Reine Rechenzeit der Animation: ein zusätzlicher Schritt ohne Zeitfortschritt.
		var t := Time.get_ticks_usec()
		for f in moving:
			f.advance(0.0)
		script_us += Time.get_ticks_usec() - t
		await process_frame
	var seconds := (Time.get_ticks_usec() - start) / 1000000.0
	var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var tris := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	print("SHOT LAST %s fps=%.0f ms=%.2f animation_ms=%.2f draws=%d dreiecke=%d" % [label, frames / seconds, seconds * 1000.0 / frames,
			script_us / 1000.0 / frames, draws, tris])


func _count(figure: UnitFigure, label: String) -> void:
	print("SHOT FIGUR %s teile=%d dreiecke=%d" % [label, figure.mesh_count(), figure.triangle_count()])
	figure.free()
