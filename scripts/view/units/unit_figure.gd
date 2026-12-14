class_name UnitFigure
extends Node3D
## Eine Figur mit den Füßen im Ursprung, Blick nach +Z. Vertrag für Kampf und Lager.
## Alle Bewegungen laufen über advance(), damit Figurenschau und Tests sie selbst takten können.

## Einstellung "ruhige Bewegung": dämpft Blitzen und Wackeln.
static var calm_motion: bool = false

const ATTACK_TIME := 0.42
const HURT_TIME := 0.2
const CHEER_TIME := 1.3
const APPEAR_TIME := 0.45
const VANISH_TIME := 0.42
## So lange nach dem letzten Angriff dreht sich ein Monster wieder zum Betrachter.
const REST_AFTER := 2.5

var height: float = 1.0
var radius: float = 0.5
var boost: int = 1
var is_ghost: bool = false

var _plan: FigureBlueprint
var _pivot: Node3D
var _nodes: Dictionary = {}
var _animated: Array[Dictionary] = []
var _meshes: Array[MeshInstance3D] = []
var _shadow: MeshInstance3D
var _bar: MeshInstance3D
var _range: MeshInstance3D
var _boost_ring: MeshInstance3D
var _boost_motes: Array[MeshInstance3D] = []
var _clock: float = 0.0
var _blink_in: float = 2.0
var _attack_t: float = -1.0
var _attack_dir := Vector3.BACK
var _hurt_t: float = -1.0
var _cheer_t: float = -1.0
var _appear_t: float = -1.0
var _vanish_t: float = -1.0
var _hop_t: float = -1.0
var _walk: float = 0.0
var _gait: float = 0.0
var _last_pos := Vector3.ZERO
var _has_last: bool = false
var _ghost_bar: float = 1.0
var _health: float = 1.0
var _target_yaw: float = 0.0
var _turning: bool = false
var _rest_in: float = -1.0
var _sent_flash: float = -1.0
var _sent_fade: float = -1.0


func setup(plan: FigureBlueprint, phase: float = -1.0) -> void:
	_plan = plan
	height = plan.height
	radius = plan.radius
	is_ghost = plan.ghost
	_clock = phase if phase >= 0.0 else randf() * 20.0
	_blink_in = 0.6 + fmod(_clock, 3.0)
	_pivot = Node3D.new()
	_pivot.name = "pivot"
	add_child(_pivot)
	for name in plan.order:
		var p: Dictionary = plan.parts[name]
		var node: Node3D
		if p["baked"] != null:
			var mi := MeshInstance3D.new()
			mi.mesh = p["baked"]
			var kind: String = p["kind"]
			if kind == "":
				kind = "ghost" if plan.ghost else "solid"
			mi.material_override = FigureLook.ember() if kind == "ember" else (FigureLook.ghost() if kind == "ghost" else FigureLook.solid())
			if plan.ghost or kind != "solid":
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_meshes.append(mi)
			node = mi
		else:
			node = Node3D.new()
		node.name = name
		node.position = p["pos"]
		node.rotation_degrees = p["rot"]
		var parent: Node3D = _pivot if p["parent"] == "" else _nodes[p["parent"]]
		parent.add_child(node)
		_nodes[name] = node
		if p["role"] != "":
			_animated.append({
				"node": node, "role": p["role"], "side": p["side"], "phase": p["phase"],
				"pos": node.position, "rot": node.rotation, "scale": node.scale,
			})
	_add_shadow()
	advance(0.0)


## Hüllbox der sichtbaren Figur in Ruhehaltung, Füße im Ursprung (ohne Schatten und Ringe).
func bounds() -> AABB:
	var out := AABB()
	var first := true
	for mi in _meshes:
		var xform := Transform3D.IDENTITY
		var node: Node3D = mi
		while node != self:
			xform = node.transform * xform
			node = node.get_parent()
		var box := xform * mi.get_aabb()
		out = box if first else out.merge(box)
		first = false
	return out


func mesh_count() -> int:
	return _meshes.size()


func triangle_count() -> int:
	var total := 0
	for mi in _meshes:
		total += (mi.mesh as ArrayMesh).surface_get_array_index_len(0) / 3
	return total


## Teil des Bauplans nach Namen, für Effekte und Tests.
func part_node(name: String) -> Node3D:
	return _nodes.get(name)


