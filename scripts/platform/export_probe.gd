extends SceneTree
## Rauchtest-Probe: prüft ein exportiertes Paket von innen. Aufruf über tools/test.ps1 -Export:
##   godot --headless --main-pack export/smoke-windows.pck --script res://scripts/platform/export_probe.gd
## Ausgabe im Format des Autotests (ok/FEHL, SUMMARY).

var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_check(ResourceLoader.exists("res://main.tscn"), "Hauptszene liegt im Paket")
	_check(load(str(ProjectSettings.get_setting("application/config/icon"))) != null, "Programmsymbol lädt")
	_check(root.get_node_or_null("Platform") != null, "Autoload Platform läuft")
	_check(not FileAccess.file_exists("res://tests/run_tests.gd") and not ResourceLoader.exists("res://tests/run_tests.gd"), "Tests liegen nicht im Paket")
	for id: String in MapData.ids():
		_check(ResourceLoader.exists("res://assets/ui/kampagne/felder/%s.webp" % id), "Spielfeld " + id)
	_check_all("res://scripts", "Skripte")
	_check_all("res://assets", "Assets")
	print("SUMMARY suite=export passed=%d failed=%d" % [_passed, _failed])
	quit(1 if _failed > 0 or _passed == 0 else 0)


## Alles unter `dir` muss sich aus dem Paket laden lassen.
func _check_all(dir: String, label: String) -> void:
	var files := _resources(dir)
	var broken: PackedStringArray = []
	for path in files:
		var res: Resource = load(path)
		if res == null or (res is GDScript and not (res as GDScript).can_instantiate()):
			broken.append(path)
	_check(broken.is_empty(), "%s: %d laden aus dem Paket %s" % [label, files.size(), ", ".join(broken)])


func _resources(dir: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for entry in ResourceLoader.list_directory(dir):
		if entry.ends_with("/"):
			out.append_array(_resources(dir.path_join(entry.trim_suffix("/"))))
		else:
			out.append(dir.path_join(entry))
	return out


func _check(ok: bool, what: String) -> void:
	if ok:
		_passed += 1
		print("  ok ", what)
	else:
		_failed += 1
		print("  FEHL ", what)
