class_name CameraRig
extends Node3D
## Schräge Kamera über dem Tal. Rahmt das Feld bei jedem Seitenverhältnis, schwenkt und zoomt
## mit Maus (Rad, Ziehen) und zwei Fingern. Tipps bleiben unangetastet: keine Eingabe wird verbraucht.

const FOV := 38.0
const PITCH := -41.0
## Ganz nah blickt die Kamera steiler, ganz weit flacher (dann kommen Berge und Himmel).
const PITCH_NEAR := -47.0
const PITCH_FAR := -33.0
const ZOOM_MIN := 0.5
const ZOOM_MAX := 1.3
## Sichtbarer Anteil, in den das Feld passen muss (-1..1). Oben bleibt Himmel, unten Platz für Knöpfe.
const SAFE_X := 0.97
const SAFE_TOP := 0.66
const SAFE_BOTTOM := -0.76
## Saum um das Spielfeld, damit Tor und Quelle mit im Bild sind.
const MARGIN := Vector2(2.7, 0.2)
const DRAG_START := 12.0

var camera: Camera3D

var _bounds: Rect2
var _landmarks: PackedVector3Array
var _aspect: float = 16.0 / 9.0
var _fit_distance: float = 30.0
var _fit_focus: Vector2
var _zoom: float = 1.0
var _zoom_now: float = 1.07
var _pan: Vector2
var _pan_now: Vector2
var _held: bool = false
var _dragging: bool = false
var _press: Vector2
var _last: Vector2
var _touches: Dictionary = {}


## landmarks: weitere Punkte, die sichtbar sein sollen. Ohne Angabe liefert sie das Tal nebenan.
func setup(bounds: Rect2, landmarks: PackedVector3Array = PackedVector3Array()) -> void:
	_bounds = bounds
	_landmarks = landmarks
	if _landmarks.is_empty() and get_parent() != null:
		for sibling in get_parent().get_children():
			if sibling is ValleyView:
				_landmarks = (sibling as ValleyView).landmarks()
	camera = Camera3D.new()
	camera.fov = FOV
	camera.near = 0.5
	camera.far = 320.0
	add_child(camera)
	if is_inside_tree():
		get_viewport().size_changed.connect(_frame)
	_frame()
	if is_inside_tree():
		camera.make_current()


## Punkt auf der Spielebene unter der Bildschirmposition, als Vector2 wie in MapData.
func ground_point(screen: Vector2) -> Vector2:
	var from := camera.project_ray_origin(screen)
	var dir := camera.project_ray_normal(screen)
	if dir.y >= -0.001:
		return Vector2.INF
	var t := -from.y / dir.y
	return Vector2(from.x + dir.x * t, from.z + dir.z * t)


## factor < 1 holt näher heran. Der Bodenpunkt unter screen bleibt an seiner Stelle.
func zoom_at(screen: Vector2, factor: float) -> void:
	var before := _ground_of(screen, _zoom, _pan)
	_zoom = clampf(_zoom * factor, ZOOM_MIN, ZOOM_MAX)
	var after := _ground_of(screen, _zoom, _pan)
	if before != Vector2.INF and after != Vector2.INF:
		_pan += before - after
	_pan = _clamp_pan(_pan, _zoom)


## Schiebt den Boden mit dem Finger oder der Maus mit.
func drag(from: Vector2, to: Vector2) -> void:
	var a := _ground_of(from, _zoom_now, _pan_now)
	var b := _ground_of(to, _zoom_now, _pan_now)
	if a == Vector2.INF or b == Vector2.INF:
		return
	_pan = _clamp_pan(_pan + a - b, _zoom)
	_pan_now = _pan
	_apply()


func zoom_level() -> float:
	return _zoom


func pan_offset() -> Vector2:
	return _pan


## Abstand und Blickpunkt, mit denen das Feld samt Saum in den sicheren Bereich passt.
static func fit(bounds: Rect2, aspect: float, landmarks: PackedVector3Array = PackedVector3Array()) -> Dictionary:
	var box := bounds.grow_individual(MARGIN.x, MARGIN.y, MARGIN.x, MARGIN.y)
	var points := PackedVector3Array()
	for x: float in [box.position.x, box.end.x]:
		for z: float in [box.position.y, box.end.y]:
			points.append(Vector3(x, 0.0, z))
	points.append_array(landmarks)
	var focus := box.get_center()
	var near := 5.0
	var far := 300.0
	for i in 40:
		var distance := (near + far) * 0.5
		# Blickpunkt so nachführen, dass das Feld senkrecht mittig im sicheren Bereich liegt.
		for k in 4:
			var span := _span(points, view_transform(focus, distance, PITCH), aspect)
			var off := (span.position.y + span.end.y) * 0.5 - (SAFE_TOP + SAFE_BOTTOM) * 0.5
			focus.y -= off * distance * tan(deg_to_rad(FOV * 0.5)) / sin(deg_to_rad(-PITCH))
		var now := _span(points, view_transform(focus, distance, PITCH), aspect)
		if now.position.x >= -SAFE_X and now.end.x <= SAFE_X and now.position.y >= SAFE_BOTTOM - 0.001 and now.end.y <= SAFE_TOP + 0.001:
			far = distance
		else:
			near = distance
	return {"distance": far, "focus": focus}


static func view_transform(focus: Vector2, distance: float, pitch: float) -> Transform3D:
	var tilt := deg_to_rad(pitch)
	var origin := Vector3(focus.x, 0.0, focus.y) + Vector3(0, -sin(tilt), cos(tilt)) * distance
	return Transform3D(Basis(Vector3.RIGHT, tilt), origin)