func _add_shadow() -> void:
	if _plan.pool.a > 0.0:
		# Nebelpfütze unter großen Wesen.
		var pool := _ground_mark(2, radius * 1.35, _plan.pool)
		pool.position.y = 0.055
	_shadow = _ground_mark(0, radius * (1.25 if is_ghost else 1.1), Color(0.12, 0.09, 0.28, 0.38 if is_ghost else 0.3))
	_shadow.position.y = 0.045


func _ground_mark(mode: int, size: float, tint: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = FigureLook.ground_quad()
	mi.material_override = FigureLook.ground(mode)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.scale = Vector3(size, 1.0, size)
	mi.set_instance_shader_parameter("tint", tint)
	mi.set_instance_shader_parameter("radius", size)
	add_child(mi)
	return mi


## Angriffsbewegung in Richtung eines Weltpunkts.
func attack(toward: Vector3) -> void:
	var local := toward - position
	local.y = 0.0
	if local.length_squared() > 0.0001:
		_attack_dir = local.normalized()
		# Ein Stück zur Kamera (+Z) gedreht, damit das Gesicht sichtbar bleibt.
		face(lerp_angle(atan2(local.x, local.z), 0.0, 0.22))
		rotation.y = _target_yaw
	_rest_in = REST_AFTER
	_attack_t = 0.0


## Kurzes Zucken bei Treffern.
func hurt() -> void:
	_hurt_t = 0.0


## Freude, zum Beispiel nach Wellenende oder Verwandlung.
func celebrate() -> void:
	_cheer_t = 0.0


## Sanft in eine Richtung drehen.
func face(yaw: float) -> void:
	_target_yaw = yaw
	_turning = true


## Auftauchen mit Schwung (nur im Kampf, Porträts stehen sofort da).
func appear() -> void:
	_appear_t = 0.0
	advance(0.0)


## Verpuffen: Funken, dann gibt sich die Figur selbst frei.
func vanish() -> void:
	if _vanish_t >= 0.0:
		return
	_vanish_t = 0.0
	hide_range()
	if _bar != null:
		_bar.visible = false
	if is_inside_tree():
		var poof := FigurePoof.new()
		poof.setup(_plan.accent, radius, height, is_ghost)
		poof.position = position
		get_parent().add_child(poof)


func is_vanishing() -> bool:
	return _vanish_t >= 0.0


## Stärkung im Kampf, 1 bis 3: wächst, bekommt Leuchtsaum, Ring und kreisende Funken.
func set_boost(level: int) -> void:
	var next := clampi(level, 1, 3)
	if next > boost:
		_hop_t = 0.0
	boost = next
	for mi in _meshes:
		mi.set_instance_shader_parameter("power", float(boost - 1) * 0.3)
	if boost > 1 and _boost_ring == null:
		_boost_ring = _ground_mark(2, radius * 1.7, Color(1.0, 0.86, 0.4, 0.9))
		_boost_ring.position.y = 0.06
	if _boost_ring != null:
		_boost_ring.visible = boost > 1
		var size := radius * (1.5 + 0.25 * boost)
		_boost_ring.scale = Vector3(size, 1.0, size)
	var wanted := (boost - 1) * 2
	while _boost_motes.size() < wanted:
		var mote := MeshInstance3D.new()
		mote.mesh = FigureLook.mote(Color(1.0, 0.84, 0.35), 0.9)
		mote.material_override = FigureLook.solid()
		mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mote)
		_boost_motes.append(mote)
	for i in _boost_motes.size():
		_boost_motes[i].visible = i < wanted


## Lebensbalken: erscheint erst, wenn die Figur verletzt ist.
func set_health(ratio: float) -> void:
	_health = clampf(ratio, 0.0, 1.0)
	if _health >= 1.0 and _bar == null:
		return
	if _bar == null:
		_bar = MeshInstance3D.new()
		_bar.mesh = FigureLook.bar_quad()
		_bar.material_override = FigureLook.health_bar()
		_bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_bar.position.y = height + 0.28
		var wide := clampf(radius * 1.8, 0.75, 2.2)
		_bar.scale = Vector3(wide, clampf(wide, 1.0, 1.6), 1.0)
		add_child(_bar)
	_bar.visible = _health < 1.0 and _health > 0.0 and _vanish_t < 0.0
	_bar.set_instance_shader_parameter("fill", _health)
	_bar.set_instance_shader_parameter("ghost", maxf(_ghost_bar, _health))


