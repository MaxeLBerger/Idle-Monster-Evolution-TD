extends RefCounted
## Rezepte für alle Effektklänge (mono). Jede Monsterlinie hat ihren eigenen Angriff und Einschlag.
## `rechne(name, variante)` liefert den fertigen Puffer; die Spitze legt die Lautheit im Spiel fest.

const Synth := preload("synth.gd")

const LINIEN: Array[String] = [
	"moosling", "glutfunk", "troepfling", "wolkling", "kiesling", "pilzling",
	"leuchtling", "zirpel", "perling", "kristalling", "pusteling", "flammling",
	"rankling", "frostling", "glimmer", "bernling", "falkling", "zunderling",
	"klettling", "russling", "wogling", "schuerfling", "segling", "taktling", "standard",
]

## Name -> [Anzahl Varianten, Spitze]
const KLAENGE := {
	"gegner_tod": [3, 0.36],
	"boss_tod": [1, 0.75],
	"quelle": [1, 0.72],
	"setzen": [1, 0.55],
	"staerken": [1, 0.50],
	"rueckruf": [1, 0.45],
	"welle_start": [1, 0.55],
	"verwandlung": [1, 0.70],
	"beschwoerung": [1, 0.65],
	"ui_klick": [1, 0.34],
	"ui_kauf": [1, 0.48],
	"ui_fehler": [1, 0.42],
	"ui_zurueck": [1, 0.34],
	"ui_muenzen": [1, 0.48],
	"ui_level": [1, 0.52],
	"vogel": [4, 0.30],
	"bereit": [1, 0.26],
	"kampfhorn": [1, 0.66],
	"schild_bricht": [2, 0.50],
	"schild_neu": [1, 0.26],
	"heilung": [2, 0.28],
	"teilung": [2, 0.46],
	"sprint": [1, 0.24],
	"boss_phase": [1, 0.76],
	"boss_ruft": [1, 0.55],
	"nebelhauch": [1, 0.66],
	"quelle_heil": [1, 0.56],
	"ui_tau": [3, 0.24],
}


## Alle Namen samt Variantenzahl und Spitze, inklusive angriff_<linie> und einschlag_<linie>.
static func liste() -> Dictionary:
	var out := KLAENGE.duplicate()
	for linie in LINIEN:
		out["angriff_" + linie] = [2, 0.46]
		out["einschlag_" + linie] = [2, 0.50]
		# Fähigkeit der Stufe 2 und die stärkere der Stufe 3.
		out["faehigkeit_" + linie] = [1, 0.62]
		out["faehigkeit_" + linie + "_gross"] = [1, 0.72]
	return out


