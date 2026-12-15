class_name Profile
extends RefCounted
## Dauerhafter Spielerstand. Reine Daten plus Laden und Speichern.
## Neue Felder immer mit Vorgabewert, damit alte Stände ladbar bleiben (siehe SaveMigration).

const VERSION := 3
const DEFAULT_PATH := "user://spielstand.json"
const TEAM_SIZE := 5
const START_MONSTERS: Array[String] = ["moosling", "glutfunk", "troepfling"]

var gold: int = 150
var essence: int = 0
var crystals: int = 100
var best_wave: int = 0
var last_collect: int = 0
## Höchster je gesehener Zeitpunkt (Schutz gegen Zurückstellen der Uhr, siehe GameClock).
var last_seen: int = 0
var summons_since_rare: int = 0
var summons_since_legendary: int = 0
## Optionales Wunschmonster an der Quelle (erhöht die Chance innerhalb seiner Seltenheit).
var summon_focus: String = ""
var account_xp: int = 0
## id -> {"level": int, "stage": int, "shards": int}
var monsters: Dictionary = {
	"moosling": {"level": 1, "stage": 1, "shards": 0},
	"glutfunk": {"level": 1, "stage": 1, "shards": 0},
	"troepfling": {"level": 1, "stage": 1, "shards": 0},
}
var team: Array = ["moosling", "glutfunk", "troepfling"]
## Forschung: id -> Stufe (siehe Research).
var buildings: Dictionary = {}
## Zähler über die ganze Spielzeit, id -> int (Aufgaben und Erfolge lesen sie).
var stats: Dictionary = {}
## Tagesaufgaben, siehe Quests.
var daily: Dictionary = {}
## Fortlaufende Aufgaben: id -> abgeholte Ränge
var quest_tiers: Dictionary = {}
## Erfolge: id -> abgeholte Ränge
var achievements: Dictionary = {}
## Führung, siehe TutorialGuide: {"seen": Array, "done": bool}
var tutorial: Dictionary = {"seen": [], "done": false}
## Bruchteile aus der Truhe, damit häufiges Leeren nichts verschluckt.
var idle_carry: Dictionary = {}
## Laufendes Wochenereignis, siehe Events.
var event: Dictionary = {}
## Kampagnen-Sterne je Karte (id -> 1..3), Bestwelle je Karte, Mondlicht-Prüfungen und Akt-Truhen.
var map_stars: Dictionary = {}
var map_best_wave: Dictionary = {}
var map_moonlight: Dictionary = {}
var act_chests: Dictionary = {}
var relics: Array = []
var active_relic: String = ""
var seen_enemies: Array = []
var hub_biome: String = ""

## Schlüssel und Monster, die dieser Stand kennt, das Spiel aber nicht: werden mitgeschrieben.
var _unknown: Dictionary = {}
var _unknown_monsters: Dictionary = {}


func battle_team() -> Dictionary:
	var out: Dictionary = {}
	for id: String in team:
		if monsters.has(id):
			out[id] = monsters[id]
	return out


func stat(key: String) -> int:
	return int(stats.get(key, 0))


func count(key: String, amount: int = 1) -> void:
	if amount > 0:
		stats[key] = stat(key) + amount


func to_dict() -> Dictionary:
	var out: Dictionary = _unknown.duplicate(true)
	var all_monsters: Dictionary = _unknown_monsters.duplicate(true)
	all_monsters.merge(monsters.duplicate(true), true)
	out.merge({
		"version": VERSION, "gold": gold, "essence": essence, "crystals": crystals,
		"best_wave": best_wave, "last_collect": last_collect, "last_seen": last_seen,
		"summons_since_rare": summons_since_rare, "summons_since_legendary": summons_since_legendary,
		"summon_focus": summon_focus,
		"account_xp": account_xp, "monsters": all_monsters, "team": team.duplicate(),
		"buildings": buildings.duplicate(), "stats": stats.duplicate(), "daily": daily.duplicate(true),
		"quest_tiers": quest_tiers.duplicate(), "achievements": achievements.duplicate(),
		"tutorial": tutorial.duplicate(true), "idle_carry": idle_carry.duplicate(),
		"event": event.duplicate(true), "map_stars": map_stars.duplicate(),
		"map_best_wave": map_best_wave.duplicate(), "map_moonlight": map_moonlight.duplicate(),
		"act_chests": act_chests.duplicate(), "relics": relics.duplicate(),
		"active_relic": active_relic, "seen_enemies": seen_enemies.duplicate(),
		"hub_biome": hub_biome,
	}, true)
	return out


