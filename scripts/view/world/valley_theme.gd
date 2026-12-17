class_name ValleyTheme
extends RefCounted
## Die Stimmung einer Karte: Himmel, Licht, Dunst, Farben von Boden, Wasser und Bewuchs.
## Nur Werte. Die Voreinstellung ist der frühe Abend der Quellwiese; Karten überschreiben, was anders ist.

enum Kind { MEADOW, GORGE, MOONGROVE, AUTUMN, VOLCANO, CLOUD, OBSERVATORY, CITADEL }

var kind: Kind = Kind.MEADOW
var biome: String = "wiese"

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
		"muehlenbach":
			return _mill()
		"sonnenhang":
			return _sunslope()
		"wasserfallklamm":
			return _gorge()
		"basaltbruecke":
			return _basalt()
		"geysirbecken":
			return _geyser()
		"mondhain":
			return _moongrove()
		"gluehpilzgrotte":
			return _grotto()
		"spiegelteich":
			return _mirrorlake()
		"bernsteinhain":
			return _autumn()
		"windgrat":
			return _windridge()
		"glutkessel":
			return _volcano()
		"wolkensteg":
			return _cloud()
		"sternenwarte":
			return _observatory()
		"urquelle":
			return _citadel()
	return ValleyTheme.new()


## Mühlenbach: heller Spätnachmittag, sattes Ufergrün, klares Mühlenwasser.
static func _mill() -> ValleyTheme:
	var t := ValleyTheme.new()
	t.kind = Kind.MEADOW
	t.biome = "muehle"
	t.sun_rotation = Vector3(-40, -44, 0)
	t.sun_color = Color("ffe8b8")
	t.sun_energy = 1.68
	t.water_shallow = Color("56cbe0")
	t.firefly_count = 54
	return t


## Sonnenhang: goldene Stunde, blühende Terrassen, warmes Abendrot.
static func _sunslope() -> ValleyTheme:
	var t := ValleyTheme.new()
	t.kind = Kind.MEADOW
	t.biome = "sonnenhang"
	t.sky = {
		"zenith": Color(0.28, 0.36, 0.72), "middle": Color(0.68, 0.56, 0.78), "low": Color(1.0, 0.72, 0.46),
		"below": Color(0.72, 0.54, 0.66), "cloud_light": Color(1.0, 0.88, 0.68), "cloud_dark": Color(0.80, 0.54, 0.62),
		"sun_glow": Color(1.0, 0.58, 0.22),
	}
	t.sun_rotation = Vector3(-24, -58, 0)
	t.sun_color = Color("ffc678")
	t.sun_energy = 1.72
	t.fog_color = Color("f0bfa8")
	t.ground = {
		"grass_light": Color(0.64, 0.74, 0.32), "grass_dark": Color(0.42, 0.58, 0.28), "grass_warm": Color(0.84, 0.76, 0.34),
		"path_color": Color(0.90, 0.78, 0.56), "path_edge": Color(0.74, 0.58, 0.39),
	}
	t.flowers = [Color("ffd954"), Color("ff9e58"), Color("fff5d6"), Color("f3a9bd")]
	t.firefly = Color("ffd866")
	t.firefly_count = 62
	return t


## Basaltbrücke: kühler Gebirgsmorgen, dunkler Schieferbasalt, tiefe Schlucht.
static func _basalt() -> ValleyTheme:
	var t := _gorge()
	t.biome = "basalt"
	t.sky = {
		"zenith": Color(0.18, 0.36, 0.66), "middle": Color(0.46, 0.66, 0.86), "low": Color(0.82, 0.90, 0.96),
		"below": Color(0.48, 0.58, 0.74), "cloud_light": Color(0.95, 0.97, 1.0), "cloud_dark": Color(0.56, 0.64, 0.78),
		"sun_glow": Color(1.0, 0.88, 0.68),
	}
	t.ground["rock_light"] = Color(0.36, 0.40, 0.52)
	t.ground["rock_shade"] = Color(0.14, 0.17, 0.30)
	t.ground["path_color"] = Color(0.76, 0.74, 0.70)
	t.rock_tint = Color(0.66, 0.70, 0.86)
	t.conifer_bias = 0.6
	return t


