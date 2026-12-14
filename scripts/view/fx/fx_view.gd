class_name FxView
extends Node3D
## Geschosse, Treffer, Zahlen, Verwandlungen. Platzhalter, gehört der Effekt-Session.

var sim: BattleSim


func bind(p_sim: BattleSim) -> void:
	sim = p_sim
	sim.monster_attacked.connect(_on_attack)


func _on_attack(m: MonsterUnit, target: EnemyUnit, _victims: Array) -> void:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.14
	mesh.height = 0.28
	node.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = (MonsterCatalog.ALL[m.id]["color"] as Color).lightened(0.3)
	node.material_override = mat
	node.position = Vector3(m.pos.x, 1.0, m.pos.y)
	add_child(node)
	var tween := node.create_tween()
	tween.tween_property(node, "position", Vector3(target.pos.x, 0.5, target.pos.y), 0.15)
	tween.tween_callback(node.queue_free)
