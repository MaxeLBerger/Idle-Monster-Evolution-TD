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

## Die Einstellungen der Meta-Regeln, sofern vorhanden.
const EINSTELLUNGEN := "res://scripts/logic/meta/game_settings.gd"
## Grundpegel je Spieler, die Regler der Busse kommen obendrauf.
const MUSIK_DB := -3.0
const UMGEBUNG_DB := -7.0
const JINGLE_DB := -3.0
const BLENDE_SEK := 2.4
const BLENDE_SCHNELL_SEK := 0.7
const SCHICHT_SEK := 1.6
## So stark tritt die Musik zurück, während ein Jingle spielt.
const DUCKEN := 0.3
const JINGLE_WERT := {"welle": 1, "boss_ruf": 2, "sieg": 3, "niederlage": 4}

var sim: BattleSim
var bank := Bank.new()
var stimmen := Stimmen.new()
## Ohne Bildschirm und in Bild- oder Testläufen hört niemand zu: Dann läuft alles mit, nur ohne
## Wiedergabe. So beschallt kein Werkzeuglauf den Rechner, und beim sofortigen Beenden bleibt nichts offen.
var wiedergabe: bool = DisplayServer.get_name() != "headless" \
	and not OS.get_cmdline_user_args().has("--shot") and not OS.get_cmdline_user_args().has("--autotest")

var _volumen := {"Master": 1.0, BUS_MUSIK: 0.7, BUS_EFFEKTE: 0.9, BUS_UMGEBUNG: 0.9}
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
var _bosse: int = 0
var _boss_welle: bool = false
var _rng := RandomNumberGenerator.new()
var _lager: Node
var _profil_stand: Dictionary = {}
var _besonders_um: float = -10.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("klang")
	bereite()
	_lade_einstellungen()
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
	for bus: String in _volumen:
		_wende_an(bus)
	for klang: String in ["lager", "kampf", "boss"]:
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


func bind(p_sim: BattleSim) -> void:
	bereite()
	_loese()
	sim = p_sim
	_bosse = 0
	_boss_welle = false
	_geplant.clear()
	for paar: Array in _verbindungen(sim):
		(paar[0] as Signal).connect(paar[1])
	_schicht_ist = Regeln.schichten(sim.wave, sim.wave_active, sim.enemies.size())
	_setze_zustand("kampf", BLENDE_SEK)


## Kurzer Oberflächenklang: "klick", "kauf", "fehler", "zurueck", "muenzen", "level",
## "verwandlung", "beschwoerung". Unbekanntes klingt wie "klick".
func ui(klang: String) -> void:
	bereite()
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
## Gespeichert werden die Werte nicht hier, sondern in den Einstellungen des Spiels (GameSettings).
func set_volume(bus: String, wert: float) -> void:
	bereite()
	if not _volumen.has(bus):
		push_warning("Unbekannter Klangbus: " + bus)
		return
	_volumen[bus] = clampf(wert, 0.0, 1.0)
	_wende_an(bus)


func get_volume(bus: String) -> float:
	return float(_volumen.get(bus, 0.0))


func _busse_anlegen() -> void:
	for klang in BUSSE:
		if AudioServer.get_bus_index(klang) >= 0:
			continue
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, klang)
		AudioServer.set_bus_send(i, "Master")
		if klang == BUS_EFFEKTE:
			_begrenzer(i, -2.0)
	# Sicherung gegen Übersteuern, wenn viel zugleich klingt.
	_begrenzer(0, -0.5)


func _begrenzer(bus: int, decke_db: float) -> void:
	for i in AudioServer.get_bus_effect_count(bus):
		if AudioServer.get_bus_effect(bus, i) is AudioEffectHardLimiter:
			return
	var effekt := AudioEffectHardLimiter.new()
	effekt.ceiling_db = decke_db
	AudioServer.add_bus_effect(bus, effekt)


## Übernimmt die Lautstärken aus den Einstellungen des Spiels. Die Umgebung folgt den Effekten.
func wende_einstellungen_an(einstellungen: Object) -> void:
	for paar: Array in [["Master", "volume_master"], [BUS_MUSIK, "volume_music"], [BUS_EFFEKTE, "volume_sfx"], [BUS_UMGEBUNG, "volume_sfx"]]:
		var wert: Variant = einstellungen.get(paar[1])
		if wert is float:
			set_volume(paar[0], wert)


func _lade_einstellungen() -> void:
	if ResourceLoader.exists(EINSTELLUNGEN):
		var skript: GDScript = load(EINSTELLUNGEN)
		wende_einstellungen_an(skript.call("load_from"))


func _wende_an(bus: String) -> void:
	var i := AudioServer.get_bus_index(bus)
	if i < 0:
		return
	var wert: float = _volumen[bus]
	AudioServer.set_bus_mute(i, wert <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(wert, 0.001)))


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
	if strom == null or sim == null:
		return
	var ziel := Regeln.schichten(sim.wave, sim.wave_active, sim.enemies.size())
	for i in mini(strom.stream_count, ziel.size()):
		_schicht_ist[i] = move_toward(_schicht_ist[i], ziel[i], delta / SCHICHT_SEK)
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
	p.volume_db = db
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
		_geplant.append([Regeln.FLUGZEIT, _linie("einschlag", m.id), Stimmen.KAMPF, hoehe, -4.0])


func _on_gegner(e: EnemyUnit) -> void:
	if e.id != Regeln.BOSS_ID:
		return
	_bosse += 1
	_boss_welle = true
	jingle("boss_ruf")
	_setze_zustand("boss", BLENDE_SCHNELL_SEK)


func _on_tod(e: EnemyUnit) -> void:
	if e.id == Regeln.BOSS_ID:
		_spiele("boss_tod", Stimmen.OBERFLAECHE, 1.0, 0.0)
		_boss_fort()
	else:
		_spiele("gegner_tod", Stimmen.TOD, clampf(1.3 - float(EnemyCatalog.ALL[e.id]["size"]) * 0.6, 0.7, 1.2), -2.0)


func _on_durchbruch(e: EnemyUnit) -> void:
	_spiele("quelle", Stimmen.WARNUNG, 1.0, 0.0)
	if e.id == Regeln.BOSS_ID:
		_boss_fort()


func _boss_fort() -> void:
	_bosse = maxi(_bosse - 1, 0)
	if _bosse == 0 and _zustand == "boss":
		_setze_zustand("kampf", BLENDE_SEK)


func _on_welle(_welle: int) -> void:
	_boss_welle = false
	_spiele("welle_start", Stimmen.WARNUNG, 1.0, 0.0)


func _on_welle_geschafft(_welle: int, _gold: int) -> void:
	jingle("sieg" if _boss_welle else "welle")
	_boss_welle = false
	_bosse = 0
	if _zustand == "boss":
		_setze_zustand("kampf", BLENDE_SEK)


func _on_verloren(_welle: int) -> void:
	_geplant.clear()
	_setze_zustand("stille", BLENDE_SCHNELL_SEK)
	jingle("niederlage")


# ---------- Knöpfe und Lager ----------

func _suche_knoepfe(knoten: Node) -> void:
	_on_knoten(knoten)
	for kind in knoten.get_children():
		_suche_knoepfe(kind)


func _on_knoten(knoten: Node) -> void:
	if knoten is BaseButton:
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
