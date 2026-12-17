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
const ROAR_TIME := 0.9
const GHOST_SHADOW := Color(0.12, 0.09, 0.28, 0.38)
const SHADOW_HEIGHT := 0.045
## Vergrößerung je Stärkung: bei MAX_BOOST 5 zusammen rund ein Viertel.
const BOOST_GROWTH := 0.06

var height: float = 1.0
var radius: float = 0.5
var boost: int = 1
var is_ghost: bool = false
## true: den Bodenschatten zeichnet jemand anderes für alle zusammen (FigureShadows).
var shared_shadow: bool = false
## Aktuelle halbe Breite des Bodenschattens.
var shadow_size: float = 0.0
## Zustände aus der Simulation: Restschild 0..1, "wurzel"/"betaeubt" und Boss-Phase.
var shield_ratio: float = 0.0
var stun_kind: String = ""
var phase: int = 0
var head_pitch := 0.0
var casting := 0.0
var rushing := false
var _release := 0.0
var _orbit_angle := 0.0
var claw_spread := 0.0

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
var _crown: MeshInstance3D
var _halo: MeshInstance3D
var _halo_ring: MeshInstance3D
var _dome: MeshInstance3D
var _roots: MeshInstance3D
var _stars: Array[MeshInstance3D] = []
var _phased: Array[Dictionary] = []
var _roar_t: float = -1.0
var _hurt_strength: float = 1.0
## Hüllbox der Ruhehaltung samt Schwebehöhe, für Kuppel, Krone und Sterne.
var _box := AABB()
var _on_field: bool = false
var _grounded: bool = false
var _clock: float = 0.0
var _blink_in: float = 2.0
var hero_id := ""
var hero_stage := 1
var _skill_t := -1.0
var _impact := 0.25
var _gather := 0.0
var _surge := 0.0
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
			match kind:
				"ember": mi.material_override = FigureLook.ember()
				"ghost": mi.material_override = FigureLook.ghost()
				"film": mi.material_override = FigureLook.film()
				_: mi.material_override = FigureLook.solid()
			if plan.ghost or kind != "solid":
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_meshes.append(mi)
			node = mi
		else:
			node = Node3D.new()
		node.name = name
		node.position = p["pos"]
		node.rotation_degrees = p["rot"]
		if int(p["from_phase"]) > 0:
			node.visible = false
			_phased.append({"node": node, "from": p["from_phase"]})
		var parent: Node3D = _pivot if p["parent"] == "" else _nodes[p["parent"]]
		parent.add_child(node)
		_nodes[name] = node
		if p["role"] != "":
			_animated.append({
				"node": node, "role": p["role"], "side": p["side"], "phase": p["phase"],
				"pos": node.position, "rot": node.rotation, "scale": node.scale,
			})
	advance(0.0)
	_box = bounds()


## Auf dem Spielfeld: heller Saum, dunkler Umriss und kräftigerer Schatten, damit sich
## auch die Knirpse vom Gras abheben. Nebelwesen bleiben, wie sie sind.
func set_field(on: bool) -> void:
	if is_ghost:
		return
	_on_field = on
	var from := FigureLook.solid() if on else FigureLook.solid_field()
	var to := FigureLook.solid_field() if on else FigureLook.solid()
	for mi in _meshes:
		if mi.material_override == from:
			mi.material_override = to
	if _shadow != null:
		_shadow.set_instance_shader_parameter("tint", _shadow_tint())


func _shadow_tint() -> Color:
	return GHOST_SHADOW if is_ghost else Color(GHOST_SHADOW, 0.55 if _on_field else 0.3)


