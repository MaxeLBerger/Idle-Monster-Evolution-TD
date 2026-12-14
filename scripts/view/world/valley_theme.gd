class_name ValleyTheme
extends RefCounted
## Die Stimmung einer Karte: Himmel, Licht, Dunst, Farben von Boden, Wasser und Bewuchs.
## Nur Werte. Die Voreinstellung ist der frühe Abend der Quellwiese; Karten überschreiben, was anders ist.

enum Kind { MEADOW, GORGE, MOONGROVE }

var kind: Kind = Kind.MEADOW

# Himmel und Ferne
var sky: Dictionary = {}
var far_haze := Color(0.70, 0.63, 0.84)
var far_tint := Color(1, 1, 1)
var cloud_deep := Color(0.56, 0.52, 0.76)
var cloud_crest := Color(1.0, 0.86, 0.80)

# Licht und Luft
var ambient := Color("9c97e0")
var ambient_energy: float = 0.55
var sun_rotation := Vector3(-33, -52, 0)
var sun_color := Color("ffd596")
var sun_energy: float = 1.6
var fill_color := Color("8fa6ff")
var fill_energy: float = 0.28
## Schwaches Licht von vorn, damit Figuren auch in dunklen Stimmungen ein Gesicht haben.
var front_energy: float = 0.0
var front_color := Color("ffe2c4")
var fog_color := Color("e9c9c4")
var fog_begin: float = 42.0
var fog_end: float = 100.0
var fog_density: float = 0.75
var glow_intensity: float = 0.75
var glow_threshold: float = 0.95
var exposure: float = 1.0
var saturation: float = 1.1
var contrast: float = 1.06

# Boden und Wasser (Werte für die Shader, fehlende bleiben bei deren Voreinstellung)
var ground: Dictionary = {}
var water_deep := Color("2a83ad")
var water_shallow := Color("4fb8c9")
var water_glow: float = 0.0
var fall_body := Color(0.36, 0.72, 0.80)
var fall_foam := Color(0.92, 0.99, 0.97)

# Bewuchs
var leaves: Array = ValleyProps.LEAVES
var blossom: Array = ValleyProps.BLOSSOM
var pine_dark := Color("56895a")
var pine_light := Color("6c9d56")
var pine_under := Color("2f5148")
var rock_tint := Color.WHITE
var grass: Array = [Color("5f9a4c"), Color("a6cb5a"), Color("6aa34c"), Color("bdd463"), Color("558f48"), Color("9ec456"), Color("67994a"),
		Color("c9cc6a")]
var flowers: Array = [Color("fdf6e3"), Color("ffd966"), Color("f3a9bd"), Color("c9b6f0")]
## Anteil der Nadelbäume (0: Laubwald, 1: nur Tannen).
var conifer_bias: float = 0.0
## Abstand der Bäume (größer: lichter).
var tree_step: float = 2.15

# Leben in der Luft
var firefly := Color("ffe083")
var firefly_count: int = 48
var butterflies: Array = [Color("ff9f43"), Color("ffd84d"), Color("6fc4ff"), Color("ff8fb8")]
var butterfly_glow: float = 0.25


static func of(map_id: String) -> ValleyTheme:
	match map_id:
		"wasserfallklamm":
			return _gorge()
		"mondhain":
			return _moongrove()
	return ValleyTheme.new()


## Enge Klamm: blaugrauer Fels, stürzendes Wasser, helles Mittagslicht von oben und kühle Gischtluft.
static func _gorge() -> ValleyTheme:
	var t := ValleyTheme.new()
	t.kind = Kind.GORGE
	t.sky = {
		"zenith": Color(0.22, 0.50, 0.82), "middle": Color(0.52, 0.80, 0.94), "low": Color(0.86, 0.96, 0.97),
		"below": Color(0.55, 0.70, 0.82), "cloud_light": Color(0.98, 0.99, 1.0), "cloud_dark": Color(0.68, 0.80, 0.90),
		"sun_glow": Color(1.0, 0.92, 0.70),
	}
	t.far_haze = Color(0.66, 0.80, 0.88)
	t.far_tint = Color(0.88, 1.0, 1.04)
	t.cloud_deep = Color(0.48, 0.64, 0.80)
	t.cloud_crest = Color(0.92, 0.98, 1.0)
	t.ambient = Color("86a4e4")
	t.ambient_energy = 0.62
	t.sun_rotation = Vector3(-48, -34, 0)
	t.sun_color = Color("fff0cf")
	t.sun_energy = 1.55
	t.fill_color = Color("7fd6ee")
	t.fill_energy = 0.34
	t.fog_color = Color("a6d2e4")
	t.fog_begin = 46.0
	t.fog_end = 112.0
	t.fog_density = 0.66
	t.saturation = 1.16
	t.exposure = 0.93
	t.contrast = 1.12
	t.ground = {
		"grass_light": Color(0.45, 0.68, 0.33), "grass_dark": Color(0.20, 0.43, 0.32), "grass_warm": Color(0.62, 0.70, 0.33),
		"path_color": Color(0.87, 0.80, 0.66), "path_edge": Color(0.64, 0.55, 0.45), "verge": Color(0.50, 0.58, 0.42),
		"shore": Color(0.55, 0.58, 0.60), "wet": Color(0.14, 0.34, 0.42), "rock_light": Color(0.49, 0.52, 0.64),
		"rock_shade": Color(0.17, 0.22, 0.40), "haze_deep": Color(0.30, 0.45, 0.58), "slabs": 1.0, "strata": 1.0,
		"rune_color": Color(0.35, 0.90, 0.95),
	}
	t.water_deep = Color("1f7fa8")
	t.water_shallow = Color("52c6cc")
	t.water_glow = 0.05
	t.fall_body = Color(0.40, 0.77, 0.86)
	t.leaves = [
		[Color("8fc063"), Color("3b7a58")], [Color("66a86a"), Color("2d6458")], [Color("b2c862"), Color("5b8a50")],
	]
	t.blossom = [Color("f6e3a1"), Color("c8a24e")]
	t.pine_dark = Color("3f7a62")
	t.pine_light = Color("57905f")
	t.pine_under = Color("21434a")
	t.rock_tint = Color(0.80, 0.83, 0.96)
	t.grass = [Color("4f8c54"), Color("93c35c"), Color("58945a"), Color("a9cc66"), Color("46804f"), Color("86b85a"), Color("528a50"),
			Color("b4c46a")]
	t.flowers = [Color("fdf6e3"), Color("9fd9ff"), Color("ffd966"), Color("c9b6f0")]
	t.conifer_bias = 0.3
	t.tree_step = 2.35
	t.firefly = Color("d8f6ff")
	t.firefly_count = 40
	t.butterflies = [Color("6fc4ff"), Color("8ff0e0"), Color("ffd84d"), Color("ffffff")]
	return t


