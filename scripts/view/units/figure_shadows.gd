class_name FigureShadows
extends MultiMeshInstance3D
## Die weichen Bodenschatten aller Nebelwesen in einem Zeichenaufruf. Sie haben alle
## dieselbe Farbe, deshalb reichen Lage und Größe je Wesen.

const CAPACITY := 256


func _init() -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = FigureLook.ground_quad()
	multi.instance_count = CAPACITY
	multi.visible_instance_count = 0
	multi.custom_aabb = AABB(Vector3(-60, -1, -60), Vector3(120, 2, 120))
	multimesh = multi
	material_override = FigureLook.ground(0)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	set_instance_shader_parameter("tint", UnitFigure.GHOST_SHADOW)
	visible = false


## Legt je sichtbarer Figur einen Schatten unter ihre Füße.
func show_under(figures: Array[UnitFigure]) -> void:
	var count := 0
	for figure in figures:
		if count >= CAPACITY or not figure.visible:
			continue
		var size := figure.shadow_size * figure.scale.x
		var at := figure.position + Vector3(0, UnitFigure.SHADOW_HEIGHT, 0)
		multimesh.set_instance_transform(count, Transform3D(Basis.from_scale(Vector3(size, 1.0, size)), at))
		count += 1
	multimesh.visible_instance_count = count
	visible = count > 0