## Geysirbecken: türkise Thermalpools, heller Kalksinter und warmer Dampf.
static func _geyser() -> ValleyTheme:
	var t := _gorge()
	t.biome = "geysir"
	t.fog_color = Color("bfe4e8")
	t.water_deep = Color("1898b0")
	t.water_shallow = Color("62f0dc")
	t.water_glow = 0.16
	t.ground["rock_light"] = Color(0.78, 0.74, 0.66)
	t.ground["rock_shade"] = Color(0.46, 0.48, 0.54)
	t.ground["grass_light"] = Color(0.50, 0.72, 0.44)
	t.firefly = Color("b2fff2")
	t.firefly_count = 64
	return t


## Glühpilz-Grotte: tiefer leuchtender Felskessel mit türkis-violetten Pilzen.
static func _grotto() -> ValleyTheme:
	var t := _moongrove()
	t.biome = "grotte"
	t.ambient = Color("7b6cd8")
	t.fog_color = Color("2e2262")
	t.ground["grass_light"] = Color(0.22, 0.46, 0.56)
	t.ground["grass_dark"] = Color(0.14, 0.24, 0.44)
	t.ground["rune_color"] = Color(0.82, 0.56, 1.0)
	t.firefly = Color("e2a8ff")
	t.firefly_count = 100
	return t


## Spiegelteich: sternenklare Mondnacht über spiegelndem Silberwasser.
static func _mirrorlake() -> ValleyTheme:
	var t := _moongrove()
	t.biome = "spiegelteich"
	t.ambient = Color("6e88df")
	t.water_deep = Color("12306e")
	t.water_shallow = Color("4cb4ec")
	t.water_glow = 0.28
	t.firefly = Color("b4ecff")
	t.firefly_count = 96
	return t


## Bernsteinhain: gold-roter Herbstabend mit Ahornlaub und Honiglicht.
static func _autumn() -> ValleyTheme:
	var t := ValleyTheme.new()
	t.kind = Kind.AUTUMN
	t.biome = "bernstein"
	t.sky = {
		"zenith": Color(0.24, 0.34, 0.66), "middle": Color(0.64, 0.52, 0.70), "low": Color(1.0, 0.68, 0.40),
		"below": Color(0.66, 0.44, 0.52), "cloud_light": Color(1.0, 0.86, 0.62), "cloud_dark": Color(0.76, 0.46, 0.48),
		"sun_glow": Color(1.0, 0.54, 0.18),
	}
	t.far_haze = Color(0.74, 0.56, 0.62)
	t.cloud_deep = Color(0.56, 0.40, 0.54)
	t.cloud_crest = Color(1.0, 0.80, 0.64)
	t.ambient = Color("c28e9e")
	t.ambient_energy = 0.58
	t.sun_rotation = Vector3(-28, -55, 0)
	t.sun_color = Color("ffc47c")
	t.sun_energy = 1.65
	t.fill_color = Color("8698e8")
	t.fog_color = Color("e4b096")
	t.ground = {
		"grass_light": Color(0.74, 0.58, 0.28), "grass_dark": Color(0.48, 0.38, 0.22), "grass_warm": Color(0.86, 0.50, 0.24),
		"path_color": Color(0.88, 0.75, 0.54), "path_edge": Color(0.66, 0.48, 0.34), "verge": Color(0.66, 0.52, 0.28),
		"rock_light": Color(0.64, 0.54, 0.50), "rock_shade": Color(0.38, 0.30, 0.38), "rune_color": Color(1.0, 0.78, 0.32),
	}
	t.leaves = [
		[Color("e88635"), Color("9c3c28")], [Color("f0b43c"), Color("a85e24")], [Color("d4503a"), Color("782834")],
	]
	t.blossom = [Color("ffcf66"), Color("d97834")]
	t.pine_dark = Color("466844")
	t.pine_light = Color("6a8240")
	t.pine_under = Color("283e36")
	t.grass = [Color("7a6c34"), Color("c89642"), Color("8a6a32"), Color("d9a648"), Color("6a5c2e"), Color("b8823c"), Color("7c6230"), Color("e09644")]
	t.flowers = [Color("ffd95c"), Color("ff8c42"), Color("fff2cc"), Color("e85c4a")]
	t.firefly = Color("ffcf68")
	t.firefly_count = 64
	t.butterflies = [Color("ffae42"), Color("ff7842"), Color("ffe26a"), Color("f5c4a2")]
	return t


