class_name SceneryKit
extends RefCounted
## Lokale Geometrie, gebündelt in einer Fläche je festem oder beweglichem Teil.

var stage: ValleyStage
var layout: ValleyLayout
var map: MapData
var kit := MeshKit.new()
var rng: RandomNumberGenerator
var restored: bool
const GOLD := Color("efb752")
const IVORY := Color("ffe6be")


func setup(world: ValleyStage, won: bool) -> void:
	stage = world
	layout = stage.layout
	map = layout.map
	rng = stage.rng
	restored = won


func _bar(a: Vector3, b: Vector3, width: float, color: Color, sides := 7) -> void:
	kit.tube(PackedVector3Array([a, b]), PackedFloat32Array([width, width]), sides, color)


func _block(pos: Vector3, dims: Vector3, color: Color, turn := 0.0) -> void:
	kit.box(Transform3D(Basis(Vector3.UP, turn), pos), dims, color)


func _bulb(pos: Vector3, dims: Vector3, color: Color, detail := 1) -> void:
	kit.blob(pos, dims, color, color.darkened(0.33), rng, 0.10, 0 if stage.low else detail)


func _ring(pos: Vector3, r: float, width: float, color: Color, tilt := 0.0, span := TAU, start := 0.0) -> void:
	var line := PackedVector3Array()
	var radii := PackedFloat32Array()
	for i in 41:
		var angle := start + span * i / 40.0
		line.append(pos + Vector3(cos(angle), sin(angle) * sin(tilt), sin(angle) * cos(tilt)) * r)
		radii.append(width)
	kit.tube(line, radii, 4 if stage.low else 6, color, false)


func _plinth(p: Vector2, radius: float, depth: float, stone: Color, top: Color, sides := 8, y := -0.06) -> void:
	var v := Vector3(p.x, y, p.y)
	kit.tube(PackedVector3Array([v - Vector3.UP * depth, v - Vector3.UP * 0.3, v]),
			PackedFloat32Array([radius * 0.58, radius, radius]), sides, stone)
	kit.disc(v + Vector3.UP * 0.012, radius, sides, top)


const BRONZE := Color("995734")
const BARK := Color("724035")
const MINT := Color("78f3e4")
var _fixed: MeshKit
var _falls := MeshKit.new()


func _start_part() -> void:
	_fixed = kit
	kit = MeshKit.new()


func _part(p: Vector3, shadows := false) -> MeshInstance3D:
	var node := stage.add(kit.mesh(), stage.prop_mat, Transform3D(Basis.IDENTITY, p), shadows)
	kit = _fixed
	_fixed = null
	return node


func _rotate(node: MeshInstance3D, axis: String, seconds: float) -> void:
	if not stage.calm and node.is_inside_tree():
		node.create_tween().set_loops().tween_property(node, "rotation:" + axis, signf(seconds) * TAU, absf(seconds)).as_relative()


func _swing(node: MeshInstance3D, shift: Vector3, seconds: float, tilt := 0.0) -> void:
	if stage.calm or not node.is_inside_tree():
		return
	var t := node.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var base := node.position
	for target: Vector3 in [base + shift, base]:
		t.tween_property(node, "position", target, seconds)
		if tilt != 0:
			t.parallel().tween_property(node, "rotation:z", tilt if target != base else -tilt, seconds)


func finish() -> void:
	if not kit.is_empty():
		stage.add(kit.mesh(), stage.prop_mat)
	if not _falls.is_empty():
		stage.add(_falls.mesh(), stage.material("cascade", {"rate": 0.0 if stage.calm else 1.0}), Transform3D.IDENTITY, false)


func _spire(p: Vector3, radius: float, top: float, height: float, color: Color, sides := 8) -> void:
	kit.tube(PackedVector3Array([p, p + Vector3.UP * height]), PackedFloat32Array([radius, top]), sides, color)


func _gem(p: Vector3, h: float, width: float, color: Color, lean := 0.0) -> void:
	var axis := Vector3(lean, h, -0.07)
	kit.tube(PackedVector3Array([p, p + axis * 0.68, p + axis]),
			PackedFloat32Array([width * 0.66, width, 0.015]), 5, color)


