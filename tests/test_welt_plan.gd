extends TestCase
## Der Talplan: für jede Karte bleiben Weg und Bauplätze frei und eben.


## Die Quellwiese und zwei Karten mit ganz anderem Wegverlauf.
static func karten() -> Array[MapData]:
	var wiese := MapData.new()
	var pfad := MapData.new()
	pfad.id = "nebelpfad"
	pfad.waypoints = PackedVector2Array([Vector2(12, -9), Vector2(12, -2), Vector2(2, -2), Vector2(2, 6), Vector2(-8, 6),
			Vector2(-8, -3), Vector2(-13, -3)])
	pfad.slots = PackedVector2Array([Vector2(9, -5), Vector2(6, 1), Vector2(-1, 2), Vector2(-5, 3), Vector2(-4, -1),
			Vector2(8, 4), Vector2(-11, 1), Vector2(5, -5)])
	var steig := MapData.new()
	steig.id = "steig"
	steig.waypoints = PackedVector2Array([Vector2(-14, 6), Vector2(-6, 6), Vector2(-2, -3), Vector2(6, -3), Vector2(10, 2), Vector2(6, 9)])
	steig.slots = PackedVector2Array([Vector2(-9, 2), Vector2(-2, 3), Vector2(2, 0), Vector2(8, -4), Vector2(12, 6), Vector2(-10, 8.6)])
	return [wiese, pfad, steig]


func test_gegner_bleiben_auf_dem_sichtbaren_weg() -> void:
	for map in karten():
		var layout := ValleyLayout.new(map)
		var worst := 0.0
		var length := map.length()
		for i in 401:
			worst = maxf(worst, layout.path_distance(map.position_at(length * i / 400.0)))
		ok(worst <= 0.65, "%s: Spiellinie weicht %.2f m vom Bild ab" % [map.id, worst])


func test_weg_und_bauplaetze_sind_eben() -> void:
	for map in karten():
		var layout := ValleyLayout.new(map)
		var length := map.length()
		var uneven := 0.0
		# Das letzte Stück läuft ins Quellbecken.
		for i in 201:
			var p := map.position_at(length * i / 200.0)
			if p.distance_to(layout.spring) > ValleyLayout.SPRING_RADIUS + 0.6:
				uneven = maxf(uneven, absf(layout.height(p.x, p.y)))
		for slot in map.slots:
			for offset: Vector2 in [Vector2.ZERO, Vector2(0.8, 0), Vector2(-0.8, 0), Vector2(0, 0.8), Vector2(0, -0.8)]:
				uneven = maxf(uneven, absf(layout.height(slot.x + offset.x, slot.y + offset.y)))
		ok(uneven < 0.001, "%s: Unebenheit %.3f" % [map.id, uneven])


func test_wasser_quert_weder_weg_noch_bauplaetze() -> void:
	for map in karten():
		var layout := ValleyLayout.new(map)
		for slot in map.slots:
			ok(layout.water_distance(slot) > MapData.SLOT_RADIUS + ValleyLayout.STREAM_HALF, "%s: Wasser am Bauplatz %s" % [map.id, slot])
		var length := map.length()
		for i in 201:
			var p := map.position_at(length * i / 200.0)
			if p.distance_to(layout.spring) > ValleyLayout.SPRING_RADIUS + 1.6:
				ok(layout.stream_distance(p) > MapData.PATH_WIDTH * 0.5, "%s: Bach auf dem Weg bei %s" % [map.id, p])


func test_quelle_am_ende_tor_am_anfang() -> void:
	for map in karten():
		var layout := ValleyLayout.new(map)
		var start := map.waypoints[0]
		var end := map.waypoints[map.waypoints.size() - 1]
		ok(layout.spring.distance_to(end) < ValleyLayout.SPRING_RADIUS, "%s: Wegende liegt im Quellbecken" % map.id)
		ok(layout.gate.distance_to(start) < 1.0, "%s: Tor steht am Wegbeginn" % map.id)
		for slot in map.slots:
			ok(layout.spring.distance_to(slot) > ValleyLayout.SPRING_RADIUS + MapData.SLOT_RADIUS, "%s: Quelle auf Bauplatz" % map.id)


func test_quellwiese_hat_zulauf_und_abfluss() -> void:
	var layout := ValleyLayout.new(MapData.new())
	ok(layout.stream_in.size() > 2, "Bach vom Wasserfall zur Quelle")
	ok(layout.stream_out.size() > 2, "Abfluss aus dem Tal")
	ok(layout.cliff_height() > 3.0, "Felswand hinter dem Wasserfall")


func test_hohes_steht_nicht_vor_dem_feld() -> void:
	var layout := ValleyLayout.new(MapData.new())
	var bounds := layout.map.bounds
	ok(layout.hides_field(Vector2(0, bounds.end.y + 2.0), 4.0, 1.0), "hoher Baum direkt südlich verdeckt")
	ok(not layout.hides_field(Vector2(0, bounds.end.y + 8.0), 3.0, 1.0), "weit südlich verdeckt nichts")
	ok(not layout.hides_field(Vector2(0, bounds.position.y - 3.0), 4.0, 1.0), "hinter dem Feld verdeckt nichts")
