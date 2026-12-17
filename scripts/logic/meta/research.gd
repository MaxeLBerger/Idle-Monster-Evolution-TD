class_name Research
extends RefCounted
## Der Forschungsbaum: drei Zweige, je Zweig von oben nach unten, unten ein Knoten ohne Ende.
## Reine Regeln über einem Profile. Die Stufen stehen in Profile.buildings (id -> Stufe); die vier
## bisherigen Gebäude sind Knoten des Baums und behalten Preise und Wirkung aus Buildings.

const BRANCHES: Array[String] = ["kampf", "aufzucht", "sammeln"]
const BRANCH_NAMES: Dictionary = {"kampf": "Kampf", "aufzucht": "Aufzucht", "sammeln": "Sammeln"}

const VORRAT_TAU := 20
const RUHE_COOLDOWN := 0.04
const KAMPFKUNST_DAMAGE := 0.01
const SPLITTER_SHARDS := 1
const ZUCHT_DISCOUNT := 0.01
const BEUTE_GOLD := 0.05
const ESSENZ_BATTLE := 0.1
const SAMMEL_RATE := 0.01

## Reihenfolge = Reihenfolge im Zweig. "requires"/"need": erst ab dieser Stufe des Knotens darüber.
## Stufenknoten: Gold wächst um "growth", Essenz je Stufe um "essence".
## Ohne Ende ("endless"): beide Preise wachsen je Stufe um den festen "_step".
const ALL: Dictionary = {
	"forschung": {"branch": "kampf"},
	"vorrat": {
		"branch": "kampf", "name": "Tauvorrat", "text": "Jeder Kampf beginnt mit mehr Tau.",
		"requires": "forschung", "need": 3, "max": 5, "gold": 1500, "growth": 1.7, "essence": 20,
	},
	"ruhe": {
		"branch": "kampf", "name": "Kraftquell", "text": "Fähigkeiten sind schneller wieder bereit.",
		"requires": "vorrat", "need": 3, "max": 5, "gold": 4000, "growth": 1.7, "essence": 40,
	},
	"kampfkunst": {
		"branch": "kampf", "name": "Kampfkunst", "text": "Jede Stufe macht alle Monster ein wenig stärker.",
		"requires": "ruhe", "need": 3, "endless": true,
		"gold": 2000, "gold_step": 500, "essence": 60, "essence_step": 15,
	},
	"brutstaette": {"branch": "aufzucht"},
	"beschwoerkreis": {"branch": "aufzucht", "requires": "brutstaette", "need": 2},
	"splitterkunde": {
		"branch": "aufzucht", "name": "Splitterkunde", "text": "Aus jedem Kampf bringst du mehr Splitter mit.",
		"requires": "beschwoerkreis", "need": 3, "max": 5, "gold": 2500, "growth": 1.7, "essence": 25,
	},
	"zuchtwissen": {
		"branch": "aufzucht", "name": "Zuchtwissen", "text": "Jede Stufe macht das Aufziehen ein wenig günstiger.",
		"requires": "splitterkunde", "need": 3, "endless": true,
		"gold": 2000, "gold_step": 500, "essence": 60, "essence_step": 15,
	},
	"truhe": {"branch": "sammeln"},
	"beute": {
		"branch": "sammeln", "name": "Beutesinn", "text": "Kämpfe bringen mehr Gold nach Hause.",
		"requires": "truhe", "need": 4, "max": 5, "gold": 2000, "growth": 1.7, "essence": 15,
	},
	"essenzfang": {
		"branch": "sammeln", "name": "Essenzfang", "text": "Kämpfe bringen mehr Essenz nach Hause.",
		"requires": "beute", "need": 3, "max": 5, "gold": 3000, "growth": 1.7, "essence": 25,
	},
	"sammelkunst": {
		"branch": "sammeln", "name": "Sammelkunst", "text": "Jede Stufe füllt Truhe und Taschen ein wenig mehr.",
		"requires": "essenzfang", "need": 3, "endless": true,
		"gold": 2000, "gold_step": 500, "essence": 0, "essence_step": 0,
	},
}


