extends TestCase
## Jedes benutzte Symbol existiert, Ränder und Thema stimmen.

const UI_DIRS: Array[String] = ["res://scripts/ui", "res://scripts/ui/screens", "res://scripts/ui/widgets"]


func _sources() -> String:
	var all := ""
	for dir: String in UI_DIRS:
		for file: String in DirAccess.get_files_at(dir):
			if file.ends_with(".gd"):
				all += FileAccess.get_file_as_string(dir + "/" + file)
	return all


func test_alle_genannten_symbole_vorhanden() -> void:
	var pattern := RegEx.create_from_string("(?:TalUi\\.(?:icon|icon_texture|amount|icon_button)\\(\"|\"icon\": \")([a-z_]+)\"")
	var names: Dictionary = {}
	for hit: RegExMatch in pattern.search_all(_sources()):
		if not hit.get_string(1).ends_with("_"):
			names[hit.get_string(1)] = true
	ok(names.size() > 15, "Suche findet Symbole")
	for element: String in TalInfo.ELEMENT_NAMES:
		names["elem_" + element] = true
	for way: String in TalLager.WAY_ICONS:
		names[TalLager.WAY_ICONS[way]] = true
	for name: String in names:
		ok(ResourceLoader.exists("res://assets/ui/icons/%s.svg" % name), "Symbol " + name)


func test_jede_linie_hat_element_und_seltenheit() -> void:
	for id: String in MonsterCatalog.ALL:
		var element: String = MonsterCatalog.ALL[id]["element"]
		ok(ResourceLoader.exists("res://assets/ui/icons/%s.svg" % TalInfo.element_icon(element)), "Element von " + id)
		ok(TalInfo.rarity(id) < TalInfo.RARITY_NAMES.size(), "Seltenheit von " + id)


func test_grafiken_laden() -> void:
	for path: String in ["res://assets/ui/logo.svg", "res://assets/ui/altar.svg", "res://assets/ui/icons/chest_big.svg", "res://assets/ui/icons/chest_big_open.svg"]:
		var texture := load(path) as Texture2D
		ok(texture != null and texture.get_width() >= 128, path)


func test_sicherheitsabstaende() -> void:
	var plain := TalSafeArea.margins(Vector2(1600, 900), Rect2(), Vector2(1600, 900))
	eq(plain, Vector4(18, 18, 18, 18), "ohne Kerbe nur Grundabstand")
	# Handy 2400x1080 mit 90 px Kerbe links, Oberfläche 2000x900.
	var notch := TalSafeArea.margins(Vector2(2400, 1080), Rect2(90, 0, 2310, 1080), Vector2(2000, 900))
	eq(notch, Vector4(75, 18, 18, 18), "Kerbe in Oberflächen-Einheiten")


func test_thema_ohne_godot_grau() -> void:
	var theme := TalTheme.theme()
	for type: String in ["Button", "GoldKnopf", "PergamentKnopf", "GruenKnopf"]:
		for state: String in ["normal", "hover", "pressed", "disabled"]:
			ok(theme.get_stylebox(state, type) is TalStyle, "%s %s" % [type, state])
	ok(theme.get_stylebox("panel", "PanelContainer") is TalStyle, "Tafel")
	ok(TalStyle.rounded_points(Rect2(0, 0, 40, 40), 20.0).size() > 8, "Kreisform ohne doppelte Punkte")
