extends Node
## Leistungsmessung: tools/bench.ps1 bzw. `godot --path . -- --bench [Ergebnis.json]`.
## Drei Szenen: Lager, normaler Kampf, Ansturm (80 Gegner und Nebelfürst, volles Team mit allen
## Stärkungen). Dazu je Kampf die Anteile: Zeit je Ordner in den Signal-Behandlern und Draw Calls.
## `--bench-mobil` stellt die Grafikstufe des Handys ein. Das Autoload "Platform" hängt dieses
## Skript ein; gemessen wird mit eigenem Spielstand und eigenen Einstellungen.
## Ende mit "SUMMARY suite=bench passed=N failed=M", Exit 0 grün, 1 Grenzwert verletzt, 2 Zeitlimit.

const SAVE_PATH := "user://bench_spielstand.json"
const SETTINGS_PATH := "user://bench_einstellungen.cfg"
const ENEMIES := 80
const ENEMY_KINDS: Array[String] = ["nebling", "huscher", "motte", "panzer", "klotz", "irrlicht", "schildwicht", "pflegerin", "blase"]
const BOSS := "nebelfuerst"
## Nur im Belastungstest treffen die neuen Figuren aller fünf Akte aufeinander.
const ATLAS_KINDS: Array[String] = [
	"basaltkneifer", "blasenkugel", "spiegelschwan", "sporenfluesterer",
	"harzschnecke", "kohlenpanzer", "wolkenrochen", "finsterniskern",
]
var _atlas := false
## Volles Team: Fläche, Einzelziel, Verlangsamung, Kette, Aura.
const TEAM: Array[String] = ["moosling", "glutfunk", "troepfling", "zirpel", "pusteling"]
## Zwei Fünferteams decken zusammen alle sechs Neuzugänge ab.
const COMPANIONS: Array[String] = ["klettling", "russling", "wogling", "segling", "taktling"]
## Wem ein Signal-Behandler gehört, nach dem Ordner seines Skripts.
const OWNERS := {
	"res://scripts/view/units/": "figuren", "res://scripts/view/fx/": "effekte",
	"res://scripts/view/world/": "welt", "res://scripts/view/camera/": "welt",
	"res://scripts/ui/": "oberflaeche", "res://scripts/audio/": "klang",
	"res://scripts/main.gd": "main",
}
const SHARES: Array[String] = ["figuren", "effekte", "welt", "oberflaeche", "klang", "main", "sonstige"]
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
var _cost: Dictionary = {}
var _costs: Dictionary = {}
var _totals := PackedFloat64Array()


static func owner_of(script_path: String) -> String:
	for prefix: String in OWNERS:
		if script_path.begins_with(prefix):
			return OWNERS[prefix]
	return "sonstige"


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


## Vor Main._ready: eigener, frischer Spielstand und Vorgabe-Einstellungen.
func prepare(main: Main) -> void:
	SaveStore.delete(SAVE_PATH)
	main.save_path = SAVE_PATH
	TalSettings.path = SETTINGS_PATH
	TalSettings.reset_cache()
	DirAccess.remove_absolute(SETTINGS_PATH)
	SaveStore.delete(TalSettings.shared_path())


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
	step_end.done = _end_step
	add_child(step_end)
	var headless := DisplayServer.get_name() == "headless"
	var platform := "mobile" if OS.has_feature("mobile") else "pc"
	print("BENCH geraet=%s gpu=\"%s\" renderer=%s fenster=%s%s" % [
		platform, RenderingServer.get_video_adapter_name(),
		RenderingServer.get_current_rendering_method(), get_window().size,
		" (headless: nur Rechenzeit, keine Grafik)" if headless else ""])

	if OS.get_cmdline_user_args().has("--bench-mobil"):
		var settings := GameSettings.new()
		settings.quality = "mittel"
		settings.save(TalSettings.shared_path())

	for id: String in MonsterCatalog.ALL:
		main.profile.monsters[id] = {"level": 10, "stage": MonsterCatalog.MAX_STAGE, "shards": 0}
	var companions := OS.get_cmdline_user_args().has("--bench-helden")
	main.profile.team = COMPANIONS.duplicate() if companions else TEAM.duplicate()
	if companions:
		print("BENCH team=", main.profile.team)
	main.profile.tutorial["done"] = true
	var results: Dictionary = {}

	main.open_hub()
	results["lager"] = await _measure("lager")
	_atlas = OS.get_cmdline_user_args().has("--bench-kampagne")
	if _atlas:
		main.hub.selected_map = "spiegelteich"
		print("BENCH kampagne=spiegelteich/urquelle")

	_start_battle(main)
	main.sim.wave = 4
	_waves = main.sim
	results["kampf"] = await _measure("kampf")
	_report_shares("kampf")
	_waves = null
	main.end_battle()
	await get_tree().process_frame

	if companions:
		main.profile.team[2] = "schuerfling"
		print("BENCH ansturm_team=", main.profile.team)
	if _atlas:
		main.hub.selected_map = "urquelle"
	_start_battle(main)
	for slot: int in main.sim.monsters.keys():
		while main.sim.upgrade(slot):
			pass
	main.sim.wave = main.sim.map.campaign_waves
	main.sim.wave_active = true
	_swarm = main.sim
	results["ansturm"] = await _measure("ansturm")
	_report_shares("ansturm")
	await _report_draw_calls(main)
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
	_cost.clear()
	_step_start = Time.get_ticks_usec()


