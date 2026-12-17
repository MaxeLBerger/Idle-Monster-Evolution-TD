extends TestCase


func test_3d_aufloesung_wird_nur_auf_hohen_bildschirmen_gesenkt() -> void:
	ok(is_equal_approx(PlatformRules.render_scale(Vector2i(1280, 720)), 1.0), "720p bleibt voll")
	ok(is_equal_approx(PlatformRules.render_scale(Vector2i(2400, 1080)), 900.0 / 1080.0), "1080p auf 900 Zeilen")
	ok(is_equal_approx(PlatformRules.render_scale(Vector2i(1080, 2400)), 900.0 / 1080.0), "Hochformat zählt gleich")
	ok(is_equal_approx(PlatformRules.render_scale(Vector2i(3200, 2000)), PlatformRules.MIN_3D_SCALE), "nie unter die Untergrenze")
	ok(is_equal_approx(PlatformRules.render_scale(Vector2i.ZERO), 1.0), "ohne Fenstergröße voll")


func test_zurueck_schliesst_nur_ganz_aussen_und_beim_zweiten_druck() -> void:
	ok(not PlatformRules.back_quits(true, -1, 5000), "erster Druck warnt nur")
	ok(PlatformRules.back_quits(true, 5000, 6500), "zweiter Druck im Lager gilt")
	ok(not PlatformRules.back_quits(true, 5000, 5001 + PlatformRules.BACK_WINDOW_MS), "danach wieder Vorwarnung")
	ok(not PlatformRules.back_quits(false, 5000, 5100), "im Kampf und in Fenstern nie")
