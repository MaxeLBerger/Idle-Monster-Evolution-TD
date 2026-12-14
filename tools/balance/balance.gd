extends SceneTree
## Headless Balance-Läufer. Aufruf über tools/balance/run.ps1.
## Optional `-- --nur=<Abschnitt>` (start, fortschritt, meta, endlos).

const Strategy := preload("res://tools/balance/strategy.gd")

const STARTERS: Array = ["moosling", "glutfunk", "troepfling"]
const FULL: Array = ["moosling", "glutfunk", "troepfling", "kiesling", "zirpel"]
const SUPPORT: Array = ["glutfunk", "moosling", "zirpel", "kiesling", "pusteling"]
const NEW_ROSTER: Array = ["wolkling", "pilzling", "leuchtling", "perling", "kristalling"]
const LEGENDS: Array = ["flammling", "kristalling", "perling", "leuchtling", "pusteling"]


func _init() -> void:
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nur="):
			only = a.trim_prefix("--nur=")
	if only == "" or only == "start":
		_start()
	if only == "" or only == "fortschritt":
		_progress()
	if only == "" or only == "endlos":
		_endless()
	if only == "" or only == "meta":
		_meta()
	quit(0)


func _team(ids: Array, stage: int, level: int) -> Dictionary:
	var out: Dictionary = {}
	for id: String in ids:
		out[id] = {"stage": stage, "level": level}
	return out


func _play(map_id: String, team: Dictionary, style: int, max_wave: int, bonus: float = 1.0, start_value: int = 0) -> Dictionary:
	var sim := BattleSim.new(MapData.new(map_id), team, bonus)
	sim.modifier_seed = start_value
	return Strategy.play(sim, style, max_wave)


func _start() -> void:
	print("\n== Startteam (Stufe 1, Level 1), Wellen 1-10")
	print("Karte              Spielweise    besiegt  Leben  Kills  Dauer s  Leben nach jeder Welle")
	var names := ["ohne Aufstellen", "ungeschickt", "vernünftig", "vorgezogen"]
	for map_id: String in MapData.ids():
		for style in names.size():
			var r := _play(map_id, _team(STARTERS, 1, 1), style, 10)
			print("%-18s %-15s %5d  %5d  %5d  %6d  %s" % [map_id, names[style], r["cleared"], r["lives"], r["kills"], r["seconds"], r["lives_after"]])


func _progress() -> void:
	print("\n== Fortschritt: höchste besiegte Welle (vernünftiges Spiel, Deckel 60)")
	var cases := [
		["Start: 3x S1 L1", _team(STARTERS, 1, 1), 1.0],
		["3x S1 L5", _team(STARTERS, 1, 5), 1.0],
		["3x S2 L10", _team(STARTERS, 2, 10), 1.0],
		["5x S2 L18", _team(FULL, 2, 18), 1.1],
		["5x S3 L25", _team(FULL, 3, 25), 1.2],
		["5x S3 L40 (Licht)", _team(SUPPORT, 3, 40), 1.25],
	]
	for c: Array in cases:
		var line := "%-20s" % c[0]
		for map_id: String in MapData.ids():
			var r := _play(map_id, c[1], Strategy.Style.SENSIBLE, 60, c[2])
			line += "  %s %2d" % [map_id, r["cleared"]]
		print(line)


func _endless() -> void:
	print("\n== Endlos mit Besonderheiten (5x S3 L25, Quellwiese, fünf Startwerte)")
	for start_value in 5:
		var r := _play("quellwiese", _team(FULL, 3, 25), Strategy.Style.SENSIBLE, 60, 1.2, start_value)
		print("Startwert %d: besiegt %d, Kills %d" % [start_value, r["cleared"], r["kills"]])


## Spielt eine Laufbahn mit den echten Regeln aus Progression: kämpfen, leveln, verwandeln.
func _meta() -> void:
	print("\n== Laufbahn mit Progression (Startteam, Quellwiese, ohne Truhe)")
	var p := Profile.new()
	for run in 20:
		var r := _play("quellwiese", p.battle_team(), Strategy.Style.SENSIBLE, 60)
		Progression.apply_battle(p, r["cleared"], r["gold"])
		_spend(p)
		var levels: Array = []
		for id: String in p.team:
			levels.append("%s S%d L%d" % [id, p.monsters[id]["stage"], p.monsters[id]["level"]])
		print("Kampf %2d: Welle %2d  Gold %5d  Essenz %3d  danach %s" % [run + 1, r["cleared"], r["gold"], p.essence, ", ".join(levels)])


func _spend(p: Profile) -> void:
	var again := true
	while again:
		again = false
		for id: String in p.team:
			if Progression.evolve(p, id):
				again = true
		var cheapest := ""
		for id: String in p.team:
			if cheapest == "" or int(p.monsters[id]["level"]) < int(p.monsters[cheapest]["level"]):
				cheapest = id
		if Progression.level_up(p, cheapest):
			again = true