static func rechne(name: String, variante: int = 0) -> PackedFloat32Array:
	var saat := hash(name) % 100000 + variante * 101
	var out: PackedFloat32Array
	match name:
		"angriff_moosling":
			out = _wisch(0.22, 500.0, 1100.0, saat, 1.6)
			Synth.mische(out, Synth.holz(196.0 + variante * 14.0, 0.25, 0.8), _s(0.05), 1.0)
		"einschlag_moosling":
			out = Synth.gleitton(0.35, 190.0, 82.0, 24.0, 13.0)
			Synth.mische(out, _rascheln(0.3, saat), _s(0.01), 0.7)
		"angriff_glutfunk":
			out = _wisch(0.28, 700.0, 2600.0, saat, 1.0)
			Synth.mische(out, _knistern(0.25, saat + 1, 26), 0, 0.5)
		"einschlag_glutfunk":
			out = _knistern(0.32, saat, 60)
			Synth.mische(out, Synth.gleitton(0.2, 420.0, 120.0, 30.0, 18.0), 0, 0.8)
		"angriff_troepfling":
			out = Synth.gleitton(0.2, 300.0 + variante * 40.0, 900.0, 14.0, 12.0)
			Synth.rampen(out, 0.006, 0.05)
			Synth.mische(out, Synth.gleitton(0.12, 600.0, 1500.0, 22.0, 26.0), _s(0.07), 0.45)
		"einschlag_troepfling":
			out = _wisch(0.3, 2400.0, 600.0, saat, 0.9)
			for i in 3:
				Synth.mische(out, _tropfen(700.0 + 260.0 * i + 90.0 * variante), _s(0.05 + 0.055 * i), 0.55 - 0.1 * i)
		"angriff_kiesling":
			out = Synth.rauschen(0.3, saat)
			Synth.filter(out, "tief", 320.0, 1.4)
			Synth.huelle(out, 0.09, 0.14, 0.16)
			Synth.skaliere(out, 2.5)
			Synth.mische(out, Synth.schlag("klapper"), _s(0.02), 0.45)
		"einschlag_kiesling":
			out = Synth.gleitton(0.6, 130.0, 46.0, 14.0, 7.5)
			Synth.mische(out, _knistern(0.45, saat, 45, 1400.0), _s(0.02), 1.3)
			var bruch := Synth.rauschen(0.12, saat + 2)
			Synth.filter(bruch, "tief", 1500.0)
			Synth.huelle(bruch, 0.001, 0.01, 0.1)
			Synth.mische(out, bruch, 0, 0.8)
		"angriff_zirpel":
			out = Synth.leer(0.22)
			for i in 3:
				var zirp := Synth.gleitton(0.05, 2900.0 + 200.0 * variante, 4100.0, 30.0, 30.0)
				Synth.rampen(zirp, 0.004, 0.015)
				Synth.mische(out, zirp, _s(0.045 * i), 0.6)
			Synth.mische(out, _zapp(0.14, 180.0, saat), _s(0.06), 0.8)
		"einschlag_zirpel":
			out = _zapp(0.3, 95.0 + 12.0 * variante, saat)
			Synth.mische(out, _knistern(0.3, saat + 3, 30, 3500.0), _s(0.02), 0.8)
		"angriff_pusteling":
			out = Synth.leer(0.5)
			var grund := 1318.5 if variante == 0 else 1480.0
			Synth.mische(out, Synth.glocke(grund, 0.45, 0.5), 0, 0.6)
			Synth.mische(out, Synth.glocke(grund * 1.5, 0.4, 0.4), _s(0.05), 0.45)
			Synth.mische(out, _wisch(0.3, 2000.0, 5200.0, saat, 1.2), 0, 0.2)
		"einschlag_pusteling":
			out = Synth.leer(0.45)
			for i in 3:
				Synth.mische(out, Synth.glocke([1760.0, 2217.0, 2637.0][i], 0.3, 0.3), _s(0.035 * i + 0.01 * variante), 0.5)
		"angriff_wolkling":
			out = _wisch(0.22, 900.0, 2600.0, saat, 1.3)
			Synth.mische(out, Synth.floete(784.0 + 60.0 * variante, 0.16), 0, 0.65)
			Synth.mische(out, Synth.zupf(1174.7 + 90.0 * variante, 0.18, 0.5, 0.992, saat), _s(0.04), 0.5)
		"einschlag_wolkling":
			out = _wisch(0.24, 2800.0, 750.0, saat, 1.1)
			Synth.mische(out, _zapp(0.14, 150.0 + 18.0 * variante, saat + 2), 0, 0.45)
			Synth.mische(out, Synth.glocke(1975.5 + 140.0 * variante, 0.22, 0.25), _s(0.02), 0.45)
		"angriff_pilzling":
			out = Synth.leer(0.26)
			Synth.mische(out, Synth.gleitton(0.11, 210.0, 440.0 + 35.0 * variante, 22.0, 18.0), 0, 0.75)
			Synth.mische(out, Synth.holz(329.6 + 26.0 * variante, 0.2, 0.7), _s(0.03), 0.7)
		"einschlag_pilzling":
			out = Synth.leer(0.34)
			Synth.mische(out, Synth.gleitton(0.22, 240.0, 96.0, 18.0, 12.0), 0, 0.7)
			Synth.mische(out, _rascheln(0.26, saat), _s(0.02), 0.55)
			Synth.mische(out, Synth.glocke(1046.5 + 110.0 * variante, 0.25, 0.3), _s(0.05), 0.35)
		"angriff_leuchtling":
			out = Synth.leer(0.36)
			var ton := 987.8 if variante == 0 else 1108.7
			Synth.mische(out, Synth.zupf(ton, 0.32, 0.55, 0.995, saat), 0, 0.7)
			Synth.mische(out, Synth.glocke(ton * 2.0, 0.3, 0.35), _s(0.03), 0.45)
		"einschlag_leuchtling":
			out = Synth.leer(0.38)
			for i in 3:
				Synth.mische(out, Synth.glocke([1480.0, 1975.5, 2489.0][i] + 70.0 * variante, 0.26, 0.28), _s(0.03 * i), 0.5)
		"angriff_perling":
			out = Synth.leer(0.28)
			Synth.mische(out, _tropfen(520.0 + 70.0 * variante), 0, 0.75)
			Synth.mische(out, Synth.zupf(587.3 + 50.0 * variante, 0.24, 0.55, 0.993, saat), _s(0.03), 0.6)
		"einschlag_perling":
			out = _wisch(0.28, 2200.0, 520.0, saat, 1.0)
			Synth.mische(out, _tropfen(880.0 + 110.0 * variante), _s(0.03), 0.6)
			Synth.mische(out, Synth.glocke(1568.0 + 120.0 * variante, 0.26, 0.3), _s(0.05), 0.45)
		"angriff_kristalling":
			out = Synth.leer(0.34)
			Synth.mische(out, Synth.holz(246.9 + 20.0 * variante, 0.18, 0.8), 0, 0.6)
			Synth.mische(out, Synth.glocke(1318.5 + 140.0 * variante, 0.3, 0.4), _s(0.02), 0.65)
		"einschlag_kristalling":
			out = Synth.leer(0.45)
			Synth.mische(out, Synth.gleitton(0.32, 160.0, 58.0, 16.0, 9.0), 0, 0.8)
			for i in 3:
				Synth.mische(out, Synth.glocke([1760.0, 2349.3, 2793.8][i] + 80.0 * variante, 0.24, 0.22), _s(0.025 * i), 0.45)
		"angriff_flammling":
			out = _wisch(0.28, 850.0, 3100.0, saat, 1.1)
			Synth.mische(out, Synth.floete(880.0 + 90.0 * variante, 0.18), 0, 0.55)
			Synth.mische(out, _knistern(0.24, saat + 4, 28), _s(0.03), 0.45)
		"einschlag_flammling":
			out = _knistern(0.34, saat, 55)
			Synth.mische(out, Synth.gleitton(0.22, 480.0, 150.0, 26.0, 15.0), 0, 0.7)
			Synth.mische(out, Synth.glocke(1760.0 + 120.0 * variante, 0.26, 0.28), _s(0.03), 0.4)
		"angriff_rankling":
			out = _wisch(0.24, 540.0, 1450.0, saat, 1.4)
			Synth.mische(out, Synth.zupf(293.7 + 28.0 * variante, 0.22, 0.5, 0.99, saat), _s(0.03), 0.75)
		"einschlag_rankling":
			out = _rascheln(0.32, saat)
			Synth.mische(out, Synth.holz(220.0 + 18.0 * variante, 0.24, 0.8), 0, 0.8)
		"angriff_frostling":
			out = Synth.leer(0.28)
			Synth.mische(out, Synth.glocke(1975.5 + 140.0 * variante, 0.24, 0.3), 0, 0.65)
			Synth.mische(out, _wisch(0.2, 2600.0, 1100.0, saat, 1.1), _s(0.02), 0.45)
		"einschlag_frostling":
			out = Synth.leer(0.36)
			for i in 3:
				Synth.mische(out, Synth.glocke([1568.0, 2093.0, 2793.8][i] + 90.0 * variante, 0.26, 0.25), _s(0.025 * i), 0.55)
			Synth.mische(out, _knistern(0.24, saat + 2, 32, 3200.0), 0, 0.5)
		"angriff_glimmer":
			out = Synth.leer(0.34)
			Synth.mische(out, Synth.floete(1174.7 + 90.0 * variante, 0.18), 0, 0.6)
			Synth.mische(out, Synth.glocke(2349.3 + 110.0 * variante, 0.28, 0.35), _s(0.03), 0.5)
		"einschlag_glimmer":
			out = Synth.leer(0.4)
			for i in 3:
				Synth.mische(out, Synth.glocke([1760.0, 2217.5, 2960.0][i] + 60.0 * variante, 0.3, 0.3), _s(0.03 * i), 0.52)
		"angriff_bernling":
			out = Synth.leer(0.28)
			Synth.mische(out, Synth.holz(174.6 + 16.0 * variante, 0.22, 0.85), 0, 0.8)
			Synth.mische(out, Synth.gleitton(0.18, 280.0, 520.0 + 30.0 * variante, 18.0, 14.0), _s(0.04), 0.55)
		"einschlag_bernling":
			out = Synth.leer(0.42)
			Synth.mische(out, Synth.gleitton(0.28, 175.0, 68.0, 16.0, 10.0), 0, 0.85)
			Synth.mische(out, Synth.glocke(1046.5 + 80.0 * variante, 0.26, 0.35), _s(0.04), 0.45)
		"angriff_falkling":
			out = _wisch(0.22, 1200.0, 3800.0, saat, 1.3)
			Synth.mische(out, Synth.floete(1318.5 + 110.0 * variante, 0.16), 0, 0.6)
		"einschlag_falkling":
			out = _zapp(0.24, 140.0 + 18.0 * variante, saat)
			Synth.mische(out, _wisch(0.22, 3200.0, 800.0, saat + 1, 1.0), 0, 0.6)
		"angriff_zunderling":
			out = _wisch(0.26, 650.0, 3200.0, saat, 1.2)
			Synth.mische(out, Synth.zupf(440.0 + 40.0 * variante, 0.24, 0.5, 0.992, saat), 0, 0.6)
			Synth.mische(out, _knistern(0.22, saat + 3, 35), _s(0.02), 0.5)
		"einschlag_zunderling":
			out = _knistern(0.35, saat, 65)
			Synth.mische(out, Synth.gleitton(0.24, 520.0, 140.0, 26.0, 14.0), 0, 0.8)
			Synth.mische(out, Synth.glocke(1480.0 + 120.0 * variante, 0.25, 0.3), _s(0.03), 0.45)
		"angriff_klettling", "einschlag_klettling", "faehigkeit_klettling", "faehigkeit_klettling_gross":
			out = _ruf(name, variante, saat, 392.0, [1, 1.25, 1.5, 2])
		"angriff_russling", "einschlag_russling", "faehigkeit_russling", "faehigkeit_russling_gross":
			out = _ruf(name, variante, saat, 196.0, [1, 1.5, 1.25, 2])
		"angriff_wogling", "einschlag_wogling", "faehigkeit_wogling", "faehigkeit_wogling_gross":
			out = _ruf(name, variante, saat, 659.0, [2, 1.5, 1.33, 1])
		"angriff_schuerfling", "einschlag_schuerfling", "faehigkeit_schuerfling", "faehigkeit_schuerfling_gross":
			out = _ruf(name, variante, saat, 147.0, [1.5, 1, 1.5, 2])
		"angriff_segling", "einschlag_segling", "faehigkeit_segling", "faehigkeit_segling_gross":
			out = _ruf(name, variante, saat, 523.0, [1, 2, 1.5, 2])
		"angriff_taktling", "einschlag_taktling", "faehigkeit_taktling", "faehigkeit_taktling_gross":
			out = _ruf(name, variante, saat, 880.0, [2, 1.5, 1.25, 1])
		"angriff_standard":
			out = Synth.zupf(330.0 + 40.0 * variante, 0.3, 0.6, 0.985, saat)
		"einschlag_standard":
			out = Synth.holz(262.0 + 30.0 * variante, 0.25, 0.8)
		"gegner_tod":
			# Ein weiches Verpuffen und ein Tautropfen, der zur Anzeige fliegt.
			out = _wisch(0.4, 1500.0, 380.0, saat, 0.8)
			Synth.mische(out, Synth.gleitton(0.18, 520.0 - 50.0 * variante, 240.0, 16.0, 18.0), 0, 0.5)
			Synth.mische(out, _tropfen(1500.0 + 190.0 * variante), _s(0.13), 0.4)
		"boss_tod":
			out = Synth.leer(2.2)
			Synth.mische(out, _wisch(1.6, 2400.0, 120.0, saat, 0.6), 0, 0.9)
			Synth.mische(out, Synth.schlag("pauke"), 0, 1.0)
			for i in 5:
				Synth.mische(out, Synth.glocke([587.3, 740.0, 880.0, 1174.7, 1480.0][i], 1.4, 0.8), _s(0.45 + 0.11 * i), 0.35)
		"quelle":
			# Die Quelle wird getroffen: tiefe, leicht verstimmte Glocke und ein Platschen.
			out = Synth.leer(1.0)
			Synth.mische(out, Synth.glocke(233.1, 1.0, 0.8), 0, 0.9)
			Synth.mische(out, Synth.glocke(246.9, 1.0, 0.7), 0, 0.6)
			Synth.mische(out, _wisch(0.35, 1600.0, 300.0, saat, 0.8), 0, 0.5)
			Synth.mische(out, Synth.gleitton(0.3, 140.0, 62.0, 18.0, 10.0), 0, 0.9)
		"setzen":
			out = Synth.leer(0.5)
			Synth.mische(out, Synth.gleitton(0.12, 260.0, 720.0, 26.0, 20.0), 0, 0.7)
			Synth.mische(out, Synth.holz(392.0, 0.3, 0.7), _s(0.07), 0.8)
			Synth.mische(out, Synth.holz(587.3, 0.3, 0.5), _s(0.14), 0.6)
		"staerken":
			out = Synth.leer(0.9)
			for i in 4:
				Synth.mische(out, Synth.zupf([392.0, 493.9, 587.3, 784.0][i], 0.55, 0.65, 0.994, 4), _s(0.065 * i), 0.7)
			Synth.mische(out, Synth.glocke(1568.0, 0.6, 0.6), _s(0.24), 0.4)
		"rueckruf":
			out = Synth.leer(0.55)
			Synth.mische(out, _wisch(0.4, 2600.0, 500.0, saat, 1.4), 0, 0.6)
			Synth.mische(out, Synth.holz(523.3, 0.25, 0.4), _s(0.05), 0.6)
			Synth.mische(out, Synth.holz(349.2, 0.3, 0.4), _s(0.16), 0.6)
		"welle_start":
			# Zwei Rufe auf der Holzflöte über einem Paukenschlag.
			out = Synth.leer(1.3)
			Synth.mische(out, Synth.floete(587.3, 0.2), 0, 0.8)
			Synth.mische(out, Synth.floete(880.0, 0.55), _s(0.26), 0.9)
			Synth.mische(out, Synth.floete(440.0, 0.55), _s(0.26), 0.4)
			Synth.mische(out, Synth.schlag("pauke"), _s(0.26), 0.55)
		"verwandlung":
			# Aufsteigender Schimmer, dann ein strahlender Akkord.
			out = Synth.leer(2.8)
			var leiter: Array = [293.7, 370.0, 440.0, 587.3, 740.0, 880.0, 1174.7, 1480.0, 1760.0]
			for i in leiter.size():
				Synth.mische(out, Synth.zupf(leiter[i], 0.9, 0.55, 0.996, 3), _s(0.095 * i), 0.35 + 0.03 * i)
				Synth.mische(out, Synth.glocke(float(leiter[i]) * 2.0, 0.6, 0.5), _s(0.095 * i + 0.03), 0.12)
			Synth.mische(out, _schwellen(1.0, saat), 0, 0.35)
			for f: float in [587.3, 740.0, 880.0, 1174.7]:
				Synth.mische(out, Synth.glocke(f, 1.7, 1.2), _s(0.98), 0.4)
				Synth.mische(out, Synth.streicher(f * 0.5, 1.1, 0.4, 0.15, 0.6), _s(0.95), 0.22)
			Synth.mische(out, Synth.schlag("pauke"), _s(0.98), 0.7)
		"beschwoerung":
			# Wirbelndes Wasser, dann drei Glockenschläge.
			out = Synth.leer(2.2)
			Synth.mische(out, _schwellen(0.8, saat), 0, 0.5)
			for i in 9:
				Synth.mische(out, _tropfen(480.0 + 130.0 * i), _s(0.075 * i), 0.3)
			for i in 3:
				var f: float = [784.0, 987.8, 1174.7][i]
				Synth.mische(out, Synth.glocke(f, 1.3, 1.0), _s(0.75 + 0.14 * i), 0.55)
				Synth.mische(out, Synth.zupf(f * 0.5, 0.9, 0.5, 0.996, 8), _s(0.75 + 0.14 * i), 0.5)
		"ui_klick":
			out = Synth.holz(698.5, 0.11, 0.6)
		"ui_kauf":
			out = Synth.leer(0.5)
			Synth.mische(out, Synth.holz(523.3, 0.2, 0.6), 0, 0.7)
			Synth.mische(out, Synth.glocke(1318.5, 0.35, 0.4), _s(0.06), 0.7)
			Synth.mische(out, Synth.glocke(1976.0, 0.35, 0.4), _s(0.12), 0.6)
		"ui_fehler":
			out = Synth.leer(0.4)
			Synth.mische(out, Synth.holz(220.0, 0.18, 0.5), 0, 0.8)
			Synth.mische(out, Synth.holz(185.0, 0.22, 0.5), _s(0.13), 0.9)
		"ui_zurueck":
			out = Synth.leer(0.24)
			Synth.mische(out, Synth.holz(587.3, 0.12, 0.4), 0, 0.7)
			Synth.mische(out, Synth.holz(440.0, 0.16, 0.4), _s(0.07), 0.7)
		"ui_muenzen":
			out = Synth.leer(0.7)
			var rng := RandomNumberGenerator.new()
			rng.seed = saat
			for i in 7:
				Synth.mische(out, Synth.glocke(rng.randf_range(2100.0, 3300.0), 0.25, 0.25), _s(0.05 * i + rng.randf() * 0.02), rng.randf_range(0.4, 0.7))
		"ui_level":
			out = Synth.leer(0.8)
			for i in 3:
				Synth.mische(out, Synth.zupf([587.3, 740.0, 880.0][i], 0.5, 0.6, 0.994, 6), _s(0.08 * i), 0.7)
			Synth.mische(out, Synth.glocke(1760.0, 0.55, 0.6), _s(0.22), 0.45)
		"vogel":
			out = Synth.vogel(variante)
		"faehigkeit_moosling", "faehigkeit_moosling_gross", "faehigkeit_rankling", "faehigkeit_rankling_gross":
			out = _wurzeln(name.ends_with("_gross"), saat)
		"faehigkeit_glutfunk", "faehigkeit_zunderling":
			out = Synth.leer(1.1)
			Synth.mische(out, _wisch(0.5, 400.0, 2800.0, saat, 1.1), 0, 1.0)
			Synth.mische(out, _fauchen(0.8, saat + 1), _s(0.12), 0.8)
			Synth.mische(out, _knistern(0.8, saat + 2, 130), _s(0.2), 0.7)
			Synth.mische(out, Synth.gleitton(0.35, 260.0, 70.0, 14.0, 9.0), _s(0.2), 0.9)
		"faehigkeit_glutfunk_gross", "faehigkeit_zunderling_gross":
			# Das Sonnenheulen: ein Ruf, der aufsteigt und absinkt, darunter Feuer.
			out = Synth.leer(2.2)
			Synth.mische(out, _heulen(1.7, 330.0, 660.0), 0, 0.9)
			Synth.mische(out, _heulen(1.6, 247.0, 494.0), _s(0.1), 0.5)
			Synth.mische(out, _fauchen(1.5, saat), _s(0.35), 0.7)
			Synth.mische(out, _knistern(1.5, saat + 1, 240), _s(0.4), 0.6)
			Synth.mische(out, Synth.schlag("pauke"), _s(0.45), 0.7)
		"faehigkeit_troepfling", "faehigkeit_troepfling_gross", "faehigkeit_frostling", "faehigkeit_frostling_gross":
			out = _flut(name.ends_with("_gross"), saat)
		"faehigkeit_kiesling", "faehigkeit_kiesling_gross", "faehigkeit_bernling", "faehigkeit_bernling_gross":
			out = _beben(name.ends_with("_gross"), saat)
		"faehigkeit_zirpel", "faehigkeit_falkling":
			out = Synth.leer(1.0)
			for i in 4:
				Synth.mische(out, _blitz(saat + i), _s(0.13 * i), 1.0 - 0.12 * i)
				Synth.mische(out, _zapp(0.16, 130.0 + 40.0 * i, saat + 10 + i), _s(0.13 * i + 0.02), 0.6)
		"faehigkeit_zirpel_gross", "faehigkeit_falkling_gross":
			# Der Donnerchor: ein Einschlag, dann rollt es.
			out = Synth.leer(2.4)
			Synth.mische(out, _blitz(saat), 0, 1.0)
			Synth.mische(out, _blitz(saat + 5), _s(0.09), 0.7)
			Synth.mische(out, _donner(2.0, saat + 1), _s(0.08), 1.1)
			for i in 3:
				var chor := Synth.gleitton(0.07, 2500.0 + 500.0 * i, 3900.0 + 500.0 * i, 30.0, 18.0)
				Synth.rampen(chor, 0.004, 0.02)
				Synth.mische(out, chor, _s(0.35 + 0.18 * i), 0.35)
		"faehigkeit_pusteling", "faehigkeit_glimmer":
			out = Synth.leer(1.4)
			var pollen: Array = [1174.7, 1318.5, 1568.0, 1760.0, 2349.3]
			for i in pollen.size():
				Synth.mische(out, Synth.glocke(pollen[i], 0.8, 0.7), _s(0.09 * i), 0.5)
			Synth.mische(out, _wisch(0.9, 2000.0, 6000.0, saat, 1.0), 0, 0.3)
		"faehigkeit_pusteling_gross", "faehigkeit_glimmer_gross":
			# Die Sternenblüte: ein leuchtender Akkord, der aufgeht.
			out = Synth.leer(2.4)
			for f: float in [293.7, 370.0, 440.0, 587.3]:
				Synth.mische(out, Synth.streicher(f, 1.5, 0.45, 0.45, 0.8), 0, 0.3)
			var sterne: Array = [1174.7, 1480.0, 1760.0, 2349.3, 1760.0, 2960.0, 2349.3, 3520.0]
			for i in sterne.size():
				Synth.mische(out, Synth.glocke(sterne[i], 1.0, 0.9), _s(0.12 * i + 0.1), 0.35)
		"faehigkeit_wolkling", "faehigkeit_wolkling_gross":
			var gross := name.ends_with("_gross")
			out = Synth.leer(2.0 if gross else 1.2)
			Synth.mische(out, _wisch(1.5 if gross else 0.95, 450.0, 3400.0, saat, 0.9), 0, 0.9)
			var noten: Array = [587.3, 784.0, 987.8, 1174.7, 1568.0]
			for i in (5 if gross else 3):
				Synth.mische(out, Synth.floete(noten[i], 0.24), _s(0.11 * i), 0.5)
			if gross:
				Synth.mische(out, _blitz(saat + 3), _s(0.35), 0.85)
				Synth.mische(out, _donner(1.4, saat + 5), _s(0.38), 0.75)
		"faehigkeit_pilzling", "faehigkeit_pilzling_gross":
			var gross := name.ends_with("_gross")
			out = Synth.leer(2.1 if gross else 1.3)
			var pilze: Array = [293.7, 349.2, 440.0, 523.3, 659.3, 880.0]
			for i in (6 if gross else 4):
				Synth.mische(out, Synth.holz(pilze[i], 0.3, 0.75), _s(0.11 * i), 0.65)
				Synth.mische(out, Synth.glocke(float(pilze[i]) * 2.0, 0.55, 0.45), _s(0.11 * i + 0.04), 0.3)
			Synth.mische(out, _rascheln(1.4 if gross else 0.85, saat + 1), _s(0.1), 0.55)
		"faehigkeit_leuchtling", "faehigkeit_leuchtling_gross":
			var gross := name.ends_with("_gross")
			out = Synth.leer(2.2 if gross else 1.3)
			var mond: Array = [659.3, 880.0, 1108.7, 1318.5, 1760.0, 2217.5]
			for i in (6 if gross else 4):
				Synth.mische(out, Synth.zupf(mond[i], 0.7, 0.55, 0.995, saat + i), _s(0.095 * i), 0.55)
				Synth.mische(out, Synth.glocke(float(mond[i]) * 1.5, 0.75, 0.6), _s(0.095 * i + 0.03), 0.4)
			if gross:
				Synth.mische(out, _schwellen(0.8, saat), 0, 0.35)
		"faehigkeit_perling", "faehigkeit_perling_gross":
			var gross := name.ends_with("_gross")
			out = _flut(gross, saat + 7)
			for i in (5 if gross else 3):
				Synth.mische(out, Synth.glocke(880.0 + 220.0 * i, 0.6, 0.5), _s(0.13 * i + 0.12), 0.38)
		"faehigkeit_kristalling", "faehigkeit_kristalling_gross":
			var gross := name.ends_with("_gross")
			out = Synth.leer(2.2 if gross else 1.35)
			Synth.mische(out, _donner(1.6 if gross else 0.9, saat + 2), 0, 0.65)
			var kristalle: Array = [1046.5, 1318.5, 1568.0, 2093.0, 2637.0, 3136.0]
			for i in (6 if gross else 4):
				Synth.mische(out, Synth.glocke(kristalle[i], 0.75, 0.65), _s(0.09 * i + 0.04), 0.5)
			if gross:
				Synth.mische(out, Synth.schlag("pauke"), 0, 0.85)
		"faehigkeit_flammling":
			out = Synth.leer(1.3)
			Synth.mische(out, _heulen(0.75, 523.3, 987.8), 0, 0.65)
			Synth.mische(out, _fauchen(0.95, saat + 1), _s(0.1), 0.75)
			Synth.mische(out, _knistern(0.95, saat + 2, 120), _s(0.14), 0.65)
		"faehigkeit_flammling_gross":
			out = Synth.leer(2.3)
			Synth.mische(out, _heulen(1.35, 587.3, 1174.7), 0, 0.75)
			Synth.mische(out, _fauchen(1.6, saat), _s(0.2), 0.7)
			Synth.mische(out, _knistern(1.6, saat + 1, 200), _s(0.25), 0.55)
			for i in 4:
				Synth.mische(out, Synth.glocke([880.0, 1174.7, 1480.0, 1760.0][i], 0.9, 0.7), _s(0.3 + 0.14 * i), 0.35)
			Synth.mische(out, Synth.schlag("pauke"), _s(0.32), 0.75)
		"faehigkeit_standard", "faehigkeit_standard_gross":
			out = Synth.leer(1.2)
			for i in 4:
				Synth.mische(out, Synth.zupf(330.0 * pow(1.26, i), 0.7, 0.7, 0.994, 12), _s(0.08 * i), 0.7)
			if name.ends_with("_gross"):
				Synth.mische(out, Synth.schlag("pauke"), _s(0.3), 0.8)
		"bereit":
			# Leises Glöckchen: eine Fähigkeit ist wieder da.
			out = Synth.leer(0.6)
			Synth.mische(out, Synth.glocke(2349.3, 0.45, 0.5), 0, 0.7)
			Synth.mische(out, Synth.glocke(3136.0, 0.45, 0.5), _s(0.08), 0.5)
		"kampfhorn":
			# Frühstart: zwei Hornstöße im Quintsprung über Trommelschlägen.
			out = Synth.leer(1.6)
			Synth.mische(out, _horn(146.8, 0.22), 0, 0.9)
			Synth.mische(out, _horn(220.0, 0.8), _s(0.27), 1.0)
			Synth.mische(out, _horn(293.7, 0.8), _s(0.27), 0.5)
			Synth.mische(out, Synth.schlag("dum"), 0, 0.8)
			Synth.mische(out, Synth.schlag("pauke"), _s(0.27), 0.8)
		"schild_bricht":
			out = Synth.leer(0.6)
			var rng := RandomNumberGenerator.new()
			rng.seed = saat
			for i in 12:
				Synth.mische(out, Synth.glocke(rng.randf_range(2200.0, 4800.0), 0.22, 0.2), _s(rng.randf() * 0.09), rng.randf_range(0.2, 0.55))
			Synth.mische(out, _blitz(saat), 0, 0.6)
			Synth.mische(out, _wisch(0.35, 5000.0, 1200.0, saat + 1, 1.3), 0, 0.5)
		"schild_neu":
			out = Synth.leer(0.55)
			Synth.mische(out, Synth.gleitton(0.45, 420.0, 1250.0, 6.0, 4.0), 0, 0.5)
			Synth.mische(out, _schwellen(0.3, saat), 0, 0.4)
		"heilung":
			out = Synth.leer(0.55)
			var grund := 880.0 if variante == 0 else 987.8
			Synth.mische(out, Synth.glocke(grund, 0.35, 0.4), 0, 0.5)
			Synth.mische(out, Synth.glocke(grund * 1.335, 0.35, 0.4), _s(0.11), 0.6)
		"teilung":
			# Ein feuchtes Zerplatzen in drei Fetzen.
			out = Synth.leer(0.55)
			Synth.mische(out, _wisch(0.2, 900.0, 250.0, saat, 1.8), 0, 0.8)
			for i in 3:
				var fetzen := Synth.gleitton(0.12, 170.0 + 60.0 * i + 25.0 * variante, 620.0 + 90.0 * i, 26.0, 24.0)
				Synth.rampen(fetzen, 0.003, 0.03)
				Synth.mische(out, fetzen, _s(0.06 + 0.08 * i), 0.7)
		"sprint":
			out = _wisch(0.26, 700.0, 3400.0, saat, 1.6)
		"boss_phase":
			# Der Nebelfürst bäumt sich auf: reibende Halbtöne, Pauken, ein fallender Sog.
			out = Synth.leer(2.6)
			Synth.mische(out, _horn(73.4, 1.6), 0, 1.0)
			Synth.mische(out, _horn(77.8, 1.6), _s(0.05), 0.7)
			Synth.mische(out, _horn(146.8, 0.4), _s(0.5), 0.6)
			Synth.mische(out, _horn(155.6, 0.9), _s(0.95), 0.7)
			Synth.mische(out, Synth.schlag("pauke"), 0, 1.0)
			Synth.mische(out, Synth.schlag("pauke"), _s(0.5), 0.8)
			Synth.mische(out, Synth.schlag("pauke"), _s(0.95), 1.0)
			Synth.mische(out, _wisch(1.6, 3000.0, 150.0, saat, 0.7), _s(0.3), 0.5)
		"boss_ruft":
			out = Synth.leer(1.4)
			Synth.mische(out, _schwellen(0.5, saat), 0, 0.5)
			Synth.mische(out, _horn(98.0, 0.5), _s(0.2), 0.6)
			for i in 3:
				Synth.mische(out, Synth.glocke([311.1, 293.7, 233.1][i], 0.8, 0.6), _s(0.45 + 0.14 * i), 0.45)
		"nebelhauch":
			out = Synth.leer(2.0)
			Synth.mische(out, _wisch(1.9, 1500.0, 260.0, saat, 1.1), 0, 1.0)
			Synth.mische(out, _wisch(1.5, 3200.0, 700.0, saat + 1, 0.8), _s(0.15), 0.45)
			var tief := Synth.gleitton(1.6, 130.0, 58.0, 1.6, 1.6)
			Synth.huelle(tief, 0.4, 0.9, 0.7)
			Synth.mische(out, tief, _s(0.1), 0.45)
		"quelle_heil":
			out = Synth.leer(1.6)
			for i in 5:
				Synth.mische(out, _tropfen(620.0 + 190.0 * i), _s(0.07 * i), 0.45)
			for f: float in [587.3, 880.0, 1480.0]:
				Synth.mische(out, Synth.glocke(f, 1.1, 0.9), _s(0.34), 0.4)
		"ui_tau":
			out = Synth.leer(0.22)
			Synth.mische(out, _tropfen(1350.0 + 180.0 * variante), 0, 0.8)
			Synth.mische(out, Synth.glocke(2700.0 + 360.0 * variante, 0.18, 0.15), _s(0.02), 0.25)
		_:
			push_error("Unbekannter Klang: " + name)
			out = Synth.leer(0.05)
	Synth.rampen(out, 0.001, 0.015)
	var spitzen: Array = liste().get(name, [1, 0.4])
	Synth.normiere(out, float(spitzen[1]))
	return out


