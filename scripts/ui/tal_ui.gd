class_name TalUi
extends RefCounted
## Bausteine der Oberfläche: Beschriftungen, Knöpfe, Symbole, Kästen.

static var _icons: Dictionary = {}


static func icon_texture(name: String) -> Texture2D:
	if not _icons.has(name):
		var path := "res://assets/ui/icons/%s.svg" % name
		var texture: Texture2D = null
		if ResourceLoader.exists(path):
			texture = load(path)
		if texture == null:
			push_warning("Symbol fehlt: " + name)
			texture = PlaceholderTexture2D.new()
		_icons[name] = texture
	return _icons[name]


static func icon(name: String, size: float) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = icon_texture(name)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	rect.custom_minimum_size = Vector2(size, size)
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


static func label(text: String, variation: String = "", size: int = 0) -> Label:
	var l := Label.new()
	l.text = text
	if not variation.is_empty():
		l.theme_type_variation = variation
	if size > 0:
		l.add_theme_font_size_override("font_size", size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func centered(text: String, variation: String = "", size: int = 0) -> Label:
	var l := label(text, variation, size)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## Umbrechender Text mit fester Breite.
static func paragraph(text: String, width: float, variation: String = "", size: int = 0) -> Label:
	var l := label(text, variation, size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = width
	return l


static func button(text: String, symbol: String = "", variation: String = "", min_size: Vector2 = Vector2(0, 72)) -> Button:
	var b := Button.new()
	b.text = text
	if not symbol.is_empty():
		b.icon = icon_texture(symbol)
	if not variation.is_empty():
		b.theme_type_variation = variation
	b.custom_minimum_size = min_size
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return b


## Knopf nur mit Symbol, quadratisch.
static func icon_button(symbol: String, tooltip: String, side: float = TalTheme.ZIEL, variation: String = "") -> Button:
	var b := button("", symbol, variation, Vector2(side, side))
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.expand_icon = true
	b.tooltip_text = tooltip
	for state: String in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		var kind := TalTheme.Knopf.HOLZ
		if variation == "GoldKnopf":
			kind = TalTheme.Knopf.GOLD
		elif variation == "PergamentKnopf":
			kind = TalTheme.Knopf.PERGAMENT
		elif variation == "GruenKnopf":
			kind = TalTheme.Knopf.GRUEN
		var style := TalTheme.button_style(kind, "pressed" if state == "hover_pressed" else state)
		style.content_margin_left = side * 0.16
		style.content_margin_right = side * 0.16
		style.content_margin_top = side * (0.20 if state.ends_with("pressed") else 0.12)
		style.content_margin_bottom = side * (0.14 if state.ends_with("pressed") else 0.22)
		b.add_theme_stylebox_override(state, style)
	b.add_theme_constant_override("icon_max_width", int(side))
	return b


static func panel(variation: String = "") -> PanelContainer:
	var p := PanelContainer.new()
	if not variation.is_empty():
		p.theme_type_variation = variation
	return p


static func hbox(separation: int = 12) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", separation)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return box


static func vbox(separation: int = 10) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", separation)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return box


static func space(width: float = 0.0, height: float = 0.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(width, height)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## Dehnt sich in seinem Behälter aus und schiebt Nachbarn auseinander.
static func stretch() -> Control:
	var c := space()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c


static func stars(count: int, maximum: int, size: float) -> HBoxContainer:
	var box := hbox(2)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in maximum:
		box.add_child(icon("star" if i < count else "star_empty", size))
	return box


## Symbol und Wert nebeneinander, zum Beispiel ein Preis.
static func amount(symbol: String, text: String, variation: String = "Zahl", size: float = 34.0) -> HBoxContainer:
	var box := hbox(6)
	box.add_child(icon(symbol, size))
	box.add_child(label(text, variation))
	return box


## Rote Marke mittig über einem Knopf oder einer Karte.
static func badge(parent: Control, top: float = -18.0) -> PanelContainer:
	var panel_node := PanelContainer.new()
	var style := TalStyle.new()
	style.radius = 22.0
	style.rim = 3.0
	style.face_top = Color("f0704f")
	style.face_bottom = Color("b5321f")
	style.shadow = 5.0
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 4
	style.content_margin_bottom = 6
	panel_node.add_theme_stylebox_override("panel", style)
	panel_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var text := centered("", "Zahl", TalTheme.SCHRIFT_TEXT)
	text.custom_minimum_size.x = 20
	text.add_theme_constant_override("outline_size", 4)
	panel_node.add_child(text)
	panel_node.anchor_left = 0.5
	panel_node.anchor_right = 0.5
	panel_node.offset_top = top
	panel_node.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel_node.visible = false
	parent.add_child(panel_node)
	return panel_node


static func set_badge(badge_node: PanelContainer, text: String) -> void:
	badge_node.visible = not text.is_empty()
	(badge_node.get_child(0) as Label).text = text


static func full(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


static func dimmer(alpha: float = 0.62) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = Color(0.07, 0.04, 0.025, alpha)
	full(rect)
	return rect


## Entfernt alle Kinder sofort, damit neu gebaute Inhalte nicht neben alten stehen.
static func clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()


## Kurzes Aufspringen; ohne Baum oder mit ruhiger Bewegung passiert nichts.
static func pop(c: Control, strength: float = 0.14) -> void:
	if not c.is_inside_tree() or TalSettings.calm():
		return
	c.pivot_offset = c.size * 0.5
	c.scale = Vector2.ONE * (1.0 + strength)
	c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func appear(c: Control, delay: float = 0.0) -> void:
	if not c.is_inside_tree():
		return
	c.modulate.a = 0.0
	var tween := c.create_tween()
	tween.tween_interval(delay)
	tween.tween_property(c, "modulate:a", 1.0, 0.22)


## Fokus für die Tastenbedienung. Auf Touch-Geräten ohne sichtbaren Ring.
static func focus(c: Control) -> void:
	if c == null or DisplayServer.is_touchscreen_available():
		return
	# Nur die Nummer merken: ein eingefangener Knopf, der bis dahin freigegeben ist, meldet sonst Fehler.
	var instance := c.get_instance_id()
	var later := func() -> void:
		var target := instance_from_id(instance) as Control
		if target != null and target.is_inside_tree() and target.is_visible_in_tree():
			target.grab_focus()
	later.call_deferred()
