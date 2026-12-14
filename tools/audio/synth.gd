extends RefCounted
## Bausteine der Klangerzeugung: Puffer, Filter, Instrumente, Hall und Pegel.
## Alles ist rein rechnerisch (gleiche Eingabe, gleiches Ergebnis), mono als PackedFloat32Array.
## Stereo entsteht erst beim Zusammenmischen als Paar [links, rechts].

const RATE := 32000


# ---------- Puffer ----------

static func leer(sekunden: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(sekunden * RATE))
	return out


## Addiert `quelle` ab Sample `ab` in `ziel`. `rund` legt den Überhang an den Anfang (nahtlose Schleifen).
static func mische(ziel: PackedFloat32Array, quelle: PackedFloat32Array, ab: int, gain: float = 1.0, rund: bool = false) -> void:
	var n := ziel.size()
	if n == 0:
		return
	for i in quelle.size():
		var k := ab + i
		if k >= n:
			if not rund:
				return
			k %= n
		ziel[k] += quelle[i] * gain


static func spitze(puffer: PackedFloat32Array) -> float:
	var s := 0.0
	for v in puffer:
		s = maxf(s, absf(v))
	return s


static func rms(puffer: PackedFloat32Array) -> float:
	var summe := 0.0
	for v in puffer:
		summe += v * v
	return sqrt(summe / float(maxi(puffer.size(), 1)))


static func skaliere(puffer: PackedFloat32Array, gain: float) -> void:
	for i in puffer.size():
		puffer[i] *= gain


static func normiere(puffer: PackedFloat32Array, ziel_spitze: float) -> void:
	var s := spitze(puffer)
	if s > 0.000001:
		skaliere(puffer, ziel_spitze / s)


## Kurze Rampen an beiden Enden, damit nichts knackt.
static func rampen(puffer: PackedFloat32Array, ein_s: float = 0.002, aus_s: float = 0.01) -> void:
	var n := puffer.size()
	var ein := mini(int(ein_s * RATE), n)
	for i in ein:
		puffer[i] *= float(i) / float(ein)
	var aus := mini(int(aus_s * RATE), n)
	for i in aus:
		puffer[n - 1 - i] *= float(i) / float(aus)


## Macht aus einem längeren Rauschpuffer eine nahtlose Schleife: Der Überhang wird in den Anfang geblendet.
static func schleife(puffer: PackedFloat32Array, ueberhang_s: float) -> PackedFloat32Array:
	var u := int(ueberhang_s * RATE)
	var n := puffer.size() - u
	var out := puffer.slice(0, n)
	for i in u:
		var t := float(i) / float(u)
		out[i] = puffer[i] * sin(t * PI * 0.5) + puffer[n + i] * cos(t * PI * 0.5)
	return out


# ---------- Quellen und Filter ----------

static func rauschen(sekunden: float, saat: int) -> PackedFloat32Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = saat
	var out := leer(sekunden)
	for i in out.size():
		out[i] = rng.randf() * 2.0 - 1.0
	return out


## Sinus mit gleitender Frequenz (f0 -> f1, exponentiell mit `tempo`) und exponentiellem Abklingen.
static func gleitton(sekunden: float, f0: float, f1: float, tempo: float, abkling: float) -> PackedFloat32Array:
	var out := leer(sekunden)
	var phase := 0.0
	for i in out.size():
		var t := float(i) / RATE
		phase += (f1 + (f0 - f1) * exp(-t * tempo)) / RATE
		out[i] = sin(TAU * phase) * exp(-t * abkling)
	return out


