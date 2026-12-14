extends RefCounted
## Die Kompositionen des Quelltals als Daten. Gerechnet werden sie in musik.gd.
##
## Aufbau: "einheit" = Sekunden je Zählzeit (Achtel), "takt" = Einheiten je Takt, "akkorde" = ein Akkord je Takt.
## Spuren haben genau eines von:
##   "noten":    Noten als Text, "f#5:3 r:1 d4+a4:2 | ..." (Ton:Länge, "|" trennt Takte)
##   "muster":   je Takt [Einheit, Stimme, Länge, Anschlag]; Stimme 0..5 = Akkordton (ab 3 eine Oktave höher),
##               "b" Bass, "b5" Bassquinte, "b8" Bassoktave, "*" ganzer Akkord
##   "rhythmus": je Takt [Einheit, Schlag, Anschlag]
## "schicht" ordnet eine Spur einer Kampfschicht zu, "von"/"bis" begrenzen auf Takte (bis ausschließlich).

const AKKORDE := {
	"D": ["d2", "d4", "f#4", "a4"],
	"Dm": ["d2", "d4", "f4", "a4"],
	"Bm": ["b1", "b3", "d4", "f#4"],
	"G": ["g2", "g3", "b3", "d4"],
	"A": ["a1", "a3", "c#4", "e4"],
	"F#m": ["f#2", "f#3", "a3", "c#4"],
	"Em": ["e2", "e4", "g4", "b4"],
	"C": ["c2", "c4", "e4", "g4"],
	"F": ["f2", "f3", "a3", "c4"],
	"Bb": ["a#1", "a#3", "d4", "f4"],
	"Eb": ["d#2", "d#4", "g4", "a#4"],
}

