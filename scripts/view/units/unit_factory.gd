class_name UnitFactory
extends RefCounted
## Einzige Stelle, die Figuren baut. Auch das Lager nutzt sie für Porträts. Platzhalter.


static func monster(id: String, stage: int) -> UnitFigure:
	var radius := 0.4 + 0.12 * stage
	return _ball(radius, MonsterCatalog.ALL[id]["color"])


static func enemy(id: String) -> UnitFigure:
	var def: Dictionary = EnemyCatalog.ALL[id]
	return _ball(float(def["size"]), def["color"])


static func _ball(radius: float, color: Color) -> UnitFigure:
	var figure := UnitFigure.new()
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	node.mesh = mesh
	node.position.y = radius
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	node.material_override = mat
	figure.add_child(node)
	return figure
