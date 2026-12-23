class_name TalScreen
extends Control
## Gerüst eines Fensters über dem Lager oder dem Kampf: Abdunkelung, Kopfzeile mit Titel und Schließen.
## Esc oder der Zurück-Knopf schließen es.

signal closed

var header: HBoxContainer
var heading: Label
## Bis zu dessen linker Kante ist neben dem Titel Platz für die Führung.
var header_limit: Control
var body: MarginContainer
var close_button: Button
var safe: TalSafeArea
var shade: ColorRect


func _init(title: String, symbol: String = "", shade_alpha: float = 0.84) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	shade = TalUi.dimmer(shade_alpha)
	shade.color = Color(0.13, 0.08, 0.055, shade_alpha)
	add_child(shade)
	safe = TalSafeArea.new()
	add_child(safe)
	var column := TalUi.vbox(14)
	safe.add_child(column)
	header = TalUi.hbox(14)
	column.add_child(header)
	close_button = TalUi.icon_button("back", "Zurück (Esc)", 72)
	close_button.pressed.connect(close)
	header.add_child(close_button)
	if not symbol.is_empty():
		header.add_child(TalUi.icon(symbol, 56))
	heading = TalUi.label(title, "Titel")
	heading.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(heading)
	header.add_child(TalUi.stretch())
	body = MarginContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(body)


func _ready() -> void:
	TalUi.appear(self)


func close() -> void:
	if is_queued_for_deletion():
		return
	closed.emit()
	if get_parent() != null:
		get_parent().remove_child(self)
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and is_visible_in_tree() and _is_topmost():
		get_viewport().set_input_as_handled()
		close()


func _is_topmost() -> bool:
	var parent := get_parent()
	return parent == null or parent.get_child(parent.get_child_count() - 1) == self
