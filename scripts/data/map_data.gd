class_name MapData
extends RefCounted
## Spielfeld in Metern. Vector2(x, y) entspricht im 3D-Raum Vector3(x, 0, y).
## Das Spielfeld selbst ist eben (Höhe 0), Gelände ringsum darf beliebig hoch sein.
## MapData.new() ist die Quellwiese, MapData.new(id) eine andere Karte aus MAPS.

const PATH_WIDTH := 1.7
const SLOT_RADIUS := 0.8
const DEFAULT_ID := "quellwiese"

## unlock_wave: beste Welle für Rückwärtskompatibilität alter Stände; die Kampagne schaltet Karten
## zusätzlich über den Sieg auf der Vorgängerkarte frei (siehe CampaignProgress).
## Stützpunkte werden für Bewegung, Wegbelag und Vorschau gemeinsam abgerundet.
const MAPS: Dictionary = {
	"quellwiese": {
		"name": "Quellwiese", "desc": "Zwei weite Bögen durch den Obstgarten am Heimatdorf.", "unlock_wave": 0,
		"act": 1, "stage": 1, "biome": "wiese", "waves": 10, "boss": "",
		"mechanic": "Ein Quellrunen-Platz stärkt Wald- und Wassermonster.",
		"hazard": "", "map_pos": Vector2(0.06, 0.72),
		"waypoints": [Vector2(-14, -4), Vector2(-9, -5), Vector2(-4, -5), Vector2(0, -3), Vector2(1, 3), Vector2(5, 5), Vector2(10, 5), Vector2(12, 2), Vector2(12, -4)],
		"slots": [
			Vector2(-9, -3), Vector2(-4, -2.5), Vector2(3, 1), Vector2(-1.5, 2),
			Vector2(7, 3), Vector2(-6, -7), Vector2(4, 7), Vector2(10, -2),
			Vector2(9, 7), Vector2(-2, -7), Vector2(-11, -7),
		],
		"special_slots": {
			3: {"kind": "rune", "elements": ["wald", "wasser"], "range_bonus": 0.15},
		},
	},
	"muehlenbach": {
		"name": "Mühlenbach", "desc": "Geschwungene Schleifen rund um die alte Wassermühle.", "unlock_wave": 4,
		"act": 1, "stage": 2, "biome": "muehle", "waves": 9, "boss": "",
		"mechanic": "Zentrale Bachinsel-Plätze decken gleich mehrere Kehren ab.",
		"hazard": "", "map_pos": Vector2(0.13, 0.52),
		"waypoints": [Vector2(-14, 5), Vector2(-6, 5), Vector2(-6, -4), Vector2(5, -4), Vector2(5, 5), Vector2(13, 5)],
		"slots": [
			Vector2(-10, 3), Vector2(-8, -1), Vector2(-4, 3), Vector2(-4, -2),
			Vector2(0, -2), Vector2(3, 1), Vector2(7, -1), Vector2(7, 3),
			Vector2(10, 7), Vector2(-1, -6),
		],
		"special_slots": {
			4: {"kind": "rune", "elements": ["wasser", "wald"], "damage_bonus": 0.15},
		},
	},
	"sonnenhang": {
		"name": "Sonnenhang", "desc": "Goldene Terrassen bergauf bis zur Höhenquelle.", "unlock_wave": 8,
		"act": 1, "stage": 3, "biome": "sonnenhang", "waves": 10, "boss": "nebelhirsch",
		"mechanic": "Zwei Sonnenrunen stärken Feuer und Licht gegen den Nebelhirsch.",
		"hazard": "", "map_pos": Vector2(0.20, 0.34),
		"waypoints": [Vector2(-14, 6), Vector2(9, 6), Vector2(9, 0), Vector2(-9, 0), Vector2(-9, -6), Vector2(13, -6)],
		"slots": [
			Vector2(-9, 3.5), Vector2(-4, 3.25), Vector2(1, 3.5), Vector2(6, 3.5),
			Vector2(11, 2), Vector2(-11, -2), Vector2(-6.5, -3), Vector2(0, -3.5),
			Vector2(6, -3.5), Vector2(10, -8),
		],
		"special_slots": {
			2: {"kind": "rune", "elements": ["feuer", "licht"], "damage_bonus": 0.2},
			7: {"kind": "rune", "elements": ["feuer", "licht"], "range_bonus": 0.15},
		},
	},
	"wasserfallklamm": {
		"name": "Wasserfallklamm", "desc": "Enge Schleifen zwischen den Felsen. Wenig Platz für weite Würfe.", "unlock_wave": 10,
		"act": 2, "stage": 1, "biome": "klamm", "waves": 10, "boss": "",
		"mechanic": "Zwei Geröllplätze lassen sich mit Tau freiräumen. Gischt schwächt gegen Sturm.",
		"hazard": "gischt", "map_pos": Vector2(0.28, 0.62),
		"waypoints": [Vector2(-14, 6), Vector2(-9, 6), Vector2(-9, -6), Vector2(-3, -6), Vector2(-3, 5), Vector2(3, 5), Vector2(3, -5), Vector2(8, -5), Vector2(8, 4), Vector2(13, 4)],
		"slots": [
			Vector2(-11, 1), Vector2(-6.5, -3), Vector2(-6.5, 2), Vector2(-0.5, -3),
			Vector2(-0.5, 2), Vector2(5.5, -2.5), Vector2(5.5, 0.5), Vector2(10, -1),
			Vector2(-5, -8), Vector2(-1, 7), Vector2(10, 6), Vector2(-11, -3),
		],
		"special_slots": {
			10: {"kind": "rubble", "cost": 85},
			11: {"kind": "rubble", "cost": 85},
		},
	},
	"basaltbruecke": {
		"name": "Basaltbrücke", "desc": "Zwei Nebeltore drängen über eine enge Steinbrücke zusammen.", "unlock_wave": 13,
		"act": 2, "stage": 2, "biome": "basalt", "waves": 10, "boss": "",
		"mechanic": "Zwei Nebeltore teilen den Angriff, bis sie auf der Brücke zusammentreffen.",
		"hazard": "", "map_pos": Vector2(0.35, 0.44),
		"waypoints": [Vector2(-14, -6), Vector2(-8, -6), Vector2(-4, 0), Vector2(13, 0)],
		"extra_paths": [
			[Vector2(-12, 6), Vector2(-8, 6), Vector2(-4, 0), Vector2(13, 0)],
		],
		"slots": [
			Vector2(-10, -4), Vector2(-10, 4), Vector2(-1, 2), Vector2(4, 2),
			Vector2(9, -2), Vector2(9, 2), Vector2(-7, 0), Vector2(-6, -6.5),
			Vector2(-6, 6.5), Vector2(-1, -2), Vector2(4, -2),
		],
		"special_slots": {
			2: {"kind": "rune", "elements": ["stein", "sturm"], "damage_bonus": 0.18},
			6: {"kind": "rubble", "cost": 90},
		},
	},
	"geysirbecken": {
		"name": "Geysirbecken", "desc": "Dampfende Thermalstufen rund um heiße Quellbecken.", "unlock_wave": 16,
		"act": 2, "stage": 3, "biome": "geysir", "waves": 12, "boss": "gischtkoloss",
		"mechanic": "Dampfgeysire bremsen Gegner im Takt. Am Ende wartet der Gischtkoloss.",
		"hazard": "geysir", "map_pos": Vector2(0.42, 0.28),
		"waypoints": [Vector2(-14, -4), Vector2(-9, -4), Vector2(-9, 2), Vector2(-6, 6), Vector2(3, 7), Vector2(9, 5), Vector2(11, 0), Vector2(8, -5), Vector2(2, -6), Vector2(-3, -4), Vector2(-3, 1), Vector2(1, 1)],
		"slots": [
			Vector2(-11, 0), Vector2(-7, 1), Vector2(-5, 4), Vector2(1, 4.5),
			Vector2(7, 3.5), Vector2(13, 1), Vector2(6.5, -3), Vector2(-1, -2),
			Vector2(-5, -5), Vector2(0, -8), Vector2(-1.5, 3),
		],
		"special_slots": {
			5: {"kind": "rubble", "cost": 95},
			7: {"kind": "rune", "elements": ["wasser", "sturm"], "damage_bonus": 0.2},
		},
	},
	"mondhain": {
		"name": "Mondhain", "desc": "Ein Spiralweg zur Quelle in der Mitte. Gute Plätze sind rar.", "unlock_wave": 20,
		"act": 3, "stage": 1, "biome": "mondhain", "waves": 10, "boss": "",
		"mechanic": "Der Mondphasen-Segen wechselt alle drei Wellen zwischen Tempo und Fähigkeitskraft.",
		"hazard": "mondphase", "map_pos": Vector2(0.50, 0.60),
		"waypoints": [Vector2(-14, -3), Vector2(-10, -6), Vector2(-3, -7), Vector2(6, -7), Vector2(11, -4), Vector2(12, 1), Vector2(9, 5), Vector2(3, 7), Vector2(-5, 7), Vector2(-10, 4), Vector2(-10, 0), Vector2(-6, -2), Vector2(3, -2), Vector2(5, 0), Vector2(4, 2), Vector2(0, 2)],
		"slots": [
			Vector2(-8, -4), Vector2(-2, -4), Vector2(6, -4), Vector2(9, -0.5),
			Vector2(5.5, 4), Vector2(0, 4.5), Vector2(-6, 4), Vector2(-8, 1.5),
			Vector2(1, 0), Vector2(10, 7),
		],
		"special_slots": {
			8: {"kind": "rune", "elements": ["licht", "wasser"], "damage_bonus": 0.2},
		},
	},
	"gluehpilzgrotte": {
		"name": "Glühpilz-Grotte", "desc": "Ein schimmernder Felskessel voller Riesenpilze und Sporenpfützen.", "unlock_wave": 23,
		"act": 3, "stage": 2, "biome": "grotte", "waves": 11, "boss": "",
		"mechanic": "Leuchtsporen schützen Nebelwesen aus der Ferne, bis Licht oder Nähe sie enttarnt.",
		"hazard": "sporen", "map_pos": Vector2(0.57, 0.42),
		"waypoints": [Vector2(-14, -5), Vector2(-8, -5), Vector2(-5, -2), Vector2(-5, 5), Vector2(0, 5), Vector2(0, -3), Vector2(6, -3), Vector2(9, 0), Vector2(9, 5), Vector2(13, 5)],
		"slots": [
			Vector2(-10, -3), Vector2(-7, 1), Vector2(-3, 0), Vector2(-3, 3),
			Vector2(2, 3), Vector2(2, -1), Vector2(6, -5), Vector2(7, 1),
			Vector2(11, 2), Vector2(7, 5),
		],
		"special_slots": {
			1: {"kind": "rubble", "cost": 100},
			7: {"kind": "rune", "elements": ["licht", "wald"], "damage_bonus": 0.2},
		},
	},
	"spiegelteich": {
		"name": "Spiegelteich", "desc": "Zwei Seerosen-Stege führen über einen sternenklaren Bergsee zur Inselquelle.", "unlock_wave": 26,
		"act": 3, "stage": 3, "biome": "spiegelteich", "waves": 12, "boss": "schleierkoenigin",
		"mechanic": "Zwei Seewege treffen auf die Zentralinsel. Die Schleierkönigin hüllt ihr Gefolge in Schilde.",
		"hazard": "mondphase", "map_pos": Vector2(0.64, 0.26),
		"waypoints": [Vector2(-14, -5), Vector2(-8, -6), Vector2(6, -6), Vector2(10, -3), Vector2(10, 0), Vector2(2, 0)],
		"extra_paths": [
			[Vector2(-14, 5), Vector2(-8, 6), Vector2(6, 6), Vector2(10, 3), Vector2(10, 0), Vector2(2, 0)],
		],
		"slots": [
			Vector2(-9, -3.5), Vector2(-5, -4), Vector2(0, -4), Vector2(5, -4),
			Vector2(-9, 3.5), Vector2(-5, 4), Vector2(0, 4), Vector2(5, 4),
			Vector2(7, -2), Vector2(7, 2), Vector2(12, 0),
		],
		"special_slots": {
			8: {"kind": "rune", "elements": ["licht", "sturm"], "damage_bonus": 0.22},
			9: {"kind": "rubble", "cost": 100},
		},
	},
	"bernsteinhain": {
		"name": "Bernsteinhain", "desc": "Goldenes Herbstlaub und ein uraltes Aquädukt säumen diesen Doppelpass.", "unlock_wave": 30,
		"act": 4, "stage": 1, "biome": "bernstein", "waves": 11, "boss": "",
		"mechanic": "Bernstein-Sockel schenken +20 % mehr Tau für jeden dort besiegten Gegner.",
		"hazard": "", "map_pos": Vector2(0.71, 0.58),
		"waypoints": [Vector2(-14, 1), Vector2(-9, 1), Vector2(-7, -5), Vector2(-1, -6), Vector2(1, 5), Vector2(7, 6), Vector2(9, 0), Vector2(13, 0)],
		"slots": [
			Vector2(-11, 3), Vector2(-6, 0), Vector2(-5, -3), Vector2(-2.5, -2),
			Vector2(-2, 2), Vector2(3, 2), Vector2(5.5, 3), Vector2(10.5, 2),
			Vector2(5, 8), Vector2(2, -4.5),
		],
		"special_slots": {
			4: {"kind": "amber", "tau_bonus": 0.2},
			7: {"kind": "amber", "tau_bonus": 0.2},
			8: {"kind": "rubble", "cost": 110},
		},
	},
	"windgrat": {
		"name": "Windgrat", "desc": "Ein hoher Kamm über den Wolken mit kurzem Expresspfad und langer Felsschleife.", "unlock_wave": 33,
		"act": 4, "stage": 2, "biome": "windgrat", "waves": 12, "boss": "",
		"mechanic": "Wechselnde Windböen treiben Gegner voran, geben Sturm-Monstern aber +20 % Reichweite.",
		"hazard": "wind", "map_pos": Vector2(0.77, 0.40),
		"waypoints": [Vector2(-14, -4), Vector2(-8, -4), Vector2(-6, 3), Vector2(-3, 6), Vector2(5, 6), Vector2(8, 2), Vector2(8, -4), Vector2(13, -4)],
		"extra_paths": [
			[Vector2(-14, -4), Vector2(13, -4)],
		],
		"slots": [
			Vector2(-10, -2), Vector2(-6, -6), Vector2(-4, 2), Vector2(-4, -2),
			Vector2(0, 4), Vector2(4.5, 3), Vector2(5, -2), Vector2(10, -2),
			Vector2(1, -6), Vector2(10, 1),
		],
		"special_slots": {
			3: {"kind": "sky", "range_bonus": 0.18},
			6: {"kind": "sky", "range_bonus": 0.18},
		},
	},
	"glutkessel": {
		"name": "Glutkessel", "desc": "Ein warm schimmernder Schmiedekrater mit Kupferadern und Basaltpfeilern.", "unlock_wave": 36,
		"act": 4, "stage": 3, "biome": "glutkessel", "waves": 12, "boss": "aschefuerst",
		"mechanic": "Glutschmiede-Plätze entfachen Zusatzbrand. Der Aschefürst wechselt Schild und Panzer.",
		"hazard": "", "map_pos": Vector2(0.83, 0.24),
		"waypoints": [Vector2(-14, 6), Vector2(6, 6), Vector2(11, 3), Vector2(11, -2), Vector2(7, -6), Vector2(-5, -6), Vector2(-10, -3), Vector2(-10, 1), Vector2(0, 1)],
		"slots": [
			Vector2(-10, 4), Vector2(-6, 4), Vector2(3.5, 4), Vector2(8, 2.5),
			Vector2(9, -1), Vector2(5, -4), Vector2(-3, -4), Vector2(-6, -1),
			Vector2(-12, -1), Vector2(-1, 4), Vector2(0, -8),
		],
		"special_slots": {
			3: {"kind": "forge", "damage_bonus": 0.18, "burn_bonus": 0.2},
			7: {"kind": "forge", "damage_bonus": 0.18, "burn_bonus": 0.2},
			4: {"kind": "rubble", "cost": 115},
		},
	},
	"wolkensteg": {
		"name": "Wolkensteg", "desc": "Schwebende Marmorterrassen hoch über dem leuchtenden Wolkenmeer.", "unlock_wave": 40,
		"act": 5, "stage": 1, "biome": "wolkensteg", "waves": 12, "boss": "",
		"mechanic": "Zwei Tore über dem Wolkenmeer. Himmelsrunen erhöhen die Reichweite über Abgründe.",
		"hazard": "", "map_pos": Vector2(0.87, 0.56),
		"waypoints": [Vector2(-14, -6), Vector2(-8, -6), Vector2(-4, 0), Vector2(3, 0), Vector2(7, -5), Vector2(13, -5)],
		"extra_paths": [
			[Vector2(-14, 6), Vector2(-8, 6), Vector2(-4, 0), Vector2(3, 0), Vector2(7, -5), Vector2(13, -5)],
		],
		"slots": [
			Vector2(-10, -4), Vector2(-10, 4), Vector2(-5, -5), Vector2(-5, 5),
			Vector2(-2, -2), Vector2(8, -2), Vector2(2, 2), Vector2(10, -7),
			Vector2(3, -4), Vector2(-2, 2),
		],
		"special_slots": {
			4: {"kind": "sky", "range_bonus": 0.22},
			6: {"kind": "sky", "range_bonus": 0.22},
			5: {"kind": "rubble", "cost": 120},
		},
	},
	"sternenwarte": {
		"name": "Sternenwarte", "desc": "Eine uralte steinerne Sternenuhr unter schimmernden Polarlichtern.", "unlock_wave": 44,
		"act": 5, "stage": 2, "biome": "sternenwarte", "waves": 13, "boss": "",
		"mechanic": "Jede Welle wandert die Sternenrune weiter und verleiht einem Bauplatz +35 % Kraft.",
		"hazard": "sternenrune", "map_pos": Vector2(0.91, 0.36),
		"waypoints": [Vector2(-14, 0), Vector2(-11, 0), Vector2(-9, -4), Vector2(-5, -6), Vector2(0, -7), Vector2(6, -6), Vector2(10, -3), Vector2(11, 1), Vector2(8, 5), Vector2(3, 7), Vector2(-3, 7), Vector2(-6, 4), Vector2(-6, 0), Vector2(-2, 0)],
		"slots": [
			Vector2(-8, -1), Vector2(-5, -3.5), Vector2(0, -5), Vector2(5, -4),
			Vector2(8, -1), Vector2(7, 3), Vector2(2.5, 5), Vector2(-3, 4),
			Vector2(-8, 2), Vector2(-11, 2), Vector2(6, 8),
		],
		"special_slots": {
			1: {"kind": "rune", "elements": ["licht", "sturm", "feuer"], "damage_bonus": 0.15},
			6: {"kind": "rubble", "cost": 125},
		},
	},
	"urquelle": {
		"name": "Thron der Urquelle", "desc": "Das heilige Amphitheater am Nebelherz: alle Pfade führen zur Urquelle.", "unlock_wave": 48,
		"act": 5, "stage": 3, "biome": "urquelle", "waves": 15, "boss": "nebelfuerst_erwacht",
		"mechanic": "Drei Nebelrisse öffnen sich nach und nach. Im Finale wartet der erwachte Nebelfürst.",
		"hazard": "urquelle_sturm", "map_pos": Vector2(0.95, 0.18),
		"waypoints": [Vector2(-14, -6), Vector2(-9, -6), Vector2(-5, 0), Vector2(0, 0)],
		"extra_paths": [
			[Vector2(-13, 7), Vector2(-6, 7), Vector2(0, 5), Vector2(0, 0)],
			[Vector2(14, -6), Vector2(9, -6), Vector2(5, 0), Vector2(0, 0)],
		],
		"slots": [
			Vector2(-2.5, 2.5), Vector2(-6, -5), Vector2(-8, -1), Vector2(-5.5, 2),
			Vector2(-8, 5), Vector2(-2.5, 8), Vector2(2.5, 5.5), Vector2(2.5, 2.5),
			Vector2(10, -4), Vector2(6, -5), Vector2(-2.5, -2.5), Vector2(2.5, -2.5),
		],
		"special_slots": {
			10: {"kind": "sky", "damage_bonus": 0.25, "range_bonus": 0.15},
			1: {"kind": "forge", "damage_bonus": 0.18, "burn_bonus": 0.2},
			7: {"kind": "rune", "elements": ["licht", "wasser", "wald"], "damage_bonus": 0.22},
		},
	},
}