## Lager: "Abend an der Quelle", D-Dur im Sechsachteltakt, warm und ruhig.
const LAGER := {
	"id": "lager", "einheit": 0.345, "takt": 6, "schleife": true, "pegel_db": -21.0,
	"akkorde": [
		"D", "Bm", "G", "A", "D", "F#m", "G", "A",
		"D", "Bm", "G", "A", "F#m", "G", "A", "D",
		"G", "A", "F#m", "Bm", "G", "Em", "A", "A",
	],
	"spuren": [
		{"instr": "harfe", "laut": 0.50, "pan": -0.3, "hall": 0.30,
			"muster": [[0, 0, 2, 0.9], [1, 2, 2, 0.6], [2, 3, 2, 0.7], [3, 4, 2, 0.8], [4, 3, 2, 0.6], [5, 2, 2, 0.55]]},
		{"instr": "bass", "laut": 0.30, "pan": 0.0, "hall": 0.10,
			"muster": [[0, "b", 3, 0.9], [3, "b5", 3, 0.6]]},
		{"instr": "teppich", "laut": 0.15, "pan": 0.1, "hall": 0.45,
			"muster": [[0, "*", 6, 0.7]]},
		{"instr": "floete", "laut": 0.42, "pan": 0.18, "hall": 0.38, "noten": "
			f#5:3 a5:2 f#5:1 | d5:3 f#5:3 | g5:2 f#5:1 e5:2 d5:1 | e5:4 r:2 |
			f#5:3 a5:2 b5:1 | c#6:3 a5:3 | b5:2 a5:1 g5:2 f#5:1 | e5:4 r:2 |
			f#5:3 a5:2 f#5:1 | d5:3 f#5:3 | g5:2 f#5:1 e5:2 d5:1 | e5:2 f#5:1 g5:3 |
			a5:3 c#5:3 | d5:2 e5:1 f#5:2 g5:1 | a5:2 g5:1 e5:3 | d5:6 |
			b5:3 d6:2 b5:1 | a5:3 e5:3 | a5:2 b5:1 c#6:3 | b5:4 f#5:2 |
			g5:2 a5:1 b5:2 g5:1 | e5:3 g5:3 | f#5:2 e5:1 d5:2 c#5:1 | e5:3 a4:3 |"},
		{"instr": "glocke", "laut": 0.20, "pan": 0.45, "hall": 0.55, "noten": "
			d6:6 | r:6 | r:6 | r:3 a5:1 c#6:1 e6:1 | r:6 | r:6 | r:6 | r:3 e6:1 c#6:1 a5:1 |
			d6:6 | r:6 | r:6 | r:6 | r:6 | r:6 | r:6 | r:2 a5:1 d6:1 f#6:2 |
			g6:6 | r:6 | r:6 | r:6 | b5:6 | r:6 | r:6 | r:3 a5:1 c#6:1 e6:1 |"},
	],
}

## Kampf: "Am Waldweg", d-dorisch, 112 Schläge. Vier gleich lange Schichten, die mit der Welle dazukommen.
const KAMPF := {
	"id": "kampf", "einheit": 0.26786, "takt": 8, "schleife": true, "pegel_db": -19.0,
	"schichten": ["grund", "puls", "weise", "sturm"],
	"akkorde": [
		"Dm", "Dm", "C", "G", "Dm", "F", "C", "Dm",
		"Bb", "C", "Dm", "Dm", "G", "F", "C", "A",
	],
	"spuren": [
		{"schicht": 0, "instr": "laute", "laut": 0.56, "pan": -0.25, "hall": 0.18,
			"muster": [[0, 0, 1, 1.0], [1, 2, 1, 0.55], [2, 3, 1, 0.7], [3, 2, 1, 0.55], [4, 0, 1, 0.85], [5, 2, 1, 0.55], [6, 4, 1, 0.75], [7, 2, 1, 0.55]]},
		{"schicht": 0, "instr": "bass", "laut": 0.27, "pan": 0.0, "hall": 0.06,
			"muster": [[0, "b", 2, 1.0], [3, "b", 2, 0.7], [5, "b5", 2, 0.8], [7, "b8", 1, 0.5]]},
		{"schicht": 1, "instr": "trommel", "laut": 0.36, "pan": -0.08, "hall": 0.12,
			"rhythmus": [[0, "dum", 1.0], [3, "dum", 0.55], [4, "dum", 0.85], [2, "tak", 0.7], [6, "tak", 0.8], [7, "tak", 0.35]]},
		{"schicht": 1, "instr": "trommel", "laut": 0.30, "pan": 0.35, "hall": 0.20,
			"rhythmus": [[1, "klapper", 0.5], [3, "klapper", 0.7], [5, "klapper", 0.5], [7, "rassel", 0.8]]},
		{"schicht": 2, "instr": "floete", "laut": 0.50, "pan": 0.2, "hall": 0.30, "noten": "
			d5:2 f5:1 g5:1 a5:3 g5:1 | a5:2 d5:2 r:4 | c5:2 e5:1 f5:1 g5:3 e5:1 | g5:2 b5:2 a5:4 |
			d5:2 f5:1 g5:1 a5:3 c6:1 | c6:2 a5:2 f5:2 a5:2 | g5:3 f5:1 e5:2 c5:2 | d5:6 r:2 |
			f5:3 d5:1 f5:2 a#5:2 | e5:3 c5:1 e5:2 g5:2 | a5:4 g5:2 f5:2 | a5:2 r:2 a5:1 b5:1 c6:2 |
			d6:3 b5:1 g5:4 | c6:3 a5:1 f5:4 | e5:2 g5:2 c6:2 b5:2 | a5:4 c#5:2 e5:2 |"},
		{"schicht": 3, "instr": "strich", "laut": 0.22, "pan": 0.15, "hall": 0.30,
			"muster": [[0, "*", 1.5, 1.0], [3, "*", 1.5, 0.7], [6, "*", 1.0, 0.8]]},
		{"schicht": 3, "instr": "strich_hoch", "laut": 0.14, "pan": -0.3, "hall": 0.35,
			"muster": [[0, 5, 1, 0.8], [1, 5, 1, 0.5], [2, 4, 1, 0.7], [3, 5, 1, 0.5], [4, 5, 1, 0.8], [5, 5, 1, 0.5], [6, 4, 1, 0.7], [7, 3, 1, 0.6]]},
		{"schicht": 3, "instr": "glocke", "laut": 0.15, "pan": 0.45, "hall": 0.45,
			"muster": [[0, 3, 4, 0.9], [4, 5, 4, 0.6]]},
		{"schicht": 3, "instr": "trommel", "laut": 0.26, "pan": 0.0, "hall": 0.20,
			"rhythmus": [[0, "pauke", 0.9], [6, "tak", 0.5], [6.5, "tak", 0.6], [7, "tak", 0.8], [7.5, "tak", 0.9]]},
	],
}

## Boss: "Der Nebelfürst", d-phrygisch. Motiv: d, es, d, tiefes a (Horn).
const BOSS := {
	"id": "boss", "einheit": 0.26786, "takt": 8, "schleife": true, "pegel_db": -18.0,
	"akkorde": [
		"Dm", "Dm", "Eb", "Dm", "Dm", "Dm", "Bb", "A",
		"Dm", "Eb", "Dm", "Eb", "Bb", "C", "Eb", "A",
	],
	"spuren": [
		{"instr": "horn", "laut": 0.66, "pan": -0.05, "hall": 0.40, "noten": "
			d3:3 d#3:1 d3:2 a2:2 | r:8 | d#3:3 f3:1 d#3:2 a#2:2 | d3:6 r:2 |
			d3:3 d#3:1 d3:2 a2:2 | r:4 a2:2 d3:2 | f3:4 d3:4 | e3:3 c#3:1 a2:4 |
			d4:3 d#4:1 d4:2 a3:2 | d#4:4 g3:4 | d4:3 d#4:1 d4:2 a3:2 | g4:4 d#4:4 |
			f4:6 d4:2 | e4:6 c4:2 | d#4:3 f4:1 g4:4 | a4:2 e4:2 c#4:4 |"},
		{"instr": "strich", "laut": 0.24, "pan": 0.2, "hall": 0.25,
			"muster": [[0, "b8", 1, 1.0], [1, "b8", 1, 0.6], [2, "b8", 1, 0.7], [3, 0, 1, 0.9], [4, "b8", 1, 0.8], [5, "b8", 1, 0.6], [6, 2, 1, 0.8], [7, "b8", 1, 0.7]]},
		{"instr": "teppich", "laut": 0.14, "pan": -0.2, "hall": 0.45,
			"muster": [[0, "*", 8, 0.8]]},
		{"instr": "bass", "laut": 0.22, "pan": 0.0, "hall": 0.08,
			"muster": [[0, "b", 3, 1.0], [3, "b", 2, 0.8], [6, "b5", 2, 0.8]]},
		{"instr": "trommel", "laut": 0.38, "pan": 0.0, "hall": 0.25,
			"rhythmus": [[0, "pauke", 1.0], [3, "dum", 0.8], [4, "pauke", 0.7], [6, "tak", 0.7], [7, "dum", 0.6]]},
		{"instr": "trommel", "laut": 0.20, "pan": 0.3, "hall": 0.2,
			"rhythmus": [[1, "rassel", 0.7], [2, "klapper", 0.5], [5, "rassel", 0.7], [7.5, "rassel", 0.6]]},
		{"instr": "glocke", "laut": 0.24, "pan": 0.35, "hall": 0.55, "noten": "
			d4:8 | r:8 | r:8 | r:8 | d4:8 | r:8 | r:8 | a3:8 |
			d4:8 | r:8 | d4:8 | r:8 | a#3:8 | r:8 | d#4:8 | a3:4 c#4:4 |"},
		{"instr": "floete", "laut": 0.32, "pan": 0.3, "hall": 0.45, "von": 8, "noten": "
			r:8 | r:8 | r:8 | r:8 | r:8 | r:8 | r:8 | r:8 |
			a5:4 d6:4 | a#5:6 g5:2 | a5:4 f5:4 | g5:6 a#5:2 |
			d6:4 a#5:4 | c6:4 g5:4 | a#5:4 d#6:4 | e6:4 c#6:4 |"},
	],
}

## Kurze Stücke ohne Schleife.
const WELLE := {
	"id": "welle", "einheit": 0.11, "takt": 16, "schleife": false, "nachklang": 0.9, "pegel_db": -19.0,
	"akkorde": ["D"],
	"spuren": [
		{"instr": "harfe", "laut": 0.55, "pan": -0.2, "hall": 0.35, "noten": "d5:2 f#5:2 a5:2 d6:4 r:6 |"},
		{"instr": "glocke", "laut": 0.25, "pan": 0.3, "hall": 0.5, "noten": "r:6 d6+a5:10 |"},
		{"instr": "bass", "laut": 0.4, "pan": 0.0, "hall": 0.1, "noten": "d2:6 d3:10 |"},
	],
}

const SIEG := {
	"id": "sieg", "einheit": 0.15, "takt": 8, "schleife": false, "nachklang": 1.6, "pegel_db": -18.0,
	"akkorde": ["D", "G", "A", "D"],
	"spuren": [
		{"instr": "floete", "laut": 0.45, "pan": 0.15, "hall": 0.35,
			"noten": "a5:1 a5:1 a5:2 f#5:2 a5:2 | b5:3 g5:1 d6:4 | c#6:2 b5:2 c#6:2 e6:2 | d6:8 |"},
		{"instr": "harfe", "laut": 0.5, "pan": -0.3, "hall": 0.35,
			"noten": "d4:1 f#4:1 a4:1 d5:5 | g3:1 b3:1 d4:1 g4:5 | a3:1 c#4:1 e4:1 a4:5 | d4:1 f#4:1 a4:1 d5:1 f#5:1 a5:1 d6:2 |"},
		{"instr": "teppich", "laut": 0.16, "pan": 0.0, "hall": 0.45, "muster": [[0, "*", 8, 0.8]]},
		{"instr": "bass", "laut": 0.45, "pan": 0.0, "hall": 0.1, "muster": [[0, "b", 4, 1.0], [4, "b8", 4, 0.6]]},
		{"instr": "trommel", "laut": 0.4, "pan": 0.0, "hall": 0.25, "rhythmus": [[0, "pauke", 0.9]]},
		{"instr": "glocke", "laut": 0.22, "pan": 0.4, "hall": 0.55, "noten": "r:8 | r:8 | r:8 | d6+f#6+a6:8 |"},
	],
}

const NIEDERLAGE := {
	"id": "niederlage", "einheit": 0.21, "takt": 8, "schleife": false, "nachklang": 2.0, "pegel_db": -20.0,
	"akkorde": ["Dm", "Bb", "A"],
	"spuren": [
		{"instr": "floete", "laut": 0.42, "pan": 0.15, "hall": 0.45,
			"noten": "a5:3 f5:1 e5:4 | d5:3 f5:1 d5:4 | c#5:8 |"},
		{"instr": "harfe", "laut": 0.45, "pan": -0.25, "hall": 0.45,
			"noten": "d4:2 f4:2 a4:4 | a#3:2 d4:2 f4:4 | a3:2 e4:2 a4:4 |"},
		{"instr": "teppich", "laut": 0.18, "pan": 0.0, "hall": 0.5, "muster": [[0, "*", 8, 0.7]]},
		{"instr": "bass", "laut": 0.4, "pan": 0.0, "hall": 0.1, "muster": [[0, "b", 8, 0.8]]},
	],
}

const BOSS_RUF := {
	"id": "boss_ruf", "einheit": 0.22, "takt": 10, "schleife": false, "nachklang": 1.4, "pegel_db": -18.0,
	"akkorde": ["Dm"],
	"spuren": [
		{"instr": "horn", "laut": 0.6, "pan": 0.0, "hall": 0.5, "noten": "d3:3 d#3:1 d3:2 a2:4 |"},
		{"instr": "trommel", "laut": 0.6, "pan": 0.0, "hall": 0.4, "rhythmus": [[0, "pauke", 1.0], [6, "pauke", 0.9]]},
		{"instr": "glocke", "laut": 0.28, "pan": 0.3, "hall": 0.6, "noten": "d4+a4:10 |"},
	],
}

## Kampagnensieg nach Welle 10: das Lagerthema, jetzt strahlend.
const KAMPAGNE := {
	"id": "kampagne", "einheit": 0.2, "takt": 6, "schleife": false, "nachklang": 2.0, "pegel_db": -17.5,
	"akkorde": ["D", "Bm", "G", "A", "D", "D"],
	"spuren": [
		{"instr": "floete", "laut": 0.46, "pan": 0.15, "hall": 0.4,
			"noten": "f#5:3 a5:2 f#5:1 | d5:3 f#5:3 | g5:2 b5:1 d6:3 | c#6:3 e6:3 | d6:6 | r:6 |"},
		{"instr": "horn", "laut": 0.28, "pan": -0.15, "hall": 0.45,
			"noten": "a3:3 d4:3 | b3:3 d4:3 | d4:3 g4:3 | e4:3 a4:3 | f#4:6 | r:6 |"},
		{"instr": "harfe", "laut": 0.5, "pan": -0.3, "hall": 0.35,
			"noten": "d4:1 f#4:1 a4:1 d5:3 | b3:1 d4:1 f#4:1 b4:3 | g3:1 b3:1 d4:1 g4:3 | a3:1 c#4:1 e4:1 a4:3 | d4:1 f#4:1 a4:1 d5:1 f#5:1 a5:1 | d6:6 |"},
		{"instr": "teppich", "laut": 0.18, "pan": 0.0, "hall": 0.5, "muster": [[0, "*", 6, 0.85]]},
		{"instr": "bass", "laut": 0.4, "pan": 0.0, "hall": 0.1, "muster": [[0, "b", 3, 1.0], [3, "b8", 3, 0.6]]},
		{"instr": "trommel", "laut": 0.34, "pan": 0.0, "hall": 0.25,
			"rhythmus": [[0, "pauke", 0.9], [3, "dum", 0.6], [5, "tak", 0.5]], "bis": 4},
		{"instr": "glocke", "laut": 0.22, "pan": 0.4, "hall": 0.55, "noten": "d6:6 | r:6 | r:6 | a5:3 c#6:3 | d6+f#6+a6:6 | r:6 |"},
	],
}

const ALLE: Array = [LAGER, KAMPF, BOSS, WELLE, SIEG, NIEDERLAGE, BOSS_RUF, KAMPAGNE]
