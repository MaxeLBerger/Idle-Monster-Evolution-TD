extends TestCase
## Die Zusagen zur Schwierigkeit, mit der Strategie aus tools/balance (volle Zahlen: tools/balance/run.ps1).

const Strategy := preload("res://tools/balance/strategy.gd")


func _play(map_id: String, stage: int, level: int, style: int, max_wave: int) -> Dictionary:
	var team: Dictionary = {}
	for id: String in ["moosling", "glutfunk", "troepfling"]:
		team[id] = {"stage": stage, "level": level}
	return Strategy.play(BattleSim.new(MapData.new(map_id), team), style, max_wave)


func test_startteam_schafft_zehn_wellen_auf_jeder_karte() -> void:
	for map_id: String in MapData.ids():
		var r := _play(map_id, 1, 1, Strategy.Style.SENSIBLE, 10)
		eq(r["cleared"], 10, map_id + " besiegte Wellen")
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
