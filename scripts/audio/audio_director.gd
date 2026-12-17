class_name AudioDirector
extends Node
## Musik, Umgebung und Effekte des Tals. Hört nur auf die Signale der Simulation und liest Zustand.
##
## Von außen: play_hub(), bind(sim), ui(name), set_volume(bus, wert), get_volume(bus).
## Knopfklänge hängt der Direktor selbst an jeden BaseButton. Ein Knopf kann mit
## set_meta("klang", "kauf") einen anderen Klang wählen, mit set_meta("klang", "") schweigen.
## Wer keinen Verweis hat: get_tree().call_group("klang", "ui", "verwandlung").

const Bank := preload("klang_bank.gd")
const Regeln := preload("klang_regeln.gd")
const Stimmen := preload("stimmwahl.gd")

const BUS_MUSIK := "Musik"
const BUS_EFFEKTE := "Effekte"
const BUS_UMGEBUNG := "Umgebung"
const BUSSE: Array[String] = [BUS_MUSIK, BUS_EFFEKTE, BUS_UMGEBUNG]

## Startpegel neuer Busse; danach gelten die Regler der Oberfläche.
const BUS_PEGEL := {"Master": 1.0, BUS_MUSIK: 0.8, BUS_EFFEKTE: 1.0, BUS_UMGEBUNG: 1.0}
## Höchstens ein Tauklang in dieser Zeit; kommt der nächste bald danach, steigt die Kette.
const TAU_ABSTAND_SEK := 0.45
const TAU_KETTE_SEK := 1.2
## Grundpegel je Spieler, die Regler der Busse kommen obendrauf.
const MUSIK_DB := -3.0
const UMGEBUNG_DB := -7.0
const JINGLE_DB := -3.0
## Effekte aus dem Spielgeschehen liegen etwas zurück, damit die Musik auch im Gedränge trägt.
const EFFEKT_DB := -3.0
const BLENDE_SEK := 2.4
const BLENDE_SCHNELL_SEK := 0.7
const SCHICHT_SEK := 1.6
## So stark tritt die Musik zurück, während ein Jingle spielt.
const DUCKEN := 0.3
const JINGLE_WERT := {"welle": 1, "boss_ruf": 2, "sieg": 3, "kampagne": 4, "niederlage": 5}

var sim: BattleSim
var bank := Bank.new()
var stimmen := Stimmen.new()
## Ohne Bildschirm und in Bild- oder Testläufen hört niemand zu: Dann läuft alles mit, nur ohne
## Wiedergabe. So beschallt kein Werkzeuglauf den Rechner, und beim sofortigen Beenden bleibt nichts offen.
var wiedergabe: bool = DisplayServer.get_name() != "headless" \
	and not OS.get_cmdline_user_args().has("--shot") and not OS.get_cmdline_user_args().has("--autotest")

var _bereit: bool = false
var _uhr: float = 0.0
var _zustand: String = ""
var _decks := {}
var _schicht_ist: Array[float] = [1.0, 0.0, 0.0, 0.0]
var _spieler: Array[AudioStreamPlayer] = []
var _jingle: AudioStreamPlayer
var _jingle_name: String = ""
var _jingle_rest: float = 0.0
var _duck: float = 1.0
var _umgebung: Array[AudioStreamPlayer] = []
var _vogel: AudioStreamPlayer
var _vogel_in: float = 2.0
var _geplant: Array = []
## Wellen, in denen ein Nebelfürst unterwegs war: deren Ende bekommt die große Fanfare.
var _boss_wellen := {}
var _fx: FxView
var _tau_um: float = -10.0
var _tau_kette: int = 0
var _rng := RandomNumberGenerator.new()
var _lager: Node
var _profil_stand: Dictionary = {}
var _besonders_um: float = -10.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("klang")
	bereite()
	TalSettings.apply_audio()
	for p in _umgebung:
		_starte(p)
	get_tree().node_added.connect(_on_knoten)
	_suche_knoepfe(get_tree().root)


func _exit_tree() -> void:
	for kind in get_children():
		if kind is AudioStreamPlayer:
			kind.stop()
			kind.stream = null


