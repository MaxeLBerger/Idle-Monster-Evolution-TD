extends SceneTree
## Store-Bilder aus dem echten Spiel. Start über bilder.ps1. Argumente: `-- <Ordner> [nur,diese,namen]`.
##
## Das Spiel läuft in einem eigenen Bildfenster (SubViewport), damit die Größe nicht vom
## Bildschirm abhängt. Die Oberfläche rechnet dabei wie im Spiel auf 900 Zeilen.
## Nutzt eigene Spielstand- und Einstellungsdateien, der echte Stand bleibt unberührt.

const SAVE := "user://store_spielstand.json"
const SETTINGS := "user://store_einstellungen.cfg"
## Ordner -> Bildgröße. 16:9 gilt für Telefon und Tablet.
const SIZES: Dictionary = {"telefon": Vector2i(1920, 1080), "tablet10": Vector2i(2560, 1440)}
## Vorstellungsgrafik (1024 x 500), doppelt so groß gerechnet und dann verkleinert.
const FEATURE := Vector2i(1024, 500)
const JPG_QUALITY := 0.92

var _dir := "user://store"
var _only: PackedStringArray = []
var _port: SubViewport
var _main: Main


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_dir = args[0]
	if args.size() > 1:
		_only = args[1].split(",", false)
	_run.call_deferred()


func _run() -> void:
	seed(2026)
	for folder: String in SIZES:
		DirAccess.make_dir_recursive_absolute(_dir.path_join(folder))
	_clean_up()
	TalSettings.path = SETTINGS
	TalSettings.reset_cache()
	var settings := GameSettings.load_from(TalSettings.shared_path())
	settings.quality = "hoch"
	settings.save(TalSettings.shared_path())
	_write_profile()

	_port = SubViewport.new()
	_port.own_world_3d = true
	_port.msaa_3d = Viewport.MSAA_4X
	_port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_resize(SIZES["telefon"])
	root.add_child(_port)
	_main = (load("res://main.tscn") as PackedScene).instantiate() as Main
	_main.save_path = SAVE
	_port.add_child(_main)
	_main.hub.rng.seed = 5

	await _feature()
	await _lager()
	await _battle()
	await _boss()
	await _map("mondhain", "03_mondhain")
	_clean_up()
	_port.queue_free()
	await _frames(30)
	quit(0)


## Titelbild des Spiels ohne Knöpfe: Schriftzug über dem Tal.
func _feature() -> void:
	if not _wanted("vorstellung"):
		return
	var title := _main.hub.title
	if title == null:
		push_error("Kein Titelbild für die Vorstellungsgrafik.")
		return
	title.play_button.visible = false
	for node in title.find_children("*", "Button", true, false):
		(node as Button).visible = false
	_resize(FEATURE * 2)
	await _frames(60)
	var image := await _grab()
	image.resize(FEATURE.x, FEATURE.y, Image.INTERPOLATE_LANCZOS)
	_store(image, _dir.path_join("vorstellung_1024x500.jpg"))
	title.play_button.visible = true
	_resize(SIZES["telefon"])


func _lager() -> void:
	if _main.hub.title != null:
		_main.hub.title.play_button.pressed.emit()
	await _frames(60)
	await _shot("04_lager")

	var monsters := _main.hub.open_way("monster") as TalMonsterScreen
	monsters.select("glutfunk")
	await _shot("05_monster", 40)
	# Verwandlung: der fertig aufgezogene Moosling wird zum Mooswart.
	monsters.select("moosling")
	if not monsters.evolve():
		push_error("Die Verwandlung für das Bild ging nicht: Spielstand anpassen.")
	await _frames(150)
	await _shot("06_verwandlung", 40)
	_main.hub.close_screens()
	await _frames(10)

	var summon := _main.hub.open_way("beschwoeren") as TalSummonScreen
	await _shot("07_beschwoeren", 50)
	assert(summon != null)
	_main.hub.close_screens()
	await _frames(10)

	_main.hub.open_way("truhe")
	await _shot("08_truhe", 50)
	_main.hub.close_screens()
	await _frames(10)


## Die Quellwiese mit vollem Team mitten in Welle 8.
func _battle() -> void:
	if not _wanted("01_kampf"):
		return
	_start("quellwiese", [1, 2, 5, 6, 7, 3], 1)
	_main.sim.wave = 6
	_main.sim.start_wave()
	await _play(15.0)
	_main.sim.tau = 265
	_main.sim.resources_changed.emit()
	await _shot("01_kampf", 2)
	_main.end_battle()
	await _leave()


