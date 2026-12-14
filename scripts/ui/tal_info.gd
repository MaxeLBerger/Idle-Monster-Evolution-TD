class_name TalInfo
extends RefCounted
## Was die Oberfläche anzeigt, als reine Funktionen: ohne Knoten, damit Tests sie prüfen können.
## Die Regeln selbst bleiben in scripts/logic.

const RARITY_NAMES: Array[String] = ["Gewöhnlich", "Selten", "Episch", "Legendär"]
const RARITY_COLORS: Array[Color] = [Color("b9d49a"), Color("7cc4ff"), Color("c79bff"), Color("ffc24d")]
const ELEMENT_NAMES: Dictionary = {
	"wald": "Wald", "feuer": "Feuer", "wasser": "Wasser", "stein": "Stein", "sturm": "Sturm", "licht": "Licht",
}


static func element_name(element: String) -> String:
	return String(ELEMENT_NAMES.get(element, element.capitalize()))


static func element_icon(element: String) -> String:
	return "elem_" + element if ELEMENT_NAMES.has(element) else "info"


static func monster_color(id: String) -> Color:
	return MonsterCatalog.ALL[id]["color"] if MonsterCatalog.ALL.has(id) else Color("9fb3c8")


static func rarity(id: String) -> int:
	return clampi(int(MonsterCatalog.ALL[id]["rarity"]), 0, RARITY_NAMES.size() - 1)


## Kampfwerte, wie die Anzeige sie vergleicht.
static func view_stats(id: String, stage: int, level: int) -> Dictionary:
	var s := MonsterCatalog.stats(id, stage, level)
	var interval := maxf(float(s["interval"]), 0.05)
	return {
		"damage": float(s["damage"]),
		"range": float(s["range"]),
		"rate": 1.0 / interval,
		"dps": float(s["damage"]) / interval,
	}


## Besondere Fähigkeit als {"icon", "name", "text"}; leer, wenn die Linie keine hat.
static func special(id: String, stage: int) -> Dictionary:
	var def: Dictionary = MonsterCatalog.ALL[id]
	if float(def["splash"]) > 0.0:
		return {"icon": "splash", "name": "Flächenschaden", "text": "trifft alles im Umkreis von %s m" % TalFormat.decimal(float(def["splash"]))}
	if float(def["slow"]) > 0.0:
		return {"icon": "slow", "name": "Verlangsamen", "text": "bremst Treffer um %d %%" % roundi(float(def["slow"]) * 100.0)}
	if int(def["chain"]) > 0:
		return {"icon": "chain", "name": "Kettenblitz", "text": "springt auf %d Gegner" % (int(def["chain"]) - 1 + stage)}
	if float(def["aura"]) > 0.0:
		return {"icon": "aura", "name": "Leuchtkraft", "text": "Monster in der Nähe: +%d %% Schaden" % roundi(float(def["aura"]) * stage * 100.0)}
	return {}


static func price(id: String) -> int:
	return int(MonsterCatalog.ALL[id]["cost"])


## Stand der nächsten Verwandlung: {"owned", "max", "needs", "ready"}.
static func evolve_state(p: Profile, id: String) -> Dictionary:
	var m: Dictionary = p.monsters.get(id, {})
	if m.is_empty():
		return {"owned": false, "max": false, "needs": [], "ready": false}
	var maxed := int(m["stage"]) >= MonsterCatalog.MAX_STAGE
	return {"owned": true, "max": maxed, "needs": TalMeta.evolve_needs(p, id), "ready": not maxed and Progression.can_evolve(p, id)}


static func can_level(p: Profile, id: String) -> bool:
	return TalMeta.can_level(p, id)


## Chance je Monster bei einem Ruf mit mindestens dieser Seltenheit.
static func odds_by_monster(p: Profile, min_rarity: int = 0) -> Dictionary:
	return TalMeta.odds(p, min_rarity)