## Legt Busse, Spieler und Einstellungen an. Läuft in _ready, Tests rufen es ohne Szenenbaum auf.
func bereite() -> void:
	if _bereit:
		return
	_bereit = true
	_rng.randomize()
	_busse_anlegen()
	for klang: String in ["lager", "weltkarte", "kampf", "boss"]:
		var p := _neuer_spieler(BUS_MUSIK)
		p.stream = bank.musik(klang)
		_decks[klang] = {"spieler": p, "ist": 0.0, "ziel": 0.0, "tempo": BLENDE_SEK}
	for i in Stimmen.STIMMEN:
		_spieler.append(_neuer_spieler(BUS_EFFEKTE))
	_jingle = _neuer_spieler(BUS_MUSIK)
	_jingle.volume_db = JINGLE_DB
	for klang: String in ["wasser", "wind"]:
		var p := _neuer_spieler(BUS_UMGEBUNG)
		p.stream = bank.musik(klang)
		p.volume_db = UMGEBUNG_DB
		_umgebung.append(p)
	_vogel = _neuer_spieler(BUS_UMGEBUNG)


func _neuer_spieler(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


func _starte(p: AudioStreamPlayer) -> void:
	if wiedergabe and p.is_inside_tree():
		p.play()


# ---------- Vertrag mit main.gd ----------

## Ohne laufenden Kampf (Hub).
func play_hub() -> void:
	bereite()
	var heimkehr := sim != null and not sim.lost and sim.waves_cleared > 0
	_loese()
	_geplant.clear()
	_setze_zustand("lager", BLENDE_SEK)
	if heimkehr:
		jingle("sieg")
	# Der Spielstand ändert sich beim Heimkommen ohne Kauf; neu merken, sobald das Lager offen ist.
	_merke_profil.call_deferred()


## Weltkarte offen: eigenes Thema, falls vorhanden, sonst bleibt das Lager warm laufen.
func play_map() -> void:
	bereite()
	if sim != null:
		return
	var map_stream := bank.musik("weltkarte")
	if map_stream != bank.musik("lager"):
		_setze_zustand("weltkarte", BLENDE_SEK)


func bind(p_sim: BattleSim) -> void:
	bereite()
	_loese()
	sim = p_sim
	_boss_wellen.clear()
	_geplant.clear()
	var akt := sim.map.act if sim.map != null else 1
	var kampf_p: AudioStreamPlayer = _decks["kampf"]["spieler"]
	var boss_p: AudioStreamPlayer = _decks["boss"]["spieler"]
	var kampf_stream := bank.musik_fuer_akt("kampf", akt)
	if kampf_p.stream != kampf_stream:
		kampf_p.stop()
		kampf_p.stream = kampf_stream
	var boss_stream := bank.musik_fuer_akt("boss", akt)
	if boss_p.stream != boss_stream:
		boss_p.stop()
		boss_p.stream = boss_stream
	for paar: Array in _verbindungen(sim):
		(paar[0] as Signal).connect(paar[1])
	_schicht_ist = Regeln.schichten(sim.wave, sim.wave_active, sim.enemies.size())
	_setze_zustand("kampf", BLENDE_SEK)


## Kurzer Oberflächenklang: "klick", "kauf", "fehler", "zurueck", "muenzen", "level",
## "verwandlung", "beschwoerung". Unbekanntes klingt wie "klick".
func ui(klang: String) -> void:
	bereite()
	if klang == "tau":
		_tau()
		return
	var effekt := klang if klang in ["verwandlung", "beschwoerung"] else "ui_" + klang
	if bank.effekt(effekt).is_empty():
		effekt = "ui_klick"
	if effekt != "ui_klick":
		_besonders_um = _uhr
	elif _uhr - _besonders_um < 0.05:
		return
	_spiele(effekt, Stimmen.OBERFLAECHE, 1.0, 0.0)


# ---------- Lautstärke ----------

## `bus`: "Master", "Musik", "Effekte" oder "Umgebung"; `wert` von 0 (stumm) bis 1.
## Gespeichert werden die Werte nicht hier, sondern in den Einstellungen des Spiels (TalSettings).
func set_volume(bus: String, wert: float) -> void:
	bereite()
	var i := AudioServer.get_bus_index(bus)
	if not BUS_PEGEL.has(bus) or i < 0:
		push_warning("Unbekannter Klangbus: " + bus)
		return
	wert = clampf(wert, 0.0, 1.0)
	AudioServer.set_bus_mute(i, wert <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(wert, 0.001)))


