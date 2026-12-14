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
var spring: ValleySpring


func build(p_map: MapData) -> void:
	map = p_map
	layout = ValleyLayout.new(map)
	var stage := ValleyStage.new(self, layout, low_detail, calm_motion)
	ValleyBackdrop.build(stage)
	var ground := _ground(stage)
	for i in map.slots.size():
		var circle := SlotCircle.new()
		add_child(circle)
		circle.build(stage, map.slots[i], i)
		slots.append(circle)
	spring = ValleySpring.new()
	add_child(spring)
	spring.build(stage)
	ValleyWater.build(stage)
	ValleyLandmarks.build(stage)
	ValleyFlora.build(stage)
	match layout.theme.kind:
		ValleyTheme.Kind.GORGE:
			ValleyGorge.build(stage)
		ValleyTheme.Kind.MOONGROVE:
			ValleyMoongrove.build(stage)
	stage.flush()
	var pools := stage.pool_map()
	if pools != null:
		ground.set_shader_parameter("pool_map", pools)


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
