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
	return Sprache.t(String(ELEMENT_NAMES.get(element, element.capitalize())))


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
	if def.has("tactic"):
		return {"icon": "elem_" + String(def.element), "name": Sprache.t(def.role), "text": Sprache.t(def.tactic)}
	if int(def.get("frost", 0)) > 0:
		return {"icon": "slow", "name": Sprache.t("Tiefenfrost"), "text": Sprache.t("friert nach 4 Treffern ein (+35 % Bruchschaden)")}
	if bool(def.get("anti_heal", false)):
		return {"icon": "star", "name": Sprache.t("Lichtbann"), "text": Sprache.t("enttarnt Sporen, hemmt Heilung, +%d %% für Nachbarn") % roundi(float(def["aura"]) * stage * 100.0)}
	if float(def.get("amber", 0.0)) > 0.0:
		return {"icon": "tau", "name": Sprache.t("Goldharz"), "text": Sprache.t("verlangsamt Gegner, +%d %% Tau beim Besiegen") % roundi(float(def["amber"]) * 100.0)}
	if float(def.get("ramp", 0.0)) > 0.0:
		return {"icon": "elem_feuer", "name": Sprache.t("Sonnenstrahl"), "text": Sprache.t("Schaden wächst je Folgetreffer auf dasselbe Ziel")}
	var volley := int(def.get("volley", 0))
	if volley > 0:
		return {"icon": "swords", "name": Sprache.t("Mehrfachschuss"), "text": Sprache.t("trifft bis zu %d Gegner zugleich") % (volley + stage - 1)}
	var sunder := float(def.get("sunder", 0.0))
	if sunder > 0.0:
		return {"icon": "shield", "name": Sprache.t("Panzerbrecher"), "text": Sprache.t("bricht Rüstung, +50 % auf Schilde")}
	var burn := float(def.get("burn", 0.0))
	if burn > 0.0:
		var aura := float(def["aura"])
		if aura > 0.0:
			return {"icon": "elem_feuer", "name": Sprache.t("Phönixglut"), "text": Sprache.t("Brandfläche, +%d %% für Nachbarn") % roundi(aura * stage * 100.0)}
		if float(def["splash"]) > 0.0 and float(def["slow"]) > 0.0:
			return {"icon": "splash", "name": Sprache.t("Dornenfeld"), "text": Sprache.t("Fläche, bremst und zehrt an Gegnern")}
		return {"icon": "elem_feuer", "name": Sprache.t("Glutbrand"), "text": Sprache.t("steckt Ziele bei Treffern in Brand")}
	var mark := float(def.get("mark", 0.0))
	if mark > 0.0:
		var bonus := roundi((mark + 0.05 * (stage - 1)) * 100.0)
		if float(def["splash"]) > 0.0:
			return {"icon": "splash", "name": Sprache.t("Sporenmal"), "text": Sprache.t("%s m Fläche, +%d %% verwundbar") % [TalFormat.decimal(float(def["splash"])), bonus]}
		return {"icon": "star", "name": Sprache.t("Leuchtmal"), "text": Sprache.t("Ziele erleiden +%d %% Schaden") % bonus}
	if float(def["splash"]) > 0.0 and float(def["slow"]) > 0.0:
		return {"icon": "slow", "name": Sprache.t("Gezeitenwoge"), "text": Sprache.t("%s m Fläche, %d %% langsamer") % [TalFormat.decimal(float(def["splash"])), roundi(float(def["slow"]) * 100.0)]}
	if float(def["splash"]) > 0.0:
		return {"icon": "splash", "name": Sprache.t("Flächenschaden"), "text": Sprache.t("trifft alles im Umkreis von %s m") % TalFormat.decimal(float(def["splash"]))}
	if float(def["slow"]) > 0.0:
		return {"icon": "slow", "name": Sprache.t("Verlangsamen"), "text": Sprache.t("bremst Treffer um %d %%") % roundi(float(def["slow"]) * 100.0)}
	if int(def["chain"]) > 0:
		return {"icon": "chain", "name": Sprache.t("Kettenblitz"), "text": Sprache.t("springt auf %d Gegner") % (int(def["chain"]) - 1 + stage)}
	if float(def["aura"]) > 0.0:
		return {"icon": "aura", "name": Sprache.t("Leuchtkraft"), "text": Sprache.t("Monster in der Nähe: +%d %% Schaden") % roundi(float(def["aura"]) * stage * 100.0)}
	return {}


static func price(id: String) -> int:
	return int(MonsterCatalog.ALL[id]["cost"])