var id: String = DEFAULT_ID
var display_name: String = ""
var description: String = ""
var act: int = 1
var stage: int = 1
var biome: String = "wiese"
var campaign_waves: int = 10
var boss_id: String = ""
var mechanic: String = ""
var hazard: String = ""
var _coverage: Dictionary = {}
var _lengths: Array[PackedFloat64Array] = []
var waypoints: PackedVector2Array:
	set(value):
		waypoints = value
		_lengths.clear()
		_coverage.clear()
var extra_paths: Array[PackedVector2Array] = []:
	set(value):
		extra_paths = value
		_lengths.clear()
		_coverage.clear()
var slots: PackedVector2Array:
	set(value):
		slots = value
		_coverage.clear()
var special_slots: Dictionary = {}
var bounds: Rect2 = Rect2(-14, -9, 28, 18)


func _init(p_id: String = DEFAULT_ID) -> void:
	id = p_id if MAPS.has(p_id) else DEFAULT_ID
	var def: Dictionary = MAPS[id]
	display_name = def["name"]
	description = def["desc"]
	act = int(def.get("act", 1))
	stage = int(def.get("stage", 1))
	biome = String(def.get("biome", "wiese"))
	campaign_waves = int(def.get("waves", WaveCatalog.CAMPAIGN_WAVES))
	boss_id = String(def.get("boss", ""))
	mechanic = String(def.get("mechanic", ""))
	hazard = String(def.get("hazard", ""))
	waypoints = _curve(PackedVector2Array(def["waypoints"]))
	extra_paths = []
	for raw: Array in def.get("extra_paths", []):
		extra_paths.append(_curve(PackedVector2Array(raw)))
	slots = PackedVector2Array(def["slots"])
	special_slots = (def.get("special_slots", {}) as Dictionary).duplicate(true)


