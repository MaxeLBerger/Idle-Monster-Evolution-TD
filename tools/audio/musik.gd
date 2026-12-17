extends RefCounted
## Rechnet ein Stück aus stuecke.gd zu Stereo-Schichten.
## Schleifen werden rund gemischt (Ausklang und Hall laufen in den Anfang), darum gibt es keine Naht.

const Synth := preload("synth.gd")
const Stuecke := preload("stuecke.gd")

const NOTEN := {"c": 0, "d": 2, "e": 4, "f": 5, "g": 7, "a": 9, "b": 11}
## Spitze, die weder die Summe noch eine einzelne Schicht überschreiten darf.
const SPITZE_MAX := 0.84
const NACHHALL := 1.7


## "f#4" -> MIDI-Nummer (c4 = 60), -1 bei unlesbarem Namen.
static func midi(name: String) -> int:
	if name.length() < 2 or not NOTEN.has(name[0]):
		return -1
	var i := 1
	var vor := 0
	if name[i] == "#":
		vor = 1
		i += 1
	var okt := name.substr(i)
	if not okt.is_valid_int():
		return -1
	return 12 * (int(okt) + 1) + int(NOTEN[name[0]]) + vor


static func frequenz(m: int) -> float:
	return 440.0 * pow(2.0, (m - 69) / 12.0)


## Text mit Takten zu [Start, Länge, MIDI, Anschlag]. Fehler landen in `fehler`.
static func lies_noten(text: String, takt: int, fehler: Array) -> Array:
	var out: Array = []
	var pos := 0.0
	var takt_start := 0.0
	var nr := 1
	for tok: String in text.replace("\n", " ").replace("\t", " ").replace("|", " | ").split(" ", false):
		if tok == "|":
			if absf(pos - takt_start - takt) > 0.001:
				fehler.append("Takt %d hat %s statt %d Einheiten" % [nr, str(pos - takt_start), takt])
			takt_start = pos
			nr += 1
			continue
		var teile := tok.split(":")
		var laenge := float(teile[1]) if teile.size() > 1 else 1.0
		if teile[0] != "r":
			for name: String in teile[0].split("+"):
				var m := midi(name)
				if m < 0:
					fehler.append("Ton unlesbar: " + tok)
				else:
					out.append([pos, laenge, m, 0.85])
		pos += laenge
	if absf(pos - takt_start) > 0.001:
		fehler.append("Letzter Takt ist nicht abgeschlossen")
	return out


## Alle Ereignisse einer Spur: [Start in Einheiten, Länge, MIDI oder Schlagname, Anschlag].
static func ereignisse(stueck: Dictionary, spur: Dictionary, fehler: Array) -> Array:
	var takt: int = stueck["takt"]
	var akkorde: Array = stueck["akkorde"]
	var von: int = spur.get("von", 0)
	var bis: int = spur.get("bis", akkorde.size())
	var out: Array = []
	if spur.has("noten"):
		out = lies_noten(spur["noten"], takt, fehler)
		var zahl := String(spur["noten"]).count("|")
		if zahl != akkorde.size():
			fehler.append("%s/%s: %d Takte statt %d" % [stueck["id"], spur["instr"], zahl, akkorde.size()])
		return out.filter(func(e: Array) -> bool: return e[0] >= von * takt and e[0] < bis * takt)
	for t in range(von, mini(bis, akkorde.size())):
		var ab := float(t * takt)
		if spur.has("rhythmus"):
			for s: Array in spur["rhythmus"]:
				out.append([ab + float(s[0]), 1.0, String(s[1]), float(s[2])])
			continue
		if not Stuecke.AKKORDE.has(akkorde[t]):
			fehler.append("Akkord unbekannt: " + String(akkorde[t]))
			continue
		var a: Array = Stuecke.AKKORDE[akkorde[t]]
		var bass := midi(a[0])
		for m: Array in spur["muster"]:
			var toene: Array = []
			if m[1] is String:
				match m[1]:
					"b": toene = [bass]
					"b5": toene = [bass + 7]
					"b8": toene = [bass + 12]
					"*": toene = [midi(a[1]), midi(a[2]), midi(a[3])]
			else:
				var i: int = m[1]
				toene = [midi(a[1 + i % 3]) + 12 * int(i / 3.0)]
			for ton: int in toene:
				out.append([ab + float(m[0]), float(m[2]), ton, float(m[3])])
	return out