static func _s(sekunden: float) -> int:
	return int(sekunden * Synth.RATE)


## Luftzug: Rauschen durch ein wanderndes Bandfilter.
static func _wisch(sekunden: float, von: float, nach: float, saat: int, guete: float) -> PackedFloat32Array:
	var out := Synth.rauschen(sekunden, saat)
	var tief := 0.0
	var band := 0.0
	var daempf := 1.0 / maxf(guete, 0.3)
	var n := out.size()
	var f := 0.0
	for i in n:
		if (i & 31) == 0:
			var u := float(i) / float(n)
			f = 2.0 * sin(PI * minf(von * pow(nach / von, u), Synth.RATE * 0.16) / Synth.RATE)
		tief += f * band
		var hoch := out[i] - tief - daempf * band
		band += f * hoch
		out[i] = band * sin(PI * pow(float(i) / float(n), 0.6))
	return out


## Viele winzige Knackser (Feuer, Geröll, Funken), zum Ende hin dünner.
static func _knistern(sekunden: float, saat: int, anzahl: int, freq: float = 2600.0) -> PackedFloat32Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	var out := Synth.leer(sekunden)
	var n := out.size()
	for k in anzahl:
		var ab := int(pow(rng.randf(), 1.7) * float(n - 200))
		var amp := rng.randf_range(0.2, 1.0) * (1.0 - float(ab) / float(n))
		var laenge := rng.randi_range(12, 90)
		for i in laenge:
			out[ab + i] += (rng.randf() * 2.0 - 1.0) * amp * (1.0 - float(i) / float(laenge))
	Synth.filter(out, "band", freq, 0.8)
	Synth.skaliere(out, 1.8)
	return out


