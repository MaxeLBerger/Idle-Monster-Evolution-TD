class_name ValleyView
extends Node3D
## Das Tal: Licht, Himmel, Gelände, Weg, Bauplätze. Platzhalter, gehört der Welt-Session.

var map: MapData
var _slot_nodes: Array[MeshInstance3D] = []


func build(p_map: MapData) -> void:
	map = p_map
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("a8d4e6")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("cfe0ff")
	env.environment.ambient_light_energy = 0.55
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.light_color = Color("fff0d6")
	sun.shadow_enabled = true
	add_child(sun)
	_box(Vector3(80, 1, 60), Vector3(0, -0.5, 0), Color("7fb45a"))
	for i in range(1, map.waypoints.size()):
		var a := map.waypoints[i - 1]
		var b := map.waypoints[i]
		var size := Vector3(absf(b.x - a.x) + MapData.PATH_WIDTH, 0.04, absf(b.y - a.y) + MapData.PATH_WIDTH)
		_box(size, Vector3((a.x + b.x) * 0.5, 0.02 + i * 0.001, (a.y + b.y) * 0.5), Color("d9c193"))
	for slot in map.slots:
		var mesh := CylinderMesh.new()
		mesh.top_radius = MapData.SLOT_RADIUS
		mesh.bottom_radius = MapData.SLOT_RADIUS
		mesh.height = 0.12
		_slot_nodes.append(_instance(mesh, Vector3(slot.x, 0.06, slot.y), Color("b9b4a6")))


## -1 hebt die Markierung auf. free_only zeigt an, dass gerade ein Monster gewählt ist.
func highlight_slots(hovered: int, occupied: Array, picking: bool) -> void:
	for i in _slot_nodes.size():
		var color := Color("b9b4a6")
		if picking and not occupied.has(i):
			color = Color("ffe08a") if i == hovered else Color("e7dcb0")
		(_slot_nodes[i].material_override as StandardMaterial3D).albedo_color = color


func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	_instance(mesh, at, color)


func _instance(mesh: Mesh, at: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.95
	node.material_override = mat
	add_child(node)
	return node
