extends TestCase
## Jede Karte muss bespielbar sein.


func test_es_gibt_drei_karten() -> void:
	ok(MapData.ids().size() >= 3, "Anzahl")
	eq(MapData.new().id, MapData.DEFAULT_ID, "ohne Angabe die Quellwiese")
	eq(MapData.new("gibt_es_nicht").id, MapData.DEFAULT_ID, "Unbekanntes wird Quellwiese")
	ok(MapData.is_unlocked("quellwiese", 0) and not MapData.is_unlocked("mondhain", 5), "Freischaltung")


func test_wege_sind_durchgehend_und_im_feld() -> void:
	for id: String in MapData.ids():
		var map := MapData.new(id)
		for index in map.path_count():
			var line := map.path_points(index)
			eq(line[-1], map.waypoints[-1], id + " gemeinsame Quelle")
			for i in line.size():
				ok(map.bounds.grow(0.01).has_point(line[i]), id + " Weg im Feld")
				if i > 0:
					ok(line[i].distance_to(line[i - 1]) > 0.001, id + " Abschnitt mit Länge")
			for k in 401:
				var p := map.position_at(map.length(index) * k / 400.0, index)
				ok(ValleyLayout.polyline_distance(line, p) < 0.001, id + " Bewegung folgt der Vorschau")


func test_bauplaetze_liegen_neben_dem_weg() -> void:
	for id: String in MapData.ids():
		var map := MapData.new(id)
		ok(map.slots.size() >= 9, id + " genug Plätze")
		for i in map.slots.size():
			var slot := map.slots[i]
			ok(map.bounds.has_point(slot), id + " Platz im Feld")
			var reach := 0.0
			for j in map.path_count():
				var nearest := ValleyLayout.polyline_distance(map.path_points(j), slot)
				ok(nearest >= MapData.PATH_WIDTH * 0.5 + MapData.SLOT_RADIUS - 0.01, "%s Platz %d frei vom Weg %d (%.2f)" % [id, i, j, nearest])
				reach = maxf(reach, map.path_coverage(i, 2.9, j))
			ok(reach > 1.0, "%s Platz %d erreicht einen Weg" % [id, i])
			for k in range(i + 1, map.slots.size()):
				ok(slot.distance_to(map.slots[k]) >= 2.4, "%s Plätze %d und %d getrennt" % [id, i, k])
