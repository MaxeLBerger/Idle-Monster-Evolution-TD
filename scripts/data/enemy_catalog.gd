class_name EnemyCatalog
extends RefCounted
## Nebelwesen. hp und shield sind die Werte in Welle 1, die Skalierung steht in WaveCatalog.
##
## weak/resist: Elemente aus ElementCatalog (+50 % / -40 % Schaden).
## Eigenheiten: shield (Schutzhülle, "shield_regen" Anteil je Sekunde nach kurzer Ruhe),
## heal (heilt Nachbarn), split (zerfällt), dash (Sprint), phases (Nebelfürst),
## tenacity (Anteil, um den Verlangsamung, Betäubung und Rückstoß schwächer wirken).

const TRAIT_NAMES: Dictionary = {
	"schnell": "Schnell", "gepanzert": "Gepanzert", "schild": "Schild", "heilt": "Heilt",
	"teilt": "Teilt sich", "sprint": "Sprintet", "boss": "Nebelfürst",
}

const ALL: Dictionary = {
	"nebling": {"name": "Nebling", "hp": 42.0, "speed": 1.3, "armor": 0.0, "tau": 8, "lives": 1, "size": 0.45, "color": Color("9fb3c8"),
		"weak": [], "resist": [], "traits": [], "desc": "Ein Fetzen Nebel mit Augen. Harmlos, aber selten allein."},
	"huscher": {"name": "Huschschatten", "hp": 26.0, "speed": 2.3, "armor": 0.0, "tau": 7, "lives": 1, "size": 0.35, "color": Color("6c6391"),
		"weak": ["wasser", "sturm"], "resist": [], "traits": ["schnell"], "desc": "Rennt, so schnell es kann."},
	"klotz": {"name": "Dunstklotz", "hp": 170.0, "speed": 0.75, "armor": 2.0, "tau": 22, "lives": 3, "size": 0.75, "color": Color("58667a"),
		"weak": ["wald"], "resist": ["wasser"], "traits": ["gepanzert"], "desc": "Träge und sehr zäh. Wurzeln dringen durch."},
	"motte": {"name": "Schattenmotte", "hp": 15.0, "speed": 1.8, "armor": 0.0, "tau": 3, "lives": 1, "size": 0.28, "color": Color("b79ad6"),
		"weak": ["feuer", "sturm"], "resist": ["stein"], "traits": ["schnell"], "desc": "Kommt in Schwärmen."},
	"panzer": {"name": "Borkenkriecher", "hp": 95.0, "speed": 1.0, "armor": 5.0, "tau": 15, "lives": 2, "size": 0.55, "color": Color("7b5f4c"),
		"weak": ["feuer"], "resist": ["wald"], "traits": ["gepanzert"], "desc": "Harte Borke, die nur Feuer schätzt."},
	"irrlicht": {"name": "Irrlicht", "hp": 40.0, "speed": 1.35, "armor": 0.0, "tau": 9, "lives": 1, "size": 0.32, "color": Color("8fd0d6"),
		"weak": ["wasser", "stein"], "resist": ["feuer"], "traits": ["sprint"],
		"dash": {"factor": 2.6, "every": 3.5, "seconds": 0.9}, "desc": "Zuckt immer wieder blitzschnell voran."},
	"schildwicht": {"name": "Schleierwächter", "hp": 55.0, "speed": 1.05, "armor": 0.0, "tau": 13, "lives": 1, "size": 0.5, "color": Color("7f8fc4"),
		"weak": ["sturm", "wasser"], "resist": ["licht"], "traits": ["schild"], "shield": 55.0, "shield_regen": 0.35,
		"desc": "Ein Schleier fängt Schaden ab und wächst nach, wenn man ihm Ruhe lässt."},
	"pflegerin": {"name": "Dunstweberin", "hp": 80.0, "speed": 0.95, "armor": 0.0, "tau": 18, "lives": 2, "size": 0.55, "color": Color("9c7fb8"),
		"weak": ["feuer", "licht"], "resist": ["wasser"], "traits": ["heilt"],
		"heal": {"amount": 10.0, "radius": 2.2, "every": 1.8}, "desc": "Webt die Wunden der Nachbarn zu. Zuerst ausschalten."},
	"blase": {"name": "Dunstblase", "hp": 90.0, "speed": 0.9, "armor": 0.0, "tau": 10, "lives": 2, "size": 0.65, "color": Color("8898b0"),
		"weak": ["stein", "wald"], "resist": ["sturm"], "traits": ["teilt"],
		"split": {"into": "fetzen", "count": 3}, "desc": "Zerplatzt in drei Fetzen."},
	"fetzen": {"name": "Nebelfetzen", "hp": 18.0, "speed": 1.6, "armor": 0.0, "tau": 2, "lives": 1, "size": 0.25, "color": Color("aab8cc"),
		"weak": ["wald"], "resist": [], "traits": [], "desc": "Der Rest einer Dunstblase."},
	"nebelfuerst": {"name": "Nebelfürst", "hp": 300.0, "speed": 0.52, "armor": 3.0, "tau": 150, "lives": 10, "size": 1.25, "color": Color("3d3557"),
		"weak": ["feuer", "licht"], "resist": ["sturm"], "traits": ["boss"], "tenacity": 0.65,
		"desc": "Herr des Nebels. Ruft Diener, wechselt seine Schwäche und haucht Monster benommen.",
		"phases": [
			{"at": 1.0, "weak": ["feuer", "licht"], "resist": ["sturm"], "speed": 1.0, "summon": {"id": "motte", "count": 3, "every": 9.0}},
			{"at": 0.66, "weak": ["wasser", "licht"], "resist": ["feuer"], "speed": 1.1, "shield": 0.12,
				"summon": {"id": "huscher", "count": 1, "every": 10.0}},
			{"at": 0.33, "weak": ["wald", "licht"], "resist": ["wasser"], "speed": 1.3,
				"summon": {"id": "nebling", "count": 1, "every": 8.0}, "breath": {"every": 9.0, "radius": 4.0, "seconds": 2.0}},
		]},
}
