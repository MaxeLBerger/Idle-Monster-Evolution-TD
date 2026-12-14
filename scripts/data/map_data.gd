class_name MapData
extends RefCounted
## Spielfeld in Metern. Vector2(x, y) entspricht im 3D-Raum Vector3(x, 0, y).
## Das Spielfeld selbst ist eben (Höhe 0), Gelände ringsum darf beliebig hoch sein.
## MapData.new() ist die Quellwiese, MapData.new(id) eine andere Karte aus MAPS.

const PATH_WIDTH := 1.7
const SLOT_RADIUS := 0.8
const DEFAULT_ID := "quellwiese"

## unlock_wave: beste Welle, ab der die Karte im Lager angeboten werden sollte.
## Alle Wege verlaufen achsparallel, am letzten Wegpunkt liegt die Quelle.
const MAPS: Dictionary = {
	"quellwiese": {
		"name": "Quellwiese", "desc": "Drei lange Kehren über die Wiese.", "unlock_wave": 0,
		"waypoints": [Vector2(-14, -5), Vector2(7, -5), Vector2(7, 0), Vector2(-7, 0), Vector2(-7, 5), Vector2(13, 5)],
		"slots": [
			Vector2(-7.5, -2.5), Vector2(-2.5, -2.5), Vector2(2.5, -2.5), Vector2(9.6, -2.5),
			Vector2(-9.6, 2.5), Vector2(-3.0, 2.5), Vector2(2.0, 2.5), Vector2(8.0, 2.5),
			Vector2(1.0, -7.4), Vector2(1.0, 7.4),
		],
	},
	"wasserfallklamm": {
		"name": "Wasserfallklamm", "desc": "Enge Schleifen zwischen den Felsen. Wenig Platz für weite Würfe.", "unlock_wave": 10,
		"waypoints": [
			Vector2(-14, 6), Vector2(-8, 6), Vector2(-8, -6), Vector2(-3, -6), Vector2(-3, 5),
			Vector2(2, 5), Vector2(2, -6), Vector2(7, -6), Vector2(7, 3), Vector2(13, 3),
		],
		"slots": [
			Vector2(-10.5, 1.0), Vector2(-5.5, -3.0), Vector2(-5.5, 2.0), Vector2(-0.5, -3.0), Vector2(-0.5, 2.0),
			Vector2(4.5, -3.0), Vector2(4.5, 1.0), Vector2(9.5, -1.0), Vector2(-5.5, -8.0), Vector2(-0.5, 7.2),
		],
	},
	"mondhain": {
		"name": "Mondhain", "desc": "Ein Spiralweg zur Quelle in der Mitte. Gute Plätze sind rar.", "unlock_wave": 20,
		"waypoints": [
			Vector2(-14, -7), Vector2(10, -7), Vector2(10, 6), Vector2(-10, 6),
			Vector2(-10, -2.5), Vector2(5, -2.5), Vector2(5, 1.5), Vector2(-1, 1.5),
		],
		"slots": [
			Vector2(-5.0, -4.75), Vector2(2.0, -4.75), Vector2(12.2, 0.0), Vector2(7.5, -0.5), Vector2(-12.2, 2.0),
			Vector2(-7.5, 1.5), Vector2(-4.0, 3.8), Vector2(2.0, 3.8), Vector2(1.5, -0.5),
		],
	},
}

var id: String = DEFAULT_ID
var display_name: String = ""
var description: String = ""
var waypoints: PackedVector2Array
var slots: PackedVector2Array
var bounds: Rect2 = Rect2(-14, -9, 28, 18)


func _init(p_id: String = DEFAULT_ID) -> void:
	id = p_id if MAPS.has(p_id) else DEFAULT_ID
	var def: Dictionary = MAPS[id]
	display_name = def["name"]
	description = def["desc"]
	waypoints = PackedVector2Array(def["waypoints"])
	slots = PackedVector2Array(def["slots"])


static func ids() -> Array:
	return MAPS.keys()


static func is_unlocked(p_id: String, best_wave: int) -> bool:
	return MAPS.has(p_id) and best_wave >= int(MAPS[p_id]["unlock_wave"])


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


## Meter Weg in Reichweite eines Bauplatzes (für Vorschläge und Balance).
func coverage(slot: int, reach: float, step: float = 0.25) -> float:
	var total := 0.0
	var at := 0.0
	var end := length()
	while at < end:
		if position_at(at).distance_to(slots[slot]) <= reach:
			total += step
		at += step
	return total
