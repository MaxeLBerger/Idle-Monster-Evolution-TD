class_name FigurePoof
extends Node3D
## Verpuffen: weiche Wölkchen und Funken für alle Figuren eines Elternknotens.
## Zwei MultiMeshes mit festem Vorrat: egal wie viele zugleich verpuffen, es bleiben zwei
## Zeichenaufrufe (der Mobile-Renderer fasst einzelne Meshes nicht zusammen).

const LIFE := 0.6
## Höchstzahl je Sorte; ist der Vorrat voll, weichen die ältesten.
const CAPACITY := 240
const NODE_NAME := "verpuffen"

var _sparks: MultiMeshInstance3D
var _motes: MultiMeshInstance3D
## Je Sorte ältestes Teilchen zuerst: {"t", "from", "speed", "size", "color"}.
var _spark_bits: Array[Dictionary] = []
var _mote_bits: Array[Dictionary] = []


## Der gemeinsame Vorrat unter parent, beim ersten Verpuffen angelegt.
static func of(parent: Node) -> FigurePoof:
	var pool := parent.get_node_or_null(NODE_NAME) as FigurePoof
	if pool == null:
		pool = FigurePoof.new()
		pool.name = NODE_NAME
		parent.add_child(pool)
	return pool


func _init() -> void:
	# Weiße Vertexfarben, die Farbe kommt je Teilchen dazu.
	_sparks = _swarm(FigureLook.sparkle(Color.WHITE))
	_motes = _swarm(FigureLook.mote(Color.WHITE, 0.1))
	set_process(false)


## Eine Figur verpufft: at ist ihr Fußpunkt in Koordinaten des Elternknotens.
func burst(color: Color, at: Vector3, radius: float, height: float, soft: bool) -> void:
	var count := clampi(int(8 + radius * 8), 8, 18)
	for i in count:
		var spark := i % 2 == 0
		var a := TAU * i / count + randf() * 0.6
		var dir := Vector3(cos(a), randf_range(0.1, 1.0), sin(a)).normalized()
		var bits := _spark_bits if spark else _mote_bits
		if bits.size() >= CAPACITY:
			bits.remove_at(0)
		bits.append({
			"t": 0.0, "from": at + Vector3(0, height * 0.45, 0) + dir * radius * 0.4,
			"speed": dir * randf_range(1.2, 2.4) * (0.6 + radius),
			"size": (0.13 if spark else randf_range(0.045, 0.085)) * (0.6 + radius) * (1.25 if soft else 1.0),
			"color": color.lightened(0.45 if spark else 0.25),
		})
	set_process(true)
	advance(0.0)


## Zahl der Teilchen, die gerade fliegen.
func live() -> int:
	return _spark_bits.size() + _mote_bits.size()


func _process(delta: float) -> void:
	advance(delta)


func advance(delta: float) -> void:
	_step(_spark_bits, _sparks, delta)
	_step(_mote_bits, _motes, delta)
	if live() == 0:
		set_process(false)


func _step(bits: Array[Dictionary], swarm: MultiMeshInstance3D, delta: float) -> void:
	# Alle leben gleich lang und stehen in Reihenfolge: Abgelaufene sind immer vorn.
	for b in bits:
		b["t"] = float(b["t"]) + delta
	while not bits.is_empty() and float(bits[0]["t"]) >= LIFE:
		bits.remove_at(0)
	var mesh := swarm.multimesh
	for i in bits.size():
		var b := bits[i]
		var k := float(b["t"]) / LIFE
		var at: Vector3 = (b["from"] as Vector3) + (b["speed"] as Vector3) * (1.0 - pow(1.0 - k, 2.0)) * 0.4 + Vector3(0, k * k * 0.5, 0)
		var size := float(b["size"]) * (1.0 - k * k)
		mesh.set_instance_transform(i, Transform3D(Basis(Vector3.BACK, k * 3.0).scaled(Vector3.ONE * size), at))
		mesh.set_instance_color(i, b["color"])
	mesh.visible_instance_count = bits.size()
	# Leer: gar kein Zeichenaufruf.
	swarm.visible = not bits.is_empty()


func _swarm(mesh: Mesh) -> MultiMeshInstance3D:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = CAPACITY
	multi.visible_instance_count = 0
	# Fest und großzügig, damit die Hülle nicht bei jedem Schritt neu berechnet wird.
	multi.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 25, 120))
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = FigureLook.solid()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visible = false
	add_child(node)
	return node