static func _rascheln(sekunden: float, saat: int) -> PackedFloat32Array:
	var out := _knistern(sekunden, saat, 70, 3200.0)
	Synth.huelle(out, 0.02, sekunden * 0.3, sekunden * 0.7)
	return out


static func _tropfen(freq: float) -> PackedFloat32Array:
	var out := Synth.gleitton(0.09, freq, freq * 1.7, 30.0, 34.0)
	Synth.rampen(out, 0.003, 0.02)
	return out


## Elektrisches Britzeln: rechteckig moduliertes Rauschen über einem Brummen.
static func _zapp(sekunden: float, freq: float, saat: int) -> PackedFloat32Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	var out := Synth.leer(sekunden)
	var phase := 0.0
	for i in out.size():
		var t := float(i) / Synth.RATE
		phase += freq * (1.0 + 0.3 * sin(TAU * 37.0 * t)) / Synth.RATE
		var rechteck := 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
		out[i] = rechteck * (0.45 + 0.55 * rng.randf()) * exp(-t * 11.0)
	Synth.filter(out, "tief", 4200.0)
	Synth.rampen(out, 0.002, 0.03)
	return out


## Anschwellendes Rauschen als Anlauf vor Verwandlung und Beschwörung.
static func _schwellen(sekunden: float, saat: int) -> PackedFloat32Array:
	var out := Synth.rauschen(sekunden + 0.2, saat)
	Synth.filter(out, "band", 2800.0, 0.7)
	var n := out.size()
	var spitze := int(sekunden * Synth.RATE)
	for i in n:
		var e := pow(float(i) / float(spitze), 2.2) if i < spitze else 1.0 - float(i - spitze) / float(n - spitze)
		out[i] *= e
	return out


