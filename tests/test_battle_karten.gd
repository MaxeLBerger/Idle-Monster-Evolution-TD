extends TestCase
## Jede Karte muss bespielbar sein.


func test_es_gibt_drei_karten() -> void:
	ok(MapData.ids().size() >= 3, "Anzahl")
	eq(MapData.new().id, MapData.DEFAULT_ID, "ohne Angabe die Quellwiese")
	eq(MapData.new("gibt_es_nicht").id, MapData.DEFAULT_ID, "Unbekanntes wird Quellwiese")
	ok(MapData.is_unlocked("quellwiese", 0) and not MapData.is_unlocked("mondhain", 5), "Freischaltung")


func test_wege_sind_achsparallel_und_im_feld() -> void:
	for id: String in MapData.ids():
		var map := MapData.new(id)
		for i in map.waypoints.size():
			var p := map.waypoints[i]
			ok(map.bounds.grow(0.01).has_point(p), "%s Wegpunkt %d im Feld" % [id, i])
			if i > 0:
				var q := map.waypoints[i - 1]
				ok(is_equal_approx(p.x, q.x) or is_equal_approx(p.y, q.y), "%s Abschnitt %d gerade" % [id, i])


func test_bauplaetze_liegen_neben_dem_weg() -> void:
	for id: String in MapData.ids():
		var map := MapData.new(id)
		ok(map.slots.size() >= 9, id + " genug Plätze")
		for i in map.slots.size():
			var slot := map.slots[i]
			ok(map.bounds.has_point(slot), "%s Platz %d im Feld" % [id, i])
			var nearest := INF
			for k in range(1, map.waypoints.size()):
				nearest = minf(nearest, Geometry2D.get_closest_point_to_segment(slot, map.waypoints[k - 1], map.waypoints[k]).distance_to(slot))
			ok(nearest >= MapData.PATH_WIDTH * 0.5 + MapData.SLOT_RADIUS - 0.01, "%s Platz %d frei vom Weg (%.2f)" % [id, i, nearest])
			ok(map.coverage(i, 2.9) > 1.0, "%s Platz %d erreicht den Weg" % [id, i])
			for k in range(i + 1, map.slots.size()):
				ok(slot.distance_to(map.slots[k]) >= 2.4, "%s Plätze %d und %d getrennt" % [id, i, k])
