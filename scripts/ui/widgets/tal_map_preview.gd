class_name TalMapPreview
extends Control
## Handgezeichnete Miniatur einer Kampagnen-Karte: Biom, alle Wege, Marschrichtung, Sonderplätze, Tore und Quelle.

const BIOME_GROUND: Dictionary = {
	"wiese": Color("88b852"), "muehle": Color("7fb65d"), "sonnenhang": Color("b8b54e"),
	"klamm": Color("58926e"), "basalt": Color("58687c"), "geysir": Color("63a896"),
	"mondhain": Color("2a5a68"), "grotte": Color("324174"), "spiegelteich": Color("254c76"),
	"bernstein": Color("c2863e"), "windgrat": Color("967e58"), "glutkessel": Color("58414e"),
	"wolkensteg": Color("72b49a"), "sternenwarte": Color("2c4c6e"), "urquelle": Color("688cb4"),
}

const SLOT_COLORS: Dictionary = {
	"": [Color("5c4a38"), Color("dfd7c6")],
	"rubble": [Color("453d48"), Color("8f8696")],
	"rune": [Color("1f7d8f"), Color("8ef4ea")],
	"amber": [Color("9e5814"), Color("ffd05c")],
	"forge": [Color("962f1a"), Color("ff8e4c")],
	"sky": [Color("346fa8"), Color("bcefff")],
}

var map: MapData
var locked: bool = false
var compact: bool = false


func _init(map_id: String, p_locked: bool = false, p_compact: bool = false) -> void:
	map = MapData.new(map_id)
	locked = p_locked
	compact = p_compact
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	custom_minimum_size = Vector2(220, 114) if compact else Vector2(360, 162)


## Kartenpunkt in Bildpunkte, Seitenverhältnis bleibt mit kleinem Rand erhalten.
static func to_view(point: Vector2, bounds: Rect2, area: Vector2) -> Vector2:
	var pad := 0.90
	var factor := minf((area.x * pad) / bounds.size.x, (area.y * pad) / bounds.size.y)
	return (point - bounds.get_center()) * factor + area * 0.5


## Kurze Legenden-Einträge für die Besonderheiten einer Karte: [{"color", "text"}].
static func legend_items(m: MapData) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if m.path_count() > 1:
		out.append({"color": Color("8c74c8"), "text": Sprache.t("%d Nebeltore") % m.path_count()})
	var counts: Dictionary = {}
	var rubble_cost := 0
	for key: Variant in m.special_slots:
		var spec: Dictionary = m.special_slots[key]
		var kind := String(spec.get("kind", ""))
		if kind.is_empty():
			continue
		counts[kind] = int(counts.get(kind, 0)) + 1
		if kind == "rubble":
			rubble_cost = int(spec.get("cost", 85))
	if counts.has("rune"):
		out.append({"color": Color("8ef4ea"), "text": Sprache.t("Quellrune")})
	if counts.has("rubble"):
		out.append({"color": Color("a59cad"), "text": Sprache.t("Geröll (%d Tau)") % rubble_cost})
	if counts.has("amber"):
		out.append({"color": Color("ffd05c"), "text": Sprache.t("Bernstein-Sockel")})
	if counts.has("forge"):
		out.append({"color": Color("ff8e4c"), "text": Sprache.t("Glutschmiede")})
	if counts.has("sky"):
		out.append({"color": Color("bcefff"), "text": Sprache.t("Himmelsrune")})
	match m.hazard:
		"gischt":
			out.append({"color": Color("7fd8f0"), "text": Sprache.t("Gischtnebel")})
		"geysir":
			out.append({"color": Color("9ff0e4"), "text": Sprache.t("Dampfgeysire")})
		"mondphase":
			out.append({"color": Color("cdb6ff"), "text": Sprache.t("Mondphasen")})
		"sporen":
			out.append({"color": Color("a2e6b8"), "text": Sprache.t("Leuchtsporen")})
		"wind":
			out.append({"color": Color("d6f4ff"), "text": Sprache.t("Höhenwind")})
		"sternenrune":
			out.append({"color": Color("ffe680"), "text": Sprache.t("Wandernde Rune")})
		"urquelle_sturm":
			out.append({"color": Color("9ff0e4"), "text": Sprache.t("Urquell-Sturm")})
	return out


func set_map(map_id: String, p_locked: bool = false) -> void:
	map = MapData.new(map_id)
	locked = p_locked
	queue_redraw()


