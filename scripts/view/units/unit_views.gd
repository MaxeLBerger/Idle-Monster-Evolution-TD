class_name UnitViews
extends Node3D
## Hält zu jedem Monster und Gegner der Simulation eine Figur. Gehört der Figuren-Session.

## Anzeigegröße auf dem Spielfeld je Stufe: die Knirpse wären aus der Kampfkamera sonst
## nur gut 30 Pixel hoch und gingen im Tal unter. Die Stufen bleiben deutlich verschieden.
const FIELD_SCALE: Array[float] = [1.65, 1.38, 1.12]

## So stark zuckt ein Gegner bei Brandschaden, der alle halbe Sekunde kommt.
const BURN_TWITCH := 0.3
## So viele besiegte Gegner sind höchstens zugleich noch zu sehen (wartend oder schrumpfend); weitere verschwinden sofort in ihren Funken.
const MAX_VANISHING := 10

var sim: BattleSim
## Spieltempo für die Flugzeit der Geschosse. 0: bei der Effektansicht daneben nachsehen.
var tempo: float = 0.0
var _monsters: Dictionary = {}
var _enemies: Dictionary = {}
var _range_slot: int = -1
## Treffer, deren Geschoss noch fliegt: {"enemy", "left", "ratio"}.
var _pending: Array[Dictionary] = []
var _fx: FxView
var _vanishing: Array[UnitFigure] = []
## Besiegte, die noch auf ihren Einschlag warten: {"figure", "left"}.
var _dying: Array[Dictionary] = []
var _shadows: FigureShadows


func bind(p_sim: BattleSim) -> void:
	sim = p_sim
	_shadows = FigureShadows.new()
	add_child(_shadows)
	sim.monster_placed.connect(_on_monster_placed)
	sim.monster_upgraded.connect(_on_monster_upgraded)
	sim.monster_removed.connect(_on_monster_removed)
	sim.monster_attacked.connect(_on_monster_attacked)
	sim.enemy_spawned.connect(_on_enemy_spawned)
	sim.enemy_damaged.connect(_on_enemy_damaged)
	sim.enemy_died.connect(_on_enemy_gone)
	sim.enemy_leaked.connect(_on_enemy_gone)
	sim.wave_cleared.connect(_on_wave_cleared)


## Figur auf einem Bauplatz, sonst null.
func figure_at(slot: int) -> UnitFigure:
	var m: MonsterUnit = sim.monsters.get(slot)
	return _monsters.get(m) if m != null else null


## Figur eines Gegners, solange er lebt.
func figure_of(enemy: EnemyUnit) -> UnitFigure:
	return _enemies.get(enemy)


## Reichweitenkreis des Monsters auf dem Bauplatz zeigen; -1 oder leerer Platz blendet ihn aus.
func show_range(slot: int) -> void:
	var old := figure_at(_range_slot)
	if old != null:
		old.hide_range()
	_range_slot = slot
	var figure := figure_at(slot)
	if figure != null:
		figure.show_range(float(sim.monsters[slot].stats["range"]))


func _process(delta: float) -> void:
	_land_hits(delta)
	var flying := {}
	for hit in _pending:
		flying[hit["enemy"]] = true
	for e: EnemyUnit in _enemies:
		var figure: UnitFigure = _enemies[e]
		var next := Vector3(e.pos.x, 0.0, e.pos.y)
		var step := next - figure.position
		if step.length_squared() > 0.000001:
			figure.face(_walk_yaw(step.x, step.z))
		figure.position = next
		_show_state(e, figure)
		# Heilung und Nachwachsen melden keinen Treffer: Balken nachziehen, sobald nichts mehr fliegt.
		if not flying.has(e):
			var ratio := e.hp / e.max_hp
			if absf(ratio - figure.health()) > 0.004:
				figure.set_health(ratio)
	_place_shadows()
	for m: MonsterUnit in _monsters:
		(_monsters[m] as UnitFigure).set_stun("betaeubt" if m.daze_left > 0.0 else "")


func _place_shadows() -> void:
	_drop_gone()
	var figures: Array[UnitFigure] = []
	figures.assign(_enemies.values())
	figures.append_array(_vanishing)
	for dying in _dying:
		figures.append(dying["figure"])
	_shadows.show_under(figures)


## Fertig geschrumpfte Figuren aus der Liste nehmen.
func _drop_gone() -> void:
	var busy: Array[UnitFigure] = []
	for figure in _vanishing:
		if is_instance_valid(figure) and not figure.is_queued_for_deletion():
			busy.append(figure)
	_vanishing = busy


## Schild, Betäubung und Boss-Phase stehen an der Figur, solange sie gelten.
func _show_state(e: EnemyUnit, figure: UnitFigure) -> void:
	figure.set_shield(e.shield / e.max_shield if e.max_shield > 0.0 else 0.0)
	figure.set_stun(e.stun_kind if e.stun_left > 0.0 else "")
	figure.set_phase(e.phase)


