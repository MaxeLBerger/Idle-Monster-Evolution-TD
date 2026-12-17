extends RefCounted
## Echter Kampf als Funktion, für Tests außerhalb des Kampfs (zum Beispiel die Meta-Balance):
## Wie viele Wellen schafft dieses Team bei vernünftigem Spiel? Gleiche Eingabe, gleiches Ergebnis.
##
##   const KampfProbe := preload("res://tools/balance/kampf_probe.gd")
##   var n := KampfProbe.waves(profile.battle_team(), Buildings.damage_factor(profile))

const Strategy := preload("res://tools/balance/strategy.gd")

## Gröber als im Spiel (1/60), dafür schnell. Das Ergebnis weicht höchstens wenige Wellen ab.
const STEP := 1.0 / 20.0
const WAVE_CAP := 80

static var _cache: Dictionary = {}


## team: id -> {"level": int, "stage": int}. Kommt die Quelle nie zu Fall, ist WAVE_CAP das Ergebnis.
static func waves(team: Dictionary, damage_factor: float = 1.0, map_id: String = MapData.DEFAULT_ID,
		seed_value: int = 0, step: float = STEP) -> int:
	var parts: PackedStringArray = [str(damage_factor), map_id, str(seed_value), str(step)]
	for id: String in team:
		parts.append("%s:%d:%d" % [id, int(team[id]["stage"]), int(team[id]["level"])])
	var key := " ".join(parts)
	if not _cache.has(key):
		var sim := BattleSim.new(MapData.new(map_id), team, damage_factor)
		sim.modifier_seed = seed_value
		_cache[key] = int(Strategy.play(sim, Strategy.Style.SENSIBLE, WAVE_CAP, step)["cleared"])
	return _cache[key]
