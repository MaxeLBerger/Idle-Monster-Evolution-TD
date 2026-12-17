extends TestCase
## Vertrag der Kampfanzeige: Signale an main.gd, Zustand aus der Simulation.


func _setup() -> Array:
	TalSettings.path = "user://test_ui_einstellungen.cfg"
	TalSettings.reset_cache()
	var sim := BattleSim.new(MapData.new(), Profile.new().battle_team())
	var hud := Hud.new()
	hud.bind(sim)
	return [hud, sim]


func test_karte_waehlt_und_stellt_auf() -> void:
	var setup := _setup()
	var hud: Hud = setup[0]
	var sim: BattleSim = setup[1]
	var picked: Array[String] = []
	hud.monster_picked.connect(func(id: String) -> void: picked.append(id))
	eq(hud.cards.size(), 3, "Karte je Monster")
	(hud.cards["moosling"] as Button).pressed.emit()
	eq(picked, ["moosling"] as Array[String], "gemeldet")
	eq(hud.picked, "moosling")
	ok(not hud._preview.visible, "beim Bauen ist das Feld frei")
	sim.place("moosling", 1)
	eq(hud.picked, "", "nach dem Aufstellen frei")
	ok(hud._preview.visible, "nach dem Bauen ist die Vorschau wieder da")
	ok((hud.cards["moosling"] as TalMonsterCard).placed, "Karte zeigt im Einsatz")
	(hud.cards["moosling"] as Button).pressed.emit()
	eq(hud.selected_slot(), 1, "Karte eines gesetzten Monsters wählt es")
	eq(picked.size(), 1, "kein neues Aufstellen")
	hud.free()


func test_zu_teuer_wird_nicht_gewaehlt() -> void:
	var setup := _setup()
	var hud: Hud = setup[0]
	var sim: BattleSim = setup[1]
	var picked: Array[String] = []
	hud.monster_picked.connect(func(id: String) -> void: picked.append(id))
	sim.tau = 10
	sim.resources_changed.emit()
	(hud.cards["glutfunk"] as Button).pressed.emit()
	eq(picked.size(), 0, "nichts gemeldet")
	ok(not (hud.cards["glutfunk"] as TalMonsterCard).affordable, "Karte zeigt zu teuer")
	hud.free()


func test_platzfenster_und_befehle() -> void:
	var setup := _setup()
	var hud: Hud = setup[0]
	var sim: BattleSim = setup[1]
	var upgrades: Array[int] = []
	var sales: Array[int] = []
	hud.upgrade_requested.connect(func(slot: int) -> void: upgrades.append(slot))
	hud.sell_requested.connect(func(slot: int) -> void: sales.append(slot))
	hud.show_slot(3)
	ok(not hud.slot_panel.visible, "leerer Platz zeigt nichts")
	sim.place("troepfling", 3)
	hud.show_slot(3)
	ok(hud.slot_panel.visible, "gesetztes Monster zeigt Aktionen")
	hud.slot_panel.upgrade_button.pressed.emit()
	hud.slot_panel.sell_button.pressed.emit()
	eq(upgrades, [3] as Array[int], "stärken")
	eq(sales, [3] as Array[int], "zurückrufen")
	hud.show_slot(-1)
	ok(not hud.slot_panel.visible, "-1 blendet aus")
	hud.free()


func test_tempo_und_pause() -> void:
	var setup := _setup()
	var hud: Hud = setup[0]
	var factors: Array[float] = []
	hud.speed_changed.connect(func(f: float) -> void: factors.append(f))
	(hud.speed_buttons[4] as Button).pressed.emit()
	hud.pause_button.pressed.emit()
	(hud.speed_buttons[2] as Button).pressed.emit()
	var pause := hud.find_children("*", "Control", true, false).filter(func(n: Node) -> bool: return n is TalPauseScreen)
	eq(pause.size(), 1, "Pausenfenster")
	(pause[0] as TalPauseScreen).resume_button.pressed.emit()
	eq(factors, [4.0, 0.0, 2.0] as Array[float], "Pause hält an, danach gilt das gewählte Tempo")
	hud.free()


func test_heimkehren_aus_der_pause() -> void:
	var setup := _setup()
	var hud: Hud = setup[0]
	var left: Array[int] = [0]
	hud.leave_requested.connect(func() -> void: left[0] += 1)
	hud.open_pause()
	var pause := hud.find_children("*", "Control", true, false).filter(func(n: Node) -> bool: return n is TalPauseScreen)
	(pause[0] as TalPauseScreen).leave_button.pressed.emit()
	eq(left[0], 1, "gemeldet")
	if not OS.has_feature("mobile"):
		var quits: Array[int] = [0]
		hud.quit_requested.connect(func() -> void: quits[0] += 1)
		ok((pause[0] as TalPauseScreen).quit_button != null, "Pause hat Beenden")
		(pause[0] as TalPauseScreen).quit_button.pressed.emit()
		eq(quits[0], 1, "Pause meldet Beenden")
	hud.free()


func test_sieg_haelt_an_und_stellt_heimkehren_nach_vorn() -> void:
	var setup := _setup()
	var hud: Hud = setup[0]
	var factors: Array[float] = []
	hud.speed_changed.connect(func(factor: float) -> void: factors.append(factor))
	hud.open_pause(true)
	var pause: TalPauseScreen = hud.find_children("*", "Control", true, false).filter(func(n: Node) -> bool: return n is TalPauseScreen)[0]
	eq(factors, [0.0] as Array[float], "Kampf steht")
	ok(pause.leave_button.get_index() < pause.resume_button.get_index(), "Heimkehren zuerst")
	eq(pause.leave_button.theme_type_variation, &"GoldKnopf", "Heimkehren ist die Hauptwahl")
	hud.free()


func test_wellenknopf() -> void:
	var setup := _setup()
	var hud: Hud = setup[0]
	var sim: BattleSim = setup[1]
	var asked: Array[int] = [0]
	hud.wave_requested.connect(func() -> void: asked[0] += 1)
	hud.wave_button.pressed.emit()
	eq(asked[0], 1, "Welle angefragt")
	sim.start_wave()
	hud.wave_button.pressed.emit()
	eq(asked[0], 1, "während der Welle nicht")
	hud.free()
	DirAccess.remove_absolute(TalSettings.path)