static func odds_by_rarity(p: Profile, min_rarity: int = 0) -> Array[float]:
	var out: Array[float] = [0.0, 0.0, 0.0, 0.0]
	var odds := odds_by_monster(p, min_rarity)
	for id: String in odds:
		out[rarity(id)] += float(odds[id])
	return out


## So viele Rufe noch, bis garantiert Selten oder besser kommt (1: der nächste).
static func pity_left(p: Profile) -> int:
	return maxi(Progression.PITY - p.summons_since_rare, 1)


## Marken für die Hauptwege im Lager: wo gibt es etwas zu tun?
static func badges(p: Profile, now: int) -> Dictionary:
	var build := 0
	for card: Dictionary in TalMeta.buildings(p):
		if bool(card["affordable"]):
			build += 1
	var evolve := 0
	var level := 0
	for id: String in p.monsters:
		if Progression.can_evolve(p, id):
			evolve += 1
		if can_level(p, id):
			level += 1
	var reward := Progression.idle_reward(p, now)
	return {
		"evolve": evolve,
		"level": level,
		"summons": int(p.crystals / float(Progression.SUMMON_COST)) if TalMeta.unlocked(p, "beschwoeren") else 0,
		"chest_gold": int(reward["gold"]),
		"chest_full": int(reward["seconds"]) >= TalMeta.chest_cap(p),
		"buildings": build,
	}


## Nimmt ein Monster ins Team oder heraus. Ein Team behält mindestens eines.
static func toggle_team(p: Profile, id: String) -> bool:
	if not p.monsters.has(id):
		return false
	if p.team.has(id):
		if p.team.size() <= 1:
			return false
		p.team.erase(id)
		return true
	if p.team.size() >= TalMeta.team_limit(p):
		return false
	p.team.append(id)
	return true


## Gegner einer Welle, je Art zusammengezählt, in der Reihenfolge ihres Auftretens.
## Mit sim zählen auch die Besonderheiten der Welle; Diener und Fetzen bleiben außen vor.
static func wave_preview(wave: int, sim: BattleSim = null) -> Array[Dictionary]:
	var counts: Dictionary = {}
	if sim != null:
		for entry: Dictionary in sim.preview_wave(wave):
			counts[String(entry["id"])] = int(counts.get(String(entry["id"]), 0)) + int(entry["count"])
	else:
		for group: Array in WaveCatalog.groups(wave):
			counts[String(group[0])] = int(counts.get(String(group[0]), 0)) + int(group[1])
	var out: Array[Dictionary] = []
	for id: String in counts:
		out.append({"id": id, "count": int(counts[id])})
	return out


static func wave_total(wave: int, sim: BattleSim = null) -> int:
	var total := 0
	for entry: Dictionary in wave_preview(wave, sim):
		total += int(entry["count"])
	return total


static func snapshot(p: Profile) -> Dictionary:
	var shards := 0
	for id: String in p.monsters:
		shards += int(p.monsters[id]["shards"])
	var rank := TalMeta.rank(p)
	return {
		"gold": p.gold, "essence": p.essence, "crystals": p.crystals, "best_wave": p.best_wave,
		"shards": shards, "rank": int(rank.get("level", 0)),
	}


## Was der letzte Kampf gebracht hat: Unterschied zum Stand vor dem Aufbruch plus Zahlen aus dem Kampf.
static func battle_result(before: Dictionary, p: Profile, sim: BattleSim) -> Dictionary:
	var now := snapshot(p)
	return {
		"shards": int(now["shards"]) - int(before.get("shards", now["shards"])),
		"rank_up": int(now["rank"]) if int(now["rank"]) > int(before.get("rank", now["rank"])) else 0,
		"gold": p.gold - int(before.get("gold", p.gold)),
		"essence": p.essence - int(before.get("essence", p.essence)),
		"crystals": p.crystals - int(before.get("crystals", p.crystals)),
		"record": p.best_wave > int(before.get("best_wave", p.best_wave)),
		"best_wave": p.best_wave,
		"waves": sim.waves_cleared,
		"kills": sim.kills,
		"lives": sim.lives,
		"lost": sim.lost,
	}
