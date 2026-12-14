class_name SaveMigration
extends RefCounted
## Hebt alte Spielstände Schritt für Schritt auf Profile.VERSION.


static func migrate(raw: Dictionary) -> Dictionary:
	var data := raw.duplicate(true)
	var version: Variant = data.get("version", 1)
	if (version is int or version is float) and int(version) < 2:
		_to_v2(data)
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
