extends RefCounted
## Lädt die vorab gerechneten Klänge aus assets/audio/ (siehe tools/audio/rendern.gd).
## Eigene Dateien in assets/audio/eigene/ (ogg, mp3 oder wav) ersetzen die gleichnamige Musik.

const ORT := "res://assets/audio/"
const EIGENE := "res://assets/audio/eigene/"
const ENDUNGEN: Array[String] = ["ogg", "mp3", "wav"]
const SCHICHTEN: Array[String] = ["grund", "puls", "weise", "sturm"]

var _effekte := {}
var _musik := {}


## Alle Varianten eines Effekts, leer wenn es ihn nicht gibt.
func effekt(name: String) -> Array:
	if not _effekte.has(name):
		var liste: Array = []
		var i := 0
		while ResourceLoader.exists("%s%s_%d.res" % [ORT, name, i]):
			liste.append(load("%s%s_%d.res" % [ORT, name, i]))
			i += 1
		_effekte[name] = liste
	return _effekte[name]


## Ein Musikstück oder Jingle ("lager", "weltkarte", "kampf", "boss", "welle", "sieg", "niederlage", "boss_ruf", "kampagne", "wasser", "wind").
## "kampf" ist eine AudioStreamSynchronized aus den vier Schichten, sofern keine eigene Datei sie ersetzt.
func musik(name: String) -> AudioStream:
	if not _musik.has(name):
		var schleift := name not in ["welle", "sieg", "niederlage", "boss_ruf", "kampagne"]
		if name == "kampf":
			_musik[name] = _kampf()
		elif name == "weltkarte":
			var eigen := eigene(name, true)
			_musik[name] = eigen if eigen != null else musik("lager")
		else:
			var eigen := eigene(name, schleift)
			_musik[name] = eigen if eigen != null else load(ORT + name + ".res")
	return _musik[name]


## Akt-spezifisches Stück (z. B. "kampf_akt2", "boss_akt3"), sonst sauberer Rückfall auf das Grundstück.
func musik_fuer_akt(rolle: String, akt: int) -> AudioStream:
	var key := "%s_akt%d" % [rolle, clampi(akt, 1, 5)]
	if not _musik.has(key):
		var eigen := eigene(key, true)
		_musik[key] = eigen if eigen != null else musik(rolle)
	return _musik[key]


## Eigene Datei des Nutzers für diesen Namen, sonst null.
static func eigene(name: String, schleift: bool) -> AudioStream:
	for endung in ENDUNGEN:
		var pfad := "%s%s.%s" % [EIGENE, name, endung]
		if not ResourceLoader.exists(pfad):
			continue
		var strom: AudioStream = load(pfad)
		if strom is AudioStreamOggVorbis or strom is AudioStreamMP3:
			strom.set("loop", schleift)
		elif strom is AudioStreamWAV and schleift and strom.loop_mode == AudioStreamWAV.LOOP_DISABLED:
			strom.loop_mode = AudioStreamWAV.LOOP_FORWARD
			strom.loop_end = int(strom.get_length() * strom.mix_rate)
		return strom
	return null


func _kampf() -> AudioStream:
	# Eigene Schichten (kampf_1 bis kampf_4) gehen vor, dann ein eigenes Gesamtstück, dann die eingebauten.
	var teile: Array[AudioStream] = []
	for i in SCHICHTEN.size():
		var teil := eigene("kampf_%d" % (i + 1), true)
		if teil != null:
			teile.append(teil)
	if teile.size() != SCHICHTEN.size():
		var ganz := eigene("kampf", true)
		if ganz != null:
			return ganz
		teile.clear()
		for schicht in SCHICHTEN:
			teile.append(load("%skampf_%s.res" % [ORT, schicht]))
	var strom := AudioStreamSynchronized.new()
	strom.stream_count = teile.size()
	for i in teile.size():
		strom.set_sync_stream(i, teile[i])
		strom.set_sync_stream_volume(i, 0.0 if i == 0 else -60.0)
	return strom
