class_name TalTheme
extends RefCounted
## Farben, Schriftstufen und das gemeinsame Thema (Holz, Messing, Pergament).
## Entworfen auf 1600x900: SCHRIFT_KLEIN ergibt bei 1280x720 noch 14 px.

const HOLZ_DUNKEL := Color("2b1d14")
const HOLZ := Color("5a3a22")
const HOLZ_HELL := Color("7a5132")
const MESSING := Color("d8a94a")
const MESSING_HELL := Color("f9e09a")
const MESSING_DUNKEL := Color("8a6423")
const SCHRIFT := Color("fff3d6")
const SCHRIFT_LEISE := Color("dcc59c")
const TINTE := Color("3a2413")
const TINTE_LEISE := Color("76583a")
const PERGAMENT := Color("f6e8c6")
const PERGAMENT_DUNKEL := Color("e2cb9b")
const KONTUR := Color("1c1008")
const GRUEN := Color("8fcf55")
const GRUEN_TINTE := Color("3f7a26")
const ROT := Color("f08468")
const ROT_TINTE := Color("a8382a")
const QUELLE := Color("4fb8c9")
const LEUCHTEN := Color("9ff0e4")

const SCHRIFT_KLEIN := 18
const SCHRIFT_TEXT := 21
const SCHRIFT_KNOPF := 25
const SCHRIFT_GROSS := 32
const SCHRIFT_TITEL := 46
## Kleinste Kantenlänge eines Ziels für Finger.
const ZIEL := 88.0

static var _theme: Theme
static var _fonts: Dictionary = {}


static func font(embolden: float) -> Font:
	if not _fonts.has(embolden):
		var f := FontVariation.new()
		f.base_font = ThemeDB.fallback_font
		f.variation_embolden = embolden
		_fonts[embolden] = f
	return _fonts[embolden]


static func wood(p_radius: float = 18.0) -> TalStyle:
	var s := TalStyle.new()
	s.radius = p_radius
	s.rim = 4.0
	s.face_top = Color("503420")
	s.face_bottom = Color("2f1e12")
	s.grain = 3
	s.shadow = 9.0
	s.rivets = true
	s.inner_line = Color(0.97, 0.82, 0.45, 0.22)
	_margins(s, 26, 22)
	return s


static func parchment(p_radius: float = 14.0) -> TalStyle:
	var s := TalStyle.new()
	s.radius = p_radius
	s.rim = 3.0
	s.rim_top = Color("a9804a")
	s.rim_bottom = Color("7c5a33")
	s.face_top = Color("fbf0d2")
	s.face_bottom = Color("e8d2a2")
	s.grain = 11
	s.grain_color = Color(0.45, 0.28, 0.08, 0.07)
	s.inner_line = Color(0.45, 0.28, 0.08, 0.28)
	_margins(s, 18, 14)
	return s


## Vertiefung im Holz, für Balken, Werte und Listen.
static func inset(p_radius: float = 12.0) -> TalStyle:
	var s := TalStyle.new()
	s.radius = p_radius
	s.rim = 0.0
	s.face_top = Color(0.08, 0.04, 0.02, 0.72)
	s.face_bottom = Color(0.16, 0.10, 0.06, 0.62)
	s.edge = Color(0.97, 0.82, 0.45, 0.28)
	_margins(s, 14, 8)
	return s


## Schwebende Plakette über der 3D-Welt.
static func plaque(p_radius: float = 18.0) -> TalStyle:
	var s := TalStyle.new()
	s.radius = p_radius
	s.rim = 3.0
	s.face_top = Color(0.27, 0.17, 0.10, 0.94)
	s.face_bottom = Color(0.14, 0.085, 0.05, 0.94)
	s.shadow = 7.0
	s.grain = 5
	_margins(s, 16, 10)
	return s


enum Knopf { HOLZ, GOLD, PERGAMENT, GRUEN }


