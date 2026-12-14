extends SceneTree
## Bildlauf durch alle Bildschirme der Oberfläche mit dem echten Spiel. Braucht ein Fenster.
## Godot immer über den gemeinsamen Mutex starten (tools/godot.ps1), Aufruf:
##   godot --path . --fixed-fps 60 --script res://scripts/ui/dev/ui_shots.gd -- --out <Ordner> [--only a,b]
## --lang de|en wählt die Sprache (ohne Angabe Deutsch).
## Nutzt eigene Spielstand- und Einstellungsdateien, der echte Stand bleibt unberührt.

const SAVE := "user://ui_shot_spielstand.json"
const SETTINGS := "user://ui_shot_einstellungen.cfg"

var _dir: String = "user://ui_shots"
var _only: PackedStringArray = []
var _lang: String = "de"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--out")
	if i >= 0 and i + 1 < args.size():
		_dir = args[i + 1]
	i = args.find("--only")
	if i >= 0 and i + 1 < args.size():
		_only = args[i + 1].split(",")
	i = args.find("--lang")
	if i >= 0 and i + 1 < args.size():
		_lang = args[i + 1]
	DirAccess.make_dir_recursive_absolute(_dir)
	_run.call_deferred()


func _run() -> void:
	DirAccess.remove_absolute(SETTINGS)
	TalSettings.path = SETTINGS
	TalSettings.reset_cache()
	TalSettings.set_value("sprache", _lang)
	_write_profile()
	var main: Main = load("res://main.tscn").instantiate()
	main.save_path = SAVE
	root.add_child(main)
	var hub := main.hub

	await _shot("01_titel", 40)
	hub.title.play_button.pressed.emit()
	await _shot("02_lager", 50)
	if not hub.find_children("*", "TalTitle", true, false).is_empty():
		push_error("Das Titelbild steht nach dem Wechsel noch im Baum.")

	var event := hub.open_event()
	await _shot("44_ereignis")
	event.claim(0)
	await _shot("45_ereignis_abgeholt", 20)
	event.close()
	await _frames(3)

	hub.open_way("monster")
	await _shot("03_monster")
	var monsters: TalMonsterScreen = hub.current_screen()
	monsters.select("glutfunk")
	await _shot("04_monster_glutfunk", 10)
	monsters.select("moosling")
	monsters.evolve()
	await _shot("05_verwandlung_sammeln", 62)
	await _frames(70)
	await _shot("06_verwandlung_neu", 50)
	(hub.current_screen() as TalEvolution).close()
	await _shot("07_monster_stufe2", 15)
	monsters.select("kiesling")
	await _shot("08_monster_kiesling", 10)
	monsters.close()

	hub.open_way("beschwoeren")
	await _shot("09_beschwoeren")
	var summon: TalSummonScreen = hub.current_screen()
	hub.rng.seed = 5
	summon.summon()
	await _shot("10_ritual", 30)
	await _frames(40)
	await _shot("11_beschworen", 40)
	summon.close_reveal()
	summon.close()

	hub.open_way("truhe")
	await _shot("12_truhe")
	(hub.current_screen() as TalChestScreen).collect()
	await _shot("13_truhe_offen", 40)
	(hub.current_screen() as TalScreen).close()
	await _frames(3)

	var quests := hub.open_quests()
	await _shot("25_aufgaben")
	quests.show_tab("erfolge")
	await _shot("26_erfolge", 15)
	quests.close()
	await _frames(3)
	hub.open_maps()
	await _shot("27_karten")
	(hub.current_screen() as TalScreen).close()
	await _frames(3)
	var ten: TalSummonScreen = hub.open_way("beschwoeren")
	main.profile.crystals += 500
	ten.summon_ten()
	await _shot("28_zehnfach", 130)
	ten.close_reveal()
	ten.close()
	await _frames(3)

	hub.open_way("forschung")
	await _shot("14_forschung")
	(hub.current_screen() as TalScreen).close()

	hub.open_settings()
	await _shot("15_einstellungen")
	(hub.current_screen() as TalScreen).close()
	await _frames(3)

	main.profile.team = ["moosling", "glutfunk", "troepfling", "kiesling"]
	main.start_battle()
	await _shot("16_kampf_start", 45)
	var hud := main.hud
	hud.pick("moosling")
	await _shot("17_kampf_gewaehlt", 10)
	main.tap(1)
	for entry: Array in [["glutfunk", 2], ["troepfling", 5]]:
		hud.pick(entry[0])
		main.tap(entry[1])
	await _shot("18_kampf_aufgestellt", 10)
	main.sim.start_wave()
	await _shot("19_kampf_welle", 260)
	main.sim.tau = 400
	main.sim.resources_changed.emit()
	main.tap(2)
	await _shot("20_kampf_platz", 20)
	main.tap(1)
	await _shot("29_kampf_faehigkeit", 20)
	main.tap(-1)
	main.sim.lives = 14
	main.sim.resources_changed.emit()
	await _shot("30_kampf_quelle", 20)
	hud.open_pause()
	await _shot("21_pause", 20)
	(hud.find_children("*", "TalPauseScreen", true, false)[0] as TalScreen).close()
	var guard := 0
	while main.sim != null and main.sim.wave_active and guard < 6000:
		main.sim.tick(1.0 / 60.0)
		guard += 1
	await _shot("22_welle_geschafft", 30)
	main.end_battle()
	await _shot("23_ergebnis", 110)
	(hub.current_screen() as TalResultScreen).continue_button.pressed.emit()
	await _shot("24_lager_zurueck", 30)
	await _endless(main)
	await _enemies(main)
	await _guide(main)

	DirAccess.remove_absolute(SAVE)
	DirAccess.remove_absolute(SETTINGS)
	quit(0)