## Knoten eines Zweigs von oben nach unten.
static func branch(name: String) -> Array[String]:
	var out: Array[String] = []
	for id: String in ALL:
		if ALL[id]["branch"] == name:
			out.append(id)
	return out


static func is_endless(id: String) -> bool:
	return ALL.has(id) and bool(ALL[id].get("endless", false))


## Höchste Stufe, 0 bei Knoten ohne Ende.
static func max_level(id: String) -> int:
	if Buildings.ALL.has(id):
		return int(Buildings.ALL[id]["max"])
	return int(ALL[id].get("max", 0)) if ALL.has(id) else 0


static func title(id: String) -> String:
	return String(Buildings.ALL[id]["name"] if Buildings.ALL.has(id) else ALL[id]["name"])


static func level(p: Profile, id: String) -> int:
	if Buildings.ALL.has(id):
		return Buildings.level(p, id)
	if not ALL.has(id):
		return 0
	var l := maxi(int(p.buildings.get(id, 0)), 0)
	return l if is_endless(id) else mini(l, max_level(id))


static func total_levels(p: Profile) -> int:
	var sum := 0
	for id: String in ALL:
		sum += level(p, id)
	return sum


static func is_maxed(p: Profile, id: String) -> bool:
	return not is_endless(id) and level(p, id) >= max_level(id)


## Voraussetzung erfüllt. Was schon Stufen hat, bleibt offen: alte Spielstände verlieren nichts.
static func is_open(p: Profile, id: String) -> bool:
	if not ALL.has(id):
		return false
	var above := String(ALL[id].get("requires", ""))
	return above.is_empty() or level(p, id) > 0 or level(p, above) >= int(ALL[id]["need"])


## Ab welchem Rang der Knoten forschbar ist (1: kein eigener Rang nötig).
static func required_rank(id: String) -> int:
	return AccountLevel.required_level(Buildings.ALL[id]["unlock"]) if Buildings.ALL.has(id) else 1


static func rank_ok(p: Profile, id: String) -> bool:
	return AccountLevel.level(p) >= required_rank(id)


## Wie weit die Verbindung von oben gefüllt ist, 0 bis 1.
static func link_fill(p: Profile, id: String) -> float:
	if not ALL.has(id) or not ALL[id].has("requires"):
		return 0.0
	if level(p, id) > 0:
		return 1.0
	return clampf(level(p, ALL[id]["requires"]) / float(ALL[id]["need"]), 0.0, 1.0)


## Kosten der nächsten Stufe als {"gold", "essence"}, {} wenn ausgeforscht.
static func cost(p: Profile, id: String) -> Dictionary:
	if not ALL.has(id):
		return {}
	if Buildings.ALL.has(id):
		return Buildings.cost(p, id)
	if is_maxed(p, id):
		return {}
	var def: Dictionary = ALL[id]
	var l := level(p, id)
	if is_endless(id):
		return {"gold": int(def["gold"]) + int(def["gold_step"]) * l,
			"essence": int(def["essence"]) + int(def["essence_step"]) * l}
	return {"gold": int(round(float(def["gold"]) * pow(float(def["growth"]), l))),
		"essence": int(def["essence"]) * (l + 1)}


static func can_buy(p: Profile, id: String) -> bool:
	var c := cost(p, id)
	if c.is_empty() or not is_open(p, id) or not rank_ok(p, id):
		return false
	return p.gold >= int(c["gold"]) and p.essence >= int(c["essence"])


## Forscht eine Stufe. Knoten ohne Ende geben keine Erfahrung, sonst wüchse der Rang endlos mit.
static func buy(p: Profile, id: String) -> bool:
	if not can_buy(p, id):
		return false
	var c := cost(p, id)
	p.gold -= int(c["gold"])
	p.essence -= int(c["essence"])
	p.buildings[id] = level(p, id) + 1
	p.count("building_levels")
	if not is_endless(id):
		AccountLevel.add_xp(p, AccountLevel.XP_PER_BUILDING)
	return true


# --- Wirkungen ----------------------------------------------------------------

