extends TestCase
## Kamera: Bildausschnitt für jedes Seitenverhältnis, Schwenk und Zoom, Tipps bleiben unangetastet.

const Karten := preload("res://tests/test_welt_plan.gd")


func _rig() -> CameraRig:
	var rig := CameraRig.new()
	rig.setup(MapData.new().bounds)
	rig._zoom_now = 1.0
	rig._apply()
	return rig


func test_alles_im_bild_von_tablet_bis_breitbild() -> void:
	for map: MapData in Karten.karten():
		var view := ValleyView.new()
		view.layout = ValleyLayout.new(map)
		var landmarks := view.landmarks()
		view.free()
		for aspect: float in [4.0 / 3.0, 16.0 / 9.0, 19.5 / 9.0, 20.0 / 9.0]:
			var framing := CameraRig.fit(map.bounds, aspect, landmarks)
			var at := CameraRig.view_transform(framing["focus"], framing["distance"], CameraRig.PITCH)
			var points: Array[Vector3] = []
			for p in map.waypoints:
				points.append(Vector3(p.x, 0, p.y))
			for p in map.slots:
				points.append(Vector3(p.x, 0, p.y))
				points.append(Vector3(p.x, 1.7, p.y))
			points.append_array(Array(landmarks))
			var outside := 0
			for point in points:
				var screen := CameraRig.to_screen(at, point, aspect)
				if absf(screen.x) > 1.0 or screen.y > 0.85 or screen.y < CameraRig.SAFE_BOTTOM - 0.01:
					outside += 1
			eq(outside, 0, "%s bei %.2f: Punkte außerhalb" % [map.id, aspect])


func test_zoom_haelt_den_punkt_unter_dem_zeiger() -> void:
	var rig := _rig()
	var screen := Vector2(900, 480)
	var before := rig._ground_of(screen, rig._zoom, rig._pan)
	rig.zoom_at(screen, 0.8)
	var after := rig._ground_of(screen, rig._zoom, rig._pan)
	ok(before.distance_to(after) < 0.05, "Bodenpunkt wandert um %.3f m" % before.distance_to(after))
	rig.free()


func test_zoom_und_schwenk_haben_grenzen() -> void:
	var rig := _rig()
	for i in 40:
		rig.zoom_at(Vector2(800, 450), 0.8)
	eq(rig.zoom_level(), CameraRig.ZOOM_MIN, "ganz nah")
	for i in 40:
		rig.drag(Vector2(100, 450), Vector2(1500, 450))
	ok(absf(rig.pan_offset().x) <= 28.0 * 0.5 + 1.5, "Schwenk bleibt im Tal: %s" % rig.pan_offset())
	for i in 40:
		rig.zoom_at(Vector2(800, 450), 1.3)
	eq(rig.zoom_level(), CameraRig.ZOOM_MAX, "ganz weit")
	ok(absf(rig.pan_offset().x) <= 1.5 + 0.001 and absf(rig.pan_offset().y) <= 1.2 + 0.001, "weit draußen steht das Bild fast")
	rig.free()


func test_weit_draussen_blickt_die_kamera_flacher() -> void:
	ok(CameraRig.pitch_for(CameraRig.ZOOM_MAX) > CameraRig.pitch_for(1.0), "flacher für Himmel und Berge")
	ok(CameraRig.pitch_for(CameraRig.ZOOM_MIN) < CameraRig.pitch_for(1.0), "steiler aus der Nähe")


func test_tippen_schwenkt_nicht_ziehen_schon() -> void:
	var rig := _rig()
	rig._unhandled_input(_click(Vector2(800, 700), true))
	rig._unhandled_input(_move(Vector2(805, 703)))
	rig._unhandled_input(_click(Vector2(805, 703), false))
	eq(rig.pan_offset(), Vector2.ZERO, "Zittern beim Tippen")
	rig._unhandled_input(_click(Vector2(800, 700), true))
	rig._unhandled_input(_move(Vector2(900, 700)))
	rig._unhandled_input(_click(Vector2(900, 700), false))
	ok(rig.pan_offset().x < -0.2, "Ziehen nach rechts schiebt den Boden mit: %s" % rig.pan_offset())
	rig.free()


func test_zwei_finger_zoomen() -> void:
	var rig := _rig()
	rig._unhandled_input(_touch(0, Vector2(700, 450), true))
	rig._unhandled_input(_touch(1, Vector2(900, 450), true))
	for step in range(1, 5):
		rig._unhandled_input(_swipe(0, Vector2(700 - step * 30, 450)))
		rig._unhandled_input(_swipe(1, Vector2(900 + step * 30, 450)))
	ok(rig.zoom_level() < 0.75, "auseinander holt näher: %.2f" % rig.zoom_level())
	rig._unhandled_input(_touch(0, Vector2(580, 450), false))
	rig._unhandled_input(_touch(1, Vector2(1020, 450), false))
	var pan := rig.pan_offset()
	rig._unhandled_input(_move(Vector2(100, 100)))
	eq(rig.pan_offset(), pan, "nach dem Zoomen springt nichts")
	rig.free()


func _click(at: Vector2, pressed: bool) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = at
	event.pressed = pressed
	return event


func _move(at: Vector2) -> InputEventMouseMotion:
	var event := InputEventMouseMotion.new()
	event.position = at
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	return event


func _touch(index: int, at: Vector2, pressed: bool) -> InputEventScreenTouch:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = at
	event.pressed = pressed
	return event


func _swipe(index: int, at: Vector2) -> InputEventScreenDrag:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = at
	return event
