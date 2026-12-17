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
		"npc": "vael", "tip": "Bei halbem Leben senkt der Hirsch sein Geweih und sprintet. Halte die obere Rune bereit!",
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
		"npc": "bram", "tip": "Ab Welle vier greifen beide Tore an. Hinter der Kurve öffnen die Kneifer ihre Scheren. Dort treffen deine Monster härter.",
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
		"npc": "nira", "tip": "Alle drei Wellen wechselt der Mond. Erst greifen deine Monster schneller an, dann laden ihre Fähigkeiten schneller auf.",
		"elements": ["licht", "sturm", "feuer"],
		"first_clear": {"gold": 1600, "essence": 55, "crystals": 110},
		"moonlight": {"name": "Vollmond-Schleier", "desc": "Alle Gegner tragen einen zusätzlichen Schleier (+25 % Schild).", "rule": {"hp": 1.3, "shield": 0.25}},
	},
	"gluehpilzgrotte": {
		"npc": "nira", "tip": "Im Leuchtkreis und aus der Nähe fällt der Schleier. Auch Licht und Markierungen machen die Flüsterer verwundbar.",
		"elements": ["licht", "feuer", "wald"],
		"first_clear": {"gold": 1900, "essence": 65, "crystals": 120},
		"moonlight": {"name": "Sporenrausch", "desc": "Gegner regenerieren Leben und kommen in größerer Zahl.", "rule": {"count": 1.35, "hp": 1.25, "regen": 0.02}},
	},
	"spiegelteich": {
		"npc": "vael", "tip": "Der Silberfaden schützt die Königin. Brich den Schild des Schwans mit Licht oder Stein!",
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
		"npc": "nira", "tip": "Die Rochen kommen von beiden Seiten. Nutze die Himmelsrunen, um beide Landungen zu erreichen.",
		"elements": ["sturm", "licht", "feuer"],
		"first_clear": {"gold": 5500, "essence": 150, "crystals": 180},
		"moonlight": {"name": "Wolkenbruch", "desc": "Beide Tore senden +45 % mehr Gegner mit +35 % Leben.", "rule": {"count": 1.45, "hp": 1.35}},
	},
	"sternenwarte": {
		"npc": "nira", "tip": "Gold zeigt die aktive Rune, Blau die nächste. Besiege den Finsterniskern, bevor sein Ring erlischt!",
		"elements": ["licht", "sturm", "stein"],
		"first_clear": {"gold": 6800, "essence": 180, "crystals": 220},
		"moonlight": {"name": "Sternensturm", "desc": "+55 % Leben, +20 % Schild, +15 % Tempo.", "rule": {"hp": 1.55, "shield": 0.2, "speed": 1.15}},
	},
	"urquelle": {
		"npc": "vael", "tip": "Die Urquelle ruft nach Erlösung. Halte allen drei Rissen stand und wecke das Morgenlicht im Nebelfürsten!",
		"elements": ["feuer", "wasser", "wald", "licht", "sturm", "stein"],
		"first_clear": {"gold": 10000, "essence": 260, "crystals": 400, "monster": "zunderling"},
		"moonlight": {"name": "Herz des Nebels", "desc": "Ultimative Prüfung: +70 % Leben, +5 Panzerung und +25 % Schild.", "rule": {"hp": 1.7, "armor": 5.0, "shield": 0.25}},
	},
}

## Reihenfolge im Porträtbogen, vierte Spalte jeweils der Aktboss.
const FAMILIES := [
	["nebling", "huscher", "motte", "nebelhirsch"],
	["gischtgeist", "basaltkneifer", "blasenkugel", "schnecke", "gischtkoloss"],
	["laternenraeuber", "sporenfluesterer", "spiegelschwan", "schleierkoenigin"],
	["harzschnecke", "sturmwirbel", "kohlenpanzer", "aschefuerst"],
	["wolkenrochen", "kristallschemen", "finsterniskern", "nebelfuerst_erwacht"],
]


