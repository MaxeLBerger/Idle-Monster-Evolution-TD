class_name TalBackdrop
extends SubViewportContainer
## Das Tal hinter Titel und Lager: ValleyView mit den Monstern des Teams auf der Wiese.

const FEET_Z := 7.6
const SPACING := 2.25
const CENTER_X := 1.0

var camera: Camera3D
var figures: Dictionary = {}

var _viewport: SubViewport
var _valley: ValleyView
var _trophies: Node3D
var _stage: Node3D
var _biome_id: String = MapData.DEFAULT_ID
var _trophy_mask: int = -1
var _shown: Array = []
var _time: float = 0.0


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.msaa_3d = Viewport.MSAA_2X
	_viewport.gui_disable_input = true
	if OS.has_feature("mobile"):
		_viewport.scaling_3d_scale = 0.75
		_viewport.msaa_3d = Viewport.MSAA_DISABLED
	add_child(_viewport)
	var settings := GameSettings.load_from(TalSettings.shared_path())
	ValleyView.calm_motion = TalSettings.calm()
	ValleyView.low_detail = settings.effective_quality(OS.has_feature("mobile")) != "hoch"
	UnitFigure.calm_motion = TalSettings.calm()
	_valley = ValleyView.new()
	_viewport.add_child(_valley)
	_valley.build(MapData.new(_biome_id))
	_trophies = Node3D.new()
	_viewport.add_child(_trophies)
	_stage = Node3D.new()
	_viewport.add_child(_stage)
	camera = Camera3D.new()
	camera.fov = 40.0
	camera.position = Vector3(CENTER_X, 3.1, 15.6)
	camera.rotation_degrees = Vector3(-14.0, 0, 0)
	_viewport.add_child(camera)
	camera.current = true


## Wechselt die 3D-Kulisse im Lager passend zum gewählten Ort oder Lieblings-Biom.
func set_biome(map_id: String) -> void:
	var target := map_id if MapData.MAPS.has(map_id) else MapData.DEFAULT_ID
	if target == _biome_id:
		return
	_biome_id = target
	if _valley != null:
		_valley.queue_free()
	_valley = ValleyView.new()
	_viewport.add_child(_valley)
	_viewport.move_child(_valley, 0)
	_valley.build(MapData.new(_biome_id))


## Zeigt kleine Siegesbanner der gemeisterten Akte hinter dem Team am Wiesenrand.
func set_trophies(p: Profile) -> void:
	var mask := 0
	for act: Dictionary in CampaignCatalog.ACTS:
		var maps: Array = act["maps"]
		var boss_map := String(maps[maps.size() - 1])
		if CampaignProgress.stars_for(p, boss_map) > 0:
			mask |= (1 << int(act["id"]))
	if mask == _trophy_mask:
		return
	_trophy_mask = mask
	for child in _trophies.get_children():
		child.queue_free()
	for i in CampaignCatalog.ACTS.size():
		var act: Dictionary = CampaignCatalog.ACTS[i]
		if (mask & (1 << int(act["id"]))) == 0:
			continue
		var kit := MeshKit.new()
		kit.tube(PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 2.2, 0)]), PackedFloat32Array([0.07, 0.05]), 6, Color("7d5639"), true)
		kit.box(Transform3D(Basis.IDENTITY, Vector3(0.36, 1.78, 0)), Vector3(0.66, 0.54, 0.05), act["color"] as Color)
		var node := MeshInstance3D.new()
		node.mesh = kit.mesh()
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = 0.85
		node.material_override = mat
		node.position = Vector3(CENTER_X + (i - 2) * 3.1, 0.0, 4.2)
		_trophies.add_child(node)


func set_active(active: bool) -> void:
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if active else SubViewport.UPDATE_DISABLED
	_viewport.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	set_process(active)


## Stellt die Monster des Teams auf. Baut nur um, wenn sich Team oder Stufen geändert haben.
func set_team(p: Profile) -> void:
	var wanted: Array = []
	for id: String in p.team:
		if p.monsters.has(id):
			wanted.append([id, int(p.monsters[id]["stage"])])
	if wanted == _shown:
		return
	_shown = wanted
	TalUi.clear(_stage)
	figures.clear()
	for i in wanted.size():
		var id: String = wanted[i][0]
		var figure := UnitFactory.monster(id, int(wanted[i][1]))
		figure.position = slot_position(i, wanted.size())
		figure.rotation.y = -(figure.position.x - CENTER_X) * 0.06
		_stage.add_child(figure)
		figures[id] = figure


## Platz im flachen Bogen, Mitte vorn.
static func slot_position(index: int, count: int) -> Vector3:
	var offset := index - (count - 1) * 0.5
	return Vector3(CENTER_X + offset * SPACING, 0, FEET_Z - absf(offset) * 0.28)


## Bildschirmpunkt über dem Kopf einer Figur.
func head_point(id: String) -> Vector2:
	var figure: UnitFigure = figures.get(id)
	if figure == null or not camera.is_inside_tree():
		return Vector2.INF
	# Die Höhe der Figur, nicht ihre Hüllbox: Balken und Ringe liegen weit darüber hinaus.
	return camera.unproject_position(figure.position + Vector3(0, figure.height + 0.05, 0))


func _process(delta: float) -> void:
	if TalSettings.calm():
		return
	_time += delta
	camera.position.x = CENTER_X + sin(_time * 0.11) * 0.35
	camera.position.y = 3.1 + sin(_time * 0.17) * 0.08
