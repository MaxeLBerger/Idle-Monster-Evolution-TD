class_name FxNumbers
extends Node3D
## Schadenszahlen: fester Vorrat, ein Zeichenaufruf. Rasche Treffer auf denselben Gegner
## werden zusammengezählt, damit bei hohem Tempo nichts zumüllt.

class Number:
	var enemy: EnemyUnit
	var pos: Vector3
	var drift: float
	var age: float
	var value: float
	var color: Color
	var size: float
	var plus: bool
	var glyphs := PackedInt32Array()


const MAX := 48
const LIFE := 0.75
const MERGE_SECONDS := 0.22
const HEIGHT := 0.72
## Abstand, unter dem eine neue Zahl über die vorherige rückt.
const CROWD_RADIUS := 1.6
## Dichter als das: eine gemeinsame Zahl.
const CLUMP_RADIUS := 0.45
const MAX_DIGITS := 6

var _batch: FxBatch
var _live: Array[Number] = []
var _free: Array[Number] = []
var _side: float = 1.0


func _init() -> void:
	_batch = FxBatch.new().setup(FxAssets.mesh("quad"), FxAssets.material("digits"),
			FxBatch.Facing.BILLBOARD, MAX * MAX_DIGITS, true, 0.0)
	add_child(_batch)
	for i in MAX:
		_free.append(Number.new())


func alive() -> int:
	return _live.size()


## Summe aller sichtbaren Zahlen (für Tests).
func total() -> float:
	var sum := 0.0
	for n in _live:
		sum += n.value
	return sum


## plus: Heilung, wird als "+12" geschrieben und nie mit Schaden verrechnet.
func add(enemy: EnemyUnit, at: Vector3, amount: float, color: Color, big: bool, size: float = 1.0, plus: bool = false) -> void:
	for n in _live:
		if n.plus == plus and n.age < MERGE_SECONDS and (n.enemy == enemy or _flat_distance(n.pos, at) < CLUMP_RADIUS):
			n.value += amount
			n.age = minf(n.age, 0.05)
			n.color = color
			n.size = maxf(n.size, size * (1.35 if big else 1.0))
			_spell(n)
			return
	var stack := 0
	for other in _live:
		if other.age < MERGE_SECONDS and _flat_distance(other.pos, at) < CROWD_RADIUS:
			stack += 1
	var n: Number
	if _free.is_empty():
		n = _live.pop_front()
	else:
		n = _free.pop_back()
	_side = -_side
	n.enemy = enemy
	n.pos = at + Vector3(_side * 0.22, mini(stack, 4) * 0.55, 0.0)
	n.drift = _side * 0.5
	n.age = 0.0
	n.value = amount
	n.color = color
	n.size = size * (1.35 if big else 1.0)
	n.plus = plus
	_spell(n)
	_live.append(n)


func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _spell(n: Number) -> void:
	var v := maxi(int(round(n.value)), 1)
	var thousands := v >= 10000
	if thousands:
		v = v / 1000
	n.glyphs.clear()
	while v > 0 and n.glyphs.size() < MAX_DIGITS - 1:
		n.glyphs.append(v % 10)
		v /= 10
	if n.plus:
		n.glyphs.append(FxAssets.GLYPHS.find("+"))
	n.glyphs.reverse()
	if thousands:
		n.glyphs.append(FxAssets.GLYPHS.find("k"))


func step(dt: float, camera_basis: Basis) -> void:
	_batch.camera_basis = camera_basis
	_batch.step(dt)
	var right := camera_basis.x
	var i := 0
	while i < _live.size():
		var n := _live[i]
		n.age += dt
		if n.age >= LIFE:
			_live.remove_at(i)
			n.enemy = null
			_free.append(n)
			continue
		i += 1
		var k := n.age / LIFE
		# Aufploppen mit Überschwung, dann ruhig steigen und verblassen.
		var grow := minf(n.age / 0.14, 1.0)
		var scale_now := n.size * (0.4 + 0.6 * grow + sin(grow * PI) * 0.45)
		var color := n.color
		color.a = 1.0 - clampf((k - 0.65) / 0.35, 0.0, 1.0)
		var h := HEIGHT * scale_now
		var w := h * FxAssets.GLYPH_W / FxAssets.GLYPH_H
		var center := n.pos + Vector3.UP * (1.0 - (1.0 - k) * (1.0 - k)) * 0.9 + right * n.drift * k
		var advance := w * 0.63
		var start := -advance * (n.glyphs.size() - 1) * 0.5
		for g in n.glyphs.size():
			_batch.put_custom(center + right * (start + advance * g), w, h, color, float(n.glyphs[g]))
	_batch.commit()