## Mondhain: tiefblaue Nacht, silbernes Mondlicht und Pflanzen, die von selbst leuchten.
static func _moongrove() -> ValleyTheme:
	var t := ValleyTheme.new()
	t.kind = Kind.MOONGROVE
	t.sky = {
		"zenith": Color(0.035, 0.045, 0.15), "middle": Color(0.09, 0.11, 0.30), "low": Color(0.24, 0.26, 0.52),
		"below": Color(0.11, 0.11, 0.27), "cloud_light": Color(0.42, 0.45, 0.72), "cloud_dark": Color(0.17, 0.18, 0.40),
		"sun_glow": Color(0.0, 0.0, 0.0), "stars": 1.0, "moon": 1.0,
	}
	t.far_haze = Color(0.17, 0.18, 0.38)
	t.far_tint = Color(0.34, 0.40, 0.68)
	t.cloud_deep = Color(0.10, 0.11, 0.27)
	t.cloud_crest = Color(0.36, 0.40, 0.66)
	t.ambient = Color("6d74d0")
	t.ambient_energy = 0.82
	t.sun_rotation = Vector3(-44, -38, 0)
	t.sun_color = Color("bccfff")
	t.sun_energy = 1.05
	t.fill_color = Color("4fd8d0")
	t.fill_energy = 0.3
	t.front_energy = 0.34
	t.front_color = Color("ffe4cc")
	t.fog_color = Color("2b2f68")
	t.fog_begin = 36.0
	t.fog_end = 96.0
	t.fog_density = 0.8
	t.glow_intensity = 0.95
	t.glow_threshold = 0.82
	t.exposure = 1.05
	t.saturation = 1.12
	t.ground = {
		"grass_light": Color(0.24, 0.52, 0.50), "grass_dark": Color(0.13, 0.31, 0.40), "grass_warm": Color(0.30, 0.50, 0.55),
		"path_color": Color(0.93, 0.76, 0.48), "path_edge": Color(0.58, 0.43, 0.40), "verge": Color(0.27, 0.39, 0.44),
		"shore": Color(0.42, 0.44, 0.58), "wet": Color(0.08, 0.17, 0.34), "rock_light": Color(0.46, 0.47, 0.68),
		"rock_shade": Color(0.22, 0.22, 0.42), "haze_deep": Color(0.08, 0.08, 0.22), "rune_color": Color(0.45, 0.85, 1.0),
		"cloud_shade": 0.5,
	}
	t.water_deep = Color("14397a")
	t.water_shallow = Color("2f7fb8")
	t.water_glow = 0.2
	t.fall_body = Color(0.24, 0.48, 0.76)
	t.fall_foam = Color(0.74, 0.90, 1.0)
	t.leaves = [
		[Color("4d8f8a"), Color("1f4a5c")], [Color("5a78b0"), Color("262f66")], [Color("3f9a80"), Color("1c5050")],
	]
	t.blossom = [Color("c9e8ff"), Color("7a8fd8")]
	t.pine_dark = Color("2c5a6a")
	t.pine_light = Color("38706c")
	t.pine_under = Color("142c44")
	t.rock_tint = Color(0.80, 0.82, 1.0)
	t.grass = [Color("23605f"), Color("4fa892"), Color("2a5c6c"), Color("62b4a8"), Color("1f5264"), Color("5aa0b4"), Color("2c6660"),
			Color("7cc4a4")]
	t.flowers = [Color("cfe9ff"), Color("8ff0e4"), Color("d6b8ff"), Color("fff0b8")]
	t.tree_step = 2.3
	t.firefly = Color("a8ffd8")
	t.firefly_count = 90
	t.butterflies = [Color("9dffd8"), Color("9fd4ff"), Color("d3b0ff"), Color("e8ffb0")]
	t.butterfly_glow = 1.6
	return t
