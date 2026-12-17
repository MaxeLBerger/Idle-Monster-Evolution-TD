class_name HeroCraft
extends MistCraft
## Alle Formen werden vor finish() in die vorhandenen, beweglichen Teile modelliert.
## Nur unabhängig schwingende Teile bekommen einen neuen Drehpunkt.
const SEA := Color("206e99")
const NIGHT := Color("383465")
const BARK := Color("854328")
const HONEY := Color("ffce46")
const LIME := Color("beeb57")
const SNOW := Color("edfaff")
const CHERRY := Color("b82e52")
const SIDES := [-1.0, 1.0]


static func suffix(s: float) -> String:
	return "_l" if s < 0 else "_r"


static func band(m: FigureMesh, p: Vector3, r: float, color: Color) -> void:
	arc(m, p, Vector3.RIGHT * r, Vector3.BACK * r, r * 0.21, color)


static func feather(m: FigureMesh, p: Vector3, end: Vector3, w: float, base: Color, tip: Color, bend: float) -> void:
	var v := Vector3(0, bend, 0)
	plume(m, p, end, w, base, tip, v)
	var mid := p.lerp(end, 0.54) + v + Vector3.BACK * w * 0.42
	cord(m, [p, mid, end], w * 0.067, tip, 0.24)


static func tuft(m: FigureMesh, p: Vector3, r: float, base: Color, tip: Color, n: int) -> void:
	for i in n:
		var a := TAU * i / n
		var d := Vector3(cos(a), 0, sin(a))
		plume(m, p + d * r * 0.51, p + (d - Vector3.UP * (0.56 + 0.13 * cos(4 * a))) * r,
			r * 0.255, base, tip, Vector3.UP * 0.047, d)


static func pin(bp: FigureBlueprint, parent: String, p: Vector3, r: float, color: Color, rim := GOLD) -> void:
	var charm := bp.part("charm", parent, p, "heart")
	arc(charm, Vector3.ZERO, Vector3.RIGHT * r, Vector3.UP * r, r * 0.16, rim)
	gem(charm, Vector3.BACK * r * 0.18, r * 1.28, color)


static func claws(m: FigureMesh, p: Vector3, r: float, color: Color) -> void:
	for i in 3:
		var toe := p + Vector3((i - 1) * r * 0.58, 0, r * 0.36)
		m.crystal(toe, toe + Vector3(0, -0.23, 0.93 - absf(i - 1) * 0.18) * r, r * 0.29, color)


static func sprig(m: FigureMesh, p: Vector3, s: float, size: float) -> void:
	for j in 3:
		var tip := p + Vector3(s * (0.3 + j * 0.35), 1.0 - j * 0.46, 0.09) * size
		plume(m, p, tip, size * 0.24, JADE, LIME, Vector3.UP * 0.024)

## Beine laufen im Gelenk des Grundmodells weiter. Hufe und Panzer sitzen relativ zur Standhöhe.
static func feet(bp: FigureBlueprint, r: float, color: Color, talons := false) -> void:
	for key: String in bp.order:
		if bp.parts[key].role != "leg":
			continue
		var h := bp.origin_of(key).y
		var m := mesh(bp, key)
		var foot := Vector3(0, -h + r * 0.58, 0.061)
		m.ball(foot, Vector3(1, 0.67, 1.17) * r, color, {"seg": 9, "rings": 6})
		band(m, Vector3(0, -h + r * 1.44, 0.025), r * 0.81, GOLD)
		if talons:
			claws(m, foot, r, CREAM)
