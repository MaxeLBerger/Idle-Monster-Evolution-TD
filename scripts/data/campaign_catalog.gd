class_name CampaignCatalog
extends RefCounted
## Die 5-Akte-Kampagne des Quelltals: Akte, Meilenstein-Truhen, 4 NPCs, Wellensets und Mondlicht-Prüfungen.

const MAX_STARS_PER_MAP := 3
const STAR_TWO_LIVES := 12
const STAR_THREE_LIVES := 20
## Dauerhafter Idle-Truhen-Bonus je Kampagnen-Stern (+2 % pro Stern).
const IDLE_BONUS_PER_STAR := 0.02

const ACTS: Array[Dictionary] = [
	{
		"id": 1, "name": "Das Erwachende Tal", "subtitle": "Vom Heimatdorf bis zum sonnigen Bergrücken",
		"color": Color("6fae4a"), "maps": ["quellwiese", "muehlenbach", "sonnenhang"],
		"boss": "nebelhirsch", "reward_monster": "rankling", "relic": "muehlenstein",
		"diary": "Alva: Der kühle Nebel drang erstmals bis an unsere Wiesen vor. Doch mit den jungen Hütern konnten wir den Nebelhirsch am Sonnenhang besänftigen.",
		"chests": [
			{"stars": 3, "gold": 400, "essence": 15, "crystals": 50, "shards": 4},
			{"stars": 6, "gold": 900, "essence": 35, "crystals": 100, "shards": 8},
			{"stars": 9, "gold": 1800, "essence": 60, "crystals": 200, "relic": "muehlenstein"},
		],
	},
	{
		"id": 2, "name": "Die Donnernden Klammen", "subtitle": "Felswände, Basaltbrücken und dampfende Geysire",
		"color": Color("4db6e2"), "maps": ["wasserfallklamm", "basaltbruecke", "geysirbecken"],
		"boss": "gischtkoloss", "reward_monster": "frostling", "relic": "gischt_amulett",
		"diary": "Bram: Die alten Brücken haben gehalten! Mit klug geräumtem Geröll und dem Takt der Geysire fiel sogar der Gischtkoloss in seine Quellen zurück.",
		"chests": [
			{"stars": 3, "gold": 1200, "essence": 30, "crystals": 75, "shards": 6},
			{"stars": 6, "gold": 2400, "essence": 60, "crystals": 125, "shards": 10},
			{"stars": 9, "gold": 4500, "essence": 100, "crystals": 250, "relic": "gischt_amulett"},
		],
	},
	{
		"id": 3, "name": "Der Verwunschene Mondhain", "subtitle": "Mondlicht, Glühpilz-Grotten und der Spiegelteich",
		"color": Color("7d86e8"), "maps": ["mondhain", "gluehpilzgrotte", "spiegelteich"],
		"boss": "schleierkoenigin", "reward_monster": "glimmer", "relic": "mondlinse",
		"diary": "Nira: Im Licht der Sterne zeigte der Nebel sein wahres Gesicht. Die Schleierkönigin wollte das Tal in Schlaf weben, doch unser Licht durchbrach ihren Bann.",
		"chests": [
			{"stars": 3, "gold": 2500, "essence": 50, "crystals": 100, "shards": 8},
			{"stars": 6, "gold": 5000, "essence": 90, "crystals": 150, "shards": 12},
			{"stars": 9, "gold": 9000, "essence": 150, "crystals": 300, "relic": "mondlinse"},
		],
	},
	{
		"id": 4, "name": "Herbsthöhen und Glutöfen", "subtitle": "Bernsteinwälder, Windgrate und der Schmiedekrater",
		"color": Color("ee8a35"), "maps": ["bernsteinhain", "windgrat", "glutkessel"],
		"boss": "aschefuerst", "reward_monster": "bernling", "relic": "bernstein_siegel",
		"diary": "Alva: Hoch über den goldenen Wäldern tobte der Herbststurm. Selbst im glühenden Kessel bewahrten unsere Monster Ruhe und brachen die Rüstung des Aschefürsten.",
		"chests": [
			{"stars": 3, "gold": 5000, "essence": 80, "crystals": 125, "shards": 10},
			{"stars": 6, "gold": 10000, "essence": 140, "crystals": 200, "relic": "bernstein_siegel"},
			{"stars": 9, "gold": 18000, "essence": 220, "crystals": 350, "relic": "sturmfeder", "monster": "falkling"},
		],
	},
	{
		"id": 5, "name": "Über dem Wolkenmeer", "subtitle": "Wolkenstege, Sternenwarte und der Thron der Urquelle",
		"color": Color("f6c84c"), "maps": ["wolkensteg", "sternenwarte", "urquelle"],
		"boss": "nebelfuerst_erwacht", "reward_monster": "zunderling", "relic": "urquell_herz",
		"diary": "Vael: Als der Uralte Nebelfürst im Morgengrauen zur Ruhe fand, riss die Wolkendecke auf. Die Urquelle fließt wieder klar und nährt das gesamte Tal.",
		"chests": [
			{"stars": 3, "gold": 9000, "essence": 120, "crystals": 150, "shards": 12},
			{"stars": 6, "gold": 18000, "essence": 200, "crystals": 250, "shards": 18},
			{"stars": 9, "gold": 32000, "essence": 320, "crystals": 500, "relic": "urquell_herz"},
		],
	},
]

