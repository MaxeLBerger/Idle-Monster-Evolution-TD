class_name FigurePoof
extends Node3D
## Verpuffen: weiche Wölkchen und Funken, räumt sich selbst weg.

const LIFE := 0.6

var _t: float = 0.0
var _bits: Array[Dictionary] = []


func setup(color: Color, radius: float, height: float, soft: bool) -> void:
	var count := clampi(int(8 + radius * 8), 8, 18)
	for i in count:
		var spark := i % 2 == 0
		var mi := MeshInstance3D.new()
		mi.mesh = FigureLook.sparkle(color.lightened(0.45)) if spark else FigureLook.mote(color.lightened(0.25), 0.1)
		mi.material_override = FigureLook.solid()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var a := TAU * i / count + randf() * 0.6
		var dir := Vector3(cos(a), randf_range(0.1, 1.0), sin(a)).normalized()
		add_child(mi)
		_bits.append({
			"node": mi, "from": Vector3(0, height * 0.45, 0) + dir * radius * 0.4,
			"speed": dir * randf_range(1.2, 2.4) * (0.6 + radius),
			"size": (0.13 if spark else randf_range(0.045, 0.085)) * (0.6 + radius) * (1.25 if soft else 1.0),
		})
	advance(0.0)


func _process(delta: float) -> void:
	advance(delta)


func advance(delta: float) -> void:
	_t += delta
	var k := _t / LIFE
	if k >= 1.0:
		if is_inside_tree():
			queue_free()
		return
	for b in _bits:
		var node: MeshInstance3D = b["node"]
		node.position = (b["from"] as Vector3) + (b["speed"] as Vector3) * (1.0 - pow(1.0 - k, 2.0)) * 0.4 + Vector3(0, k * k * 0.5, 0)
		node.scale = Vector3.ONE * float(b["size"]) * (1.0 - k * k)
		node.rotation.z = k * 3.0
