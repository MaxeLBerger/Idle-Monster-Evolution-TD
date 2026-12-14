class_name TalSummonRitual
extends Control
## Gezeichnetes Quell-Ritual für Altar, Beschwörung und Enthüllung:
## Wasserwellen, Runenkreise, sinkende Kristalle, Seltenheits-Omen und Lichtsäule.

enum Mode { IDLE, RITUAL, REVEAL }
enum Layer { ALL, BACK, FRONT }

const QUELL_FARBE := Color("4fb8c9")
const QUELL_LICHT := Color("9ff0e4")
const SPARK_COUNT := 54
const ELLIPSE_STEPS := 48

var mode: int = Mode.IDLE:
	set(v):
		mode = v
		queue_redraw()
var layer: int = Layer.ALL:
	set(v):
		layer = v
		queue_redraw()
var progress: float = 0.0:
	set(v):
		progress = clampf(v, 0.0, 1.0)
		queue_redraw()
var target_rarity: int = 0:
	set(v):
		target_rarity = clampi(v, 0, 3)
		queue_redraw()
var crystal_count: int = 1:
	set(v):
		crystal_count = maxi(v, 1)
		queue_redraw()
var base_color: Color = Color("8fe6dc"):
	set(v):
		base_color = v
		queue_redraw()
var accent_color: Color = Color("b99bff"):
	set(v):
		accent_color = v
		queue_redraw()
var center: Vector2 = Vector2(0.5, 0.5)
var radius: float = 360.0
var strength: float = 1.0:
	set(v):
		strength = maxf(v, 0.0)
		queue_redraw()

var _time: float = 0.0
var _seeds: PackedFloat32Array = PackedFloat32Array()
var _ellipse_pts: PackedVector2Array = PackedVector2Array()
static var _glow_tex: GradientTexture2D


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ellipse_pts.resize(ELLIPSE_STEPS + 1)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7331
	_seeds.resize(SPARK_COUNT * 4)
	for i in _seeds.size():
		_seeds[i] = rng.randf()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var factor := 0.32 if TalSettings.calm() else 1.0
	_time += delta * factor
	queue_redraw()


## Aktuell erreichte Seltenheitsstufe während des Rituals (Omen-Anstieg 0..target_rarity).
static func omen_tier(p: float, rarity: int) -> int:
	var thresholds: Array[float] = [0.26, 0.44, 0.60, 0.74]
	var reached := -1
	for r in mini(rarity + 1, thresholds.size()):
		if p >= thresholds[r]:
			reached = r
	return reached


## Aktuelle Ritualfarbe: beginnt im Quell-Türkis und steigt Stufe für Stufe zur Seltenheit auf.
static func omen_color(p: float, rarity: int) -> Color:
	if p < 0.24:
		return QUELL_FARBE.lerp(QUELL_LICHT, p / 0.24 * 0.5)
	var thresholds: Array[float] = [0.26, 0.44, 0.60, 0.74]
	var current := QUELL_LICHT
	for r in mini(rarity + 1, thresholds.size()):
		var start := thresholds[r] - 0.06
		var t := clampf((p - start) / 0.10, 0.0, 1.0)
		current = current.lerp(TalInfo.RARITY_COLORS[r], t)
	return current


func _draw() -> void:
	if strength <= 0.001 or size.x < 4.0 or size.y < 4.0:
		return
	var mid := size * center
	match mode:
		Mode.IDLE:
			_draw_idle(mid)
		Mode.RITUAL:
			_draw_ritual(mid)
		Mode.REVEAL:
			_draw_reveal(mid)


func _draw_idle(mid: Vector2) -> void:
	var mix := base_color.lerp(accent_color, 0.45 + 0.2 * sin(_time * 1.4))
	_halo(mid, radius * 0.68, Color(mix, 0.34 * strength))
	_halo(mid + Vector2(0, radius * 0.16), radius * 0.42, Color(QUELL_LICHT, 0.24 * strength))
	_draw_rays(mid, radius * 0.92, 12, _time * 0.16, Color(mix, 0.22 * strength))
	# Sanfte Quellwellen unter dem Altarbecken.
	var basin := mid + Vector2(0, radius * 0.24)
	for i in 3:
		var phase := fposmod(_time * 0.28 + i / 3.0, 1.0)
		var rx := lerpf(radius * 0.18, radius * 0.56, phase)
		var ry := rx * 0.30
		var alpha := sin(phase * PI) * 0.38 * strength
		_draw_ellipse_arc(basin, Vector2(rx, ry), Color(QUELL_LICHT, alpha), 2.2)
	_draw_rune_ring(mid, radius * 0.56, 10, _time * 0.22, Color(mix.lightened(0.22), 0.52 * strength), 2.0, false)
	_draw_rune_ring(mid, radius * 0.43, 6, -_time * 0.16, Color(QUELL_LICHT, 0.34 * strength), 1.6, false)
	_draw_sparks(mid, radius * 0.88, mix, false, 0.65 * strength)