## Spielschritte laufen im Tempo, die Wartezeit hier in echten Sekunden. Dieselben Zeiten wie
## bei den Effekten, damit Zucken und Schadenszahl zusammenfallen.
func _hit_delay(e: EnemyUnit, source: MonsterUnit) -> float:
	if source == null:
		return 0.0
	if e.last_kind == "treffer":
		return float(FxStyle.of(source.element()).flight) / maxf(_speed(), 1.0)
	if e.last_kind == "faehigkeit":
		return float(FxAbilities.IMPACT.get(source.ability, 0.0)) / sqrt(maxf(_speed(), 1.0))
	return 0.0


func _speed() -> float:
	if tempo > 0.0:
		return tempo
	if not is_instance_valid(_fx) and get_parent() != null:
		for node in get_parent().get_children():
			if node is FxView:
				_fx = node
	return _fx.tempo if is_instance_valid(_fx) else 1.0


func _land_hits(delta: float) -> void:
	var i := 0
	while i < _pending.size():
		var hit := _pending[i]
		hit["left"] = float(hit["left"]) - delta
		if float(hit["left"]) > 0.0:
			i += 1
			continue
		_pending.remove_at(i)
		var figure := figure_of(hit["enemy"])
		if figure != null:
			figure.hurt()
			figure.set_health(hit["ratio"])
	for n in range(_dying.size() - 1, -1, -1):
		var dying := _dying[n]
		dying["left"] = float(dying["left"]) - delta
		if float(dying["left"]) <= 0.0:
			_dying.remove_at(n)
			_vanish(dying["figure"])


## Laufrichtung, ein Stück zur Kamera (+Z) gedreht, damit man die Gesichter sieht.
func _walk_yaw(x: float, z: float) -> float:
	return lerp_angle(atan2(x, z), 0.0, 0.3)


func _on_monster_placed(m: MonsterUnit) -> void:
	var figure := UnitFactory.monster(m.id, m.stage)
	figure.position = Vector3(m.pos.x, 0.0, m.pos.y)
	figure.scale = Vector3.ONE * FIELD_SCALE[clampi(m.stage, 1, FIELD_SCALE.size()) - 1]
	add_child(figure)
	figure.set_field(true)
	figure.set_boost(m.boost)
	figure.appear()
	_monsters[m] = figure


func _on_monster_upgraded(m: MonsterUnit) -> void:
	(_monsters[m] as UnitFigure).set_boost(m.boost)


func _on_monster_removed(m: MonsterUnit) -> void:
	(_monsters[m] as UnitFigure).vanish()
	_monsters.erase(m)


func _on_monster_attacked(m: MonsterUnit, target: EnemyUnit, _victims: Array) -> void:
	(_monsters[m] as UnitFigure).attack(Vector3(target.pos.x, 0.0, target.pos.y))


func _on_enemy_spawned(e: EnemyUnit) -> void:
	var figure := UnitFactory.enemy(e.id)
	figure.shared_shadow = true
	figure.position = Vector3(e.pos.x, 0.0, e.pos.y)
	# Gleich in Laufrichtung, sonst drehen sich alle erst am Eingang um.
	var ahead := sim.map.position_at(e.distance + 0.5) - e.pos
	figure.rotation.y = _walk_yaw(ahead.x, ahead.y)
	figure.face(figure.rotation.y)
	add_child(figure)
	figure.appear()
	_enemies[e] = figure
	_show_state(e, figure)


## Die Simulation meldet den Schaden beim Abschuss; gezuckt wird erst beim Einschlag.
func _on_enemy_damaged(e: EnemyUnit, _amount: float, source: MonsterUnit) -> void:
	if not _enemies.has(e):
		return
	var figure: UnitFigure = _enemies[e]
	var ratio := e.hp / e.max_hp
	var wait := _hit_delay(e, source)
	if wait > 0.0:
		_pending.append({"enemy": e, "left": wait, "ratio": ratio})
		return
	figure.hurt(BURN_TWITCH if e.last_kind == "brand" else 1.0)
	figure.set_health(ratio)


func _on_enemy_gone(e: EnemyUnit) -> void:
	if not _enemies.has(e):
		return
	var figure: UnitFigure = _enemies[e]
	_enemies.erase(e)
	# Der Todesstoß fliegt noch: erst beim Einschlag verpuffen.
	var left := 0.0
	for hit in _pending:
		if hit["enemy"] == e and not e.alive:
			left = maxf(left, float(hit["left"]))
	_drop_gone()
	var crowded := _vanishing.size() + _dying.size() >= MAX_VANISHING
	if left > 0.0 and not crowded:
		_dying.append({"figure": figure, "left": left})
	else:
		_vanish(figure, crowded)


func _vanish(figure: UnitFigure, crowded: bool = false) -> void:
	figure.vanish(crowded)
	if not crowded:
		_vanishing.append(figure)


func _on_wave_cleared(_wave: int, _gold: int) -> void:
	for figure: UnitFigure in _monsters.values():
		figure.celebrate()
		figure.face(0.0)
