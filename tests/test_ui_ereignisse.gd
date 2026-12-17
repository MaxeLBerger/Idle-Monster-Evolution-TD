extends TestCase
## Banner im Lager und Ereignisfenster, ohne Anzeige.


func _hub(p: Profile) -> Hub:
	TalSettings.path = "user://test_ui_ereignisse.cfg"
	TalSettings.reset_cache()
	TalSession.sim = null
	var hub := Hub.new()
	hub.show_title = false
	hub.open(p, "")
	return hub


func _player() -> Profile:
	var p := Profile.new()
	p.account_xp = AccountLevel.total_xp_for(AccountLevel.required_level(Events.UNLOCK))
	p.tutorial = {"seen": [], "done": true}
	return p


func test_neue_spieler_sehen_kein_banner() -> void:
	var hub := _hub(Profile.new())
	ok(not hub.lager.event_button.visible, "verborgen")
	ok(hub.open_event() == null, "kein Fenster")
	hub.free()


func test_banner_nennt_ereignis_und_restzeit() -> void:
	var p := _player()
	var hub := _hub(p)
	var event := Events.current(p, GameClock.now())
	ok(hub.lager.event_button.visible, "sichtbar")
	ok(hub.lager.event_button.text.begins_with(String(event["name"]) + "\n"), "Name")
	ok(hub.lager.event_button.text.contains("noch "), "Restzeit")
	ok(hub.lager.event_button.custom_minimum_size.y >= TalTheme.ZIEL, "Ziel groß genug")
	ok(ResourceLoader.exists("res://assets/ui/icons/event.svg"), "Symbol")
	eq(hub.lager.badge_text("ereignis"), "", "nichts abzuholen")
	hub.free()


func test_fenster_holt_einmal_ab() -> void:
	var p := _player()
	var target := int(Events.current(p, GameClock.now())["tiers"][0]["target"])
	Events.record_battle(p, target, target, GameClock.now())
	var hub := _hub(p)
	eq(hub.lager.badge_text("ereignis"), "1", "Marke am Banner")
	var saved: Array[int] = [0]
	hub.profile_changed.connect(func() -> void: saved[0] += 1)
	hub.lager.event_button.pressed.emit()
	var screen := hub.current_screen() as TalEventScreen
	ok(screen != null, "Fenster offen")
	eq(screen.claim_buttons.size(), 3, "drei Stufen")
	ok(not screen.claim_buttons[0].disabled and screen.claim_buttons[1].disabled, "nur Stufe 1 frei")
	var gold := p.gold
	var before: int = saved[0]
	screen.claim_buttons[0].pressed.emit()
	ok(p.gold > gold, "Belohnung")
	eq(saved[0], before + 1, "gespeichert")
	ok(screen.note.text.begins_with("Abgeholt: "), "Rückmeldung")
	ok(screen.claim_buttons[0].disabled, "Knopf gesperrt")
	eq(screen.claim_buttons[0].text, "Erledigt", "Zustand")
	var after := p.gold
	eq(screen.claim(0), {}, "kein zweites Mal")
	eq(p.gold, after, "Gold unverändert")
	hub.close_screens()
	# Ohne Fensterbaum frischt der Hub das Lager nicht selbst auf.
	hub.lager.refresh(p, false)
	eq(hub.lager.badge_text("ereignis"), "", "Marke weg")
	hub.free()


func test_restzeit_ueber_tage() -> void:
	eq(TalFormat.remaining(3 * GameClock.DAY + 4 * 3600), "3 Tage 4 h", "Tage")
	eq(TalFormat.remaining(GameClock.DAY), "1 Tag 0 h", "ein Tag")
	eq(TalFormat.remaining(3600 + 120), "1 h 2 min", "Stunden")
