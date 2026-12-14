extends TestCase
## Misst die wirklich ausgelieferten Ressourcen: Sie werden dekodiert, nicht nur nachgeschlagen.

const Bank := preload("res://scripts/audio/klang_bank.gd")
const Effekte := preload("res://tools/audio/effekte.gd")
const Musik := preload("res://tools/audio/musik.gd")
const Stuecke := preload("res://tools/audio/stuecke.gd")

## Name -> [kürzeste, längste Länge in Sekunden]
const LAENGEN := {
	"lager": [40.0, 70.0], "kampf_grund": [30.0, 40.0], "kampf_puls": [30.0, 40.0], "kampf_weise": [30.0, 40.0],
	"kampf_sturm": [30.0, 40.0], "boss": [30.0, 40.0], "welle": [1.5, 3.5], "sieg": [4.0, 8.0],
	"niederlage": [4.0, 8.0], "boss_ruf": [2.0, 4.5], "kampagne": [6.0, 11.0], "wasser": [10.0, 20.0], "wind": [15.0, 30.0],
}


func _dekodiere(strom: AudioStream, sekunden: float, ab: float = 0.0) -> PackedVector2Array:
	var spieler := strom.instantiate_playback()
	spieler.start(ab)
	var rest := int(sekunden * AudioServer.get_mix_rate())
	var out := PackedVector2Array()
	while rest > 0:
		var n := mini(rest, 4096)
		out.append_array(spieler.mix_audio(1.0, n))
		rest -= n
	spieler.stop()
	return out


func _spitze(werte: PackedVector2Array) -> float:
	var s := 0.0
	for v in werte:
		s = maxf(s, maxf(absf(v.x), absf(v.y)))
	return s


func test_kompositionen_gehen_in_den_takten_auf() -> void:
	for stueck: Dictionary in Stuecke.ALLE:
		var fehler: Array = []
		for spur: Dictionary in stueck["spuren"]:
			ok(not Musik.ereignisse(stueck, spur, fehler).is_empty(), "%s: stumme Spur" % stueck["id"])
		ok(fehler.is_empty(), "%s: %s" % [stueck["id"], "; ".join(PackedStringArray(fehler))])


func test_musik_hat_laenge_pegel_und_luft_nach_oben() -> void:
	for name: String in LAENGEN:
		var strom: AudioStreamWAV = load(Bank.ORT + name + ".res")
		var laenge := strom.get_length()
		ok(laenge >= LAENGEN[name][0] and laenge <= LAENGEN[name][1], "%s: Länge %.1f s" % [name, laenge])
		var spitze := _spitze(_dekodiere(strom, laenge))
		ok(spitze > 0.05, "%s: stumm (%.3f)" % [name, spitze])
		ok(spitze < 0.92, "%s: übersteuert fast (%.3f)" % [name, spitze])
		var soll := name not in ["welle", "sieg", "niederlage", "boss_ruf", "kampagne"]
		eq(strom.loop_mode == AudioStreamWAV.LOOP_FORWARD, soll, name + " Schleife")


func test_kampfschichten_passen_uebereinander() -> void:
	var summe := PackedVector2Array()
	var laenge := -1.0
	for schicht: String in Bank.SCHICHTEN:
		var strom: AudioStreamWAV = load("%skampf_%s.res" % [Bank.ORT, schicht])
		if laenge < 0.0:
			laenge = strom.get_length()
		eq(strom.get_length(), laenge, schicht + " gleich lang")
		var werte := _dekodiere(strom, laenge)
		if summe.is_empty():
			summe = werte
		else:
			for i in summe.size():
				summe[i] += werte[i]
	ok(_spitze(summe) < 0.95, "alle Schichten zusammen: %.3f" % _spitze(summe))
	# Ein eigenes Kampfstück ersetzt die Schichten; ohne eins mischt das Spiel die eingebauten.
	var gesamt := Bank.new().musik("kampf")
	if Bank.eigene("kampf", true) != null:
		ok(not gesamt is AudioStreamSynchronized, "eigenes Kampfstück")
	else:
		var schichten := gesamt as AudioStreamSynchronized
		ok(schichten != null and schichten.stream_count == 4, "vier synchrone Schichten")


func _pruefe_naht(strom: AudioStream, name: String) -> void:
	var werte := _dekodiere(strom, 0.2, strom.get_length() - 0.1)
	var mitte := int(0.1 * AudioServer.get_mix_rate())
	var naht := 0.0
	var sonst := 0.0
	for i in range(1, werte.size()):
		var sprung := absf(werte[i].x - werte[i - 1].x)
		if absi(i - mitte) <= 12:
			naht = maxf(naht, sprung)
		else:
			sonst = maxf(sonst, sprung)
	ok(naht <= maxf(sonst * 1.5, 0.02), "%s: Sprung %.3f an der Naht, sonst %.3f" % [name, naht, sonst])


func test_schleifen_haben_keine_naht() -> void:
	for name: String in ["lager", "boss", "kampf_grund", "kampf_weise", "wasser", "wind"]:
		_pruefe_naht(load(Bank.ORT + name + ".res"), name)


## Die Dateien in assets/audio/eigene/: nicht stumm, nicht übersteuert, Schleifen ohne Sprung.
func test_eigene_musik_spielt_sauber() -> void:
	var bank := Bank.new()
	for name: String in ["lager", "kampf", "boss", "welle", "sieg", "niederlage", "boss_ruf", "kampagne"]:
		var schleift := name not in ["welle", "sieg", "niederlage", "boss_ruf", "kampagne"]
		var strom := Bank.eigene(name, schleift)
		if strom == null:
			continue
		ok(bank.musik(name) == strom, name + " ersetzt das eingebaute Stück")
		var spitze := _spitze(_dekodiere(strom, strom.get_length()))
		ok(spitze > 0.05 and spitze < 0.92, "eigene %s: Spitze %.3f" % [name, spitze])
		if schleift:
			_pruefe_naht(strom, "eigene " + name)


func test_jeder_effekt_ist_da_kurz_und_sauber() -> void:
	var bank := Bank.new()
	var liste := Effekte.liste()
	for name: String in liste:
		var varianten := bank.effekt(name)
		eq(varianten.size(), int(liste[name][0]), name + " Varianten")
		for strom: AudioStreamWAV in varianten:
			ok(strom.get_length() <= 3.0, name + " zu lang")
			var spitze := _spitze(_dekodiere(strom, strom.get_length()))
			ok(spitze > 0.05 and spitze < 0.9, "%s: Spitze %.3f" % [name, spitze])


func test_jede_monsterlinie_hat_eigene_klaenge() -> void:
	var bank := Bank.new()
	for id: String in MonsterCatalog.ALL:
		ok(not bank.effekt("angriff_" + id).is_empty(), id + " ohne Angriffsklang")
		ok(not bank.effekt("einschlag_" + id).is_empty(), id + " ohne Einschlagklang")
		ok(not bank.effekt("faehigkeit_" + id).is_empty(), id + " ohne Fähigkeitsklang")
		ok(not bank.effekt("faehigkeit_%s_gross" % id).is_empty(), id + " ohne großen Fähigkeitsklang")


func test_rechnen_ist_wiederholbar() -> void:
	eq(Effekte.rechne("angriff_glutfunk", 1), Effekte.rechne("angriff_glutfunk", 1), "gleiches Ergebnis")
	var kurz := Musik.rechne(Stuecke.WELLE)
	ok((kurz["fehler"] as Array).is_empty(), "ohne Fehler")