## Windgrat: dramatische Dämmerung hoch über dem Wolkenmeer.
static func _windridge() -> ValleyTheme:
	var t := _autumn()
	t.biome = "windgrat"
	t.sky = {
		"zenith": Color(0.18, 0.30, 0.62), "middle": Color(0.48, 0.56, 0.80), "low": Color(0.96, 0.74, 0.54),
		"below": Color(0.58, 0.56, 0.76), "cloud_light": Color(1.0, 0.90, 0.80), "cloud_dark": Color(0.62, 0.56, 0.74),
		"sun_glow": Color(1.0, 0.66, 0.34),
	}
	t.conifer_bias = 0.65
	t.tree_step = 2.65
	t.ground["slabs"] = 1.0
	t.ground["strata"] = 1.0
	t.fog_color = Color("c8bad8")
	t.firefly = Color("d8f4ff")
	return t


## Glutkessel: warmer, gemütlich-mythischer Schmiedekrater in Kupfer und Bernstein.
static func _volcano() -> ValleyTheme:
	var t := ValleyTheme.new()
	t.kind = Kind.VOLCANO
	t.biome = "glutkessel"
	t.sky = {
		"zenith": Color(0.14, 0.12, 0.28), "middle": Color(0.36, 0.22, 0.38), "low": Color(0.88, 0.44, 0.26),
		"below": Color(0.30, 0.16, 0.26), "cloud_light": Color(0.98, 0.66, 0.40), "cloud_dark": Color(0.44, 0.24, 0.36),
		"sun_glow": Color(1.0, 0.48, 0.18), "stars": 0.45,
	}
	t.far_haze = Color(0.46, 0.28, 0.38)
	t.far_tint = Color(0.76, 0.62, 0.68)
	t.cloud_deep = Color(0.32, 0.18, 0.30)
	t.cloud_crest = Color(0.94, 0.56, 0.34)
	t.ambient = Color("a8749c")
	t.ambient_energy = 0.74
	t.sun_rotation = Vector3(-36, -42, 0)
	t.sun_color = Color("ffbe86")
	t.sun_energy = 1.45
	t.fill_color = Color("7b86e0")
	t.front_energy = 0.26
	t.front_color = Color("ffe0c4")
	t.fog_color = Color("5a3448")
	t.glow_intensity = 0.92
	t.glow_threshold = 0.84
	t.ground = {
		"grass_light": Color(0.36, 0.34, 0.40), "grass_dark": Color(0.24, 0.22, 0.30), "grass_warm": Color(0.52, 0.38, 0.32),
		"path_color": Color(0.78, 0.64, 0.48), "path_edge": Color(0.52, 0.36, 0.32), "verge": Color(0.42, 0.34, 0.36),
		"shore": Color(0.54, 0.42, 0.38), "wet": Color(0.68, 0.34, 0.18), "rock_light": Color(0.44, 0.38, 0.46),
		"rock_shade": Color(0.22, 0.18, 0.28), "haze_deep": Color(0.24, 0.14, 0.24), "slabs": 1.0, "strata": 1.0,
		"rune_color": Color(1.0, 0.66, 0.26),
	}
	t.water_deep = Color("b84420")
	t.water_shallow = Color("ff9e38")
	t.water_glow = 0.32
	t.fall_body = Color(0.94, 0.52, 0.24)
	t.fall_foam = Color(1.0, 0.90, 0.58)
	t.leaves = [
		[Color("d46b38"), Color("782c2a")], [Color("e89e3c"), Color("884426")], [Color("9c5244"), Color("502834")],
	]
	t.blossom = [Color("ffbe5c"), Color("d95a34")]
	t.pine_dark = Color("4e3e46")
	t.pine_light = Color("6c524c")
	t.pine_under = Color("2a202c")
	t.rock_tint = Color(0.78, 0.72, 0.84)
	t.grass = [Color("5e4c44"), Color("9c6a46"), Color("544240"), Color("b27848"), Color("48383a"), Color("8c5c42"), Color("5a4440"), Color("c48a4c")]
	t.flowers = [Color("ffbe5c"), Color("ff7a42"), Color("ffe8a8"), Color("d882b4")]
	t.conifer_bias = 0.4
	t.tree_step = 2.6
	t.firefly = Color("ffb652")
	t.firefly_count = 86
	t.butterflies = [Color("ffb44c"), Color("ff7a4c"), Color("ffe278"), Color("ffd4b0")]
	t.butterfly_glow = 1.4
	return t