func _end_step() -> void:
	var total := (Time.get_ticks_usec() - _step_start) / 1000.0
	_steps.append(total)
	var handled := 0.0
	for who: String in SHARES:
		var value := float(_cost.get(who, 0.0))
		handled += value
		(_costs.get_or_add(who, []) as Array).append(value)
	_totals.append(maxf(total - handled, 0.0))


## Jeden Signal-Behandler der Simulation mit einer Stoppuhr umhüllen (Reihenfolge bleibt).
func _instrument(sim: BattleSim) -> void:
	for info: Dictionary in sim.get_signal_list():
		var signal_name: StringName = info["name"]
		var arity := (info["args"] as Array).size()
		for connection: Dictionary in sim.get_signal_connection_list(signal_name):
			var target: Callable = connection["callable"]
			var object := target.get_object()
			if object == null or object.get_script() == null:
				continue
			var who := owner_of((object.get_script() as Script).resource_path)
			sim.disconnect(signal_name, target)
			sim.connect(signal_name, _timed(target, who, arity), int(connection["flags"]))


func _timed(target: Callable, who: String, arity: int) -> Callable:
	var run := func(args: Array) -> void:
		var begin := Time.get_ticks_usec()
		target.callv(args)
		_cost[who] = float(_cost.get(who, 0.0)) + (Time.get_ticks_usec() - begin) / 1000.0
	match arity:
		0:
			return func() -> void: run.call([])
		1:
			return func(a: Variant) -> void: run.call([a])
		2:
			return func(a: Variant, b: Variant) -> void: run.call([a, b])
		3:
			return func(a: Variant, b: Variant, c: Variant) -> void: run.call([a, b, c])
		_:
			return func(a: Variant, b: Variant, c: Variant, d: Variant) -> void: run.call([a, b, c, d])


## Mittel und p95 je Spielschritt und Ordner; "regeln" ist der Rest (Simulation selbst).
func _report_shares(label: String) -> void:
	var line := "BENCH %s.anteil_ms(mittel/p95)" % label
	for who: String in SHARES:
		var values := PackedFloat64Array(_costs.get(who, []))
		line += " %s=%.3f/%.2f" % [who, _mean(values), stats(values)["p95_ms"]]
	line += " regeln=%.3f/%.2f" % [_mean(_totals), stats(_totals)["p95_ms"]]
	print(line)


## Draw Calls im laufenden Ansturm, je Teil einmal ausgeblendet (je 180 Bilder): was im Mittel
## und in der Spitze wegfällt. Effekte leben kurz, die Anteile sind deshalb gerundet zu lesen.
func _report_draw_calls(main: Main) -> void:
	var all := await _sample_draw_calls()
	var mean := "BENCH ansturm.draw_calls_mittel gesamt=%.0f" % all.x
	var peak := "BENCH ansturm.draw_calls_spitze gesamt=%.0f" % all.y
	var parts: Dictionary = {"figuren": main.units, "effekte": main.fx, "welt": main.valley, "oberflaeche": main.hud}
	for who: String in parts:
		var part: Node = parts[who]
		part.set("visible", false)
		var without := await _sample_draw_calls()
		part.set("visible", true)
		mean += " %s=%.0f" % [who, all.x - without.x]
		peak += " ohne_%s=%.0f" % [who, without.y]
	print(mean)
	print(peak)


## x: Mittel, y: Spitze über 180 Bilder.
func _sample_draw_calls() -> Vector2:
	var values := PackedFloat64Array()
	var peak := 0.0
	for i in 183:
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		# Die ersten Bilder nach dem Umschalten zählen nicht.
		if i >= 3:
			values.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			peak = maxf(peak, values[values.size() - 1])
	return Vector2(_mean(values), peak)


static func _mean(values: PackedFloat64Array) -> float:
	var total := 0.0
	for value in values:
		total += value
	return total / maxi(values.size(), 1)


func _fill() -> void:
	if _waves != null and not _waves.wave_active:
		_waves.start_wave()
	if _swarm == null:
		return
	var boss := _swarm.map.boss_id if _atlas else BOSS
	var kinds := ATLAS_KINDS if _atlas else ENEMY_KINDS
	if not _swarm.enemies.any(func(e: EnemyUnit) -> bool: return e.id == boss):
		_spawn(boss, 0.05 * _swarm.map.length())
	while _swarm.enemies.size() < ENEMIES:
		# Die erste Ladung über den Weg verteilt, Nachschub nahe am Anfang.
		var share := float(_spawned) / ENEMIES * 0.8 if _spawned < ENEMIES else fmod(_spawned * 0.618, 1.0) * 0.1
		var arm := _spawned % _swarm.map.path_count()
		_spawn(kinds[_spawned % kinds.size()], share * _swarm.map.length(arm), arm)


