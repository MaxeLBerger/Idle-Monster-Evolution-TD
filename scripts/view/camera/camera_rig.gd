class_name CameraRig
extends Node3D
## Schräge Kamera über dem Spielfeld. Rahmt das Feld bei jedem Seitenverhältnis. Gehört der Welt-Session.

const PITCH := -52.0

var camera: Camera3D
var _bounds: Rect2


func setup(bounds: Rect2) -> void:
	_bounds = bounds
	camera = Camera3D.new()
	camera.fov = 40.0
	add_child(camera)
	get_viewport().size_changed.connect(_frame)
	_frame()


func _frame() -> void:
	var size := get_viewport().get_visible_rect().size
	var aspect := size.x / maxf(size.y, 1.0)
	var half := tan(deg_to_rad(camera.fov * 0.5))
	var by_width := (_bounds.size.x * 0.56) / (half * aspect)
	var by_height := (_bounds.size.y * 0.62) / half
	var distance := maxf(by_width, by_height)
	var center := _bounds.get_center()
	var dir := Vector3(0, -sin(deg_to_rad(PITCH)), cos(deg_to_rad(PITCH)))
	camera.position = Vector3(center.x, 0, center.y) + dir * distance
	camera.rotation_degrees = Vector3(PITCH, 0, 0)
	camera.make_current()


## Punkt auf der Spielebene unter der Bildschirmposition, als Vector2 wie in MapData.
func ground_point(screen: Vector2) -> Vector2:
	var from := camera.project_ray_origin(screen)
	var dir := camera.project_ray_normal(screen)
	if dir.y >= -0.001:
		return Vector2.INF
	var t := -from.y / dir.y
	return Vector2(from.x + dir.x * t, from.z + dir.z * t)
