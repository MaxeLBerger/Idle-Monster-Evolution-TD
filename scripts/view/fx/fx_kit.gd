class_name FxKit
extends Node3D
## Die Stapel aller Effektformen und die gemeinsamen Bausteine (Funken, Wolken, Ringe).

## Ab so vielen lebenden Teilchen wird sparsamer gestreut.
const SOFT_LIMIT := 700.0

var glow: FxBatch
var flash: FxBatch
var spark: FxBatch
var orb: FxBatch
var puff: FxBatch
var band: FxBatch
var streak: FxBatch
var ring: FxBatch
var wave: FxBatch
var decal: FxBatch
var rock: FxBatch
var leaf: FxBatch
var spike: FxBatch
var bubble: FxBatch
var batches: Array[FxBatch] = []
var rng := RandomNumberGenerator.new()
## 0.3 bis 1.0: Anteil der Streuteilchen.
var quality: float = 1.0
## Ruhige Bewegung: Blitze kleiner und blasser.
var calm: bool = false


func _init() -> void:
	rng.seed = 4711
	var quad := FxAssets.mesh("quad")
	var b := FxBatch.Facing.BILLBOARD
	glow = _batch(quad, "glow", b, 700)
	flash = _batch(quad, "flash", b, 200)
	spark = _batch(quad, "spark", b, 500)
	orb = _batch(quad, "orb", b, 500)
	puff = _batch(quad, "puff", b, 500)
	band = _batch(quad, "band", FxBatch.Facing.STREAK, 520)
	streak = _batch(quad, "streak", FxBatch.Facing.STREAK, 700)
	ring = _batch(FxAssets.mesh("ring"), "ring", FxBatch.Facing.GROUND, 320)
	wave = _batch(FxAssets.mesh("ring_thin"), "ring", FxBatch.Facing.GROUND, 160)
	decal = _batch(quad, "decal", FxBatch.Facing.GROUND, 220)
	glow.lift = 0.45
	orb.lift = 0.35
	puff.lift = 0.5
	rock = _batch(FxAssets.mesh("rock"), "solid", FxBatch.Facing.FREE, 220)
	leaf = _batch(FxAssets.mesh("leaf"), "solid", FxBatch.Facing.FREE, 300)
	spike = _batch(FxAssets.mesh("spike"), "solid", FxBatch.Facing.FREE, 520)
	bubble = _batch(quad, "bubble", FxBatch.Facing.BILLBOARD, 140)
	bubble.lift = 0.5


func _batch(mesh: Mesh, material: String, facing: FxBatch.Facing, capacity: int) -> FxBatch:
	var batch := FxBatch.new().setup(mesh, FxAssets.material(material), facing, capacity)
	batches.append(batch)
	add_child(batch)
	return batch


func alive() -> int:
	var total := 0
	for b in batches:
		total += b.alive()
	return total


func begin(dt: float, camera_basis: Basis) -> void:
	quality = clampf(1.0 - (alive() - SOFT_LIMIT * 0.5) / SOFT_LIMIT, 0.3, 1.0)
	for b in batches:
		b.camera_basis = camera_basis
		b.step(dt)


func commit() -> void:
	for b in batches:
		b.commit()


## Streuzahl, unter Last kleiner.
func amount(n: int) -> int:
	return maxi(int(round(n * quality)), 1)


func rand(from: float, to: float) -> float:
	return rng.randf_range(from, to)


## Waagrechte Zufallsrichtung.
func ground_dir() -> Vector3:
	var a := rng.randf() * TAU
	return Vector3(cos(a), 0.0, sin(a))


## Ring am Boden, der von einem Radius zum anderen läuft.
func ring_out(at: Vector3, from: float, to: float, life: float, color: Color, delay: float = 0.0, thin: bool = false) -> FxParticle:
	var target := wave if thin else ring
	var p := target.emit(Vector3(at.x, 0.18, at.z), Vector3.ZERO, life, from, to, color, delay)
	p.hold = 0.3
	return p