## Hüllbox der sichtbaren Figur in Ruhehaltung, Füße im Ursprung (ohne Schatten und Ringe).
func bounds() -> AABB:
	var out := AABB()
	var first := true
	for mi in _meshes:
		if not mi.visible:
			continue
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
	if shared_shadow:
		return
	_shadow = _ground_mark(0, radius * (1.25 if is_ghost else 1.1), _shadow_tint())
	_shadow.position.y = SHADOW_HEIGHT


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
func perform_skill(toward: Vector3, delay: float) -> void:
	_skill_t = 0.0
	_impact = maxf(0.055, delay)
	_attack_t = -1.0
	_aim(toward)


func attack(toward: Vector3) -> void:
	if _skill_t >= 0.0 and _skill_t < _impact + 0.16:
		return
	_attack_t = 0.0
	_aim(toward)


func _aim(toward: Vector3) -> void:
	var local := toward - position
	local.y = 0.0
	if local.length_squared() > 0.0001:
		_attack_dir = local.normalized()
		# Ein Stück zur Kamera (+Z) gedreht, damit das Gesicht sichtbar bleibt.
		face(lerp_angle(atan2(local.x, local.z), 0.0, 0.22))
		rotation.y = _target_yaw
	_rest_in = REST_AFTER


## Kurzes Zucken bei Treffern. strength unter 1 für Nebensachen wie Brandschaden.
func hurt(strength: float = 1.0) -> void:
	# Ein schwaches Zucken unterbricht kein starkes.
	if _hurt_t >= 0.0 and strength < _hurt_strength:
		return
	_hurt_strength = strength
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


## Verpuffen: Funken, dann gibt sich die Figur selbst frei. quick überspringt das
## Schrumpfen und lässt nur die Funken (Massensterben, spart Zeichenaufrufe).
func vanish(quick: bool = false) -> void:
	if _vanish_t >= 0.0:
		return
	_vanish_t = 0.0
	hide_range()
	for extra: MeshInstance3D in [_bar, _dome, _roots, _crown, _halo] + _stars:
		if extra != null:
			extra.visible = false
	if is_inside_tree():
		FigurePoof.of(get_parent()).burst(_plan.accent, position, radius, height, is_ghost)
	if quick:
		visible = false
		queue_free()


func is_vanishing() -> bool:
	return _vanish_t >= 0.0


## Stärkung im Kampf, 1 bis MAX_BOOST: wächst, bekommt Leuchtsaum, Ring und kreisende Funken,
## ab 4 eine schwebende Krone, bei 5 dazu einen Lichtkranz und einen zweiten Ring.
func set_boost(level: int) -> void:
	var next := clampi(level, 1, BattleSim.MAX_BOOST)
	if next > boost:
		_hop_t = 0.0
	boost = next
	for mi in _meshes:
		mi.set_instance_shader_parameter("power", float(boost - 1) * 0.22)
	if boost > 1 and _boost_ring == null:
		_boost_ring = _ground_mark(2, radius * 1.7, Color(1.0, 0.86, 0.4, 0.9))
		_boost_ring.position.y = 0.06
	if _boost_ring != null:
		_boost_ring.visible = boost > 1
		var size := radius * (1.55 + 0.17 * boost)
		_boost_ring.scale = Vector3(size, 1.0, size)
		_boost_ring.set_instance_shader_parameter("tint", Color(1.0, 0.66, 0.2, 1.0) if boost >= 4 else Color(1.0, 0.86, 0.4, 0.9))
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

	if boost >= 4 and _crown == null:
		_crown = _extra(FigureLook.crown(), FigureLook.solid())
	if _crown != null:
		_crown.visible = boost >= 4
	if boost >= 5 and _halo == null:
		_halo = _extra(FigureLook.halo(), FigureLook.solid())
		_halo_ring = _ground_mark(2, radius * 3.1, Color(0.82, 0.86, 1.0, 0.85))
		_halo_ring.position.y = 0.052
	if _halo != null:
		_halo.visible = boost >= 5
		_halo_ring.visible = boost >= 5
	_place_extras()


