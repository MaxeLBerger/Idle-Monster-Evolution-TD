class_name MistCraft
extends RefCounted
## Feine Beschläge, Flecken und Federn landen im Mesh des bewegenden Teils.

const GOLD := Color("f6ae45")
const ICE := Color("75e8fa")
const ROSE := Color("ed73aa")
const INK := Color("211e40")
const CREAM := Color("fff0bc")
const JADE := Color("46c393")
const LILAC := Color("ab85ff")
const RED := Color("ff5b29")


static func mesh(bp: FigureBlueprint, part: String) -> FigureMesh:
	return bp.parts[part].mesh


static func bead(m: FigureMesh, p: Vector3, r: float, color: Color, glow := 0.18) -> void:
	m.ball(p, Vector3.ONE * r, color, {"seg": 7, "rings": 4, "glow": glow, "gloss": 0.46})


static func cord(m: FigureMesh, path: Array, r: float, color: Color, glow := 0.0) -> void:
	var widths: Array = []
	widths.resize(path.size())
	widths.fill(r)
	m.tube(path, widths, color, {"glow": glow, "steps": 1, "sides": 5, "gloss": 0.37})


static func arc(m: FigureMesh, center: Vector3, x: Vector3, y: Vector3, r: float, color: Color,
		start := 0.0, span := TAU, glow := 0.05) -> void:
	var path: Array = []
	var n := maxi(5, ceili(absf(span) * 3.2))
	for j in n + 1:
		var a := start + span * j / n
		path.append(center + x * cos(a) + y * sin(a))
	cord(m, path, r, color, glow)


static func plume(m: FigureMesh, a: Vector3, b: Vector3, w: float, color: Color, tip: Color,
		bend := Vector3.ZERO, normal := Vector3.BACK) -> void:
	m.leaf(a, b, w, color, {"end": tip, "bend": bend, "up": normal, "steps": 1, "flat": 0.57, "wave": 0.1})


static func flower(m: FigureMesh, p: Vector3, r: float, color: Color) -> void:
	for j in 5:
		var a := j * TAU / 5
		bead(m, p + Vector3(cos(a), sin(a), -0.32 * sin(a)) * r * 0.65, r * 0.44, color, 0.05)
	bead(m, p + Vector3.BACK * r * 0.32, r * 0.42, GOLD)


static func gem(m: FigureMesh, p: Vector3, r: float, color: Color) -> void:
	m.crystal(p - Vector3.UP * r, p + Vector3.UP * r, r * 0.53, color, {"glow": 0.33})