func _draw() -> void:
	var pad := 0.90
	var factor := minf((size.x * pad) / map.bounds.size.x, (size.y * pad) / map.bounds.size.y)
	var radius := 12 if compact else 16
	var base_col: Color = BIOME_GROUND.get(map.biome, Color("88b852"))
	var ground := StyleBoxFlat.new()
	ground.bg_color = base_col
	ground.set_corner_radius_all(radius)
	ground.border_color = Color("2b1d14")
	ground.set_border_width_all(2 if compact else 3)
	draw_style_box(ground, Rect2(Vector2.ZERO, size))

	# Sanfte Aufhellung innerhalb des Kartenrahmens
	var inner := StyleBoxFlat.new()
	inner.bg_color = Color(1.0, 1.0, 0.92, 0.07)
	inner.set_corner_radius_all(maxi(radius - 3, 4))
	var inset_pad := 4.0 if compact else 6.0
	draw_style_box(inner, Rect2(Vector2(inset_pad, inset_pad), Vector2(size.x - inset_pad * 2.0, size.y * 0.48)))

	# Alle Wege (Hauptweg + Zusatzpfade) samt Marschpfeilen
	for p_idx in map.path_count():
		var pts := map.path_points(p_idx)
		var path := PackedVector2Array()
		for point: Vector2 in pts:
			path.append(to_view(point, map.bounds, size))
		draw_polyline(path, Color("6e5235"), factor * 2.15, true)
		draw_polyline(path, Color("f2ddb0"), factor * 1.45, true)
		for i in range(1, path.size() - 1):
			draw_circle(path[i], factor * 0.72, Color("f2ddb0"), true, -1.0, true)
		if not compact:
			for i in range(1, path.size()):
				var a := path[i - 1]
				var b := path[i]
				var seg_len := a.distance_to(b)
				if seg_len > factor * 4.2:
					var mid := a.lerp(b, 0.5)
					var dir := (b - a).normalized()
					var perp := Vector2(-dir.y, dir.x)
					var tip := mid + dir * (factor * 0.52)
					var left := mid - dir * (factor * 0.34) + perp * (factor * 0.42)
					var right := mid - dir * (factor * 0.34) - perp * (factor * 0.42)
					draw_colored_polygon(PackedVector2Array([tip, left, right]), Color("9a7448", 0.78))

	# Bauplätze und Sonderplätze
	for i in map.slots.size():
		var at := to_view(map.slots[i], map.bounds, size)
		var kind := String(map.slot_special(i).get("kind", ""))
		var pair: Array = SLOT_COLORS.get(kind, SLOT_COLORS[""])
		var rim: Color = pair[0]
		var fill: Color = pair[1]
		if not kind.is_empty() and kind != "rubble":
			draw_circle(at, factor * 1.02, Color(fill.r, fill.g, fill.b, 0.32), true, -1.0, true)
		draw_circle(at, factor * 0.76, rim, true, -1.0, true)
		draw_circle(at, factor * 0.52, fill, true, -1.0, true)
		if kind == "rubble":
			draw_circle(at + Vector2(-factor * 0.16, -factor * 0.10), factor * 0.22, Color("625a68"), true, -1.0, true)

	# Nebeltore (Startpunkte aller Pfade)
	for p_idx in map.path_count():
		var gate_at := to_view(map.path_points(p_idx)[0], map.bounds, size)
		draw_circle(gate_at, factor * 1.24, Color("2b1d14"), true, -1.0, true)
		draw_circle(gate_at, factor * 0.98, Color("7b64b8"), true, -1.0, true)
		draw_circle(gate_at, factor * 0.52, Color("d8ccff"), true, -1.0, true)

	# Die heilige Quelle am Ziel
	var spring_at := to_view(map.waypoints[map.waypoints.size() - 1], map.bounds, size)
	draw_circle(spring_at, factor * 1.65, Color("9ff0e4", 0.32), true, -1.0, true)
	draw_circle(spring_at, factor * 1.28, Color("2b1d14"), true, -1.0, true)
	draw_circle(spring_at, factor * 1.0, Color("4fb8c9"), true, -1.0, true)
	draw_circle(spring_at, factor * 0.52, Color("c8fff6"), true, -1.0, true)

	if locked:
		var veil := ground.duplicate() as StyleBoxFlat
		veil.bg_color = Color(0.12, 0.08, 0.06, 0.52)
		draw_style_box(veil, Rect2(Vector2.ZERO, size))