func _draw_ritual(mid: Vector2) -> void:
	var p := progress
	var color := omen_color(p, target_rarity)
	var spin_boost := p * p * (1.2 if TalSettings.calm() else 4.6)
	var spin := _time * 0.4 + spin_boost
	var basin := mid + Vector2(0, radius * 0.13)
	var draw_back := layer != Layer.FRONT
	var draw_front := layer != Layer.BACK

	if draw_back:
		# 1. Tiefer Quell-Leuchthof und rotierende Strahlenkrone hinter dem Altar.
		var aura_scale := lerpf(0.58, 1.30, ease(p, 0.6))
		_halo(mid, radius * aura_scale, Color(color, (0.40 + 0.42 * p) * strength))
		_halo(basin, radius * 0.50, Color(QUELL_LICHT, (0.30 + 0.35 * sin(p * PI)) * strength))
		var ray_count := 12 + target_rarity * 4
		_draw_rays(mid, radius * lerpf(0.78, 1.44, p), ray_count, spin * 0.45, Color(color.lightened(0.2), (0.24 + 0.36 * p) * strength))

		# 2. Magische Runenkreise & Sterngeometrie um den Altar.
		var ring_grow := lerpf(0.72, 1.06, clampf(p / 0.45, 0.0, 1.0))
		var outer_r := radius * 0.72 * ring_grow
		var inner_r := radius * 0.50 * ring_grow
		_draw_rune_ring(mid, outer_r, 12, spin, Color(color.lightened(0.25), (0.48 + 0.5 * p) * strength), 3.0, true)
		_draw_rune_ring(mid, inner_r, 8, -spin * 1.35, Color(QUELL_LICHT.lerp(color, p), (0.42 + 0.5 * p) * strength), 2.2, false)
		if p > 0.28:
			var star_alpha := clampf((p - 0.28) / 0.25, 0.0, 1.0) * 0.62 * strength
			_draw_star_compass(mid, inner_r * 0.96, 6 + mini(target_rarity, 2) * 2, spin * 0.8, Color(color.lightened(0.35), star_alpha))
		if target_rarity >= 2 and p > 0.54:
			var crown_alpha := clampf((p - 0.54) / 0.22, 0.0, 1.0) * 0.75 * strength
			_draw_rune_ring(mid, outer_r * 1.20, 16, -spin * 0.65, Color(color.lightened(0.4), crown_alpha), 2.4, true)

		# 3. Druckwellen bei jedem Seltenheits-Umschlag.
		var thresholds: Array[float] = [0.26, 0.44, 0.60, 0.74]
		for r in mini(target_rarity + 1, thresholds.size()):
			var dt := p - thresholds[r]
			if dt >= 0.0 and dt <= 0.30:
				var wt := dt / 0.30
				var wr := lerpf(radius * 0.18, radius * (1.02 + r * 0.14), ease(wt, 0.4))
				var wa := (1.0 - wt) * (0.65 + r * 0.1) * strength
				var wc: Color = TalInfo.RARITY_COLORS[r].lightened(0.3)
				draw_arc(mid, wr, 0.0, TAU, 72, Color(wc, wa), lerpf(6.5, 1.8, wt), true)
		_draw_vortex_sparks(mid, radius * 1.18, p, color)

	if draw_front:
		# 4. Konzentrische Quellwellen direkt auf der Wasserschale des Altars.
		if p >= 0.22:
			var water_p := clampf((p - 0.22) / 0.72, 0.0, 1.0)
			for i in 3:
				var wave := fposmod(water_p * 1.7 + i * 0.33, 1.0)
				var rx := lerpf(radius * 0.10, radius * 0.52, wave)
				var ry := rx * 0.28
				var w_alpha := sin(wave * PI) * 0.65 * strength
				_draw_ellipse_arc(basin, Vector2(rx, ry), Color(color.lightened(0.35), w_alpha), 2.6)

		# 5. Sinkende Quellkristalle vor dem Altar ins Becken (Phase I: 0.00 -> 0.44).
		if p < 0.46:
			_draw_descending_crystals(mid, basin, clampf(p / 0.40, 0.0, 1.0), color)

		# 6. Aufsteigende Essenz-Sphäre aus dem Quellbecken.
		if p >= 0.30:
			var orb_t := clampf((p - 0.30) / 0.58, 0.0, 1.0)
			var pulse := 1.0 + (0.0 if TalSettings.calm() else sin(_time * 18.0) * 0.06 * orb_t)
			var compress := 1.0 - clampf((p - 0.80) / 0.08, 0.0, 1.0) * 0.28 + clampf((p - 0.88) / 0.12, 0.0, 1.0) * 1.35
			var orb_pos := basin.lerp(mid - Vector2(0, radius * 0.10), ease(orb_t, 0.55))
			var orb_r := lerpf(12.0, 56.0 + target_rarity * 9.0, orb_t) * pulse * compress
			_halo(orb_pos, orb_r * 2.4, Color(color, 0.68 * strength))
			draw_circle(orb_pos, orb_r, Color(color.lightened(0.35), 0.88 * strength))
			draw_circle(orb_pos, orb_r * 0.58, Color(1.0, 0.98, 0.92, 0.95 * strength))
			_diamond(orb_pos, orb_r * 0.90, Color(1.0, 0.99, 0.94, 0.75 * strength))

		# 7. Aufsteigende Quell-Lichtsäule zum Höhepunkt (ab p = 0.76).
		if p >= 0.76:
			var beam_t := clampf((p - 0.76) / 0.24, 0.0, 1.0)
			var half_w := lerpf(18.0, radius * (0.44 + target_rarity * 0.08), ease(beam_t, 0.45))
			var beam_col := color.lightened(0.35)
			var top_y := 0.0
			var bot_y := size.y
			draw_colored_polygon(
				PackedVector2Array([
					Vector2(mid.x - half_w * 1.7, top_y),
					Vector2(mid.x + half_w * 1.7, top_y),
					Vector2(mid.x + half_w * 1.2, bot_y),
					Vector2(mid.x - half_w * 1.2, bot_y),
				]),
				Color(beam_col, 0.30 * beam_t * strength))
			draw_colored_polygon(
				PackedVector2Array([
					Vector2(mid.x - half_w * 0.65, top_y),
					Vector2(mid.x + half_w * 0.65, top_y),
					Vector2(mid.x + half_w * 0.48, bot_y),
					Vector2(mid.x - half_w * 0.48, bot_y),
				]),
				Color(1.0, 0.98, 0.92, 0.75 * beam_t * strength))


