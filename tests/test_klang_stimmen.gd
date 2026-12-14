extends TestCase

const Stimmen := preload("res://scripts/audio/stimmwahl.gd")


func test_achtzig_gegner_bleiben_begrenzt() -> void:
	var s := Stimmen.new()
	var meiste := 0
	var gespielt := 0
	# Zehn Sekunden lang jedes Bild 30 Anfragen aus allen Linien.
	for bild in 600:
		var jetzt := bild / 60.0
		for k in 30:
			var name := "angriff_%d" % (k % 12)
			if s.waehle(name, Stimmen.KAMPF, 0.4, jetzt) >= 0:
				gespielt += 1
		meiste = maxi(meiste, s.aktive(jetzt))
	ok(meiste <= Stimmen.KAMPF_MAX, "höchstens %d Kampfstimmen, waren %d" % [Stimmen.KAMPF_MAX, meiste])
	ok(gespielt > 100, "es bleibt trotzdem lebendig")


func test_mindestabstand_und_hoechstzahl_je_name() -> void:
	var s := Stimmen.new()
	ok(s.waehle("a", Stimmen.KAMPF, 1.0, 0.0) >= 0, "erster")
	eq(s.waehle("a", Stimmen.KAMPF, 1.0, 0.02), -1, "zu dicht")
	ok(s.waehle("a", Stimmen.KAMPF, 1.0, 0.2) >= 0, "zweiter")
	eq(s.waehle("a", Stimmen.KAMPF, 1.0, 0.4), -1, "dritter gleichzeitig")
	ok(s.waehle("a", Stimmen.KAMPF, 1.0, 1.1) >= 0, "nach dem Ausklingen wieder")


func test_wichtiges_verdraengt_unwichtiges() -> void:
	var s := Stimmen.new()
	for i in Stimmen.STIMMEN:
		ok(s.waehle("m%d" % i, Stimmen.MONSTER, 5.0, i * 0.001) >= 0, "Platz %d" % i)
	eq(s.waehle("kampf", Stimmen.KAMPF, 1.0, 1.0), -1, "Kampf verdrängt nichts")
	eq(s.waehle("quelle", Stimmen.WARNUNG, 1.0, 1.0), 0, "Warnung nimmt die älteste Stimme")