static func _ton(instr: String, ton: Variant, dauer: float, cache: Dictionary) -> PackedFloat32Array:
	var fest := instr in ["laute", "harfe", "bass", "glocke", "trommel"]
	var key := "%s|%s|%d" % [instr, str(ton), 0 if fest else int(round(dauer * 100.0))]
	if cache.has(key):
		return cache[key]
	var f := frequenz(ton) if ton is int else 0.0
	var out: PackedFloat32Array
	match instr:
		"harfe":
			out = Synth.zupf(f, 1.9, 0.45, 0.9965, 3)
		"laute":
			out = Synth.zupf(f, 0.9, 0.7, 0.9925, 5)
		"bass":
			out = Synth.zupf(f, 1.1, 0.2, 0.996, 9)
			Synth.teilton(out, f, 0.35, 3.5)
			Synth.rampen(out, 0.004, 0.12)
		"glocke":
			out = Synth.glocke(f, 2.2, 1.3)
		"floete":
			out = Synth.floete(f, dauer)
		"teppich":
			out = Synth.streicher(f, dauer, 0.22, minf(0.6, dauer * 0.4), 0.7)
		"strich":
			out = Synth.streicher(f, dauer, 0.45, 0.02, 0.12)
		"strich_hoch":
			out = Synth.streicher(f, dauer, 0.6, 0.015, 0.08)
		"horn":
			out = Synth.streicher(f, dauer, 0.28, 0.08, 0.25)
			# Grundton dazu, damit das Horn auch auf kleinen Lautsprechern Körper hat.
			for i in out.size():
				var t := float(i) / Synth.RATE
				var e := minf(t / 0.08, 1.0) * clampf((dauer + 0.25 - t) / 0.25, 0.0, 1.0)
				out[i] += (sin(TAU * f * t) * 0.3 + sin(TAU * f * 2.0 * t) * 0.18) * e
		"trommel":
			out = Synth.schlag(ton)
	cache[key] = out
	return out