## Endloswelle: Vorschau mit Besonderheiten und vorgezogene Welle.
func _endless(main: Main) -> void:
	if not _wanted(["31", "32"]):
		return
	main.start_battle()
	await _frames(20)
	main.sim.wave = 21
	main.hud.pick("glutfunk")
	main.tap(2)
	main.hud.show_slot(-1)
	# Die Welle wurde von Hand gesetzt, die Vorschau muss davon erfahren.
	main.hud._show_preview()
	main.sim.resources_changed.emit()
	await _shot("31_vorschau_endlos", 25)
	main.sim.start_wave()
	for i in 1200:
		main.sim.tick(1.0 / 60.0)
		if main.sim.can_call_early():
			break
	await _shot("32_vorziehen", 60)
	main.end_battle()
	await _frames(60)
	main.hub.close_screens()


## Vorschau mit anfälligen Gegnern und eine Karte, deren Fähigkeit wartet.
func _enemies(main: Main) -> void:
	if not _wanted(["37", "38", "39"]):
		return
	main.start_battle()
	await _frames(20)
	main.hud.pick("moosling")
	main.tap(2)
	main.hud.show_slot(-1)
	for entry: Array in [[8, "37_vorschau_gegner"], [9, "38_vorschau_geteilt"]]:
		main.sim.wave = int(entry[0]) - 1
		main.hud._show_preview()
		main.sim.resources_changed.emit()
		await _shot(entry[1], 25)
	main.sim.set_autocast(2, false)
	main.sim.start_wave()
	for i in 600:
		main.sim.tick(1.0 / 60.0)
		if main.sim.can_cast(2):
			break
	await _shot("39_faehigkeit_wartet", 6)
	main.end_battle()
	await _frames(60)
	main.hub.close_screens()


## Ein neuer Stand: die Führung durch Lager und erste Welle, samt Peilung mit den Pfeiltasten.
func _guide(main: Main) -> void:
	if not _wanted(["33", "34", "35", "36", "40", "41", "42", "43"]):
		return
	main.profile = Profile.new()
	main.profile.last_collect = int(Time.get_unix_time_from_system())
	main.open_hub()
	await _shot("33_fuehrung_start", 40)
	_check_guide(main, "33")
	main.hub.guide.next_button.pressed.emit()
	await _shot("34_fuehrung_kampfknopf", 30)
	_check_guide(main, "34")
	main.start_battle()
	await _shot("35_fuehrung_aufstellen", 50)
	_check_guide(main, "35")
	main.hud.pick("moosling")
	main.tap(1)
	await _shot("36_fuehrung_welle", 30)
	_check_guide(main, "36")
	main.sim.start_wave()
	await _shot("40_fuehrung_abwehren", 30)
	_check_guide(main, "40")
	main.sim.tau = 500
	main.sim.resources_changed.emit()
	main.hud.pick("glutfunk")
	main.hud._hotkey(KEY_RIGHT)
	await _shot("41_tastatur_peilung", 20)
	# Mit dem echten main.gd aufstellen; verbindet es das Signal noch nicht selbst, tut es der Lauf.
	if not main.hud.slot_picked.is_connected(main.tap):
		main.hud.slot_picked.connect(main.tap)
	var aimed := main.hud.cursor_slot
	main.hud._hotkey(KEY_ENTER)
	if not main.sim.monsters.has(aimed):
		push_error("Mit der Tastatur wurde nichts aufgestellt (Platz %d)." % aimed)
	main.end_battle()
	await _frames(40)
	if main.hub.current_screen() is TalResultScreen:
		(main.hub.current_screen() as TalResultScreen).continue_button.pressed.emit()
	await _shot("42_fuehrung_heimkehr", 30)
	_check_guide(main, "42")
	main.hub.lager.show_message(Sprache.t("Heimgebracht: %d Gold, %d Essenz, %s") % [120, 4,
		Sprache.n("%d Kristall", "%d Kristalle", 20) % 20])
	await _shot("43_fuehrung_mit_meldung", 30)
	_check_guide(main, "43")


