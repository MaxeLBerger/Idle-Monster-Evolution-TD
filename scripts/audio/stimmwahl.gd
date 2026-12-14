extends RefCounted
## Verteilt Effektklänge auf eine feste Zahl von Stimmen. So bleibt es auch mit 80 Gegnern und vierfachem
## Tempo durchhörbar: Jeder Klang hat einen Mindestabstand und eine Höchstzahl gleichzeitiger Stimmen,
## Kampfgeräusche zusammen eine Obergrenze, und Wichtiges verdrängt Unwichtiges.

const STIMMEN := 20
## Höchstens so viele Stimmen für Angriff, Einschlag und Gegnertod zusammen.
const KAMPF_MAX := 11

## Beiläufiges (Tau, Heilung, Sprint): einzeln und selten.
const LEISE := 0
const KAMPF := 1
const TOD := 2
const MONSTER := 3
const WARNUNG := 4
const OBERFLAECHE := 5

## Wichtigkeit -> [gleichzeitig je Name, Mindestabstand in Sekunden je Name]
const GRENZEN := {
	LEISE: [1, 0.28],
	KAMPF: [2, 0.075],
	TOD: [3, 0.06],
	MONSTER: [2, 0.08],
	WARNUNG: [2, 0.18],
	OBERFLAECHE: [2, 0.045],
}

var _name: Array[String] = []
var _wert: Array[int] = []
var _start: Array[float] = []
var _ende: Array[float] = []
var _zuletzt := {}


func _init() -> void:
	for i in STIMMEN:
		_name.append("")
		_wert.append(0)
		_start.append(0.0)
		_ende.append(0.0)


## Index der Stimme für diesen Klang, -1 wenn er ausfallen soll. `jetzt` und `dauer` in Sekunden.
func waehle(name: String, wert: int, dauer: float, jetzt: float) -> int:
	var grenze: Array = GRENZEN[wert]
	if jetzt - float(_zuletzt.get(name, -1000.0)) < float(grenze[1]):
		return -1
	var gleiche := 0
	var kampf := 0
	var frei := -1
	var opfer := -1
	for i in STIMMEN:
		if _ende[i] <= jetzt:
			if frei < 0:
				frei = i
			continue
		if _name[i] == name:
			gleiche += 1
		if _wert[i] == KAMPF or _wert[i] == TOD:
			kampf += 1
		if _wert[i] < wert and (opfer < 0 or _wert[i] < _wert[opfer] or (_wert[i] == _wert[opfer] and _start[i] < _start[opfer])):
			opfer = i
	if gleiche >= int(grenze[0]):
		return -1
	if (wert == KAMPF or wert == TOD) and kampf >= KAMPF_MAX:
		return -1
	var i := frei if frei >= 0 else opfer
	if i < 0:
		return -1
	_name[i] = name
	_wert[i] = wert
	_start[i] = jetzt
	_ende[i] = jetzt + dauer
	_zuletzt[name] = jetzt
	return i


func aktive(jetzt: float) -> int:
	var n := 0
	for i in STIMMEN:
		if _ende[i] > jetzt:
			n += 1
	return n