## Rechnet ein Stück. Ergebnis: {"schichten": [[links, rechts], ...], "namen", "sekunden", "fehler"}.
## `max_takte` > 0 kürzt für schnelle Tests.
static func rechne(stueck: Dictionary, max_takte: int = 0) -> Dictionary:
	var fehler: Array = []
	var einheit: float = stueck["einheit"]
	var takt: int = stueck["takt"]
	var rund: bool = stueck["schleife"]
	var takte: int = (stueck["akkorde"] as Array).size()
	if max_takte > 0:
		takte = mini(takte, max_takte)
	var n := int(round(takte * takt * einheit * Synth.RATE))
	if not rund:
		n += int(float(stueck.get("nachklang", 1.0)) * Synth.RATE)
	var namen: Array = stueck.get("schichten", [stueck["id"]])
	var links: Array = []
	var rechts: Array = []
	var sende: Array = []
	for i in namen.size():
		var a := PackedFloat32Array()
		a.resize(n)
		links.append(a)
		rechts.append(a.duplicate())
		sende.append(a.duplicate())
	var cache := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(stueck["id"])
	for spur: Dictionary in stueck["spuren"]:
		var mono := PackedFloat32Array()
		mono.resize(n)
		for e: Array in ereignisse(stueck, spur, fehler):
			if e[0] >= takte * takt:
				continue
			var note := _ton(spur["instr"], e[2], float(e[1]) * einheit * 0.96, cache)
			# Ein Hauch Ungenauigkeit, damit es gespielt statt gestanzt klingt.
			var ab := maxi(0, int((float(e[0]) * einheit + rng.randf_range(-0.004, 0.006)) * Synth.RATE))
			Synth.mische(mono, note, ab, float(e[3]) * rng.randf_range(0.92, 1.06), rund)
		var schicht: int = spur.get("schicht", 0)
		var pan: float = spur.get("pan", 0.0)
		var laut: float = spur["laut"]
		Synth.mische(links[schicht], mono, 0, laut * clampf(1.0 - pan, 0.0, 1.0))
		Synth.mische(rechts[schicht], mono, 0, laut * clampf(1.0 + pan, 0.0, 1.0))
		Synth.mische(sende[schicht], mono, 0, laut * float(spur.get("hall", 0.2)))
	var schichten: Array = []
	for i in namen.size():
		var raum := Synth.hall(sende[i], NACHHALL, rund)
		var l: PackedFloat32Array = links[i]
		var r: PackedFloat32Array = rechts[i]
		Synth.mische(l, raum[0], 0, 1.0)
		Synth.mische(r, raum[1], 0, 1.0)
		Synth.entzerre(l, 1.6, 2200.0, 55.0, rund)
		Synth.entzerre(r, 1.6, 2200.0, 55.0, rund)
		if not rund:
			Synth.rampen(l, 0.001, 0.25)
			Synth.rampen(r, 0.001, 0.25)
		schichten.append([l, r])
	pegle(schichten, float(stueck["pegel_db"]))
	return {"schichten": schichten, "namen": namen, "sekunden": float(n) / Synth.RATE, "fehler": fehler}


## Gemeinsame Verstärkung aller Schichten: Die volle Summe trifft den Zielpegel, ohne zu übersteuern.
static func pegle(schichten: Array, ziel_db: float) -> void:
	var summe_l: PackedFloat32Array = (schichten[0][0] as PackedFloat32Array).duplicate()
	var summe_r: PackedFloat32Array = (schichten[0][1] as PackedFloat32Array).duplicate()
	for i in range(1, schichten.size()):
		Synth.mische(summe_l, schichten[i][0], 0, 1.0)
		Synth.mische(summe_r, schichten[i][1], 0, 1.0)
	var rms := maxf((Synth.rms(summe_l) + Synth.rms(summe_r)) * 0.5, 0.00001)
	var gain := db_to_linear(ziel_db) / rms
	var spitze := maxf(Synth.spitze(summe_l), Synth.spitze(summe_r))
	for s: Array in schichten:
		spitze = maxf(spitze, maxf(Synth.spitze(s[0]), Synth.spitze(s[1])))
	if spitze * gain > SPITZE_MAX:
		# Erst sanft die Spitzen abrunden, damit die Lautheit erhalten bleibt.
		var grenze := SPITZE_MAX / gain
		for s: Array in schichten:
			_runde(s[0], grenze * 0.8, grenze)
			_runde(s[1], grenze * 0.8, grenze)
	for s: Array in schichten:
		Synth.skaliere(s[0], gain)
		Synth.skaliere(s[1], gain)
	var nachher := 0.0
	for s: Array in schichten:
		nachher = maxf(nachher, maxf(Synth.spitze(s[0]), Synth.spitze(s[1])))
	if nachher > SPITZE_MAX:
		for s: Array in schichten:
			Synth.skaliere(s[0], SPITZE_MAX / nachher)
			Synth.skaliere(s[1], SPITZE_MAX / nachher)


## Weiches Abrunden oberhalb von `knie`, nie höher als `decke`.
static func _runde(puffer: PackedFloat32Array, knie: float, decke: float) -> void:
	var raum := decke - knie
	for i in puffer.size():
		var v := puffer[i]
		var a := absf(v)
		if a > knie:
			puffer[i] = signf(v) * (knie + raum * tanh((a - knie) / raum))
