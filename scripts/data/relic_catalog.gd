class_name RelicCatalog
extends RefCounted
## Quell-Relikte: in der Kampagne entdeckt, vor jedem Kampf kann eines ausgerüstet werden.

const ALL: Dictionary = {
	"muehlenstein": {
		"name": "Mühlenstein",
		"icon": "tau",
		"color": Color("6fae4a"),
		"act": 1,
		"desc": "Startet jeden Kampf mit +60 zusätzlichem Tau.",
		"effect": {"start_tau": 60},
	},
	"gischt_amulett": {
		"name": "Gischt-Amulett",
		"icon": "slow",
		"color": Color("4db6e2"),
		"act": 2,
		"desc": "Alle Verlangsamungen und Frost-Effekte halten 30 % länger.",
		"effect": {"slow_duration": 1.3},
	},
	"mondlinse": {
		"name": "Mondlinse",
		"icon": "shield",
		"color": Color("b79ad6"),
		"act": 3,
		"desc": "+30 % Schaden gegen gegnerische Schilde und enttarnt Sporenwesen.",
		"effect": {"shield_damage": 1.3, "reveal_spores": true},
	},
	"bernstein_siegel": {
		"name": "Bernstein-Siegel",
		"icon": "gold",
		"color": Color("ee9b35"),
		"act": 4,
		"desc": "Vorgezogene Wellen bringen +40 % mehr Bonus-Tau.",
		"effect": {"early_tau": 1.4},
	},
	"sturmfeder": {
		"name": "Sturmfeder",
		"icon": "range",
		"color": Color("6fcfe8"),
		"act": 4,
		"desc": "Alle Monster erhalten +10 % zusätzliche Reichweite.",
		"effect": {"range_bonus": 1.1},
	},
	"urquell_herz": {
		"name": "Urquell-Herz",
		"icon": "spring",
		"color": Color("9ff0e4"),
		"act": 5,
		"desc": "Heilt die Quelle nach jeder dritten Welle um 1 Leben.",
		"effect": {"heal_every_waves": 3},
	},
}


static func ids() -> Array:
	return ALL.keys()


static func effect(id: String) -> Dictionary:
	return ALL[id]["effect"] if ALL.has(id) else {}