func _draw_reveal(mid: Vector2) -> void:
	var rarity_col: Color = TalInfo.RARITY_COLORS[target_rarity]
	var mix := rarity_col.lerp(accent_color, 0.22)
	var ray_count := 12 + target_rarity * 4
	_halo(mid, radius * (0.85 + target_rarity * 0.08), Color(rarity_col, 0.50 * strength))
	_halo(mid, radius * 0.45, Color(mix.lightened(0.35), 0.40 * strength))
	_draw_rays(mid, radius * (1.05 + target_rarity * 0.07), ray_count, _time * 0.18, Color(rarity_col.lightened(0.2), 0.32 * strength))
	if target_rarity >= 2:
		_draw_rays(mid, radius * 0.88, ray_count, -_time * 0.12, Color(accent_color.lightened(0.25), 0.22 * strength))
	# Runenring fasst genau die 3D-Figur ein, ohne Titel oder Beschriftungen zu schneiden.
	_draw_rune_ring(mid, radius * 0.40, 10 + target_rarity * 2, _time * 0.20, Color(rarity_col.lightened(0.3), 0.46 * strength), 2.2, target_rarity >= 1)
	if target_rarity >= 2:
		_draw_star_compass(mid, radius * 0.32, 6 + (target_rarity - 1) * 2, -_time * 0.15, Color(rarity_col.lightened(0.38), 0.34 * strength))
	# Sockelring direkt unter den Füßen der 3D-Figur.
	var podium := mid + Vector2(0, radius * 0.24)
	_draw_ellipse_arc(podium, Vector2(radius * 0.28, radius * 0.068), Color(rarity_col.lightened(0.3), 0.56 * strength), 2.5)
	_draw_ellipse_arc(podium, Vector2(radius * 0.18, radius * 0.044), Color(1.0, 0.97, 0.9, 0.42 * strength), 1.7)
	_draw_sparks(mid, radius * 1.05, rarity_col, false, (0.75 + target_rarity * 0.1) * strength)