const NPCS: Dictionary = {
	"alva": {"name": "Alva", "title": "Quellhüterin", "color": Color("6fae4a"), "icon": "spring"},
	"bram": {"name": "Bram", "title": "Brückenbauer", "color": Color("c98b4a"), "icon": "shield"},
	"nira": {"name": "Nira", "title": "Sternenseherin", "color": Color("8d8fd6"), "icon": "star"},
	"vael": {"name": "Vael", "title": "Nebelbote", "color": Color("9fb3c8"), "icon": "skull_mist"},
}

## Kurzer NPC-Tipp, empfohlene Elemente, Erstabschluss-Belohnung und Mondlicht-Prüfung je Karte.
const STAGES: Dictionary = {
	"quellwiese": {
		"npc": "alva", "tip": "Willkommen daheim! Nutze die langen Kehren für Flächenschaden und bremse schnelle Nebelwesen ab.",
		"elements": ["wald", "feuer", "wasser"],
		"first_clear": {"gold": 250, "essence": 12, "crystals": 50},
		"moonlight": {"name": "Enger Gürtel", "desc": "Gegner haben +30 % Leben, dafür starten alle Monster mit 20 % schnelleren Fähigkeiten.", "rule": {"hp": 1.3, "cooldown": 0.8}},
	},
	"muehlenbach": {
		"npc": "alva", "tip": "Auf der Bachinsel überblickt ein einzelnes Monster beide Ufer. Ein idealer Platz für Moosling!",
		"elements": ["wald", "wasser", "sturm"],
		"first_clear": {"gold": 350, "essence": 18, "crystals": 60},
		"moonlight": {"name": "Mühlenflut", "desc": "40 % mehr Gegner, 25 % schnelleres Tempo, +30 % Tau.", "rule": {"count": 1.4, "speed": 1.25, "tau": 1.3}},
	},
	"sonnenhang": {
		"npc": "vael", "tip": "Der Nebelhirsch ruft Motten und heilt sich im Lauf. Brenn ihn auf den Sonnenrunen nieder!",
		"elements": ["feuer", "sturm", "licht"],
		"first_clear": {"gold": 600, "essence": 30, "crystals": 100, "monster": "rankling"},
		"moonlight": {"name": "Sonnenbrand", "desc": "Gegner haben +45 % Leben und +2 Panzerung.", "rule": {"hp": 1.45, "armor": 2.0}},
	},
	"wasserfallklamm": {
		"npc": "bram", "tip": "Räume das Geröll mit Tau frei, dann feuern deine Monster über zwei enge Kehren zugleich!",
		"elements": ["feuer", "sturm", "wasser"],
		"first_clear": {"gold": 750, "essence": 28, "crystals": 80},
		"moonlight": {"name": "Klammsturz", "desc": "Gegner sprinten 25 % schneller durch die Klamm.", "rule": {"speed": 1.25, "hp": 1.25}},
	},
	"basaltbruecke": {
		"npc": "bram", "tip": "Zwei Nebeltore! Halte die Mitte an der Basaltbrücke dicht, dort laufen beide Pfade zusammen.",
		"elements": ["stein", "wald", "sturm"],
		"first_clear": {"gold": 950, "essence": 35, "crystals": 90},
		"moonlight": {"name": "Zweifronten-Sturm", "desc": "50 % mehr Nebelwesen von beiden Toren.", "rule": {"count": 1.5, "hp": 1.15}},
	},
	"geysirbecken": {
		"npc": "vael", "tip": "Der Gischtkoloss trägt harten Fels und zerbricht im Fall in zwei schnelle Kerne. Bleib wachsam!",
		"elements": ["wald", "sturm", "stein"],
		"first_clear": {"gold": 1400, "essence": 50, "crystals": 140, "monster": "frostling"},
		"moonlight": {"name": "Siedehitze", "desc": "Alle Gegner tragen +4 Panzerung und +35 % Leben.", "rule": {"hp": 1.35, "armor": 4.0}},
	},
	"mondhain": {
		"npc": "nira", "tip": "Im Mondhain wächst der Schutz der Schleier. Achte auf den Mondphasen-Segen rund um die Quelle.",
		"elements": ["licht", "sturm", "feuer"],
		"first_clear": {"gold": 1600, "essence": 55, "crystals": 110},
		"moonlight": {"name": "Vollmond-Schleier", "desc": "Alle Gegner tragen einen zusätzlichen Schleier (+25 % Schild).", "rule": {"hp": 1.3, "shield": 0.25}},
	},
	"gluehpilzgrotte": {
		"npc": "nira", "tip": "Sporenflüsterer ducken sich im Pilzlicht. Licht-Monster und Markierungen legen sie sofort bloß.",
		"elements": ["licht", "feuer", "wald"],
		"first_clear": {"gold": 1900, "essence": 65, "crystals": 120},
		"moonlight": {"name": "Sporenrausch", "desc": "Gegner regenerieren Leben und kommen in größerer Zahl.", "rule": {"count": 1.35, "hp": 1.25, "regen": 0.02}},
	},
	"spiegelteich": {
		"npc": "vael", "tip": "Die Schleierkönigin webt Schilde für ihr ganzes Gefolge. Breche ihre Deckung mit Licht und Kristallen!",
		"elements": ["licht", "stein", "sturm"],
		"first_clear": {"gold": 2600, "essence": 90, "crystals": 180, "monster": "glimmer"},
		"moonlight": {"name": "Spiegelschild", "desc": "+40 % Leben und +30 % Schild auf allen Wellen.", "rule": {"hp": 1.4, "shield": 0.3}},
	},
	"bernsteinhain": {
		"npc": "alva", "tip": "Die goldenen Bernstein-Sockel füllen deine Taukammer rasch. Baue dort früh starke Kämpfer auf!",
		"elements": ["feuer", "stein", "wald"],
		"first_clear": {"gold": 3000, "essence": 95, "crystals": 140},
		"moonlight": {"name": "Goldrausch", "desc": "Gegner sind zäh (+50 % Leben) und schnell (+15 %), geben aber +50 % Tau.", "rule": {"hp": 1.5, "speed": 1.15, "tau": 1.5}},
	},
	"windgrat": {
		"npc": "bram", "tip": "Schnelle Sturmwirbel nehmen den kurzen Grat! Decke oben das Tempo ab und unten die schweren Brocken.",
		"elements": ["sturm", "stein", "wasser"],
		"first_clear": {"gold": 3600, "essence": 110, "crystals": 160},
		"moonlight": {"name": "Orkanböe", "desc": "30 % höheres Tempo und +30 % Leben auf dem Grat.", "rule": {"speed": 1.3, "hp": 1.3}},
	},
	"glutkessel": {
		"npc": "vael", "tip": "Der Aschefürst wechselt zwischen Eisnebel und Glutpanzer. Ein vielseitiges Team bezwingt ihn.",
		"elements": ["wasser", "feuer", "stein"],
		"first_clear": {"gold": 4800, "essence": 140, "crystals": 220, "monster": "bernling"},
		"moonlight": {"name": "Schmiedefeuer", "desc": "+50 % Leben, +5 Panzerung, Fähigkeiten 20 % schneller.", "rule": {"hp": 1.5, "armor": 5.0, "cooldown": 0.8}},
	},
	"wolkensteg": {
		"npc": "nira", "tip": "Hoch über dem Wolkenmeer zählen weite Reichweiten. Himmelsrunen verwandeln jeden Schützen in einen Turm.",
		"elements": ["sturm", "licht", "feuer"],
		"first_clear": {"gold": 5500, "essence": 150, "crystals": 180},
		"moonlight": {"name": "Wolkenbruch", "desc": "Beide Tore senden +45 % mehr Gegner mit +35 % Leben.", "rule": {"count": 1.45, "hp": 1.35}},
	},
	"sternenwarte": {
		"npc": "nira", "tip": "Die Sternenrune wandert nach jeder Welle weiter. Verteile dein Team klug rund um das Astrolabium!",
		"elements": ["licht", "sturm", "stein"],
		"first_clear": {"gold": 6800, "essence": 180, "crystals": 220},
		"moonlight": {"name": "Sternensturm", "desc": "+55 % Leben, +20 % Schild, +15 % Tempo.", "rule": {"hp": 1.55, "shield": 0.2, "speed": 1.15}},
	},
	"urquelle": {
		"npc": "vael", "tip": "Die Urquelle ruft nach Erlösung. Halte alle drei Risse stand und wecke das Morgenlicht im Nebelfürsten!",
		"elements": ["feuer", "wasser", "wald", "licht", "sturm", "stein"],
		"first_clear": {"gold": 10000, "essence": 260, "crystals": 400, "monster": "zunderling"},
		"moonlight": {"name": "Herz des Nebels", "desc": "Ultimative Prüfung: +70 % Leben, +5 Panzerung und +25 % Schild.", "rule": {"hp": 1.7, "armor": 5.0, "shield": 0.25}},
	},
}