## Zweipoliges Filter (RBJ). `art`: "tief", "hoch" oder "band".
static func filter(puffer: PackedFloat32Array, art: String, freq: float, guete: float = 0.707) -> void:
	var w0 := TAU * clampf(freq, 20.0, RATE * 0.45) / RATE
	var alpha := sin(w0) / (2.0 * guete)
	var c := cos(w0)
	var a0 := 1.0 + alpha
	var b0 := 0.0
	var b1 := 0.0
	var b2 := 0.0
	match art:
		"tief":
			b0 = (1.0 - c) * 0.5 / a0
			b1 = (1.0 - c) / a0
			b2 = b0
		"hoch":
			b0 = (1.0 + c) * 0.5 / a0
			b1 = -(1.0 + c) / a0
			b2 = b0
		_:
			b0 = alpha / a0
			b2 = -alpha / a0
	var a1 := -2.0 * c / a0
	var a2 := (1.0 - alpha) / a0
	var x1 := 0.0
	var x2 := 0.0
	var y1 := 0.0
	var y2 := 0.0
	for i in puffer.size():
		var x := puffer[i]
		var y := b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
		x2 = x1
		x1 = x
		y2 = y1
		y1 = y
		puffer[i] = y


## Klangbild: hebt alles über `grenze_hz` um `staerke` an und nimmt Tiefstes unter `tief_hz` weg, das kleine
## Lautsprecher ohnehin nicht wiedergeben. `rund` spielt die Filter am Ende vor (für Schleifen).
static func entzerre(puffer: PackedFloat32Array, staerke: float, grenze_hz: float, tief_hz: float, rund: bool) -> void:
	var g := 1.0 - exp(-TAU * grenze_hz / RATE)
	var h := 1.0 - exp(-TAU * tief_hz / RATE)
	var lp := 0.0
	var tp := 0.0
	var n := puffer.size()
	if rund:
		for i in range(maxi(n - RATE, 0), n):
			lp += g * (puffer[i] - lp)
			tp += h * (puffer[i] - tp)
	for i in n:
		var x := puffer[i]
		lp += g * (x - lp)
		tp += h * (x - tp)
		puffer[i] = x - tp + staerke * (x - lp)


## Hüllkurve: Anstieg, Halten, weicher Abfall.
static func huelle(puffer: PackedFloat32Array, anstieg_s: float, halten_s: float, abfall_s: float) -> void:
	for i in puffer.size():
		var t := float(i) / RATE
		var e := minf(t / maxf(anstieg_s, 0.0005), 1.0)
		if t > halten_s:
			e *= maxf(0.0, 1.0 - (t - halten_s) / maxf(abfall_s, 0.0005))
		puffer[i] *= e * e * (3.0 - 2.0 * e)


# ---------- Instrumente ----------

## Gedämpfter Teilton ohne sin() je Sample (Drehzeiger), wird addiert.
static func teilton(puffer: PackedFloat32Array, freq: float, amp: float, abkling: float, versatz: int = 0) -> void:
	if freq >= RATE * 0.45:
		return
	var w := TAU * freq / RATE
	var c := cos(w)
	var s := sin(w)
	var x := 1.0
	var y := 0.0
	var a := amp
	var dec := exp(-abkling / RATE)
	var ende := puffer.size()
	if abkling > 0.0 and amp > 0.0003:
		ende = mini(ende, versatz + int(log(amp / 0.0003) / abkling * RATE) + 1)
	for i in range(versatz, ende):
		puffer[i] += a * y
		var nx := x * c - y * s
		y = x * s + y * c
		x = nx
		a *= dec


