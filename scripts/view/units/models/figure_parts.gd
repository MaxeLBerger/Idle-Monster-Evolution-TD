class_name FigureParts
extends RefCounted
## Bausteine, die alle Figuren teilen, damit sie aus derselben Welt stammen: Augen, Mund,
## Bäckchen, Füße. Koordinaten immer relativ zum Elternteil, +Z ist vorn.

const EYE_DARK := Color("2a1830")


## Punkt und Richtung auf einer Ellipse, Winkel in Grad (yaw 0 = vorn).
static func on_surface(center: Vector3, radii: Vector3, yaw: float, pitch: float, out: float = 1.0) -> Dictionary:
	var y := deg_to_rad(yaw)
	var p := deg_to_rad(pitch)
	var dir := Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p))
	var normal := (dir / radii).normalized()
	return {
		"pos": center + dir * radii * out,
		"rot": Vector3(-rad_to_deg(asin(normal.y)), rad_to_deg(atan2(normal.x, normal.z)), 0.0),
		"normal": normal,
	}


## Zwei große glänzende Augen auf der Kopfellipse. size ist der halbe Augendurchmesser.
static func eyes(bp: FigureBlueprint, parent: String, center: Vector3, radii: Vector3, size: float, iris: Color,
		spread: float = 27.0, pitch: float = 6.0, rim: bool = false, name: String = "eye") -> void:
	for side: float in [-1.0, 1.0]:
		var at := on_surface(center, radii, spread * side, pitch, 0.97)
		var m := bp.part("%s_%s" % [name, "l" if side < 0.0 else "r"], parent, at["pos"], "eye", {"rot": at["rot"], "side": side})
		if rim:
			m.ball(Vector3(0, 0, -size * 0.12), Vector3(size * 1.17, size * 1.34, size * 0.42), Color("fff8ea"), {"gloss": 0.4})
		m.ball(Vector3.ZERO, Vector3(size, size * 1.18, size * 0.52), EYE_DARK, {"gloss": 0.95})
		m.ball(Vector3(0, -size * 0.36, size * 0.2), Vector3(size * 0.72, size * 0.66, size * 0.38), iris, {"glow": 0.18, "gloss": 0.9})
		m.ball(Vector3(0, -size * 0.12, size * 0.38), Vector3(size * 0.45, size * 0.5, size * 0.2), EYE_DARK, {"gloss": 0.95})
		m.ball(Vector3(size * 0.34, size * 0.45, size * 0.5), Vector3(size * 0.3, size * 0.34, size * 0.14), Color.WHITE, {"glow": 0.45, "seg": 10, "rings": 8})
		m.ball(Vector3(-size * 0.36, -size * 0.34, size * 0.52), Vector3.ONE * size * 0.13, Color.WHITE, {"glow": 0.45, "seg": 8, "rings": 6})


## Kleiner lächelnder Mund.
static func smile(bp: FigureBlueprint, parent: String, center: Vector3, radii: Vector3, width: float,
		pitch: float = -16.0, color: Color = Color("4a1f28"), out: float = 1.0) -> void:
	var at := on_surface(center, radii, 0.0, pitch, out)
	var m := bp.part("mouth", parent, at["pos"], "mouth", {"rot": at["rot"]})
	var t := width * 0.14
	m.tube([Vector3(-width * 0.5, width * 0.16, 0), Vector3(-width * 0.22, -width * 0.08, t * 0.6),
			Vector3(width * 0.22, -width * 0.08, t * 0.6), Vector3(width * 0.5, width * 0.16, 0)],
			[t * 0.5, t, t, t * 0.5], color, {"sides": 6})


## Rosige Bäckchen, direkt ins Kopfmesh.
static func cheeks(m: FigureMesh, center: Vector3, radii: Vector3, size: float, color: Color,
		spread: float = 46.0, pitch: float = -10.0) -> void:
	for side: float in [-1.0, 1.0]:
		var at := on_surface(center, radii, spread * side, pitch, 0.985)
		m.ball(at["pos"], Vector3(size, size * 0.62, size * 0.22), color, {"rot": at["rot"], "seg": 12, "rings": 8})


## Vier Beine oder zwei Füße: legt je Fuß ein Teil mit Gangphase an und gibt dessen Mesh zurück.
static func leg(bp: FigureBlueprint, name: String, hip: Vector3, side: float, phase: float) -> FigureMesh:
	return bp.part(name, "", hip, "leg", {"side": side, "phase": phase})


## Tropfenförmige Flamme mit hellem Kern, steht in +Y.
static func flame(m: FigureMesh, at: Vector3, size: float, outer: Color = Color("ff7a26"), inner: Color = Color("ffe35c")) -> void:
	m.ball(at + Vector3(0, size * 0.75, 0), Vector3(size * 0.72, size * 0.95, size * 0.72), outer, {"top_point": 0.85, "glow": 0.55, "seg": 12, "rings": 10})
	m.ball(at + Vector3(0, size * 0.55, size * 0.38), Vector3(size * 0.45, size * 0.62, size * 0.42), inner, {"top_point": 0.7, "glow": 0.9, "seg": 10, "rings": 8})


## Fünfzackiger Stern als leuchtende Zierde.
static func star(m: FigureMesh, at: Vector3, size: float, color: Color) -> void:
	m.ball(at, Vector3.ONE * size * 0.45, color.lightened(0.35), {"glow": 0.9, "seg": 8, "rings": 6})
	for i in 5:
		var a := TAU * i / 5.0 + PI * 0.5
		var tip := at + Vector3(cos(a), sin(a), 0) * size
		m.leaf(at, tip, size * 0.3, color, {"glow": 0.7, "up": Vector3.BACK, "profile": [1.0, 0.55, 0.05], "flat": 0.6, "sides": 4, "steps": 1})
