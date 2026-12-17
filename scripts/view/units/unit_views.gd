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
var _signs := ImmediateMesh.new()
var _ink := StandardMaterial3D.new()
var _drawing := false
var _gates: Array[Label3D] = []
var _leaf_leader := false
var _marked_wave := -1
var _marked_routes: Array[int] = []


func bind(p_sim: BattleSim) -> void:
	sim = p_sim
	_shadows = FigureShadows.new()
	add_child(_shadows)
	_ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ink.vertex_color_use_as_albedo = true
	_ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	var marks := MeshInstance3D.new()
	marks.mesh = _signs
	marks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(marks)
	if sim.map.path_count() > 1:
		for i in sim.map.path_count():
			var line := sim.map.path_points(i)
			var pos := line[0].lerp(line[1], 0.6)
			if sim.map.id == "windgrat":
				pos = line[1].lerp(line[2], 0.48) if i == 0 else Vector2(0, -4)
			var letter := Label3D.new()
			letter.text = String.chr(65 + i)
			letter.position = Vector3(pos.x, 1.15, pos.y)
			letter.font_size = 82
			letter.outline_size = 18
			letter.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			letter.modulate = Color("ffe28a")
			add_child(letter)
			_gates.append(letter)
	sim.monster_placed.connect(_on_monster_placed)
	sim.monster_upgraded.connect(_on_monster_upgraded)
	sim.monster_removed.connect(_on_monster_removed)
	sim.monster_attacked.connect(_on_monster_attacked)
	sim.ability_used.connect(_on_skill)
	sim.enemy_spawned.connect(_on_enemy_spawned)
	sim.enemy_damaged.connect(_on_enemy_damaged)
	sim.enemy_died.connect(_on_enemy_gone)
	sim.enemy_leaked.connect(_on_enemy_gone)
	sim.wave_cleared.connect(_on_wave_cleared)
	sim.guardian_cast.connect(_cast_spell)


func _cast_spell(boss: EnemyUnit, _targets: PackedVector2Array) -> void:
	if _enemies.has(boss):
		(_enemies[boss] as UnitFigure).cast_spell()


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
	_signs.clear_surfaces()
	_drawing = false
	_terrain_signs()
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
		if e.alive:
			_enemy_signs(e, figure)
	if _drawing:
		_signs.surface_end()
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
	figure.casting = 1.0 - e.cast_left / GuardianArts.CHARGE if e.cast_left > 0.0 else 0.0
	figure.rushing = e.rush_left > 0.0 or e.dash_left > 0.0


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


func _on_skill(m: MonsterUnit, ability: String, at: Vector2, targets: Array) -> void:
	if not _monsters.has(m):
		return
	if at == m.pos and not targets.is_empty() and targets[0] is EnemyUnit:
		at = targets[0].pos
	var delay := float(FxAbilities.IMPACT.get(ability, 0.2)) / sqrt(maxf(_speed(), 1.0))
	(_monsters[m] as UnitFigure).perform_skill(Vector3(at.x, 0.0, at.y), delay)


func _on_monster_attacked(m: MonsterUnit, target: EnemyUnit, _victims: Array) -> void:
	(_monsters[m] as UnitFigure).attack(Vector3(target.pos.x, 0.0, target.pos.y))


func _on_enemy_spawned(e: EnemyUnit) -> void:
	var figure := UnitFactory.enemy(e.id)
	if not _leaf_leader and sim.map.id == "quellwiese" and e.wave == sim.map.campaign_waves and e.id == "nebling":
		_leaf_leader = true
		figure.scale *= 1.55
	figure.shared_shadow = true
	figure.position = Vector3(e.pos.x, 0.0, e.pos.y)
	# Gleich in Laufrichtung, sonst drehen sich alle erst am Eingang um.
	var ahead := sim.map.position_at(e.distance + 0.5, e.path_index) - e.pos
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


## Alle Vorzeichen teilen sich eine einzige dynamische Geometrie.
func _stroke(a: Vector3, b: Vector3, width: float, color: Color) -> void:
	if not _drawing:
		_signs.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _ink)
		_drawing = true
	var normal := Vector3(a.z - b.z, 0, b.x - a.x).normalized() * width
	_signs.surface_set_color(color)
	for point: Vector3 in [a + normal, b + normal, b - normal, b - normal, a - normal, a + normal]:
		_signs.surface_add_vertex(point)


