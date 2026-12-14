extends Node
## Leistungsmessung: tools/bench.ps1 bzw. `godot --path . -- --bench [Ergebnis.json]`.
## Drei Szenen: Lager, normaler Kampf, Ansturm (80 Gegner, alle Monster). Das Autoload "Platform"
## hängt dieses Skript ein; gemessen wird mit eigenem Spielstand.
## Ende mit "SUMMARY suite=bench passed=N failed=M", Exit 0 grün, 1 Grenzwert verletzt, 2 Zeitlimit.

const SAVE_PATH := "user://bench_spielstand.json"
const ENEMIES := 80
const ENEMY_KINDS: Array[String] = ["nebling", "huscher", "motte", "panzer", "klotz"]
const WARMUP_S := 3.0
const MEASURE_S := 8.0
const TIMEOUT_S := 150.0

## p95_ms: 19 von 20 Bildern sind schneller (PC 60 FPS, Handy 30 FPS). sim_ms: 19 von 20
## Spielschritten sind schneller; am PC streng, weil ein Mittelklasse-Handy mehrfach langsamer rechnet.
const LIMITS := {
	"pc": {"p95_ms": 16.7, "sim_ms": 4.0, "draw_calls": 1500.0},
	"mobile": {"p95_ms": 33.4, "sim_ms": 16.0, "draw_calls": 1500.0},
}

## Setzt den Schlusspunkt eines Spielschritts (läuft nach allen anderen Knoten).
class StepEnd:
	extends Node
	var done: Callable

	func _physics_process(_delta: float) -> void:
		done.call()


var _swarm: BattleSim
var _step_start: int = 0
var _steps := PackedFloat64Array()
var _waves: BattleSim
var _spawned: int = 0
var _passed: int = 0
var _failed: int = 0


## Bildzeiten in Millisekunden zusammenfassen.
static func stats(frame_ms: PackedFloat64Array) -> Dictionary:
	var count := frame_ms.size()
	if count == 0:
		return {"frames": 0, "fps": 0.0, "median_ms": INF, "p95_ms": INF, "max_ms": INF}
	var sorted := frame_ms.duplicate()
	sorted.sort()
	var total := 0.0
	for value in sorted:
		total += value
	return {
		"frames": count, "fps": 1000.0 * count / maxf(total, 0.001),
		"median_ms": sorted[int(count * 0.5)],
		"p95_ms": sorted[mini(int(count * 0.95), count - 1)],
		"max_ms": sorted[count - 1],
	}