## Themen-Wellensets je Karte (für alle Karten außer dem Standard-Set auf Quellwiese).
## Jeder Eintrag: [Gegner-ID, Anzahl, Abstand s, Start s] (optional 5. Wert: Pfad-Index).
const MAP_WAVES: Dictionary = {
	"muehlenbach": [
		[["nebling", 8, 0.9, 0.0]],
		[["nebling", 8, 0.8, 0.0], ["huscher", 4, 0.7, 3.0]],
		[["motte", 16, 0.3, 0.0], ["schnecke", 2, 2.5, 4.0]],
		[["nebling", 10, 0.7, 0.0], ["klotz", 2, 3.0, 3.0]],
		[["huscher", 9, 0.55, 0.0], ["schnecke", 3, 2.2, 2.5]],
		[["panzer", 4, 1.5, 0.0], ["motte", 15, 0.3, 3.5]],
		[["irrlicht", 7, 0.8, 0.0], ["klotz", 3, 2.6, 3.0]],
		[["schnecke", 4, 2.0, 0.0], ["huscher", 10, 0.45, 2.0], ["panzer", 3, 1.6, 6.0]],
		[["klotz", 4, 2.2, 0.0], ["irrlicht", 8, 0.7, 3.0], ["blase", 2, 2.4, 7.0]],
	],
	"sonnenhang": [
		[["nebling", 9, 0.85, 0.0]],
		[["motte", 18, 0.28, 0.0]],
		[["huscher", 8, 0.55, 0.0], ["schnecke", 3, 2.2, 3.0]],
		[["panzer", 5, 1.4, 0.0], ["nebling", 10, 0.65, 3.0]],
		[["klotz", 3, 2.6, 0.0], ["motte", 20, 0.25, 3.5]],
		[["irrlicht", 8, 0.75, 0.0], ["schildwicht", 3, 1.8, 3.0]],
		[["panzer", 5, 1.3, 0.0], ["pflegerin", 2, 3.0, 2.5]],
		[["blase", 3, 2.2, 0.0], ["huscher", 10, 0.45, 3.0]],
		[["klotz", 4, 2.2, 0.0], ["schildwicht", 4, 1.5, 3.0], ["pflegerin", 2, 2.8, 6.0]],
		[["motte", 14, 0.3, 0.0], ["nebelhirsch", 1, 1.0, 5.0]],
	],
	"wasserfallklamm": [
		[["nebling", 9, 0.8, 0.0], ["gischtgeist", 4, 1.1, 3.0]],
		[["huscher", 9, 0.55, 0.0], ["gischtgeist", 5, 1.0, 3.0]],
		[["panzer", 5, 1.3, 0.0], ["motte", 16, 0.3, 3.0]],
		[["gischtgeist", 8, 0.8, 0.0], ["schnecke", 3, 2.2, 3.0]],
		[["klotz", 3, 2.4, 0.0], ["irrlicht", 7, 0.8, 3.0]],
		[["schildwicht", 4, 1.4, 0.0], ["gischtgeist", 7, 0.8, 3.5]],
		[["panzer", 6, 1.2, 0.0], ["pflegerin", 2, 2.8, 2.5]],
		[["blase", 4, 2.0, 0.0], ["huscher", 10, 0.45, 3.0]],
		[["klotz", 4, 2.0, 0.0], ["gischtgeist", 10, 0.65, 2.0], ["schildwicht", 4, 1.4, 6.0]],
		[["gischtgeist", 8, 0.7, 0.0], ["nebelfuerst", 1, 1.0, 6.0]],
	],
	"basaltbruecke": [
		[["nebling", 6, 0.8, 0.0, 0], ["nebling", 6, 0.8, 1.0, 1]],
		[["huscher", 6, 0.6, 0.0, 0], ["gischtgeist", 5, 0.9, 1.5, 1]],
		[["panzer", 4, 1.4, 0.0, 0], ["motte", 16, 0.3, 1.0, 1]],
		[["schnecke", 3, 2.2, 0.0, 0], ["huscher", 8, 0.5, 1.5, 1]],
		[["klotz", 3, 2.5, 0.0, 0], ["gischtgeist", 7, 0.8, 1.0, 1]],
		[["schildwicht", 4, 1.5, 0.0, 0], ["irrlicht", 6, 0.8, 1.5, 1]],
		[["panzer", 5, 1.3, 0.0, 0], ["pflegerin", 2, 2.8, 2.0, 1], ["klotz", 2, 2.5, 4.0, 1]],
		[["blase", 3, 2.0, 0.0, 0], ["blase", 3, 2.0, 1.5, 1]],
		[["gischtgeist", 8, 0.7, 0.0, 0], ["schildwicht", 5, 1.3, 1.0, 1], ["panzer", 4, 1.4, 5.0, 0]],
		[["klotz", 3, 2.0, 0.0, 0], ["klotz", 3, 2.0, 1.0, 1], ["gischtgeist", 10, 0.6, 4.0, 0]],
	],
	"geysirbecken": [
		[["gischtgeist", 6, 0.9, 0.0], ["nebling", 8, 0.7, 2.0]],
		[["schnecke", 3, 2.2, 0.0], ["huscher", 8, 0.55, 2.0]],
		[["panzer", 5, 1.3, 0.0], ["gischtgeist", 6, 0.85, 3.0]],
		[["motte", 22, 0.25, 0.0], ["irrlicht", 6, 0.8, 3.0]],
		[["klotz", 4, 2.3, 0.0], ["pflegerin", 2, 2.6, 3.0]],
		[["schildwicht", 5, 1.4, 0.0], ["gischtgeist", 8, 0.75, 2.5]],
		[["blase", 4, 2.0, 0.0], ["panzer", 4, 1.4, 3.5]],
		[["irrlicht", 10, 0.6, 0.0], ["schnecke", 4, 1.9, 2.0]],
		[["klotz", 4, 2.0, 0.0], ["pflegerin", 3, 2.4, 2.0], ["schildwicht", 4, 1.5, 5.0]],
		[["gischtgeist", 12, 0.55, 0.0], ["blase", 4, 1.8, 3.0]],
		[["panzer", 6, 1.2, 0.0], ["klotz", 4, 2.0, 3.0], ["pflegerin", 3, 2.4, 5.0]],
		[["gischtgeist", 8, 0.7, 0.0], ["gischtkoloss", 1, 1.0, 5.5]],
	],
	"mondhain": [
		[["nebling", 8, 0.8, 0.0], ["sporenfluesterer", 4, 1.1, 3.0]],
		[["motte", 18, 0.28, 0.0], ["laternenraeuber", 2, 2.5, 4.0]],
		[["schildwicht", 4, 1.4, 0.0], ["sporenfluesterer", 5, 1.0, 2.5]],
		[["huscher", 10, 0.5, 0.0], ["irrlicht", 6, 0.8, 3.0]],
		[["pflegerin", 3, 2.4, 0.0], ["klotz", 3, 2.4, 2.0]],
		[["sporenfluesterer", 8, 0.8, 0.0], ["laternenraeuber", 3, 2.2, 3.0]],
		[["blase", 4, 2.0, 0.0], ["schildwicht", 5, 1.3, 3.0]],
		[["panzer", 6, 1.2, 0.0], ["pflegerin", 3, 2.2, 2.5]],
		[["sporenfluesterer", 10, 0.65, 0.0], ["schildwicht", 5, 1.3, 2.5], ["laternenraeuber", 3, 2.0, 6.0]],
		[["sporenfluesterer", 6, 0.8, 0.0], ["nebelfuerst", 1, 1.0, 6.0]],
	],
	"gluehpilzgrotte": [
		[["sporenfluesterer", 6, 1.0, 0.0], ["nebling", 8, 0.7, 2.0]],
		[["motte", 20, 0.25, 0.0], ["sporenfluesterer", 5, 0.9, 3.0]],
		[["blase", 4, 2.0, 0.0], ["laternenraeuber", 3, 2.2, 3.0]],
		[["schildwicht", 5, 1.3, 0.0], ["pflegerin", 3, 2.4, 2.0]],
		[["sporenfluesterer", 9, 0.75, 0.0], ["irrlicht", 8, 0.7, 2.5]],
		[["klotz", 4, 2.1, 0.0], ["pflegerin", 3, 2.2, 2.0]],
		[["laternenraeuber", 4, 1.8, 0.0], ["huscher", 12, 0.45, 2.5]],
		[["panzer", 6, 1.2, 0.0], ["sporenfluesterer", 8, 0.75, 2.5]],
		[["blase", 5, 1.8, 0.0], ["schildwicht", 6, 1.2, 3.0]],
		[["sporenfluesterer", 12, 0.6, 0.0], ["pflegerin", 4, 2.0, 2.5], ["laternenraeuber", 4, 1.8, 6.0]],
		[["klotz", 5, 1.9, 0.0], ["schildwicht", 6, 1.2, 2.5], ["sporenfluesterer", 10, 0.6, 5.5]],
	],
	"spiegelteich": [
		[["sporenfluesterer", 5, 0.9, 0.0, 0], ["nebling", 8, 0.7, 1.0, 1]],
		[["schildwicht", 4, 1.4, 0.0, 0], ["laternenraeuber", 3, 2.0, 1.5, 1]],
		[["motte", 18, 0.25, 0.0, 0], ["sporenfluesterer", 6, 0.85, 1.0, 1]],
		[["pflegerin", 3, 2.4, 0.0, 0], ["klotz", 3, 2.2, 1.0, 1]],
		[["gischtgeist", 7, 0.8, 0.0, 0], ["irrlicht", 7, 0.75, 1.5, 1]],
		[["blase", 4, 1.9, 0.0, 0], ["schildwicht", 5, 1.3, 1.0, 1]],
		[["laternenraeuber", 4, 1.8, 0.0, 0], ["sporenfluesterer", 8, 0.7, 1.0, 1]],
		[["panzer", 5, 1.2, 0.0, 0], ["pflegerin", 3, 2.2, 1.5, 1], ["klotz", 3, 2.1, 4.0, 0]],
		[["schildwicht", 6, 1.2, 0.0, 0], ["schildwicht", 5, 1.2, 1.5, 1]],
		[["sporenfluesterer", 10, 0.6, 0.0, 0], ["laternenraeuber", 4, 1.7, 1.0, 1], ["pflegerin", 3, 2.1, 4.0, 1]],
		[["klotz", 4, 2.0, 0.0, 0], ["blase", 5, 1.7, 1.5, 1], ["schildwicht", 6, 1.1, 4.5, 0]],
		[["schildwicht", 5, 1.3, 0.0, 1], ["schleierkoenigin", 1, 1.0, 4.5, 0]],
	],
	"bernsteinhain": [
		[["nebling", 10, 0.7, 0.0], ["schnecke", 3, 2.0, 2.5]],
		[["panzer", 6, 1.2, 0.0], ["laternenraeuber", 3, 2.0, 3.0]],
		[["sturmwirbel", 5, 1.1, 0.0], ["huscher", 10, 0.5, 2.5]],
		[["klotz", 4, 2.1, 0.0], ["pflegerin", 3, 2.2, 2.5]],
		[["sturmwirbel", 7, 0.9, 0.0], ["motte", 24, 0.22, 2.0]],
		[["schildwicht", 6, 1.2, 0.0], ["panzer", 5, 1.2, 3.0]],
		[["laternenraeuber", 5, 1.6, 0.0], ["irrlicht", 9, 0.65, 2.5]],
		[["blase", 5, 1.8, 0.0], ["sturmwirbel", 7, 0.85, 3.0]],
		[["klotz", 5, 1.9, 0.0], ["panzer", 6, 1.1, 2.5], ["pflegerin", 3, 2.2, 5.0]],
		[["sturmwirbel", 10, 0.7, 0.0], ["schildwicht", 6, 1.1, 3.0]],
		[["klotz", 5, 1.8, 0.0], ["sturmwirbel", 10, 0.65, 2.5], ["laternenraeuber", 5, 1.6, 6.0]],
	],
	"windgrat": [
		[["huscher", 8, 0.55, 0.0, 1], ["nebling", 10, 0.7, 0.5, 0]],
		[["sturmwirbel", 5, 1.1, 0.0, 1], ["panzer", 5, 1.3, 1.0, 0]],
		[["irrlicht", 8, 0.7, 0.0, 1], ["klotz", 4, 2.2, 1.0, 0]],
		[["laternenraeuber", 4, 1.8, 0.0, 1], ["schildwicht", 5, 1.3, 1.0, 0]],
		[["sturmwirbel", 8, 0.85, 0.0, 1], ["blase", 4, 1.9, 1.0, 0]],
		[["motte", 22, 0.25, 0.0, 1], ["pflegerin", 3, 2.2, 1.5, 0], ["klotz", 4, 2.0, 3.0, 0]],
		[["sturmwirbel", 9, 0.75, 0.0, 1], ["panzer", 7, 1.1, 1.0, 0]],
		[["gischtgeist", 9, 0.7, 0.0, 1], ["sporenfluesterer", 8, 0.75, 1.5, 0]],
		[["laternenraeuber", 5, 1.5, 0.0, 1], ["klotz", 5, 1.9, 1.0, 0], ["schildwicht", 5, 1.2, 4.0, 0]],
		[["sturmwirbel", 12, 0.6, 0.0, 1], ["blase", 5, 1.7, 1.5, 0]],
		[["irrlicht", 12, 0.5, 0.0, 1], ["panzer", 7, 1.1, 1.0, 0], ["pflegerin", 4, 2.0, 3.5, 0]],
		[["sturmwirbel", 10, 0.6, 0.0, 1], ["klotz", 6, 1.7, 1.0, 0], ["laternenraeuber", 5, 1.5, 4.5, 1]],
	],
	"glutkessel": [
		[["panzer", 6, 1.2, 0.0], ["nebling", 10, 0.65, 2.0]],
		[["sturmwirbel", 7, 0.9, 0.0], ["schnecke", 4, 1.9, 2.5]],
		[["klotz", 5, 2.0, 0.0], ["irrlicht", 8, 0.7, 2.5]],
		[["schildwicht", 6, 1.2, 0.0], ["pflegerin", 3, 2.2, 2.0]],
		[["panzer", 8, 1.1, 0.0], ["laternenraeuber", 4, 1.7, 3.0]],
		[["blase", 5, 1.8, 0.0], ["sturmwirbel", 8, 0.8, 2.5]],
		[["sporenfluesterer", 9, 0.7, 0.0], ["klotz", 5, 1.9, 2.5]],
		[["gischtgeist", 10, 0.65, 0.0], ["schildwicht", 6, 1.1, 2.5]],
		[["panzer", 8, 1.0, 0.0], ["pflegerin", 4, 2.0, 2.0], ["sturmwirbel", 8, 0.75, 5.0]],
		[["klotz", 6, 1.7, 0.0], ["laternenraeuber", 5, 1.5, 2.5], ["blase", 5, 1.7, 5.0]],
		[["sturmwirbel", 12, 0.6, 0.0], ["schildwicht", 7, 1.0, 2.5], ["pflegerin", 4, 2.0, 5.5]],
		[["sturmwirbel", 8, 0.7, 0.0], ["aschefuerst", 1, 1.0, 5.0]],
	],
	"wolkensteg": [
		[["nebling", 6, 0.85, 0.0, 0], ["huscher", 5, 0.75, 1.5, 1]],
		[["schildwicht", 4, 1.4, 0.0, 0], ["irrlicht", 7, 0.75, 1.0, 1]],
		[["panzer", 5, 1.3, 0.0, 0], ["sporenfluesterer", 6, 0.85, 1.5, 1]],
		[["kristallschemen", 4, 1.4, 0.0, 0], ["pflegerin", 3, 2.2, 1.5, 1]],
		[["blase", 4, 1.9, 0.0, 0], ["laternenraeuber", 4, 1.7, 1.0, 1]],
		[["klotz", 4, 2.0, 0.0, 0], ["sturmwirbel", 7, 0.85, 1.0, 1]],
		[["kristallschemen", 5, 1.3, 0.0, 0], ["schildwicht", 5, 1.2, 1.5, 1]],
		[["gischtgeist", 8, 0.75, 0.0, 0], ["sporenfluesterer", 8, 0.75, 1.0, 1]],
		[["panzer", 6, 1.15, 0.0, 0], ["kristallschemen", 5, 1.2, 1.5, 1], ["pflegerin", 3, 2.0, 4.0, 0]],
		[["sturmwirbel", 9, 0.7, 0.0, 0], ["laternenraeuber", 5, 1.5, 1.0, 1]],
		[["klotz", 5, 1.8, 0.0, 0], ["kristallschemen", 6, 1.1, 1.5, 1], ["schildwicht", 5, 1.2, 4.5, 0]],
		[["kristallschemen", 6, 1.1, 0.0, 0], ["sturmwirbel", 9, 0.65, 1.0, 1], ["pflegerin", 3, 2.0, 4.0, 1]],
	],
	"sternenwarte": [
		[["kristallschemen", 5, 1.3, 0.0], ["sporenfluesterer", 7, 0.8, 2.0]],
		[["sturmwirbel", 9, 0.75, 0.0], ["laternenraeuber", 4, 1.7, 2.5]],
		[["schildwicht", 7, 1.1, 0.0], ["pflegerin", 4, 2.0, 2.0]],
		[["klotz", 5, 1.9, 0.0], ["kristallschemen", 6, 1.1, 2.5]],
		[["blase", 6, 1.7, 0.0], ["irrlicht", 10, 0.6, 2.0]],
		[["panzer", 8, 1.0, 0.0], ["sporenfluesterer", 10, 0.65, 2.5]],
		[["kristallschemen", 8, 1.0, 0.0], ["sturmwirbel", 10, 0.7, 2.5]],
		[["laternenraeuber", 6, 1.4, 0.0], ["schildwicht", 7, 1.0, 2.0], ["pflegerin", 4, 2.0, 5.0]],
		[["klotz", 6, 1.7, 0.0], ["gischtgeist", 12, 0.55, 2.0]],
		[["kristallschemen", 9, 0.95, 0.0], ["blase", 6, 1.6, 2.5], ["sporenfluesterer", 10, 0.6, 5.5]],
		[["panzer", 9, 0.95, 0.0], ["sturmwirbel", 12, 0.6, 2.0], ["pflegerin", 4, 1.9, 5.0]],
		[["kristallschemen", 10, 0.9, 0.0], ["schildwicht", 8, 1.0, 2.5], ["laternenraeuber", 6, 1.4, 5.5]],
		[["kristallschemen", 8, 0.95, 0.0], ["nebelfuerst", 1, 1.0, 5.0]],
	],
	"urquelle": [
		[["nebling", 10, 0.65, 0.0, 0], ["kristallschemen", 5, 1.3, 2.5, 0]],
		[["sturmwirbel", 9, 0.75, 0.0, 0], ["schildwicht", 6, 1.1, 2.5, 0]],
		[["sporenfluesterer", 10, 0.65, 0.0, 0], ["pflegerin", 4, 2.0, 2.0, 0]],
		[["klotz", 6, 1.7, 0.0, 0], ["panzer", 8, 1.0, 2.5, 0]],
		[["kristallschemen", 6, 1.1, 0.0, 0], ["laternenraeuber", 5, 1.5, 1.0, 1]],
		[["blase", 5, 1.7, 0.0, 0], ["sturmwirbel", 9, 0.75, 1.0, 1]],
		[["schildwicht", 7, 1.0, 0.0, 0], ["sporenfluesterer", 9, 0.7, 1.0, 1], ["pflegerin", 4, 1.9, 4.0, 0]],
		[["gischtgeist", 10, 0.65, 0.0, 0], ["irrlicht", 10, 0.6, 1.0, 1]],
		[["klotz", 6, 1.7, 0.0, 0], ["kristallschemen", 7, 1.0, 1.0, 1]],
		[["panzer", 7, 1.0, 0.0, 0], ["nebelhirsch", 1, 1.0, 4.0, 1]],
		[["kristallschemen", 6, 1.1, 0.0, 0], ["sturmwirbel", 8, 0.75, 1.0, 1], ["laternenraeuber", 5, 1.4, 2.0, 2]],
		[["schildwicht", 6, 1.1, 0.0, 0], ["blase", 5, 1.7, 1.0, 1], ["sporenfluesterer", 9, 0.7, 1.5, 2]],
		[["klotz", 5, 1.8, 0.0, 0], ["pflegerin", 4, 1.9, 1.0, 1], ["kristallschemen", 7, 1.0, 1.5, 2]],
		[["sturmwirbel", 10, 0.6, 0.0, 0], ["gischtkoloss", 1, 1.0, 3.0, 1], ["schleierkoenigin", 1, 1.0, 5.0, 2]],
		[["kristallschemen", 6, 1.0, 0.0, 1], ["sturmwirbel", 8, 0.7, 1.5, 2], ["nebelfuerst_erwacht", 1, 1.0, 4.0, 0]],
	],
}


