class_name PlatformRules
extends RefCounted
## Reine Rechenregeln für Geräteeigenheiten, ohne Knoten und prüfbar.

## Höher als so viele Bildzeilen wird 3D auf dem Handy nicht gerechnet (die Oberfläche bleibt scharf).
const MOBILE_3D_HEIGHT := 900
const MIN_3D_SCALE := 0.6
## So lange gilt ein erstes "Zurück" als Vorwarnung.
const BACK_WINDOW_MS := 2000


static func render_scale(window_size: Vector2i) -> float:
	var height := mini(window_size.x, window_size.y)
	if height <= 0:
		return 1.0
	return clampf(float(MOBILE_3D_HEIGHT) / height, MIN_3D_SCALE, 1.0)


## Schließt dieser Druck das Spiel? Nur ganz außen (Lager ohne offenes Fenster, kein Kampf)
## und nur als zweiter Druck innerhalb der Frist. Alles davor regelt die Oberfläche über ui_cancel.
static func back_quits(at_root: bool, last_ms: int, now_ms: int) -> bool:
	return at_root and last_ms >= 0 and now_ms - last_ms <= BACK_WINDOW_MS
