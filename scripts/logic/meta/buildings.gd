class_name Buildings
extends RefCounted
## Die vier Grundknoten der Forschung (früher "Gebäude"): Kosten, Stufen und Wirkungen.
## Den ganzen Baum beschreibt Research; dessen Zuschläge stecken in den Faktoren unten.

const TRUHE_RATE := 0.08
const TRUHE_SECONDS := 1800
const FORSCHUNG_DAMAGE := 0.05
const BRUT_DISCOUNT := 0.03
const BRUT_SHARDS := 1
const KREIS_WEIGHT := 0.08

const ALL: Dictionary = {
	"truhe": {
		"name": "Schatztruhe", "text": "Sammelt mehr und länger, während du fort bist.",
		"max": 10, "gold": 300, "growth": 1.7, "essence": 0, "unlock": "gebaeude_truhe",
	},
	"forschung": {
		"name": "Kampfschule", "text": "Alle Monster schlagen härter zu.",
		"max": 10, "gold": 400, "growth": 1.75, "essence": 20, "unlock": "gebaeude_forschung",
	},
	"brutstaette": {
		"name": "Brutstätte", "text": "Aufziehen wird günstiger, Doppelte geben mehr Splitter.",
		"max": 10, "gold": 350, "growth": 1.7, "essence": 10, "unlock": "gebaeude_brutstaette",
	},
	"beschwoerkreis": {
		"name": "Beschwörkreis", "text": "Seltene Monster erscheinen häufiger.",
		"max": 10, "gold": 500, "growth": 1.75, "essence": 30, "unlock": "gebaeude_beschwoerkreis",
	},
}


static func level(p: Profile, id: String) -> int:
	return clampi(int(p.buildings.get(id, 0)), 0, int(ALL[id]["max"])) if ALL.has(id) else 0


static func total_levels(p: Profile) -> int:
	var sum := 0
	for id: String in ALL:
		sum += level(p, id)
	return sum


## Kosten der nächsten Stufe als {"gold", "essence"}, {} wenn ausgebaut.
static func cost(p: Profile, id: String) -> Dictionary:
	if not ALL.has(id) or level(p, id) >= int(ALL[id]["max"]):
		return {}
	var def: Dictionary = ALL[id]
	var l := level(p, id)
	return {"gold": int(round(float(def["gold"]) * pow(float(def["growth"]), l))), "essence": int(def["essence"]) * l}


static func can_upgrade(p: Profile, id: String) -> bool:
	var c := cost(p, id)
	if c.is_empty() or not AccountLevel.is_unlocked(p, ALL[id]["unlock"]):
		return false
	return p.gold >= int(c["gold"]) and p.essence >= int(c["essence"])


static func upgrade(p: Profile, id: String) -> bool:
	if not can_upgrade(p, id):
		return false
	var c := cost(p, id)
	p.gold -= int(c["gold"])
	p.essence -= int(c["essence"])
	p.buildings[id] = level(p, id) + 1
	p.count("building_levels")
	AccountLevel.add_xp(p, AccountLevel.XP_PER_BUILDING)
	return true


## Wirkung einer Stufe als kurzer Text.
static func effect_text(id: String, l: int) -> String:
	match id:
		"truhe":
			return Sprache.t("+%d %% Ertrag, bis %s Std.") % [roundi(TRUHE_RATE * l * 100), _hours(Progression.IDLE_CAP_SECONDS + TRUHE_SECONDS * l)]
		"forschung":
			return Sprache.t("+%d %% Schaden") % roundi(FORSCHUNG_DAMAGE * l * 100)
		"brutstaette":
			var shards := BRUT_SHARDS * l
			return Sprache.n("%d %% günstiger aufziehen, +%d Splitter", "%d %% günstiger aufziehen, +%d Splitter", shards) % [roundi(BRUT_DISCOUNT * l * 100), shards]
		"beschwoerkreis":
			return Sprache.t("+%d %% Gewicht für Seltene") % roundi(KREIS_WEIGHT * l * 100)
	return ""


## Alles, was eine Gebäudekarte anzeigen muss.
static func info(p: Profile, id: String) -> Dictionary:
	var def: Dictionary = ALL[id]
	var l := level(p, id)
	var maxed := l >= int(def["max"])
	return {
		"id": id, "name": def["name"], "text": def["text"], "level": l, "max": def["max"],
		"unlocked": AccountLevel.is_unlocked(p, def["unlock"]),
		"required_level": AccountLevel.required_level(def["unlock"]),
		"cost": cost(p, id), "affordable": can_upgrade(p, id),
		"effect": effect_text(id, l), "next_effect": "" if maxed else effect_text(id, l + 1),
	}


static func idle_factor(p: Profile) -> float:
	return 1.0 + TRUHE_RATE * level(p, "truhe") + Research.idle_bonus(p)


static func idle_cap_seconds(p: Profile) -> int:
	return Progression.IDLE_CAP_SECONDS + TRUHE_SECONDS * level(p, "truhe")


static func damage_factor(p: Profile) -> float:
	return 1.0 + FORSCHUNG_DAMAGE * level(p, "forschung") + Research.damage_bonus(p)


static func level_cost_factor(p: Profile) -> float:
	return (1.0 - BRUT_DISCOUNT * level(p, "brutstaette")) * Research.level_cost_factor(p)


static func shard_bonus(p: Profile) -> int:
	return BRUT_SHARDS * level(p, "brutstaette")


static func rare_factor(p: Profile) -> float:
	return 1.0 + KREIS_WEIGHT * level(p, "beschwoerkreis")


static func _hours(seconds: int) -> String:
	@warning_ignore("integer_division")
	return str(seconds / 3600) if seconds % 3600 == 0 else ("%.1f" % (seconds / 3600.0)).replace(".", Sprache.decimal_mark())