static func button_style(kind: Knopf, state: String) -> TalStyle:
	var s := TalStyle.new()
	s.radius = 16.0
	s.rim = 3.0
	s.depth = 6.0
	s.shadow = 6.0
	s.gloss = 0.10
	match kind:
		Knopf.HOLZ:
			s.face_top = Color("7b5232")
			s.face_bottom = Color("50331e")
			s.grain = 7
		Knopf.GOLD:
			s.face_top = Color("ffe07c")
			s.face_bottom = Color("e59b2a")
			s.rim_top = Color("fff6c4")
			s.rim_bottom = Color("9a6a1c")
			s.depth_color = Color("7a4a10")
			s.gloss = 0.30
		Knopf.PERGAMENT:
			s.face_top = Color("fbf0d2")
			s.face_bottom = Color("dfc692")
			s.rim_top = Color("c89d5c")
			s.rim_bottom = Color("7c5a33")
			s.depth_color = Color("5c4022")
			s.gloss = 0.22
		Knopf.GRUEN:
			s.face_top = Color("a4da62")
			s.face_bottom = Color("56932f")
			s.rim_top = Color("e4ffb8")
			s.rim_bottom = Color("3d6a20")
			s.depth_color = Color("2a4d14")
			s.gloss = 0.24
	_margins(s, 20, 10)
	s.content_margin_bottom = 16.0
	match state:
		"hover":
			s.face_top = s.face_top.lightened(0.12)
			s.face_bottom = s.face_bottom.lightened(0.12)
		"pressed":
			s.depth = 2.0
			s.face_top = s.face_top.darkened(0.12)
			s.face_bottom = s.face_bottom.darkened(0.06)
			s.gloss *= 0.4
			s.shadow = 3.0
			s.drop = 4.0
			s.content_margin_top = 14.0
			s.content_margin_bottom = 12.0
		"disabled":
			s.face_top = Color("7d6f62")
			s.face_bottom = Color("5b5046")
			s.rim_top = Color("a2948a")
			s.rim_bottom = Color("5a4e44")
			s.depth_color = Color("3a312a")
			s.gloss = 0.05
	return s


static func focus_ring(p_radius: float = 16.0) -> TalStyle:
	var s := TalStyle.new()
	s.ring_only = true
	s.radius = p_radius
	s.face_top = LEUCHTEN
	return s


