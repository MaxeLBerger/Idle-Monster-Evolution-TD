class_name SaveStore
extends RefCounted
## Absturzsicheres Schreiben und Lesen von JSON-Dateien.
## Geschrieben wird in "<pfad>.neu", der letzte gute Stand bleibt als "<pfad>.bak".


static func write_json(path: String, data: Dictionary) -> bool:
	var file := FileAccess.open(path + ".neu", FileAccess.WRITE)
	if file == null:
		return false
	var stored := file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if not stored:
		return false
	# Nur einen lesbaren Stand sichern, sonst verdrängt Müll die gute Sicherung.
	if not _parse(path).is_empty():
		DirAccess.copy_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(path + ".neu", path) == OK


## Liefert {} wenn es keinen Stand gibt. Eine kaputte Datei wird als ".defekt" aufgehoben.
## Ohne Hauptdatei zählt nur ".neu" (Absturz beim Speichern), damit Löschen wirklich neu anfängt.
static func read_json(path: String) -> Dictionary:
	var candidates: Array[String] = [path + ".neu"]
	if FileAccess.file_exists(path):
		var data := _parse(path)
		if not data.is_empty():
			return data
		DirAccess.copy_absolute(path, path + ".defekt")
		candidates.append(path + ".bak")
	for candidate in candidates:
		var data := _parse(candidate)
		if not data.is_empty():
			return data
	return {}


## Entfernt den Stand samt Sicherungen.
static func delete(path: String) -> void:
	for suffix: String in ["", ".neu", ".bak", ".defekt"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)


static func _parse(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	# JSON.new() statt JSON.parse_string: meldet Fehler nicht in die Ausgabe.
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return {}
	return json.data