## Verletzte Grenzwerte als Text; ein fehlender Messwert zählt als verletzt.
static func violations(result: Dictionary, limits: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	for key: String in limits:
		var value := float(result.get(key, INF))
		if value > float(limits[key]):
			out.append("%s %.1f > %.1f" % [key, value, float(limits[key])])
	return out


## Vor Main._ready: eigener, frischer Spielstand.
func prepare(main: Main) -> void:
	DirAccess.remove_absolute(SAVE_PATH)
	main.save_path = SAVE_PATH


func run(main: Main) -> void:
	get_tree().create_timer(TIMEOUT_S).timeout.connect(func() -> void:
		print("FEHLER: Zeitlimit im Leistungslauf")
		get_tree().quit(2))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	# Spielschritt stoppen: dieses Skript zuerst, der Schlusspunkt zuletzt.
	process_physics_priority = -1000
	var step_end := StepEnd.new()
	step_end.process_physics_priority = 1000
	step_end.done = func() -> void: _steps.append((Time.get_ticks_usec() - _step_start) / 1000.0)
	add_child(step_end)
	var headless := DisplayServer.get_name() == "headless"
	var platform := "mobile" if OS.has_feature("mobile") else "pc"
	print("BENCH geraet=%s gpu=\"%s\" renderer=%s fenster=%s%s" % [
		platform, RenderingServer.get_video_adapter_name(),
		RenderingServer.get_current_rendering_method(), get_window().size,
		" (headless: nur Rechenzeit, keine Grafik)" if headless else ""])

	for id: String in MonsterCatalog.ALL:
		main.profile.monsters[id] = {"level": 10, "stage": MonsterCatalog.MAX_STAGE, "shards": 0}
	var results: Dictionary = {}

	main.profile.team = MonsterCatalog.ALL.keys().slice(0, Profile.TEAM_SIZE)
	main.open_hub()
	results["lager"] = await _measure("lager")

	main.profile.team = MonsterCatalog.ALL.keys().slice(0, 3)
	_start_battle(main)
	main.sim.wave = 4
	_waves = main.sim
	results["kampf"] = await _measure("kampf")
	_waves = null
	main.end_battle()
	await get_tree().process_frame

	main.profile.team = MonsterCatalog.ALL.keys()
	_start_battle(main)
	main.sim.wave = 10
	main.sim.wave_active = true
	_swarm = main.sim
	results["ansturm"] = await _measure("ansturm")
	_check(int(results["ansturm"]["enemies"]) >= ENEMIES, "ansturm: %d Gegner gleichzeitig" % int(results["ansturm"]["enemies"]))
	_swarm = null
	main.end_battle()
	await get_tree().process_frame

	for scene: String in results:
		var broken := violations(results[scene], LIMITS[platform])
		_check(broken.is_empty(), "%s: Grenzwerte %s" % [scene, "eingehalten" if broken.is_empty() else ", ".join(broken)])
	_save(results)
	print("SUMMARY suite=bench passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


## Läuft vor allem anderen: füllt nach und startet die Uhr für den Spielschritt.
func _physics_process(_delta: float) -> void:
	_fill()
	_step_start = Time.get_ticks_usec()


func _fill() -> void:
	if _waves != null and not _waves.wave_active:
		_waves.start_wave()
	if _swarm == null:
		return
	var length := _swarm.map.length()
	while _swarm.enemies.size() < ENEMIES:
		var kind := ENEMY_KINDS[_spawned % ENEMY_KINDS.size()]
		var def: Dictionary = EnemyCatalog.ALL[kind]
		var enemy := EnemyUnit.new()
		enemy.id = kind
		enemy.max_hp = float(def["hp"]) * WaveCatalog.hp_factor(_swarm.wave)
		enemy.hp = enemy.max_hp
		enemy.speed = float(def["speed"])
		enemy.armor = float(def["armor"])
		# Die erste Ladung über den Weg verteilt, Nachschub nahe am Anfang.
		var share := float(_spawned) / ENEMIES * 0.8 if _spawned < ENEMIES else fmod(_spawned * 0.618, 1.0) * 0.1
		enemy.distance = share * length
		enemy.pos = _swarm.map.position_at(enemy.distance)
		_spawned += 1
		_swarm.enemies.append(enemy)
		_swarm.enemy_spawned.emit(enemy)


func _start_battle(main: Main) -> void:
	main.start_battle()
	main.sim.lives = 1000000
	main.sim.tau = 1000000
	var slot := 0
	for id: String in main.sim.team:
		main.sim.place(id, slot)
		slot += 1


func _measure(label: String) -> Dictionary:
	await get_tree().create_timer(WARMUP_S).timeout
	var frames := PackedFloat64Array()
	var render_cpu := PackedFloat64Array()
	var gpu := PackedFloat64Array()
	var peak: Dictionary = {"draw_calls": 0.0, "primitives": 0.0, "nodes": 0.0, "enemies": 0.0}
	var rid := get_viewport().get_viewport_rid()
	var main := get_tree().current_scene as Main
	_steps.clear()
	var last := Time.get_ticks_usec()
	var until := last + int(MEASURE_S * 1000000.0)
	while Time.get_ticks_usec() < until:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		frames.append((now - last) / 1000.0)
		last = now
		render_cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(rid))
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
		var sample: Dictionary = {
			"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			"primitives": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
			"nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
			"enemies": main.sim.enemies.size() if main.sim != null else 0,
		}
		for key: String in sample:
			peak[key] = maxf(float(peak[key]), float(sample[key]))
	var result := stats(frames)
	result.merge(peak)
	# Im Lager rechnet keine Simulation; der Wert ist dann nur der Grundaufwand.
	var steps := stats(_steps)
	result["sim_median_ms"] = steps["median_ms"]
	result["sim_ms"] = steps["p95_ms"]
	result["render_cpu_ms"] = stats(render_cpu)["p95_ms"]
	result["gpu_ms"] = stats(gpu)["p95_ms"]
	result["video_mb"] = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0
	result["static_mb"] = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	var line := "BENCH " + label
	for key: String in result:
		line += " %s=%s" % [key, str(snappedf(float(result[key]), 0.01))]
	print(line)
	return result


func _save(results: Dictionary) -> void:
	var path := "user://bench.json"
	var args := OS.get_cmdline_user_args()
	var i := args.find("--bench")
	if i >= 0 and i + 1 < args.size() and args[i + 1].ends_with(".json"):
		path = args[i + 1]
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("Messergebnis nicht gespeichert: " + path)
		return
	file.store_string(JSON.stringify(results, "\t"))
	print("BENCH ergebnis=", ProjectSettings.globalize_path(path))


func _check(ok: bool, what: String) -> void:
	if ok:
		_passed += 1
		print("  ok ", what)
	else:
		_failed += 1
		print("  FEHL ", what)