## Gezupfte Saite (Karplus-Strong mit Allpass-Stimmung): Laute, Harfe, Zupfbass.
## `hell` 0..1 bestimmt den Anschlag, `halt` das Ausschwingen.
static func zupf(freq: float, sekunden: float, hell: float = 0.5, halt: float = 0.996, saat: int = 1) -> PackedFloat32Array:
	var out := leer(sekunden)
	var glatt := lerpf(0.45, 0.12, clampf(hell, 0.0, 1.0))
	var soll := float(RATE) / maxf(30.0, freq) - glatt
	var laenge := maxi(4, int(floor(soll - 0.5)))
	var frac := soll - float(laenge)
	var ap := (1.0 - frac) / (1.0 + frac)
	var ring := PackedFloat32Array()
	ring.resize(laenge)
	var rng := RandomNumberGenerator.new()
	rng.seed = saat + int(freq * 10.0)
	var weich := 0.0
	var mittel := 0.0
	for i in laenge:
		weich = lerpf(weich, rng.randf() * 2.0 - 1.0, 0.3 + 0.6 * hell)
		var u := float(i) / float(laenge)
		var dreieck := u / 0.16 if u < 0.16 else (1.0 - u) / 0.84
		ring[i] = dreieck * 1.2 + weich * (0.2 + 0.5 * hell) * sin(u * PI)
		mittel += ring[i]
	mittel /= float(laenge)
	for i in laenge:
		ring[i] -= mittel
	var pos := 0
	var vorher := 0.0
	var z := 0.0
	for i in out.size():
		var x := ring[pos]
		var f := ((1.0 - glatt) * x + glatt * vorher) * halt
		vorher = x
		var y := ap * f + z
		z = f - ap * y
		ring[pos] = y
		pos += 1
		if pos >= laenge:
			pos = 0
		out[i] = y * 0.6
	rampen(out, 0.001, minf(0.12, sekunden * 0.3))
	return out


## Holzstab (Marimba, Klangholz): Grundton, gedehnte Obertöne, kurzer Schlägel.
static func holz(freq: float, sekunden: float = 0.7, haerte: float = 0.5) -> PackedFloat32Array:
	var out := leer(sekunden)
	var tempo := 6.0 + freq / 120.0
	teilton(out, freq, 0.6, tempo)
	teilton(out, freq * 3.93, 0.20 * haerte + 0.05, tempo * 3.0)
	teilton(out, freq * 9.6, 0.07 * haerte, tempo * 6.0)
	var klick := rauschen(0.008, int(freq) + 3)
	filter(klick, "band", minf(freq * 6.0, 6000.0), 1.2)
	mische(out, klick, 0, 0.35 * haerte)
	rampen(out, 0.0008, 0.03)
	return out


## Glocke mit unharmonischen Teiltönen. `lang` streckt das Nachklingen.
static func glocke(freq: float, sekunden: float = 1.6, lang: float = 1.0) -> PackedFloat32Array:
	var out := leer(sekunden)
	var d := 1.0 / maxf(lang, 0.05)
	teilton(out, freq, 0.42, 2.4 * d)
	teilton(out, freq * 1.004, 0.14, 2.0 * d)
	teilton(out, freq * 2.756, 0.17, 4.2 * d)
	teilton(out, freq * 5.404, 0.07, 7.5 * d)
	teilton(out, freq * 8.933, 0.025, 12.0 * d)
	rampen(out, 0.001, minf(0.2, sekunden * 0.3))
	return out


## Holzflöte: runder Ton mit Atem, Vibrato setzt später ein.
static func floete(freq: float, dauer: float, saat: int = 7) -> PackedFloat32Array:
	var ab := 0.14
	var out := leer(dauer + ab)
	var rng := RandomNumberGenerator.new()
	rng.seed = saat + int(freq)
	var atk := minf(0.07, dauer * 0.4 + 0.01)
	var phase := 0.0
	var vib := 0.0
	var b1 := 0.0
	var b2 := 0.0
	for i in out.size():
		var t := float(i) / RATE
		if (i & 31) == 0:
			vib = sin(TAU * 5.2 * t) * 0.005 * clampf((t - 0.18) / 0.4, 0.0, 1.0)
		phase += freq * (1.0 + vib) / RATE
		phase -= floorf(phase)
		var w := TAU * phase
		var ton := sin(w) + 0.22 * sin(2.0 * w) + 0.08 * sin(3.0 * w) + 0.025 * sin(4.0 * w)
		var r := rng.randf() * 2.0 - 1.0
		b1 = b1 * 0.55 + r * 0.45
		b2 = b2 * 0.9 + b1 * 0.1
		var atem := (b1 - b2) * (0.07 + 0.2 * exp(-t * 25.0))
		var e := minf(t / atk, 1.0)
		if t > dauer:
			e *= maxf(0.0, 1.0 - (t - dauer) / ab)
		out[i] = (ton * 0.42 + atem) * e * e * (3.0 - 2.0 * e)
	return out