## Fleck am Boden (Staub, Ruß, Wasser).
func stain(at: Vector3, size: float, life: float, color: Color, delay: float = 0.0) -> void:
	var p := decal.emit(Vector3(at.x, 0.13 + rng.randf() * 0.012, at.z), Vector3.ZERO, life, size * 0.7, size, color, delay)
	p.hold = 0.55


## Funken, die nach außen fliegen und fallen.
func burst(at: Vector3, count: int, speed: float, color: Color, size: float = 0.16, gravity: float = 9.0, life: float = 0.4) -> void:
	for i in amount(count):
		var dir := ground_dir() * rand(0.4, 1.0) + Vector3.UP * rand(0.2, 1.2)
		var p := streak.emit(at, dir.normalized() * speed * rand(0.6, 1.3), life * rand(0.7, 1.2), size, size * 0.4, color)
		p.gravity = gravity
		p.drag = 2.0
		p.stretch = 3.2


## Glitzersterne, die aufsteigen.
func twinkles(at: Vector3, count: int, radius: float, color: Color, size: float = 0.34, rise: float = 1.2, life: float = 0.6) -> void:
	for i in amount(count):
		var off := ground_dir() * rand(0.0, radius)
		var p := spark.emit(at + off + Vector3.UP * rand(-0.1, 0.35), Vector3.UP * rise * rand(0.4, 1.4), life * rand(0.6, 1.3),
				size * rand(0.6, 1.2), 0.0, color, rand(0.0, 0.12))
		p.roll = rand(-0.4, 0.4)
		p.spin = rand(-2.0, 2.0)


## Weiche Wölkchen, die sich ausbreiten.
func puffs(at: Vector3, count: int, radius: float, color: Color, size: float, life: float, rise: float = 0.3) -> void:
	for i in amount(count):
		var dir := ground_dir()
		var p := puff.emit(at + dir * rand(0.0, radius * 0.4), dir * radius * rand(0.8, 1.8) + Vector3.UP * rise * rand(0.3, 1.5),
				life * rand(0.7, 1.25), size * rand(0.5, 0.8), size * rand(1.0, 1.5), color)
		p.drag = 3.0
		p.roll = rand(-0.5, 0.5)
		p.hold = 0.25


## Kurzer heller Schein.
func pop_light(at: Vector3, size: float, color: Color, life: float = 0.14) -> void:
	if calm:
		size *= 0.7
		color.a *= 0.35
	flash.emit(at, Vector3.ZERO, life, size, size * 1.6, color).hold = 0.1


## Taumelnde Teile (Steine, Blätter), die fallen und liegen bleiben.
func debris(batch: FxBatch, at: Vector3, count: int, speed: float, size: float, color: Color, gravity: float, life: float) -> void:
	for i in amount(count):
		var dir := ground_dir() * rand(0.5, 1.0)
		var p := batch.emit(at, dir * speed * rand(0.5, 1.2) + Vector3.UP * speed * rand(0.6, 1.6), life * rand(0.7, 1.2),
				size * rand(0.6, 1.25), size * 0.2, color)
		p.gravity = gravity
		p.drag = 0.8
		p.bounce = true
		p.hold = 0.65
		p.axis = Vector3(rand(-1, 1), rand(-1, 1), rand(-1, 1)).normalized()
		if p.axis.is_zero_approx():
			p.axis = Vector3.UP
		p.spin = rand(-12.0, 12.0)
		p.basis = Basis(p.axis, rand(0.0, TAU))


## Zacken aus dem Boden, leicht nach außen geneigt.
func thorn(at: Vector3, lean: Vector3, width: float, length: float, color: Color, life: float, delay: float = 0.0) -> Vector3:
	var up := (Vector3.UP + lean).normalized()
	var p := spike.emit(at, Vector3.ZERO, life, width, width, color, delay)
	p.pop = true
	p.hold = 0.6
	p.stretch = length / width
	p.basis = Basis(Quaternion(Vector3.UP, up))
	return at + up * length