## Stand der nächsten Verwandlung: {"owned", "max", "needs", "ready"}.
static func evolve_state(p: Profile, id: String) -> Dictionary:
	var m: Dictionary = p.monsters.get(id, {})
	if m.is_empty():
		return {"owned": false, "max": false, "needs": [], "ready": false}
	var maxed := int(m["stage"]) >= MonsterCatalog.MAX_STAGE
	return {"owned": true, "max": maxed, "needs": evolve_needs(p, id), "ready": not maxed and Progression.can_evolve(p, id)}


static func can_level(p: Profile, id: String) -> bool:
	return Progression.can_level_up(p, id)


## Chance je Monster bei einem Ruf mit mindestens dieser Seltenheit.
static func odds_by_monster(p: Profile, min_rarity: int = 0) -> Dictionary:
	var out: Dictionary = {}
	for entry: Dictionary in Summoning.odds(p, min_rarity):
		out[String(entry["id"])] = float(entry["chance"])
	return out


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
	for id: String in Research.ALL:
		if Research.can_buy(p, id):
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
		"summons": int(p.crystals / float(Progression.SUMMON_COST)) if AccountLevel.is_unlocked(p, "beschwoeren") else 0,
		"chest_gold": int(reward["gold"]),
		"chest_full": int(reward["seconds"]) >= Buildings.idle_cap_seconds(p),
		"buildings": build,
		"campaign_chests": CampaignProgress.claimable_chest_count(p),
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
	if p.team.size() >= team_limit(p):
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
	var open_maps: Array[String] = []
	for id: String in MapData.ids():
		if CampaignProgress.is_unlocked(p, id):
			open_maps.append(id)
	return {
		"gold": p.gold, "essence": p.essence, "crystals": p.crystals, "best_wave": p.best_wave,
		"shards": shards, "rank": AccountLevel.level(p), "xp": p.account_xp,
		"monsters": p.monsters.keys().duplicate(), "open_maps": open_maps,
		"map_stars": p.map_stars.duplicate(), "map_moonlight": p.map_moonlight.duplicate(),
	}