## Verstimmte Sägezähne mit Tiefpass: `hell` und `atk` machen daraus Streicherteppich oder Horn.
static func streicher(freq: float, dauer: float, hell: float = 0.35, atk: float = 0.35, ab: float = 0.45) -> PackedFloat32Array:
	var out := leer(dauer + ab)
	var incs := [freq / RATE, freq * 1.0042 / RATE, freq * 0.9954 / RATE]
	var p0 := 0.0
	var p1 := 0.37
	var p2 := 0.71
	var d0: float = incs[0]
	var d1: float = incs[1]
	var d2: float = incs[2]
	var l1 := 0.0
	var l2 := 0.0
	var fc := minf(freq * (2.0 + 6.0 * hell), 7000.0)
	var g := 0.0
	var e := 0.0
	for i in out.size():
		var t := float(i) / RATE
		if (i & 63) == 0:
			var auf := clampf(t / (atk + 0.2), 0.0, 1.0)
			g = 1.0 - exp(-TAU * fc * (0.4 + 0.6 * auf) / RATE)
		p0 += d0
		p1 += d1
		p2 += d2
		p0 -= floorf(p0)
		p1 -= floorf(p1)
		p2 -= floorf(p2)
		l1 += g * ((p0 + p1 + p2) * 0.6667 - 1.0 - l1)
		l2 += g * (l1 - l2)
		e = minf(t / maxf(atk, 0.001), 1.0)
		if t > dauer:
			e *= maxf(0.0, 1.0 - (t - dauer) / ab)
		out[i] = l2 * e * e * (3.0 - 2.0 * e) * 0.7
	return out


## Trommel und Schlagwerk: "dum" (tief), "tak" (Rand), "rassel", "klapper" (Holzblock), "pauke".
static func schlag(art: String) -> PackedFloat32Array:
	match art:
		"tak":
			var r := rauschen(0.16, 11)
			filter(r, "band", 1900.0, 1.1)
			for i in r.size():
				r[i] *= exp(-float(i) / RATE * 38.0) * 1.3
			teilton(r, 390.0, 0.2, 40.0)
			rampen(r)
			return r
		"rassel":
			var r := rauschen(0.12, 23)
			filter(r, "hoch", 4500.0)
			huelle(r, 0.012, 0.02, 0.09)
			skaliere(r, 0.4)
			return r
		"klapper":
			return holz(830.0, 0.18, 0.7)
		"pauke":
			var p := gleitton(1.0, 120.0, 73.0, 18.0, 4.2)
			teilton(p, 109.0, 0.3, 6.0)
			var r := rauschen(0.06, 31)
			filter(r, "tief", 600.0)
			mische(p, r, 0, 0.5)
			rampen(p, 0.001, 0.1)
			return p
		_:
			var d := gleitton(0.45, 150.0, 68.0, 28.0, 10.0)
			var r := rauschen(0.04, 5)
			filter(r, "tief", 900.0)
			mische(d, r, 0, 0.45)
			rampen(d, 0.001, 0.05)
			return d


