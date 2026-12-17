class_name FigureBlueprint
extends RefCounted
## Bauplan einer Figur aus benannten Teilen. Wird je Art und Stufe einmal gebaut und geteilt.

## Name -> {parent, pos, rot, role, kind, side, phase, mesh: FigureMesh, baked: ArrayMesh}
var parts: Dictionary = {}
var order: Array[String] = []
## Sichtbare Höhe und Radius in Metern (für Balken, Porträts, Schatten).
var height: float = 1.0
var radius: float = 0.5
## Schwebehöhe über dem Boden, 0 läuft auf Beinen.
var hover: float = 0.0
## Vergrößerung der ganzen Figur gegenüber den Teilmaßen.
var scale: float = 1.0
var ghost: bool = false
## Farbe für Funken, Ringe und Verpuffen.
var accent: Color = Color.WHITE
## Farbige Pfütze am Boden (Deckkraft 0: keine).
var pool := Color(0, 0, 0, 0)


## Legt ein Teil an. pos ist relativ zum Elternteil (leer: Figur selbst).
## Optionen: rot (Grad), side (-1 links, 1 rechts), phase (Bogenmaß), kind ("" = wie Figur),
## from_phase (sichtbar erst ab dieser Phase eines Bosses).
func part(name: String, parent: String, pos: Vector3, role: String = "", opt: Dictionary = {}) -> FigureMesh:
	var mesh := FigureMesh.new()
	parts[name] = {
		"parent": parent, "pos": pos, "rot": opt.get("rot", Vector3.ZERO), "role": role,
		"kind": opt.get("kind", ""), "side": float(opt.get("side", 1.0)), "phase": float(opt.get("phase", 0.0)),
		"from_phase": int(opt.get("from_phase", 0)), "mesh": mesh, "baked": null,
	}
	order.append(name)
	return mesh


## Position eines Teils in Figurenkoordinaten (ohne Drehungen der Eltern).
func origin_of(name: String) -> Vector3:
	var out := Vector3.ZERO
	var at := name
	while at != "":
		out += parts[at]["pos"] as Vector3
		at = parts[at]["parent"]
	return out


func finish() -> FigureBlueprint:
	for name in order:
		var p: Dictionary = parts[name]
		var mesh: FigureMesh = p["mesh"]
		if not mesh.is_empty():
			p["baked"] = mesh.bake()
		p["mesh"] = null
	return self