## Was der letzte Kampf gebracht hat: Unterschied zum Stand vor dem Aufbruch plus Zahlen aus dem Kampf.
static func battle_result(before: Dictionary, p: Profile, sim: BattleSim) -> Dictionary:
	var now := snapshot(p)
	var before_maps: Array = before.get("open_maps", [])
	var newly_open: Array[String] = []
	for id: String in MapData.ids():
		if CampaignProgress.is_unlocked(p, id) and not before_maps.has(id):
			newly_open.append(Sprache.t(String(MapData.MAPS[id]["name"])))
	if newly_open.is_empty():
		newly_open = maps_between(int(before.get("best_wave", p.best_wave)), p.best_wave)
	var before_monsters: Array = before.get("monsters", [])
	var new_monsters: Array[String] = []
	for mid: String in p.monsters:
		if not before_monsters.has(mid):
			new_monsters.append(Sprache.t(MonsterCatalog.stage_name(mid, 1)))
	var cleared_map := sim.waves_cleared >= sim.map.campaign_waves and not sim.lost and sim.lives > 0
	var earned_stars := CampaignProgress.stars_for_lives(sim.lives) if cleared_map else 0
	var prev_stars := int((before.get("map_stars", {}) as Dictionary).get(sim.map.id, 0))
	var before_moon: Dictionary = before.get("map_moonlight", {})
	var moonlight_clear := sim.moonlight and cleared_map and CampaignProgress.has_moonlight(p, sim.map.id) and not bool(before_moon.get(sim.map.id, false))
	var next_id := CampaignCatalog.next_map(sim.map.id)
	var can_next := cleared_map and not next_id.is_empty() and CampaignProgress.is_unlocked(p, next_id)
	return {
		"shards": int(now["shards"]) - int(before.get("shards", now["shards"])),
		"xp": p.account_xp - int(before.get("xp", p.account_xp)),
		"unlocked": unlocked_between(int(before.get("rank", now["rank"])), int(now["rank"])),
		"new_maps": newly_open,
		"new_monsters": new_monsters,
		"stars": earned_stars,
		"new_stars": maxi(earned_stars - prev_stars, 0),
		"moonlight": sim.moonlight,
		"moonlight_clear": moonlight_clear,
		"campaign_waves": sim.map.campaign_waves,
		"map_id": sim.map.id,
		"next_map": next_id if can_next else "",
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


static func element_list(elements: Array) -> String:
	var names: Array[String] = []
	for element: String in elements:
		names.append(element_name(element))
	return ", ".join(names)


static func modifier_names(ids: Array) -> String:
	var names: Array[String] = []
	for id: String in ids:
		names.append(Sprache.t(ModifierCatalog.ALL[id]["name"]))
	return " · ".join(names)


static func trait_names(enemy_id: String) -> String:
	var names: Array[String] = []
	for key: String in EnemyCatalog.ALL[enemy_id].get("traits", []):
		names.append(Sprache.t(String(EnemyCatalog.TRAIT_NAMES.get(key, key))))
	return ", ".join(names)


## Wie ein Element gegen eine Welle steht (Einträge aus BattleSim.preview_wave):
## 1 wenn jemand anfällig ist, -1 wenn die Mehrheit standhält, sonst 0.
static func advantage(element: String, preview: Array) -> int:
	var total := 0
	var resisting := 0
	for entry: Dictionary in preview:
		if (entry["weak"] as Array).has(element):
			return 1
		total += int(entry["count"])
		if (entry["resist"] as Array).has(element):
			resisting += int(entry["count"])
	return -1 if resisting * 2 > total else 0


## {"name", "desc", "from"}: die Fähigkeit dieser Stufe oder die erste, die noch kommt.
static func ability_info(id: String, stage: int) -> Dictionary:
	var from := maxi(stage, 2)
	var ability := AbilityCatalog.for_monster(id, from)
	if ability.is_empty():
		return {}
	var def: Dictionary = AbilityCatalog.ALL[ability]
	return {"name": Sprache.t(def["name"]), "desc": Sprache.t(def["desc"]), "from": from if stage < 2 else 0}


## Namen dessen, was beim Aufstieg von Rang before auf after dazukam.
static func unlocked_between(before: int, after: int) -> Array[String]:
	var out: Array[String] = []
	for id: String in AccountLevel.UNLOCKS:
		var need := AccountLevel.required_level(id)
		if need > before and need <= after:
			out.append(Sprache.t(AccountLevel.unlock_name(id)))
	return out


## Namen der Karten, die die neue beste Welle freischaltet.
static func maps_between(before: int, after: int) -> Array[String]:
	var out: Array[String] = []
	for id: String in MapData.ids():
		var need := int(MapData.MAPS[id]["unlock_wave"])
		if need > before and need <= after:
			out.append(Sprache.t(MapData.MAPS[id]["name"]))
	return out


## Wie viele Belohnungen je Aufgaben-Reiter warten ("heute", "dauer", "erfolge").
static func quest_tab_badges(p: Profile, now: int) -> Dictionary:
	var day := Quests.daily(p, now)
	var heute := 1 if day["bonus"]["done"] and not day["bonus"]["claimed"] else 0
	for quest: Dictionary in day["quests"]:
		if quest["done"] and not quest["claimed"]:
			heute += 1
	var dauer := 0
	for quest: Dictionary in Quests.ongoing(p):
		if quest["done"]:
			dauer += 1
	var erfolge := Achievements.claimable_count(p) if AccountLevel.is_unlocked(p, "erfolge") else 0
	return {"heute": heute, "dauer": dauer, "erfolge": erfolge}


## Wie viele Belohnungen bei Aufgaben und Erfolgen warten; Gesperrtes zählt nicht.
static func quest_badge(p: Profile, now: int) -> int:
	if not AccountLevel.is_unlocked(p, "aufgaben"):
		return 0
	var tabs := quest_tab_badges(p, now)
	return int(tabs["heute"]) + int(tabs["dauer"]) + int(tabs["erfolge"])


## Bedingungen der nächsten Verwandlung als [{"icon", "label", "have", "need"}], leer wenn fertig.
static func evolve_needs(p: Profile, id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	# Die Preise kommen aus den Regeln: die Essenz steigt mit jeder Verwandlung im Stand.
	var needs := Progression.evolve_requirements(p, id)
	if needs.is_empty():
		return out
	for entry: Array in [["level", "arrow_up", "Level"], ["essence", "essence", "Essenz"], ["shards", "star", "Splitter"]]:
		var need: Dictionary = needs[entry[0]]
		out.append({"icon": entry[1], "label": Sprache.t(entry[2]), "have": int(need["have"]), "need": int(need["need"])})
	return out


static func team_limit(p: Profile) -> int:
	# Alte Stände dürfen ihre Aufstellung behalten.
	return mini(maxi(AccountLevel.team_size(p), p.team.size()), Profile.TEAM_SIZE)


## Splitter in einer Truhenausbeute (Monster-ID -> Anzahl).
static func shard_count(reward: Dictionary) -> int:
	var total := 0
	var shards: Dictionary = reward.get("shards", {})
	for id: String in shards:
		total += int(shards[id])
	return total
