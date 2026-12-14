class_name MonsterCatalog
extends RefCounted
## Inhalte der Monsterlinien. Werte gehören hierher, nicht in Figuren oder Oberfläche.

const MAX_STAGE := 3
const STAGE_DAMAGE: Array[float] = [1.0, 2.1, 4.4]
const STAGE_RANGE: Array[float] = [0.0, 0.3, 0.6]

## "abilities": Fähigkeit ab Stufe 2 und die stärkere auf Stufe 3, Werte in AbilityCatalog.
const ALL: Dictionary = {
	"moosling": {
		"stages": ["Moosling", "Mooswart", "Wurzelkoloss"], "element": "wald", "rarity": 0,
		"color": Color("6fae4a"), "cost": 70, "damage": 9.0, "range": 3.0, "interval": 1.1,
		"splash": 1.1, "slow": 0.0, "chain": 0, "aura": 0.0,
		"role": "Flächenschaden", "abilities": ["wurzelgriff", "dornenwald"],
	},
	"glutfunk": {
		"stages": ["Glutfunk", "Glutfuchs", "Sonnenwolf"], "element": "feuer", "rarity": 0,
		"color": Color("ee7a35"), "cost": 80, "damage": 17.0, "range": 3.4, "interval": 0.8,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"role": "Einzelziel", "abilities": ["glutstoss", "sonnenheulen"],
	},
	"troepfling": {
		"stages": ["Tröpfling", "Bachmolch", "Quellwächter"], "element": "wasser", "rarity": 0,
		"color": Color("4db6e2"), "cost": 75, "damage": 7.0, "range": 3.2, "interval": 0.9,
		"splash": 0.0, "slow": 0.4, "chain": 0, "aura": 0.0,
		"role": "Verlangsamen", "abilities": ["flutwelle", "springflut"],
	},
	"kiesling": {
		"stages": ["Kiesling", "Felsbock", "Bergriese"], "element": "stein", "rarity": 1,
		"color": Color("9a93a8"), "cost": 120, "damage": 34.0, "range": 2.9, "interval": 1.9,
		"splash": 1.5, "slow": 0.0, "chain": 0, "aura": 0.0,
		"role": "Schwere Treffer", "abilities": ["beben", "bergsturz"],
	},
	"zirpel": {
		"stages": ["Zirpel", "Donnerkäfer", "Gewitterhorn"], "element": "sturm", "rarity": 2,
		"color": Color("f2cf3b"), "cost": 140, "damage": 14.0, "range": 3.2, "interval": 1.0,
		"splash": 0.0, "slow": 0.0, "chain": 3, "aura": 0.0,
		"role": "Kettenblitz", "abilities": ["blitzschlag", "donnerchor"],
	},
	"pusteling": {
		"stages": ["Pusteling", "Lichtschirm", "Sternenblüte"], "element": "licht", "rarity": 3,
		"color": Color("f3a6d0"), "cost": 130, "damage": 6.0, "range": 3.6, "interval": 1.4,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.25,
		"role": "Stärkt Nachbarn", "abilities": ["pollenschauer", "sternenbluete"],
	},
}


static func stage_name(id: String, stage: int) -> String:
	var stages: Array = ALL[id]["stages"]
	return stages[clampi(stage, 1, MAX_STAGE) - 1]


## Kampfwerte einer Linie in Stufe 1-3 und Level ab 1.
static func stats(id: String, stage: int, level: int) -> Dictionary:
	var out: Dictionary = (ALL[id] as Dictionary).duplicate()
	var s := clampi(stage, 1, MAX_STAGE) - 1
	out["damage"] = float(out["damage"]) * STAGE_DAMAGE[s] * (1.0 + 0.08 * (maxi(level, 1) - 1))
	out["range"] = float(out["range"]) + STAGE_RANGE[s]
	return out