static func _wurzeln(gross: bool, saat: int) -> PackedFloat32Array:
	var out := Synth.leer(2.2 if gross else 1.2)
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	# Knarrendes Holz, das sich immer schneller windet.
	var t := 0.0
	var abstand := 0.13
	for i in (18 if gross else 9):
		Synth.mische(out, Synth.holz(rng.randf_range(110.0, 250.0), 0.2, 0.9), _s(t), rng.randf_range(0.4, 0.9))
		t += abstand
		abstand *= 0.88
	Synth.mische(out, _rascheln(1.6 if gross else 0.9, saat + 1), _s(0.1), 0.8)
	Synth.mische(out, Synth.gleitton(0.5, 120.0, 55.0, 6.0, 5.0), _s(0.3), 0.8)
	if gross:
		Synth.mische(out, Synth.schlag("pauke"), _s(t), 1.0)
		Synth.mische(out, _rascheln(0.7, saat + 2), _s(t), 1.0)
		Synth.mische(out, Synth.holz(98.0, 0.7, 1.0), _s(t), 1.0)
	return out


static func _flut(gross: bool, saat: int) -> PackedFloat32Array:
	var lang := 2.1 if gross else 1.3
	var out := Synth.leer(lang)
	Synth.mische(out, _wisch(lang * 0.55, 250.0, 2200.0, saat, 0.8), 0, 0.8)
	Synth.mische(out, _wisch(lang * 0.6, 2000.0, 280.0, saat + 1, 0.7), _s(lang * 0.38), 1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	for i in (26 if gross else 12):
		Synth.mische(out, _tropfen(rng.randf_range(350.0, 1300.0)), _s(lang * 0.2 + rng.randf() * lang * 0.65), rng.randf_range(0.15, 0.45))
	if gross:
		var grollen := _donner(1.6, saat + 2)
		Synth.mische(out, grollen, _s(0.3), 0.6)
		Synth.mische(out, Synth.glocke(880.0, 1.0, 0.8), _s(0.8), 0.3)
	return out


static func _beben(gross: bool, saat: int) -> PackedFloat32Array:
	var lang := 2.3 if gross else 1.4
	var out := Synth.leer(lang)
	Synth.mische(out, _donner(lang - 0.1, saat), 0, 0.9)
	for i in (5 if gross else 3):
		var stoss := Synth.gleitton(0.4, 120.0, 42.0, 14.0, 9.0)
		Synth.mische(out, stoss, _s(0.22 * i), 1.0 - 0.1 * i)
		Synth.mische(out, _knistern(0.3, saat + i, 30, 900.0), _s(0.22 * i + 0.02), 0.8)
	if gross:
		Synth.mische(out, Synth.schlag("pauke"), 0, 1.0)
		Synth.mische(out, _knistern(1.4, saat + 9, 160, 1600.0), _s(0.6), 1.2)
	return out


## Tiefes Rollen mit unruhiger Lautstärke (Donner, Geröll, Wassermassen).
static func _donner(sekunden: float, saat: int) -> PackedFloat32Array:
	var out := Synth.rauschen(sekunden, saat)
	Synth.filter(out, "tief", 190.0, 0.9)
	var rng := RandomNumberGenerator.new()
	rng.seed = saat + 1
	var ziel := 1.0
	var laut := 0.0
	var n := out.size()
	for i in n:
		if i % 1600 == 0:
			ziel = rng.randf_range(0.35, 1.0)
		laut += (ziel - laut) * 0.002
		var u := float(i) / float(n)
		out[i] *= laut * minf(u * 14.0, 1.0) * (1.0 - u) * 4.5
	return out


## Fauchen einer Flamme: helles Rauschen mit Flattern.
static func _fauchen(sekunden: float, saat: int) -> PackedFloat32Array:
	var out := Synth.rauschen(sekunden, saat)
	Synth.filter(out, "band", 700.0, 0.6)
	for i in out.size():
		var t := float(i) / Synth.RATE
		out[i] *= 1.0 + 0.45 * sin(TAU * 23.0 * t) * sin(TAU * 7.0 * t)
	Synth.huelle(out, sekunden * 0.25, sekunden * 0.45, sekunden * 0.55)
	return out


## Heulruf: ein Ton, der hochzieht, steht und abfällt, mit Vibrato.
static func _heulen(sekunden: float, von: float, hoch: float) -> PackedFloat32Array:
	var out := Synth.leer(sekunden)
	var phase := 0.0
	for i in out.size():
		var u := float(i) / float(out.size())
		var f := lerpf(von, hoch, smoothstep(0.0, 0.3, u)) if u < 0.65 else lerpf(hoch, von * 1.15, (u - 0.65) / 0.35)
		phase += f * (1.0 + 0.012 * sin(TAU * 6.0 * u * sekunden)) / Synth.RATE
		var w := TAU * phase
		out[i] = (sin(w) + 0.4 * sin(2.0 * w) + 0.18 * sin(3.0 * w)) * minf(u * 9.0, 1.0) * minf((1.0 - u) * 4.0, 1.0)
	Synth.filter(out, "tief", 2600.0)
	return out


static func _horn(freq: float, dauer: float) -> PackedFloat32Array:
	var out := Synth.streicher(freq, dauer, 0.45, 0.05, 0.18)
	for i in out.size():
		var t := float(i) / Synth.RATE
		var e := minf(t / 0.05, 1.0) * clampf((dauer + 0.18 - t) / 0.18, 0.0, 1.0)
		out[i] += (sin(TAU * freq * t) * 0.3 + sin(TAU * freq * 2.0 * t) * 0.22 + sin(TAU * freq * 3.0 * t) * 0.1) * e
	return out


## Scharfer Knall eines Blitzes.
static func _blitz(saat: int) -> PackedFloat32Array:
	var out := Synth.rauschen(0.16, saat)
	Synth.filter(out, "hoch", 1800.0)
	for i in out.size():
		var t := float(i) / Synth.RATE
		out[i] *= exp(-t * 45.0) * 1.4
	Synth.rampen(out, 0.0005, 0.02)
	return out


## Dasselbe Intervall taucht im kurzen Angriff und in der langen Antwort wieder auf.
static func _ruf(name: String, variante: int, saat: int, grundton: float, folge: Array) -> PackedFloat32Array:
	var zauber := name.begins_with("faehigkeit")
	var gross := name.ends_with("_gross")
	var hit := name.begins_with("einschlag")
	var out := Synth.leer((1.37 if gross else 1.08) if zauber else 0.39)
	var motif := 4 if gross else (3 if zauber else 1)
	for i in motif:
		var f := grundton * float(folge[i]) * (1.0 + variante * 0.04) * (0.667 if hit else 1.0)
		var timbre: PackedFloat32Array
		match name.get_slice("_", 1):
			"klettling": timbre = _rascheln(0.32, saat)
			"russling": timbre = _knistern(0.32, saat, 38)
			"wogling": timbre = _tropfen(f)
			"schuerfling": timbre = Synth.holz(f, 0.26, 0.8)
			"segling": timbre = _wisch(0.31, 2400.0, 360.0, saat, 0.92)
			"taktling": timbre = Synth.glocke(f, 0.53, 0.38)

			_: timbre = Synth.leer(0.2)
		Synth.mische(out, timbre, _s(0.127 * i), 0.82)
		Synth.mische(out, Synth.zupf(f, 0.29, 0.71, 0.986, saat + i), _s(0.127 * i + 0.026), 0.58)
		if zauber:
			Synth.mische(out, Synth.glocke(f * 2.0, 0.66, 0.43), _s(0.127 * i + 0.065), 0.35)
	if hit or gross:
		Synth.mische(out, Synth.gleitton(0.3, grundton * 1.25, grundton * 0.45, 28.0, 9.0), _s(0.052), 0.53)
	return out
