extends TestCase
## Jeder sichtbare Text braucht eine englische Übersetzung mit denselben Platzhaltern.
## Der Test liest den Code: ein neuer Text ohne Eintrag in assets/sprache/en.po fällt hier auf.

const PO := "res://assets/sprache/en.po"
const SOURCES: Array[String] = ["res://scripts/data", "res://scripts/logic", "res://scripts/ui", "res://scripts/main.gd"]
## Bezeichner (Theme-Varianten, Knotentypen, Audio-Bus), Eigennamen, international gleiche
## Zeitangaben und die Meldungen des Vorführ-Modus für Entwickler.
const NOT_TEXT: Array[String] = [
	"Button", "PanelContainer", "HSlider", "CheckButton", "VScrollBar", "HScrollBar", "ScrollContainer", "TooltipPanel",
	"TooltipLabel", "GeometryInstance3D", "Label", "Tinte", "TinteLeise", "Leise", "Titel", "Zahl", "Frei",
	"Pergament", "Mulde", "Plakette", "GoldKnopf", "PergamentKnopf", "GruenKnopf", "Master", "Deutsch", "English",
	"%d min", "%d h %d min",
	"Monsterschau: Alle neuen Monster, Verwandlungen und Kristalle bereit!",
	"Quelltal - Monsterschau (eigener Vorführ-Spielstand)",
]


func test_jeder_text_hat_eine_uebersetzung() -> void:
	var known := _entries()
	for source: String in known.keys():
		if known[source].has("plural"):
			known[known[source]["plural"]] = known[source]
	var missing: PackedStringArray = []
	for text: String in _texts_in_code():
		if not known.has(text) and not NOT_TEXT.has(text):
			missing.append(text)
	ok(missing.is_empty(), "ohne Übersetzung: " + " | ".join(missing))


func test_platzhalter_stimmen() -> void:
	var known := _entries()
	ok(known.size() > 300, "Übersetzungsdatei gelesen")
	var wrong: PackedStringArray = []
	for source: String in known:
		var entry: Dictionary = known[source]
		var forms: Array = entry["forms"]
		if forms.size() != (2 if entry.has("plural") else 1):
			wrong.append(source + " (Formen)")
		for i in forms.size():
			var origin: String = entry["plural"] if i == 1 else source
			var translated: String = forms[i]
			if translated.is_empty() or _placeholders(translated) != _placeholders(origin) or translated.count("\\n") != origin.count("\\n"):
				wrong.append(source)
	ok(wrong.is_empty(), "Platzhalter oder leer: " + " | ".join(wrong))


func test_keine_gedankenstriche() -> void:
	var content := FileAccess.get_file_as_string(PO)
	ok(not content.contains(char(0x2014)) and not content.contains(char(0x2013)), "Bindestriche")


func test_sprachwahl_und_systemsprache() -> void:
	eq(Sprache.code("", "de"), "de", "deutsches System")
	eq(Sprache.code("", "de_AT"), "de", "Österreich")
	eq(Sprache.code("", "fr"), "en", "sonst Englisch")
	eq(Sprache.code("en", "de"), "en", "Wahl geht vor")
	eq(Sprache.code("de", "en"), "de", "Wahl geht vor")


func test_sprache_wird_gespeichert() -> void:
	var settings := GameSettings.new()
	settings.from_dict({"language": "en"})
	eq(settings.to_dict()["language"], "en", "bleibt erhalten")
	settings.from_dict({"language": "xx"})
	eq(settings.language, "en", "Unbekanntes wird ignoriert")
	var before := TalSettings.path
	TalSettings.path = "user://test_sprache.cfg"
	TalSettings.reset_cache()
	TalSettings.set_value("sprache", "en")
	TalSettings.reset_cache()
	eq(TalSettings.get_value("sprache"), "en", "nach Neustart")
	DirAccess.remove_absolute(TalSettings.path)
	DirAccess.remove_absolute(TalSettings.shared_path())
	TalSettings.path = before
	TalSettings.reset_cache()