## Restschild von 0 bis 1: Kuppel um die Figur und Streifen am Lebensbalken.
func set_shield(ratio: float) -> void:
	var next := clampf(ratio, 0.0, 1.0)
	if is_equal_approx(next, shield_ratio):
		return
	shield_ratio = next
	if _dome == null:
		if shield_ratio <= 0.0:
			return
		_dome = _extra(FigureLook.shield_mesh(), FigureLook.shield())
		var wide := radius * 1.18
		var tall := maxf(_box.size.y * 0.6, radius)
		_dome.scale = Vector3(wide, tall, wide)
		_dome.position.y = maxf(_box.get_center().y, tall * 0.55)
	_dome.visible = shield_ratio > 0.0 and _vanish_t < 0.0
	_dome.set_instance_shader_parameter("strength", shield_ratio)
	_update_bar()


## "wurzel" (Wurzeln am Boden), "betaeubt" (Sterne über dem Kopf) oder "" für frei.
func set_stun(kind: String) -> void:
	if kind == stun_kind:
		return
	stun_kind = kind
	if kind == "wurzel" and _roots == null:
		_roots = _extra(FigureLook.roots(), FigureLook.solid())
		var size := radius * 0.95
		_roots.scale = Vector3(size, minf(size * 0.8, height * 0.32), size)
	if kind == "betaeubt" and _stars.is_empty():
		for i in 3:
			_stars.append(_extra(FigureLook.sparkle(Color(1.0, 0.86, 0.3)), FigureLook.solid()))
	if _roots != null:
		_roots.visible = kind == "wurzel" and _vanish_t < 0.0
	for star in _stars:
		star.visible = kind == "betaeubt" and _vanish_t < 0.0
	_place_extras()


func cast_spell() -> void:
	_release = 1.0


## Phase eines Bosses (1 bis 4): zeigt zusätzliche Teile, ab 3 glüht er im Zorn.
func set_phase(value: int) -> void:
	if value == phase:
		return
	var rises := phase >= 1 and value > phase
	phase = value
	for entry in _phased:
		(entry["node"] as Node3D).visible = phase >= int(entry["from"])
	if _nodes.has("frost"):
		part_node("frost").visible = value == 2
	var rage := 1.0 if phase >= 3 else (0.3 if phase == 2 else 0.0)
	if _nodes.has("regalia") or _nodes.has("silk") or _nodes.has("turbine") or _nodes.has("frost"):
		rage *= 0.18
	for mi in _meshes:
		mi.set_instance_shader_parameter("rage", rage)
	if rises:
		_roar_t = 0.0


## Lebensbalken: erscheint erst, wenn die Figur verletzt ist.
func set_health(ratio: float) -> void:
	_health = clampf(ratio, 0.0, 1.0)
	_update_bar()


## Zuletzt angezeigter Lebensanteil.
func health() -> float:
	return _health


func _update_bar() -> void:
	var broken_shield := shield_ratio < 1.0 and _dome != null
	if _health >= 1.0 and not broken_shield and _bar == null:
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
	_bar.visible = (_health < 1.0 or broken_shield) and _health > 0.0 and _vanish_t < 0.0
	_bar.set_instance_shader_parameter("shield", shield_ratio)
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
	# Bodenzeichen entstehen erst im ersten Bild: die Oberfläche färbt für Silhouetten
	# alle Teile direkt nach dem Einhängen um und machte aus ihnen sonst schwarze Quadrate.
	if not _grounded and _plan != null:
		_grounded = true
		_add_shadow()
	advance(delta)