func _pendant(p: Vector3, size: float, color: Color) -> void:
	var v := Vector3.UP * size
	_spire(p - v * 0.8, size * 0.32, size * 0.55, size * 0.36, BRONZE, 6)
	kit.glow = 0.84
	_spire(p - v * 0.48, size * 0.42, size * 0.53, size, color, 6)
	kit.glow = 0.0
	_spire(p + v * 0.48, size * 0.74, size * 0.12, size * 0.5, GOLD, 6)


func _garland(a: Vector3, b: Vector3, sag: float, count: int, color: Color, flags := false) -> void:
	var prev := a
	for i in range(1, count + 1):
		var t := float(i) / count
		var point := a.lerp(b, t) - Vector3.UP * (4 * sag * t * (1.0 - t))
		_bar(prev, point, 0.04, BARK, 4)
		if flags:
			var end := prev.lerp(point, 0.36) + Vector3(0.35, -0.81, 0.26)
			var col := [color, IVORY, GOLD][i % 3] as Color
			kit.sway_from = minf(prev.y, point.y)
			kit.sway_to = end.y
			kit.sway = 0.9
			kit.tri(prev, end, point, col)
			kit.tri(point, end, prev, col)
			kit.sway = 0
		elif i < count:
			_pendant(point - Vector3.UP * 0.32, 0.37, color)
		prev = point


func _cascade(p: Vector3, bottom: float, width: float, color: Color) -> void:
	# Breit am Auslauf, schmal im freien Fall. Die Bänder teilen sich einen Shader.
	var lip := p + Vector3(0, -0.13, 0.42)
	var foot := Vector3(p.x, bottom, p.z + 0.86)
	_falls.tube(PackedVector3Array([p, lip, lip.lerp(foot, 0.42) + Vector3.BACK * 0.14, foot]),
			PackedFloat32Array([width, width, width * 0.78, width * 0.94]), 9, color)
	stage.puff(foot + Vector3.UP * 0.48, Vector2(width * 5.3, width * 3.6), Color(color, 0.52), 0.32, 0.67)
	stage.glow_pool(Vector2(foot.x, foot.z), width * 3.6, color * 0.47)


func _roses(at: Vector3, radius: float, count: int, petals: Color, leaf := Color("488f6a")) -> void:
	for i in (maxi(3, count / 2) if stage.low else count):
		var dir := Vector3(cos(i * 2.4), 0, sin(i * 2.4))
		var pos := at + dir * (radius * sqrt(rng.randf()))
		var h := rng.randf_range(0.24, 0.59)
		kit.sway = 0.48
		kit.sway_from = at.y
		kit.sway_to = at.y + h
		_bulb(pos + Vector3.UP * h * 0.25, Vector3(0.48, h * 0.68, 0.43), leaf.lightened(rng.randf() * 0.26), 0)
		if i % 3 != 0:
			_bulb(pos + Vector3.UP * h, Vector3(0.19, 0.17, 0.2), petals if i % 5 else IVORY, 0)
		kit.sway = 0


func _flock(p: Vector3, radius: float, color: Color, count := 4) -> void:
	# Lokale Flügelspitzen bekommen Windgewicht als Ausschlag, nur eine Zugbahn pro Schwarm.
	var birds := MeshKit.new()
	for i in count:
		var v := Vector3(radius + i * 0.53, sin(i * 1.8) * 0.27, i * 0.84)
		birds.blob(v, Vector3(0.13, 0.11, 0.34), color, color.darkened(0.24), rng, 0.02, 0)
		for side: float in [-1.0, 1.0]:
			birds.sway_from = v.y
			birds.sway_to = v.y + 0.32
			birds.sway = 1.0
			var outer := v + Vector3(side * 0.86, 0.32, 0.27)
			var elbow := v + Vector3(side * 0.42, 0.19, -0.18)
			birds.quad(v + Vector3.FORWARD * 0.25, elbow, outer, v + Vector3.BACK * 0.22, color)
			birds.sway = 0.0
	var node := stage.add(birds.mesh(), stage.material("flock", {"flap": 0.0 if stage.calm else 1.0}),
			Transform3D(Basis.IDENTITY, p), false)
	_rotate(node, "y", 21.0 + radius * 2)
