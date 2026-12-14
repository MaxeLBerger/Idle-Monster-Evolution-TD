class_name UnitViews
extends Node3D
## Hält zu jedem Monster und Gegner der Simulation eine Figur. Gehört der Figuren-Session.

## Anzeigegröße auf dem Spielfeld je Stufe: die Knirpse wären aus der Kampfkamera sonst
## nur gut 30 Pixel hoch und ihre Silhouetten nicht zu unterscheiden.
const FIELD_SCALE: Array[float] = [1.25, 1.12, 1.0]

var sim: BattleSim
var _monsters: Dictionary = {}
var _enemies: Dictionary = {}
var _range_slot: int = -1


func bind(p_sim: BattleSim) -> void:
	sim = p_sim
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


func _process(_delta: float) -> void:
	for e: EnemyUnit in _enemies:
		var figure: UnitFigure = _enemies[e]
		var next := Vector3(e.pos.x, 0.0, e.pos.y)
		var step := next - figure.position
		if step.length_squared() > 0.000001:
			figure.face(_walk_yaw(step.x, step.z))
		figure.position = next


## Laufrichtung, ein Stück zur Kamera (+Z) gedreht, damit man die Gesichter sieht.
func _walk_yaw(x: float, z: float) -> float:
	return lerp_angle(atan2(x, z), 0.0, 0.3)


func _on_monster_placed(m: MonsterUnit) -> void:
	var figure := UnitFactory.monster(m.id, m.stage)
	figure.position = Vector3(m.pos.x, 0.0, m.pos.y)
	figure.scale = Vector3.ONE * FIELD_SCALE[clampi(m.stage, 1, FIELD_SCALE.size()) - 1]
	add_child(figure)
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
	figure.position = Vector3(e.pos.x, 0.0, e.pos.y)
	# Gleich in Laufrichtung, sonst drehen sich alle erst am Eingang um.
	var ahead := sim.map.position_at(e.distance + 0.5) - e.pos
	figure.rotation.y = _walk_yaw(ahead.x, ahead.y)
	figure.face(figure.rotation.y)
	add_child(figure)
	figure.appear()
	_enemies[e] = figure


func _on_enemy_damaged(e: EnemyUnit, _amount: float, _source: MonsterUnit) -> void:
	if _enemies.has(e):
		var figure: UnitFigure = _enemies[e]
		figure.hurt()
		figure.set_health(e.hp / e.max_hp)


func _on_enemy_gone(e: EnemyUnit) -> void:
	if _enemies.has(e):
		(_enemies[e] as UnitFigure).vanish()
		_enemies.erase(e)


func _on_wave_cleared(_wave: int, _gold: int) -> void:
	for figure: UnitFigure in _monsters.values():
		figure.celebrate()
		figure.face(0.0)
