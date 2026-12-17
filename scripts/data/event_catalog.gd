class_name EventCatalog
extends RefCounted
## Wochenereignisse. Jede Woche läuft eines, in der Reihenfolge von ALL und dann wieder von vorn.
## Die Kampfregel ("rule") benutzt die Schlüssel von BattleSim.set_rule. Spieltexte übersetzt die Anzeige mit tr().

## "count" sagt, was fürs Ziel zählt: "waves" (abgewehrte Wellen) oder "kills" (vertriebene Nebelwesen).
const ALL: Dictionary = {
	"eilnebel": {
		"name": "Eilnebel",
		"story": "Ein scharfer Wind treibt den Nebel durchs Tal.",
		"rule_text": "Nebelwesen sind 20 % schneller, dafür geben sie 40 % mehr Tau.",
		"rule": {"speed": 1.2, "tau": 1.4},
		"count": "waves", "targets": [25, 70, 150],
		"color": Color("8fd0d6"),
	},
	"mottenzug": {
		"name": "Mottenzug",
		"story": "Vom Berg kommen ganze Wolken von Nebelwesen.",
		"rule_text": "50 % mehr Nebelwesen, jedes mit 30 % weniger Leben und 25 % weniger Tau.",
		"rule": {"count": 1.5, "hp": 0.7, "tau": 0.75},
		"count": "kills", "targets": [250, 800, 1800],
		"color": Color("b79ad6"),
	},
	"borkenfrost": {
		"name": "Borkenfrost",
		"story": "Über Nacht hat der Frost den Nebel hart gemacht.",
		"rule_text": "Nebelwesen tragen +2 Panzerung, dafür laden Fähigkeiten 30 % schneller.",
		"rule": {"armor": 2.0, "cooldown": 0.7},
		"count": "waves", "targets": [25, 70, 150],
		"color": Color("9fb3e0"),
	},
	"quellfest": {
		"name": "Quellfest",
		"story": "Die Quelle sprudelt, und der Nebel drängt dichter heran.",
		"rule_text": "Du beginnst mit 160 Tau mehr, die Nebelwesen haben 20 % mehr Leben.",
		"rule": {"start_tau": 160, "hp": 1.2},
		"count": "waves", "targets": [25, 70, 150],
		"color": Color("9ff0e4"),
	},
}

## Belohnung je Zielstufe. "gold_per_wave" wächst mit der besten Welle mit.
const REWARDS: Array = [
	{"gold": 250, "gold_per_wave": 20, "crystals": 30, "xp": 40},
	{"gold": 500, "gold_per_wave": 40, "essence": 20, "crystals": 60, "xp": 60},
	{"gold": 1000, "gold_per_wave": 60, "essence": 40, "crystals": 150, "xp": 100},
]


## Das Ereignis der Woche mit dieser Nummer.
static func id_for_week(week: int) -> String:
	var ids: Array = ALL.keys()
	return ids[posmod(week, ids.size())]
