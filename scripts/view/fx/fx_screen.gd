class_name FxScreen
extends Node
## Alles auf dem Bildschirm: Tautropfen, die zur Anzeige fliegen, und der farbige Rand
## bei Treffern auf die Quelle.

signal tau_arrived(amount: int)

class Drop:
	var from: Vector2
	var bend: Vector2
	var age: float
	var time: float
	var amount: int
	var size: float


class Canvas:
	extends Control
	var screen: FxScreen

	func _draw() -> void:
		screen.paint(self)


const MAX_DROPS := 40
const DROP_SIZE := 30.0

## Ziel der Tropfen in Bildschirmkoordinaten (Tau-Anzeige).
var target := Vector2(350, 52)
## Gesamtes Tau, das angekommen ist oder gerade fliegt (für Tests).
var sent: int = 0
var arrived: int = 0

var _drops: Array[Drop] = []
var _free: Array[Drop] = []
var _canvas: Canvas
var _vignette: TextureRect
var _tint := Color.BLACK
var _strength: float = 0.0
var _floor: float = 0.0
var _pulse: float = 0.0


func _init() -> void:
	var low := CanvasLayer.new()
	low.layer = 0
	add_child(low)
	_vignette = TextureRect.new()
	_vignette.texture = FxAssets.texture("vignette")
	_vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vignette.stretch_mode = TextureRect.STRETCH_SCALE
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vignette.visible = false
	low.add_child(_vignette)
	var high := CanvasLayer.new()
	high.layer = 5
	add_child(high)
	_canvas = Canvas.new()
	_canvas.screen = self
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	high.add_child(_canvas)


func flying() -> int:
	return _drops.size()


## Ein Tropfen von der Bildschirmposition zur Anzeige. Ist der Vorrat voll, zählt ein
## fliegender Tropfen den Betrag mit.
func drop(from: Vector2, amount: int, delay: float, spread: Vector2, size: float = 1.0) -> void:
	sent += amount
	if _drops.size() >= MAX_DROPS:
		_drops[_drops.size() - 1].amount += amount
		return
	var d: Drop = _free.pop_back() if not _free.is_empty() else Drop.new()
	d.from = from
	d.bend = from + spread
	d.age = -delay
	d.time = 0.75 + delay * 0.3
	d.amount = amount
	d.size = size
	_drops.append(d)


## Kurz aufleuchtender Rand.
func flash(color: Color, strength: float) -> void:
	_tint = color
	_strength = maxf(_strength, strength)


## Rand, der stehen bleibt (Niederlage).
func hold(color: Color, strength: float) -> void:
	_tint = color
	_floor = strength


func vignette_strength() -> float:
	return _strength


func step(dt: float) -> void:
	_strength = maxf(_strength - dt * 0.9, minf(_strength + dt * 0.45, _floor))
	_vignette.visible = _strength > 0.004
	if _vignette.visible:
		_vignette.modulate = Color(_tint, _strength)
	var had := not _drops.is_empty() or _pulse > 0.0
	_pulse = maxf(_pulse - dt * 4.0, 0.0)
	var i := 0
	while i < _drops.size():
		var d := _drops[i]
		d.age += dt
		if d.age < d.time:
			i += 1
			continue
		_drops.remove_at(i)
		_free.append(d)
		arrived += d.amount
		_pulse = 1.0
		tau_arrived.emit(d.amount)
	if had or not _drops.is_empty():
		_canvas.queue_redraw()


func _at(d: Drop, k: float) -> Vector2:
	# Erst aus dem Gegner heraus, dann beschleunigt zur Anzeige.
	var e := k * k * (2.2 - 1.2 * k)
	return d.from.lerp(d.bend, e).lerp(d.bend.lerp(target, e), e)


func paint(canvas: CanvasItem) -> void:
	var texture := FxAssets.texture("drop")
	for d in _drops:
		if d.age < 0.0:
			continue
		var k := d.age / d.time
		var grow := minf(d.age / 0.16, 1.0)
		var size := DROP_SIZE * d.size * (grow + sin(grow * PI) * 0.4)
		for t: int in [2, 1, 0]:
			var back := k - t * 0.035
			if back < 0.0:
				continue
			var s: float = size * (1.0 - t * 0.24)
			canvas.draw_texture_rect(texture, Rect2(_at(d, back) - Vector2(s, s) * 0.5, Vector2(s, s)), false,
					Color(1, 1, 1, 1.0 - t * 0.33))
	if _pulse > 0.0:
		var r := 14.0 + (1.0 - _pulse) * 16.0
		canvas.draw_arc(target, r, 0.0, TAU, 32, Color(0.62, 0.95, 0.9, _pulse * 0.55), 1.0 + _pulse * 2.0, true)
