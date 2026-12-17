extends TestCase
## Der Talplan: für jede Karte bleiben Weg und Bauplätze frei und eben.


## Alle Karten des Spiels und zwei Proben mit ganz anderem Wegverlauf.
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
	var out: Array[MapData] = [wiese, pfad, steig]
	for id: String in MapData.ids():
		if id != wiese.id:
			out.append(MapData.new(id))
	return out


func test_gegner_bleiben_auf_dem_sichtbaren_weg() -> void:
	for map in karten():
		var layout := ValleyLayout.new(map)
		var worst := 0.0
		for arm in map.path_count():
			for i in 401:
				var p := map.position_at(map.length(arm) * i / 400.0, arm)
				worst = maxf(worst, layout.path_distance(p))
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
		ok(layout.spring.distance_to(end) < layout.spring_radius, "%s: Wegende liegt im Quellbecken" % map.id)
		ok(layout.gate.distance_to(start) < 1.0, "%s: Tor steht am Wegbeginn" % map.id)
		for slot in map.slots:
			ok(layout.spring.distance_to(slot) > layout.spring_radius + MapData.SLOT_RADIUS, "%s: Quelle auf Bauplatz" % map.id)


func test_quellwiese_hat_zulauf_und_abfluss() -> void:
	var layout := ValleyLayout.new(MapData.new())
	ok(layout.stream_in.size() > 2, "Bach vom Wasserfall zur Quelle")
	ok(layout.stream_out.size() > 2, "Abfluss aus dem Tal")
	ok(layout.cliff_height() > 3.0, "Felswand hinter dem Wasserfall")


func test_jede_karte_hat_ihre_eigene_stimmung() -> void:
	eq(ValleyTheme.of("quellwiese").kind, ValleyTheme.Kind.MEADOW)
	eq(ValleyTheme.of("wasserfallklamm").kind, ValleyTheme.Kind.GORGE)
	eq(ValleyTheme.of("mondhain").kind, ValleyTheme.Kind.MOONGROVE)
	eq(ValleyTheme.of("unbekannt").kind, ValleyTheme.Kind.MEADOW, "neue Karten beginnen mit der Wiese")


func test_klamm_hat_hohe_waende_und_mehrere_faelle() -> void:
	var wiese := ValleyLayout.new(MapData.new())
	var klamm := ValleyLayout.new(MapData.new("wasserfallklamm"))
	eq(klamm.side_falls.size(), 2, "zwei Nebenfälle neben dem großen")
	ok(wiese.side_falls.is_empty(), "die Wiese hat nur einen Fall")
	for edge: float in [klamm.field.position.x - 4.0, klamm.field.end.x + 4.0]:
		var sum := 0.0
		for i in 9:
			sum += klamm.height(edge, klamm.field.position.y + i)
		# Im Osten schneidet der Bach eine Rinne in die Wand.
		ok(sum / 9.0 > 3.0, "Felswand bei x = %.0f: im Mittel %.1f m" % [edge, sum / 9.0])


func test_quelle_mitten_im_feld_wird_kleiner() -> void:
	eq(ValleyLayout.new(MapData.new()).spring_radius, ValleyLayout.SPRING_RADIUS, "am Wegende draußen volle Größe")
	var hain := ValleyLayout.new(MapData.new("mondhain"))
	ok(hain.map.bounds.has_point(hain.spring), "die Quelle liegt im Feld")
	ok(hain.spring_radius < ValleyLayout.SPRING_RADIUS, "und lässt den Bauplätzen Luft")
	# Halbe Steinbreite des Beckens und Steinkranz des Bauplatzes.
	ok(hain.slot_distance(hain.spring) >= hain.spring_radius + 0.25 + MapData.SLOT_RADIUS + 0.2, "Becken und Steinkreise berühren sich nicht")


func test_hohes_steht_nicht_vor_dem_feld() -> void:
	var layout := ValleyLayout.new(MapData.new())
	var bounds := layout.map.bounds
	ok(layout.hides_field(Vector2(0, bounds.end.y + 2.0), 4.0, 1.0), "hoher Baum direkt südlich verdeckt")
	ok(not layout.hides_field(Vector2(0, bounds.end.y + 8.0), 3.0, 1.0), "weit südlich verdeckt nichts")
	ok(not layout.hides_field(Vector2(0, bounds.position.y - 3.0), 4.0, 1.0), "hinter dem Feld verdeckt nichts")
