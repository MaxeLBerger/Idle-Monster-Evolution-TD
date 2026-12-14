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
	ok(absf(a.get_volume("Musik") - 0.5) < 0.001, "gemerkt")
	ok(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Musik")) - linear_to_db(0.5)) < 0.01, "Pegel")
	a.set_volume("Musik", 0.0)
	ok(AudioServer.is_bus_mute(AudioServer.get_bus_index("Musik")), "stumm")
	a.set_volume("Musik", 2.0)
	ok(absf(a.get_volume("Musik") - 1.0) < 0.001, "begrenzt")
	a.set_volume("Musik", 0.8)
	a.free()


class Einstellungen:
	var volume_master := 0.5
	var volume_music := 0.25
	var volume_sfx := 0.75


func test_einstellungen_des_spiels_werden_uebernommen() -> void:
	var a := _neu()
	a.wende_einstellungen_an(Einstellungen.new())
	ok(absf(a.get_volume("Master") - 0.5) < 0.001, "Gesamt")
	ok(absf(a.get_volume("Musik") - 0.25) < 0.001, "Musik")
	ok(absf(a.get_volume("Effekte") - 0.75) < 0.001, "Effekte")
	var umgebung := AudioServer.get_bus_index("Umgebung")
	eq(String(AudioServer.get_bus_send(umgebung)), "Effekte", "Umgebung folgt den Effekten")
	a.set_volume("Master", 1.0)
	a.set_volume("Musik", 0.8)
	a.set_volume("Effekte", 1.0)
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


func _klang_nach(a: AudioDirector, ausloesen: Callable) -> bool:
	a.schritt(5.0)
	ausloesen.call()
	a.schritt(0.12)
	return a.stimmen.aktive(a._uhr) > 0


func test_jedes_neue_kampfsignal_klingt() -> void:
	var a := _neu()
	var sim := _sim()
	a.bind(sim)
	var m := sim.place("glutfunk", 0)
	var e := _gegner("klotz")
	var faelle := {
		"Frühstart": func() -> void: sim.wave_called_early.emit(2, 10),
		"Fähigkeit bereit": func() -> void: sim.ability_ready.emit(m),
		"Fähigkeit": func() -> void: sim.ability_used.emit(m, "glutstoss", m.pos, []),
		"Schild bricht": func() -> void: sim.shield_broken.emit(e),
		"Schild neu": func() -> void: sim.shield_restored.emit(e),
		"Heilung": func() -> void: sim.enemy_healed.emit(e, 5.0, e),
		"Teilung": func() -> void: sim.enemy_split.emit(e, []),
		"Sprint": func() -> void: sim.enemy_dashed.emit(e, 1.0),
		"Boss-Phase": func() -> void: sim.boss_phase_changed.emit(e, 2),
		"Boss ruft": func() -> void: sim.boss_summoned.emit(e, []),
		"Nebelhauch": func() -> void: sim.boss_breath.emit(e, [], 2.0),
		"Quelle geheilt": func() -> void: sim.life_restored.emit(1),
	}
	for was: String in faelle:
		ok(_klang_nach(a, faelle[was]), was)
	a.schritt(10.0)
	sim.campaign_cleared.emit(10)
	eq(a._jingle_name, "kampagne", "Kampagnensieg")
	a.free()


func test_sofort_genutzte_faehigkeit_laeutet_nicht() -> void:
	var a := _neu()
	var sim := _sim()
	a.bind(sim)
	var m := sim.place("moosling", 0)
	# Erst spricht der Begrüßungsklang aus.
	a.schritt(5.0)
	a.schritt(5.0)
	sim.ability_ready.emit(m)
	sim.ability_used.emit(m, "wurzelgriff", m.pos, [])
	a.schritt(0.12)
	eq(a.stimmen.aktive(a._uhr), 1, "nur die Fähigkeit")
	a.free()


func test_tau_ist_stark_gedrosselt() -> void:
	var a := _neu()
	var gehoert := 0
	for i in 120:
		var vorher := a._tau_um
		a.ui("tau")
		if a._tau_um != vorher:
			gehoert += 1
		a.schritt(1.0 / 60.0)
	ok(gehoert >= 2 and gehoert <= 5, "höchstens rund zwei je Sekunde: %d in 2 s" % gehoert)
	a.free()


func test_boss_motiv_haelt_bei_ueberlappenden_wellen() -> void:
	var a := _neu()
	var sim := _sim()
	a.bind(sim)
	var boss := _gegner("nebelfuerst")
	boss.wave = 10
	sim.enemies.append(boss)
	sim.enemy_spawned.emit(boss)
	# Der Ruf des Fürsten ist wichtiger als der kleine Jingle und darf erst ausklingen.
	sim.wave_cleared.emit(8, 40)
	eq(a._jingle_name, "boss_ruf", "der Ruf bleibt")
	a.schritt(10.0)
	sim.wave_cleared.emit(9, 50)
	eq(a.zustand(), "boss", "eine frühere Welle endet, der Fürst lebt")
	eq(a._jingle_name, "welle", "kleiner Jingle")
	sim.enemies.erase(boss)
	sim.enemy_died.emit(boss)
	eq(a.zustand(), "kampf", "Fürst besiegt")
	a.schritt(10.0)
	sim.wave_cleared.emit(10, 100)
	eq(a._jingle_name, "sieg", "große Fanfare für die Boss-Welle")
	a.free()


class Mitschrift extends "res://scripts/audio/stimmwahl.gd":
	var gehoert := {}

	func waehle(name: String, wert: int, dauer: float, jetzt: float) -> int:
		var i := super(name, wert, dauer, jetzt)
		if i >= 0:
			gehoert[name] = true
		return i


func test_jede_linie_hat_angriff_und_einschlag() -> void:
	var a := _neu()
	var mitschrift := Mitschrift.new()
	a.stimmen = mitschrift
	var sim := _sim()
	a.bind(sim)
	sim.tau = 100000
	var platz := 0
	for id: String in MonsterCatalog.ALL:
		var slot := platz % sim.map.slots.size()
		if sim.monsters.has(slot):
			sim.sell(slot)
			sim.tau = 100000
		var m := sim.place(id, slot)
		platz += 1
		a.schritt(5.0)
		sim.monster_attacked.emit(m, _gegner("motte"), [])
		for i in 90:
			a.schritt(1.0 / 60.0)
		ok(mitschrift.gehoert.has("angriff_" + id), "Angriff " + id)
		ok(mitschrift.gehoert.has("einschlag_" + id), "Einschlag " + id)
	a.free()
