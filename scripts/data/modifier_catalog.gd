class_name ModifierCatalog
extends RefCounted
## Besonderheiten der Endloswellen (ab Welle 11).
## Schlüssel: hp, speed, count, tau (Faktoren), armor (Zuschlag), shield, regen (Anteile von hp).

const FIRST_WAVE := 11
const WAVES_PER_STEP := 10
const MAX_ACTIVE := 3

const ALL: Dictionary = {
	"eilig": {"name": "Eiliger Nebel", "desc": "Gegner sind 20 % schneller.", "speed": 1.2},
	"dicht": {"name": "Dichter Nebel", "desc": "Gegner haben 25 % mehr Leben.", "hp": 1.25},
	"borke": {"name": "Harte Schale", "desc": "Gegner tragen zusätzliche Panzerung.", "armor": 4.0},
	"schleier": {"name": "Schleierdunst", "desc": "Alle Gegner tragen einen Schleier.", "shield": 0.25},
	"schwarm": {"name": "Schwarm", "desc": "Viel mehr, aber schwächere Gegner.", "count": 1.4, "hp": 0.8},
	"zaeh": {"name": "Zäher Nebel", "desc": "Gegner erholen sich langsam.", "regen": 0.02},
	"tauregen": {"name": "Tauregen", "desc": "Besiegte Gegner geben 50 % mehr Tau.", "tau": 1.5},
}


## Besonderheiten einer Welle: gleiche Welle und gleicher Startwert ergeben immer dasselbe.
static func for_wave(wave: int, start_value: int = 0) -> Array[String]:
	var out: Array[String] = []
	if wave < FIRST_WAVE:
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([start_value, wave])
	var pool: Array = ALL.keys()
	var amount := mini(1 + int((wave - FIRST_WAVE) / float(WAVES_PER_STEP)), MAX_ACTIVE)
	for i in amount:
		out.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	return out


static func factor(ids: Array, key: String) -> float:
	var out := 1.0
	for id: String in ids:
		out *= float(ALL[id].get(key, 1.0))
	return out


static func total(ids: Array, key: String) -> float:
	var out := 0.0
	for id: String in ids:
		out += float(ALL[id].get(key, 0.0))
	return out