func get_volume(bus: String) -> float:
	var i := AudioServer.get_bus_index(bus)
	if i < 0 or AudioServer.is_bus_mute(i):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(i))


func _busse_anlegen() -> void:
	for klang in BUSSE:
		if AudioServer.get_bus_index(klang) >= 0:
			continue
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, klang)
		# Die Umgebung läuft über die Effekte, so wirkt deren Regler auch auf Bach, Wind und Vögel.
		AudioServer.set_bus_send(i, BUS_EFFEKTE if klang == BUS_UMGEBUNG else "Master")
		if klang == BUS_EFFEKTE:
			_begrenzer(i, -2.0)
		set_volume(klang, BUS_PEGEL[klang])
	# Sicherung gegen Übersteuern, wenn viel zugleich klingt.
	_begrenzer(0, -0.5)


func _begrenzer(bus: int, decke_db: float) -> void:
	for i in AudioServer.get_bus_effect_count(bus):
		if AudioServer.get_bus_effect(bus, i) is AudioEffectHardLimiter:
			return
	var effekt := AudioEffectHardLimiter.new()
	effekt.ceiling_db = decke_db
	AudioServer.add_bus_effect(bus, effekt)


## Übernimmt die Lautstärken aus GameSettings (oder etwas mit denselben Feldern).
func wende_einstellungen_an(einstellungen: Object) -> void:
	for paar: Array in [["Master", "volume_master"], [BUS_MUSIK, "volume_music"], [BUS_EFFEKTE, "volume_sfx"]]:
		var wert: Variant = einstellungen.get(paar[1])
		if wert is float:
			set_volume(paar[0], wert)


# ---------- Musik ----------

## "lager", "kampf", "boss" oder "stille".
func zustand() -> String:
	return _zustand


func _setze_zustand(neu: String, sekunden: float) -> void:
	_zustand = neu
	for klang: String in _decks:
		var deck: Dictionary = _decks[klang]
		deck["ziel"] = 1.0 if klang == neu else 0.0
		deck["tempo"] = sekunden


## Spielt ein kurzes Stück über der Musik. Ein wichtigeres läuft nicht gegen ein unwichtigeres aus.
func jingle(klang: String) -> void:
	bereite()
	if not JINGLE_WERT.has(klang):
		return
	if _jingle_rest > 0.0 and int(JINGLE_WERT[klang]) < int(JINGLE_WERT[_jingle_name]):
		return
	_jingle_name = klang
	_jingle.stream = bank.musik(klang)
	_jingle_rest = _jingle.stream.get_length()
	_starte(_jingle)


func _process(delta: float) -> void:
	schritt(delta)


## Ein Zeitschritt: geplante Klänge, Überblendungen, Kampfschichten, Vögel.
func schritt(delta: float) -> void:
	_uhr += delta
	_jingle_rest = maxf(_jingle_rest - delta, 0.0)
	for i in range(_geplant.size() - 1, -1, -1):
		_geplant[i][0] -= delta
		if _geplant[i][0] <= 0.0:
			var g: Array = _geplant.pop_at(i)
			_spiele(g[1], g[2], g[3], g[4])
	_duck = move_toward(_duck, DUCKEN if _jingle_rest > 0.8 else 1.0, delta * 2.0)
	for klang: String in _decks:
		_blende_deck(_decks[klang], delta)
	_mische_schichten(delta)
	_zwitschere(delta)


func _blende_deck(deck: Dictionary, delta: float) -> void:
	deck["ist"] = move_toward(float(deck["ist"]), float(deck["ziel"]), delta / float(deck["tempo"]))
	var p: AudioStreamPlayer = deck["spieler"]
	p.volume_db = MUSIK_DB + Regeln.blende_db(deck["ist"]) + linear_to_db(_duck)
	if float(deck["ist"]) > 0.0 and not p.playing:
		_starte(p)
	elif float(deck["ist"]) <= 0.0 and float(deck["ziel"]) <= 0.0 and p.playing:
		p.stop()