static func pitch_for(zoom: float) -> float:
	if zoom < 1.0:
		return lerpf(PITCH_NEAR, PITCH, inverse_lerp(ZOOM_MIN, 1.0, zoom))
	return lerpf(PITCH, PITCH_FAR, inverse_lerp(1.0, ZOOM_MAX, zoom))


## Weltpunkt in Bildkoordinaten von -1 bis 1 (y nach oben).
static func to_screen(at: Transform3D, point: Vector3, aspect: float) -> Vector2:
	var local := at.affine_inverse() * point
	var depth := maxf(-local.z, 0.01)
	var half := tan(deg_to_rad(FOV * 0.5))
	return Vector2(local.x / depth / (half * aspect), local.y / depth / half)


static func _span(points: PackedVector3Array, at: Transform3D, aspect: float) -> Rect2:
	var span := Rect2(to_screen(at, points[0], aspect), Vector2.ZERO)
	for p in points:
		span = span.expand(to_screen(at, p, aspect))
	return span


func _view_size() -> Vector2:
	return get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(1600, 900)


func _frame() -> void:
	var size := _view_size()
	_aspect = size.x / maxf(size.y, 1.0)
	var framing := fit(_bounds, _aspect, _landmarks)
	_fit_distance = framing["distance"]
	_fit_focus = framing["focus"]
	_pan = _clamp_pan(_pan, _zoom)
	_apply()


func _view(zoom: float, pan: Vector2) -> Transform3D:
	return view_transform(_fit_focus + pan, _fit_distance * zoom, pitch_for(zoom))


func _ground_of(screen: Vector2, zoom: float, pan: Vector2) -> Vector2:
	var size := _view_size()
	var ndc := Vector2(screen.x / size.x * 2.0 - 1.0, 1.0 - screen.y / size.y * 2.0)
	var half := tan(deg_to_rad(FOV * 0.5))
	var at := _view(zoom, pan)
	var dir := at.basis * Vector3(ndc.x * half * _aspect, ndc.y * half, -1.0)
	if dir.y >= -0.001:
		return Vector2.INF
	var t := -at.origin.y / dir.y
	return Vector2(at.origin.x + dir.x * t, at.origin.z + dir.z * t)


## Je näher, desto weiter darf man schwenken; ganz draußen bleibt das Bild fast stehen.
func _clamp_pan(pan: Vector2, zoom: float) -> Vector2:
	var reach := _bounds.size * 0.5 * clampf(1.0 - zoom, 0.0, 1.0) + Vector2(1.5, 1.2)
	return Vector2(clampf(pan.x, -reach.x, reach.x), clampf(pan.y, -reach.y, reach.y))


func _apply() -> void:
	camera.transform = _view(_zoom_now, _pan_now)


func _process(delta: float) -> void:
	if camera == null:
		return
	var ease_t := 1.0 - exp(-delta * 9.0)
	if absf(_zoom - _zoom_now) < 0.0005 and _pan.distance_to(_pan_now) < 0.002:
		return
	_zoom_now = lerpf(_zoom_now, _zoom, ease_t)
	_pan_now = _pan_now.lerp(_pan, ease_t)
	_apply()


func _unhandled_input(event: InputEvent) -> void:
	if camera == null:
		return
	if event is InputEventMouseButton:
		_mouse_button(event)
	elif event is InputEventMouseMotion:
		_mouse_motion(event)
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_touches[touch.index] = touch.position
		else:
			_touches.erase(touch.index)
		if _touches.size() >= 2 or not touch.pressed:
			_held = false
			_dragging = false
	elif event is InputEventScreenDrag:
		_finger(event)
	elif event is InputEventMagnifyGesture:
		var gesture := event as InputEventMagnifyGesture
		zoom_at(gesture.position, 1.0 / maxf(gesture.factor, 0.01))
	elif event is InputEventPanGesture:
		var gesture := event as InputEventPanGesture
		drag(gesture.position, gesture.position - gesture.delta * 12.0)


func _mouse_button(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
		zoom_at(event.position, 0.9)
	elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
		zoom_at(event.position, 1.0 / 0.9)
	elif event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		_held = event.pressed
		_dragging = false
		_press = event.position
		_last = event.position


func _mouse_motion(event: InputEventMouseMotion) -> void:
	if not _held or _touches.size() >= 2:
		return
	if event.button_mask == 0:
		_held = false
		return
	if not _dragging and event.position.distance_to(_press) < DRAG_START:
		return
	_dragging = true
	drag(_last, event.position)
	_last = event.position


## Zwei Finger: Abstand zoomt, die gemeinsame Mitte schwenkt.
func _finger(event: InputEventScreenDrag) -> void:
	if not _touches.has(event.index):
		return
	if _touches.size() < 2:
		_touches[event.index] = event.position
		return
	var other: Vector2 = Vector2.ZERO
	for index: int in _touches:
		if index != event.index:
			other = _touches[index]
			break
	var old: Vector2 = _touches[event.index]
	var old_mid := (old + other) * 0.5
	var new_mid := (event.position + other) * 0.5
	var old_span := old.distance_to(other)
	var new_span: float = event.position.distance_to(other)
	_touches[event.index] = event.position
	drag(old_mid, new_mid)
	if old_span > 20.0 and new_span > 20.0:
		zoom_at(new_mid, old_span / new_span)