## Über die Simulation selbst, damit Schild, Heilung, Sprint und Signale stimmen.
func _spawn(kind: String, distance: float, arm := 0) -> void:
	_spawned += 1
	_swarm.call("_spawn", kind, _swarm.wave, distance, arm)


func _start_battle(main: Main) -> void:
	main.start_battle()
	main.sim.lives = 1000000
	main.sim.tau = 1000000
	var slot := 0
	for id: String in main.sim.team:
		main.sim.place(id, slot)
		slot += 1
	_instrument(main.sim)


func _measure(label: String) -> Dictionary:
	await get_tree().create_timer(WARMUP_S).timeout
	var frames := PackedFloat64Array()
	var render_cpu := PackedFloat64Array()
	var gpu := PackedFloat64Array()
	var calls := PackedFloat64Array()
	var spike := ""
	var peak: Dictionary = {"draw_calls": 0.0, "primitives": 0.0, "nodes": 0.0, "enemies": 0.0}
	var rid := get_viewport().get_viewport_rid()
	var main := get_tree().current_scene as Main
	_steps.clear()
	_totals.clear()
	_costs.clear()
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
		calls.append(sample["draw_calls"])
		# Beim ersten Bild über der Grenze festhalten, was gerade gezeichnet wird.
		if spike.is_empty() and sample["draw_calls"] > LIMITS["pc"]["draw_calls"]:
			spike = _census(main, rid)
		for key: String in sample:
			peak[key] = maxf(float(peak[key]), float(sample[key]))
	var result := stats(frames)
	result.merge(peak)
	var spread := stats(calls)
	result["draw_calls_median"] = spread["median_ms"]
	result["draw_calls_p95"] = spread["p95_ms"]
	# Einzelne Spitzen erkennen: wie viele Bilder lagen über der Grenze, und wann das höchste?
	var limit := float(LIMITS["pc"]["draw_calls"])
	var over := 0
	for value in calls:
		if value > limit:
			over += 1
	result["draw_calls_bilder_ueber"] = over
	result["draw_calls_spitze_bei_s"] = 0.0
	var elapsed := 0.0
	for i in calls.size():
		elapsed += frames[i] / 1000.0
		if calls[i] == peak["draw_calls"]:
			result["draw_calls_spitze_bei_s"] = elapsed
			break
	# Im Lager rechnet keine Simulation; der Wert ist dann nur der Grundaufwand.
	var steps := stats(_steps)
	result["sim_median_ms"] = steps["median_ms"]
	result["sim_ms"] = steps["p95_ms"]
	result["render_cpu_ms"] = stats(render_cpu)["p95_ms"]
	result["gpu_ms"] = stats(gpu)["p95_ms"]
	var hitches := 0
	for value in frames:
		if value > 50.0:
			hitches += 1
	result["haenger_50ms"] = hitches
	result["video_mb"] = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0
	result["static_mb"] = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	var line := "BENCH " + label
	for key: String in result:
		line += " %s=%s" % [key, str(snappedf(float(result[key]), 0.01))]
	print(line)
	if not spike.is_empty():
		print("BENCH %s.spitze %s" % [label, spike])
		print("BENCH %s.danach %s" % [label, _census(main, rid)])
	return result


## Draw Calls nach Art (3D sichtbar, Schatten, 2D) und sichtbare Zeichenobjekte je Teil.
func _census(main: Main, rid: RID) -> String:
	var line := "bild:"
	var types: Dictionary = {
		"3d": RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
		"schatten": RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW,
		"2d": RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS,
	}
	for kind: String in types:
		line += " %s=%d" % [kind, RenderingServer.viewport_get_render_info(rid, types[kind], RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)]
	var parts: Dictionary = {"figuren": main.units, "effekte": main.fx, "welt": main.valley, "oberflaeche": main.hud}
	for who: String in parts:
		var count: Dictionary = {}
		_count_visible(parts[who], count)
		line += " | " + who + ":"
		for kind: String in count:
			line += " %s=%d" % [kind, count[kind]]
	return line


func _count_visible(node: Node, count: Dictionary) -> void:
	if node is CanvasLayer and not (node as CanvasLayer).visible:
		return
	if (node is Node3D and not (node as Node3D).visible) or (node is CanvasItem and not (node as CanvasItem).visible):
		return
	if node is GeometryInstance3D or node is CanvasItem:
		var kind := node.get_class()
		count[kind] = int(count.get(kind, 0)) + 1
	for child in node.get_children(true):
		_count_visible(child, count)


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