func _mische_schichten(delta: float) -> void:
	var strom := (_decks["kampf"]["spieler"] as AudioStreamPlayer).stream as AudioStreamSynchronized
	# Ohne Kampf bleiben die Schichten stehen, während das Stück ausblendet.
	if sim == null:
		return
	var ziel := Regeln.schichten(sim.wave, sim.wave_active, sim.enemies.size())
	for i in ziel.size():
		_schicht_ist[i] = move_toward(_schicht_ist[i], ziel[i], delta / SCHICHT_SEK)
		# Ein eigenes Kampfstück hat keine Schichten; dann gibt es nichts zu mischen.
		if strom != null and i < strom.stream_count:
			strom.set_sync_stream_volume(i, Regeln.blende_db(_schicht_ist[i]))


func schicht_pegel() -> Array[float]:
	return _schicht_ist.duplicate()


func _zwitschere(delta: float) -> void:
	_vogel_in -= delta
	if _vogel_in > 0.0:
		return
	_vogel_in = _rng.randf_range(3.0, 9.0) if sim == null else _rng.randf_range(7.0, 18.0)
	var rufe := bank.effekt("vogel")
	if rufe.is_empty():
		return
	_vogel.stream = rufe[_rng.randi_range(0, rufe.size() - 1)]
	_vogel.pitch_scale = _rng.randf_range(0.93, 1.08)
	_vogel.volume_db = _rng.randf_range(-12.0, -4.0)
	_starte(_vogel)


# ---------- Effekte ----------

func _spiele(klang: String, wert: int, tonhoehe: float, db: float) -> bool:
	var varianten := bank.effekt(klang)
	if varianten.is_empty():
		return false
	var strom: AudioStream = varianten[_rng.randi_range(0, varianten.size() - 1)]
	if wert < Stimmen.OBERFLAECHE:
		tonhoehe *= _rng.randf_range(0.95, 1.06)
	var i := stimmen.waehle(klang, wert, strom.get_length() / tonhoehe, _uhr)
	if i < 0:
		return false
	var p := _spieler[i]
	p.stream = strom
	p.pitch_scale = tonhoehe
	p.volume_db = db + (EFFEKT_DB if wert < Stimmen.OBERFLAECHE else 0.0)
	_starte(p)
	return true


func _linie(art: String, id: String) -> String:
	var klang := art + "_" + id
	return klang if not bank.effekt(klang).is_empty() else art + "_standard"


# ---------- Kampfsignale ----------

func _verbindungen(s: BattleSim) -> Array:
	return [
		[s.monster_placed, _on_gesetzt],
		[s.monster_upgraded, _on_gestaerkt],
		[s.monster_removed, _on_zurueckgerufen],
		[s.monster_attacked, _on_angriff],
		[s.enemy_spawned, _on_gegner],
		[s.enemy_died, _on_tod],
		[s.enemy_leaked, _on_durchbruch],
		[s.wave_started, _on_welle],
		[s.wave_cleared, _on_welle_geschafft],
		[s.battle_lost, _on_verloren],
		[s.wave_called_early, _on_fruehstart],
		[s.campaign_cleared, _on_kampagne],
		[s.ability_ready, _on_bereit],
		[s.ability_used, _on_faehigkeit],
		[s.shield_broken, _on_schild_bricht],
		[s.shield_restored, _on_schild_neu],
		[s.enemy_healed, _on_heilung],
		[s.enemy_split, _on_teilung],
		[s.hazard_triggered, _on_ort],
		[s.enemy_dashed, _on_sprint],
		[s.guardian_warning, _on_guardian_warning],
		[s.guardian_cast, _on_guardian_cast],
		[s.boss_phase_changed, _on_boss_phase],
		[s.boss_summoned, _on_boss_ruft],
		[s.boss_breath, _on_nebelhauch],
		[s.life_restored, _on_quelle_heil],
	]


func _loese() -> void:
	if sim != null:
		for paar: Array in _verbindungen(sim):
			var signal_: Signal = paar[0]
			if signal_.is_connected(paar[1]):
				signal_.disconnect(paar[1])
	sim = null


func _on_gesetzt(m: MonsterUnit) -> void:
	_spiele("setzen", Stimmen.MONSTER, 1.0, 0.0)
	# Das Monster meldet sich mit seinem eigenen Klang.
	_geplant.append([0.2, _linie("angriff", m.id), Stimmen.MONSTER, Regeln.tonhoehe(m.stage), -3.0])


func _on_gestaerkt(m: MonsterUnit) -> void:
	_spiele("staerken", Stimmen.MONSTER, 1.0 + 0.1 * (m.boost - 2), 0.0)


