class_name TalSafeArea
extends MarginContainer
## Hält Inhalte von Kerben und runden Ecken fern. Alles, was man antippt, liegt darin.

const PADDING := 18.0


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	get_viewport().size_changed.connect(_apply)
	_apply()


## Ränder (links, oben, rechts, unten) in Oberflächen-Einheiten.
## window und safe in Bildschirmpixeln, canvas ist die sichtbare Fläche der Oberfläche.
static func margins(window: Vector2, safe: Rect2, canvas: Vector2) -> Vector4:
	var out := Vector4(PADDING, PADDING, PADDING, PADDING)
	if window.x <= 0.0 or window.y <= 0.0 or safe.size.x <= 0.0 or safe.size.y <= 0.0:
		return out
	var scale := canvas.x / window.x
	out.x = maxf(PADDING, safe.position.x * scale)
	out.y = maxf(PADDING, safe.position.y * scale)
	out.z = maxf(PADDING, (window.x - safe.end.x) * scale)
	out.w = maxf(PADDING, (window.y - safe.end.y) * scale)
	return out


func _apply() -> void:
	if not is_inside_tree():
		return
	var safe := Rect2()
	# Auf dem PC meldet der Bildschirm die Fläche ohne Taskleiste, das hat mit dem Fenster nichts zu tun.
	if OS.has_feature("mobile"):
		var r := DisplayServer.get_display_safe_area()
		safe = Rect2(r.position, r.size)
	var m := margins(Vector2(DisplayServer.window_get_size()), safe, get_viewport().get_visible_rect().size)
	add_theme_constant_override("margin_left", int(m.x))
	add_theme_constant_override("margin_top", int(m.y))
	add_theme_constant_override("margin_right", int(m.z))
	add_theme_constant_override("margin_bottom", int(m.w))
