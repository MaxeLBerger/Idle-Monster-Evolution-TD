class_name TalPortrait
extends SubViewportContainer
## Porträt einer Figur aus der UnitFactory in einer eigenen kleinen 3D-Welt.
## Lebende Porträts rendern laufend, Karten nur ein Standbild.

signal tapped

const BASE_PITCH := 0.2165503
const MIN_PITCH := -0.24
const MAX_PITCH := 0.68
const YAW_SPEED := 0.012
const PITCH_SPEED := 0.0075

## Höhe in Metern, die das Bild fasst. 0 passt die Kamera an die Figur an.
var reference_height: float = 0.0
## Mit fester Höhe: Figuren stehen auf derselben Linie, damit man Wachstum sieht.
var align_feet: bool = false
var live: bool = false
## Grunddrehung, damit man die Figur leicht von der Seite sieht.
var turn: float = -0.38
## Aktuelle Kameraneigung in Bogenmaß für die 3D-Ansicht.
var pitch: float = BASE_PITCH
## Lässt die Figur beim kurzen Antippen automatisch jubeln.
var tap_celebrates: bool = true
## Ziehen dreht und neigt die Figur in 3D, Antippen lässt sie jubeln.
var interactive: bool = false:
	set(v):
		interactive = v
		if v:
			live = true
		_apply_interactivity()
var figure: UnitFigure

var _viewport: SubViewport
var _camera: Camera3D
var _holder: Node3D
var _focus_center: Vector3 = Vector3.ZERO
var _distance: float = 3.0
var _dragged: float = 0.0
var _pressed: bool = false
var _vel_yaw: float = 0.0
var _vel_pitch: float = 0.0
var _stills: int = 0
var _entrance_tween: Tween


func _init(p_size: Vector2 = Vector2(160, 160), p_live: bool = false) -> void:
	live = p_live
	custom_minimum_size = p_size
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	_viewport.gui_disable_input = true
	_viewport.size = Vector2i(p_size)
	add_child(_viewport)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("d9d2ff")
	env.environment.ambient_light_energy = 0.55
	_viewport.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -32, 0)
	sun.light_color = Color("ffe8bd")
	sun.light_energy = 1.15
	_viewport.add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-18, 140, 0)
	rim.light_color = Color("a9c6ff")
	rim.light_energy = 0.6
	_viewport.add_child(rim)
	_camera = Camera3D.new()
	_camera.fov = 28.0
	_viewport.add_child(_camera)
	_holder = Node3D.new()
	_viewport.add_child(_holder)


func _ready() -> void:
	_apply_interactivity()
	set_process(false)
	_refresh()


func _apply_interactivity() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if interactive else Control.CURSOR_ARROW
	if _viewport != null:
		_refresh()


## Zeigt eine Linie in einer Stufe. silhouette verbirgt Unbekanntes als dunklen Umriss.
func show_monster(id: String, stage: int, silhouette: bool = false) -> void:
	_replace(UnitFactory.monster(id, stage) if MonsterCatalog.ALL.has(id) else null, silhouette)


func show_enemy(id: String, silhouette: bool = false) -> void:
	_replace(UnitFactory.enemy(id) if EnemyCatalog.ALL.has(id) else null, silhouette)


func celebrate() -> void:
	if figure != null:
		figure.celebrate()


