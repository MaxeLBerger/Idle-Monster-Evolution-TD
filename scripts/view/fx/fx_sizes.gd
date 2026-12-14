class_name FxSizes
extends RefCounted
## Maße der Figuren, damit Geschosse, Zahlen und Zeichen sie treffen. Aus UnitFactory gelesen
## und je Art gemerkt.

## x: Mitte bzw. Schnauze, y: Oberkante, z: Radius (alles in Metern auf dem Feld).
static var _enemies: Dictionary = {}
static var _monsters: Dictionary = {}


static func enemy(id: String) -> Vector3:
	if not _enemies.has(id):
		var figure := UnitFactory.enemy(id)
		var box := figure.bounds()
		_enemies[id] = Vector3(box.get_center().y, box.end.y, figure.radius)
		figure.free()
	return _enemies[id]


static func monster(id: String, stage: int) -> Vector3:
	var s := clampi(stage, 1, MonsterCatalog.MAX_STAGE)
	var key := "%s:%d" % [id, s]
	if not _monsters.has(key):
		var field: float = UnitViews.FIELD_SCALE[s - 1]
		var height := 0.6 + 0.4 * s
		var radius := 0.25 + 0.17 * s
		if MonsterCatalog.ALL.has(id):
			var figure := UnitFactory.monster(id, s)
			height = figure.height
			radius = figure.radius
			figure.free()
		_monsters[key] = Vector3(height * 0.6, height, radius) * field
	return _monsters[key]
