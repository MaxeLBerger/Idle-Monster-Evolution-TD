class_name ValleyView
extends Node3D
## Das Quelltal: Gelände, Weg, Bauplätze, Quelle, Nebeltor, Bewuchs, Himmel und Licht.
## Alles entsteht beim Aufbau per Code aus der Karte, für beliebige Wegpunkte.

## Weniger Halme und Funken, kein SSAO. Vor build() setzen.
static var low_detail: bool = OS.has_feature("mobile")
## "Ruhige Bewegung": Wind, Schwebendes und Blitzen gedämpft. Vor build() setzen.
static var calm_motion: bool = false

var map: MapData
var layout: ValleyLayout
var slots: Array[SlotCircle] = []
var rubble_nodes: Dictionary = {}
var spring: ValleySpring


func build(p_map: MapData, restored := false, finale := false) -> void:
	map = p_map
	layout = ValleyLayout.new(map)
	var stage := ValleyStage.new(self, layout, low_detail, calm_motion)
	ValleyBackdrop.build(stage)
	var scene := CampaignLandscape.new()
	var deck := CampaignLandscape.DECKS.has(map.biome)
	var ground: ShaderMaterial
	if not deck:
		ground = _ground(stage)
	rubble_nodes.clear()
	for i in map.slots.size():
		var circle := SlotCircle.new()
		add_child(circle)
		circle.build(stage, map.slots[i], i)
		slots.append(circle)
		if String(map.slot_special(i).get("kind", "")) == "rubble":
			_add_rubble(stage, i, map.slots[i])
	spring = ValleySpring.new()
	add_child(spring)
	spring.build(stage)
	if map.id in ["quellwiese", "wasserfallklamm"]:
		ValleyWater.build(stage)
	if deck:
		ValleyLandmarks.gates(stage)
	else:
		ValleyLandmarks.build(stage)
		if map.biome != "grotte":
			ValleyFlora.build(stage)
		match map.biome:
			"klamm": ValleyGorge.build(stage)
			"mondhain": ValleyMoongrove.build(stage)
	ValleyCampaignDecor.build(stage, restored)
	scene.finale = finale
	scene.build(stage, restored)
	if CampaignHeights.BIOMES.has(map.biome):
		CampaignHeights.new().build(stage, restored)
	else:
		CampaignLife.new().build(stage, restored)
	if deck:
		ground = scene.surface_mat
	stage.flush()
	var pools := stage.pool_map()
	if pools != null:
		ground.set_shader_parameter("pool_map", pools)


func clear_rubble(slot: int) -> void:
	if not rubble_nodes.has(slot):
		return
	var node: Node3D = rubble_nodes[slot]
	rubble_nodes.erase(slot)
	if is_instance_valid(node):
		node.queue_free()


func _add_rubble(stage: ValleyStage, slot: int, p: Vector2) -> void:
	var holder := Node3D.new()
	holder.position = Vector3(p.x, 0.0, p.y)
	add_child(holder)
	var rock := MeshInstance3D.new()
	rock.mesh = ValleyProps.rock(500 + slot, true)
	rock.material_override = stage.prop_mat
	rock.scale = Vector3.ONE * 0.92
	holder.add_child(rock)
	rubble_nodes[slot] = holder


## -1 hebt die Markierung auf. picking zeigt an, dass gerade ein Monster gewählt ist.
func highlight_slots(hovered: int, occupied: Array, picking: bool) -> void:
	for i in slots.size():
		var state := SlotCircle.State.IDLE
		if picking and not occupied.has(i):
			state = SlotCircle.State.HOVERED if i == hovered else SlotCircle.State.FREE
		slots[i].set_state(state)


## Punkte, die die Kamera mit ins Bild nehmen soll: Quelle und Nebeltor.
func landmarks() -> PackedVector3Array:
	var out := PackedVector3Array()
	if layout == null:
		return out
	var reach := layout.spring_radius * 0.6
	for offset: Vector2 in [Vector2(reach, 0), Vector2(-reach, 0), Vector2(0, reach), Vector2(0, -reach)]:
		var p := layout.spring + offset
		out.append(Vector3(p.x, 0.0, p.y))
	out.append(Vector3(layout.gate.x, 1.5, layout.gate.y))
	for extra in layout.extra_gates:
		var pos: Vector2 = extra.pos
		out.append(Vector3(pos.x, 1.5, pos.y))
	return out


## Kraft der Quelle von 1 (heil) bis 0, zum Beispiel aus den verbliebenen Leben.
func set_spring_strength(ratio: float) -> void:
	spring.set_strength(ratio)


## Kurzes Aufleuchten der Quelle.
func flash_spring() -> void:
	spring.flash()


func _ground(stage: ValleyStage) -> ShaderMaterial:
	var area := ValleyGround.AREA
	var params := {
		"field_map": ValleyGround.field_map(layout),
		"spring_pos": layout.spring,
		"spring_scale": layout.spring_radius / ValleyLayout.SPRING_RADIUS,
		"calm_rect": Vector4(layout.field.position.x, layout.field.position.y, layout.field.size.x, layout.field.size.y),
		"map_rect": Vector4(area.position.x, area.position.y, area.size.x, area.size.y),
	}
	params.merge(layout.theme.ground)
	var mat := stage.material("ground", params)
	stage.add(ValleyGround.terrain(layout), mat)
	return mat