## Lässt die 3D-Figur beim Enthüllen aus der Quelle auftauchen und jubeln.
func play_entrance(delay: float = 0.0) -> void:
	if figure == null:
		return
	if not is_inside_tree() or TalSettings.calm():
		figure.celebrate()
		return
	_stop_entrance()
	var target_yaw := turn
	figure.rotation.y = target_yaw - 0.72
	pitch = clampf(BASE_PITCH - 0.12, MIN_PITCH, MAX_PITCH)
	_apply_camera()
	if delay <= 0.001:
		_trigger_greeting()
	else:
		figure.scale = Vector3.ONE * 0.01
	_entrance_tween = create_tween()
	if delay > 0.001:
		_entrance_tween.tween_interval(delay)
		_entrance_tween.tween_callback(_trigger_greeting)
	_entrance_tween.tween_property(figure, "rotation:y", target_yaw, 0.52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_entrance_tween.parallel().tween_method(_set_entrance_pitch, pitch, BASE_PITCH, 0.52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _trigger_greeting() -> void:
	if figure == null:
		return
	figure.scale = Vector3.ONE
	figure.appear()
	figure.celebrate()
	# Überspringt die Rückendrehung der Jubel-Pirouette, damit das Gesicht strahlend nach vorn blickt.
	figure._cheer_t = UnitFigure.CHEER_TIME * 0.66


func _set_entrance_pitch(value: float) -> void:
	pitch = clampf(value, MIN_PITCH, MAX_PITCH)
	_apply_camera()


func _stop_entrance() -> void:
	if _entrance_tween != null:
		_entrance_tween.kill()
		_entrance_tween = null
	if figure != null:
		figure.scale = Vector3.ONE


func _replace(next: UnitFigure, silhouette: bool) -> void:
	_stop_entrance()
	TalUi.clear(_holder)
	figure = next
	_pressed = false
	_dragged = 0.0
	_vel_yaw = 0.0
	_vel_pitch = 0.0
	pitch = BASE_PITCH
	if figure == null:
		return
	figure.rotation.y = turn
	# Einheitliche Ruhephase für die Kameramessung, damit nichts durch Zufallstakt springt.
	figure._clock = 0.0
	figure.advance(0.0)
	_holder.add_child(figure)
	if silhouette:
		var dark := StandardMaterial3D.new()
		dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dark.albedo_color = Color(0.11, 0.07, 0.05)
		for node: Node in figure.find_children("*", "GeometryInstance3D", true, false):
			(node as GeometryInstance3D).material_override = dark
	_frame()
	_refresh()


## Stellt die Kamera so, dass jede Figur mittig auf derselben Sockellinie steht.
func _frame() -> void:
	var direction := Vector3(0, 0.22, 1).normalized()
	var cam_basis := Basis.looking_at(-direction, Vector3.UP)
	var inv := cam_basis.inverse()
	var core := _bounds_in(figure, figure.transform, true)
	var full := _bounds_in(figure, figure.transform, false)
	var bottom_y := minf(core.position.y, 0.0)
	var foot_world := Vector3(core.get_center().x, bottom_y, core.get_center().z)
	var foot_c := inv * foot_world
	var min_c := Vector3(INF, INF, INF)
	var max_c := Vector3(-INF, -INF, -INF)
	for i in 8:
		var p := inv * core.get_endpoint(i)
		min_c = min_c.min(p)
		max_c = max_c.max(p)
	var full_min := min_c
	var full_max := max_c
	for i in 8:
		var p := inv * full.get_endpoint(i)
		full_min = full_min.min(p)
		full_max = full_max.max(p)
	var mid_x := (min_c.x + max_c.x) * 0.5
	var span_x := maxf(max_c.x - min_c.x, (full_max.x - full_min.x) * 0.88)
	var span_y := maxf(maxf(max_c.y, full_max.y * 0.94) - foot_c.y, 0.35)
	var front_z := maxf(max_c.z - foot_c.z, 0.15)
	var slope := tan(deg_to_rad(_camera.fov * 0.5))
	var aspect := custom_minimum_size.x / maxf(custom_minimum_size.y, 1.0)
	var dist_w := span_x * 0.5 / (0.85 * slope * maxf(aspect, 0.2)) + front_z
	var dist_h: float
	if reference_height > 0.0:
		dist_h = (reference_height * 1.04) / (1.52 * slope) + 0.25
	else:
		dist_h = span_y / (1.52 * slope) + front_z
	var distance := maxf(dist_h, dist_w)
	var view_h_at_foot := 2.0 * distance * slope
	var target_cy := foot_c.y + (0.37 if align_feet or reference_height <= 0.0 else 0.42) * view_h_at_foot
	var center := cam_basis * Vector3(mid_x, target_cy, foot_c.z)
	_focus_center = center
	_distance = distance
	_apply_camera()


func _apply_camera() -> void:
	if _camera == null:
		return
	var dir := Vector3(0.0, sin(pitch), cos(pitch))
	_camera.look_at_from_position(_focus_center + dir * _distance, _focus_center, Vector3.UP)


## Umriss aller sichtbaren Teile im Raum der Figur; braucht keinen Szenenbaum.
static func bounds_of(root: Node3D) -> AABB:
	return _bounds_in(root, Transform3D.IDENTITY, false)


static func _bounds_in(root: Node3D, base: Transform3D, skip_orbit: bool) -> AABB:
	var found: Array[AABB] = []
	_collect(root, base, found, skip_orbit)
	if found.is_empty():
		return AABB(Vector3(-0.5, 0, -0.5), Vector3(1, 1, 1))
	var total := found[0]
	for i in range(1, found.size()):
		total = total.merge(found[i])
	return total


static func _collect(node: Node, to_root: Transform3D, found: Array[AABB], skip_orbit: bool = false) -> void:
	for child in node.get_children():
		if skip_orbit and child.name == "orbit":
			continue
		var transform := to_root
		if child is Node3D:
			transform = to_root * (child as Node3D).transform
			if not (child as Node3D).visible:
				continue
		if child is MeshInstance3D and (child as MeshInstance3D).mesh != null:
			found.append(transform * (child as MeshInstance3D).mesh.get_aabb())
		_collect(child, transform, found, skip_orbit)


func _refresh() -> void:
	if live:
		_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
		return
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_stills = 4
	if is_inside_tree():
		set_process(true)


func _process(delta: float) -> void:
	if not live:
		if not is_visible_in_tree():
			return
		_stills -= 1
		if _stills <= 0:
			_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
			set_process(false)
		return
	if figure == null or TalSettings.calm():
		_vel_yaw = 0.0
		_vel_pitch = 0.0
		set_process(false)
		return
	if _pressed:
		var hold_damp := exp(-18.0 * delta)
		_vel_yaw *= hold_damp
		_vel_pitch *= hold_damp
		return
	if absf(_vel_yaw) < 0.02 and absf(_vel_pitch) < 0.01:
		_vel_yaw = 0.0
		_vel_pitch = 0.0
		set_process(false)
		return
	figure.rotation.y += _vel_yaw * delta
	var next_pitch := clampf(pitch + _vel_pitch * delta, MIN_PITCH, MAX_PITCH)
	if is_equal_approx(next_pitch, MIN_PITCH) or is_equal_approx(next_pitch, MAX_PITCH):
		_vel_pitch = 0.0
	pitch = next_pitch
	_apply_camera()
	var damp := exp(-6.5 * delta)
	_vel_yaw *= damp
	_vel_pitch *= damp


func _notification(what: int) -> void:
	# Standbild erneuern, wenn das Porträt wieder sichtbar oder neu bemessen wird.
	if (what == NOTIFICATION_VISIBILITY_CHANGED or what == NOTIFICATION_RESIZED) and not live and _viewport != null and is_inside_tree():
		_refresh()


## Verarbeitet Zieh- und Tipp-Gesten in 3D, auch weitergeleitet von einer Bühne.
func forward_input(event: InputEvent) -> bool:
	if not interactive or figure == null:
		return false
	if (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) or event is InputEventScreenTouch:
		var down: bool = event.pressed
		if down:
			_stop_entrance()
			_pressed = true
			_dragged = 0.0
			_vel_yaw = 0.0
			_vel_pitch = 0.0
			if is_inside_tree():
				set_process(true)
		else:
			if _pressed and _dragged < 8.0:
				_vel_yaw = 0.0
				_vel_pitch = 0.0
				if tap_celebrates:
					celebrate()
				tapped.emit()
			_pressed = false
			if TalSettings.calm():
				_vel_yaw = 0.0
				_vel_pitch = 0.0
		return true
	if (event is InputEventMouseMotion or event is InputEventScreenDrag) and _pressed:
		var rel: Vector2 = event.relative
		_dragged += rel.length()
		var dyaw := rel.x * YAW_SPEED
		var dpitch := rel.y * PITCH_SPEED
		figure.rotation.y += dyaw
		pitch = clampf(pitch + dpitch, MIN_PITCH, MAX_PITCH)
		_apply_camera()
		if not TalSettings.calm():
			_vel_yaw = clampf(lerpf(_vel_yaw, dyaw * 60.0, 0.55), -14.0, 14.0)
			_vel_pitch = clampf(lerpf(_vel_pitch, dpitch * 60.0, 0.55), -6.0, 6.0)
			if is_inside_tree():
				set_process(true)
		return true
	return false


func _gui_input(event: InputEvent) -> void:
	if forward_input(event):
		accept_event()
