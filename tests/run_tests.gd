extends SceneTree
## Führt alle tests/test_*.gd aus. Optional `-- --filter=<Teil>`.


func _init() -> void:
	# Die Tests lesen deutsche Texte, auch auf einem englischen Rechner.
	TranslationServer.set_locale("de")
	var filter := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--filter="):
			filter = a.trim_prefix("--filter=")
	var passed := 0
	var failed := 0
	var files := Array(DirAccess.get_files_at("res://tests"))
	files.sort()
	for file: String in files:
		if not (file.begins_with("test_") and file.ends_with(".gd")) or (filter != "" and not file.contains(filter)):
			continue
		var script: GDScript = load("res://tests/" + file)
		if script == null or not script.can_instantiate():
			print("  FEHL ", file, ": lässt sich nicht laden")
			failed += 1
			continue
		for method: Dictionary in script.get_script_method_list():
			var name: String = method["name"]
			if not name.begins_with("test_"):
				continue
			var case: TestCase = script.new()
			case.call(name)
			if case.failures.is_empty() and case.checks > 0:
				passed += 1
				print("  ok ", file, " ", name)
			else:
				failed += 1
				print("  FEHL ", file, " ", name, ": ", "keine Prüfung" if case.checks == 0 else "; ".join(case.failures))
	print("SUMMARY suite=unit passed=%d failed=%d" % [passed, failed])
	quit(1 if failed > 0 or passed == 0 else 0)
