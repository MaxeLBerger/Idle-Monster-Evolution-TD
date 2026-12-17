class_name GameSettings
extends RefCounted
## Einstellungen in eigener Datei: sie überstehen auch einen neuen Spielstand.

const DEFAULT_PATH := "user://einstellungen.json"
const QUALITIES: Array[String] = ["auto", "niedrig", "mittel", "hoch"]

## Lautstärken von 0 bis 1.
var volume_master: float = 1.0
var volume_music: float = 0.7
var volume_sfx: float = 0.9
var calm_motion: bool = false
var quality: String = "auto"
## "de" oder "en", "" folgt der Systemsprache (Sprache.code).
var language: String = ""


## Löst "auto" auf: "niedrig", "mittel" oder "hoch".
func effective_quality(is_mobile: bool) -> String:
	if quality != "auto":
		return quality
	return "mittel" if is_mobile else "hoch"


## Lineare Lautstärke in Dezibel für AudioServer (stumm ab 0).
static func to_db(volume: float) -> float:
	return -80.0 if volume <= 0.0001 else linear_to_db(minf(volume, 1.0))


func to_dict() -> Dictionary:
	return {"volume_master": volume_master, "volume_music": volume_music, "volume_sfx": volume_sfx,
		"calm_motion": calm_motion, "quality": quality, "language": language}


func from_dict(data: Dictionary) -> void:
	volume_master = _volume(data.get("volume_master"), volume_master)
	volume_music = _volume(data.get("volume_music"), volume_music)
	volume_sfx = _volume(data.get("volume_sfx"), volume_sfx)
	if data.get("calm_motion") is bool:
		calm_motion = data["calm_motion"]
	var q: Variant = data.get("quality")
	if q is String and QUALITIES.has(q):
		quality = q
	var spoken: Variant = data.get("language")
	if spoken is String and Sprache.CODES.has(spoken):
		language = spoken


func save(path: String = DEFAULT_PATH) -> bool:
	return SaveStore.write_json(path, to_dict())


static func load_from(path: String = DEFAULT_PATH) -> GameSettings:
	var s := GameSettings.new()
	s.from_dict(SaveStore.read_json(path))
	return s


static func _volume(value: Variant, fallback: float) -> float:
	return clampf(float(value), 0.0, 1.0) if value is int or value is float else fallback
