class_name AbilityCatalog
extends RefCounted
## Fähigkeiten der Monsterlinien: Stufe 2 bekommt die erste, Stufe 3 die stärkere.
##
## "kind" bestimmt die Wirkung (siehe AbilityEffects):
##   wurzel: Fläche um das Ziel, hält fest.          glut: ein starker Treffer mit Brand.
##   heulen: alles in Reichweite brennt.             flut: alles in Reichweite wird zurückgespült.
##   beben: betäubt alles in Reichweite.             blitz: trifft die stärksten Gegner.
##   chor: trifft und betäubt alles in Reichweite.   segen: Monster in Reichweite werden schneller.
## Schadenswerte ("damage", "burn", "poison") sind Vielfache des Angriffsschadens,
## "burn"/"poison" je Sekunde. "cooldown" ist die Abklingzeit in Sekunden Kampf.

const ALL: Dictionary = {
	"wurzelgriff": {"name": "Wurzelgriff", "kind": "wurzel", "cooldown": 12.0, "radius": 1.6, "damage": 1.5, "stun": 1.6,
		"desc": "Wurzeln packen die Gegner rund um das Ziel und halten sie fest."},
	"dornenwald": {"name": "Dornenwald", "kind": "wurzel", "cooldown": 12.0, "radius": 2.6, "damage": 2.5, "stun": 2.2,
		"burn": 0.6, "burn_seconds": 4.0, "desc": "Ein Dornendickicht hält eine große Gruppe fest und zerkratzt sie."},
	"glutstoss": {"name": "Glutstoß", "kind": "glut", "cooldown": 9.0, "damage": 3.5, "burn": 0.6, "burn_seconds": 4.0,
		"desc": "Ein gewaltiger Treffer, der das Ziel in Brand setzt."},
	"sonnenheulen": {"name": "Sonnenheulen", "kind": "heulen", "cooldown": 12.0, "damage": 2.0, "burn": 0.8, "burn_seconds": 5.0,
		"desc": "Ein Heulen wie die Mittagssonne: Alles in Reichweite brennt."},
	"flutwelle": {"name": "Flutwelle", "kind": "flut", "cooldown": 11.0, "damage": 1.0, "push": 1.8,
		"desc": "Eine Welle spült die Gegner ein Stück den Weg zurück."},
	"springflut": {"name": "Springflut", "kind": "flut", "cooldown": 12.0, "damage": 2.0, "push": 3.0, "slow": 0.5,
		"slow_seconds": 3.0, "breaks_shield": true, "desc": "Die Springflut reißt Schilde fort, spült weit zurück und bremst."},
	"beben": {"name": "Beben", "kind": "beben", "cooldown": 13.0, "damage": 1.2, "stun": 1.2,
		"desc": "Der Boden bebt und betäubt alles in Reichweite."},
	"bergsturz": {"name": "Bergsturz", "kind": "beben", "cooldown": 14.0, "damage": 2.0, "stun": 1.8, "armor_break": 6.0,
		"desc": "Felsen prasseln herab, betäuben und zertrümmern jede Panzerung."},
	"blitzschlag": {"name": "Blitzschlag", "kind": "blitz", "cooldown": 10.0, "damage": 2.8, "targets": 4,
		"desc": "Blitze schlagen in die vier stärksten Gegner in Reichweite."},
	"donnerchor": {"name": "Donnerchor", "kind": "chor", "cooldown": 12.0, "damage": 2.5, "stun": 0.7,
		"desc": "Der Donner trifft und lähmt alles in Reichweite."},
	"pollenschauer": {"name": "Pollenschauer", "kind": "segen", "cooldown": 14.0, "haste": 0.4, "seconds": 4.0,
		"desc": "Leuchtende Pollen: Monster in der Nähe greifen schneller an."},
	"sternenbluete": {"name": "Sternenblüte", "kind": "segen", "cooldown": 18.0, "haste": 0.5, "seconds": 5.0,
		"mark": 0.3, "heal_lives": 1, "desc": "Sternenlicht beflügelt Verbündete, entblößt Gegner und heilt einmal je Welle die Quelle."},
}


## ID der Fähigkeit einer Linie in dieser Stufe, "" in Stufe 1 oder ohne Fähigkeit.
static func for_monster(id: String, stage: int) -> String:
	var list: Array = MonsterCatalog.ALL[id].get("abilities", [])
	if stage < 2 or list.is_empty():
		return ""
	return list[clampi(stage - 2, 0, list.size() - 1)]
