class_name FxShot
extends RefCounted
## Ein sichtbarer Angriff. Die Simulation hat den Schaden schon gerechnet; die Rückmeldung
## (Zahl, Verpuffen) wartet hier, bis das Geschoss ankommt. Objekte werden wiederverwendet.

var style: FxStyle
var monster: MonsterUnit
var reach := 0.0
var target: EnemyUnit
var stage: int
var splash: float
var origin: Vector3
var end: Vector3
var at: Vector3
var age: float
var flight: float
var linger: float
var trail: float
var seed_value: float
var charged := false
var landed: bool
## Ohne Geschoss: wartet nur, bis eine Fähigkeit trifft.
var silent: bool
## Wackeln beim Einschlag.
var shake: float
var victims: Array[EnemyUnit] = []
## Treffer, die beim Einschlag gezeigt werden: [Gegner, Schaden, tödlich, Aussehen der Zahl]
var hits: Array = []


func reset() -> void:
	victims.clear()
	hits.clear()
	age = 0.0
	trail = 0.0
	linger = 0.0
	landed = false
	charged = false
	silent = false
	shake = 0.0
	target = null
	monster = null