## Wolkensteg: silbergoldenes Morgengrauen auf schwebenden Terrassen über dem Wolkenmeer.
static func _cloud() -> ValleyTheme:
	var t := ValleyTheme.new()
	t.kind = Kind.CLOUD
	t.biome = "wolkensteg"
	t.sky = {
		"zenith": Color(0.28, 0.46, 0.84), "middle": Color(0.62, 0.78, 0.96), "low": Color(1.0, 0.92, 0.80),
		"below": Color(0.78, 0.84, 0.96), "cloud_light": Color(1.0, 0.98, 0.94), "cloud_dark": Color(0.74, 0.80, 0.94),
		"sun_glow": Color(1.0, 0.86, 0.56),
	}
	t.far_haze = Color(0.76, 0.84, 0.96)
	t.far_tint = Color(0.96, 0.98, 1.0)
	t.cloud_deep = Color(0.66, 0.74, 0.92)
	t.cloud_crest = Color(1.0, 0.96, 0.90)
	t.ambient = Color("a6b8f2")
	t.ambient_energy = 0.68
	t.sun_rotation = Vector3(-38, -46, 0)
	t.sun_color = Color("fff2cf")
	t.sun_energy = 1.62
	t.fill_color = Color("9ce2ff")
	t.fog_color = Color("dce8fa")
	t.ground = {
		"grass_light": Color(0.58, 0.80, 0.62), "grass_dark": Color(0.36, 0.60, 0.54), "grass_warm": Color(0.78, 0.86, 0.64),
		"path_color": Color(0.95, 0.91, 0.82), "path_edge": Color(0.76, 0.70, 0.62), "verge": Color(0.66, 0.76, 0.68),
		"rock_light": Color(0.86, 0.86, 0.92), "rock_shade": Color(0.58, 0.62, 0.76), "slabs": 1.0,
		"rune_color": Color(0.58, 0.92, 1.0),
	}
	t.water_deep = Color("2a8ec8")
	t.water_shallow = Color("7ce8f6")
	t.water_glow = 0.14
	t.leaves = [
		[Color("7ecfa2"), Color("3e8470")], [Color("94d8c4"), Color("467a84")], [Color("b6e09a"), Color("589268")],
	]
	t.blossom = [Color("fff0c2"), Color("d8c4f4")]
	t.rock_tint = Color(0.92, 0.94, 1.0)
	t.tree_step = 2.6
	t.firefly = Color("fff0b4")
	t.firefly_count = 76
	t.butterflies = [Color("9ef4ff"), Color("ffe88c"), Color("e2c4ff"), Color("ffffff")]
	t.butterfly_glow = 0.9
	return t


## Sternenwarte: Polarlicht-Dämmerung, antikes Astrolabium und glühende Sternenrunen.
static func _observatory() -> ValleyTheme:
	var t := _moongrove()
	t.kind = Kind.OBSERVATORY
	t.biome = "sternenwarte"
	t.sky = {
		"zenith": Color(0.05, 0.08, 0.24), "middle": Color(0.12, 0.28, 0.44), "low": Color(0.34, 0.56, 0.62),
		"below": Color(0.14, 0.18, 0.36), "cloud_light": Color(0.52, 0.84, 0.82), "cloud_dark": Color(0.18, 0.28, 0.48),
		"sun_glow": Color(0.28, 0.86, 0.72), "stars": 1.0, "moon": 0.85,
	}
	t.ambient = Color("7c98e4")
	t.fog_color = Color("2c446c")
	t.ground["path_color"] = Color(0.92, 0.84, 0.62)
	t.ground["rune_color"] = Color(1.0, 0.86, 0.44)
	t.firefly = Color("ffe68a")
	t.firefly_count = 96
	return t


## Thron der Urquelle: strahlendes Morgengrauen im heiligen Amphitheater über den Wolken.
static func _citadel() -> ValleyTheme:
	var t := _cloud()
	t.kind = Kind.CITADEL
	t.biome = "urquelle"
	t.sky = {
		"zenith": Color(0.18, 0.26, 0.62), "middle": Color(0.48, 0.52, 0.82), "low": Color(1.0, 0.86, 0.62),
		"below": Color(0.54, 0.52, 0.78), "cloud_light": Color(1.0, 0.94, 0.80), "cloud_dark": Color(0.58, 0.56, 0.80),
		"sun_glow": Color(1.0, 0.76, 0.36), "stars": 0.4,
	}
	t.ambient = Color("a2a8f0")
	t.ambient_energy = 0.74
	t.sun_color = Color("ffe4a8")
	t.sun_energy = 1.72
	t.glow_intensity = 0.95
	t.glow_threshold = 0.84
	t.ground["path_color"] = Color(0.96, 0.88, 0.68)
	t.ground["rune_color"] = Color(0.55, 0.96, 1.0)
	t.water_glow = 0.24
	t.firefly = Color("ffe88c")
	t.firefly_count = 100
	t.butterfly_glow = 1.2
	return t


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