const MAP_WAVES: Dictionary = {
	"quellwiese": [
		[["nebling", 7, 1.0, 0.0]],
		[["nebling", 9, 0.76, 0.0]],
		[["nebling", 6, 0.76, 0.0], ["huscher", 3, 0.52, 2.87]],
		[["huscher", 6, 0.52, 0.0], ["nebling", 4, 0.76, 1.97]],
		[["nebling", 10, 0.76, 0.0]],
		[["nebling", 12, 0.76, 0.0], ["huscher", 4, 0.52, 4.5]],
		[["huscher", 7, 0.52, 0.0], ["nebling", 6, 0.76, 2.29]],
		[["nebling", 12, 0.76, 0.0], ["huscher", 6, 0.52, 4.5]],
		[["huscher", 8, 0.65, 0.0], ["nebling", 6, 0.76, 3.28]],
		[["nebling", 8, 0.65, 0.0], ["nebling", 7, 0.65, 6.0]],
	],
	"muehlenbach": [
		[["nebling", 7, 0.76, 0.0]],
		[["nebling", 6, 0.76, 0.0], ["huscher", 4, 0.52, 2.87]],
		[["huscher", 6, 0.52, 0.0], ["nebling", 5, 0.76, 1.97]],
		[["motte", 14, 0.295, 0.0]],
		[["nebling", 8, 0.76, 0.0], ["motte", 10, 0.295, 3.83]],
		[["huscher", 8, 0.52, 0.0], ["motte", 12, 0.295, 2.62]],
		[["motte", 16, 0.295, 0.0], ["huscher", 6, 0.52, 2.97]],
		[["nebling", 9, 0.76, 0.0], ["huscher", 9, 0.52, 4.31], ["motte", 9, 0.295, 7.26]],
		[["motte", 16, 0.34, 0.0], ["huscher", 9, 0.65, 3.72]],
	],
	"sonnenhang": [
		[["nebling", 8, 0.76, 0.0]],
		[["huscher", 6, 0.52, 0.0], ["nebling", 5, 0.76, 1.97]],
		[["nebling", 10, 0.76, 0.0], ["huscher", 4, 0.52, 4.5]],
		[["motte", 16, 0.34, 0.0]],
		[["motte", 14, 0.295, 0.0], ["nebling", 6, 0.76, 2.6]],
		[["huscher", 9, 0.52, 0.0], ["motte", 14, 0.295, 2.95]],
		[["huscher", 9, 0.65, 0.0], ["nebling", 6, 0.76, 3.93]],
		[["nebling", 12, 0.76, 0.0], ["motte", 17, 0.295, 4.5]],
		[["huscher", 9, 0.65, 0.0], ["motte", 18, 0.295, 3.93]],
		[["motte", 14, 0.295, 0.0], ["nebelhirsch", 1, 1.0, 5.0]],
	],
	"wasserfallklamm": [
		[["gischtgeist", 5, 0.72, 0.0]],
		[["gischtgeist", 7, 0.72, 0.0]],
		[["gischtgeist", 10, 0.72, 0.0]],
		[["basaltkneifer", 2, 1.52, 0.0]],
		[["gischtgeist", 6, 0.72, 0.0], ["basaltkneifer", 3, 1.52, 2.72]],
		[["basaltkneifer", 3, 1.52, 0.0], ["gischtgeist", 7, 0.72, 2.87]],
		[["basaltkneifer", 4, 1.52, 0.0], ["gischtgeist", 10, 0.72, 3.83]],
		[["gischtgeist", 9, 0.72, 0.0], ["basaltkneifer", 3, 1.52, 4.08], ["gischtgeist", 5, 0.72, 6.96]],
		[["basaltkneifer", 6, 1.52, 0.0], ["gischtgeist", 7, 0.72, 4.5]],
		[["basaltkneifer", 2, 1.52, 0.0], ["gischtgeist", 14, 0.72, 1.92]],
	],
	"basaltbruecke": [
		[["gischtgeist", 6, 0.72, 0.0]],
		[["basaltkneifer", 3, 1.52, 0.0, 1]],
		[["basaltkneifer", 2, 1.52, 0.0]],
		[["gischtgeist", 4, 0.72, 0.0], ["basaltkneifer", 2, 1.52, 1.81, 1]],
		[["basaltkneifer", 3, 1.52, 0.0], ["gischtgeist", 5, 0.72, 7.6, 1]],
		[["blasenkugel", 1, 2.1, 0.0]],
		[["gischtgeist", 5, 0.72, 0.0], ["blasenkugel", 1, 2.1, 2.27, 1]],
		[["basaltkneifer", 2, 1.52, 0.0], ["blasenkugel", 1, 2.1, 1.92], ["basaltkneifer", 3, 1.52, 3.52, 1]],
		[["gischtgeist", 6, 0.72, 0.0], ["gischtgeist", 6, 0.72, 2.72, 1]],
		[["basaltkneifer", 3, 1.52, 0.0], ["blasenkugel", 1, 2.1, 4.0], ["blasenkugel", 1, 2.1, 8.0, 1], ["gischtgeist", 4, 0.72, 10.0, 1]],
	],
	"geysirbecken": [
		[["gischtgeist", 7, 0.72, 0.0]],
		[["basaltkneifer", 3, 1.52, 0.0], ["gischtgeist", 4, 0.72, 2.87]],
		[["gischtgeist", 8, 0.72, 0.0], ["basaltkneifer", 3, 1.52, 3.63]],
		[["basaltkneifer", 5, 1.52, 0.0]],
		[["blasenkugel", 2, 2.1, 0.0]],
		[["blasenkugel", 2, 2.1, 0.0], ["gischtgeist", 6, 0.72, 2.65]],
		[["basaltkneifer", 4, 1.52, 0.0], ["blasenkugel", 2, 2.1, 3.83]],
		[["gischtgeist", 9, 0.72, 0.0], ["basaltkneifer", 5, 1.52, 4.08]],
		[["blasenkugel", 3, 2.1, 0.0], ["basaltkneifer", 4, 1.52, 3.97], ["schnecke", 2, 2.4, 6.5]],
		[["gischtgeist", 10, 0.72, 0.0], ["blasenkugel", 3, 2.1, 4.5]],
		[["basaltkneifer", 6, 1.52, 0.0], ["gischtgeist", 8, 0.72, 4.5], ["blasenkugel", 2, 2.1, 8.13]],
		[["gischtgeist", 6, 0.72, 0.0], ["gischtkoloss", 1, 1.0, 5.0]],
	],
	"mondhain": [
		[["laternenraeuber", 4, 1.05, 0.0]],
		[["laternenraeuber", 6, 1.05, 0.0]],
		[["laternenraeuber", 8, 1.05, 0.0]],
		[["sporenfluesterer", 4, 0.82, 0.0]],
		[["laternenraeuber", 7, 1.05, 0.0], ["sporenfluesterer", 3, 0.82, 4.5]],
		[["sporenfluesterer", 6, 0.82, 0.0], ["laternenraeuber", 5, 1.05, 3.1]],
		[["laternenraeuber", 9, 1.05, 0.0], ["sporenfluesterer", 5, 0.82, 4.5]],
		[["sporenfluesterer", 7, 0.82, 0.0], ["laternenraeuber", 7, 1.05, 3.62]],
		[["laternenraeuber", 9, 1.05, 0.0], ["sporenfluesterer", 5, 0.82, 4.5], ["laternenraeuber", 4, 1.05, 7.08]],
		[["laternenraeuber", 14, 1.05, 0.0], ["sporenfluesterer", 5, 0.82, 4.5]],
	],
	"gluehpilzgrotte": [
		[["sporenfluesterer", 1, 0.82, 0.0]],
		[["sporenfluesterer", 5, 0.82, 0.0]],
		[["sporenfluesterer", 7, 0.82, 0.0]],
		[["sporenfluesterer", 8, 0.82, 0.0], ["laternenraeuber", 3, 1.05, 4.13]],
		[["laternenraeuber", 8, 1.05, 0.0], ["sporenfluesterer", 6, 0.82, 4.5]],
		[["sporenfluesterer", 9, 0.82, 0.0], ["laternenraeuber", 6, 1.05, 4.5]],
		[["laternenraeuber", 10, 1.05, 0.0], ["sporenfluesterer", 6, 0.82, 4.5]],
		[["sporenfluesterer", 12, 0.82, 0.0], ["laternenraeuber", 7, 1.05, 4.5]],
		[["spiegelschwan", 1, 1.72, 0.0], ["sporenfluesterer", 9, 0.82, 1.6]],
		[["sporenfluesterer", 12, 0.82, 0.0], ["laternenraeuber", 7, 1.05, 4.5], ["spiegelschwan", 2, 1.72, 9.0]],
		[["sporenfluesterer", 10, 0.82, 0.0], ["laternenraeuber", 9, 1.05, 4.5], ["sporenfluesterer", 5, 0.82, 9.0]],
	],
	"spiegelteich": [
		[["laternenraeuber", 5, 1.05, 0.0], ["sporenfluesterer", 5, 0.82, 3.31, 1]],
		[["spiegelschwan", 1, 1.72, 0.0], ["laternenraeuber", 5, 1.05, 1.6], ["sporenfluesterer", 4, 0.82, 4.91, 1]],
		[["sporenfluesterer", 7, 0.82, 0.0], ["laternenraeuber", 8, 1.05, 3.62, 1]],
		[["laternenraeuber", 8, 1.05, 0.0], ["sporenfluesterer", 7, 0.82, 4.5, 1], ["spiegelschwan", 1, 1.72, 8.12]],
		[["spiegelschwan", 1, 1.72, 0.0, 1], ["sporenfluesterer", 6, 0.82, 1.6, 1], ["laternenraeuber", 6, 1.05, 4.7]],
		[["sporenfluesterer", 8, 0.82, 0.0], ["laternenraeuber", 9, 1.05, 4.13, 1]],
		[["spiegelschwan", 2, 1.72, 0.0], ["laternenraeuber", 6, 1.05, 2.17], ["sporenfluesterer", 8, 0.82, 6.14, 1]],
		[["spiegelschwan", 2, 1.72, 0.0, 1], ["sporenfluesterer", 8, 0.82, 2.17, 1], ["sporenfluesterer", 8, 0.82, 6.3]],
		[["spiegelschwan", 2, 1.72, 0.0], ["sporenfluesterer", 6, 0.82, 2.17], ["spiegelschwan", 2, 1.72, 5.27, 1], ["laternenraeuber", 6, 1.05, 7.43, 1]],
		[["laternenraeuber", 10, 1.05, 0.0], ["sporenfluesterer", 9, 0.82, 4.5, 1], ["spiegelschwan", 2, 1.72, 9.0]],
		[["sporenfluesterer", 9, 0.82, 0.0], ["laternenraeuber", 8, 1.05, 4.5, 1], ["spiegelschwan", 3, 1.72, 9.0, 1]],
		[["sporenfluesterer", 5, 0.82, 0.0, 1], ["schleierkoenigin", 1, 1.0, 5.0]],
	],
	"bernsteinhain": [
		[["harzschnecke", 3, 1.32, 0.0]],
		[["harzschnecke", 5, 1.32, 0.0]],
		[["harzschnecke", 6, 1.32, 0.0]],
		[["harzschnecke", 6, 1.32, 0.0], ["harzschnecke", 3, 1.32, 4.5]],
		[["harzschnecke", 8, 1.32, 0.0]],
		[["harzschnecke", 9, 1.32, 0.0]],
		[["sturmwirbel", 6, 0.68, 0.0], ["harzschnecke", 4, 1.32, 2.57]],
		[["harzschnecke", 7, 1.32, 0.0], ["sturmwirbel", 7, 0.68, 4.5]],
		[["harzschnecke", 8, 1.32, 0.0], ["sturmwirbel", 9, 0.68, 4.5]],
		[["sturmwirbel", 9, 0.68, 0.0], ["harzschnecke", 9, 1.32, 3.86]],
		[["harzschnecke", 10, 1.32, 0.0], ["sturmwirbel", 10, 0.68, 4.5]],
	],
	"windgrat": [
		[["harzschnecke", 5, 1.32, 0.0]],
		[["sturmwirbel", 7, 0.68, 0.0, 1]],
		[["harzschnecke", 6, 1.32, 0.0]],
		[["sturmwirbel", 9, 0.68, 0.0, 1]],
		[["harzschnecke", 7, 1.32, 0.0], ["sturmwirbel", 7, 0.68, 4.5, 1]],
		[["harzschnecke", 9, 1.32, 0.0], ["sturmwirbel", 8, 0.68, 4.5, 1]],
		[["harzschnecke", 8, 1.32, 0.0], ["sturmwirbel", 11, 0.68, 4.5, 1]],
		[["kohlenpanzer", 4, 1.27, 0.0], ["sturmwirbel", 9, 0.68, 3.2, 1]],
		[["kohlenpanzer", 5, 1.27, 0.0], ["harzschnecke", 5, 1.32, 4.0], ["sturmwirbel", 7, 0.68, 8.16, 1]],
		[["kohlenpanzer", 7, 1.27, 0.0], ["sturmwirbel", 10, 0.68, 4.5, 1]],
		[["harzschnecke", 9, 1.32, 0.0], ["kohlenpanzer", 5, 1.27, 4.5], ["sturmwirbel", 10, 0.68, 8.5, 1]],
		[["sturmwirbel", 13, 0.68, 0.0, 1], ["kohlenpanzer", 7, 1.27, 4.5], ["harzschnecke", 6, 1.32, 9.0]],
	],
	"glutkessel": [
		[["harzschnecke", 5, 1.32, 0.0]],
		[["kohlenpanzer", 4, 1.27, 0.0]],
		[["sturmwirbel", 6, 0.68, 0.0], ["harzschnecke", 5, 1.32, 2.57]],
		[["harzschnecke", 6, 1.32, 0.0], ["kohlenpanzer", 4, 1.27, 4.5]],
		[["kohlenpanzer", 5, 1.27, 0.0], ["sturmwirbel", 6, 0.68, 4.0]],
		[["kohlenpanzer", 7, 1.27, 0.0], ["sturmwirbel", 7, 0.68, 4.5]],
		[["harzschnecke", 8, 1.32, 0.0], ["sturmwirbel", 8, 0.68, 4.5]],
		[["kohlenpanzer", 6, 1.27, 0.0], ["harzschnecke", 6, 1.32, 4.5]],
		[["kohlenpanzer", 8, 1.27, 0.0], ["sturmwirbel", 9, 0.68, 4.5]],
		[["sturmwirbel", 12, 0.68, 0.0], ["kohlenpanzer", 8, 1.27, 4.5]],
		[["kohlenpanzer", 8, 1.27, 0.0], ["harzschnecke", 6, 1.32, 4.5], ["sturmwirbel", 8, 0.68, 9.0]],
		[["sturmwirbel", 9, 0.68, 0.0], ["aschefuerst", 1, 1.0, 5.0]],
	],
	"wolkensteg": [
		[["wolkenrochen", 4, 0.73, 0.0]],
		[["wolkenrochen", 6, 0.73, 0.0]],
		[["wolkenrochen", 7, 0.73, 0.0, 1]],
		[["wolkenrochen", 5, 0.73, 0.0], ["wolkenrochen", 6, 0.73, 2.3, 1]],
		[["wolkenrochen", 7, 0.73, 0.0], ["wolkenrochen", 7, 0.73, 3.22, 1]],
		[["kristallschemen", 4, 1.1, 0.0], ["wolkenrochen", 6, 0.73, 2.77, 1]],
		[["wolkenrochen", 7, 0.73, 0.0], ["kristallschemen", 5, 1.1, 3.22, 1]],
		[["kristallschemen", 5, 1.1, 0.0], ["wolkenrochen", 7, 0.73, 3.46, 1]],
		[["wolkenrochen", 8, 0.73, 0.0, 1], ["kristallschemen", 6, 1.1, 3.68], ["wolkenrochen", 4, 0.73, 7.84]],
		[["kristallschemen", 6, 1.1, 0.0], ["wolkenrochen", 8, 0.73, 4.16, 1], ["kristallschemen", 3, 1.1, 7.84, 1]],
		[["wolkenrochen", 10, 0.73, 0.0], ["kristallschemen", 7, 1.1, 4.5, 1]],
		[["wolkenrochen", 12, 0.73, 0.0], ["wolkenrochen", 10, 0.73, 4.5, 1], ["kristallschemen", 4, 1.1, 9.0]],
	],
	"sternenwarte": [
		[["kristallschemen", 4, 1.1, 0.0]],
		[["wolkenrochen", 7, 0.73, 0.0], ["kristallschemen", 3, 1.1, 3.22]],
		[["kristallschemen", 5, 1.1, 0.0], ["wolkenrochen", 6, 0.73, 3.46]],
		[["kristallschemen", 8, 1.1, 0.0]],
		[["wolkenrochen", 8, 0.73, 0.0], ["kristallschemen", 6, 1.1, 3.68]],
		[["kristallschemen", 9, 1.1, 0.0], ["wolkenrochen", 6, 0.73, 4.5]],
		[["finsterniskern", 1, 2.36, 0.0], ["kristallschemen", 6, 1.1, 1.6]],
		[["finsterniskern", 2, 2.36, 0.0], ["wolkenrochen", 8, 0.73, 2.97], ["kristallschemen", 4, 1.1, 6.65]],
		[["wolkenrochen", 9, 0.73, 0.0], ["finsterniskern", 2, 2.36, 4.14], ["kristallschemen", 6, 1.1, 7.11]],
		[["finsterniskern", 2, 2.36, 0.0], ["kristallschemen", 9, 1.1, 2.97]],
		[["wolkenrochen", 9, 0.73, 0.0], ["kristallschemen", 8, 1.1, 4.14], ["finsterniskern", 2, 2.36, 8.64]],
		[["kristallschemen", 10, 1.1, 0.0], ["wolkenrochen", 9, 0.73, 4.5], ["finsterniskern", 2, 2.36, 8.64]],
		[["finsterniskern", 4, 2.36, 0.0], ["kristallschemen", 10, 1.1, 4.5]],
	],
	"urquelle": [
		[["wolkenrochen", 7, 0.73, 0.0]],
		[["wolkenrochen", 8, 0.73, 0.0], ["kristallschemen", 3, 1.1, 3.68]],
		[["kristallschemen", 6, 1.1, 0.0], ["wolkenrochen", 4, 0.73, 4.16]],
		[["finsterniskern", 1, 2.36, 0.0], ["wolkenrochen", 9, 0.73, 1.6]],
		[["wolkenrochen", 7, 0.73, 0.0], ["kristallschemen", 5, 1.1, 3.22, 1]],
		[["kristallschemen", 5, 1.1, 0.0], ["wolkenrochen", 7, 0.73, 3.46, 1]],
		[["finsterniskern", 2, 2.36, 0.0], ["kristallschemen", 6, 1.1, 2.97, 1], ["wolkenrochen", 7, 0.73, 7.13]],
		[["kristallschemen", 7, 1.1, 0.0], ["wolkenrochen", 9, 0.73, 4.5, 1]],
		[["wolkenrochen", 8, 0.73, 0.0], ["kristallschemen", 7, 1.1, 3.68, 1], ["finsterniskern", 2, 2.36, 8.18, 1]],
		[["kristallschemen", 8, 1.1, 0.0], ["wolkenrochen", 8, 0.73, 4.5, 1], ["finsterniskern", 3, 2.36, 8.18, 1]],
		[["wolkenrochen", 8, 0.73, 0.0], ["kristallschemen", 6, 1.1, 3.68, 1], ["finsterniskern", 2, 2.36, 7.84, 2]],
		[["kristallschemen", 7, 1.1, 0.0], ["wolkenrochen", 8, 0.73, 4.5, 1], ["wolkenrochen", 8, 0.73, 8.18, 2]],
		[["finsterniskern", 2, 2.36, 0.0], ["kristallschemen", 7, 1.1, 2.97, 1], ["kristallschemen", 6, 1.1, 7.47, 2]],
		[["wolkenrochen", 10, 0.73, 0.0], ["kristallschemen", 8, 1.1, 4.5, 1], ["finsterniskern", 3, 2.36, 9.0, 2]],
		[["kristallschemen", 5, 1.1, 0.0, 1], ["wolkenrochen", 6, 0.73, 3.46, 2], ["nebelfuerst_erwacht", 1, 1.0, 5.0]],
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


## Hinter der letzten Ortswelle übernimmt der klassische Endloszyklus.
static func wave_groups(map_id: String, wave: int) -> Array:
	var waves: Array = MAP_WAVES.get(map_id, [])
	if wave > waves.size() or wave < 1:
		return WaveCatalog.groups(wave)
	return (waves[wave - 1] as Array).duplicate(true)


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
