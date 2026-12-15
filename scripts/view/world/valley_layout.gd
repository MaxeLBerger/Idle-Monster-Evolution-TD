class_name ValleyLayout
extends RefCounted
## Plant das Tal um eine beliebige Karte: Weglinie, Quelle, Nebeltor, Bach, Wasserfall, Geländehöhen.
## Reine Rechnung ohne Knoten. Vector2(x, y) entspricht Vector3(x, 0, y).

const CORNER_RADIUS := 1.5
const FIELD_GROW := 1.2
const SPRING_OFFSET := 1.75
const SPRING_RADIUS := 2.0
const GATE_OFFSET := 0.7
const WATER_Y := -0.17
const STREAM_HALF := 0.75

var map: MapData
var theme: ValleyTheme
## Radius des Quellbeckens: kleiner, wenn die Quelle zwischen Bauplätzen mitten im Feld liegt.
var spring_radius: float = SPRING_RADIUS
## Weitere Wasserfälle an der Rückwand (nur in der Klamm), jeweils ihr Fuß.
var side_falls := PackedVector2Array()
## Spielfeld samt Saum. Innerhalb ist der Boden eben, außer an Wasser.
var field: Rect2
## Sichtbare Weglinie mit gerundeten Ecken.
var path := PackedVector2Array()
var extra_paths: Array[PackedVector2Array] = []
var extra_gates: Array[Dictionary] = []
var spring: Vector2
var spring_dir: Vector2
var gate: Vector2
var gate_dir: Vector2
## Fuß des Wasserfalls an der Rückwand des Tals.
var fall_foot: Vector2
var stream_in := PackedVector2Array()
var stream_out := PackedVector2Array()

var _noise := FastNoiseLite.new()


func _init(p_map: MapData) -> void:
	map = p_map
	theme = ValleyTheme.of(map.id)
	field = map.bounds.grow(FIELD_GROW)
	_noise.seed = hash(map.id) & 0x7fffffff
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.frequency = 1.0
	var count := map.waypoints.size()
	var last_dir := (map.waypoints[count - 1] - map.waypoints[count - 2]).normalized()
	spring_dir = last_dir
	_place_spring(map.waypoints[count - 1], last_dir)
	gate_dir = (map.waypoints[1] - map.waypoints[0]).normalized()
	gate = map.waypoints[0] - gate_dir * GATE_OFFSET
	path = _round_path(map.waypoints)
	extra_paths = []
	extra_gates = []
	for raw: PackedVector2Array in map.extra_paths:
		if raw.size() < 2:
			continue
		var dir := (raw[1] - raw[0]).normalized()
		var gpos := raw[0] - dir * GATE_OFFSET
		extra_paths.append(_round_path_with(raw, dir))
		if gpos.distance_to(gate) > 1.5:
			extra_gates.append({"pos": gpos, "dir": dir})
	_plan_water()
	if theme.kind == ValleyTheme.Kind.GORGE:
		_plan_side_falls()


func path_distance(p: Vector2) -> float:
	var best := polyline_distance(path, p)
	for extra in extra_paths:
		best = minf(best, polyline_distance(extra, p))
	return best


func stream_distance(p: Vector2) -> float:
	return minf(polyline_distance(stream_in, p), polyline_distance(stream_out, p))


## Abstand zum nächsten Gewässer samt Quellbecken und Wasserfallteich, als Uferabstand zur Bachmitte.
func water_distance(p: Vector2) -> float:
	var pool := p.distance_to(fall_foot + Vector2(0, 0.7)) - 1.2
	for foot in side_falls:
		pool = minf(pool, p.distance_to(foot + Vector2(0, 0.6)) - 0.7)
	return minf(stream_distance(p), minf(pool, p.distance_to(spring) - spring_radius + STREAM_HALF))


func slot_distance(p: Vector2) -> float:
	var best := INF
	for slot in map.slots:
		best = minf(best, slot.distance_to(p))
	return best


static func polyline_distance(line: PackedVector2Array, p: Vector2) -> float:
	var best := INF
	for i in range(1, line.size()):
		var q := Geometry2D.get_closest_point_to_segment(p, line[i - 1], line[i])
		best = minf(best, q.distance_to(p))
	return best


func outside_distance(p: Vector2) -> float:
	var dx := maxf(maxf(field.position.x - p.x, p.x - field.end.x), 0.0)
	var dy := maxf(maxf(field.position.y - p.y, p.y - field.end.y), 0.0)
	return Vector2(dx, dy).length()


func noise(x: float, z: float, scale: float) -> float:
	return _noise.get_noise_2d(x * scale, z * scale)