func _on_zurueckgerufen(_m: MonsterUnit) -> void:
	_spiele("rueckruf", Stimmen.MONSTER, 1.0, 0.0)


func _on_angriff(m: MonsterUnit, _ziel: EnemyUnit, _opfer: Array) -> void:
	var hoehe := Regeln.tonhoehe(m.stage)
	_spiele(_linie("angriff", m.id), Stimmen.KAMPF, hoehe, -5.0)
	if _geplant.size() < Stimmen.STIMMEN:
		# Der Einschlag kommt, wenn das Geschoss da ist; das hängt von Element und Tempo ab.
		var flug := _fx.flight_time(m.element()) if is_instance_valid(_fx) else Regeln.FLUGZEIT
		_geplant.append([flug, _linie("einschlag", m.id), Stimmen.KAMPF, hoehe, -4.0])


func _on_gegner(e: EnemyUnit) -> void:
	if not e.is_boss() and e.id != Regeln.BOSS_ID:
		return
	_boss_wellen[e.wave] = true
	jingle("boss_ruf")
	_setze_zustand("boss", BLENDE_SCHNELL_SEK)


func _on_tod(e: EnemyUnit) -> void:
	if e.is_boss() or e.id == Regeln.BOSS_ID:
		_spiele("boss_tod", Stimmen.OBERFLAECHE, 1.0, 0.0)
		_boss_fort()
	else:
		_spiele("gegner_tod", Stimmen.TOD, clampf(1.3 - float(EnemyCatalog.ALL[e.id]["size"]) * 0.6, 0.7, 1.2), -2.0)


func _on_durchbruch(e: EnemyUnit) -> void:
	_spiele("quelle", Stimmen.WARNUNG, 1.0, 0.0)
	if e.is_boss() or e.id == Regeln.BOSS_ID:
		_boss_fort()


func _boss_fort() -> void:
	# Ein besiegter Gegner steht nicht mehr in der Liste; ein zweiter Boss hält das Motiv.
	if _zustand == "boss" and not sim.enemies.any(func(e: EnemyUnit) -> bool: return e.is_boss() or e.id == Regeln.BOSS_ID):
		_setze_zustand("kampf", BLENDE_SEK)


func _on_welle(_welle: int) -> void:
	# Beim Frühstart (schon eine Welle offen) bläst statt dessen das Kampfhorn.
	if sim.open_waves.size() <= 1:
		_spiele("welle_start", Stimmen.WARNUNG, 1.0, 0.0)


func _on_welle_geschafft(welle: int, _gold: int) -> void:
	jingle("sieg" if _boss_wellen.erase(welle) else "welle")
	_boss_fort()


func _on_verloren(_welle: int) -> void:
	_geplant.clear()
	_setze_zustand("stille", BLENDE_SCHNELL_SEK)
	jingle("niederlage")


func _on_fruehstart(_welle: int, _bonus: int) -> void:
	_spiele("kampfhorn", Stimmen.WARNUNG, 1.0, 0.0)


func _on_kampagne(_welle: int) -> void:
	jingle("kampagne")


func _on_bereit(m: MonsterUnit) -> void:
	# Kurz warten: Löst das Monster von selbst sofort aus, braucht es kein Glöckchen.
	_geplant.append([0.1, "bereit", Stimmen.MONSTER, 1.0, -4.0, m])


func _on_faehigkeit(m: MonsterUnit, _faehigkeit: String, _wo: Vector2, _ziele: Array) -> void:
	_geplant = _geplant.filter(func(g: Array) -> bool: return g.size() < 6 or g[5] != m)
	var art := "faehigkeit_" + m.id
	if bank.effekt(art).is_empty():
		art = "faehigkeit_standard"
	_spiele(art + ("_gross" if m.stage >= 3 else ""), Stimmen.MONSTER, 1.0, -1.0)


func _on_schild_bricht(_e: EnemyUnit) -> void:
	_spiele("schild_bricht", Stimmen.TOD, 1.0, -2.0)


func _on_schild_neu(_e: EnemyUnit) -> void:
	_spiele("schild_neu", Stimmen.LEISE, 1.0, -4.0)


func _on_heilung(_e: EnemyUnit, _menge: float, _heiler: EnemyUnit) -> void:
	_spiele("heilung", Stimmen.LEISE, 1.0, -3.0)


