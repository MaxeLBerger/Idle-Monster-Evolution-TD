class_name Profile
extends RefCounted
## Dauerhafter Spielerstand. Reine Daten plus Laden und Speichern.

const VERSION := 1
const DEFAULT_PATH := "user://spielstand.json"
const TEAM_SIZE := 5

var gold: int = 150
var essence: int = 0
var crystals: int = 100
var best_wave: int = 0
var last_collect: int = 0
var summons_since_rare: int = 0
## id -> {"level": int, "stage": int, "shards": int}
var monsters: Dictionary = {
	"moosling": {"level": 1, "stage": 1, "shards": 0},
	"glutfunk": {"level": 1, "stage": 1, "shards": 0},
	"troepfling": {"level": 1, "stage": 1, "shards": 0},
}
var team: Array = ["moosling", "glutfunk", "troepfling"]
## id -> Stufe
var buildings: Dictionary = {}


func battle_team() -> Dictionary:
	var out: Dictionary = {}
	for id: String in team:
		if monsters.has(id):
			out[id] = monsters[id]
	return out


func to_dict() -> Dictionary:
	return {
		"version": VERSION, "gold": gold, "essence": essence, "crystals": crystals,
		"best_wave": best_wave, "last_collect": last_collect, "summons_since_rare": summons_since_rare,
		"monsters": monsters.duplicate(true), "team": team.duplicate(), "buildings": buildings.duplicate(),
	}


func from_dict(data: Dictionary) -> void:
	gold = int(data.get("gold", gold))
	essence = int(data.get("essence", essence))
	crystals = int(data.get("crystals", crystals))
	best_wave = int(data.get("best_wave", best_wave))
	last_collect = int(data.get("last_collect", last_collect))
	summons_since_rare = int(data.get("summons_since_rare", summons_since_rare))
	var saved: Dictionary = data.get("monsters", {})
	for id: String in saved:
		if MonsterCatalog.ALL.has(id):
			var m: Dictionary = saved[id]
			monsters[id] = {"level": int(m.get("level", 1)), "stage": int(m.get("stage", 1)), "shards": int(m.get("shards", 0))}
	team = (data.get("team", team) as Array).filter(func(id: String) -> bool: return monsters.has(id)).slice(0, TEAM_SIZE)
	buildings = {}
	var b: Dictionary = data.get("buildings", {})
	for id: String in b:
		buildings[id] = int(b[id])


func save(path: String = DEFAULT_PATH) -> bool:
	var file := FileAccess.open(path + ".neu", FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(to_dict(), "\t"))
	file.close()
	return DirAccess.rename_absolute(path + ".neu", path) == OK


static func load_from(path: String = DEFAULT_PATH) -> Profile:
	var p := Profile.new()
	if FileAccess.file_exists(path):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if data is Dictionary:
			p.from_dict(data)
		else:
			DirAccess.copy_absolute(path, path + ".defekt")
	return p