## Geländehöhe. Im Spielfeld 0 (außer im Bachbett), ringsum Hänge, Felswand und Talkante.
func height(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var h := 0.0
	var dn := maxf(0.0, field.position.y - z)
	var ds := maxf(0.0, z - field.end.y)
	var side := maxf(maxf(field.position.x - x, x - field.end.x), 0.0)
	var wobble := noise(x, z, 0.16)
	if dn > 0.0:
		h = _north_height(x, dn + wobble * 0.9, wobble)
	if side > 0.0:
		var s := side + wobble * 0.8
		var hill := _side_height(x, z, s)
		# Die vorderen Ecken bleiben flach, damit nichts die Sicht verstellt.
		hill *= 1.0 - 0.72 * smoothstep(field.end.y - 7.0, field.end.y + 1.0, z)
		hill *= smoothstep(0.0, 2.4, stream_distance(p) - STREAM_HALF)
		if x < field.position.x:
			hill *= smoothstep(1.4, 3.6, path_distance(p))
			hill *= smoothstep(1.8, 4.5, p.distance_to(gate))
		h = maxf(h, hill) if h >= 0.0 else h
	var outside := outside_distance(p)
	if outside > 0.0:
		var bumps := 0.28 * noise(x + 40.0, z, 0.42) * smoothstep(0.2, 1.8, outside)
		if ds > 0.0:
			bumps += 0.25 * smoothstep(1.0, 6.0, ds) * (0.5 + noise(x, z + 70.0, 0.2))
		h += bumps * smoothstep(0.1, 1.6, water_distance(p) - STREAM_HALF)
	var wet := water_distance(p)
	if wet < STREAM_HALF + 0.45 and h < 1.5:
		var bed := 1.0 - smoothstep(STREAM_HALF - 0.3, STREAM_HALF + 0.45, wet)
		h = lerpf(h, -0.5, bed)
	return h


## Höhe der Felswand, über die der Wasserfall kommt.
func cliff_height() -> float:
	return height(fall_foot.x, field.position.y - 3.6)


## Seitenhänge: sanfte Hügel, in der Klamm gestufte Felswände.
func _side_height(x: float, z: float, s: float) -> float:
	if theme.kind == ValleyTheme.Kind.GORGE:
		var wall := 2.6 * smoothstep(0.7, 1.4, s) + 2.3 * smoothstep(2.4, 3.1, s) + 1.8 * smoothstep(4.3, 5.1, s)
		return wall * (0.88 + 0.35 * noise(x, z, 0.13)) + 0.25 * clampf(s - 5.5, 0.0, 14.0) + _jagged(x, z, s)
	return (2.3 + 1.8 * noise(x, z, 0.09)) * smoothstep(0.9, 5.5, s) + 0.45 * clampf(s - 4.5, 0.0, 12.0)


## Zerklüftung der Felswände: Pfeiler und Rinnen, ab dem Wandfuß.
func _jagged(x: float, z: float, depth: float) -> float:
	var ribs := absf(noise(x * 1.0 + 31.0, z * 0.45, 0.62))
	return (ribs * 1.9 - 0.45) * smoothstep(0.8, 1.8, depth)


func _north_height(x: float, dn: float, wobble: float) -> float:
	if theme.kind == ValleyTheme.Kind.GORGE:
		# Eine durchgehende, gestufte Wand: dahinter fällt das Gebirge ab.
		var wall := 2.7 * smoothstep(0.6, 1.3, dn) + 2.3 * smoothstep(2.4, 3.1, dn) + 1.9 * smoothstep(4.5, 5.3, dn)
		wall *= 0.86 + 0.32 * noise(x, -dn * 0.3, 0.17)
		return wall + 0.3 * clampf(dn - 5.5, 0.0, 6.0) - 24.0 * smoothstep(10.0, 14.0, dn) + _jagged(x, -dn, dn)
	# Drei Landschaften nebeneinander: Felswand beim Wasserfall, Höhen beim Tor, offene Talkante dazwischen.
	var cliff_w := 1.0 - smoothstep(3.6, 8.0, absf(x - fall_foot.x) + wobble * 2.0)
	var hill_w := (1.0 - smoothstep(5.0, 11.0, absf(x - gate.x) + wobble * 3.0)) * (1.0 - cliff_w)
	var ledge := 0.45 * smoothstep(0.6, 3.0, dn) + 0.35 * maxf(noise(x, -dn, 0.22), 0.0) * smoothstep(1.0, 3.0, dn)
	var saddle := ledge - 15.0 * smoothstep(6.2, 10.5, dn)
	var cliff := 2.6 * smoothstep(0.55, 1.35, dn) + 2.0 * smoothstep(2.1, 3.0, dn) + 0.5 * smoothstep(3.0, 7.0, dn)
	cliff -= 19.0 * smoothstep(8.5, 12.5, dn)
	var hills := (2.2 + noise(x, -dn, 0.13)) * smoothstep(0.7, 4.0, dn) + 2.6 * smoothstep(3.5, 7.5, dn)
	hills -= 20.0 * smoothstep(8.5, 13.0, dn)
	var h := lerpf(saddle, hills, hill_w)
	return lerpf(h, cliff, cliff_w)


## Die Quelle liegt hinter dem Wegende. Drängen sich dort Bauplätze, rückt sie näher und wird kleiner.
func _place_spring(end: Vector2, dir: Vector2) -> void:
	spring = end + dir * SPRING_OFFSET
	if slot_distance(spring) - MapData.SLOT_RADIUS >= SPRING_RADIUS + 0.65:
		return
	spring = end + dir * 1.05
	spring_radius = clampf(slot_distance(spring) - MapData.SLOT_RADIUS - 0.55, 1.35, SPRING_RADIUS)


func _plan_side_falls() -> void:
	for x: float in [-9.0, 3.5, -3.0, 9.0, -13.0]:
		if side_falls.size() >= 2:
			return
		var foot := Vector2(field.get_center().x + x, field.position.y - 0.75)
		var pool := foot + Vector2(0, 0.6)
		if absf(foot.x - fall_foot.x) < 5.5 or pool.distance_to(gate) < 5.0 or slot_distance(pool) < 3.0 \
				or path_distance(pool) < 2.3 or pool.distance_to(spring) < 5.0:
			continue
		if not side_falls.is_empty() and absf(foot.x - side_falls[0].x) < 6.0:
			continue
		side_falls.append(foot)


func _round_path(points: PackedVector2Array) -> PackedVector2Array:
	return _round_path_with(points, gate_dir)


func _round_path_with(points: PackedVector2Array, start_dir: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	# Hinter dem Tor verliert sich der Weg im Nebel.
	out.append(points[0] - start_dir * 4.5)
	for i in range(1, points.size() - 1):
		var corner := points[i]
		var before := points[i - 1]
		var after := points[i + 1]
		var r := minf(CORNER_RADIUS, minf(corner.distance_to(before), corner.distance_to(after)) * 0.45)
		var a := corner + (before - corner).normalized() * r
		var b := corner + (after - corner).normalized() * r
		for k in 7:
			var t := k / 6.0
			out.append(a.lerp(corner, t).lerp(corner.lerp(b, t), t))
	out.append(points[points.size() - 1])
	return out


func _plan_water() -> void:
	var back := field.position.y
	var candidates := [
		spring.x + 1.6, field.end.x + 1.4, field.position.x - 1.4,
		spring.x - 4.0, spring.x + 5.0, field.position.x + field.size.x * 0.75,
	]
	var chosen := false
	for x: float in candidates:
		var cx := clampf(x, field.position.x - 1.6, field.end.x + 2.0)
		if absf(cx - gate.x) < 7.0:
			continue
		var foot := Vector2(cx, back - 0.75)
		var line := _bend(foot + Vector2(0, 0.6), spring, 1.0)
		if _is_clear(line):
			fall_foot = foot
			stream_in = line
			chosen = true
			break
	if not chosen:
		var x := field.end.x - 2.0 if gate.x < field.get_center().x else field.position.x + 2.0
		fall_foot = Vector2(x, back - 0.75)
	# Abfluss: der erste Weg aus dem Tal, der weder Weg noch Bauplätze quert.
	var east := 1.0 if spring.x >= field.get_center().x else -1.0
	for dir: Vector2 in [Vector2(east * 0.55, 1), Vector2(east, 0.6), Vector2(0, 1), Vector2(east, 0), Vector2(-east * 0.55, 1), Vector2(-east, 0.3)]:
		var goal := spring + dir.normalized() * (field.size.x + field.size.y)
		goal = goal.clamp(field.position - Vector2(9, -2), field.end + Vector2(9, 9))
		var line := _bend(spring, goal, -1.4)
		if _is_clear(line):
			stream_out = line
			break


func _bend(from: Vector2, to: Vector2, side: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var normal := (to - from).orthogonal().normalized()
	var length := from.distance_to(to)
	var steps := maxi(6, int(length / 0.8))
	for i in steps + 1:
		var t := float(i) / steps
		var wave := sin(t * PI) * side + sin(t * length * 0.75) * 0.75 * sin(t * PI)
		out.append(from.lerp(to, t) + normal * wave)
	return out


## Ein Bachlauf darf Weg und Bauplätzen nicht zu nahe kommen; an der Quelle endet er ja gerade.
func _is_clear(line: PackedVector2Array) -> bool:
	for p in line:
		if p.distance_to(spring) < spring_radius + 1.2:
			continue
		if polyline_distance(map.waypoints, p) < MapData.PATH_WIDTH * 0.5 + STREAM_HALF + 0.3:
			return false
		for extra in map.extra_paths:
			if polyline_distance(extra, p) < MapData.PATH_WIDTH * 0.5 + STREAM_HALF + 0.3:
				return false
		if slot_distance(p) < MapData.SLOT_RADIUS + STREAM_HALF + 0.5:
			return false
	return true


## Verdeckt etwas der Höhe tall an Stelle p (schräge Kamera von Süden) das Spielfeld?
func hides_field(p: Vector2, tall: float, radius: float) -> bool:
	var reach := tall * 1.15
	var shadow := Rect2(p.x - radius, p.y - reach - radius, radius * 2.0, reach + radius * 2.0)
	return shadow.intersects(map.bounds.grow(0.4))