func _extra(mesh: Mesh, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


## Krone, Lichtkranz und Betäubungssterne folgen der Figur, ohne mit ihr zu wackeln.
func _place_extras() -> void:
	var tall := _box.end.y * (1.0 + BOOST_GROWTH * (boost - 1))
	if _crown != null and _crown.visible:
		var wide := clampf(radius * 0.5, 0.17, 0.4)
		_crown.position = Vector3(0, tall + 0.14 + sin(_clock * 2.0) * 0.04, 0)
		_crown.scale = Vector3.ONE * wide * (1.15 if boost >= 5 else 1.0)
		_crown.rotation.y = _clock * 0.9
	if _halo != null and _halo.visible:
		_halo.position = Vector3(0, tall * 0.55 + sin(_clock * 1.6) * 0.06, 0)
		_halo.scale = Vector3.ONE * radius * 1.65
		_halo.rotation.y = -_clock * 1.1
	for i in _stars.size():
		var star := _stars[i]
		if not star.visible:
			continue
		var a := _clock * 4.0 + TAU * i / _stars.size()
		var r := clampf(radius * 0.75, 0.25, 0.9)
		star.position = Vector3(cos(a) * r, _box.end.y + 0.12 + sin(a * 2.0) * 0.05, sin(a) * r * 0.6)
		star.rotation = Vector3(-0.6, -rotation.y, a)
		star.scale = Vector3.ONE * clampf(radius * 0.42, 0.16, 0.34)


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

	_release = move_toward(_release, 0.0, delta * 1.52)
	_orbit_angle += delta * (0.9 + casting * 1.3 + _release * 2.4) * (1.45 if phase >= 3 else 1.0) * (0.34 if calm_motion else 1.0)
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

	if stun_kind == "betaeubt":
		roll += sin(_clock * 4.0) * 0.09
		lean -= 0.07

	var power := 0.34 if calm_motion else 1.0
	if rushing:
		lean += 0.22 * power
		offset.y += 0.15 * power
	if casting > 0.0 or _release > 0.0:
		lean += (_release * 0.33 - casting * 0.17) * power
		offset.y += (casting * 0.18 + sin(_release * PI) * 0.17) * power
		flash = _release * 0.23 * power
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

	# Die Pose folgt der sichtbaren Flugzeit, auch bei beschleunigtem Kampf.
	_gather = 0.0
	_surge = 0.0
	if _skill_t >= 0.0:
		_skill_t += delta
		_gather = _pulse(_skill_t, 0.0, _impact * 1.15) * power
		_surge = _pulse(_skill_t, _impact * 0.68, _impact + 0.51) * power
		flash = maxf(flash, _gather * 0.17)
		if _skill_t >= _impact + 0.51:
			_skill_t = -1.0

	if not hero_id.is_empty():
		var load_up := _gather + windup * power * 0.32
		var force := _surge + strike * power * 0.39
		var sway := sin(_clock * 2.4) * power
		match hero_id:
			"moosling", "kiesling", "frostling", "schuerfling":
				offset.y += load_up * height * 0.153
				lean += force * 0.228 - load_up * 0.254
				squash.y *= 1.0 - force * 0.15
			"glutfunk", "zunderling", "russling":
				lean -= force * 0.368
				roll += load_up * 0.17
				offset.z += (load_up * 0.08 - force * 0.129) * height
			"falkling", "flammling", "leuchtling", "segling":
				offset.y += (load_up * 0.33 + force * 0.076) * height
				lean += force * 0.32 - load_up * 0.22
				roll += 0.06 * sway + force * 0.31
				offset.z += force * 0.29 * height
			"troepfling", "wogling", "perling":
				spin += 0.105 * sway + load_up * 0.436 - force * 0.255
				roll += 0.05 * sway + force * 0.155
				offset.y += (force * 0.18 + load_up * 0.085) * height
			"pilzling", "pusteling", "taktling", "glimmer":
				offset.y += (force * 0.189 + load_up * 0.095) * height
				spin += 0.097 * sway + force * 0.428 - load_up * 0.34
				squash.x *= 1.0 + load_up * 0.133
			"rankling", "klettling", "wolkling", "zirpel", "kristalling":
				offset.z += (force * 0.194 - load_up * 0.147) * height
				lean += force * 0.242 - load_up * 0.21
				offset.y += 0.15 * load_up * height

	if _hurt_t >= 0.0:
		_hurt_t += delta
		var k := _hurt_t / HURT_TIME
		if k >= 1.0:
			_hurt_t = -1.0
		else:
			var hit := 1.0 - k
			var strength := (0.3 if calm_motion else 1.0) * _hurt_strength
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

	if _roar_t >= 0.0:
		_roar_t += delta
		var k := _roar_t / ROAR_TIME
		if k >= 1.0:
			_roar_t = -1.0
		else:
			var swell := sin(k * PI)
			size *= 1.0 + 0.2 * swell
			offset.x += sin(_roar_t * 60.0) * 0.06 * swell * (0.2 if calm_motion else 1.0)
			lean -= 0.18 * swell
			flash = maxf(flash, (1.0 - k) * (0.1 if calm_motion else 0.28))

	size *= (1.0 + BOOST_GROWTH * (boost - 1)) * _plan.scale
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
	shadow_size = radius * (1.25 if is_ghost else 1.1) * lifted * clampf(size / _plan.scale, 0.0, 1.4)
	if _shadow != null:
		_shadow.scale = Vector3(shadow_size, 1.0, shadow_size)
	_place_extras()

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
	var energy := 0.28 if calm_motion else 1.0
	var flourish := (casting - _release * 0.7) * energy
	var burst := _surge + strike * energy * 0.46
	var fan := burst + _gather * 0.47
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
				# Freude: große Augen. Treffer: kurzes Zusammenzucken. Betäubt: halb zu.
				var open := lerpf(lid, 1.12, happy)
				if stun_kind == "betaeubt":
					open = 0.3
				elif _hurt_t >= 0.0 and _hurt_strength >= 1.0:
					open = 0.55
				node.scale = Vector3(1.0 + 0.1 * happy, open * (1.0 + 0.12 * windup), 1.0)
			"head":
				node.rotation = rot + Vector3(
					head_pitch - _gather * 0.26 + _surge * ( -0.37 if hero_id in ["glutfunk", "zunderling"] else 0.14) + sin(_clock * 1.7 + phase) * 0.035 + strike * 0.22 - windup * 0.18 - happy * 0.15,
					sin(_clock * 0.8 + phase) * 0.09 * (1.0 - _walk),
					sin(_clock * 1.1 + phase) * 0.045)
				node.position = pos + Vector3(0, sin(_clock * 2.6 - 0.6) * 0.008, 0)
			"leg":
				var swing := sin(_gait + phase) * 0.7 * _walk
				node.rotation = rot + Vector3(swing - strike * 0.3, 0, 0)
				node.position = pos + Vector3(0, maxf(0.0, cos(_gait + phase)) * 0.05 * _walk, 0)
			"arm":
				var idle := sin(_clock * 2.1 + phase) * 0.07
				var up := _gather * 1.75 + _surge * 0.56 + windup * 1.3 + happy * (1.9 + 0.4 * sin(_clock * 14.0))
				node.rotation = rot + Vector3(
					sin(_gait + phase) * 0.6 * _walk - strike * 1.5 + windup * 0.7 - _surge * 1.01,
					side * claw_spread,
					side * (idle + up))
			"bough", "fan", "prism", "frill":
				var idle := sin(_clock * 2.56 + phase + 0.26 * side) * energy
				var open := 0.163 if a.role == "fan" else 0.295
				node.rotation = rot + Vector3(0.074 * idle + 0.22 * burst,
						side * (0.091 * idle + 0.286 * fan), side * (0.071 * idle + open * (_gather - burst)))
			"heart", "gills", "spout":
				var wave := sin(_clock * 3.2 + phase) * energy
				var growth := 1.0 + wave * 0.061 + 0.23 * fan
				if a.role == "spout":
					node.scale.y = 0.92 + 0.244 * wave + 0.451 * burst
				elif a.role == "gills":
					node.rotation.y = _orbit_angle * 0.28 + burst * 0.53
				else:
					node.scale = Vector3.ONE * growth
			"pincer":
				node.rotation.y = side * (0.116 * sin(_clock * 3.3) * energy + 0.51 * (_gather - burst))
			"sunwheel":
				node.rotation.z = _orbit_angle * 0.56 + fan * 1.044
			"pendulum":
				node.rotation.z = sin(_clock * 3.45) * 0.63 * energy + burst * 0.47
			"sail", "flipper":
				var glide := sin(_clock * 2.79) * energy
				node.rotation = rot + Vector3(glide * 0.21, side * 0.22 * burst, side * (0.304 * glide + 0.64 * (_gather - burst)))
			"fluke":
				node.rotation.x = sin(_clock * 2.79 - 1.136) * 0.44 * energy + 0.71 * burst
			"hoof":
				node.rotation.x = sin(_gait + phase) * 0.63 * _walk
				node.position.y = pos.y + maxf(0, cos(_gait + phase)) * _walk * 0.17
			"breaker", "conductor":
				var strength := 1.38 if a.role == "breaker" else 0.77
				node.rotation = rot + Vector3(-flourish * strength + sin(_clock * 2.35 + side) * 0.16, -side * flourish * 0.35,
						side * (sin(_clock * 1.9 + side) * 0.13 + flourish * 0.81))
			"mantle":
				var sweep := sin(_clock * 2.74 + phase) * 0.19 * energy
				node.rotation = rot + Vector3(0, side * (0.19 + sweep + flourish * 0.55), side * (sweep + flourish * 0.62))
			"fin":
				node.rotation = rot + Vector3(0, side * (0.28 if rushing else 0.0), side * (0.12 if rushing else sin(_clock * 3.1) * 0.42 * energy))
			"stream":
				node.rotation = rot + Vector3(sin(_clock * 4.3 + phase) * 0.17, sin(_clock * 3.7 + side) * 0.26, 0) * energy
			"jet":
				node.scale.y = 1.0 + energy * (0.23 * sin(_clock * 4.9 + side) + 0.4 * casting)
			"pulse":
				node.scale = Vector3.ONE * (1.0 + energy * (sin(_clock * 3.42) * 0.086 + casting * 0.21 + _release * 0.37))
			"lantern":
				node.position = pos + Vector3(0.04 * sin(_clock * 3), 0.025 * cos(_clock * 6), 0.052 * sin(_clock * 4.2)) * energy
				node.rotation.z = sin(_clock * 3) * 0.34 * energy
			"dial":
				node.rotation.z = rot.z + _orbit_angle * side * 0.61
			"cyclone":
				node.rotation.y = rot.y - _orbit_angle * 3.4
			"wing":
				var rate := 26.0 if phase > 0.5 else 3.2
				var amp := 0.5 if phase > 0.5 else 0.22
				if strike > 0.0 or happy > 0.0:
					rate = maxf(rate, 16.0)
					amp = maxf(amp, 0.45)
				node.rotation = rot + Vector3(0, 0, side * (sin(_clock * rate) * amp * energy + 0.73 * _gather - 0.378 * _surge))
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
				node.rotation = rot + Vector3(0, _orbit_angle + phase + strike * 0.6, 0)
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
				node.scale = Vector3(2.0 - f, f + 0.35 * strike + _surge * 0.61, 2.0 - f) * (a["scale"] as Vector3)
				node.rotation = rot + Vector3(sin(_clock * 5.0 + phase) * 0.08, 0, sin(_clock * 6.3 + phase) * 0.1)
			"wobble":
				var sway := 0.05 * sin(_clock * 2.7 + phase)
				node.scale = Vector3(1.0 + sway, 1.0 - sway, 1.0 + sway * 0.5) * (a["scale"] as Vector3)
			"mouth":
				node.scale = Vector3(1.0 + 0.3 * happy, 1.0 + 1.2 * maxf(happy, maxf(strike, _surge)), 1.0)