## Reichweitenkreis am Boden, unabhängig von der Figurengröße.
func show_range(meters: float) -> void:
	if _range == null:
		_range = _ground_mark(1, 1.0, Color(1.0, 0.93, 0.66, 0.75))
		_range.position.y = 0.08
	var own := maxf(scale.x, 0.01)
	_range.scale = Vector3(meters / own, 1.0, meters / own)
	_range.set_instance_shader_parameter("radius", meters)
	_range.visible = true


func hide_range() -> void:
	if _range != null:
		_range.visible = false


func _process(delta: float) -> void:
	advance(delta)


## Ein Animationsschritt.
func advance(delta: float) -> void:
	if _plan == null:
		return
	_clock += delta
	_track_walk(delta)
	if _rest_in >= 0.0:
		_rest_in -= delta
		if _rest_in < 0.0:
			face(0.0)
	if _turning:
		rotation.y = lerp_angle(rotation.y, _target_yaw, clampf(delta * 12.0, 0.0, 1.0))
		_turning = absf(angle_difference(rotation.y, _target_yaw)) > 0.005

	var breath := sin(_clock * (2.6 if _plan.hover <= 0.0 else 2.0))
	var squash := Vector3(1.0 - 0.012 * breath, 1.0 + 0.025 * breath, 1.0 - 0.012 * breath)
	var offset := Vector3.ZERO
	var lean := 0.0
	var roll := 0.0
	var spin := 0.0
	var size := 1.0
	var fade := 1.0
	var flash := 0.0

	if _plan.hover > 0.0:
		offset.y += _plan.hover + sin(_clock * 2.2) * 0.07
		lean += _walk * 0.18
	else:
		offset.y += absf(sin(_gait)) * 0.08 * _walk * height
		roll += sin(_gait) * 0.07 * _walk
		lean += 0.08 * _walk

	var strike := 0.0
	var windup := 0.0
	if _attack_t >= 0.0:
		_attack_t += delta
		var k := _attack_t / ATTACK_TIME
		if k >= 1.0:
			_attack_t = -1.0
		else:
			# Kurz ausholen, vorschnellen, nachschwingen.
			windup = _pulse(k, 0.0, 0.22)
			strike = _pulse(k, 0.14, 0.62)
			var settle := _pulse(k, 0.55, 1.0)
			squash *= Vector3(1.0 + 0.13 * windup - 0.09 * strike + 0.05 * settle, 1.0 - 0.16 * windup + 0.13 * strike - 0.06 * settle, 1.0 + 0.08 * windup - 0.02 * strike)
			var dir := _attack_dir.rotated(Vector3.UP, -rotation.y)
			offset += dir * (strike * 0.34 - windup * 0.12) * height * 0.7
			offset.y += strike * 0.08 * height
			lean += strike * 0.28 - windup * 0.22

	if _hurt_t >= 0.0:
		_hurt_t += delta
		var k := _hurt_t / HURT_TIME
		if k >= 1.0:
			_hurt_t = -1.0
		else:
			var hit := 1.0 - k
			var strength := 0.3 if calm_motion else 1.0
			flash = hit * hit * 0.16 * strength
			squash *= Vector3(1.0 + 0.14 * hit * strength, 1.0 - 0.12 * hit * strength, 1.0 + 0.14 * hit * strength)
			offset.x += sin(_hurt_t * 90.0) * 0.045 * hit * strength

	var happy := 0.0
	if _cheer_t >= 0.0:
		_cheer_t += delta
		var k := _cheer_t / CHEER_TIME
		if k >= 1.0:
			_cheer_t = -1.0
		else:
			happy = clampf(minf(k * 8.0, (1.0 - k) * 8.0), 0.0, 1.0)
			var jump := absf(sin(k * PI * 3.0))
			offset.y += jump * 0.32 * (1.0 - k * 0.5)
			squash *= Vector3(1.0 - 0.07 * jump + 0.05, 1.0 + 0.12 * jump - 0.07, 1.0 - 0.07 * jump + 0.05)
			spin = smoothstep(0.3, 0.65, k) * TAU
			roll += sin(k * PI * 6.0) * 0.1

	if _hop_t >= 0.0:
		_hop_t += delta
		var k := _hop_t / 0.5
		if k >= 1.0:
			_hop_t = -1.0
		else:
			offset.y += sin(k * PI) * 0.3
			size *= 1.0 + 0.16 * sin(k * PI)
			flash = maxf(flash, (1.0 - k) * (0.12 if calm_motion else 0.35))

	if _appear_t >= 0.0:
		_appear_t += delta
		var k := clampf(_appear_t / APPEAR_TIME, 0.0, 1.0)
		var back := 1.0 + 2.7 * pow(k - 1.0, 3.0) + 1.7 * pow(k - 1.0, 2.0)
		size *= maxf(back, 0.02)
		fade *= k
		if not is_ghost:
			offset.y += (1.0 - k) * 0.5
		if k >= 1.0:
			_appear_t = -1.0

	if _vanish_t >= 0.0:
		_vanish_t += delta
		var k := clampf(_vanish_t / VANISH_TIME, 0.0, 1.0)
		size *= (1.0 + 0.35 * sin(minf(k * 2.2, 1.0) * PI)) * (1.0 - smoothstep(0.3, 1.0, k))
		fade *= 1.0 - k
		flash = maxf(flash, (1.0 - k) * (0.12 if calm_motion else 0.3))
		offset.y += k * 0.45
		spin += k * 2.5
		if k >= 1.0 and is_inside_tree():
			queue_free()

	size *= (1.0 + 0.09 * (boost - 1)) * _plan.scale
	_pivot.position = offset
	_pivot.basis = Basis.from_euler(Vector3(lean, spin, roll)) * Basis.from_scale(squash * maxf(size, 0.001))

	_animate_parts(delta, strike, windup, happy)

	# Nur bei Änderung an die Grafikkarte, sonst kostet es bei 80 Gegnern unnötig Zeit.
	if flash != _sent_flash:
		_sent_flash = flash
		for mi in _meshes:
			mi.set_instance_shader_parameter("flash", flash)
	if is_ghost and fade != _sent_fade:
		_sent_fade = fade
		for mi in _meshes:
			mi.set_instance_shader_parameter("fade", fade)
	var lifted := clampf(1.0 - (offset.y - _plan.hover) * 1.2, 0.3, 1.0)
	var shadow_size := radius * (1.25 if is_ghost else 1.1) * lifted * clampf(size / _plan.scale, 0.0, 1.4)
	_shadow.scale = Vector3(shadow_size, 1.0, shadow_size)

	if _boost_ring != null and boost > 1:
		for i in _boost_motes.size():
			if not _boost_motes[i].visible:
				continue
			var a := _clock * 2.3 + TAU * i / ((boost - 1) * 2.0)
			var r := radius * 1.25
			_boost_motes[i].position = Vector3(cos(a) * r, height * (0.35 + 0.3 * (0.5 + 0.5 * sin(a * 1.7 + i))), sin(a) * r)
			_boost_motes[i].scale = Vector3.ONE * (0.045 + 0.015 * sin(_clock * 7.0 + i))
	if _bar != null and _bar.visible:
		_ghost_bar = move_toward(maxf(_ghost_bar, _health), _health, delta * 0.7)
		_bar.set_instance_shader_parameter("ghost", _ghost_bar)


