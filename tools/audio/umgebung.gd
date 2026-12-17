extends RefCounted
## Umgebungsschleifen in Stereo: Bach und Wind. Vögel sind einzelne Rufe (effekte.gd), die das Spiel streut.
## Die beiden Schleifen sind verschieden lang, damit sich ihr Zusammenklang nicht hörbar wiederholt.

const Synth := preload("synth.gd")

const WASSER_SEK := 13.0
const WIND_SEK := 21.0


## [links, rechts]
static func wasser() -> Array:
	var out: Array = []
	for kanal in 2:
		var lang := Synth.rauschen(WASSER_SEK + 0.8, 410 + kanal)
		Synth.filter(lang, "band", 900.0, 0.55)
		Synth.filter(lang, "tief", 2600.0)
		var puffer := Synth.schleife(lang, 0.8)
		var n := puffer.size()
		for i in n:
			var u := float(i) / float(n)
			puffer[i] *= 0.55 + 0.12 * sin(TAU * (7.0 * u + 0.3 * kanal)) + 0.08 * sin(TAU * 17.0 * u)
		# Gluckern: viele kleine aufsteigende Töne, rund gemischt.
		var rng := RandomNumberGenerator.new()
		rng.seed = 77 + kanal
		for k in int(WASSER_SEK * 9.0):
			var f := rng.randf_range(380.0, 1250.0)
			var blase := Synth.gleitton(0.07, f, f * rng.randf_range(1.25, 1.9), 26.0, 42.0)
			Synth.rampen(blase, 0.004, 0.015)
			Synth.mische(puffer, blase, rng.randi_range(0, n - 1), rng.randf_range(0.03, 0.16), true)
		out.append(puffer)
	_pegle(out, -27.0)
	return out


static func wind() -> Array:
	var out: Array = []
	for kanal in 2:
		var puffer := Synth.rauschen(WIND_SEK + 1.5, 530 + kanal)
		var n := puffer.size()
		var tief1 := 0.0
		var tief2 := 0.0
		var g := 0.0
		var laut := 0.0
		for i in n:
			if (i & 127) == 0:
				# Böen mit Perioden, die in die Schleife passen.
				var u := float(i) / (WIND_SEK * Synth.RATE)
				var boee := 0.5 + 0.3 * sin(TAU * (2.0 * u + 0.15 * kanal)) + 0.2 * sin(TAU * (5.0 * u + 0.6))
				g = 1.0 - exp(-TAU * (230.0 + 520.0 * boee) / Synth.RATE)
				laut = 0.35 + 0.65 * boee
			tief1 += g * (puffer[i] - tief1)
			tief2 += g * (tief1 - tief2)
			puffer[i] = tief2 * laut
		Synth.filter(puffer, "hoch", 90.0)
		out.append(Synth.schleife(puffer, 1.5))
	_pegle(out, -30.0)
	return out


static func _pegle(paar: Array, ziel_db: float) -> void:
	var rms := maxf((Synth.rms(paar[0]) + Synth.rms(paar[1])) * 0.5, 0.00001)
	var gain := db_to_linear(ziel_db) / rms
	var spitze := maxf(Synth.spitze(paar[0]), Synth.spitze(paar[1]))
	gain = minf(gain, 0.8 / maxf(spitze, 0.00001))
	Synth.skaliere(paar[0], gain)
	Synth.skaliere(paar[1], gain)
