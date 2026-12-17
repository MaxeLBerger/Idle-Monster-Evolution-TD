class_name CampaignArt
extends RefCounted
## Ein gemeinsamer Bildbogen je Motivgruppe. Innenrand hält Nachbarbilder aus der Filterung.
static var PLACES: Texture2D:
	get:
		if PLACES == null:
			PLACES = load("res://assets/ui/kampagne/orte.png")
		return PLACES
static var VISTAS: Texture2D:
	get:
		if VISTAS == null:
			VISTAS = load("res://assets/ui/kampagne/panoramen.png")
		return VISTAS
static var FACES: Texture2D:
	get:
		if FACES == null:
			FACES = load("res://assets/ui/kampagne/wesen.png")
		return FACES


static func region(atlas: Texture2D, cols: int, x: int, y: int) -> Rect2:
	var cell := atlas.get_size() / Vector2(cols, 5)
	return Rect2(cell * Vector2(x, y), cell).grow(-3.0)


static func texture(atlas: Texture2D, rect: Rect2) -> AtlasTexture:
	var out := AtlasTexture.new()
	out.atlas = atlas
	out.region = rect
	out.filter_clip = true
	return out


static func place(id: String) -> Texture2D:
	var def: Dictionary = MapData.MAPS[id]
	return texture(PLACES, region(PLACES, 3, int(def.stage) - 1, int(def.act) - 1))


static func portrait(id: String) -> Texture2D:
	for row in CampaignCatalog.FAMILIES.size():
		var col: int = CampaignCatalog.FAMILIES[row].find(id)
		if col >= 0:
			return texture(FACES, region(FACES, 4, col, row))
	return TalUi.icon_texture("skull_mist")


static func medal(c: Control, center: Vector2, radius: float, col: int, row: int, tint: Color) -> void:
	var rect := region(PLACES, 3, col, row)
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 64:
		var dir := Vector2.from_angle(TAU * i / 64.0)
		points.append(center + radius * dir)
		uv.append((rect.get_center() + rect.size * dir * 0.5) / PLACES.get_size())
	c.draw_colored_polygon(points, tint, uv, PLACES)