static func act_info(act_id: int) -> Dictionary:
	for a: Dictionary in ACTS:
		if int(a["id"]) == act_id:
			return a
	return ACTS[0]


static func stage_info(map_id: String) -> Dictionary:
	return STAGES.get(map_id, STAGES[MapData.DEFAULT_ID]) as Dictionary


static func npc_info(npc_id: String) -> Dictionary:
	return NPCS.get(npc_id, NPCS["alva"]) as Dictionary


static func next_map(map_id: String) -> String:
	var list := MapData.ids()
	var idx := list.find(map_id)
	return String(list[idx + 1]) if idx >= 0 and idx + 1 < list.size() else ""


static func prev_map(map_id: String) -> String:
	var list := MapData.ids()
	var idx := list.find(map_id)
	return String(list[idx - 1]) if idx > 0 else ""


static func max_stars() -> int:
	return MapData.ids().size() * MAX_STARS_PER_MAP


## Wellengruppen für eine Karte. Quellwiese nutzt das klassische WaveCatalog-Set für volle Balance-Treue.
static func wave_groups(map_id: String, wave: int) -> Array:
	if not MAP_WAVES.has(map_id):
		return WaveCatalog.groups(wave)
	var list: Array = MAP_WAVES[map_id]
	var n := maxi(wave, 1)
	var base: Array = list[(n - 1) % list.size()]
	var rounds := int((n - 1) / float(list.size()))
	var out: Array = []
	for g: Array in base:
		var is_boss := EnemyCatalog.is_boss_id(String(g[0]))
		var count: int = int(g[1]) if is_boss else int(g[1]) + roundi(int(g[1]) * WaveCatalog.COUNT_GROWTH * rounds)
		var entry: Array = [g[0], count, g[2], g[3]]
		if g.size() > 4:
			entry.append(int(g[4]))
		out.append(entry)
	return out


## Basis-HP-Multiplikator je Karte, damit Akt II bis V spürbar anspruchsvoller skalieren.
static func map_hp_scale(map_id: String) -> float:
	if not MapData.MAPS.has(map_id):
		return 1.0
	var act := int(MapData.MAPS[map_id]["act"])
	var stage := int(MapData.MAPS[map_id]["stage"])
	if act == 1 and stage == 1:
		return 1.0
	var index := (act - 1) * 3 + (stage - 1)
	return 1.0 + index * 0.10


## Hauptgegner einer Karte (ohne Duplikate, in Reihenfolge, Boss am Ende).
static func key_enemies(map_id: String) -> Array[String]:
	var seen: Array[String] = []
	var source: Array = MAP_WAVES.get(map_id, WaveCatalog.CAMPAIGN)
	for w: Array in source:
		for g: Array in w:
			var eid := String(g[0])
			if not seen.has(eid):
				seen.append(eid)
	return seen