func _track_walk(delta: float) -> void:
	if delta <= 0.0:
		return
	var moved := 0.0
	if _has_last:
		moved = Vector2(position.x - _last_pos.x, position.z - _last_pos.z).length()
	_last_pos = position
	_has_last = true
	var speed := moved / delta
	_walk = move_toward(_walk, clampf(speed, 0.0, 1.0), delta * 5.0)
	_gait += delta * clampf(3.0 + speed * 4.0, 0.0, 14.0) * (1.0 if _walk > 0.0 else 0.0)


## Weicher Ausschlag zwischen from und to (0 außerhalb).
func _pulse(k: float, from: float, to: float) -> float:
	if k <= from or k >= to:
		return 0.0
	return sin((k - from) / (to - from) * PI)


func _animate_parts(delta: float, strike: float, windup: float, happy: float) -> void:
	_blink_in -= delta
	if _blink_in < -0.14:
		_blink_in = 2.0 + fmod(_clock * 1.73, 3.2)
	var lid := 1.0
	if _blink_in < 0.0:
		lid = 1.0 - 0.9 * sin(-_blink_in / 0.14 * PI)
	for a in _animated:
		var node: Node3D = a["node"]
		var side: float = a["side"]
		var phase: float = a["phase"]
		var pos: Vector3 = a["pos"]
		var rot: Vector3 = a["rot"]
		match a["role"]:
			"eye":
				# Freude: große Augen. Treffer: kurzes Zusammenzucken.
				var open := lerpf(lid, 1.12, happy)
				if _hurt_t >= 0.0:
					open = 0.55
				node.scale = Vector3(1.0 + 0.1 * happy, open * (1.0 + 0.12 * windup), 1.0)
			"head":
				node.rotation = rot + Vector3(
					sin(_clock * 1.7 + phase) * 0.035 + strike * 0.22 - windup * 0.18 - happy * 0.15,
					sin(_clock * 0.8 + phase) * 0.09 * (1.0 - _walk),
					sin(_clock * 1.1 + phase) * 0.045)
				node.position = pos + Vector3(0, sin(_clock * 2.6 - 0.6) * 0.008, 0)
			"leg":
				var swing := sin(_gait + phase) * 0.7 * _walk
				node.rotation = rot + Vector3(swing - strike * 0.3, 0, 0)
				node.position = pos + Vector3(0, maxf(0.0, cos(_gait + phase)) * 0.05 * _walk, 0)
			"arm":
				var idle := sin(_clock * 2.1 + phase) * 0.07
				var up := windup * 1.3 + happy * (1.9 + 0.4 * sin(_clock * 14.0))
				node.rotation = rot + Vector3(
					sin(_gait + phase) * 0.6 * _walk - strike * 1.5 + windup * 0.7,
					0,
					side * (idle + up))
			"wing":
				var rate := 26.0 if phase > 0.5 else 3.2
				var amp := 0.5 if phase > 0.5 else 0.22
				if strike > 0.0 or happy > 0.0:
					rate = maxf(rate, 16.0)
					amp = maxf(amp, 0.45)
				node.rotation = rot + Vector3(0, 0, side * sin(_clock * rate) * amp)
			"tail":
				var wag := 2.4 + 6.0 * happy + 2.0 * _walk
				node.rotation = rot + Vector3(
					sin(_clock * 1.6 + phase) * 0.08 - strike * 0.5 + windup * 0.3,
					sin(_clock * wag + phase) * (0.22 + 0.2 * happy),
					0)
			"ear":
				var twitch := maxf(0.0, sin(_clock * 1.3 + side))
				node.rotation = rot + Vector3(-strike * 0.5 - _walk * 0.15, 0, side * (pow(twitch, 24.0) * 0.3 + happy * 0.25))
			"sway":
				node.rotation = rot + Vector3(
					sin(_clock * 1.9 + phase) * 0.07 - strike * 0.3 + windup * 0.2 + _walk * 0.12,
					0,
					sin(_clock * 2.3 + phase) * 0.09)
			"orbit":
				node.rotation = rot + Vector3(0, _clock * (0.9 + strike * 6.0) + phase, 0)
				node.position = pos + Vector3(0, sin(_clock * 2.0 + phase) * 0.04, 0)
			"spin":
				node.rotation = rot + Vector3(0, 0, sin(_clock * 0.9 + phase) * 0.12 + strike * 1.2)
			"tripod":
				node.position = pos + Vector3(0, maxf(0.0, cos(_gait + phase)) * 0.06 * _walk, sin(_gait + phase) * 0.09 * _walk)
			"float":
				node.position = pos + Vector3(0, sin(_clock * 2.4 + phase) * 0.06 + windup * 0.12, 0)
				node.rotation = rot + Vector3(0, _clock * 1.2 + phase, 0)
			"flame":
				var f := 1.0 + 0.12 * sin(_clock * 11.0 + phase) + 0.07 * sin(_clock * 17.0 + phase * 2.0)
				node.scale = Vector3(2.0 - f, f + 0.35 * strike, 2.0 - f) * (a["scale"] as Vector3)
				node.rotation = rot + Vector3(sin(_clock * 5.0 + phase) * 0.08, 0, sin(_clock * 6.3 + phase) * 0.1)
			"mouth":
				node.scale = Vector3(1.0 + 0.3 * happy, 1.0 + 1.2 * maxf(happy, strike), 1.0)