## Vogelruf aus gleitenden Sinustönen. `art` 0..3.
static func vogel(art: int) -> PackedFloat32Array:
	var out := leer(1.1)
	# [Start s, Dauer s, von Hz, nach Hz, Stärke]
	var rufe: Array = [
		[[0.0, 0.09, 2600.0, 3400.0, 1.0], [0.14, 0.09, 2700.0, 3500.0, 0.8], [0.28, 0.16, 3600.0, 2500.0, 0.9]],
		[[0.0, 0.22, 2100.0, 2150.0, 0.9], [0.30, 0.34, 1700.0, 1650.0, 1.0]],
		[[0.0, 0.05, 3800.0, 4300.0, 0.6], [0.08, 0.05, 3900.0, 4400.0, 0.7], [0.16, 0.05, 4000.0, 4500.0, 0.8], [0.24, 0.05, 3900.0, 4300.0, 0.6], [0.32, 0.12, 4200.0, 3100.0, 0.7]],
		[[0.0, 0.18, 1900.0, 2900.0, 0.8], [0.45, 0.12, 2900.0, 2400.0, 0.6], [0.62, 0.2, 2200.0, 3100.0, 0.7]],
	]
	for r: Array in rufe[art % rufe.size()]:
		var n := int(float(r[1]) * RATE)
		var ab := int(float(r[0]) * RATE)
		var phase := 0.0
		for i in n:
			var u := float(i) / float(n)
			phase += lerpf(float(r[2]), float(r[3]), u) * (1.0 + 0.012 * sin(TAU * 28.0 * u * float(r[1]))) / RATE
			if ab + i < out.size():
				out[ab + i] += sin(TAU * phase) * sin(PI * u) * float(r[4]) * 0.5
	return out


# ---------- Raum ----------

## Kleiner Hall (vier gedämpfte Kämme, zwei Allpässe) als Paar [links, rechts], nur der Hallanteil.
## `rund`: der Hall läuft über das Ende in den Anfang (für Schleifen).
static func hall(trocken: PackedFloat32Array, nachhall: float, rund: bool) -> Array:
	return [
		_hall_kanal(trocken, [1117, 1356, 1491, 1617], [556, 225], nachhall, rund),
		_hall_kanal(trocken, [1153, 1388, 1523, 1657], [579, 241], nachhall, rund),
	]


static func _hall_kanal(trocken: PackedFloat32Array, kaemme: Array, passe: Array, nachhall: float, rund: bool) -> PackedFloat32Array:
	var n := trocken.size()
	var out := PackedFloat32Array()
	out.resize(n)
	if n == 0:
		return out
	var durchlaeufe := 2 if rund else 1
	for laenge: int in kaemme:
		var ring := PackedFloat32Array()
		ring.resize(laenge)
		var rueck := pow(0.001, float(laenge) / (nachhall * RATE))
		var pos := 0
		var tief := 0.0
		for d in durchlaeufe:
			var letzter := d == durchlaeufe - 1
			for i in n:
				var y := ring[pos]
				tief = y * 0.7 + tief * 0.3
				ring[pos] = trocken[i] + tief * rueck
				pos += 1
				if pos == laenge:
					pos = 0
				if letzter:
					out[i] += y * 0.25
	for laenge: int in passe:
		var ring := PackedFloat32Array()
		ring.resize(laenge)
		var pos := 0
		for d in durchlaeufe:
			var letzter := d == durchlaeufe - 1
			# Im Vorlauf läuft nur das Ende mit, damit der Speicher gefüllt ist.
			var von := 0 if letzter else maxi(n - laenge * 8, 0)
			for i in range(von, n):
				var alt := ring[pos]
				var x := out[i]
				ring[pos] = x + alt * 0.5
				pos += 1
				if pos == laenge:
					pos = 0
				if letzter:
					out[i] = alt - x * 0.5
	return out


# ---------- Ausgabe ----------

## 16-Bit-WAV (unkomprimiert). `links` und `rechts` gleich lang; `rechts` leer ergibt Mono.
static func wav(links: PackedFloat32Array, rechts: PackedFloat32Array = PackedFloat32Array(), schleift: bool = false) -> AudioStreamWAV:
	var stereo := not rechts.is_empty()
	var kanaele := 2 if stereo else 1
	var n := links.size()
	var daten := PackedByteArray()
	daten.resize(n * 2 * kanaele)
	for i in n:
		daten.encode_s16(i * 2 * kanaele, clampi(int(roundf(links[i] * 32767.0)), -32767, 32767))
		if stereo:
			daten.encode_s16(i * 4 + 2, clampi(int(roundf(rechts[i] * 32767.0)), -32767, 32767))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = stereo
	w.data = daten
	if schleift:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = n
	return w