static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = font(0.35)
	t.default_font_size = SCHRIFT_TEXT

	t.set_color("font_color", "Label", SCHRIFT)
	t.set_color("font_outline_color", "Label", KONTUR)
	t.set_constant("line_spacing", "Label", 2)
	_variation(t, "Tinte", "Label")
	t.set_color("font_color", "Tinte", TINTE)
	_variation(t, "TinteLeise", "Label")
	t.set_color("font_color", "TinteLeise", TINTE_LEISE)
	_variation(t, "Leise", "Label")
	t.set_color("font_color", "Leise", SCHRIFT_LEISE)
	_variation(t, "Titel", "Label")
	t.set_color("font_color", "Titel", MESSING_HELL)
	t.set_font("font", "Titel", font(0.9))
	t.set_font_size("font_size", "Titel", SCHRIFT_TITEL)
	t.set_constant("outline_size", "Titel", 10)
	_variation(t, "Zahl", "Label")
	t.set_font("font", "Zahl", font(0.8))
	t.set_font_size("font_size", "Zahl", SCHRIFT_KNOPF)
	_variation(t, "Frei", "Label")
	t.set_constant("outline_size", "Frei", 8)
	t.set_font("font", "Frei", font(0.7))

	_button_theme(t, "Button", Knopf.HOLZ, SCHRIFT)
	_variation(t, "GoldKnopf", "Button")
	_button_theme(t, "GoldKnopf", Knopf.GOLD, Color("3a2005"))
	_variation(t, "PergamentKnopf", "Button")
	_button_theme(t, "PergamentKnopf", Knopf.PERGAMENT, TINTE)
	_variation(t, "GruenKnopf", "Button")
	_button_theme(t, "GruenKnopf", Knopf.GRUEN, Color("12300a"))

	t.set_stylebox("panel", "PanelContainer", wood())
	_variation(t, "Pergament", "PanelContainer")
	t.set_stylebox("panel", "Pergament", parchment())
	_variation(t, "Mulde", "PanelContainer")
	t.set_stylebox("panel", "Mulde", inset())
	_variation(t, "Plakette", "PanelContainer")
	t.set_stylebox("panel", "Plakette", plaque())

	var track := inset(8.0)
	track.content_margin_top = 8.0
	track.content_margin_bottom = 8.0
	var filled := button_style(Knopf.GOLD, "normal")
	filled.depth = 0.0
	filled.shadow = 0.0
	filled.radius = 8.0
	filled.rim = 1.5
	t.set_stylebox("slider", "HSlider", track)
	t.set_stylebox("grabber_area", "HSlider", filled)
	t.set_stylebox("grabber_area_highlight", "HSlider", filled)
	t.set_stylebox("focus", "HSlider", focus_ring(10.0))
	for name: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		t.set_icon(name, "HSlider", TalUi.icon_texture("knob"))
	for name: String in ["checked", "checked_disabled", "checked_mirrored", "checked_disabled_mirrored"]:
		t.set_icon(name, "CheckButton", TalUi.icon_texture("switch_on"))
	for name: String in ["unchecked", "unchecked_disabled", "unchecked_mirrored", "unchecked_disabled_mirrored"]:
		t.set_icon(name, "CheckButton", TalUi.icon_texture("switch_off"))
	for name: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var row := inset(14.0)
		_margins(row, 20, 12)
		if name.begins_with("hover"):
			row.face_top = Color(0.3, 0.19, 0.1, 0.75)
		t.set_stylebox(name, "CheckButton", row)
	t.set_stylebox("focus", "CheckButton", focus_ring(14.0))
	for name: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(name, "CheckButton", SCHRIFT)
	t.set_font_size("font_size", "CheckButton", SCHRIFT_KNOPF)
	t.set_constant("icon_max_width", "CheckButton", 96)

	var scroll := inset(6.0)
	scroll.content_margin_left = 6.0
	scroll.content_margin_right = 6.0
	var hscroll := inset(6.0)
	hscroll.content_margin_top = 6.0
	hscroll.content_margin_bottom = 6.0
	var grab := TalStyle.new()
	grab.radius = 6.0
	grab.rim = 0.0
	grab.face_top = MESSING
	grab.face_bottom = MESSING_DUNKEL
	t.set_stylebox("scroll", "VScrollBar", scroll)
	t.set_stylebox("grabber", "VScrollBar", grab)
	t.set_stylebox("grabber_highlight", "VScrollBar", grab)
	t.set_stylebox("grabber_pressed", "VScrollBar", grab)
	t.set_stylebox("scroll", "HScrollBar", hscroll)
	t.set_stylebox("grabber", "HScrollBar", grab)
	t.set_stylebox("grabber_highlight", "HScrollBar", grab)
	t.set_stylebox("grabber_pressed", "HScrollBar", grab)
	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())

	var tip := plaque(10.0)
	t.set_stylebox("panel", "TooltipPanel", tip)
	t.set_color("font_color", "TooltipLabel", SCHRIFT)
	t.set_font_size("font_size", "TooltipLabel", SCHRIFT_KLEIN)
	_theme = t
	return t


static func _variation(t: Theme, name: String, base: String) -> void:
	t.add_type(name)
	t.set_type_variation(name, base)


static func _button_theme(t: Theme, type: String, kind: Knopf, color: Color) -> void:
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		t.set_stylebox(state, type, button_style(kind, state))
	t.set_stylebox("hover_pressed", type, button_style(kind, "pressed"))
	t.set_stylebox("focus", type, focus_ring())
	for name: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(name, type, color)
	t.set_color("font_disabled_color", type, Color("e6d8c4"))
	var light := kind == Knopf.HOLZ
	t.set_color("font_outline_color", type, KONTUR if light else Color(1, 1, 1, 0.28))
	t.set_constant("outline_size", type, 6 if light else 2)
	t.set_font("font", type, font(0.8))
	t.set_font_size("font_size", type, SCHRIFT_KNOPF)
	t.set_constant("h_separation", type, 10)
	t.set_constant("icon_max_width", type, 40)
	for name: String in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "icon_hover_pressed_color"]:
		t.set_color(name, type, Color.WHITE)
	t.set_color("icon_disabled_color", type, Color(0.75, 0.7, 0.65, 0.75))


static func _margins(s: StyleBox, x: int, y: int) -> void:
	s.content_margin_left = x
	s.content_margin_right = x
	s.content_margin_top = y
	s.content_margin_bottom = y
