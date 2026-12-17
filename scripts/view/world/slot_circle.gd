class_name SlotCircle
extends Node3D
## Ein Bauplatz: verwachsener Steinkreis mit Leuchtring, wenn hier gebaut werden kann.

enum State { IDLE, FREE, HOVERED }

var state: State = State.IDLE

var _ring: MeshInstance3D
var _beam: MeshInstance3D
var _ring_mat: ShaderMaterial


func build(stage: ValleyStage, at: Vector2, index: int) -> void:
	position = Vector3(at.x, 0.0, at.y)
	var rng := RandomNumberGenerator.new()
	rng.seed = 500 + index
	var kit := MeshKit.new()
	var radius := MapData.SLOT_RADIUS
	# Sockel aus festgetretener Erde mit flachen Platten.
	kit.disc(Vector3(0, 0.012, 0), radius * 0.98, 16, Color("a8946c"), rng.randf())
	# Gepflasterte Mitte: ein Kranz aus Keilplatten um einen Nabenstein.
	var turn := rng.randf() * TAU
	for i in 7:
		var a := turn + TAU * i / 7.0
		var b := a + TAU / 7.0 - 0.09
		var color := Color("d8ceb4").lerp(Color("c2b8a4"), rng.randf())
		var inner := radius * 0.36
		var outer := radius * 0.78
		var p0 := Vector3(cos(a) * inner, 0.055, sin(a) * inner)
		var p1 := Vector3(cos(b) * inner, 0.055, sin(b) * inner)
		var p2 := Vector3(cos(b) * outer, 0.05, sin(b) * outer)
		var p3 := Vector3(cos(a) * outer, 0.05, sin(a) * outer)
		kit.quad(p0, p1, p2, p3, color)
	kit.pebble(Vector3(0, -0.02, 0), radius * 0.29, 0.085, 8, Color("e4dbc4"), rng)
	# Steinkranz mit einer Lücke nach Süden.
	var count := 11
	for i in count:
		var a := PI / 2.0 + TAU * (i + 0.5) / count + rng.randf_range(-0.09, 0.09)
		var dir := Vector3(cos(a), 0, sin(a))
		var big := i % 3 == 0
		var size := rng.randf_range(0.22, 0.26) if big else rng.randf_range(0.15, 0.19)
		var color := Color("c2b9ab").lerp(Color("978e9c"), rng.randf() * 0.7)
		kit.pebble(dir * (radius + 0.03) + Vector3(0, -0.03, 0), size, rng.randf_range(0.24, 0.34) if big else 0.17, 6, color, rng)
		if rng.randf() < 0.45:
			kit.blob(dir * (radius + 0.06) + Vector3(0, 0.24 if big else 0.13, 0), Vector3(size * 0.75, 0.06, size * 0.75),
					Color("a3c255"), Color("6d9543"), rng, 0.3, 1, 0.3)
	# Grasbüschel zwischen den Steinen.
	kit.sway = 1.0
	kit.sway_from = 0.03
	kit.sway_to = 0.3
	for i in 9:
		var a := rng.randf() * TAU
		if absf(angle_difference(a, PI / 2.0)) < 0.5:
			continue
		var base := Vector3(cos(a), 0, sin(a)) * (radius + rng.randf_range(0.12, 0.28))
		for k in 3:
			var tip := base + Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(0.14, 0.27), rng.randf_range(-0.12, 0.12))
			kit.tri(base + Vector3(-0.035, 0, 0), base + Vector3(0.035, 0, 0), tip, Color("5f9a4c").lerp(Color("a9cc5c"), rng.randf()))
			kit.tri(base + Vector3(0.035, 0, 0), base + Vector3(-0.035, 0, 0), tip, Color("75ad4e"))
	var body := MeshInstance3D.new()
	body.mesh = kit.mesh()
	body.material_override = stage.prop_mat
	add_child(body)

	_ring_mat = stage.material("slot_ring")
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * (radius * 2.9)
	_ring = MeshInstance3D.new()
	_ring.mesh = plane
	_ring.material_override = _ring_mat
	_ring.position.y = 0.3
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ring)

	var tube := CylinderMesh.new()
	tube.top_radius = radius * 0.8
	tube.bottom_radius = radius * 0.86
	tube.height = 1.7
	tube.radial_segments = 16
	tube.cap_top = false
	tube.cap_bottom = false
	_beam = MeshInstance3D.new()
	_beam.mesh = tube
	_beam.material_override = stage.material("beam", {"tint": Color("ffdc7a"), "strength": 0.3})
	_beam.position.y = 0.85
	_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_beam)
	set_state(State.IDLE)


func set_state(p_state: State) -> void:
	state = p_state
	_ring.visible = state != State.IDLE
	_beam.visible = state == State.HOVERED
	_ring.scale = Vector3.ONE * (1.1 if state == State.HOVERED else 1.0)
	_ring_mat.set_shader_parameter("strength", 1.0 if state == State.HOVERED else 0.95)
	_ring_mat.set_shader_parameter("focus", 1.0 if state == State.HOVERED else 0.2)
	_ring_mat.set_shader_parameter("tint", Color("fff0a8") if state == State.HOVERED else Color("ffc63d"))
