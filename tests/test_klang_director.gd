extends TestCase
## Der Direktor ohne Szenenbaum: Zustände, Jingles, Lautstärken und das Verhalten im Gedränge.

const Stimmen := preload("res://scripts/audio/stimmwahl.gd")


func _neu() -> AudioDirector:
	var a := AudioDirector.new()
	a.bereite()
	return a


func _sim() -> BattleSim:
	var team := {}
	for id: String in MonsterCatalog.ALL:
		team[id] = {"stage": 2, "level": 5}
	return BattleSim.new(MapData.new(), team)


func _gegner(id: String) -> EnemyUnit:
	var e := EnemyUnit.new()
	e.id = id
	return e


func test_busse_und_lautstaerken() -> void:
	var a := _neu()
	for bus: String in AudioDirector.BUSSE:
		ok(AudioServer.get_bus_index(bus) > 0, "Bus " + bus)
	a.set_volume("Musik", 0.5)
	eq(a.get_volume("Musik"), 0.5, "gemerkt")
	ok(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Musik")) - linear_to_db(0.5)) < 0.01, "Pegel")
	a.set_volume("Musik", 0.0)
	ok(AudioServer.is_bus_mute(AudioServer.get_bus_index("Musik")), "stumm")
	a.set_volume("Musik", 2.0)
	eq(a.get_volume("Musik"), 1.0, "begrenzt")
	a.free()


class Einstellungen:
	var volume_master := 0.5
	var volume_music := 0.25
	var volume_sfx := 0.75


func test_einstellungen_des_spiels_werden_uebernommen() -> void:
	var a := _neu()
	a.wende_einstellungen_an(Einstellungen.new())
	eq(a.get_volume("Master"), 0.5, "Gesamt")
	eq(a.get_volume("Musik"), 0.25, "Musik")
	eq(a.get_volume("Effekte"), 0.75, "Effekte")
	eq(a.get_volume("Umgebung"), 0.75, "Umgebung folgt den Effekten")
	a.set_volume("Master", 1.0)
	a.free()


func test_musik_folgt_dem_geschehen() -> void:
	var a := _neu()
	a.play_hub()
	eq(a.zustand(), "lager", "Lager")
	var sim := _sim()
	a.bind(sim)
	eq(a.zustand(), "kampf", "Kampf")
	eq(a.schicht_pegel(), [1.0, 0.0, 0.0, 0.0], "vor der ersten Welle ruhig")
	sim.start_wave()
	for i in 120:
		a.schritt(1.0 / 60.0)
	eq(a.schicht_pegel(), [1.0, 1.0, 0.0, 0.0], "Trommeln in Welle 1")
	var boss := _gegner("nebelfuerst")
	sim.enemy_spawned.emit(boss)
	eq(a.zustand(), "boss", "Boss-Motiv")
	sim.enemy_died.emit(boss)
	eq(a.zustand(), "kampf", "zurück nach dem Boss")
	sim.battle_lost.emit(1)
	eq(a.zustand(), "stille", "Niederlage")
	a.play_hub()
	eq(a.zustand(), "lager", "wieder im Lager")
	ok(not sim.monster_attacked.is_connected(a._on_angriff), "alter Kampf abgehängt")
	a.free()


func test_volles_gedraenge_bleibt_in_den_grenzen() -> void:
	var a := _neu()
	var sim := _sim()
	a.bind(sim)
	sim.tau = 100000
	var platz := 0
	for id: String in MonsterCatalog.ALL:
		sim.place(id, platz)
		platz += 1
	sim.wave = 18
	sim.start_wave()
	for i in 80:
		sim._spawn("motte", sim.wave)
	var meiste := 0
	for bild in 900:
		# Vierfaches Tempo.
		for k in 4:
			sim.tick(1.0 / 60.0)
		a.schritt(1.0 / 60.0)
		meiste = maxi(meiste, a.stimmen.aktive(a._uhr))
	ok(sim.kills > 40, "es wurde gekämpft")
	ok(meiste > 3 and meiste <= Stimmen.STIMMEN, "Stimmen: %d" % meiste)
	a.free()


func test_knoepfe_bekommen_einen_klang() -> void:
	var a := _neu()
	var knopf := Button.new()
	a._on_knoten(knopf)
	a._on_knoten(knopf)
	eq(knopf.pressed.get_connections().size(), 1, "genau einmal verbunden")
	a.schritt(1.0)
	knopf.pressed.emit()
	eq(a.stimmen.aktive(a._uhr), 1, "klickt")
	a.schritt(1.0)
	knopf.set_meta("klang", "")
	knopf.pressed.emit()
	eq(a.stimmen.aktive(a._uhr), 0, "schweigt auf Wunsch")
	knopf.free()
	a.free()


func test_kauf_uebertoent_den_klick() -> void:
	var a := _neu()
	a.schritt(1.0)
	a.ui("kauf")
	a.ui("klick")
	eq(a.stimmen.aktive(a._uhr), 1, "nur der Kauf")
	a.ui("gibtsnicht")
	a.free()