const STEAM_CENTER := Vector2(0, 0)
const STEAM_RADIUS := 6.5
const SPORE_LIGHTS := [Vector2(-5, 1), Vector2(7, -2)]


func _curve(points: PackedVector2Array) -> PackedVector2Array:
	var line := PackedVector2Array([points[0]])
	for i in range(1, points.size() - 1):
		var mid := points[i]
		var incoming := points[i - 1] - mid
		var outgoing := points[i + 1] - mid
		var r := minf(1.15, minf(incoming.length(), outgoing.length()) * 0.4)
		# Gemeinsame Abschnitte verzweigen exakt am Knoten.
		if MAPS[id].has("extra_paths"):
			line.append(mid)
			continue
		var a := mid + incoming.normalized() * r
		var b := mid + outgoing.normalized() * r
		for j in 5:
			var t := j * 0.25
			line.append(a.lerp(mid, t).lerp(mid.lerp(b, t), t))
	line.append(points[-1])
	return line


func gate_count() -> int:
	var starts: Array[Vector2] = []
	for i in path_count():
		var start := path_points(i)[0]
		if not starts.has(start):
			starts.append(start)
	return starts.size()


static func ids() -> Array:
	return MAPS.keys()


static func is_unlocked(p_id: String, best_wave: int) -> bool:
	return MAPS.has(p_id) and best_wave >= int(MAPS[p_id]["unlock_wave"])


