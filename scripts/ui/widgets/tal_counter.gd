class_name TalCounter
extends PanelContainer
## Vorratsanzeige mit Symbol; der Wert zählt sichtbar hoch oder herunter.

var value: int = 0
var label: Label
var symbol: TextureRect
var _shown: float = 0.0
var _tween: Tween


func _init(icon_name: String, tooltip: String) -> void:
	theme_type_variation = "Plakette"
	tooltip_text = tooltip
	mouse_filter = Control.MOUSE_FILTER_PASS
	var row := TalUi.hbox(8)
	add_child(row)
	symbol = TalUi.icon(icon_name, 38)
	row.add_child(symbol)
	label = TalUi.label("0", "Zahl")
	label.custom_minimum_size.x = 56
	row.add_child(label)


func set_value(next: int, animate: bool = true) -> void:
	var changed := next != value
	value = next
	if _tween != null:
		_tween.kill()
	if not animate or not changed or not is_inside_tree() or TalSettings.calm():
		_show(next)
		return
	_tween = create_tween()
	_tween.tween_method(_show, _shown, float(next), 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	TalUi.pop(symbol, 0.35)


func _show(v: float) -> void:
	_shown = v
	label.text = TalFormat.number(roundi(v))
