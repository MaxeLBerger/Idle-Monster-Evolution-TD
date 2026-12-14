class_name AccountLevel
extends RefCounted
## Rang des Spielers: Erfahrung, Stufen und was sie freischalten.

const MAX_LEVEL := 40
const XP_PER_WAVE := 6
const XP_PER_NEW_BEST := 25
const XP_PER_SUMMON := 5
const XP_PER_EVOLVE := 40
const XP_PER_BUILDING := 30
const CRYSTALS_PER_LEVEL := 25
const BASE_TEAM := 3

## id -> ab welchem Rang; Reihenfolge = Reihenfolge des Freischaltens.
const UNLOCKS: Dictionary = {
	"beschwoeren": {"level": 2, "name": "Beschwören"},
	"aufgaben": {"level": 2, "name": "Aufgaben"},
	"erfolge": {"level": 3, "name": "Erfolge"},
	"team_platz_4": {"level": 4, "name": "Vierter Teamplatz"},
	"ereignisse": {"level": 4, "name": "Wochenereignisse"},
	"gebaeude_truhe": {"level": 5, "name": "Schatztruhe ausbauen"},
	"gebaeude_forschung": {"level": 6, "name": "Kampfschule"},
	"zehnfach": {"level": 7, "name": "Zehnfach beschwören"},
	"gebaeude_brutstaette": {"level": 7, "name": "Brutstätte"},
	"gebaeude_beschwoerkreis": {"level": 8, "name": "Beschwörkreis"},
	"team_platz_5": {"level": 9, "name": "Fünfter Teamplatz"},
}


static func xp_to_next(rank: int) -> int:
	return 30 + 60 * (rank - 1)


## Gesamte Erfahrung, die bis zum Erreichen des Rangs nötig ist.
static func total_xp_for(rank: int) -> int:
	var n := rank - 1
	return 30 * n + 30 * n * (n - 1)


static func level_for(xp: int) -> int:
	var rank := 1
	while rank < MAX_LEVEL and xp >= total_xp_for(rank + 1):
		rank += 1
	return rank


static func level(p: Profile) -> int:
	return level_for(p.account_xp)


## Für die Anzeige: {"level", "xp", "need", "ratio", "max"}; xp/need gelten im laufenden Rang.
static func progress(p: Profile) -> Dictionary:
	var rank := level(p)
	if rank >= MAX_LEVEL:
		return {"level": rank, "xp": 0, "need": 0, "ratio": 1.0, "max": true}
	var have := p.account_xp - total_xp_for(rank)
	var need := xp_to_next(rank)
	return {"level": rank, "xp": have, "need": need, "ratio": have / float(need), "max": false}


## Liefert {"xp", "level", "levels", "crystals", "unlocked": Array[String]}.
static func add_xp(p: Profile, amount: int) -> Dictionary:
	var before := level(p)
	p.account_xp += maxi(amount, 0)
	var after := level(p)
	var crystals := (after - before) * CRYSTALS_PER_LEVEL
	p.crystals += crystals
	var unlocked: Array[String] = []
	for id: String in UNLOCKS:
		var need: int = UNLOCKS[id]["level"]
		if need > before and need <= after:
			unlocked.append(id)
	return {"xp": maxi(amount, 0), "level": after, "levels": after - before, "crystals": crystals, "unlocked": unlocked}


static func required_level(id: String) -> int:
	return int(UNLOCKS[id]["level"]) if UNLOCKS.has(id) else 1


static func unlock_name(id: String) -> String:
	return String(UNLOCKS[id]["name"]) if UNLOCKS.has(id) else id


static func is_unlocked(p: Profile, id: String) -> bool:
	return level(p) >= required_level(id)


## Nächste Freischaltung als {"id", "name", "level"}, {} wenn alles offen ist.
static func next_unlock(p: Profile) -> Dictionary:
	var rank := level(p)
	for id: String in UNLOCKS:
		if int(UNLOCKS[id]["level"]) > rank:
			return {"id": id, "name": unlock_name(id), "level": required_level(id)}
	return {}


static func team_size(p: Profile) -> int:
	var size := BASE_TEAM
	for id: String in ["team_platz_4", "team_platz_5"]:
		if is_unlocked(p, id):
			size += 1
	return mini(size, Profile.TEAM_SIZE)
