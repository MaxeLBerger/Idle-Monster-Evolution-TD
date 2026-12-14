extends TestCase

const Bench := preload("res://scripts/dev/bench.gd")


func test_bildzeiten_werden_zusammengefasst() -> void:
	var frames := PackedFloat64Array()
	for i in 90:
		frames.append(10.0)
	for i in 10:
		frames.append(40.0)
	var result := Bench.stats(frames)
	eq(result["frames"], 100, "Bilder")
	eq(result["median_ms"], 10.0, "Median")
	eq(result["p95_ms"], 40.0, "p95 sieht die langsamen Bilder")
	ok(is_equal_approx(result["fps"], 1000.0 / 13.0), "FPS aus der Summe")


func test_grenzwerte_melden_nur_verletzungen() -> void:
	var limits: Dictionary = Bench.LIMITS["pc"]
	var good: Dictionary = {"p95_ms": 9.0, "sim_ms": 1.0, "draw_calls": 200.0}
	ok(Bench.violations(good, limits).is_empty(), "alles im Rahmen")
	var bad := good.duplicate()
	bad["p95_ms"] = 20.0
	eq(Bench.violations(bad, limits).size(), 1, "eine Verletzung")
	ok(Bench.violations(Bench.stats(PackedFloat64Array()), limits).size() > 0, "ohne Messung nie grün")


func test_signal_behandler_werden_ihrem_ordner_zugeordnet() -> void:
	eq(Bench.owner_of("res://scripts/view/fx/fx_view.gd"), "effekte", "Effekte")
	eq(Bench.owner_of("res://scripts/ui/hud.gd"), "oberflaeche", "Oberfläche")
	eq(Bench.owner_of("res://scripts/main.gd"), "main", "Einstieg")
	eq(Bench.owner_of("res://anderes.gd"), "sonstige", "Unbekanntes")


func test_volles_team_kennt_nur_vorhandene_monster() -> void:
	eq(Bench.TEAM.size(), Profile.TEAM_SIZE, "so viele stehen höchstens")
	for id: String in Bench.TEAM:
		ok(MonsterCatalog.ALL.has(id), id)
	for id: String in Bench.ENEMY_KINDS + [Bench.BOSS]:
		ok(EnemyCatalog.ALL.has(id), id)
