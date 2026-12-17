class_name FxStyle
extends RefCounted
## Farben und Flugverhalten je Element. Neue Monsterlinien mit bekanntem Element sehen
## sofort richtig aus, unbekannte Elemente bekommen einen Ersatz in ihrer Katalogfarbe.

var element: String
var core: Color
var light: Color
var dark: Color
var accent: Color
## Farbe der Schadenszahlen.
var number: Color
## Flugzeit in Sekunden bei einfachem Tempo.
var flight: float
## Höhe des Flugbogens in Metern.
var arc: float

static var _cache: Dictionary = {}

const TABLE: Dictionary = {
	"wald": ["6fc23f", "d9ff8a", "356b2c", "ffc4dc", "cdf77c", 0.24, 1.1],
	"feuer": ["ff6d1f", "ffd45e", "c22f16", "fff4c8", "ffb057", 0.14, 0.15],
	"wasser": ["2f9fe6", "c4f5ff", "1b62ae", "8ff0e0", "a2e7ff", 0.18, 0.5],
	"stein": ["a89cb8", "efe2c8", "6f6781", "b684ff", "f4e8d2", 0.30, 1.9],
	"sturm": ["ffd42a", "fffac6", "4a58d8", "9fd8ff", "ffe652", 0.0, 0.0],
	"licht": ["ff86cd", "fff0fa", "b9559f", "ffe488", "ffc4ea", 0.24, 0.35],
}


static func of(p_element: String, fallback: Color = Color("cfd8ff")) -> FxStyle:
	var key := p_element if TABLE.has(p_element) else "%s/%s" % [p_element, fallback.to_html(false)]
	if _cache.has(key):
		return _cache[key]
	var out := FxStyle.new()
	out.element = p_element
	if TABLE.has(p_element):
		var row: Array = TABLE[p_element]
		out.core = Color(row[0] as String)
		out.light = Color(row[1] as String)
		out.dark = Color(row[2] as String)
		out.accent = Color(row[3] as String)
		out.number = Color(row[4] as String)
		out.flight = row[5]
		out.arc = row[6]
	else:
		out.core = fallback
		out.light = fallback.lightened(0.6)
		out.dark = fallback.darkened(0.4)
		out.accent = fallback.lightened(0.35)
		out.number = fallback.lightened(0.55)
		out.flight = 0.18
		out.arc = 0.4
	_cache[key] = out
	return out


static func of_monster(m: MonsterUnit) -> FxStyle:
	var def: Dictionary = MonsterCatalog.ALL.get(m.id, {})
	var color: Color = m.stats.get("color", def.get("color", Color("cfd8ff")))
	var element := String(m.stats.get("element", def.get("element", "")))
	var base := of(element, color)
	if not FxHeroShots.INKS.has(m.id):
		return base
	var key := "hero:" + m.id
	if not _cache.has(key):
		var style := FxStyle.new()
		style.element = element
		style.flight = base.flight
		style.arc = base.arc
		style.number = base.number
		style.core = Color(FxHeroShots.INKS[m.id][0])
		style.accent = Color(FxHeroShots.INKS[m.id][1])
		style.light = style.core.lightened(0.73)
		style.dark = base.dark.lerp(style.core.darkened(0.51), 0.51)
		_cache[key] = style
	return _cache[key]
