class_name Achievements
extends RefCounted
## Erfolge in Rängen. Der Wert kommt möglichst aus dem Zustand, damit alte Stände mitzählen.

const ALL: Dictionary = {
	"e_welle": {"name": "Talwächter", "text": "Erreiche Welle %d", "value": "best_wave",
		"tiers": [5, 10, 15, 20, 30, 40], "crystals": [20, 30, 40, 50, 80, 120]},
	"e_nebel": {"name": "Nebelbrecher", "text": "Vertreibe %d Nebelwesen", "value": "kills",
		"tiers": [100, 1000, 5000, 20000], "crystals": [20, 40, 80, 150]},
	"e_sammler": {"name": "Monsterfreund", "text": "Sammle %d Monster", "value": "monsters",
		"tiers": [4, 5, 6, 8, 10, 12], "crystals": [40, 60, 100, 120, 150, 200]},
	"e_wandel": {"name": "Aufzucht", "text": "Verwandlungen schaffen: %d", "value": "evolutions",
		"tiers": [1, 3, 6, 12], "crystals": [30, 50, 80, 150]},
	"e_bau": {"name": "Baumeister", "text": "Gebäudestufen ausbauen: %d", "value": "building_levels",
		"tiers": [1, 5, 15, 30], "crystals": [20, 40, 80, 150]},
	"e_rang": {"name": "Hüter der Quelle", "text": "Erreiche Rang %d", "value": "rank",
		"tiers": [5, 10, 20, 30], "crystals": [30, 60, 100, 200]},
	"e_legende": {"name": "Sternenstunde", "text": "Beschwöre %d legendäres Monster", "value": "legendaries",
		"tiers": [1], "crystals": [100]},
}


static func value(p: Profile, key: String) -> int:
	match key:
		"best_wave":
			return p.best_wave
		"monsters":
			return p.monsters.size()
		"evolutions":
			var n := 0
			for id: String in p.monsters:
				n += int(p.monsters[id]["stage"]) - 1
			return n
		"building_levels":
			return Buildings.total_levels(p)
		"rank":
			return AccountLevel.level(p)
		"legendaries":
			return p.monsters.keys().filter(func(id: String) -> bool:
				return int(MonsterCatalog.ALL[id]["rarity"]) >= Summoning.LEGENDARY).size()
	return p.stat(key)


## [{"id","name","text","value","target","tier","tiers","done","complete","reward"}]
## "tier" zählt die schon abgeholten Ränge; "complete" heißt: nichts mehr zu holen.
static func list(p: Profile) -> Array:
	var out: Array = []
	for id: String in ALL:
		var def: Dictionary = ALL[id]
		var tiers: Array = def["tiers"]
		var claimed := clampi(int(p.achievements.get(id, 0)), 0, tiers.size())
		var complete := claimed >= tiers.size()
		var index := mini(claimed, tiers.size() - 1)
		var target: int = tiers[index]
		var have := value(p, def["value"])
		out.append({
			"id": id, "name": def["name"], "text": String(def["text"]) % target, "value": mini(have, target),
			"target": target, "tier": claimed, "tiers": tiers.size(), "done": not complete and have >= target,
			"complete": complete, "reward": {"crystals": 0 if complete else int(def["crystals"][index])},
		})
	return out


static func claim(p: Profile, id: String) -> Dictionary:
	for a: Dictionary in list(p):
		if a["id"] == id and a["done"]:
			p.achievements[id] = int(a["tier"]) + 1
			return Quests.grant(p, a["reward"])
	return {}


static func claimable_count(p: Profile) -> int:
	return list(p).filter(func(a: Dictionary) -> bool: return a["done"]).size()
