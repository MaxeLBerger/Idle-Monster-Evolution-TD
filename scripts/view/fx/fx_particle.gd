class_name FxParticle
extends RefCounted
## Ein wiederverwendetes Teilchen. FxBatch bewegt es.

var pos: Vector3
var vel: Vector3
var gravity: float
var drag: float
## Negativ: wartet noch.
var age: float
var life: float
var size0: float
var size1: float
var color: Color
## Anteil der Lebenszeit, nach dem das Ausblenden beginnt.
var hold: float
var roll: float
var spin: float
## Verhältnis Länge zu Breite (Ranken, Funken).
var stretch: float
## Ausrichtung räumlicher Teile, Drehachse beim Taumeln.
var basis: Basis
var axis: Vector3
## Umlauf um `center` in Radiant je Sekunde.
var swirl: float
var center: Vector3
var bounce: bool
## Aufploppen mit Nachfedern statt linear von size0 nach size1.
var pop: bool
