class_name ModelFallback
extends RefCounted
## Ersatz für Monsterlinien, die noch kein eigenes Modell haben: ein Wichtel in Katalogfarbe.


static func build(stage: int, color: Color) -> FigureBlueprint:
	var grow: float = [1.0, 1.45, 2.05][clampi(stage, 1, 3) - 1]
	var bp := FigureBlueprint.new()
	bp.height = 0.84 * grow
	bp.radius = 0.36 * grow
	bp.accent = color
	var radii := Vector3(0.32, 0.3, 0.29) * grow
	var m := bp.part("head", "", Vector3(0, 0.38 * grow, 0), "head")
	m.ball(Vector3.ZERO, radii, color, {"bottom": color.darkened(0.25)})
	FigureParts.eyes(bp, "head", Vector3.ZERO, radii, 0.08 * grow, color.lightened(0.4))
	FigureParts.cheeks(m, Vector3.ZERO, radii, 0.05 * grow, Color("ff8f9a"))
	FigureParts.smile(bp, "head", Vector3.ZERO, radii, 0.1 * grow)
	# Je Stufe ein Zipfel mehr
	for i in stage:
		var x := (i - (stage - 1) * 0.5) * 0.17 * grow
		m.leaf(Vector3(x, radii.y * 0.85, 0), Vector3(x * 1.7, radii.y * 0.85 + 0.2 * grow, -0.03), 0.06 * grow, color.lightened(0.2), {"up": Vector3.BACK})
	for side: float in [-1.0, 1.0]:
		var n := "l" if side < 0.0 else "r"
		var foot := FigureParts.leg(bp, "leg_" + n, Vector3(side * 0.14 * grow, 0.11 * grow, 0.04), side, 0.0 if side < 0.0 else PI)
		foot.ball(Vector3(0, -0.05 * grow, 0.03), Vector3(0.1, 0.06, 0.12) * grow, color.darkened(0.35))
	return bp.finish()
