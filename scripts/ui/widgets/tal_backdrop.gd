class_name TalBackdrop
extends SubViewportContainer
## Das Tal hinter Titel und Lager: ValleyView mit den Monstern des Teams auf der Wiese.

const FEET_Z := 7.6
const SPACING := 2.25
const CENTER_X := 1.0

var camera: Camera3D
var figures: Dictionary = {}

var _viewport: SubViewport
var _stage: Node3D
var _shown: Array = []
var _time: float = 0.0
var _valley: ValleyView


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
	_stage = Node3D.new()
	_viewport.add_child(_stage)
	camera = Camera3D.new()
	camera.fov = 40.0
	camera.position = Vector3(CENTER_X, 3.1, 15.6)
	camera.rotation_degrees = Vector3(-14.0, 0, 0)
	_viewport.add_child(camera)
	camera.current = true


## Erst im Baum bauen: nur dort starten die Bewegungen der Kulisse.
func _ready() -> void:
	_valley.build(MapData.new())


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