func _draw_descending_crystals(mid: Vector2, basin: Vector2, t: float, glow_col: Color) -> void:
	var fade := 1.0 - clampf((t - 0.86) / 0.14, 0.0, 1.0)
	if fade <= 0.01:
		return
	var count := mini(crystal_count, 10)
	if count <= 1:
		var start := mid - Vector2(0, radius * 0.92)
		var pos := start.lerp(basin, ease(t, 1.8))
		pos.x += sin(t * PI * 2.0) * 14.0 * (1.0 - t)
		# Schweif aus Lichtfunken hinter dem sinkenden Kristall.
		for s in 5:
			var back := clampf(t - s * 0.045, 0.0, 1.0)
			var tp := start.lerp(basin, ease(back, 1.8))
			_diamond(tp, (7.0 - s * 1.1) * fade, Color(QUELL_LICHT, (0.55 - s * 0.09) * fade * strength))
		_draw_crystal_gem(pos, lerpf(26.0, 18.0, t), glow_col, fade * strength)
	else:
		for i in count:
			var angle := TAU * i / float(count) + t * 2.2
			var ring_r := lerpf(radius * 0.88, 12.0, ease(t, 1.4))
			var lift := lerpf(-radius * 0.32, 0.0, ease(t, 1.2))
			var pos := basin + Vector2(cos(angle) * ring_r, sin(angle) * ring_r * 0.58 + lift)
			var tail_angle := angle - 0.22
			var tail_r := ring_r + 18.0
			var tail_pos := basin + Vector2(cos(tail_angle) * tail_r, sin(tail_angle) * tail_r * 0.58 + lift - 8.0)
			_diamond(tail_pos, 5.5 * fade, Color(QUELL_LICHT, 0.45 * fade * strength))
			_draw_crystal_gem(pos, lerpf(18.0, 11.0, t), glow_col, fade * strength)


func _draw_crystal_gem(p: Vector2, r: float, tint: Color, alpha: float) -> void:
	_halo(p, r * 2.4, Color(tint.lightened(0.25), 0.55 * alpha))
	var body := PackedVector2Array([
		p + Vector2(0, -r * 1.45),
		p + Vector2(r * 0.82, -r * 0.15),
		p + Vector2(0, r * 1.35),
		p + Vector2(-r * 0.82, -r * 0.15),
	])
	draw_colored_polygon(body, Color(Color("c3a6ff").lerp(tint, 0.45), 0.95 * alpha))
	var facet := PackedVector2Array([
		p + Vector2(0, -r * 1.45),
		p + Vector2(r * 0.38, -r * 0.15),
		p + Vector2(0, r * 1.35),
		p + Vector2(-r * 0.38, -r * 0.15),
	])
	draw_colored_polygon(facet, Color(1.0, 0.98, 0.95, 0.65 * alpha))
	var outline := PackedVector2Array(body)
	outline.append(body[0])
	draw_polyline(outline, Color(1.0, 0.96, 0.88, 0.85 * alpha), 2.0, true)


func _draw_rays(mid: Vector2, reach_max: float, count: int, angle_offset: float, col: Color) -> void:
	if col.a <= 0.004:
		return
	for i in count:
		var angle := TAU * i / float(count) + angle_offset
		var half := TAU / float(count) * (0.23 if i % 2 == 0 else 0.14)
		var reach := reach_max * (1.0 if i % 2 == 0 else 0.78)
		draw_polygon(
			PackedVector2Array([
				mid,
				mid + Vector2.from_angle(angle - half) * reach,
				mid + Vector2.from_angle(angle + half) * reach,
			]),
			PackedColorArray([col, Color(col, 0.0), Color(col, 0.0)]))


func _draw_rune_ring(mid: Vector2, r: float, count: int, rot: float, col: Color, width: float, double_arc: bool) -> void:
	if r < 4.0 or col.a <= 0.004:
		return
	draw_arc(mid, r, 0.0, TAU, 72, col, width, true)
	if double_arc:
		draw_arc(mid, r * 0.92, 0.0, TAU, 64, Color(col, col.a * 0.55), maxf(width * 0.65, 1.2), true)
	for i in count:
		var a := TAU * i / float(count) + rot
		var dir := Vector2.from_angle(a)
		var p := mid + dir * r
		var glyph_r := (7.5 if i % 2 == 0 else 5.0) * clampf(width / 2.4, 0.75, 1.35)
		_diamond_oriented(p, dir, glyph_r, col.lightened(0.25))
		if double_arc and i % 2 == 0:
			draw_line(mid + dir * (r * 0.88), mid + dir * (r * 1.06), Color(col.lightened(0.3), col.a * 0.7), 1.8, true)


