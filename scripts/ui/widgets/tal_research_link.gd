class_name TalResearchLink
extends Control
## Verbindung zwischen zwei Forschungsknoten: füllt sich von oben, je näher die Voraussetzung ist.

const WIDTH := 22.0

var value: float = 0.0:
	set(v):
		value = clampf(v, 0.0, 1.0)
		queue_redraw()

var _track := TalTheme.inset(8.0)
var _fill := TalStyle.new()
var _tween: Tween


func _init(height: float = 46.0) -> void:
	custom_minimum_size = Vector2(WIDTH, height)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fill.rim = 0.0
	_fill.radius = 6.0
	_fill.face_top = TalTheme.MESSING_HELL
	_fill.face_bottom = TalTheme.MESSING
	_fill.edge = Color(0, 0, 0, 0.45)


## Gleitet zum neuen Füllstand; ohne Baum oder bei ruhiger Bewegung springt er.
func fill(target: float, animate: bool) -> void:
	if _tween != null:
		_tween.kill()
	if not animate or not is_inside_tree() or TalSettings.calm():
		value = target
		return
	_tween = create_tween()
	_tween.tween_property(self, "value", clampf(target, 0.0, 1.0), 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var item := get_canvas_item()
	# Ein Stück in die Knoten hinein, damit die Verbindung sichtbar anschließt.
	var rect := Rect2(0.0, -6.0, size.x, size.y + 12.0)
	_track.draw(item, rect)
	if value > 0.0:
		var inner := rect.grow(-4.0)
		_fill.draw(item, Rect2(inner.position, Vector2(inner.size.x, maxf(inner.size.y * value, inner.size.x))))
