extends Node
## `-- --shot <Ordner>`: speichert lager.png, kampf_start.png und kampf.png, dann Ende.

var _dir: String = "user://shots"


func run(main: Main) -> void:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--shot")
	if i >= 0 and i + 1 < args.size():
		_dir = args[i + 1]
	DirAccess.make_dir_recursive_absolute(_dir)
	await _save("lager")
	main.profile.team = main.profile.monsters.keys()
	main.start_battle()
	await _save("kampf_start")
	var slot := 1
	for id: String in main.sim.team:
		main.picked = id
		main.tap(slot)
		slot += 1
	main.sim.start_wave()
	for n in 420:
		await get_tree().physics_frame
	await _save("kampf")
	get_tree().quit(0)


func _save(label: String) -> void:
	for n in 20:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var path := _dir.path_join(label + ".png")
	if get_viewport().get_texture().get_image().save_png(path) != OK:
		push_error("Bild nicht gespeichert: " + path)
		get_tree().quit(1)
		return
	print("SHOT ", path)