## Der Nebelfürst auf dem Weg.
func _boss() -> void:
	if not _wanted("02_nebelfuerst"):
		return
	# Schwach besetzt, damit der Fürst es weit ins Bild schafft.
	_start("quellwiese", [1, 2, 6], 0)
	_main.sim.wave = 9
	_main.sim.start_wave()
	var guard := 0
	while guard < 60 * 60 and not _boss_reached(13.0):
		await physics_frame
		guard += 1
	if not _boss_reached(13.0):
		push_error("Der Nebelfürst war nicht im Bild.")
	_main.sim.tau = 180
	_main.sim.resources_changed.emit()
	await _look_at(Vector2(0.5, -4.0), 0.62)
	# Warten, bis die Ansage zum Gestaltwandel verblasst ist.
	await _play(3.2)
	await _shot("02_nebelfuerst", 2)
	_main.end_battle()
	await _leave()


func _map(id: String, label: String) -> void:
	if not _wanted(label):
		return
	_start(id, [0, 1, 6, 7, 8, 3], 1)
	_main.sim.wave = 5
	_main.sim.start_wave()
	await _play(6.0)
	_main.sim.tau = 310
	_main.sim.resources_changed.emit()
	await _shot(label, 2)
	_main.end_battle()
	await _leave()


## Stellt das Team auf die genannten Plätze und stärkt jedes Monster `boost` mal.
func _start(map_id: String, slots: Array, boost: int) -> void:
	_main.hub.selected_map = map_id
	_main.start_battle()
	_main.sim.tau = 100000
	var team: Array = _main.sim.team.keys()
	for i in slots.size():
		var slot: int = slots[i]
		if slot >= _main.sim.map.slots.size():
			continue
		for n in team.size():
			if _main.sim.place(team[(i + n) % team.size()], slot) != null:
				break
	for slot_id: int in _main.sim.monsters:
		for n in boost:
			_main.sim.upgrade(slot_id)


## Zoomt und schiebt wie mit Mausrad und Ziehen, bis der Punkt in der Bildmitte liegt.
func _look_at(ground: Vector2, zoom: float) -> void:
	var rig := _main.camera_rig
	var center := _main.get_viewport().get_visible_rect().size * 0.5
	rig.zoom_at(center, zoom)
	for n in 60:
		await process_frame
	rig.drag(rig.camera.unproject_position(Vector3(ground.x, 0.0, ground.y)), center)


func _play(seconds: float) -> void:
	for n in roundi(seconds * 60.0):
		await physics_frame


func _boss_reached(distance: float) -> bool:
	return _main.sim.enemies.any(func(e: EnemyUnit) -> bool: return e.id == "nebelfuerst" and e.distance >= distance)


## Nach dem Kampf das Ergebnisfenster wegklicken.
func _leave() -> void:
	await _frames(30)
	_main.hub.close_screens()
	await _frames(10)


func _write_profile() -> void:
	var p := Profile.new()
	p.gold = 2450
	p.essence = 260
	p.crystals = 230
	p.best_wave = 24
	p.last_collect = GameClock.now() - 6 * 3600 - 1500
	p.account_xp = AccountLevel.total_xp_for(10) + 120
	p.tutorial = {"seen": [], "done": true}
	p.stats = {"waves": 96, "kills": 1840, "battles": 17, "level_ups": 70, "summons": 23}
	p.monsters = {
		"moosling": {"level": 14, "stage": 1, "shards": 24},
		"glutfunk": {"level": 18, "stage": 2, "shards": 45},
		"troepfling": {"level": 15, "stage": 2, "shards": 30},
		"kiesling": {"level": 32, "stage": 3, "shards": 12},
		"zirpel": {"level": 11, "stage": 2, "shards": 8},
		"pusteling": {"level": 9, "stage": 1, "shards": 3},
	}
	p.team = ["moosling", "glutfunk", "troepfling", "kiesling", "zirpel"]
	if not p.save(SAVE):
		push_error("Spielstand für die Bilder nicht gespeichert.")


func _clean_up() -> void:
	SaveStore.delete(SAVE)
	for path: String in [SETTINGS, SETTINGS.get_basename() + ".json"]:
		SaveStore.delete(path)


func _wanted(label: String) -> bool:
	return _only.is_empty() or _only.has(label)


func _resize(size: Vector2i) -> void:
	_port.size = size
	_port.size_2d_override = Vector2i(roundi(900.0 * size.x / size.y), 900)
	_port.size_2d_override_stretch = true


func _frames(count: int) -> void:
	for n in count:
		await process_frame


func _grab() -> Image:
	await RenderingServer.frame_post_draw
	var image := _port.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	return image


## Nimmt das Bild in allen Größen auf.
func _shot(label: String, settle: int = 20) -> void:
	await _frames(settle)
	if not _wanted(label):
		return
	for folder: String in SIZES:
		_resize(SIZES[folder])
		await _frames(3)
		_store(await _grab(), _dir.path_join(folder).path_join(label + ".jpg"))
	_resize(SIZES["telefon"])


func _store(image: Image, path: String) -> void:
	if image.save_jpg(path, JPG_QUALITY) != OK:
		push_error("Bild nicht gespeichert: " + path)
		return
	print("SHOT %s %dx%d" % [path, image.get_width(), image.get_height()])
