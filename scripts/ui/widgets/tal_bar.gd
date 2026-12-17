class_name TalBar
extends Control
## Füllbalken mit optionaler Vorschau (heller Anteil hinter dem Wert), zum Beispiel "nach dem Levelaufstieg".

var value: float = 0.0:
	set(v):
		value = clampf(v, 0.0, 1.0)
		queue_redraw()
var preview: float = 0.0:
	set(v):
		preview = clampf(v, 0.0, 1.0)
		queue_redraw()
var top: Color = Color("ffe07c"):
	set(v):
		top = v
		queue_redraw()
var bottom: Color = Color("d98a22"):
	set(v):
		bottom = v
		queue_redraw()

var _track := TalTheme.inset(10.0)
var _fill := TalStyle.new()
var _ghost := TalStyle.new()


func _init(height: float = 20.0, width: float = 200.0) -> void:
	custom_minimum_size = Vector2(width, height)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for style: TalStyle in [_fill, _ghost]:
		style.rim = 0.0
		style.radius = 8.0
		style.edge = Color(0, 0, 0, 0.45)
	_fill.gloss = 0.35


func set_colors(color: Color) -> void:
	top = color.lightened(0.3)
	bottom = color.darkened(0.15)


## Gleitet zum neuen Wert; ohne Baum oder bei ruhiger Bewegung springt er.
func glide(target: float, seconds: float = 0.35) -> void:
	if not is_inside_tree() or TalSettings.calm():
		value = target
		return
	create_tween().tween_property(self, "value", clampf(target, 0.0, 1.0), seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var item := get_canvas_item()
	_track.draw(item, rect)
	var inner := rect.grow(-2.0)
	if preview > value:
		_ghost.face_top = Color(GHOST, 0.85)
		_ghost.face_bottom = Color(GHOST, 0.65)
		_draw_part(item, _ghost, inner, preview)
	if value > 0.0:
		_fill.face_top = top
		_fill.face_bottom = bottom
		_draw_part(item, _fill, inner, value)


const GHOST := Color("b6f07a")


func _draw_part(item: RID, style: TalStyle, inner: Rect2, share: float) -> void:
	var width := maxf(inner.size.x * share, minf(inner.size.y, inner.size.x))
	style.draw(item, Rect2(inner.position, Vector2(width, inner.size.y)))
