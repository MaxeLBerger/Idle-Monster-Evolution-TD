class_name MapData
extends RefCounted
## Spielfeld in Metern. Vector2(x, y) entspricht im 3D-Raum Vector3(x, 0, y).
## Das Spielfeld selbst ist eben (Höhe 0), Gelände ringsum darf beliebig hoch sein.

const PATH_WIDTH := 1.7
const SLOT_RADIUS := 0.8

var id: String = "quellwiese"
var display_name: String = "Quellwiese"
var waypoints: PackedVector2Array = PackedVector2Array([
	Vector2(-14, -5), Vector2(7, -5), Vector2(7, 0), Vector2(-7, 0), Vector2(-7, 5), Vector2(13, 5),
])
var slots: PackedVector2Array = PackedVector2Array([
	Vector2(-7.5, -2.5), Vector2(-2.5, -2.5), Vector2(2.5, -2.5), Vector2(9.6, -2.5),
	Vector2(-9.6, 2.5), Vector2(-3.0, 2.5), Vector2(2.0, 2.5), Vector2(8.0, 2.5),
	Vector2(1.0, -7.4), Vector2(1.0, 7.4),
])
var bounds: Rect2 = Rect2(-14, -9, 28, 18)


func length() -> float:
	var total := 0.0
	for i in range(1, waypoints.size()):
		total += waypoints[i - 1].distance_to(waypoints[i])
	return total


func position_at(distance: float) -> Vector2:
	var rest := maxf(distance, 0.0)
	for i in range(1, waypoints.size()):
		var seg := waypoints[i - 1].distance_to(waypoints[i])
		if rest <= seg:
			return waypoints[i - 1].lerp(waypoints[i], rest / seg)
		rest -= seg
	return waypoints[waypoints.size() - 1]


## Index des Bauplatzes unter dem Punkt, sonst -1. Etwas großzügiger für Finger.
func slot_at(point: Vector2, tolerance: float = 0.45) -> int:
	for i in slots.size():
		if slots[i].distance_to(point) <= SLOT_RADIUS + tolerance:
			return i
	return -1
