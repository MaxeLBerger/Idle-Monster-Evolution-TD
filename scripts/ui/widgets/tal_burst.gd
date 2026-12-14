class_name TalBurst
extends Control
## Gezeichnete Feier: drehende Lichtstrahlen, Leuchthof und aufsteigende Funken.

var color: Color = Color("ffe08a")
## Halbmesser der Strahlen.
var radius: float = 420.0
var rays: int = 14
var sparks: int = 46
var strength: float = 1.0:
	set(v):
		strength = v
		queue_redraw()
## Mittelpunkt relativ zur Größe.
var center: Vector2 = Vector2(0.5, 0.5)
## Zieht die Funken zur Mitte (Ritual) statt sie steigen zu lassen.
var gather: bool = false
var ring: bool = false

var _time: float = 0.0
var _glow: GradientTexture2D


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta * (0.35 if TalSettings.calm() else 1.0)
	queue_redraw()


func _draw() -> void:
	var mid := size * center
	if strength <= 0.0:
		return
	for i in rays:
		var angle := TAU * i / rays + _time * 0.22
		var half := TAU / rays * (0.22 if i % 2 == 0 else 0.14)
		var reach := radius * (1.0 if i % 2 == 0 else 0.78)
		draw_polygon(
			PackedVector2Array([mid, mid + Vector2.from_angle(angle - half) * reach, mid + Vector2.from_angle(angle + half) * reach]),
			PackedColorArray([Color(color, 0.34 * strength), Color(color, 0.0), Color(color, 0.0)]))
	_halo(mid, radius * 0.55, Color(color, 0.55 * strength))
	if ring:
		for k in 2:
			var r := radius * (0.52 + 0.12 * k)
			draw_arc(mid, r, 0, TAU, 72, Color(color, 0.55 * strength), 2.5, true)
			for i in 12:
				var a := TAU * i / 12.0 + _time * (0.3 if k == 0 else -0.22)
				var p := mid + Vector2.from_angle(a) * r
				_diamond(p, 7.0 - k * 2.0, Color(color.lightened(0.3), 0.9 * strength))
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for i in sparks:
		var phase := fposmod(_time * rng.randf_range(0.14, 0.36) + rng.randf(), 1.0)
		var angle := rng.randf() * TAU
		var far := radius * rng.randf_range(0.25, 0.95)
		var p := mid + Vector2.from_angle(angle) * far
		if gather:
			p = mid + Vector2.from_angle(angle + phase * 1.6) * far * (1.0 - phase)
		else:
			p += Vector2(sin(_time * 1.3 + i) * 12.0, -phase * radius * 0.5 + radius * 0.2)
		var fade := sin(phase * PI)
		_diamond(p, rng.randf_range(2.5, 6.5) * fade, Color(color.lightened(0.45), fade * strength))


func _diamond(p: Vector2, r: float, c: Color) -> void:
	if r < 0.6:
		return
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r * 1.5), p + Vector2(r, 0), p + Vector2(0, r * 1.5), p + Vector2(-r, 0)]), c)


func _halo(mid: Vector2, r: float, c: Color) -> void:
	if _glow == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0)])
		_glow = GradientTexture2D.new()
		_glow.gradient = gradient
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(0.5, 0.5)
		_glow.fill_to = Vector2(1.0, 0.5)
		_glow.width = 256
		_glow.height = 256
	draw_texture_rect(_glow, Rect2(mid - Vector2(r, r), Vector2(r, r) * 2.0), false, c)
