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


static func back_confirms(last_ms: int, now_ms: int) -> bool:
	return last_ms >= 0 and now_ms - last_ms <= BACK_WINDOW_MS


## Ränder für Kerben und runde Ecken in Oberflächen-Einheiten: x links, y oben, z rechts, w unten.
static func safe_margins(safe: Rect2i, screen: Vector2i, viewport: Vector2) -> Vector4:
	if screen.x <= 0 or screen.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		return Vector4.ZERO
	var factor := Vector2(viewport.x / screen.x, viewport.y / screen.y)
	return Vector4(
		maxi(safe.position.x, 0) * factor.x,
		maxi(safe.position.y, 0) * factor.y,
		maxi(screen.x - safe.end.x, 0) * factor.x,
		maxi(screen.y - safe.end.y, 0) * factor.y)
