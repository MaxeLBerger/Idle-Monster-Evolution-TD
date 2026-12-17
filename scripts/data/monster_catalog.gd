class_name MonsterCatalog
extends RefCounted
## Inhalte der Monsterlinien. Werte gehören hierher, nicht in Figuren oder Oberfläche.

const MAX_STAGE := 3
const STAGE_DAMAGE: Array[float] = [1.0, 2.1, 4.4]
const STAGE_RANGE: Array[float] = [0.0, 0.3, 0.6]

## "abilities": Fähigkeit ab Stufe 2 und die stärkere auf Stufe 3, Werte in AbilityCatalog.
## Besondere Grundangriffe: splash (Fläche), slow (Bremse), chain (Kettenblitz), aura (Schadensbonus
## für Nachbarn), volley (Mehrfachschuss), burn (Nachbrennen), mark (Verwundbarkeit), sunder (Panzerbruch).
const ALL: Dictionary = {
	"moosling": {
		"stages": ["Moosling", "Mooswart", "Wurzelkoloss"], "element": "wald", "rarity": 0,
		"color": Color("6fae4a"), "cost": 70, "damage": 9.0, "range": 3.0, "interval": 1.1,
		"splash": 1.1, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Flächenschaden", "abilities": ["wurzelgriff", "dornenwald"],
	},
	"glutfunk": {
		"stages": ["Glutfunk", "Glutfuchs", "Sonnenwolf"], "element": "feuer", "rarity": 0,
		"color": Color("ee7a35"), "cost": 80, "damage": 17.0, "range": 3.4, "interval": 0.8,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Einzelziel", "abilities": ["glutstoss", "sonnenheulen"],
	},
	"troepfling": {
		"stages": ["Tröpfling", "Bachmolch", "Quellwächter"], "element": "wasser", "rarity": 0,
		"color": Color("4db6e2"), "cost": 75, "damage": 7.0, "range": 3.2, "interval": 0.9,
		"splash": 0.0, "slow": 0.4, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Verlangsamen", "abilities": ["flutwelle", "springflut"],
	},
	"wolkling": {
		"stages": ["Wolkling", "Böenhüpfer", "Himmelswidder"], "element": "sturm", "rarity": 0,
		"color": Color("6fcfe8"), "cost": 85, "damage": 11.0, "range": 3.3, "interval": 0.9,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 2, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Mehrfachschuss", "abilities": ["wirbelwind", "wolkenbruch"],
	},
	"kiesling": {
		"stages": ["Kiesling", "Felsbock", "Bergriese"], "element": "stein", "rarity": 1,
		"color": Color("9a93a8"), "cost": 120, "damage": 34.0, "range": 2.9, "interval": 1.9,
		"splash": 1.5, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Schwere Treffer", "abilities": ["beben", "bergsturz"],
	},
	"pilzling": {
		"stages": ["Pilzling", "Sporenwicht", "Myzelkönig"], "element": "wald", "rarity": 1,
		"color": Color("e25d52"), "cost": 110, "damage": 16.5, "range": 3.2, "interval": 1.15,
		"splash": 1.15, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.2, "sunder": 0.0,
		"role": "Sporenmal", "abilities": ["sporenwolke", "schlummerhain"],
	},
	"leuchtling": {
		"stages": ["Leuchtling", "Mondfalter", "Astralschwinge"], "element": "licht", "rarity": 1,
		"color": Color("f6c84c"), "cost": 115, "damage": 21.0, "range": 3.9, "interval": 1.0,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.25, "sunder": 0.0,
		"role": "Leuchtschütze", "abilities": ["mondstrahl", "sternenschauer"],
	},
	"zirpel": {
		"stages": ["Zirpel", "Donnerkäfer", "Gewitterhorn"], "element": "sturm", "rarity": 2,
		"color": Color("f2cf3b"), "cost": 140, "damage": 14.0, "range": 3.2, "interval": 1.0,
		"splash": 0.0, "slow": 0.0, "chain": 3, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Kettenblitz", "abilities": ["blitzschlag", "donnerchor"],
	},
	"perling": {
		"stages": ["Perling", "Korallenotter", "Gezeitenfürst"], "element": "wasser", "rarity": 2,
		"color": Color("32bfb0"), "cost": 135, "damage": 18.5, "range": 3.4, "interval": 1.1,
		"splash": 1.15, "slow": 0.32, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Gezeitenwoge", "abilities": ["quellstrudel", "gezeitenbruch"],
	},
	"kristalling": {
		"stages": ["Kristalling", "Edelpanzer", "Prismakoloss"], "element": "stein", "rarity": 2,
		"color": Color("8673e8"), "cost": 145, "damage": 32.0, "range": 3.4, "interval": 1.3,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 2.6,
		"role": "Panzerbrecher", "abilities": ["prismenstoss", "kristallgewitter"],
	},
	"pusteling": {
		"stages": ["Pusteling", "Lichtschirm", "Sternenblüte"], "element": "licht", "rarity": 3,
		"color": Color("f3a6d0"), "cost": 130, "damage": 6.0, "range": 3.6, "interval": 1.4,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.25,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Stärkt Nachbarn", "abilities": ["pollenschauer", "sternenbluete"],
	},
	"flammling": {
		"stages": ["Flammling", "Glutgefieder", "Sonnenphönix"], "element": "feuer", "rarity": 3,
		"color": Color("ff5646"), "cost": 150, "damage": 20.0, "range": 3.8, "interval": 0.95,
		"splash": 0.95, "slow": 0.0, "chain": 0, "aura": 0.14,
		"volley": 0, "burn": 0.35, "mark": 0.0, "sunder": 0.0,
		"role": "Phönixglut", "abilities": ["flammenschwinge", "phoenixglanz"],
	},
	"rankling": {
		"stages": ["Rankling", "Dornenläufer", "Waldgeweih"], "element": "wald", "rarity": 2,
		"color": Color("4aa35a"), "cost": 125, "damage": 15.0, "range": 3.3, "interval": 1.05,
		"splash": 1.25, "slow": 0.25, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.28, "mark": 0.0, "sunder": 0.0,
		"role": "Dornenfeld", "abilities": ["rankenfalle", "urwaldbann"],
	},
	"frostling": {
		"stages": ["Frostling", "Eispelz", "Gletscherbär"], "element": "wasser", "rarity": 1,
		"color": Color("7ed4f7"), "cost": 110, "damage": 16.0, "range": 3.2, "interval": 1.05,
		"splash": 0.0, "slow": 0.35, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0, "frost": 1,
		"role": "Tiefenfrost", "abilities": ["eishauch", "gletscherbruch"],
	},
	"glimmer": {
		"stages": ["Glimmer", "Mondkäuzchen", "Sterneneule"], "element": "licht", "rarity": 2,
		"color": Color("d8e6ff"), "cost": 135, "damage": 19.0, "range": 3.9, "interval": 1.05,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.12,
		"volley": 0, "burn": 0.0, "mark": 0.22, "sunder": 2.0, "anti_heal": true,
		"role": "Lichtbann", "abilities": ["mondblick", "sternenwacht"],
	},
	"bernling": {
		"stages": ["Bernling", "Harzpanzer", "Bernsteindrache"], "element": "stein", "rarity": 1,
		"color": Color("e09a38"), "cost": 115, "damage": 22.0, "range": 3.1, "interval": 1.25,
		"splash": 0.9, "slow": 0.3, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0, "amber": 0.2,
		"role": "Goldharz", "abilities": ["harzguss", "bernsteinschatz"],
	},
	"falkling": {
		"stages": ["Falkling", "Sturmschwinge", "Donnergreif"], "element": "sturm", "rarity": 3,
		"color": Color("54a8f2"), "cost": 155, "damage": 22.0, "range": 5.0, "interval": 0.95,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 2, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Weitblick", "abilities": ["sturzflug", "himmelszorn"],
	},
	"zunderling": {
		"stages": ["Zunderling", "Funkenbär", "Sonnendrache"], "element": "feuer", "rarity": 3,
		"color": Color("ff7f32"), "cost": 160, "damage": 24.0, "range": 3.7, "interval": 0.8,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.3, "mark": 0.0, "sunder": 1.5, "ramp": 0.2,
		"role": "Sonnenstrahl", "abilities": ["schmelzglut", "sonnenaufgang"],
	},
	"klettling": {
		"stages": ["Klettling", "Fächerküken", "Dornpfau"], "element": "wald", "rarity": 1,
		"color": Color("479c71"), "cost": 105, "damage": 14.0, "range": 3.35, "interval": 0.96,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Rankenjagd", "tactic": "60 % mehr Schaden gegen gebremste oder festgehaltene Ziele", "abilities": ["federkranz", "pfauenrad"],
	},
	"russling": {
		"stages": ["Rußling", "Ofensalamander", "Vulkanmolch"], "element": "feuer", "rarity": 1,
		"color": Color("d85131"), "cost": 110, "damage": 15.0, "range": 3.15, "interval": 0.88,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Glutkammer", "tactic": "jeder dritte Schuss explodiert in der Gruppe", "abilities": ["ofenstich", "kraterherz"],
	},
	"wogling": {
		"stages": ["Wogling", "Wolkenwal", "Gezeitenwal"], "element": "wasser", "rarity": 2,
		"color": Color("439fc7"), "cost": 130, "damage": 17.0, "range": 3.5, "interval": 1.12,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Gegenstrom", "tactic": "jeder vierte Treffer spült das Ziel zurück", "abilities": ["brandung", "tiefensog"],
	},
	"schuerfling": {
		"stages": ["Schürfling", "Tunnelgräber", "Erzdachs"], "element": "stein", "rarity": 1,
		"color": Color("a67565"), "cost": 115, "damage": 24.0, "range": 3.6, "interval": 1.35,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 2.0,
		"role": "Erzspalter", "tactic": "dreifacher Schildschaden, bricht Rüstung", "abilities": ["bruchkante", "grubenchor"],
	},
	"segling": {
		"stages": ["Segling", "Windrochen", "Sturmsegler"], "element": "sturm", "rarity": 2,
		"color": Color("5dcdd5"), "cost": 140, "damage": 21.0, "range": 4.75, "interval": 1.0,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Windschneise", "tactic": "trifft weitere Ziele in gerader Linie", "abilities": ["scherwind", "orkanflug"],
	},
	"taktling": {
		"stages": ["Taktling", "Glockenfee", "Zeitweberin"], "element": "licht", "rarity": 3,
		"color": Color("ba8aea"), "cost": 145, "damage": 13.5, "range": 3.45, "interval": 1.15,
		"splash": 0.0, "slow": 0.0, "chain": 0, "aura": 0.0,
		"volley": 0, "burn": 0.0, "mark": 0.0, "sunder": 0.0,
		"role": "Zeitsprung", "tactic": "jeder dritte Schuss verkürzt eine fremde Abklingzeit um 1 s", "abilities": ["glockenruf", "stundenkreis"],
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
