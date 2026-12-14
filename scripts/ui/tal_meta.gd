class_name TalMeta
extends RefCounted
## Brücke zu Regeln, die die Meta-Schicht erst nach und nach bekommt (Gebäude, Splitterkosten,
## Teamgrenze, Ränge). Jede Abfrage prüft, ob es die Regel gibt, und fällt sonst auf den heutigen
## Stand zurück. So bleibt die Anzeige richtig, sobald die Zweige zusammengeführt sind.

const DIR := "res://scripts/logic/meta/"

static var _scripts: Dictionary = {}


static func script_of(file: String) -> GDScript:
	if not _scripts.has(file):
		var path := DIR + file + ".gd"
		_scripts[file] = load(path) if ResourceLoader.exists(path) else null
	return _scripts[file]


static func has(file: String, method: String) -> bool:
	var script := script_of(file)
	if script == null:
		return false
	return script.get_script_method_list().any(func(m: Dictionary) -> bool: return m["name"] == method)


static func constant(file: String, name: String, fallback: Variant) -> Variant:
	var script := script_of(file)
	return script.get_script_constant_map().get(name, fallback) if script != null else fallback


## Zeitpunkt für Truhe und Marken; die Meta-Regeln fangen eine zurückgestellte Uhr selbst ab.
static func now() -> int:
	if has("game_clock", "now"):
		return int(script_of("game_clock").call("now"))
	return int(Time.get_unix_time_from_system())


static func level_cost(p: Profile, level: int) -> int:
	if has("progression", "can_level_up"):
		return int(script_of("progression").call("level_cost", level, p))
	return Progression.level_cost(level)


## Höchstes Level, 0 wenn es keine Grenze gibt.
static func max_level() -> int:
	return int(constant("progression", "MAX_LEVEL", 0))


static func can_level(p: Profile, id: String) -> bool:
	var m: Dictionary = p.monsters.get(id, {})
	if m.is_empty():
		return false
	if has("progression", "can_level_up"):
		return bool(script_of("progression").call("can_level_up", p, id))
	return p.gold >= Progression.level_cost(int(m["level"]))


## Bedingungen der nächsten Verwandlung als [{"icon", "label", "have", "need"}], leer wenn fertig.
static func evolve_needs(p: Profile, id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var m: Dictionary = p.monsters.get(id, {})
	if m.is_empty() or int(m["stage"]) >= MonsterCatalog.MAX_STAGE:
		return out
	var i := int(m["stage"]) - 1
	var level_need: int = Progression.EVOLVE_LEVEL[i]
	var essence_need: int = Progression.EVOLVE_ESSENCE[i]
	out.append({"icon": "arrow_up", "label": "Level", "have": int(m["level"]), "need": level_need})
	out.append({"icon": "essence", "label": "Essenz", "have": p.essence, "need": essence_need})
	var shards: Array = constant("progression", "EVOLVE_SHARDS", [])
	if i < shards.size():
		out.append({"icon": "star", "label": "Splitter", "have": int(m["shards"]), "need": int(shards[i])})
	return out


static func team_limit(p: Profile) -> int:
	if has("account_level", "team_size"):
		# Alte Stände dürfen ihre Aufstellung behalten.
		return mini(maxi(int(script_of("account_level").call("team_size", p)), p.team.size()), Profile.TEAM_SIZE)
	return Profile.TEAM_SIZE


## Chance je Monster bei einem Ruf mit mindestens dieser Seltenheit.
static func odds(p: Profile, min_rarity: int) -> Dictionary:
	var out: Dictionary = {}
	if has("summoning", "odds"):
		for entry: Dictionary in script_of("summoning").call("odds", p, min_rarity):
			out[String(entry["id"])] = float(entry["chance"])
		return out
	var total := 0.0
	for id: String in MonsterCatalog.ALL:
		var rarity := int(MonsterCatalog.ALL[id]["rarity"])
		var weight := Progression.RARITY_WEIGHT[rarity] if rarity >= min_rarity else 0.0
		out[id] = weight
		total += weight
	for id: String in out:
		out[id] = float(out[id]) / total if total > 0.0 else 0.0
	return out


## So viele Rufe bis zum garantiert Legendären, 0 wenn es das nicht gibt.
static func legendary_in(p: Profile) -> int:
	if has("summoning", "pity"):
		return int((script_of("summoning").call("pity", p) as Dictionary).get("legendary_in", 0))
	return 0


static func chest_cap(p: Profile) -> int:
	if has("buildings", "idle_cap_seconds"):
		return int(script_of("buildings").call("idle_cap_seconds", p))
	return Progression.IDLE_CAP_SECONDS


## {"gold", "essence"} je Stunde.
static func chest_rates(p: Profile) -> Dictionary:
	if has("idle_chest", "rate"):
		return script_of("idle_chest").call("rate", p)
	var probe := Profile.new()
	probe.best_wave = p.best_wave
	probe.last_collect = 1
	return Progression.idle_reward(probe, 3601)


## Splitter in einer Truhenausbeute, 0 wenn die Truhe keine sammelt.
static func shard_count(reward: Dictionary) -> int:
	var shards: Variant = reward.get("shards", 0)
	if shards is Dictionary:
		var total := 0
		for id: String in shards:
			total += int(shards[id])
		return total
	return int(shards)


## Gebäudekarten, leer solange es keine Gebäude-Regeln gibt.
static func buildings(p: Profile) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if has("buildings", "info") and has("buildings", "upgrade"):
		var script := script_of("buildings")
		var all: Dictionary = constant("buildings", "ALL", {})
		for id: String in ["forschung"] + all.keys().filter(func(k: String) -> bool: return k != "forschung"):
			if all.has(id):
				out.append(script.call("info", p, id))
	return out


static func upgrade_building(p: Profile, id: String) -> bool:
	return has("buildings", "upgrade") and bool(script_of("buildings").call("upgrade", p, id))


static func unlocked(p: Profile, feature: String) -> bool:
	if has("account_level", "is_unlocked"):
		return bool(script_of("account_level").call("is_unlocked", p, feature))
	return true


static func required_rank(feature: String) -> int:
	if has("account_level", "required_level"):
		return int(script_of("account_level").call("required_level", feature))
	return 1


## {"level", "ratio"} des Spielerrangs, leer ohne Rang-Regeln.
static func rank(p: Profile) -> Dictionary:
	if has("account_level", "progress"):
		return script_of("account_level").call("progress", p)
	return {}
