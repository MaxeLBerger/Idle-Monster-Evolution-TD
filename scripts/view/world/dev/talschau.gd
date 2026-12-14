extends SceneTree
## Talschau: startet das echte Spiel auf jeder Karte, stellt Monster auf, fotografiert und misst.
## Start über talschau.ps1. Argumente: `-- <Ordner> [karte,karte] [ansicht,ansicht]`.
## Ansichten: frei, kampf, quelle, tor, mitte, weit, mass. Dazu "sparsam": Grafik wie auf dem Handy.
## Rührt weder Spielstand noch Einstellungen des Spielers an.

const SAVE := "user://talschau_spielstand.json"

var _dir := "user://talschau"
var _maps: PackedStringArray = []
var _views: PackedStringArray = ["frei", "kampf", "quelle", "tor", "mass"]
var _main: Main


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_dir = args[0]
	if args.size() > 1 and args[1] != "alle":
		_maps = args[1].split(",", false)
	if args.size() > 2:
		_views = args[2].split(",", false)
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(_dir)
	TalSettings.path = "user://pruef_einstellungen.cfg"
	TalSettings.reset_cache()
	SaveStore.delete(SAVE)
	var settings := GameSettings.load_from(TalSettings.shared_path())
	var before := settings.quality
	settings.quality = "niedrig" if _views.has("sparsam") else "hoch"
	settings.save(TalSettings.shared_path())
	_main = (load("res://main.tscn") as PackedScene).instantiate() as Main
	_main.save_path = SAVE
	root.add_child(_main)
	await _frames(2)
	for id: String in MonsterCatalog.ALL:
		if _main.profile.monsters.size() < 5 and not _main.profile.monsters.has(id):
			_main.profile.monsters[id] = {"level": 6, "stage": 2, "shards": 0}
	_main.profile.team = _main.profile.monsters.keys()
	if _maps.is_empty():
		_maps = PackedStringArray(MapData.ids())
	for map_id in _maps:
		await _map(map_id)
	SaveStore.delete(SAVE)
	settings.quality = before
	settings.save(TalSettings.shared_path())
	quit(0)


func _map(id: String) -> void:
	_main.hub.selected_map = id
	var began := Time.get_ticks_msec()
	_main.start_battle()
	print("Karte %s: Aufbau in %d ms" % [id, Time.get_ticks_msec() - began])
	var sim := _main.sim
	if _views.has("frei"):
		_main.picked = sim.team.keys()[0]
		_main.valley.highlight_slots(-1, [], true)
		await _frames(50)
		await _save(id + "_frei")
		_main.picked = ""
	sim.tau = 100000
	sim.lives = 1000
	var team: Array = sim.team.keys()
	for n in mini(team.size() + 1, sim.map.slots.size()):
		_main.picked = team[n % team.size()]
		_main.tap(n)
	_main.tap(-1)
	sim.wave = 6
	sim.start_wave()
	await _frames(60 * 9)
	if _views.has("kampf"):
		await _save(id + "_kampf")
	var view := _main.valley
	if _views.has("quelle"):
		await _close(id + "_quelle", view.layout.spring, 14.0, -40.0)
	if _views.has("tor"):
		await _close(id + "_tor", view.layout.gate, 14.0, -36.0)
	if _views.has("mitte"):
		await _close(id + "_mitte", sim.map.bounds.get_center(), 17.0, -52.0)
	if _views.has("weit"):
		await _close(id + "_weit", sim.map.bounds.get_center(), 62.0, -27.0)
	if _views.has("mass"):
		await _measure(id)
	_main.end_battle()
	await _frames(5)


## Nahaufnahme ohne Oberfläche: die Kamera wird für dieses Bild von Hand gestellt.
func _close(label: String, at: Vector2, distance: float, pitch: float) -> void:
	var rig := _main.camera_rig
	var keep := rig.camera.transform
	rig.set_process(false)
	_main.hud.visible = false
	rig.camera.transform = CameraRig.view_transform(at, distance, pitch)
	await _save(label)
	_main.hud.visible = true
	rig.camera.transform = keep
	rig.set_process(true)


func _measure(id: String) -> void:
	await _frames(30)
	var count := 300
	var began := Time.get_ticks_usec()
	var draws := 0.0
	var tris := 0.0
	for n in count:
		await process_frame
		draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		tris += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	var ms := (Time.get_ticks_usec() - began) / 1000.0 / count
	print("MASS %s: %.2f ms je Bild, %d Zeichenaufrufe, %d Dreiecke, %d Gegner" % [id, ms, roundi(draws / count), roundi(tris / count), _main.sim.enemies.size()])


func _frames(count: int) -> void:
	for n in count:
		await process_frame


func _save(label: String) -> void:
	await _frames(4)
	await RenderingServer.frame_post_draw
	var path := _dir.path_join(label + ".png")
	if root.get_texture().get_image().save_png(path) != OK:
		push_error("Bild nicht gespeichert: " + path)
		return
	print("SHOT ", path)