func test_englisch_zahlen_und_mehrzahl() -> void:
	eq(TalFormat.number(150000), "150.000", "deutsch")
	eq(TalFormat.percent(0.125), "12,5 %", "deutsch")
	eq(Sprache.n("%d Welle geschafft", "%d Wellen geschafft", 1) % 1, "1 Welle geschafft", "deutsche Einzahl")
	TranslationServer.set_locale("en")
	eq(Sprache.t("Welle %d"), "Wave %d", "übersetzt")
	eq(TalFormat.number(150000), "150,000", "Tausender")
	eq(TalFormat.decimal(2.5), "2.5", "Komma wird Punkt")
	eq(TalFormat.percent(0.125), "12.5%", "Prozent")
	eq(TalFormat.remaining(GameClock.DAY * 3), "3 days 0 h", "Tage")
	eq(Sprache.n("%d Welle geschafft", "%d Wellen geschafft", 1) % 1, "1 wave cleared", "Einzahl")
	eq(Sprache.n("%d Welle geschafft", "%d Wellen geschafft", 3) % 3, "3 waves cleared", "Mehrzahl")
	eq(TalInfo.special("moosling", 1)["name"], "Area Damage", "Besonderheit")
	eq(Research.effect_text("zuchtwissen", 1), "Raising 1.0% cheaper", "Forschung")
	TranslationServer.set_locale("de")


func test_wechsel_wirkt_im_lager() -> void:
	var lager := TalLager.new()
	lager.refresh(Profile.new(), false)
	lager.show_map(MapData.DEFAULT_ID)
	TranslationServer.set_locale("en")
	lager.notification(Node.NOTIFICATION_TRANSLATION_CHANGED)
	eq(lager.map_button.text, "Map: Spring Meadow", "neu gebaut")
	TranslationServer.set_locale("de")
	lager.notification(Node.NOTIFICATION_TRANSLATION_CHANGED)
	eq(lager.map_button.text, "Karte: Quellwiese", "und zurück")
	lager.free()


## msgid -> {"forms": [msgstr...], "plural": msgid_plural}
func _entries() -> Dictionary:
	var out: Dictionary = {}
	var line_re := RegEx.create_from_string("^(msgid|msgid_plural|msgstr(?:\\[\\d\\])?) \"(.*)\"$")
	var current := ""
	for line: String in FileAccess.get_file_as_string(PO).split("\n"):
		var found := line_re.search(line.strip_edges())
		if found == null:
			continue
		var key := found.get_string(1)
		var value := found.get_string(2).replace("\\\"", "\"")
		if key == "msgid":
			current = value
			if not current.is_empty():
				ok(not out.has(current), "doppelt: " + current)
				out[current] = {"forms": []}
		elif current.is_empty():
			continue
		elif key == "msgid_plural":
			out[current]["plural"] = value
		else:
			(out[current]["forms"] as Array).append(value)
	return out


func _placeholders(text: String) -> Array:
	var out: Array = []
	for found: RegExMatch in RegEx.create_from_string("%[-+0-9.]*[dsf]|%%").search_all(text):
		out.append(found.get_string())
	return out


## Zeichenketten, die nach Spieltext aussehen: groß begonnen, mit Umlaut oder mit Leerzeichen,
## dazu alles, was direkt angezeigt oder an die Übersetzung gereicht wird.
func _texts_in_code() -> PackedStringArray:
	var literal := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"|#")
	var no_text := RegEx.create_from_string("(push_warning|push_error|print|preload|load|Color|NodePath|call_group)\\(\"[^\"]*\"|\"(res|user)://[^\"]*\"")
	var looks := RegEx.create_from_string("^[A-ZÄÖÜ]|[äöüÄÖÜß]|[A-Za-z]{2,} | [A-Za-z]{2,}|%[ds].* [A-Za-z]")
	var word := RegEx.create_from_string("[A-Za-zÄÖÜäöüß]{2,}")
	var shown := RegEx.create_from_string("(?:\\.text = |_text = |_say\\(|\\btr\\(|Sprache\\.t\\(|Sprache\\.n\\(|TalUi\\.(?:label|centered|paragraph|button)\\()$")
	var out: PackedStringArray = []
	for path: String in _files():
		for raw: String in FileAccess.get_file_as_string(path).split("\n"):
			var line := no_text.sub(raw, "", true)
			for found: RegExMatch in literal.search_all(line):
				if found.get_string() == "#":
					break
				var text := found.get_string(1)
				if word.search(text) == null:
					continue
				if looks.search(text) != null or shown.search(line.left(found.get_start())) != null:
					out.append(text)
	return out


func _files() -> PackedStringArray:
	var out: PackedStringArray = []
	var open: Array = SOURCES.duplicate()
	while not open.is_empty():
		var path: String = open.pop_back()
		if path.ends_with(".gd"):
			out.append(path)
			continue
		for folder: String in DirAccess.get_directories_at(path):
			# Entwickler-Werkzeuge zeigen Spielern nichts.
			if folder != "dev":
				open.append(path.path_join(folder))
		for file: String in DirAccess.get_files_at(path):
			if file.ends_with(".gd"):
				out.append(path.path_join(file))
	return out