## Liest einen Stand beliebiger Version. Fehlende oder kaputte Werte behalten die Vorgabe.
func from_dict(raw: Dictionary) -> void:
	var data := SaveMigration.migrate(raw)
	gold = maxi(_int(data.get("gold"), gold), 0)
	essence = maxi(_int(data.get("essence"), essence), 0)
	crystals = maxi(_int(data.get("crystals"), crystals), 0)
	best_wave = maxi(_int(data.get("best_wave"), best_wave), 0)
	last_collect = maxi(_int(data.get("last_collect"), last_collect), 0)
	last_seen = maxi(_int(data.get("last_seen"), last_seen), 0)
	summons_since_rare = maxi(_int(data.get("summons_since_rare"), summons_since_rare), 0)
	summons_since_legendary = maxi(_int(data.get("summons_since_legendary"), summons_since_legendary), 0)
	var focus_raw: Variant = data.get("summon_focus", "")
	summon_focus = String(focus_raw) if focus_raw is String and MonsterCatalog.ALL.has(focus_raw) else ""
	account_xp = maxi(_int(data.get("account_xp"), account_xp), 0)
	_read_monsters(_dict(data.get("monsters")))
	_read_team(data.get("team"))
	buildings = _int_dict(data.get("buildings"))
	stats = _int_dict(data.get("stats"))
	quest_tiers = _int_dict(data.get("quest_tiers"))
	achievements = _int_dict(data.get("achievements"))
	daily = _dict(data.get("daily")).duplicate(true)
	event = Events.sanitize(data.get("event"))
	map_stars = _int_dict(data.get("map_stars"))
	map_best_wave = _int_dict(data.get("map_best_wave"))
	map_moonlight = _bool_dict(data.get("map_moonlight"))
	act_chests = _bool_dict(data.get("act_chests"))
	relics = _string_list(data.get("relics"), RelicCatalog.ALL)
	var relic_raw: Variant = data.get("active_relic", "")
	active_relic = String(relic_raw) if relic_raw is String and relics.has(relic_raw) else ""
	seen_enemies = _string_list(data.get("seen_enemies"), EnemyCatalog.ALL)
	var biome_raw: Variant = data.get("hub_biome", "")
	hub_biome = String(biome_raw) if biome_raw is String and (biome_raw.is_empty() or MapData.MAPS.has(biome_raw)) else ""
	var t := _dict(data.get("tutorial"))
	var seen: Variant = t.get("seen")
	tutorial = {"seen": (seen as Array).duplicate() if seen is Array else [], "done": t.get("done") == true}
	idle_carry = {}
	var carry := _dict(data.get("idle_carry"))
	for key: Variant in carry:
		if carry[key] is float or carry[key] is int:
			idle_carry[str(key)] = clampf(float(carry[key]), 0.0, 1.0)
	_unknown = {}
	var known := Profile.new().to_dict()
	for key: Variant in data:
		if not known.has(key):
			_unknown[key] = data[key]


func _read_monsters(saved: Dictionary) -> void:
	_unknown_monsters = {}
	for id: Variant in saved:
		if not MonsterCatalog.ALL.has(id):
			_unknown_monsters[id] = saved[id]
			continue
		var m := _dict(saved[id])
		monsters[str(id)] = {
			"level": clampi(_int(m.get("level"), 1), 1, Progression.MAX_LEVEL),
			"stage": clampi(_int(m.get("stage"), 1), 1, MonsterCatalog.MAX_STAGE),
			"shards": maxi(_int(m.get("shards"), 0), 0),
		}


func _read_team(saved: Variant) -> void:
	if not saved is Array:
		return
	var out: Array = []
	for id: Variant in saved:
		if id is String and monsters.has(id) and not out.has(id) and out.size() < TEAM_SIZE:
			out.append(id)
	if not out.is_empty():
		team = out


## Sichert vorher den letzten guten Stand als .bak.
func save(path: String = DEFAULT_PATH) -> bool:
	return SaveStore.write_json(path, to_dict())


static func load_from(path: String = DEFAULT_PATH) -> Profile:
	var p := Profile.new()
	var data := SaveStore.read_json(path)
	if not data.is_empty():
		# Stand aus einer neueren Spielversion: Original aufheben, bevor wir darüber schreiben.
		var version := _int(data.get("version"), 1)
		if version > VERSION and not FileAccess.file_exists(path + ".v%d" % version):
			DirAccess.copy_absolute(path, path + ".v%d" % version)
		p.from_dict(data)
	return p


static func _int(value: Variant, fallback: int) -> int:
	return int(value) if value is int or value is float else fallback


static func _dict(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}


static func _int_dict(value: Variant) -> Dictionary:
	var out: Dictionary = {}
	var source := _dict(value)
	for key: Variant in source:
		if source[key] is int or source[key] is float:
			out[str(key)] = int(source[key])
	return out


static func _bool_dict(value: Variant) -> Dictionary:
	var out: Dictionary = {}
	var source := _dict(value)
	for key: Variant in source:
		if source[key] is bool and bool(source[key]):
			out[str(key)] = true
	return out


static func _string_list(value: Variant, valid: Dictionary) -> Array:
	var out: Array = []
	if not value is Array:
		return out
	for entry: Variant in value:
		if entry is String and valid.has(entry) and not out.has(entry):
			out.append(entry)
	return out
