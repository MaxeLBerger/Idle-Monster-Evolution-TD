class_name SaveMigration
extends RefCounted
## Hebt alte Spielstände Schritt für Schritt auf Profile.VERSION.


static func migrate(raw: Dictionary) -> Dictionary:
	var data := raw.duplicate(true)
	var version: Variant = data.get("version", 1)
	if (version is int or version is float) and int(version) < 2:
		_to_v2(data)
	version = data.get("version", 2)
	if (version is int or version is float) and int(version) < 3:
		_to_v3(data)
	return data


## Version 1 hatte weder Account-Level noch Zähler: aus dem Fortschritt ableiten,
## damit niemand beim Update Funktionen verliert oder die Führung erneut sieht.
static func _to_v2(data: Dictionary) -> void:
	var best := Profile._int(data.get("best_wave"), 0)
	var evolutions := 0
	var saved := Profile._dict(data.get("monsters"))
	for id: Variant in saved:
		evolutions += maxi(Profile._int(Profile._dict(saved[id]).get("stage"), 1) - 1, 0)
	data["account_xp"] = best * (AccountLevel.XP_PER_WAVE + AccountLevel.XP_PER_NEW_BEST) + evolutions * AccountLevel.XP_PER_EVOLVE
	data["stats"] = {"waves": best, "evolutions": evolutions}
	data["last_seen"] = Profile._int(data.get("last_collect"), 0)
	data["tutorial"] = {"seen": [], "done": best > 0}
	data["version"] = 2


## Version 3 ergänzt die 5-Akte-Kampagne mit Sternen je Karte. Alte Bestwellen schalten passende Sterne frei.
static func _to_v3(data: Dictionary) -> void:
	var best := Profile._int(data.get("best_wave"), 0)
	var stars := Profile._dict(data.get("map_stars")).duplicate()
	if stars.is_empty():
		if best >= 10:
			stars["quellwiese"] = 1
		if best >= 20:
			stars["wasserfallklamm"] = 1
		if best >= 30:
			stars["mondhain"] = 1
	data["map_stars"] = stars
	data["version"] = 3
