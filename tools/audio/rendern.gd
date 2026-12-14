extends SceneTree
## Rechnet alle Klänge und legt sie als komprimierte Ressourcen in assets/audio/ ab, dazu die
## Messwerte (messwerte.json) und die Hörproben in docs/hoerproben/.
## Aufruf: godot --headless --path . --script res://tools/audio/rendern.gd [-- --nur=musik|effekte|umgebung]

const Synth := preload("synth.gd")
const Musik := preload("musik.gd")
const Stuecke := preload("stuecke.gd")
const Effekte := preload("effekte.gd")
const Umgebung := preload("umgebung.gd")

const ZIEL := "res://assets/audio/"
const PROBEN := "res://docs/hoerproben/"
const ZWISCHEN := "user://rendern_zwischen.wav"
const PROBE_SEK := {"lager": 33.5, "boss": 25.0}

var _werte := {}
var _fehler := 0


func _init() -> void:
	var nur := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nur="):
			nur = a.trim_prefix("--nur=")
	DirAccess.make_dir_recursive_absolute(ZIEL)
	DirAccess.make_dir_recursive_absolute(PROBEN)
	var alt: Variant = JSON.parse_string(FileAccess.get_file_as_string(ZIEL + "messwerte.json")) if FileAccess.file_exists(ZIEL + "messwerte.json") else null
	if alt is Dictionary:
		_werte = alt
	var start := Time.get_ticks_msec()
	if nur.is_empty() or nur == "musik":
		_musik()
	if nur.is_empty() or nur == "effekte":
		_effekte()
	if nur.is_empty() or nur == "umgebung":
		_umgebung()
	var f := FileAccess.open(ZIEL + "messwerte.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(_werte, "\t") + "\n")
	f.close()
	DirAccess.remove_absolute(ZWISCHEN)
	print("Fertig in %.1f s, %d Fehler" % [(Time.get_ticks_msec() - start) / 1000.0, _fehler])
	quit(1 if _fehler > 0 else 0)


func _musik() -> void:
	for stueck: Dictionary in Stuecke.ALLE:
		var t0 := Time.get_ticks_msec()
		var erg := Musik.rechne(stueck)
		for meldung: String in erg["fehler"]:
			push_error("%s: %s" % [stueck["id"], meldung])
			_fehler += 1
		var namen: Array = erg["namen"]
		var summe_l := PackedFloat32Array()
		var summe_r := PackedFloat32Array()
		var stufen: Array = []
		for i in namen.size():
			var paar: Array = erg["schichten"][i]
			var name: String = stueck["id"] if namen.size() == 1 else "%s_%s" % [stueck["id"], namen[i]]
			_speichere(name, paar[0], paar[1], stueck["schleife"])
			if summe_l.is_empty():
				summe_l = (paar[0] as PackedFloat32Array).duplicate()
				summe_r = (paar[1] as PackedFloat32Array).duplicate()
			else:
				Synth.mische(summe_l, paar[0], 0)
				Synth.mische(summe_r, paar[1], 0)
			stufen.append([summe_l.duplicate(), summe_r.duplicate()])
		var probe_l := summe_l
		var probe_r := summe_r
		if namen.size() > 1:
			# Hörprobe: die Schichten kommen alle vier Takte dazu, so wie im Spiel.
			var n := summe_l.size()
			probe_l = PackedFloat32Array()
			probe_r = PackedFloat32Array()
			probe_l.resize(n)
			probe_r.resize(n)
			for i in n:
				var k := mini(int(float(i) / float(n) * stufen.size()), stufen.size() - 1)
				probe_l[i] = stufen[k][0][i]
				probe_r[i] = stufen[k][1][i]
			print("  %s: volle Summe Spitze %.2f, RMS %.1f dB" % [stueck["id"], maxf(Synth.spitze(summe_l), Synth.spitze(summe_r)), linear_to_db(Synth.rms(summe_l))])
		# Hörproben bleiben kurz, damit das Repo klein bleibt.
		var hoechstens := int(float(PROBE_SEK.get(stueck["id"], 40.0)) * Synth.RATE)
		if probe_l.size() > hoechstens:
			probe_l = probe_l.slice(0, hoechstens)
			probe_r = probe_r.slice(0, hoechstens)
			Synth.rampen(probe_l, 0.001, 1.0)
			Synth.rampen(probe_r, 0.001, 1.0)
		_probe(stueck["id"], probe_l, probe_r)
		print("  %s: %.1f s in %.1f s" % [stueck["id"], erg["sekunden"], (Time.get_ticks_msec() - t0) / 1000.0])


func _effekte() -> void:
	var liste := Effekte.liste()
	var probe := PackedFloat32Array()
	var namen: Array = liste.keys()
	namen.sort()
	for name: String in namen:
		for v in int(liste[name][0]):
			var puffer := Effekte.rechne(name, v)
			_speichere("%s_%d" % [name, v], puffer, PackedFloat32Array(), false)
			if v == 0 or name == "vogel":
				probe.append_array(puffer)
				probe.resize(probe.size() + int(0.35 * Synth.RATE))
	_probe("effekte", probe, PackedFloat32Array())
	# Nach Monsterlinien geordnet: Angriff, Einschlag, zweimal.
	var linien := PackedFloat32Array()
	for linie in Effekte.LINIEN:
		for v in 2:
			linien.append_array(Effekte.rechne("angriff_" + linie, v))
			linien.append_array(Effekte.rechne("einschlag_" + linie, v))
			linien.resize(linien.size() + int(0.25 * Synth.RATE))
		linien.resize(linien.size() + int(0.6 * Synth.RATE))
	_probe("monsterlinien", linien, PackedFloat32Array())
	# Fähigkeiten je Linie: erst Stufe 2, dann Stufe 3.
	var faehig := PackedFloat32Array()
	for linie in Effekte.LINIEN:
		for name: String in ["faehigkeit_" + linie, "faehigkeit_" + linie + "_gross"]:
			faehig.append_array(Effekte.rechne(name))
			faehig.resize(faehig.size() + int(0.3 * Synth.RATE))
		faehig.resize(faehig.size() + int(0.5 * Synth.RATE))
	_probe("faehigkeiten", faehig, PackedFloat32Array())
	var neu := PackedFloat32Array()
	for name: String in ["bereit", "kampfhorn", "schild_bricht", "schild_neu", "heilung", "teilung", "sprint",
			"boss_ruft", "boss_phase", "nebelhauch", "quelle_heil", "ui_tau"]:
		neu.append_array(Effekte.rechne(name))
		neu.resize(neu.size() + int(0.45 * Synth.RATE))
	_probe("kampfsignale", neu, PackedFloat32Array())
	print("  Effekte: %d Namen" % namen.size())


func _umgebung() -> void:
	var wasser := Umgebung.wasser()
	var wind := Umgebung.wind()
	_speichere("wasser", wasser[0], wasser[1], true)
	_speichere("wind", wind[0], wind[1], true)
	var n := int(12.0 * Synth.RATE)
	var l := PackedFloat32Array()
	var r := PackedFloat32Array()
	l.resize(n)
	r.resize(n)
	for i in n:
		l[i] = wasser[0][i % wasser[0].size()] + wind[0][i % wind[0].size()]
		r[i] = wasser[1][i % wasser[1].size()] + wind[1][i % wind[1].size()]
	for k in 4:
		var vogel := Effekte.rechne("vogel", k % 4)
		var ab := int((1.2 + 3.0 * k) * Synth.RATE)
		Synth.mische(l, vogel, ab, 0.5 if k % 2 == 0 else 0.2)
		Synth.mische(r, vogel, ab, 0.2 if k % 2 == 0 else 0.5)
	_probe("umgebung", l, r)
	print("  Umgebung fertig")


## Legt einen Klang als QOA-komprimierte Ressource ab und merkt sich die Messwerte.
func _speichere(name: String, links: PackedFloat32Array, rechts: PackedFloat32Array, schleift: bool) -> void:
	Synth.wav(links, rechts).save_to_wav(ZWISCHEN)
	var strom := AudioStreamWAV.load_from_file(ZWISCHEN, {"compress/mode": 2})
	if schleift:
		strom.loop_mode = AudioStreamWAV.LOOP_FORWARD
		strom.loop_begin = 0
		strom.loop_end = links.size()
	var fehler := ResourceSaver.save(strom, ZIEL + name + ".res")
	if fehler != OK:
		push_error("Speichern fehlgeschlagen: " + name)
		_fehler += 1
	var spitze := Synth.spitze(links)
	var rms := Synth.rms(links)
	if not rechts.is_empty():
		spitze = maxf(spitze, Synth.spitze(rechts))
		rms = sqrt((rms * rms + pow(Synth.rms(rechts), 2.0)) * 0.5)
	_werte[name] = {
		"sekunden": snappedf(float(links.size()) / Synth.RATE, 0.001),
		"spitze_db": snappedf(linear_to_db(maxf(spitze, 0.000001)), 0.1),
		"rms_db": snappedf(linear_to_db(maxf(rms, 0.000001)), 0.1),
		"stereo": not rechts.is_empty(),
		"schleife": schleift,
	}


func _probe(name: String, links: PackedFloat32Array, rechts: PackedFloat32Array) -> void:
	Synth.wav(links, rechts).save_to_wav(PROBEN + name + ".wav")
