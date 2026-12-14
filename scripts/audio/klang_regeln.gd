extends RefCounted
## Die Regeln hinter dem Klang: rein, ohne Knoten, einzeln testbar.

const BOSS_ID := "nebelfuerst"
## Ab so vielen Gegnern gleichzeitig kommt eine Schicht früher dazu.
const GEDRAENGE := 14
## Wartezeit zwischen Abschuss und Einschlag, so lange wie das Geschoss fliegt.
const FLUGZEIT := 0.15
const STUFEN_TONHOEHE: Array[float] = [1.0, 0.88, 0.77]


## Zielpegel (0 bis 1) der vier Kampfschichten grund, puls, weise, sturm.
## Vor der ersten Welle nur der Grund, zwischen den Wellen ohne Trommeln, im Gefecht mit jeder Welle dichter.
static func schichten(welle: int, aktiv: bool, gegner: int = 0) -> Array[float]:
	if welle <= 0:
		return [1.0, 0.0, 0.0, 0.0]
	if not aktiv:
		return [1.0, 0.0, 0.6, 0.0]
	var stufe := 1 if welle <= 2 else (2 if welle <= 5 else 3)
	if gegner >= GEDRAENGE:
		stufe = mini(stufe + 1, 3)
	return [1.0, 1.0, 1.0 if stufe >= 2 else 0.0, 1.0 if stufe >= 3 else 0.0]


## Welcher Klang zu einer Änderung am Spielstand passt ("" wenn keiner). Beide Werte sind Profile.to_dict().
static func profil_klang(alt: Dictionary, neu: Dictionary) -> String:
	if alt.is_empty():
		return ""
	var alte: Dictionary = alt.get("monsters", {})
	var neue: Dictionary = neu.get("monsters", {})
	# Splitter gibt es auch aus der Truhe; beschworen wurde nur, wenn Kristalle dafür weggingen.
	var bezahlt := int(neu.get("crystals", 0)) < int(alt.get("crystals", 0))
	var verwandelt := false
	var gestiegen := false
	for id: String in neue:
		if not alte.has(id):
			return "beschwoerung"
		if int(neue[id]["stage"]) > int(alte[id]["stage"]):
			verwandelt = true
		if int(neue[id]["level"]) > int(alte[id]["level"]):
			gestiegen = true
		if bezahlt and int(neue[id]["shards"]) > int(alte[id]["shards"]):
			return "beschwoerung"
	if verwandelt:
		return "verwandlung"
	if gestiegen:
		return "level"
	if int(neu.get("gold", 0)) > int(alt.get("gold", 0)) or int(neu.get("crystals", 0)) > int(alt.get("crystals", 0)):
		return "muenzen"
	if neu.get("buildings", {}) != alt.get("buildings", {}):
		return "kauf"
	return ""


## Tonhöhe eines Monsterklangs: je größer die Stufe, desto tiefer.
static func tonhoehe(stufe: int) -> float:
	return STUFEN_TONHOEHE[clampi(stufe, 1, STUFEN_TONHOEHE.size()) - 1]


## Gleichlaute Überblendung: aus dem Fortschritt 0..1 wird die Lautstärke in dB.
static func blende_db(anteil: float) -> float:
	if anteil <= 0.001:
		return -80.0
	return linear_to_db(sin(clampf(anteil, 0.0, 1.0) * PI * 0.5))
