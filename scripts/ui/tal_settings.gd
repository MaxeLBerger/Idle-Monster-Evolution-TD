class_name TalSettings
extends RefCounted
## Einstellungen des Geräts (nicht Teil des Spielstands). Andere Ordner dürfen sie lesen,
## zum Beispiel TalSettings.calm() für "ruhige Bewegung".

const DEFAULTS: Dictionary = {
	"gesamt": 1.0, "musik": 0.8, "effekte": 1.0, "ruhig": false, "auto_wellen": false, "vollbild": false,
	"qualitaet": "auto", "karte": "",
}
## Name im Audio-Mischer je Regler; fehlt der Bus, bleibt der Wert nur gespeichert.
const BUSES: Dictionary = {"gesamt": "Master", "musik": "Musik", "effekte": "Effekte"}

## Diese Werte gehören den Meta-Regeln (GameSettings), sobald es sie gibt: eine Wahrheit für alle.
const SHARED: Dictionary = {"gesamt": "volume_master", "musik": "volume_music", "effekte": "volume_sfx", "ruhig": "calm_motion", "qualitaet": "quality"}

static var path: String = "user://einstellungen.cfg"
static var _values: Dictionary = {}


static func get_value(key: String) -> Variant:
	_load()
	return _values.get(key, DEFAULTS.get(key))


static func set_value(key: String, value: Variant) -> void:
	_load()
	_values[key] = value
	var file := ConfigFile.new()
	for k: String in _values:
		file.set_value("einstellungen", k, _values[k])
	if file.save(path) != OK:
		push_warning("Einstellungen konnten nicht gespeichert werden: " + path)
	var rules := TalMeta.script_of("game_settings")
	if rules != null and SHARED.has(key):
		var shared: RefCounted = rules.call("load_from", shared_path())
		shared.set(SHARED[key], value)
		if not shared.call("save", shared_path()):
			push_warning("Einstellungen konnten nicht gespeichert werden: " + shared_path())


## Die gemeinsame Datei liegt neben der eigenen; Tests lenken mit path beide um.
static func shared_path() -> String:
	return path.get_basename() + ".json"


static func calm() -> bool:
	return bool(get_value("ruhig"))


static func auto_waves() -> bool:
	return bool(get_value("auto_wellen"))


static func apply_audio() -> void:
	for key: String in BUSES:
		var bus := AudioServer.get_bus_index(BUSES[key])
		if bus < 0:
			continue
		var volume := clampf(float(get_value(key)), 0.0, 1.0)
		AudioServer.set_bus_mute(bus, volume <= 0.001)
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 0.001)))


static func apply_window() -> void:
	if OS.has_feature("mobile") or DisplayServer.get_name() == "headless":
		return
	var full := bool(get_value("vollbild"))
	var mode := DisplayServer.window_get_mode()
	if full and mode != DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif not full and mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


## Vergisst geladene Werte, etwa nach einem Wechsel von path.
static func reset_cache() -> void:
	_values = {}


static func _load() -> void:
	if not _values.is_empty():
		return
	_values = DEFAULTS.duplicate()
	var file := ConfigFile.new()
	if file.load(path) == OK:
		for key: String in DEFAULTS:
			var value: Variant = file.get_value("einstellungen", key, DEFAULTS[key])
			if typeof(value) == typeof(DEFAULTS[key]) or (value is int and DEFAULTS[key] is float):
				_values[key] = value
	var rules := TalMeta.script_of("game_settings")
	if rules != null and FileAccess.file_exists(shared_path()):
		var shared: RefCounted = rules.call("load_from", shared_path())
		for key: String in SHARED:
			_values[key] = shared.get(SHARED[key])
