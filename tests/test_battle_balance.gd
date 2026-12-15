extends TestCase
## Die Zusagen zur Schwierigkeit, mit der Strategie aus tools/balance (volle Zahlen: tools/balance/run.ps1).

const Strategy := preload("res://tools/balance/strategy.gd")


func _play(map_id: String, stage: int, level: int, style: int, max_wave: int, ids: Array[String] = []) -> Dictionary:
	var roster: Array[String] = ids if not ids.is_empty() else (["moosling", "glutfunk", "troepfling"] as Array[String])
	var team: Dictionary = {}
	for id: String in roster:
		team[id] = {"stage": stage, "level": level}
	return Strategy.play(BattleSim.new(MapData.new(map_id), team), style, max_wave)


func test_startteam_schafft_zehn_wellen_auf_jeder_karte() -> void:
	# Auf der Quellwiese reicht das Startteam (Stufe 1, Level 1); spätere Orte prüfen realistische Teams.
	var starter: Array[String] = ["moosling", "glutfunk", "troepfling"]
	var mid: Array[String] = ["moosling", "glutfunk", "troepfling", "zirpel", "leuchtling"]
	var late: Array[String] = ["rankling", "zunderling", "frostling", "glimmer", "falkling"]
	for map_id: String in MapData.ids():
		var map := MapData.new(map_id)
		var stage := 1
		var level := 1
		var roster := starter
		if map_id == "quellwiese":
			stage = 1
			level = 1
		elif map.act == 1:
			stage = 1
			level = 8
		elif map.act == 2:
			stage = 2
			level = 14
			roster = mid
		elif map.act == 3:
			stage = 2
			level = 24
			roster = mid
		elif map.act == 4:
			stage = 3
			level = 32
			roster = late
		else:
			stage = 3
			level = 45
			roster = late
		var target := map.campaign_waves
		var r := _play(map_id, stage, level, Strategy.Style.SENSIBLE, target, roster)
		eq(r["cleared"], target, map_id + " besiegte Wellen")
		ok(not r["lost"] and int(r["lives"]) >= 3, "%s geschafft: %d Leben" % [map_id, r["lives"]])
		if map_id == MapData.DEFAULT_ID:
			ok(int(r["lives"]) < BattleSim.START_LIVES, "%s nicht geschenkt" % map_id)


func test_ohne_aufstellen_geht_es_nicht() -> void:
	var r := _play("quellwiese", 1, 1, Strategy.Style.NOTHING, 10)
	ok(r["lost"] and int(r["cleared"]) <= 3, "besiegt %d" % r["cleared"])


func test_fortschritt_macht_spuerbar_staerker() -> void:
	var weak := _play("quellwiese", 1, 1, Strategy.Style.SENSIBLE, 22)
	var strong := _play("quellwiese", 2, 10, Strategy.Style.SENSIBLE, 22)
	ok(int(strong["cleared"]) >= int(weak["cleared"]) + 8, "Stufe 2 Level 10: %d statt %d Wellen" % [strong["cleared"], weak["cleared"]])