func _draw_star_compass(mid: Vector2, r: float, points_count: int, rot: float, col: Color) -> void:
	if points_count < 4 or col.a <= 0.004:
		return
	var poly := PackedVector2Array()
	var step := maxi(2, int(points_count / 3))
	for i in points_count:
		var a1 := TAU * i / float(points_count) + rot
		var a2 := TAU * ((i + step) % points_count) / float(points_count) + rot
		draw_line(mid + Vector2.from_angle(a1) * r, mid + Vector2.from_angle(a2) * r, col, 1.8, true)
		poly.append(mid + Vector2.from_angle(a1) * (r * 0.62))
	poly.append(poly[0])
	draw_polyline(poly, Color(col, col.a * 0.7), 1.5, true)


func _draw_vortex_sparks(mid: Vector2, max_r: float, p: float, col: Color) -> void:
	for i in SPARK_COUNT:
		var base := i * 4
		var speed := 0.22 + _seeds[base] * 0.42
		var phase := fposmod(_time * speed + _seeds[base + 1] + p * 0.85, 1.0)
		var angle := _seeds[base + 2] * TAU + phase * (2.6 + p * 2.4)
		var dist := max_r * (0.18 + _seeds[base + 3] * 0.88) * (1.0 - phase * 0.92)
		var pos := mid + Vector2.from_angle(angle) * dist
		var fade := sin(phase * PI)
		var spark_col := QUELL_LICHT.lerp(col.lightened(0.4), _seeds[base])
		_diamond(pos, (2.6 + _seeds[base + 3] * 5.2) * fade, Color(spark_col, fade * (0.55 + 0.45 * p) * strength))


func _draw_sparks(mid: Vector2, max_r: float, col: Color, inward: bool, alpha_scale: float) -> void:
	for i in 38:
		var base := i * 4
		var speed := 0.14 + _seeds[base] * 0.24
		var phase := fposmod(_time * speed + _seeds[base + 1], 1.0)
		var angle := _seeds[base + 2] * TAU
		var far := max_r * (0.24 + _seeds[base + 3] * 0.76)
		var pos: Vector2
		if inward:
			pos = mid + Vector2.from_angle(angle + phase * 1.5) * far * (1.0 - phase)
		else:
			pos = mid + Vector2.from_angle(angle) * far
			pos += Vector2(sin(_time * 1.4 + i) * 11.0, -phase * max_r * 0.46 + max_r * 0.18)
		var fade := sin(phase * PI)
		_diamond(pos, (2.4 + _seeds[base + 3] * 4.4) * fade, Color(col.lightened(0.42), fade * alpha_scale))


func _draw_ellipse_arc(mid: Vector2, radii: Vector2, col: Color, width: float) -> void:
	if col.a <= 0.004 or radii.x < 2.0 or radii.y < 1.0:
		return
	for i in ELLIPSE_STEPS + 1:
		var a := TAU * i / float(ELLIPSE_STEPS)
		_ellipse_pts[i] = mid + Vector2(cos(a) * radii.x, sin(a) * radii.y)
	draw_polyline(_ellipse_pts, col, width, true)


func _diamond(p: Vector2, r: float, c: Color) -> void:
	if r < 0.6 or c.a <= 0.004:
		return
	draw_colored_polygon(
		PackedVector2Array([
			p + Vector2(0, -r * 1.5),
			p + Vector2(r, 0),
			p + Vector2(0, r * 1.5),
			p + Vector2(-r, 0),
		]),
		c)


func _diamond_oriented(p: Vector2, dir: Vector2, r: float, c: Color) -> void:
	if r < 0.6 or c.a <= 0.004:
		return
	var perp := Vector2(-dir.y, dir.x)
	draw_colored_polygon(
		PackedVector2Array([
			p + dir * (r * 1.45),
			p + perp * (r * 0.78),
			p - dir * (r * 1.45),
			p - perp * (r * 0.78),
		]),
		c)


func _halo(mid: Vector2, r: float, c: Color) -> void:
	if r < 2.0 or c.a <= 0.003:
		return
	if _glow_tex == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
		gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.42), Color(1, 1, 1, 0)])
		_glow_tex = GradientTexture2D.new()
		_glow_tex.gradient = gradient
		_glow_tex.fill = GradientTexture2D.FILL_RADIAL
		_glow_tex.fill_from = Vector2(0.5, 0.5)
		_glow_tex.fill_to = Vector2(1.0, 0.5)
		_glow_tex.width = 256
		_glow_tex.height = 256
	draw_texture_rect(_glow_tex, Rect2(mid - Vector2(r, r), Vector2(r, r) * 2.0), false, c)
