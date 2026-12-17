extends Node
## Autoload "Platform": was vom Gerät abhängt. 3D-Auflösung auf dem Handy, Zurück-Taste,
## Speichern beim Wegwischen der App und der Start des Leistungslaufs (--bench).

## Zurück-Taste gedrückt. `confirmed` = false: die Oberfläche darf reagieren (im Lager zeigt sie
## "Noch einmal für Zurück"). true: zweiter Druck im Lager, das Spiel schließt.
signal back_pressed(confirmed: bool)

const BENCH_SCRIPT := "res://scripts/dev/bench.gd"

var _last_back_ms: int = -1


## Schon hier: in _ready wäre die Hauptszene bereits im Baum.
func _enter_tree() -> void:
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("--bench"):
		get_tree().node_added.connect(_on_node_added)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("mobile"):
		get_window().size_changed.connect(_apply_render_scale)
		_apply_render_scale()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			save_now()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			back(Time.get_ticks_msec())


func save_now() -> void:
	var main := get_tree().current_scene as Main
	if main != null and main.profile != null:
		main.save_profile()


## Im Kampf und in Fenstern wirkt "Zurück" wie Esc (Pause, schließen). Ganz außen schließt
## erst der zweite Druck das Spiel.
func back(now_ms: int) -> void:
	var main := get_tree().current_scene as Main
	var at_root := main != null and main.sim == null and main.hub.visible and main.hub.lager.visible
	var quits := PlatformRules.back_quits(at_root, _last_back_ms, now_ms)
	_last_back_ms = now_ms if at_root and not quits else -1
	back_pressed.emit(quits)
	if quits:
		save_now()
		get_tree().quit()
		return
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = "ui_cancel"
		event.pressed = pressed
		Input.parse_input_event(event)


func _apply_render_scale() -> void:
	get_tree().root.scaling_3d_scale = PlatformRules.render_scale(get_window().size)


## Der Leistungslauf hängt sich ein, bevor Main seinen Spielstand lädt: der echte bleibt unberührt.
func _on_node_added(node: Node) -> void:
	var main := node as Main
	if main == null:
		return
	get_tree().node_added.disconnect(_on_node_added)
	var bench: Node = (load(BENCH_SCRIPT) as GDScript).new()
	bench.call("prepare", main)
	main.ready.connect(func() -> void:
		add_child(bench)
		bench.call("run", main), CONNECT_ONE_SHOT)