func _circle(at: Vector2, height: float, radius: float, color: Color, amount := 1.0) -> void:
	var center := Vector3(at.x, height, at.y)
	var prev := center + Vector3.RIGHT * radius
	for k in range(1, 25):
		var angle := k * TAU / 24 * amount
		var point := center + Vector3(cos(angle), 0, sin(angle)) * radius
		_stroke(prev, point, 0.048, color)
		prev = point


func _terrain_signs() -> void:
	var map := sim.map
	var next := sim.wave + 1
	if not _gates.is_empty() and _marked_wave != next:
		_marked_wave = next
		_marked_routes.clear()
		for group: Array in CampaignCatalog.wave_groups(map.id, next):
			_marked_routes.append(int(group[4]) if group.size() > 4 else 0)
	for i in _gates.size():
		var marker := _gates[i]
		var open := i < sim.active_paths(next)
		marker.modulate = Color("ffe28a") if open else Color("9688a6")
		if not sim.wave_active and i in _marked_routes:
			_circle(Vector2(marker.position.x, marker.position.z), 0.12, 0.65, Color("ffe28a"))
	match map.hazard:
		"sternenrune":
			var slot := sim.wave % map.slots.size()
			_circle(map.slots[slot], 0.18, 1.05, Color("8edcff"))
			if sim.star_slot >= 0:
				_circle(map.slots[sim.star_slot], 0.24, 1.18, Color("ffcd46"))
		"geysir":
			var clock := sim.hazard_time() / BattleSim.GEYSER_PERIOD
			_circle(MapData.STEAM_CENTER, 0.09, MapData.STEAM_RADIUS, Color("ffce79") if clock > 0.7 else Color("8df9fa"), clock)
			if clock < 0.12 and sim.wave_active:
				for i in 6:
					var v := Vector2.from_angle(i * TAU / 6) * 4.2
					_circle(v, clock * 10, 0.22 + 3.2 * clock, Color("e1ffff"))
		"wind":
			if sim.hazard_time() >= 3.0:
				for i in 4:
					var x := i * 2.1 - 3.0
					var color := Color("ffdd72") if sim.hazard_time() < 5.0 else Color("ffffff")
					for side: int in [-1, 1]:
						_stroke(Vector3(x, 0.12, -4 + side * 0.34), Vector3(x + 0.5, 0.12, -4), 0.06, color)


func _enemy_signs(e: EnemyUnit, figure: UnitFigure) -> void:
	var at := Vector3(e.pos.x, 0.85, e.pos.y)
	if e.link != null and e.link.alive and e.link.shield > 0:
		_stroke(at, Vector3(e.link.pos.x, 0.85, e.link.pos.y), 0.055, Color("fff5fa"))
	if e.exposed > 0:
		_circle(e.pos, 0.15, 0.69, Color("72ffe0"))
	match e.id:
		"harzschnecke":
			figure.part_node("shell").visible = not e.shell_lost
		"nebelhirsch":
			figure.head_pitch = 0.7 if figure.rushing else 0.31 * figure.casting + (0.24 if e.phase >= 2 else 0.0)
		"gischtkoloss":
			figure.part_node("plate-1").visible = e.phase < 2
			figure.part_node("plate1").visible = e.phase < 3
		"basaltkneifer":
			figure.claw_spread = 0.87 if e.exposed > 0 else -0.32
		"kohlenpanzer":
			figure.part_node("carapace").scale = Vector3.ONE * (0.76 if e.exposed > 0 else 1.0)
		"finsterniskern":
			figure.part_node("eclipse").visible = not e.reinforcement_sent
			if not e.reinforcement_sent:
				_circle(e.pos, 0.18, 0.81, Color("ffce56"), 1.0 - e.age / 6.0)
				var path := sim.map.path_points(sim.reinforcement_path(e))
				_circle(path[0], 0.23, 1.3, Color("ffce56"))
		"wolkenrochen":
			if e.dash_wait <= 1.8 or e.dash_left > 0:
				_circle(e.pos, 0.12, 0.69, Color("b1faff"))
		"nebelfuerst_erwacht":
			_circle(sim.map.path_points(sim.boss_arm(e))[0], 0.15, 1.46, Color("ffc474"))
		"aschefuerst":
			_circle(e.pos, 0.1, 1.55, Color("85e4ff") if e.phase == 2 else Color("ff7626"))
	if e.is_boss() and e.breath_wait > 0 and e.breath_wait <= 2.0:
		var rule: Dictionary = EnemyCatalog.ALL[e.id].phases[e.phase - 1]
		if rule.has("breath"):
			_circle(e.pos, 0.18, float(rule.breath.radius), Color("ff829b"))