## Zuschlag auf den Schadensfaktor aus Buildings.damage_factor.
static func damage_bonus(p: Profile) -> float:
	return KAMPFKUNST_DAMAGE * level(p, "kampfkunst")


## Faktor auf den Levelpreis, zusätzlich zur Brutstätte. Nähert sich 0 an, ohne sie zu erreichen.
static func level_cost_factor(p: Profile) -> float:
	return 1.0 / (1.0 + ZUCHT_DISCOUNT * level(p, "zuchtwissen"))


## Zuschlag auf den Truhenfaktor aus Buildings.idle_factor.
static func idle_bonus(p: Profile) -> float:
	return SAMMEL_RATE * level(p, "sammelkunst")


static func battle_gold(p: Profile, gold: int) -> int:
	return int(round(maxi(gold, 0) * (1.0 + BEUTE_GOLD * level(p, "beute")) * (1.0 + idle_bonus(p))))


static func battle_essence(p: Profile, essence: int) -> int:
	return int(round(maxi(essence, 0) * (1.0 + ESSENZ_BATTLE * level(p, "essenzfang")) * (1.0 + idle_bonus(p))))


static func battle_shards(p: Profile) -> int:
	return SPLITTER_SHARDS * level(p, "splitterkunde")


## Vor der ersten Welle aufrufen: alles, was die Forschung im Kampf selbst ändert.
## Der Schaden steckt schon in Buildings.damage_factor.
static func prepare(p: Profile, sim: BattleSim) -> void:
	sim.tau += VORRAT_TAU * level(p, "vorrat")
	sim.cooldown_factor = 1.0 - RUHE_COOLDOWN * level(p, "ruhe")


# --- Anzeige ------------------------------------------------------------------

## Wirkung bei Stufe l als ganzer Satz.
static func effect_text(id: String, l: int) -> String:
	match id:
		"vorrat":
			return Sprache.t("+%d Tau zu Kampfbeginn") % (VORRAT_TAU * l)
		"ruhe":
			return Sprache.t("Fähigkeiten %d %% früher bereit") % roundi(RUHE_COOLDOWN * l * 100)
		"kampfkunst":
			return Sprache.t("+%d %% Schaden") % roundi(KAMPFKUNST_DAMAGE * l * 100)
		"splitterkunde":
			var shards := SPLITTER_SHARDS * l
			return Sprache.n("+%d Splitter je Heimkehr", "+%d Splitter je Heimkehr", shards) % shards
		"zuchtwissen":
			var share := 100.0 - 100.0 / (1.0 + ZUCHT_DISCOUNT * l)
			return Sprache.t("Aufziehen %s %% günstiger") % ("%.1f" % share).replace(".", Sprache.decimal_mark())
		"beute":
			return Sprache.t("+%d %% Gold aus Kämpfen") % roundi(BEUTE_GOLD * l * 100)
		"essenzfang":
			return Sprache.t("+%d %% Essenz aus Kämpfen") % roundi(ESSENZ_BATTLE * l * 100)
		"sammelkunst":
			return Sprache.t("+%d %% Ertrag aus Truhe und Kämpfen") % roundi(SAMMEL_RATE * l * 100)
	return Buildings.effect_text(id, l)


## Alles, was Knoten und Detailfeld anzeigen.
static func info(p: Profile, id: String) -> Dictionary:
	var l := level(p, id)
	var above := String(ALL[id].get("requires", ""))
	var maxed := is_maxed(p, id)
	return {
		"id": id, "branch": ALL[id]["branch"], "name": title(id),
		"text": Buildings.ALL[id]["text"] if Buildings.ALL.has(id) else ALL[id]["text"],
		"level": l, "max": max_level(id), "endless": is_endless(id), "maxed": maxed,
		"open": is_open(p, id), "requires": above, "need": int(ALL[id].get("need", 0)),
		"required_name": "" if above.is_empty() else title(above),
		"rank_ok": rank_ok(p, id), "required_rank": required_rank(id),
		"cost": cost(p, id), "affordable": can_buy(p, id),
		"effect": effect_text(id, l), "next_effect": "" if maxed else effect_text(id, l + 1),
	}
