extends TestCase

const Regeln := preload("res://scripts/audio/klang_regeln.gd")


func _summe(pegel: Array[float]) -> float:
	return pegel[0] + pegel[1] + pegel[2] + pegel[3]


func test_kampfmusik_waechst_mit_der_welle() -> void:
	eq(Regeln.schichten(0, false), [1.0, 0.0, 0.0, 0.0], "vor der ersten Welle")
	var vorher := 0.0
	for welle in [1, 3, 6]:
		var jetzt := _summe(Regeln.schichten(welle, true))
		ok(jetzt > vorher, "Welle %d ist dichter" % welle)
		vorher = jetzt
	ok(_summe(Regeln.schichten(8, false)) < _summe(Regeln.schichten(8, true)), "Pause ist ruhiger")


func test_gedraenge_zieht_eine_schicht_vor() -> void:
	ok(_summe(Regeln.schichten(1, true, Regeln.GEDRAENGE)) > _summe(Regeln.schichten(1, true, 1)), "viele Gegner")


func test_spielstand_bestimmt_den_klang() -> void:
	var p := Profile.new()
	var alt := p.to_dict()
	eq(Regeln.profil_klang(alt, alt), "", "unverändert")
	eq(Regeln.profil_klang({}, alt), "", "kein Vergleichsstand")
	p.gold += 50
	eq(Regeln.profil_klang(alt, p.to_dict()), "muenzen", "Truhe")
	alt = p.to_dict()
	Progression.level_up(p, "glutfunk")
	eq(Regeln.profil_klang(alt, p.to_dict()), "level", "Level")
	alt = p.to_dict()
	p.monsters["glutfunk"]["stage"] = 2
	eq(Regeln.profil_klang(alt, p.to_dict()), "verwandlung", "Verwandlung")
	alt = p.to_dict()
	p.monsters["kiesling"] = {"level": 1, "stage": 1, "shards": 0}
	eq(Regeln.profil_klang(alt, p.to_dict()), "beschwoerung", "neues Monster")
	alt = p.to_dict()
	p.monsters["kiesling"]["shards"] = 10
	p.crystals -= 50
	eq(Regeln.profil_klang(alt, p.to_dict()), "beschwoerung", "Splitter aus Beschwörung")
	alt = p.to_dict()
	p.monsters["kiesling"]["shards"] = 14
	p.gold += 90
	eq(Regeln.profil_klang(alt, p.to_dict()), "muenzen", "Splitter aus der Truhe")


func test_groessere_stufen_klingen_tiefer() -> void:
	ok(Regeln.tonhoehe(1) > Regeln.tonhoehe(2) and Regeln.tonhoehe(2) > Regeln.tonhoehe(3), "Tonhöhe")
	eq(Regeln.blende_db(0.0), -80.0, "stumm")
	ok(absf(Regeln.blende_db(1.0)) < 0.001, "voll")
