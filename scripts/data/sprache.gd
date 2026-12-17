class_name Sprache
extends RefCounted
## Deutsch ist die Ausgangssprache; der deutsche Text ist zugleich der Schlüssel der Übersetzung
## (assets/sprache/en.po). Kennt nur den TranslationServer, darum auch aus Regeln und Daten nutzbar.
## Feste Texte an Label und Knopf übersetzt Godot selbst; zusammengesetzte brauchen t() oder n().

const CODES: Array[String] = ["de", "en"]


static func t(text: String) -> String:
	return String(TranslationServer.translate(text))


## Einzahl oder Mehrzahl nach count; die Platzhalter füllt der Aufrufer.
static func n(one: String, many: String, count: int) -> String:
	return String(TranslationServer.translate_plural(one, many, absi(count)))


## Die Wahl des Spielers, ohne Wahl ("") die Systemsprache: Deutsch bei "de", sonst Englisch.
static func code(choice: String, system: String) -> String:
	if CODES.has(choice):
		return choice
	return "de" if system.to_lower().begins_with("de") else "en"


static func apply(choice: String) -> void:
	TranslationServer.set_locale(code(choice, OS.get_locale_language()))


static func current() -> String:
	return "en" if TranslationServer.get_locale().begins_with("en") else "de"


static func decimal_mark() -> String:
	return "." if current() == "en" else ","


static func thousands_mark() -> String:
	return "," if current() == "en" else "."
