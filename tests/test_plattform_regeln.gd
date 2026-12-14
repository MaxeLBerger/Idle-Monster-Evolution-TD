extends TestCase


func test_3d_aufloesung_wird_nur_auf_hohen_bildschirmen_gesenkt() -> void:
	ok(is_equal_approx(PlatformRules.render_scale(Vector2i(1280, 720)), 1.0), "720p bleibt voll")
	ok(is_equal_approx(PlatformRules.render_scale(Vector2i(2400, 1080)), 900.0 / 1080.0), "1080p auf 900 Zeilen")
	ok(is_equal_approx(PlatformRules.render_scale(Vector2i(1080, 2400)), 900.0 / 1080.0), "Hochformat zählt gleich")
	ok(is_equal_approx(PlatformRules.render_scale(Vector2i(3200, 2000)), PlatformRules.MIN_3D_SCALE), "nie unter die Untergrenze")
	ok(is_equal_approx(PlatformRules.render_scale(Vector2i.ZERO), 1.0), "ohne Fenstergröße voll")


func test_zurueck_braucht_zwei_druecke_in_der_frist() -> void:
	ok(not PlatformRules.back_confirms(-1, 5000), "erster Druck warnt nur")
	ok(PlatformRules.back_confirms(5000, 6500), "zweiter Druck in der Frist gilt")
	ok(not PlatformRules.back_confirms(5000, 5001 + PlatformRules.BACK_WINDOW_MS), "danach wieder Vorwarnung")


func test_kerbe_wird_in_oberflaecheneinheiten_umgerechnet() -> void:
	var m := PlatformRules.safe_margins(Rect2i(100, 0, 2250, 1080), Vector2i(2400, 1080), Vector2(2000, 900))
	ok(is_equal_approx(m.x, 100.0 * 2000.0 / 2400.0), "links")
	ok(is_equal_approx(m.z, 50.0 * 2000.0 / 2400.0), "rechts")
	ok(is_zero_approx(m.y) and is_zero_approx(m.w), "oben und unten frei")
	ok(PlatformRules.safe_margins(Rect2i(), Vector2i(2400, 1080), Vector2(2000, 900)) == Vector4.ZERO, "ohne Angabe keine Ränder")