func _on_ort(kind: String) -> void:
	match kind:
		"geysir": _spiele("teilung", Stimmen.LEISE, 0.67, -4.0)
		"finsternis": _spiele("sprint", Stimmen.WARNUNG, 0.65, -2.0)
		"sternenrune": _spiele("schild_neu", Stimmen.LEISE, 1.3, -6.0)


func _on_teilung(_eltern: EnemyUnit, _kinder: Array) -> void:
	_spiele("teilung", Stimmen.TOD, 1.0, -1.0)


func _on_sprint(_e: EnemyUnit, _sekunden: float) -> void:
	_spiele("sprint", Stimmen.LEISE, 1.0, -5.0)


func _on_guardian_warning(boss: EnemyUnit) -> void:
	_spiele("boss_ruft", Stimmen.WARNUNG, 0.76 + boss.phase * 0.045, -5.0)


func _on_guardian_cast(boss: EnemyUnit, _ziele: PackedVector2Array) -> void:
	var klang: String = {"nebelhirsch": "sprint", "gischtkoloss": "teilung", "schleierkoenigin": "schild_neu",
		"aschefuerst": "schild_bricht", "nebelfuerst_erwacht": "boss_phase", "nebelfuerst": "nebelhauch"}[boss.id]
	_spiele(klang, Stimmen.WARNUNG, 0.78, -2.0)


func _on_boss_phase(_boss: EnemyUnit, phase: int) -> void:
	_spiele("boss_phase", Stimmen.OBERFLAECHE, 1.0 + 0.09 * maxi(phase - 2, 0), 0.0)


func _on_boss_ruft(_boss: EnemyUnit, _diener: Array) -> void:
	_spiele("boss_ruft", Stimmen.WARNUNG, 1.0, -2.0)


func _on_nebelhauch(_boss: EnemyUnit, _monster: Array, _sekunden: float) -> void:
	_spiele("nebelhauch", Stimmen.WARNUNG, 1.0, 0.0)


func _on_quelle_heil(_menge: int) -> void:
	_spiele("quelle_heil", Stimmen.WARNUNG, 1.0, 0.0)


## Ein Tautropfen ist angekommen. Es kommen viele: nur ab und zu erklingt einer,
## und eine Kette steigt dabei in der Tonhöhe.
func _tau(_menge: int = 0) -> void:
	if _uhr - _tau_um < TAU_ABSTAND_SEK:
		return
	var kette := mini(_tau_kette + 1, 6) if _uhr - _tau_um < TAU_KETTE_SEK else 0
	if _spiele("ui_tau", Stimmen.LEISE, 1.0 + 0.045 * kette, -4.0):
		_tau_um = _uhr
		_tau_kette = kette


# ---------- Knöpfe und Lager ----------

func _suche_knoepfe(knoten: Node) -> void:
	_on_knoten(knoten)
	for kind in knoten.get_children():
		_suche_knoepfe(kind)


func _on_knoten(knoten: Node) -> void:
	if knoten is FxView:
		# Die Effekte melden ankommende Tautropfen und kennen die Flugzeit der Geschosse.
		_fx = knoten
		if not _fx.tau_arrived.is_connected(_tau):
			_fx.tau_arrived.connect(_tau)
	elif knoten is BaseButton:
		var druck := _on_knopf.bind(knoten)
		if not (knoten as BaseButton).pressed.is_connected(druck):
			(knoten as BaseButton).pressed.connect(druck)
	elif knoten.has_signal("profile_changed"):
		# Das Lager meldet Käufe; am Spielstand lässt sich ablesen, was passiert ist.
		_lager = knoten
		var aenderung := _on_profil
		if not knoten.is_connected("profile_changed", aenderung):
			knoten.connect("profile_changed", aenderung)


func _on_knopf(knopf: BaseButton) -> void:
	var klang: String = knopf.get_meta("klang", "klick")
	if not klang.is_empty():
		ui(klang)


func _profil() -> Dictionary:
	if _lager == null or not is_instance_valid(_lager):
		return {}
	var p: Variant = _lager.get("profile")
	return (p as Profile).to_dict() if p is Profile else {}


func _merke_profil() -> void:
	_profil_stand = _profil()


func _on_profil() -> void:
	var neu := _profil()
	var klang := Regeln.profil_klang(_profil_stand, neu)
	_profil_stand = neu
	if not klang.is_empty():
		ui(klang)
