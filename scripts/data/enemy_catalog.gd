class_name EnemyCatalog
extends RefCounted
## Nebelwesen. hp ist der Wert in Welle 1, die Skalierung steht in WaveCatalog.

const ALL: Dictionary = {
	"nebling": {"name": "Nebling", "hp": 42.0, "speed": 1.3, "armor": 0.0, "tau": 8, "lives": 1, "size": 0.45, "color": Color("9fb3c8")},
	"huscher": {"name": "Huschschatten", "hp": 26.0, "speed": 2.3, "armor": 0.0, "tau": 7, "lives": 1, "size": 0.35, "color": Color("6c6391")},
	"klotz": {"name": "Dunstklotz", "hp": 170.0, "speed": 0.75, "armor": 2.0, "tau": 22, "lives": 3, "size": 0.75, "color": Color("58667a")},
	"motte": {"name": "Schattenmotte", "hp": 15.0, "speed": 1.8, "armor": 0.0, "tau": 3, "lives": 1, "size": 0.28, "color": Color("b79ad6")},
	"panzer": {"name": "Borkenkriecher", "hp": 95.0, "speed": 1.0, "armor": 6.0, "tau": 15, "lives": 2, "size": 0.55, "color": Color("7b5f4c")},
	"nebelfuerst": {"name": "Nebelfürst", "hp": 900.0, "speed": 0.6, "armor": 4.0, "tau": 150, "lives": 10, "size": 1.25, "color": Color("3d3557")},
}
