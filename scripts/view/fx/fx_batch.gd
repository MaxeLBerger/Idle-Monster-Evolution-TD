class_name FxBatch
extends MultiMeshInstance3D
## Ein Zeichenaufruf für viele Teile einer Form. Fester Vorrat, im Betrieb wird nichts angelegt.
## Ablauf je Bild: step() schreibt die Teilchen, put*() ergänzt Dauerhaftes, commit() lädt hoch.

enum Facing { BILLBOARD, GROUND, FREE, STREAK }

var facing: Facing
var capacity: int
## Höchstzahl lebender Teilchen; der Rest bleibt für put*() frei.
var limit: int
var camera_basis: Basis = Basis.IDENTITY
## Zur Kamera gerückt um diesen Anteil der Größe, damit der Boden nichts abschneidet.
var lift: float = 0.0
## Wie viele Teilchenobjekte je angelegt wurden (für Tests des Vorrats).
var created: int = 0

var _live: Array[FxParticle] = []
var _free: Array[FxParticle] = []
var _scrap := FxParticle.new()
var _buffer := PackedFloat32Array()
var _stride: int = 16
var _count: int = 0


func setup(mesh: Mesh, material: Material, p_facing: Facing, p_capacity: int, custom: bool = false, reserve: float = 0.25) -> FxBatch:
	facing = p_facing
	capacity = p_capacity
	limit = p_capacity - int(p_capacity * reserve)
	_stride = 20 if custom else 16
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = custom
	mm.mesh = mesh
	mm.instance_count = p_capacity
	mm.visible_instance_count = 0
	multimesh = mm
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-60, -10, -50), Vector3(120, 40, 100))
	_buffer.resize(p_capacity * _stride)
	visible = false
	return self


func alive() -> int:
	return _live.size()


func shown() -> int:
	return _count


## Neues Teilchen; ist der Vorrat voll, kommt ein wirkungsloses zurück.
func emit(pos: Vector3, vel: Vector3, life: float, size0: float, size1: float, color: Color, delay: float = 0.0) -> FxParticle:
	var p: FxParticle = _scrap
	if _live.size() < limit:
		if _free.is_empty():
			p = FxParticle.new()
			created += 1
		else:
			p = _free.pop_back()
		_live.append(p)
	p.pos = pos
	p.vel = vel
	p.gravity = 0.0
	p.drag = 0.0
	p.age = -delay
	p.life = maxf(life, 0.01)
	p.size0 = size0
	p.size1 = size1
	p.color = color
	p.hold = 0.4
	p.roll = 0.0
	p.spin = 0.0
	p.stretch = 1.0
	p.basis = Basis.IDENTITY
	p.axis = Vector3.UP
	p.swirl = 0.0
	p.center = pos
	p.bounce = false
	p.pop = false
	return p


func step(dt: float) -> void:
	_count = 0
	var i := 0
	while i < _live.size():
		var p := _live[i]
		p.age += dt
		if p.age >= p.life:
			# Ans Ende tauschen: Entfernen ohne Aufrücken.
			_live[i] = _live[_live.size() - 1]
			_live.pop_back()
			_free.append(p)
			continue
		i += 1
		if p.age < 0.0:
			continue
		if p.gravity != 0.0:
			p.vel.y -= p.gravity * dt
		if p.drag != 0.0:
			p.vel *= maxf(1.0 - p.drag * dt, 0.0)
		p.pos += p.vel * dt
		if p.swirl != 0.0:
			p.pos = p.center + (p.pos - p.center).rotated(Vector3.UP, p.swirl * dt)
		if p.bounce and p.pos.y < 0.06 and p.vel.y < 0.0:
			p.pos.y = 0.06
			p.vel = Vector3(p.vel.x * 0.55, -p.vel.y * 0.35, p.vel.z * 0.55)
			p.spin *= 0.5
		p.roll += p.spin * dt
		var k := p.age / p.life
		var out := 0.0 if k <= p.hold else (k - p.hold) / maxf(1.0 - p.hold, 0.001)
		var c := p.color
		var size: float
		if p.pop:
			var grow := minf(k / 0.22, 1.0)
			size = p.size0 * (grow + sin(grow * PI) * 0.25) * (1.0 - out * out)
		else:
			var ease_k := 1.0 - (1.0 - k) * (1.0 - k)
			size = lerpf(p.size0, p.size1, ease_k)
			c.a *= 1.0 - out
		match facing:
			Facing.BILLBOARD, Facing.GROUND:
				put(p.pos, size, c, p.roll, p.stretch)
			Facing.FREE:
				var b := p.basis
				if p.roll != 0.0:
					b = Basis(p.axis, p.roll) * b
				_write(p.pos, b.x * size, b.y * size * p.stretch, b.z * size, c)
			Facing.STREAK:
				var along := p.vel.normalized() if p.vel.length_squared() > 0.01 else p.axis
				var half := along * size * p.stretch * 0.5
				put_streak(p.pos - half, p.pos + half, size, c)


## Zur Kamera gedreht (oder flach am Boden, je nach Stapel).
func put(pos: Vector3, size: float, color: Color, roll: float = 0.0, stretch: float = 1.0) -> void:
	var c := cos(roll)
	var s := sin(roll)
	if facing == Facing.GROUND:
		_write(pos, Vector3(c, 0.0, -s) * size, Vector3(-s, 0.0, -c) * (size * stretch), Vector3.UP, color)
		return
	var x := camera_basis.x
	var y := camera_basis.y
	if lift != 0.0:
		pos += camera_basis.z * (size * lift)
	_write(pos, (x * c + y * s) * size, (y * c - x * s) * (size * stretch), camera_basis.z, color)


## Räumliches Teil mit eigener, schon skalierter Ausrichtung.
func put_basis(pos: Vector3, b: Basis, color: Color) -> void:
	_write(pos, b.x, b.y, b.z, color)


## Band von a nach b, Breite quer zur Blickrichtung.
func put_streak(a: Vector3, b: Vector3, width: float, color: Color) -> void:
	var along := b - a
	var side := along.cross(camera_basis.z)
	if side.length_squared() < 0.000001:
		side = camera_basis.y
	_write((a + b) * 0.5, along, side.normalized() * width, camera_basis.z, color)


## Nur für Stapel mit Zusatzdaten (Ziffern).
func put_custom(pos: Vector3, width: float, height: float, color: Color, custom: float) -> void:
	if _count >= capacity:
		return
	_buffer[_count * _stride + 16] = custom
	_write(pos, camera_basis.x * width, camera_basis.y * height, camera_basis.z, color)


func _write(pos: Vector3, x: Vector3, y: Vector3, z: Vector3, c: Color) -> void:
	if _count >= capacity:
		return
	var i := _count * _stride
	_buffer[i] = x.x
	_buffer[i + 1] = y.x
	_buffer[i + 2] = z.x
	_buffer[i + 3] = pos.x
	_buffer[i + 4] = x.y
	_buffer[i + 5] = y.y
	_buffer[i + 6] = z.y
	_buffer[i + 7] = pos.y
	_buffer[i + 8] = x.z
	_buffer[i + 9] = y.z
	_buffer[i + 10] = z.z
	_buffer[i + 11] = pos.z
	_buffer[i + 12] = c.r
	_buffer[i + 13] = c.g
	_buffer[i + 14] = c.b
	_buffer[i + 15] = c.a
	_count += 1


func commit() -> void:
	if _count == 0:
		if visible:
			visible = false
			multimesh.visible_instance_count = 0
		return
	multimesh.buffer = _buffer
	multimesh.visible_instance_count = _count
	visible = true