## Die Blase darf im Kampf weder Weg, Bauplätze noch Leisten verdecken,
## im Lager weder Monster, Namensschilder noch die obere Leiste.
func _check_guide(main: Main, label: String) -> void:
	var fighting := main.sim != null
	var guide: TalGuide = main.hud.guide if fighting else main.hub.guide
	if not guide.visible:
		push_error(label + ": die Führung fehlt")
		return
	var bubble := guide.bubble.get_global_rect()
	var blocks: Dictionary = {}
	var points: Dictionary = {}
	if fighting:
		var camera := root.get_camera_3d()
		var map := main.sim.map
		for i in map.slots.size():
			points["Bauplatz %d" % i] = camera.unproject_position(Vector3(map.slots[i].x, 0.6, map.slots[i].y))
		for i in int(map.length() * 2.0):
			var at := map.position_at(i * 0.5)
			points["Weg bei %d" % i] = camera.unproject_position(Vector3(at.x, 0.6, at.y))
		blocks["Quellen-Anzeige"] = main.hud._status_column.get_global_rect()
		blocks["Tempo-Knöpfe"] = main.hud._controls.get_global_rect()
	else:
		var lager := main.hub.lager
		blocks["obere Leiste"] = lager.top_bar.get_global_rect()
		blocks["Kartenknopf"] = lager.map_button.get_global_rect()
		if lager.toast_panel().is_visible_in_tree():
			blocks["Meldung"] = lager.toast_panel().get_global_rect()
		for id: String in lager._tags:
			blocks["Schild " + id] = (lager._tags[id] as Control).get_global_rect()
			points["Kopf " + id] = lager.backdrop.head_point(id)
	for name: String in blocks:
		if bubble.intersects(blocks[name]):
			push_error("%s: die Blase verdeckt %s (%s über %s)" % [label, name, bubble, blocks[name]])
	for name: String in points:
		if bubble.has_point(points[name]):
			push_error("%s: die Blase verdeckt %s (%s)" % [label, name, points[name]])


func _wanted(numbers: Array) -> bool:
	return _only.is_empty() or numbers.any(func(n: String) -> bool: return _only.has(n))


func _write_profile() -> void:
	var p := Profile.new()
	p.gold = 1840
	p.essence = 64
	p.crystals = 180
	p.best_wave = 7
	p.last_collect = int(Time.get_unix_time_from_system()) - 3 * 3600 - 720
	p.summons_since_rare = 6
	# Alles offen. Die Führung bekommt ihren eigenen Durchlauf.
	var rank := 1
	for id: String in AccountLevel.UNLOCKS:
		rank = maxi(rank, AccountLevel.required_level(id))
	p.account_xp = AccountLevel.total_xp_for(rank) + 80
	p.tutorial = {"seen": [], "done": true}
	p.stats = {"waves": 34, "kills": 640, "battles": 6, "level_ups": 40, "summons": 7}
	p.monsters["moosling"] = {"level": 12, "stage": 1, "shards": 20}
	p.monsters["glutfunk"] = {"level": 6, "stage": 1, "shards": 0}
	p.monsters["kiesling"] = {"level": 27, "stage": 2, "shards": 60}
	p.team = ["moosling", "glutfunk", "troepfling", "kiesling"]
	# Stufe 1 des Wochenereignisses erreicht, Stufe 2 halb.
	var targets: Array = EventCatalog.ALL[Events.current(p, GameClock.now())["id"]]["targets"]
	var reached := int((targets[0] + targets[1]) / 2)
	Events.record_battle(p, reached, reached, GameClock.now())
	p.save(SAVE)


func _frames(count: int) -> void:
	for n in count:
		await process_frame


func _shot(label: String, settle: int = 25) -> void:
	await _frames(settle)
	if not _only.is_empty() and not _only.has(label.get_slice("_", 0)):
		return
	await RenderingServer.frame_post_draw
	var path := _dir.path_join(label + ".png")
	if root.get_texture().get_image().save_png(path) != OK:
		push_error("Bild nicht gespeichert: " + path)
	else:
		print("SHOT ", path)