static func stage_code(p_id: String) -> String:
	if not MAPS.has(p_id):
		return "1-1"
	return "%d-%d" % [int(MAPS[p_id]["act"]), int(MAPS[p_id]["stage"])]


## Alle Wege: 0 ist der Hauptweg, 1..n die Zusatzpfade.
func path_count() -> int:
	return 1 + extra_paths.size()


func path_points(path_index: int = 0) -> PackedVector2Array:
	if path_index > 0 and path_index <= extra_paths.size():
		return extra_paths[path_index - 1]
	return waypoints


func _distances(path_index: int) -> PackedFloat64Array:
	while _lengths.size() <= path_index:
		var pts := path_points(_lengths.size())
		var lengths := PackedFloat64Array([0.0])
		for i in range(1, pts.size()):
			lengths.append(lengths[-1] + pts[i - 1].distance_to(pts[i]))
		_lengths.append(lengths)
	return _lengths[path_index]


func length(path_index: int = 0) -> float:
	return _distances(clampi(path_index, 0, path_count() - 1))[-1]


func position_at(distance: float, path_index: int = 0) -> Vector2:
	var index := clampi(path_index, 0, path_count() - 1)
	var pts := path_points(index)
	var lengths := _distances(index)
	if distance <= 0:
		return pts[0]
	if distance >= lengths[-1]:
		return pts[-1]
	var i := lengths.bsearch(distance)
	return pts[i - 1].lerp(pts[i], inverse_lerp(lengths[i - 1], lengths[i], distance))


## Besonderheit eines Bauplatzes oder {} wenn normal.
func slot_special(slot: int) -> Dictionary:
	return special_slots.get(slot, {}) as Dictionary


## Index des Bauplatzes unter dem Punkt, sonst -1. Etwas großzügiger für Finger.
func slot_at(point: Vector2, tolerance: float = 0.45) -> int:
	for i in slots.size():
		if slots[i].distance_to(point) <= SLOT_RADIUS + tolerance:
			return i
	return -1


## Erwartete Wegstrecke bei gleichmäßigem Verkehr. Gemeinsame Stücke zählen nur einmal.
func coverage(slot: int, reach: float, step: float = 0.25) -> float:
	var key := Vector3(slot, reach, step)
	if not _coverage.has(key):
		var total := 0.0
		for i in path_count():
			total += path_coverage(slot, reach, i, step)
		_coverage[key] = total / path_count()
	return float(_coverage[key])


func path_coverage(slot: int, reach: float, path_index: int, step: float = 0.25) -> float:
	var total := 0.0
	var at := 0.0
	var end := length(path_index)
	while at < end:
		if position_at(at, path_index).distance_to(slots[slot]) <= reach:
			total += step
		at += step
	return total
