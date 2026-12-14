class_name UnitViews
extends Node3D
## Hält zu jedem Monster und Gegner der Simulation eine Figur. Gehört der Figuren-Session.

var sim: BattleSim
var _monsters: Dictionary = {}
var _enemies: Dictionary = {}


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


func _process(_delta: float) -> void:
	for e: EnemyUnit in _enemies:
		var figure: UnitFigure = _enemies[e]
		var next := Vector3(e.pos.x, 0.0, e.pos.y)
		var step := next - figure.position
		if step.length_squared() > 0.000001:
			figure.rotation.y = atan2(step.x, step.z)
		figure.position = next


func _on_monster_placed(m: MonsterUnit) -> void:
	var figure := UnitFactory.monster(m.id, m.stage)
	figure.position = Vector3(m.pos.x, 0.0, m.pos.y)
	add_child(figure)
	_monsters[m] = figure


func _on_monster_upgraded(m: MonsterUnit) -> void:
	(_monsters[m] as UnitFigure).scale = Vector3.ONE * (1.0 + 0.15 * (m.boost - 1))


func _on_monster_removed(m: MonsterUnit) -> void:
	(_monsters[m] as UnitFigure).queue_free()
	_monsters.erase(m)


func _on_monster_attacked(m: MonsterUnit, target: EnemyUnit, _victims: Array) -> void:
	var figure: UnitFigure = _monsters[m]
	var at := Vector3(target.pos.x, 0.0, target.pos.y)
	figure.rotation.y = atan2(at.x - figure.position.x, at.z - figure.position.z)
	figure.attack(at)


func _on_enemy_spawned(e: EnemyUnit) -> void:
	var figure := UnitFactory.enemy(e.id)
	figure.position = Vector3(e.pos.x, 0.0, e.pos.y)
	add_child(figure)
	_enemies[e] = figure


func _on_enemy_damaged(e: EnemyUnit, _amount: float, _source: MonsterUnit) -> void:
	if _enemies.has(e):
		(_enemies[e] as UnitFigure).hurt()


func _on_enemy_gone(e: EnemyUnit) -> void:
	if _enemies.has(e):
		(_enemies[e] as UnitFigure).queue_free()
		_enemies.erase(e)


func _on_wave_cleared(_wave: int, _gold: int) -> void:
	for figure: UnitFigure in _monsters.values():
		figure.celebrate()
